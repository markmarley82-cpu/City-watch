#!/usr/bin/env python3
"""After godot-city-convert: work out where you can walk in each district, keep
only doors you can reach, and write data/city-index.json so the game can hand
you from one district to the next as you walk (they share one set of squares).
  python3 tools/godot-city-link.py <capture>/world.json godot"""
import json, sys
from collections import deque
world, godot = sys.argv[1], sys.argv[2]
w = json.load(open(world))
walk = set(tuple(map(int, k.split(','))) for k in w['walk'])
import os
CENTRES = {k: tuple(v) for k, v in json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'godot-districts.json'))).items() if os.path.exists(f'{godot}/data/city-{k}.json')}
maps = {n: json.load(open(f'{godot}/data/city-{n}.json')) for n in CENTRES}
sets = {n: set(map(tuple, m['walk'])) for n, m in maps.items()}
# ---- Where you can walk: every street square of the browser city whose screenful
# of ground is painted. The camera stops at the edge of the painted ground, so a
# square is fine as long as the view from it (held inside the bounds) has no hole.
import numpy as np
from PIL import Image
HX, HY, S = 690, 390, 8
def solid_walk(n, m):
    gx0, gy0, gx1, gy1 = m['bounds']
    W, H = (gx1 - gx0) // S + 1, (gy1 - gy0) // S + 1
    mask = np.zeros((H, W), bool)
    for t in m['ground']:
        im = Image.open(os.path.join(godot, t['file'].replace('res://', ''))).getchannel('A')
        im = im.resize((max(1, im.width // S), max(1, im.height // S)), Image.BOX)
        x, y = int(t['x'] - gx0) // S, int(t['y'] - gy0) // S
        a = np.array(im) > 215
        mask[y:y + a.shape[0], x:x + a.shape[1]] |= a[:H - y, :W - x]
    sat = np.pad(mask.astype(np.int32).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    out = []
    for (cx, cy) in walk:
        x, y = 28 * (cx - cy), 14 * (cx + cy)
        if not (gx0 + 40 <= x <= gx1 - 40 and gy0 + 60 <= y <= gy1 - 30): continue
        if not mask[(y - gy0) // S, (x - gx0) // S]: continue
        vx = min(max(x, gx0 + HX), gx1 - HX); vy = min(max(y, gy0 + HY), gy1 - HY)
        x0, x1 = max(0, (vx - HX - gx0) // S), min(W, (vx + HX - gx0) // S)
        y0, y1 = max(0, (vy - HY - gy0) // S), min(H, (vy + HY - gy0) // S)
        full = sat[y1, x1] - sat[y0, x1] - sat[y1, x0] + sat[y0, x0]
        if full >= 0.997 * (x1 - x0) * (y1 - y0): out.append((cx, cy))
    return set(out)
import os
for n in maps:
    before = len(sets[n]); sets[n] = solid_walk(n, maps[n]); print(n, 'walkable', before, '->', len(sets[n]))

import re
def tidy(name):
    """Plain names for the survey's working titles."""
    name = re.sub(r'^Grade \d lodging.*$', 'Lodging house', name)
    name = re.sub(r'^Unnamed infill premises$', 'Shuttered premises', name)
    name = re.sub(r'^Unnamed ', '', name)
    return name[:1].upper() + name[1:]
# Stitch pinholes: a street square no district claimed, sitting between two squares
# that are claimed (the seam between two views), goes to one of its neighbours.
owner = {}
for n in sets:
    for c in sets[n]: owner.setdefault(c, n)
stitched = 0
for c in sorted(walk):
    if c in owner: continue
    for a, b in (((1, 0), (-1, 0)), ((0, 1), (0, -1))):
        p, q2 = (c[0] + a[0], c[1] + a[1]), (c[0] + b[0], c[1] + b[1])
        if p in owner and q2 in owner:
            sets[owner[p]].add(c); stitched += 1
            break
print('pinholes stitched', stitched)
# Keep only streets you can reach on foot from the Watch House, through any district.
union = set().union(*sets.values())
reach = {(126, 132)}; q = deque(reach)
while q:
    c = q.popleft()
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        x = (c[0] + dx, c[1] + dy)
        if x in union and x not in reach: reach.add(x); q.append(x)
print('street squares in the browser city', len(walk), '· walkable here', len(union), '· reachable from the Watch House', len(reach))
for n, m in maps.items():
    best = sets[n] & reach
    if not best: best = sets[n]
    sets[n] = best
    m['walk'] = sorted(best)
    # Doors: stand on the nearest reachable square, within eight squares, or drop the door.
    doors = []
    for d in m['doors']:
        cx, cy = d.get('door', d['cell'])
        near = min(best, key=lambda c: (c[0] - cx) ** 2 + (c[1] - cy) ** 2)
        if (near[0] - cx) ** 2 + (near[1] - cy) ** 2 <= 64:
            d.setdefault('door', [cx, cy]); d['cell'] = list(near); d['name'] = tidy(d['name']); doors.append(d)
    m['doors'] = doors
    m['exits'] = []
# Street-lamp light points (for night): the iron post fixture, plain or mirrored.
for n, m in maps.items():
    lights = []
    for sp in m['sprites']:
        sx, sy, sw, sh = sp['src']; dx, dy, dw, dh = sp['dst']
        if (sw, sh) == (68, 102):
            lx = 23.5 if 'canvas-55a355c2161d' in sp['tex'] else 44.5
            lights.append([round(dx + lx * dw / 68, 1), round(dy + 32 * dh / 102, 1)])
        elif 'lantern' in sp['tex'] or 'lamp' in sp['tex']:
            lights.append([round(dx + dw / 2, 1), round(dy + dh * 0.18, 1)])
    m['lights'] = lights
index = {'areas': {}, 'links': {}}
for n, m in maps.items():
    json.dump(m, open(f'{godot}/data/city-{n}.json', 'w'))
    cx, cy = CENTRES[n]
    index['areas'][n] = {'bounds': m['bounds'], 'centre': list(min(sets[n], key=lambda c: (c[0] - cx) ** 2 + (c[1] - cy) ** 2)),
                         'walk': m['walk'], 'doors': [{'id': d['id'], 'name': d['name'], 'cell': d['cell']} for d in m['doors']]}
    index['links'][n] = sorted(o for o in maps if o != n and len(sets[n] & sets[o]) >= 30)
    print(n, len(m['walk']), 'squares', len(m['doors']), 'doors', index['links'][n])
json.dump(index, open(f'{godot}/data/city-index.json', 'w'))
