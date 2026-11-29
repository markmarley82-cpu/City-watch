// Ready-made scenery tiles for phones (Mark, 29 Nov 2026: "I was playing better looking games in 2000").
// Like Baldur's Gate: buildings are painted once into square tiles, and each frame lays down a few tiles
// instead of drawing every building separately. Anything that changes stays live: people, carts, bridge
// parts, buildings that are fading or cut away, and any building standing in front of something live.
// A tile is re-painted only when what it contains changes (a building starts or stops fading, a painting
// finishes loading, night deepens, the zoom changes). At most one tile is painted per frame; until every
// visible tile is ready the frame is drawn the old way, so nothing is ever missing.
export function createSceneTiles({createCanvas = () => document.createElement('canvas'), query, ready, order, paint,
  tilePixels = 512, margin = 2, maxTiles = 18} = {}) {
  const tiles = new Map(); // key "ix:iy" -> {c, key, x, y, size, used}
  let bakes = 0, reuses = 0, fallbacks = 0, evictions = 0, lastBakeMs = 0;
  const overlaps = (a, b) => a[0] < b[0] + b[2] && a[0] + a[2] > b[0] && a[1] < b[1] + b[3] && a[1] + a[3] > b[1];

  // What a tile should contain right now, in depth order.
  function contents(box, isStatic) {
    const found = query([box[0], box[1], box[0] + box[2], box[1] + box[3]], 0)
      .filter(o => overlaps(o.bounds, box) && isStatic(o) && ready(o));
    return found.sort(order);
  }
  function bake(entry, objects, density) {
    const t0 = performance.now(), P = tilePixels, c = entry.c || createCanvas();
    if (c.width !== P + 2 * margin) c.width = P + 2 * margin;
    if (c.height !== P + 2 * margin) c.height = P + 2 * margin;
    const g = c.getContext('2d');
    g.setTransform(1, 0, 0, 1, 0, 0);
    g.clearRect(0, 0, c.width, c.height);
    // Scene units -> tile pixels, with a small margin so neighbouring tiles join without seams.
    g.setTransform(density, 0, 0, density, margin - entry.x * density, margin - entry.y * density);
    const pad = margin / density;
    // Lighting normally crops to the camera. A cached tile must instead contain
    // its entire area, including pixels that will enter view on a later frame.
    paint(g, objects, [entry.x - pad, entry.y - pad, entry.x + entry.size + pad, entry.y + entry.size + pad]);
    g.setTransform(1, 0, 0, 1, 0, 0);
    entry.c = c;
    bakes++;
    lastBakeMs = performance.now() - t0;
  }
  function evict(keep) {
    if (tiles.size <= maxTiles) return;
    const old = [...tiles].filter(([k]) => !keep.has(k)).sort((a, b) => a[1].used - b[1].used);
    for (const [k, e] of old) { if (tiles.size <= maxTiles) break; if (e.c) e.c.width = e.c.height = 1; tiles.delete(k); evictions++; }
  }
  // Returns the tiles to draw, or null if this frame must be drawn the old way.
  function frame({camera, zoom, width, height, pixelRatio, night, isStatic, now = performance.now()}) {
    const density = Math.max(.25, pixelRatio * zoom), size = tilePixels / density;
    const halfW = width / (2 * zoom), halfH = height / (2 * zoom);
    const left = camera.x - halfW, top = camera.y - halfH, right = camera.x + halfW, bottom = camera.y + halfH;
    const ix0 = Math.floor(left / size), ix1 = Math.floor(right / size), iy0 = Math.floor(top / size), iy1 = Math.floor(bottom / size);
    const want = [], keep = new Set();
    let baked = false, missing = false;
    const visit = (ix, iy, visible) => {
      const id = ix + ':' + iy; keep.add(id);
      const x = ix * size, y = iy * size, pad = margin / density, box = [x - pad, y - pad, size + 2 * pad, size + 2 * pad];
      const objects = contents(box, isStatic);
      const key = density.toFixed(4) + '|' + night + '|' + objects.map(o => o.id).join(',');
      let entry = tiles.get(id);
      if (!entry) { entry = {c: null, key: null, x, y, size, used: now}; tiles.set(id, entry); }
      entry.used = now;
      if (entry.key !== key || entry.size !== size || entry.x !== x || entry.y !== y) {
        if (!baked) { entry.x = x; entry.y = y; entry.size = size; bake(entry, objects, density); entry.key = key; baked = true; }
        else if (visible) missing = true;
      } else if (visible) reuses++;
      if (visible) want.push(entry);
    };
    for (let iy = iy0; iy <= iy1; iy++) for (let ix = ix0; ix <= ix1; ix++) visit(ix, iy, true);
    // Reserve only the nearest part of the surrounding ring that fits the cache.
    // Protect the whole selection before baking: otherwise prefetch can evict a
    // tile that it will request again on the next frame. Visible tiles take priority
    // even on a viewport that needs more tiles than the configured budget.
    const ahead = [];
    for (let iy = iy0 - 1; iy <= iy1 + 1; iy++) for (let ix = ix0 - 1; ix <= ix1 + 1; ix++) {
      if (iy >= iy0 && iy <= iy1 && ix >= ix0 && ix <= ix1) continue;
      ahead.push({ix, iy, distance: ((ix + .5) * size - camera.x) ** 2 + ((iy + .5) * size - camera.y) ** 2});
    }
    ahead.sort((a, b) => a.distance - b.distance);
    const prefetch = ahead.slice(0, Math.max(0, maxTiles - want.length));
    for (const {ix, iy} of prefetch) keep.add(ix + ':' + iy);
    // At most one tile is painted per frame, after all visible tiles are ready.
    if (!missing && !baked) {
      for (const {ix, iy} of prefetch) {
        visit(ix, iy, false); if (baked) break;
      }
    }
    evict(keep);
    if (missing) { fallbacks++; return null; }
    return {tiles: want, margin, pixels: tilePixels};
  }
  function draw(g, state) {
    for (const t of state.tiles) g.drawImage(t.c, state.margin, state.margin, state.pixels, state.pixels, t.x, t.y, t.size, t.size);
  }
  return {frame, draw, overlaps,
    report: () => ({tiles: tiles.size, maxTiles, bakes, reuses, fallbacks, evictions, lastBakeMs: Math.round(lastBakeMs), MiB: tiles.size * (tilePixels + 2 * margin) ** 2 * 4 / 1048576}),
    dispose() { for (const e of tiles.values()) if (e.c) e.c.width = e.c.height = 1; tiles.clear(); }};
}
