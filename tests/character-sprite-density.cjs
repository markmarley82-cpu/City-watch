const assert = require('node:assert/strict');
// The frame cache is opt-in since 29 Nov 2026 (it thrashed in crowds); test it switched on.
globalThis.location = { search: '?spritecache=1' };
const { drawSprite, spriteDensityReport } = require('../dist/cw-character-runtime.js');

let rasterizations = 0;
globalThis.OffscreenCanvas = class {
  constructor(width, height) {
    this.width = width;
    this.height = height;
  }

  getContext() {
    return {
      drawImage: (...args) => {
        this.raster = args;
        rasterizations++;
      },
    };
  }
};

const calls = [];
const context = id => ({ canvas: { id }, drawImage: (...args) => calls.push(args) });
const street = context('city-scene');
const combat = context('scene');
const portrait = context('portrait');
const low = { width: 96, height: 128 };
const high = { width: 256, height: 320 };
const placement = [-25, -60, 50, 65];
const sourceRect = [128, 80, 80, 110];

drawSprite(street, low, ...placement);
drawSprite(combat, high, ...sourceRect, ...placement);
const [[lowFrame, ...lowPlacement], [highFrame, ...highPlacement]] = calls;
assert.deepEqual([lowFrame.width, lowFrame.height], [100, 130]);
assert.deepEqual([highFrame.width, highFrame.height], [100, 130]);
assert.deepEqual(lowPlacement, placement);
assert.deepEqual(highPlacement, placement);
assert.deepEqual(highFrame.raster, [high, ...sourceRect, 0, 0, 100, 130]);

drawSprite(street, low, ...placement);
assert.equal(calls.at(-1)[0], lowFrame);
assert.equal(rasterizations, 2);

drawSprite(portrait, high, ...sourceRect, ...placement);
assert.deepEqual(calls.at(-1), [high, ...sourceRect, ...placement]);

for (let frame = 0; frame < 40; frame++) {
  drawSprite(combat, high, frame, 0, 80, 110, 0, 0, 200, 250);
}
const report = spriteDensityReport();
assert.ok(report.bytes <= report.limit);
assert.ok(report.entries < 40 && report.hits > 0);
console.log('PASS common street and combat sprite density, unchanged placement, cache reuse and bounded memory');
