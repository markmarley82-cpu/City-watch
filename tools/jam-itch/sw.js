/* City Watch jam build for itch.io.
   itch.io allows at most 1000 files in a browser game, and the game has thousands.
   So the game files are packed into a few large "pack" files, and this service worker
   serves each file the game asks for (under play/) out of those packs. */
'use strict';
const BUILD = '__BUILD__';
const CACHE = 'cw-jam-' + BUILD;
const TYPES = {
  html: 'text/html; charset=utf-8', js: 'text/javascript; charset=utf-8', mjs: 'text/javascript; charset=utf-8',
  css: 'text/css; charset=utf-8', json: 'application/json; charset=utf-8', txt: 'text/plain; charset=utf-8',
  md: 'text/plain; charset=utf-8', svg: 'image/svg+xml', png: 'image/png', jpg: 'image/jpeg', jpeg: 'image/jpeg',
  webp: 'image/webp', avif: 'image/avif', gif: 'image/gif', ico: 'image/x-icon', mp3: 'audio/mpeg', ogg: 'audio/ogg',
  oga: 'audio/ogg', wav: 'audio/wav', m4a: 'audio/mp4', opus: 'audio/ogg', woff: 'font/woff', woff2: 'font/woff2',
  ttf: 'font/ttf', otf: 'font/otf', wasm: 'application/wasm', webmanifest: 'application/manifest+json',
  xml: 'application/xml', bin: 'application/octet-stream'
};
const base = new URL('./', self.location).href;
const playBase = base + 'play/';
let indexPromise = null, rangesWork = null;
const wholePacks = new Map();

// Hosts differ: some refuse query strings or byte ranges. Try the plain ways in turn and keep what works.
let useQuery = true;
async function fetchFile(name, init) {
  const tries = useQuery ? [name + '?b=' + BUILD, name] : [name];
  let last = null;
  for (const url of tries) {
    try {
      const r = await fetch(base + url, init);
      if (r.ok) { if (url === name) useQuery = false; return r; }
      last = new Error(url + ' answered ' + r.status);
    } catch (e) { last = new Error(url + ': ' + (e && e.message || e)); }
  }
  throw last;
}
function loadIndex() {
  return indexPromise ||= fetchFile('packs/index.json', { cache: 'no-cache' }).then(r => r.json())
    .catch(e => { indexPromise = null; throw new Error('pack index: ' + e.message); });
}

async function bytesFor(entry, index) {
  const [pack, offset, length] = entry;
  const name = 'packs/' + index.packs[pack];
  if (!wholePacks.has(pack) && rangesWork !== false) {
    try {
      const r = await fetchFile(name, { headers: { Range: 'bytes=' + offset + '-' + (offset + length - 1) } });
      if (r.status === 206) { rangesWork = true; return r.arrayBuffer(); }
      // The server sent the whole pack instead of the part: keep it and slice from it.
      wholePacks.set(pack, r.arrayBuffer()); rangesWork = false;
    } catch (e) { rangesWork = false; }
  }
  // Ranges refused: fetch the whole pack once, without a Range header.
  if (!wholePacks.has(pack)) wholePacks.set(pack, fetchFile(name).then(r => r.arrayBuffer()));
  try { return (await wholePacks.get(pack)).slice(offset, offset + length); }
  catch (e) { wholePacks.delete(pack); throw e; }
}

async function serve(request, path) {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(path);
  if (hit) return request.method === 'HEAD' ? new Response(null, { headers: hit.headers }) : ranged(request, hit);
  const index = await loadIndex();
  let entry = index.files[path];
  if (!entry && (path === '' || path.endsWith('/'))) { path += 'index.html'; entry = index.files[path]; }
  if (!entry) return new Response('Not found', { status: 404, headers: { 'Content-Type': 'text/plain' } });
  let body = await bytesFor(entry, index);
  // Text files are stored gzipped in the packs (itch.io serves the packs uncompressed).
  if (entry[3] === 1) body = await new Response(new Blob([body]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();
  const ext = path.slice(path.lastIndexOf('.') + 1).toLowerCase();
  const response = new Response(body, { status: 200, headers: { 'Content-Type': TYPES[ext] || 'application/octet-stream', 'Content-Length': String(body.byteLength) } });
  cache.put(path, response.clone()).catch(() => {});
  return request.method === 'HEAD' ? new Response(null, { headers: response.headers }) : ranged(request, response);
}
// Audio in Safari asks for byte ranges and needs a 206 answer.
async function ranged(request, response) {
  const m = /^bytes=(\d*)-(\d*)$/.exec(request.headers.get('Range') || '');
  if (!m) return response;
  const body = await response.arrayBuffer(), size = body.byteLength;
  let start = m[1] === '' ? Math.max(0, size - Number(m[2])) : Number(m[1]);
  let end = m[1] !== '' && m[2] !== '' ? Math.min(Number(m[2]), size - 1) : size - 1;
  if (start >= size || start > end) return new Response(null, { status: 416, headers: { 'Content-Range': 'bytes */' + size } });
  return new Response(body.slice(start, end + 1), { status: 206, headers: {
    'Content-Type': response.headers.get('Content-Type'), 'Content-Length': String(end - start + 1),
    'Content-Range': 'bytes ' + start + '-' + end + '/' + size, 'Accept-Ranges': 'bytes' } });
}

self.addEventListener('install', e => { self.skipWaiting(); e.waitUntil(loadIndex().catch(() => {})); });
self.addEventListener('activate', e => e.waitUntil((async () => {
  for (const key of await caches.keys()) if (key.startsWith('cw-jam-') && key !== CACHE) await caches.delete(key);
  await self.clients.claim();
})()));
self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET' && r.method !== 'HEAD') return;
  if (!r.url.startsWith(playBase)) return;
  let path = decodeURIComponent(new URL(r.url).pathname.slice(new URL(playBase).pathname.length));
  e.respondWith(serve(r, path).catch(err => new Response('City Watch could not load ' + path + ': ' + err.message, { status: 503, headers: { 'Content-Type': 'text/plain' } })));
});
