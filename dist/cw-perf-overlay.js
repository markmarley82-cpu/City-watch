/* Phone speed meter (25 Nov 2026). Off unless the page address has ?perf=1.
   Shows how often the browser gives the game a frame, how often the city is
   actually painted, the worst stall in the last 5 seconds, how many stalls there
   were, and how much painting memory is held. A screenshot of it tells us where
   the lag is on a real phone. It changes nothing in the game. */
(function () {
  'use strict';
  let on = false;
  let deep = false;
  try { const v = new URLSearchParams(location.search).get('perf'); on = v === '1' || v === '2'; deep = v === '2'; } catch (e) { return; }
  if (!on) return;
  // ?perf=2 (29 Nov 2026): also time every timer, animation-frame and event callback, and name the
  // slowest ones. Whatever is left of a stall after that is the browser itself (drawing, decoding
  // pictures, freeing memory), which the meter shows as "browser".
  const slow = []; // [time, ms, label]
  let jsInFrame = 0;
  if (deep) {
    const labels = new WeakMap();
    const label = (fn, kind) => {
      if (typeof fn !== 'function') return kind;
      let l = labels.get(fn);
      if (l) return l;
      let where = '';
      try { const line = (new Error().stack || '').split('\n').find(x => /\.m?js/.test(x) && !/cw-perf-overlay/.test(x)) || ''; const m = line.match(/([\w.-]+\.m?js)[^:]*:(\d+)/); if (m) where = m[1] + ':' + m[2]; } catch (e) {}
      l = kind + ' ' + (fn.name || 'anon') + (where ? ' @' + where : '');
      labels.set(fn, l);
      return l;
    };
    const timed = (fn, l) => function () {
      const t0 = performance.now();
      try { return fn.apply(this, arguments); }
      finally { const d = performance.now() - t0; jsInFrame += d; if (d > 30) slow.push([t0, d, l]); }
    };
    const raf = window.requestAnimationFrame.bind(window);
    window.requestAnimationFrame = function (fn) { return raf(timed(fn, label(fn, 'frame'))); };
    for (const name of ['setTimeout', 'setInterval']) {
      const orig = window[name].bind(window);
      window[name] = function (fn) { const args = [...arguments]; if (typeof fn === 'function') args[0] = timed(fn, label(fn, name === 'setTimeout' ? 'timer' : 'repeat')); return orig(...args); };
    }
    const add = EventTarget.prototype.addEventListener, wrapped = new WeakMap();
    EventTarget.prototype.addEventListener = function (type, fn, opt) {
      if (typeof fn !== 'function') return add.call(this, type, fn, opt);
      let w = wrapped.get(fn); if (!w) { w = timed(fn, label(fn, 'on' + type)); wrapped.set(fn, w); }
      return add.call(this, type, w, opt);
    };
    // Time every canvas drawing call; name the slow ones by what was drawn and who drew it.
    const C2D = window.CanvasRenderingContext2D && CanvasRenderingContext2D.prototype;
    const caller = () => { try { const line = (new Error().stack || '').split('\n').slice(2).find(x => /\.m?js/.test(x) && !/cw-perf-overlay|city-image-diagnostics/.test(x)) || ''; const m = line.match(/([\w.-]+\.m?js)[^:]*:(\d+)/); return m ? m[1] + ':' + m[2] : '?'; } catch (e) { return '?'; } };
    const kind = im => { if (!im) return '?'; const n = im.constructor && im.constructor.name || 'img'; const w = im.naturalWidth || im.width || 0, h = im.naturalHeight || im.height || 0; return (n === 'HTMLImageElement' ? 'img' : n === 'HTMLCanvasElement' ? 'canvas' : n === 'ImageBitmap' ? 'bitmap' : n === 'OffscreenCanvas' ? 'offscreen' : n) + ' ' + w + 'x' + h; };
    if (C2D) for (const name of ['drawImage', 'getImageData', 'putImageData', 'fill', 'stroke', 'fillRect']) {
      const orig = C2D[name];
      if (typeof orig !== 'function') continue;
      C2D[name] = function () {
        const t0 = performance.now();
        try { return orig.apply(this, arguments); }
        finally { const d = performance.now() - t0; if (d > 15) slow.push([t0, d, name + ' ' + (name === 'drawImage' ? kind(arguments[0]) + ' ' : '') + '@' + caller()]); }
      };
    }
    const remove = EventTarget.prototype.removeEventListener;
    EventTarget.prototype.removeEventListener = function (type, fn, opt) { return remove.call(this, type, (typeof fn === 'function' && wrapped.get(fn)) || fn, opt); };
  }
  const box = document.createElement('div');
  box.id = 'cw-perf-overlay';
  box.setAttribute('aria-hidden', 'true');
  box.style.cssText = 'position:fixed;z-index:2147483647;left:50%;transform:translateX(-50%);top:calc(env(safe-area-inset-top) + 4px);' +
    'padding:4px 8px;border-radius:4px;background:#000c;color:#eee;font:11px/1.35 ui-monospace,Menlo,monospace;white-space:pre;pointer-events:none';
  const start = () => document.body.append(box);
  if (document.body) start(); else document.addEventListener('DOMContentLoaded', start);

  const gaps = []; // [time, gap ms]
  let last = 0, frames = 0, lastPainted = null, paintRate = 0, lastReport = 0, mem = '', walking = '';
  function report(now) {
    let r = null;
    try { r = window.CWRebuiltCity && window.CWRebuiltCity.report(); } catch (e) { r = null; }
    const pb = r && r.phoneBudget, d = r && r.imageDensity;
    if (pb && typeof pb.painted === 'number') {
      if (lastPainted !== null) paintRate = (pb.painted - lastPainted) * 1000 / (now - lastReport);
      lastPainted = pb.painted;
    }
    mem = d ? 'pictures ' + Math.round(d.residentMiB || 0) + ' MB' + (d.pending ? ' · loading ' + d.pending : '') : '';
    try { const st = JSON.parse(document.getElementById('city-scene')?.dataset.sceneTiles || 'null'); if (st && st.on) mem += ' · tiles ' + (st.frame?.tiled ? 'on' : 'building') + ' (' + st.tiles + ', live ' + (st.frame?.live ?? '-') + ')'; } catch (e) {}
    try { walking = window.CWP21City && window.CWP21City.isNavigating() ? ' · walking' : ''; } catch (e) { walking = ''; }
  }
  let worstGap = [0, 0, 0];
  function tick(now) {
    if (last) { gaps.push([now, now - last]); if (deep && now - last > 200) worstGap = [now, now - last, jsInFrame]; }
    jsInFrame = 0;
    last = now; frames++;
    while (gaps.length && now - gaps[0][0] > 5000) gaps.shift();
    if (now - lastReport > 1000) {
      report(now);
      const span = gaps.length ? (now - gaps[0][0]) / 1000 : 1;
      const fps = gaps.length / Math.max(0.5, span);
      const worst = gaps.reduce((m, g) => Math.max(m, g[1]), 0);
      const stalls = gaps.filter(g => g[1] > 50).length;
      box.textContent = 'frames ' + fps.toFixed(0) + '/s · painted ' + (paintRate ? paintRate.toFixed(0) : '–') + '/s' + walking +
        '\nworst stall ' + Math.round(worst) + ' ms · stalls >50ms: ' + stalls + ' (5 s)' + (mem ? '\n' + mem : '') + (deep ? deepText(now) : '');
      lastReport = now;
    }
    requestAnimationFrame(tick);
  }
  function deepText(now) {
    while (slow.length && now - slow[0][0] > 5000) slow.shift();
    const top = {};
    for (const [, d, l] of slow) top[l] = Math.max(top[l] || 0, d);
    const rows = Object.entries(top).sort((a, b) => b[1] - a[1]).slice(0, 6).map(([l, d]) => Math.round(d) + ' ms ' + l.slice(0, 52));
    const g = now - worstGap[0] < 5000 ? '\nlast big stall ' + Math.round(worstGap[1]) + ' ms: code ' + Math.round(worstGap[2]) + ' ms, browser ' + Math.round(worstGap[1] - worstGap[2]) + ' ms' : '';
    return g + (rows.length ? '\n' + rows.join('\n') : '\nno slow code');
  }
  requestAnimationFrame(tick);
})();
