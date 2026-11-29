// Needs @napi-rs/canvas, e.g. NODE_PATH="$CODEX_PRIMARY_RUNTIME_NODE_MODULES" node tests/city-scene-tile-lighting.cjs
const assert = require('node:assert/strict');
const {createCanvas} = require('@napi-rs/canvas');

(async () => {
  const {createBakedLighting} = await import('../dist/city-baked-lighting.mjs');
  const {createSceneTiles} = await import('../dist/city-scene-tiles.mjs');
  const makeCanvas = () => createCanvas(1, 1);
  const image = createCanvas(2000, 400), source = image.getContext('2d');
  source.fillStyle = '#c09060'; source.fillRect(0, 0, 2000, 400);
  const house = {id: 'test-house', im: image, bounds: [0, 0, 2000, 400], scale: 1};
  for (const maxCacheMiB of [192, 0]) {
    const lighting = createBakedLighting({createCanvas: makeCanvas, maxCacheMiB});
    const paintHouse = g => lighting.drawScenery(g, house, 1, () => g.drawImage(image, 0, 0));
    const paintedThisFrame = new Set();
    const tiles = createSceneTiles({createCanvas: makeCanvas, query: () => [house], ready: () => true, order: () => 0,
      paint: (g, objects, bounds) => lighting.withSceneryClip(bounds, () => {
        paintedThisFrame.add(g.canvas);
        for (const object of objects) lighting.drawScenery(g, object, 1, () => g.drawImage(object.im, 0, 0));
      })});
    const view = {camera: {x: 128, y: 128}, width: 256, height: 256, zoom: 1, pixelRatio: 1};
    let time = 0, state;
    function frame() {
      paintedThisFrame.clear();
      lighting.beginFrame(1, {...view, objects: [house]});
      return tiles.frame({...view, night: 1, isStatic: () => true, now: time++});
    }
    for (let i = 0; i < 30; i++) state = frame();
    for (const x of [128, 400, 640]) {
      view.camera = {x, y: 128};
      state = frame();
      assert.ok(state, 'the pre-baked tiles are available immediately after panning');
      assert.ok(state.tiles.every(tile => !paintedThisFrame.has(tile.c)), 'testing already-baked pixels, not a corrective rebake');
      const actual = createCanvas(256, 256), g = actual.getContext('2d');
      g.translate(128 - x, 0); tiles.draw(g, state);
      const expected = createCanvas(256, 256), reference = expected.getContext('2d');
      reference.translate(128 - x, 0);
      paintHouse(reference);
      for (const [px, py] of [[100, 100], [128, 128], [200, 200]]) {
        const want = reference.getImageData(px, py, 1, 1).data;
        assert.equal(want[3], 255, 'reference facade is present');
        assert.deepEqual(g.getImageData(px, py, 1, 1).data, want,
          `full night facade after pan to ${x}, lighting budget ${maxCacheMiB}`);
      }
    }
    // Scoped overrides must also restore the camera clip when painting throws.
    assert.throws(() => lighting.withSceneryClip([5000, 5000, 5100, 5100], () => { throw Error('test'); }), /test/);
    const restored = createCanvas(256, 256), g = restored.getContext('2d');
    g.translate(128 - view.camera.x, 0); paintHouse(g);
    assert.equal(g.getImageData(128, 128, 1, 1).data[3], 255);
    tiles.dispose(); lighting.dispose();
  }
  console.log('PASS night tiles retain off-screen and prefetched facade pixels in primary and fallback lighting paths');
})().catch(error => { console.error(error); process.exitCode = 1; });
