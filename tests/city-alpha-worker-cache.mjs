import assert from 'node:assert/strict';
import {createAlphaCache} from '../dist/city-alpha-cache.mjs';

// Exercise the main-thread worker consumer without canvas readbacks or network.
globalThis.location = {search: '?alphaworker=1', href: 'https://example.test/City-watch/'};
const workers = [];
globalThis.Worker = class {
  constructor() { this.requests = []; workers.push(this); }
  postMessage(message) { this.requests.push(message); }
};
function loaded(width, height, alpha) {
  const cache = createAlphaCache({createCanvas() { throw Error('Worker mode must not read canvas pixels'); }});
  const pixels = cache.pixels({width, height, src: 'https://example.test/house.webp'});
  assert.equal(pixels.sample(0, 0), 0, 'pending outlines leave actors drawable');
  const worker = workers.at(-1), request = worker.requests[0];
  assert.equal(alpha.length, request.width * request.height);
  worker.onmessage({data: {id: request.id, alpha: new Uint8Array(alpha)}});
  return {cache, pixels};
}

{
  const {cache, pixels} = loaded(8, 8, [255, 0, 0, 255]);
  assert.equal(pixels.sample(4, 3), 0);
  assert.equal(pixels.sample(3, 4), 0);
  assert.equal(pixels.coversCachedOpaqueRect(3, 3, 5, 5), false,
    'a rectangle crossing four alpha cells must check both off-diagonal cells');
  assert.equal(pixels.coversCachedOpaqueRect(0, 0, 4, 4), true);
  assert.equal(pixels.coversCachedOpaqueRect(4, 4, 8, 8), true);
  assert.equal(pixels.coversCachedOpaqueRect(3.9, 3.9, 4.1, 4.1), false);
  for (const rect of [[-1, 0, 1, 1], [0, -1, 1, 1], [0, 0, 9, 1], [0, 0, 1, 9], [1, 1, 1, 2]]) {
    assert.equal(pixels.coversCachedOpaqueRect(...rect), false);
  }
  cache.dispose();
}
{
  // A 9px-wide image becomes 3 alpha columns, so each column spans 3px.
  // Assuming a fixed 4px stride shifts both cutaway samples and culling.
  const {cache, pixels} = loaded(9, 5, [255, 0, 255, 255, 0, 255]);
  assert.equal(pixels.sample(3, 0), 0, 'sample follows the actual resized-image ratio');
  assert.equal(pixels.sample(6, 4), 1);
  assert.equal(pixels.coversCachedOpaqueRect(2, 0, 4, 2), false);
  assert.equal(pixels.coversCachedOpaqueRect(6, 0, 9, 5), true);
  cache.dispose();
}
console.log('PASS worker alpha coverage across cell boundaries and non-multiple-of-four image sizes');
