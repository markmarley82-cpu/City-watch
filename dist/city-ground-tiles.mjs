// Ground (cobbles, paving, river banks) in tiles for phones (Mark, 29 Nov 2026: half-second stalls in
// city-footways while walking). The old GroundFrameCache repainted the whole surface around the
// officer every time another ground picture finished loading. Here the ground is kept as 512 px
// tiles: a new picture only marks tiles out of date, and they are refreshed one per frame while the
// old copy stays on screen. Walking paints at most one new tile per frame, one ring ahead.
// Same draw() arguments as GroundFrameCache, so city.mjs can use either.
export class GroundTiles {
  constructor({createCanvas = () => document.createElement('canvas'), tilePixels = 512, maxTiles = 24, refreshMS = 400} = {}) {
    this.createCanvas = createCanvas; this.P = tilePixels; this.maxTiles = maxTiles; this.refreshMS = refreshMS; this.lastStale = -Infinity;
    this.tiles = new Map(); this.density = null;
    this.paints = 0; this.stale = 0; this.missingPaints = 0; this.reuses = 0; this.evictions = 0;
  }
  paintTile(t, paint) {
    const P = this.P, d = this.density, c = t.c || (t.c = this.createCanvas());
    if (c.width !== P) c.width = P;
    if (c.height !== P) c.height = P;
    const g = c.getContext('2d');
    g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, P, P); g.save();
    try { g.setTransform(d, 0, 0, d, -t.x * d, -t.y * d); paint(g, [t.x - 8, t.y - 8, t.x + t.size + 8, t.y + t.size + 8]); }
    finally { g.restore(); }
    this.paints++;
  }
  draw(ctx, {camera, zoom, width, height, pixelRatio = 1, version, paint, now = performance.now()}) {
    const density = Math.max(.25, pixelRatio * zoom);
    if (density !== this.density) { this.dispose(); this.density = density; }
    const size = this.P / density, current = version();
    const halfW = width / (2 * zoom), halfH = height / (2 * zoom);
    const ix0 = Math.floor((camera.x - halfW) / size), ix1 = Math.floor((camera.x + halfW) / size);
    const iy0 = Math.floor((camera.y - halfH) / size), iy1 = Math.floor((camera.y + halfH) / size);
    const keep = new Set(), visible = [];
    // Streaming pictures change the ground version many times a second; refresh stale tiles at most
    // every refreshMS so the phone is not repainting ground continuously.
    let staleDone = now - this.lastStale < this.refreshMS, painted = false;
    for (let iy = iy0; iy <= iy1; iy++) for (let ix = ix0; ix <= ix1; ix++) {
      const id = ix + ':' + iy; keep.add(id);
      let t = this.tiles.get(id);
      if (!t) { t = {x: ix * size, y: iy * size, size, c: null, version: null, used: now}; this.tiles.set(id, t); }
      t.used = now;
      // A visible tile with nothing in it must be painted now (otherwise the street would be blank).
      if (!t.c) { this.paintTile(t, paint); t.version = current; painted = true; this.missingPaints++; }
      else if (t.version !== current) {
        if (!staleDone) { this.paintTile(t, paint); t.version = current; staleDone = true; painted = true; this.lastStale = now; this.stale++; }
      } else this.reuses++;
      visible.push(t);
    }
    // Paint one tile of the ring around the screen ahead of time, if nothing else was painted.
    if (!painted) {
      outer: for (let iy = iy0 - 1; iy <= iy1 + 1; iy++) for (let ix = ix0 - 1; ix <= ix1 + 1; ix++) {
        if (iy >= iy0 && iy <= iy1 && ix >= ix0 && ix <= ix1) continue;
        const id = ix + ':' + iy; keep.add(id);
        let t = this.tiles.get(id);
        if (!t) { t = {x: ix * size, y: iy * size, size, c: null, version: null, used: now}; this.tiles.set(id, t); }
        t.used = now;
        if (!t.c) { this.paintTile(t, paint); t.version = current; break outer; }
      }
    }
    if (this.tiles.size > this.maxTiles) {
      const old = [...this.tiles].filter(([k]) => !keep.has(k)).sort((a, b) => a[1].used - b[1].used);
      for (const [k, t] of old) { if (this.tiles.size <= this.maxTiles) break; if (t.c) t.c.width = t.c.height = 1; this.tiles.delete(k); this.evictions++; }
    }
    for (const t of visible) if (t.c) ctx.drawImage(t.c, 0, 0, this.P, this.P, t.x, t.y, size, size);
    this.copiedPixels = visible.length * this.P * this.P;
  }
  report() {
    return {tiled: true, tiles: this.tiles.size, paints: this.paints, missingPaints: this.missingPaints, stale: this.stale, reuses: this.reuses,
      evictions: this.evictions, rebuilds: this.paints, scrolls: 0, edgeRebuilds: this.missingPaints, contentRebuilds: this.stale,
      copiedPixels: this.copiedPixels || 0, retainedPixels: this.tiles.size * this.P * this.P, decodedMiB: this.tiles.size * this.P * this.P * 4 / 1048576, maxMiB: this.maxTiles * this.P * this.P * 4 / 1048576};
  }
  dispose() { for (const t of this.tiles.values()) if (t.c) t.c.width = t.c.height = 1; this.tiles.clear(); }
}
