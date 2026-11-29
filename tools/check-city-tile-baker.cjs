// Pixel checks cover tile seams, negative world coordinates, transparency and band isolation.
const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const sharp = require('sharp');
const {bake} = require('./bake-city-tiles.cjs');

async function main() {
  const temporary = await fs.mkdtemp(path.join(os.tmpdir(), 'cw-tile-baker-'));
  try {
    const width = 48, height = 32;
    const pixels = Buffer.alloc(width * height * 4);
    for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
      const index = (y * width + x) * 4;
      pixels.set([x * 5, y * 7, (x + y) * 3, 255], index);
    }
    await sharp(pixels, {raw: {width, height, channels: 4}}).png().toFile(path.join(temporary, 'day.png'));
    await sharp({create: {width, height, channels: 4, background: '#183050'}}).png().toFile(path.join(temporary, 'night.png'));
    await sharp({create: {width: 11, height: 13, channels: 4, background: '#c0304080'}}).png().toFile(path.join(temporary, 'overlay.png'));
    const ground = {id: 'ground', kind: 'ground', liveObjectIds: ['watch-house'],
      day: [{file: 'day.png', x: -16, y: -16}, {file: 'overlay.png', x: -3, y: -5}],
      night: [{file: 'night.png', x: -16, y: -16}]};
    const roof = {id: 'distant-roofs', kind: 'depth-band', liveObjectIds: ['watch-house'],
      day: [{file: 'overlay.png', x: -3, y: -5}], night: [{file: 'overlay.png', x: -3, y: -5}]};
    const job = {schema: 1, id: 'watch-square-test', bounds: [-16, -16, 32, 16], tileSize: 16, gutter: 2,
      sourceRevision: 'fixture', bands: [ground, roof]};
    const jobFile = path.join(temporary, 'job.json');
    await fs.writeFile(jobFile, JSON.stringify(job));
    const output = path.join(temporary, 'tiles');
    const result = await bake(jobFile, output);
    assert.equal(result.tiles, 24);
    assert.equal(result.decodedBytesPerTile, 20 * 20 * 4);
    const manifest = JSON.parse(await fs.readFile(path.join(output, 'manifest.json')));
    assert.equal(manifest.sourceRevision, 'fixture');
    assert.deepEqual(manifest.bands[0].liveObjectIds, ['watch-house']);
    const expected = await sharp(path.join(temporary, 'day.png')).composite([
      {input: path.join(temporary, 'overlay.png'), left: 13, top: 11}
    ]).ensureAlpha().raw().toBuffer();
    const reconstructed = await sharp({create: {width, height, channels: 4, background: '#00000000'}}).composite(
      await Promise.all(manifest.bands[0].variants.day.runtime_files.map(async record => {
        const input = await sharp(path.join(output, record.file)).extract({left: 2, top: 2, width: 16, height: 16}).png().toBuffer();
        return {input, left: record.core_box[0] + 16, top: record.core_box[1] + 16};
      }))
    ).raw().toBuffer();
    assert.deepEqual(reconstructed, expected, 'Tile cores must reconstruct the unsplit layer composition exactly');
    // The right gutter of the left tile and the matching pixels of its neighbour agree.
    const records = manifest.bands[0].variants.day.runtime_files;
    const left = records.find(record => record.core_box[0] === -16 && record.core_box[1] === -16);
    const right = records.find(record => record.core_box[0] === 0 && record.core_box[1] === -16);
    const strip = record => sharp(path.join(output, record.file));
    const leftEdge = await strip(left).extract({left: 16, top: 0, width: 4, height: 20}).ensureAlpha().raw().toBuffer();
    const rightEdge = await strip(right).extract({left: 0, top: 0, width: 4, height: 20}).ensureAlpha().raw().toBuffer();
    assert.deepEqual(leftEdge, rightEdge, 'Adjacent tiles need identical overlap pixels');
    const night = await sharp(path.join(output, manifest.bands[0].variants.night.runtime_files[0].file))
      .extract({left: 2, top: 2, width: 1, height: 1}).ensureAlpha().raw().toBuffer();
    assert.deepEqual([...night], [24, 48, 80, 255]);
    const emptyRoofTile = manifest.bands[1].variants.day.runtime_files.find(record => record.core_box[0] === 16);
    const empty = await sharp(path.join(output, emptyRoofTile.file)).stats();
    assert.equal(empty.channels[3].max, 0, 'Scenery bands preserve transparent space');
    await assert.rejects(bake(jobFile, output), /Output already exists/);
    job.bands[0].night = [];
    await fs.writeFile(jobFile, JSON.stringify(job));
    await assert.rejects(bake(jobFile, path.join(temporary, 'invalid')), /Supply day and night/);
    assert.deepEqual((await fs.readdir(temporary)).filter(name => name.includes('.building-')), []);
    console.log('City tile baker passed composition, seams, negative coordinates, day/night, alpha, band isolation and input checks.');
  } finally {
    await fs.rm(temporary, {recursive: true, force: true});
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
