#!/usr/bin/env python3
"""Turns a browser-city capture (tools: capture-city) into Godot city data.

Input:  capture dir with frames.json (draws recorded on #city-scene), img/, world.json
Output: godot/assets/city/<name>/ground_<i>_<j>.webp tiles, sprite files,
        godot/data/city-<name>.json (sprites, walkable cells, doors).
World pixels follow the browser game: x = 28*(cx-cy), y = 14*(cx+cy).
"""
import json, os, sys, shutil, hashlib
from PIL import Image

cap, dist, godot, name = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
frames = json.load(open(os.path.join(cap, 'frames.json')))
world = json.load(open(os.path.join(cap, 'world.json')))
files = frames['files']
out_assets = os.path.join(godot, 'assets', 'city', name)
os.makedirs(out_assets, exist_ok=True)
TILE = 2048

def rkey(r): return tuple(round(v * 2) / 2 for v in r)

# ---- sprites: unique (source, destination) pairs
sprites = {}
grounds = []
for f in frames['frames']:
    for d in f['draws']:
        if d['kind'] == 'ground':
            grounds.append(d); continue
        if d['alpha'] < 0.99: continue          # see-through copies near the player
        k = (d['key'], rkey(d['dst']), rkey(d['src']))
        if k not in sprites: sprites[k] = d

# ---- ground mosaic
xs = [g['dst'][0] for g in grounds] + [g['dst'][0] + g['dst'][2] for g in grounds]
ys = [g['dst'][1] for g in grounds] + [g['dst'][1] + g['dst'][3] for g in grounds]
gx0, gy0, gx1, gy1 = int(min(xs)), int(min(ys)), int(max(xs)) + 1, int(max(ys)) + 1
mosaic = Image.new('RGBA', (gx1 - gx0, gy1 - gy0), (0, 0, 0, 0))
cache = {}
for g in grounds:
    if g['key'] not in cache: cache[g['key']] = Image.open(os.path.join(cap, files[g['key']]['file'])).convert('RGBA')
    sx, sy, sw, sh = g['src']; dx, dy, dw, dh = g['dst']
    piece = cache[g['key']].crop((int(sx), int(sy), int(sx + sw), int(sy + sh)))
    if (int(dw), int(dh)) != piece.size: piece = piece.resize((max(1, int(round(dw))), max(1, int(round(dh)))))
    mosaic.alpha_composite(piece, (int(round(dx - gx0)), int(round(dy - gy0))))
tiles = []
for j in range(0, mosaic.height, TILE):
    for i in range(0, mosaic.width, TILE):
        t = mosaic.crop((i, j, min(i + TILE, mosaic.width), min(j + TILE, mosaic.height)))
        if t.getbbox() is None: continue
        fn = f'ground_{i // TILE}_{j // TILE}.webp'
        t.save(os.path.join(out_assets, fn), quality=90)
        tiles.append({'file': f'res://assets/city/{name}/{fn}', 'x': gx0 + i, 'y': gy0 + j})

# ---- sprite images (copied once each)
out_sprites = []
copied = {}
for (key, dst, src), d in sprites.items():
    if key not in copied:
        if key.startswith('url:'):
            rel = key[4:]
            srcpath = os.path.join(dist, rel)
            if not os.path.exists(srcpath): continue
            ext = os.path.splitext(rel)[1]
            fn = 'u-' + hashlib.sha1(rel.encode()).hexdigest()[:12] + ext
            if ext == '.avif':   # Godot can't load AVIF: convert to lossless WebP
                fn = fn[:-5] + '.webp'
                Image.open(srcpath).save(os.path.join(out_assets, fn), lossless=True)
            else:
                shutil.copy(srcpath, os.path.join(out_assets, fn))
        else:
            fn = os.path.basename(files[key]['file'])
            shutil.copy(os.path.join(cap, files[key]['file']), os.path.join(out_assets, fn))
        copied[key] = f'res://assets/city/{name}/{fn}'
    w, h = d['src'][2], d['src'][3]
    flat = (w > 1.6 * h and h < 700) or 'bridge' in key
    out_sprites.append({'tex': copied[key], 'src': d['src'], 'dst': d['dst'], 'flat': flat, 'order': d['order']})

# ---- walkable cells inside the captured ground
def to_world(cx, cy): return 28 * (cx - cy), 14 * (cx + cy)
# Keep only squares well inside the captured ground, so the camera never shows
# the empty edge: the ground must be solid for MX px left/right and MY px up/down.
import numpy as np
MX, MY, S = 600, 340, 16
small = np.array(mosaic.getchannel('A').resize((max(1, mosaic.width // S), max(1, mosaic.height // S)))) > 200
rx, ry = MX // S, MY // S
pad = np.pad(small, ((ry, ry), (rx, rx)), constant_values=False)
# A rectangle is solid if its summed-area count is full.
sat = np.pad(pad.astype(np.int32).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
h, w = small.shape
total = sat[2 * ry + 1:2 * ry + 1 + h, 2 * rx + 1:2 * rx + 1 + w] - sat[:h, 2 * rx + 1:2 * rx + 1 + w] - sat[2 * ry + 1:2 * ry + 1 + h, :w] + sat[:h, :w]
inside = total == (2 * ry + 1) * (2 * rx + 1)
walk = []
for k in world['walk']:
    cx, cy = map(int, k.split(','))
    x, y = to_world(cx, cy)
    px, py = int((x - gx0) // S), int((y - gy0) // S)
    if 0 <= px < w and 0 <= py < h and inside[py, px]:
        walk.append([cx, cy])
doors = []
for d in world['doors']:
    cx, cy = d['position']
    x, y = to_world(cx, cy)
    if gx0 <= x <= gx1 and gy0 <= y <= gy1: doors.append({'id': d['id'], 'name': d['name'], 'cell': [cx, cy]})
json.dump({'name': name, 'ground': tiles, 'bounds': [gx0, gy0, gx1, gy1], 'sprites': out_sprites, 'walk': walk, 'doors': doors},
          open(os.path.join(godot, 'data', f'city-{name}.json'), 'w'))
print(f'ground {mosaic.size} in {len(tiles)} tiles, {len(out_sprites)} sprites from {len(copied)} images, {len(walk)} walkable cells, {len(doors)} doors')
