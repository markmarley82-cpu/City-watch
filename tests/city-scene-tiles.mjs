import assert from 'node:assert/strict';
import {createSceneTiles} from '../dist/city-scene-tiles.mjs';

// Canvas drawing is stubbed: these checks measure scheduling and cache residency,
// not GPU speed or visual equivalence.
const canvases = [];
const objects = [{id: 'house', bounds: [-10000, -10000, 20000, 20000]}];
let ready = true, isStatic = true;
const cache = createSceneTiles({
  createCanvas() {
    const canvas = {width: 0, height: 0, getContext: () => ({setTransform() {}, clearRect() {}})};
    canvases.push(canvas);
    return canvas;
  },
  query: () => objects,
  ready: () => ready,
  order: () => 0,
  paint: (g, list) => assert.deepEqual(list, ready && isStatic ? objects : [])
});
const view = {camera: {x: 123, y: 47}, zoom: 1, width: 390, height: 844,
  pixelRatio: 1.5, night: 0, isStatic: () => isStatic};
let now = 0;
function frame() {
  const before = cache.report().bakes;
  const state = cache.frame({...view, now: now++});
  assert.ok(cache.report().bakes - before <= 1, 'at most one tile bake per frame');
  if (state) for (const tile of state.tiles) {
    assert.ok(tile.c && tile.c.width > 1, 'visible tiles remain resident');
    assert.equal(tile.key.split('|')[1], String(view.night), 'no stale lighting');
    assert.equal(tile.size, 512 / (view.pixelRatio * view.zoom), 'no stale zoom');
    assert.equal(tile.key.split('|')[2], ready && isStatic ? 'house' : '', 'no stale scenery');
  }
  return state;
}
function settle(label) {
  for (let i = 0; i < 80; i++) frame();
  const before = cache.report();
  for (let i = 0; i < 60; i++) assert.ok(frame(), label + ': visible tiles ready');
  const after = cache.report();
  assert.equal(after.bakes - before.bakes, 0, label + ': stationary view must stop baking');
  assert.equal(after.evictions - before.evictions, 0, label + ': stationary view must stop evicting');
  assert.ok(after.tiles <= after.maxTiles, label + ': bounded cache');
}
settle('portrait phone');
view.camera = {x: -1234, y: 987};
settle('walk to another street');
view.night = .8;
settle('night change');
view.zoom = 1.7;
settle('zoom change');
isStatic = false;
settle('house fades out of tiles');
isStatic = true;
ready = false;
settle('image unavailable');
ready = true;
settle('image ready');
view.width = 844;
view.height = 390;
settle('landscape phone');
// A forced tile-mode desktop viewport can exceed the budget with visible tiles
// alone. Keep those drawable, then recover the budget when the viewport shrinks.
view.width = 2400;
view.height = 1600;
for (let i = 0; i < 180; i++) frame();
const large = frame();
assert.ok(large && large.tiles.length > cache.report().maxTiles);
assert.equal(cache.report().tiles, large.tiles.length, 'no prefetch when visible tiles exhaust budget');
view.width = 390;
view.height = 844;
settle('shrink after large viewport');
cache.dispose();
assert.equal(cache.report().tiles, 0);
assert.ok(canvases.every(c => c.width === 1 && c.height === 1), 'dispose releases tile surfaces');
console.log('PASS stable bounded tile cache, movement, lighting, zoom, fading, image readiness, resize and disposal');
