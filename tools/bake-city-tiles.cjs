// Offline packaging of already rendered, ordered scenery bands into padded tiles.
// Usage: node tools/bake-city-tiles.cjs job.json new-output-directory
const fs = require('node:fs/promises');
const path = require('node:path');
const crypto = require('node:crypto');
const sharp = require('sharp');

const hash = bytes => crypto.createHash('sha256').update(bytes).digest('hex');
const intersects = (a, b) => a[0] < b[2] && a[2] > b[0] && a[1] < b[3] && a[3] > b[1];

function integer(value, name, minimum = Number.MIN_SAFE_INTEGER) {
  if (!Number.isSafeInteger(value) || value < minimum) throw Error('Invalid ' + name);
  return value;
}

async function prepareJob(jobFile) {
  const bytes = await fs.readFile(jobFile);
  const job = JSON.parse(bytes);
  if (job.schema !== 1 || !/^[a-z0-9-]+$/.test(job.id || '')) throw Error('Expected schema 1 and a lowercase job id');
  if (!Array.isArray(job.bounds) || job.bounds.length !== 4) throw Error('Expected bounds [left, top, right, bottom]');
  job.bounds.forEach(value => integer(value, 'bound'));
  if (job.bounds[2] <= job.bounds[0] || job.bounds[3] <= job.bounds[1]) throw Error('Empty bounds');
  const tileSize = integer(job.tileSize ?? 512, 'tileSize', 1);
  const gutter = integer(job.gutter ?? 2, 'gutter', 1);
  if (tileSize > 2048 || gutter > 16) throw Error('Tile size or gutter exceeds exporter limits');
  if (!Array.isArray(job.bands) || !job.bands.length) throw Error('Expected at least one scenery band');
  const names = new Set();
  const bands = [];
  for (const band of job.bands) {
    if (!/^[a-z0-9-]+$/.test(band.id || '') || names.has(band.id)) throw Error('Invalid or repeated band id');
    names.add(band.id);
    if (!['ground', 'depth-band'].includes(band.kind)) throw Error('Expected ground or depth-band kind');
    if (!Array.isArray(band.liveObjectIds) || band.liveObjectIds.some(id => typeof id !== 'string')) throw Error('Declare liveObjectIds for every band');
    const variants = {};
    for (const variant of ['day', 'night']) {
      const layers = band[variant];
      if (!Array.isArray(layers) || !layers.length) throw Error('Supply day and night rendered layers for ' + band.id);
      variants[variant] = [];
      for (const layer of layers) {
        if (typeof layer.file !== 'string' || !layer.file) throw Error('Expected layer file');
        integer(layer.x, 'layer x');
        integer(layer.y, 'layer y');
        const file = path.resolve(path.dirname(jobFile), layer.file);
        const source = await fs.readFile(file);
        const metadata = await sharp(source).metadata();
        if (metadata.pages > 1 || (metadata.orientation && metadata.orientation !== 1)) throw Error('Supply a single, oriented image for ' + layer.file);
        variants[variant].push({file, source: layer.file, x: layer.x, y: layer.y,
          width: metadata.width, height: metadata.height, sha256: hash(source)});
      }
    }
    bands.push({id: band.id, kind: band.kind, liveObjectIds: band.liveObjectIds, variants});
  }
  return {job, bands, tileSize, gutter, jobHash: hash(bytes)};
}

async function tilePixels(layers, box) {
  const width = box[2] - box[0], height = box[3] - box[1];
  const inputs = [];
  for (const layer of layers) {
    const sourceBox = [layer.x, layer.y, layer.x + layer.width, layer.y + layer.height];
    if (!intersects(sourceBox, box)) continue;
    const left = Math.max(layer.x, box[0]), top = Math.max(layer.y, box[1]);
    const right = Math.min(sourceBox[2], box[2]), bottom = Math.min(sourceBox[3], box[3]);
    const input = await sharp(layer.file).extract({left: left - layer.x, top: top - layer.y,
      width: right - left, height: bottom - top}).png().toBuffer();
    inputs.push({input, left: left - box[0], top: top - box[1], blend: 'over'});
  }
  return sharp({create: {width, height, channels: 4, background: '#00000000'}}).composite(inputs)
    .webp({lossless: true, effort: 4}).toBuffer();
}

async function bake(jobFile, output) {
  const prepared = await prepareJob(path.resolve(jobFile));
  const {job, bands, tileSize, gutter, jobHash} = prepared;
  output = path.resolve(output);
  // Build alongside the destination, then publish the complete directory once.
  await fs.mkdir(path.dirname(output), {recursive: true});
  try { await fs.lstat(output); throw Error('Output already exists: ' + output); }
  catch (error) { if (error.code !== 'ENOENT') throw error; }
  const staging = await fs.mkdtemp(output + '.building-');
  const manifest = {schema: 1, asset_id: job.id, sourceRevision: job.sourceRevision ?? null,
    jobSha256: jobHash, projection: 'city-core.project', units: 'projected-pixels', pixelsPerUnit: 1,
    tileSize, gutter, bounds: job.bounds, alpha: 'straight', variants: ['day', 'night'], bands: []};
  let tileCount = 0, encodedBytes = 0;
  try {
    for (const band of bands) {
      const record = {id: band.id, kind: band.kind, liveObjectIds: band.liveObjectIds, variants: {}};
      for (const [variant, layers] of Object.entries(band.variants)) {
        const runtime_files = [];
        const directory = band.id + '/' + variant;
        await fs.mkdir(path.join(staging, directory), {recursive: true});
        // Global alignment survives crossing district edges and negative coordinates.
        for (let row = Math.floor(job.bounds[1] / tileSize); row < Math.ceil(job.bounds[3] / tileSize); row++) {
          for (let col = Math.floor(job.bounds[0] / tileSize); col < Math.ceil(job.bounds[2] / tileSize); col++) {
            const core = [col * tileSize, row * tileSize, (col + 1) * tileSize, (row + 1) * tileSize];
            const box = [core[0] - gutter, core[1] - gutter, core[2] + gutter, core[3] + gutter];
            const bytes = await tilePixels(layers, box);
            const file = directory + '/' + col + '_' + row + '.webp';
            await fs.writeFile(path.join(staging, file), bytes);
            runtime_files.push({file, sharedFile: file, screen_box: box, dimensions: [tileSize + gutter * 2, tileSize + gutter * 2],
              core_box: core, source_rect: [gutter, gutter, tileSize, tileSize], bytes: bytes.length, sha256: hash(bytes)});
            tileCount++;
            encodedBytes += bytes.length;
          }
        }
        record.variants[variant] = {asset_id: job.id + '-' + band.id + '-' + variant, runtime_files,
          sources: layers.map(({source, sha256, x, y, width, height}) => ({file: source, sha256, x, y, width, height}))};
      }
      manifest.bands.push(record);
    }
    await fs.writeFile(path.join(staging, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
    await fs.rename(staging, output);
    return {output, tiles: tileCount, encodedBytes, decodedBytesPerTile: (tileSize + gutter * 2) ** 2 * 4};
  } catch (error) {
    await fs.rm(staging, {recursive: true, force: true});
    throw error;
  }
}

module.exports = {bake};
if (require.main === module) {
  if (process.argv.length !== 4) {
    console.error('Usage: node tools/bake-city-tiles.cjs job.json new-output-directory');
    process.exitCode = 1;
  } else {
    sharp.cache({memory: 32, files: 8, items: 32});
    sharp.concurrency(1);
    bake(process.argv[2], process.argv[3]).then(result => console.log(JSON.stringify(result, null, 2)))
      .catch(error => { console.error(error.message); process.exitCode = 1; });
  }
}
