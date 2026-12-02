#!/usr/bin/env python3
"""After godot-city-convert: keep only doors you can reach, and join the
districts with walk-on exits along the browser city's real streets.
  python3 tools/godot-city-link.py <capture>/world.json godot"""
import json, sys
from collections import deque
world, godot = sys.argv[1], sys.argv[2]
w = json.load(open(world))
walk = set(tuple(map(int, k.split(','))) for k in w['walk'])
CENTRES = {'watch-square': (126, 132), 'centre': (115, 245), 'hidepark': (150, 66), 'shades': (62, 250), 'south': (102, 292), 'northwest': (80, 58), 'east': (172, 250)}
LABEL = {'watch-square': 'Watch Square', 'centre': 'the city centre', 'hidepark': 'Hide Park', 'shades': 'the Shades', 'south': 'the Temple and the guild yards', 'northwest': 'Lantern Row and the Old Crypt', 'east': 'the University quarter'}
LINKS = [('watch-square', 'centre'), ('watch-square', 'hidepark'), ('centre', 'shades'), ('centre', 'south'), ('hidepark', 'northwest'), ('centre', 'east')]
maps = {n: json.load(open(f'{godot}/data/city-{n}.json')) for n in CENTRES}
sets = {n: set(map(tuple, m['walk'])) for n, m in maps.items()}
for n, m in maps.items():
    m['doors'] = [d for d in m['doors'] if any((d['cell'][0] + dx, d['cell'][1] + dy) in sets[n] for dx in range(-3, 4) for dy in range(-3, 4))]
    m['exits'] = []
def bfs(a, b):
    prev = {a: None}; q = deque([a])
    while q:
        c = q.popleft()
        if c == b: break
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (c[0] + dx, c[1] + dy)
            if n in walk and n not in prev: prev[n] = c; q.append(n)
    p = []; c = b
    while c: p.append(c); c = prev[c]
    return p[::-1]
def snap(n):
    cx, cy = CENTRES[n]
    return min(sets[n], key=lambda c: (c[0] - cx) ** 2 + (c[1] - cy) ** 2)
for a, b in LINKS:
    p = bfs(snap(a), snap(b))
    ia = max(i for i, c in enumerate(p) if c in sets[a]); ib = min(i for i, c in enumerate(p) if c in sets[b])
    maps[a]['exits'].append({'to': b, 'name': 'Walk to ' + LABEL[b], 'cell': list(p[max(0, ia - 2)]), 'arrive': list(p[max(0, ia - 8)])})
    maps[b]['exits'].append({'to': a, 'name': 'Walk back to ' + LABEL[a], 'cell': list(p[min(len(p) - 1, ib + 2)]), 'arrive': list(p[min(len(p) - 1, ib + 8)])})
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
for n, m in maps.items():
    json.dump(m, open(f'{godot}/data/city-{n}.json', 'w'))
    print(n, len(m['doors']), 'doors', [e['to'] for e in m['exits']])
