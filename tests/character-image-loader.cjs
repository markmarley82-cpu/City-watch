const assert = require('node:assert/strict');
const {createImageLoader} = require('../dist/cw-drawn-characters.js');

function fixture() {
  const images = [], timers = new Map(); let next = 0;
  class ImageClass {
    constructor() { this.width = 768; this.height = 1440; this.removals = 0; images.push(this); }
    removeAttribute(name) { assert.equal(name, 'src'); this.removals++; }
  }
  const loader = createImageLoader({limit: 1, ImageClass,
    setTimer: fn => { const id = next++; timers.set(id, fn); return id; },
    clearTimer: id => timers.delete(id)});
  return {loader, images, timers};
}
const bitmap = () => ({closed: 0, close() { this.closed++; }});

(async () => {
  const conversions = [];
  globalThis.createImageBitmap = () => new Promise(resolve => conversions.push(resolve));
  const {loader, images, timers} = fixture();
  const first = loader('first.webp'), second = loader('second.webp');
  const timedOut = assert.rejects(first, /timed out/);
  assert.equal(images.length, 1, 'one active decode');
  images[0].onload();
  [...timers.values()][0]();
  await timedOut;
  assert.equal(images.length, 2, 'timeout releases the queue slot');
  images[1].onload();
  const healthy = bitmap(); conversions[1](healthy);
  assert.equal(await second, healthy);
  assert.equal(healthy.closed, 0, 'successful bitmap remains usable');
  const orphan = bitmap(); conversions[0](orphan);
  await Promise.resolve();
  assert.equal(orphan.closed, 1, 'a bitmap completed after timeout is released');
  assert.equal(loader.report().bitmaps, 1, 'count only delivered bitmaps');
  assert.equal(loader.report().active, 0);
  assert.equal(loader.report().queued, 0);
  assert.equal(loader.report().completed, 1);
  assert.equal(loader.report().timeouts, 1);

  // Both forms of bitmap failure must retain the valid image fallback.
  for (const create of [() => Promise.reject(Error('decode failed')), () => { throw Error('decode failed'); }]) {
    globalThis.createImageBitmap = create;
    const f = fixture(), pending = f.loader('fallback.webp');
    f.images[0].onload();
    assert.equal(await pending, f.images[0]);
    assert.equal(f.images[0].removals, 0);
    assert.equal(f.loader.report().active, 0);
    assert.equal(f.timers.size, 0);
  }
  delete globalThis.createImageBitmap;
  const plain = fixture(), pending = plain.loader('plain.webp');
  plain.images[0].onload();
  assert.equal(await pending, plain.images[0]);
  console.log('PASS bitmap timeout cleanup, queue recovery, successful bitmap ownership and image fallbacks');
})().catch(error => { console.error(error); process.exitCode = 1; });
