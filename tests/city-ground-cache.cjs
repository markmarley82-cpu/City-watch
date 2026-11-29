// NODE_PATH="$CODEX_PRIMARY_RUNTIME_NODE_MODULES" node tests/city-ground-cache.cjs
const assert = require('node:assert/strict');
const {createCanvas} = require('@napi-rs/canvas');

(async () => {
  const {GroundFrameCache} = await import('../dist/city-ground-cache.mjs');
  const surfaces = [], cache = new GroundFrameCache({margin: 64, maxPixels: 128000,
    createCanvas() { const c = createCanvas(1, 1); surfaces.push(c); return c; }});
  let width = 200, height = 160, camera = {x: 0, y: 0}, now = 0, revision = 0;
  function paint(g, [left, top, right, bottom]) {
    for (let y = Math.floor(top / 16); y < Math.ceil(bottom / 16); y++) {
      for (let x = Math.floor(left / 16); x < Math.ceil(right / 16); x++) {
        g.fillStyle = (x + y) % 2 ? '#b08060' : '#304050';
        g.fillRect(x * 16, y * 16, 16, 16);
      }
    }
  }
  function draw() {
    const image = createCanvas(width, height), g = image.getContext('2d');
    g.translate(width / 2 - camera.x, height / 2 - camera.y);
    cache.draw(g, {camera, zoom: 1, width, height, pixelRatio: 1,
      version: () => revision, paint, now: now++ * 1000});
    const expected = createCanvas(width, height), reference = expected.getContext('2d');
    reference.translate(width / 2 - camera.x, height / 2 - camera.y);
    paint(reference, [camera.x - width / 2, camera.y - height / 2, camera.x + width / 2, camera.y + height / 2]);
    assert.deepEqual(g.getImageData(0, 0, width, height).data,
      reference.getImageData(0, 0, width, height).data, 'scrolling preserves the direct terrain rendering');
  }
  draw(); camera = {x: 65, y: 0}; draw(); camera = {x: 65, y: 65}; draw();
  assert.ok(cache.report().scrolls >= 2);
  assert.equal(surfaces.length, 2, 'scrolling owns two buffers');
  const pixels = surfaces.reduce((sum, c) => sum + c.width * c.height, 0);
  assert.equal(cache.report().retainedPixels, pixels, 'memory report includes both scrolling buffers');
  assert.equal(cache.report().decodedMiB, pixels * 4 / 1048576);
  const oldBack = cache.back;
  width = 80; height = 60; draw();
  assert.equal(oldBack.width * oldBack.height, 1, 'resize releases the obsolete scrolling buffer');
  assert.equal(cache.back, null);
  assert.equal(cache.report().retainedPixels, cache.surface.width * cache.surface.height);
  revision++; draw();
  camera = {x: camera.x + 65, y: camera.y}; draw();
  assert.ok(cache.back, 'dispose is tested while both scrolling buffers exist');
  cache.dispose();
  assert.ok(surfaces.every(c => c.width === 1 && c.height === 1), 'dispose releases all retained terrain canvases');
  assert.equal(cache.report().retainedPixels, 0);
  width = 200; height = 160; camera = {x: 0, y: 0}; draw();
  cache.dispose();
  assert.ok(surfaces.every(c => c.width === 1 && c.height === 1));
  console.log('PASS terrain scroll pixels, total buffer accounting, resize cleanup, disposal and reuse');
})().catch(error => { console.error(error); process.exitCode = 1; });
