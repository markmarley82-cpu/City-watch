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
let indexPromise = null;
const wholePacks = new Map();

// A short log of anything that went wrong, readable at play/__jam-log (shown on the game's error screen).
const log = [];
function note(msg) { log.push(new Date().toISOString().slice(11, 19) + ' ' + msg); if (log.length > 40) log.shift(); }

// At most a few requests to the host at once: the game asks for ~1,500 files at startup, and a
// file host may turn some away if they all arrive together.
const MAX = 6; let active = 0; const waiting = [];
function slot() { return new Promise(res => { if (active < MAX) { active++; res(); } else waiting.push(res); }); }
function release() { const next = waiting.shift(); if (next) next(); else active--; }
async function net(url, init) { await slot(); try { return await fetch(url, init); } finally { release(); } }
const sleep = ms => new Promise(r => setTimeout(r, ms));

// Hosts differ: some refuse query strings. Busy answers (429, 5xx) and network errors are retried
// with a growing pause; a refusal (4xx) is not.
let useQuery = true;
async function fetchFile(name, init) {
  let last = null;
  for (let attempt = 0; attempt < 6; attempt++) {
    const urls = useQuery ? [name + '?b=' + BUILD, name] : [name];
    let retry = false;
    for (const url of urls) {
      let r;
      try { r = await net(base + url, init); }
      catch (e) { last = Object.assign(new Error(url + ': ' + (e && e.message || e)), { status: 0 }); retry = true; break; }
      if (r.ok) return r;
      last = Object.assign(new Error(url + ' answered ' + r.status), { status: r.status });
      if (r.status === 429 || r.status >= 500) { retry = true; break; }
      if (url !== name && r.status >= 400 && r.status < 500) { useQuery = false; continue; }
      throw last;
    }
    if (!retry) break;
    note('retrying ' + name + ' (' + last.message + ')');
    await sleep(300 * 2 ** attempt);
  }
  throw last;
}
function loadIndex() {
  return indexPromise ||= fetchFile('packs/index.json', { cache: 'no-cache' }).then(r => r.json())
    .catch(e => { indexPromise = null; note('pack index: ' + e.message); throw new Error('pack index: ' + e.message); });
}

// Byte ranges are tried once first; only a host that answers a range with the whole file, or refuses
// ranges outright, switches to fetching each whole pack (once) and slicing it.
let rangeMode = null, rangeProbe = null;
async function rangeFetch(name, offset, length, pack) {
  let r;
  try { r = await fetchFile(name, { headers: { Range: 'bytes=' + offset + '-' + (offset + length - 1) } }); }
  catch (e) {
    if ([400, 403, 416].includes(e.status)) { if (rangeMode !== false) note('ranges refused (' + e.status + '): whole packs'); rangeMode = false; return null; }
    throw e;
  }
  if (r.status === 206) { rangeMode = true; return r.arrayBuffer(); }
  if (rangeMode !== false) note('ranges ignored: whole packs');
  rangeMode = false;
  if (!wholePacks.has(pack)) wholePacks.set(pack, r.arrayBuffer()); else r.body?.cancel();
  return null;
}
async function bytesFor(entry, index) {
  const [pack, offset, length] = entry;
  const name = 'packs/' + index.packs[pack];
  if (rangeMode === null) {
    if (!rangeProbe) {
      const first = rangeFetch(name, offset, length, pack);
      rangeProbe = first.then(() => {}, () => { rangeProbe = null; });
      const buf = await first; if (buf) return buf;
    } else await rangeProbe;
  }
  if (rangeMode !== false && !wholePacks.has(pack)) { const buf = await rangeFetch(name, offset, length, pack); if (buf) return buf; }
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
  if (path === '__jam-log') { e.respondWith(new Response(JSON.stringify({ build: BUILD, rangeMode, useQuery, log }, null, 1), { headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' } })); return; }
  e.respondWith(serve(r, path).catch(err => { note('could not load ' + path + ': ' + err.message); return new Response('City Watch could not load ' + path + ': ' + err.message, { status: 503, headers: { 'Content-Type': 'text/plain' } }); }));
});
