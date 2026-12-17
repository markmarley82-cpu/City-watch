#!/usr/bin/env python3
"""Opens up the streets: any cobbled ground that looks open and is not under a building becomes
ground you can walk on, and ordinary houses that choke a way through are taken out.

Run after tools/godot-landmarks.py (which puts back whatever this did before it starts):
  python3 tools/godot-open-streets.py
What it changed is kept in godot/data/open-streets.json so it can be undone and done again.
Named buildings (landmarks) and houses with a door are never moved or removed.
"""
# The same city every run: Python orders sets differently each time unless this is fixed, and near-ties between
# houses were being settled differently from run to run (15 Dec).
import os as _os, sys as _sys
if _os.environ.get('PYTHONHASHSEED') != '0':
    _os.environ['PYTHONHASHSEED'] = '0'
    _os.execv(_sys.executable, [_sys.executable] + _sys.argv)
import json, os, glob, sys
from collections import deque, Counter
import numpy as np
from PIL import Image

REC = 'godot/data/open-streets.json'
CW, CH = 28.0, 14.0
S = 4
files = [f for f in sorted(glob.glob('godot/data/city-*.json')) if not f.endswith(('index.json', 'cases.json'))]
maps = {f: json.load(open(f)) for f in files}
index = json.load(open('godot/data/city-index.json'))
area_of = {f: os.path.basename(f)[5:-5] for f in files}

# ---- put back whatever the last run changed
if os.path.exists(REC):
    old = json.load(open(REC))
    for f, u in old.get('files', {}).items():
        if f not in maps: continue
        m = maps[f]; added = {tuple(c) for c in u['walk']}
        m['walk'] = [c for c in m['walk'] if tuple(c) not in added]
        m['sprites'] += u['sprites']; m['sprites'].sort(key=lambda s: s.get('order', 0))
        m.pop('view', None)
        a = index['areas'][area_of[f]]
        a['walk'] = [c for c in a['walk'] if tuple(c) not in added]
        # the round wall (tools/city-wall.json): squares shut, lamps and doors moved outside it come back
        m['walk'] += u.get('shut', []); a['walk'] += u.get('shut_index', [])
        m.setdefault('lights', []).extend(u.get('lights', []))
        for d in m['doors']:
            if d['id'] in u.get('doors', {}): d.update(u['doors'][d['id']])
if '--undo' in sys.argv:
    for f, m in maps.items(): json.dump(m, open(f, 'w'))
    json.dump(index, open('godot/data/city-index.json', 'w'))
    if os.path.exists(REC): os.remove(REC)
    print('put back'); sys.exit(0)

walk = set()
for m in maps.values(): walk |= {tuple(c) for c in m['walk']}
shut_by_landmarks = set()
if os.path.exists('godot/data/landmarks.json'):
    for u in json.load(open('godot/data/landmarks.json')).get('undo', {}).get('files', {}).values():
        shut_by_landmarks |= {tuple(c) for c in u['walk']}
doors = {}
for m in maps.values():
    for d in m['doors']:
        doors[tuple(d['cell'])] = d
        doors[tuple(d.get('door', d['cell']))] = d

# ---- the round wall: everything outside this oval is cleared (tools/city-wall.json)
_wall = json.load(open('tools/city-wall.json')) if os.path.exists('tools/city-wall.json') and not os.environ.get('NO_ROUND') else None
def inside(c):
    if _wall is None: return True
    return ((c[0] - _wall['centre'][0]) / _wall['radius'][0]) ** 2 + ((c[1] - _wall['centre'][1]) / _wall['radius'][1]) ** 2 <= 1.0
_orig_walk = set(walk)
walk = {c for c in walk if inside(c)}
# ---- the painted ground, at quarter size, and the colour of the cobbles
x0 = min(m['bounds'][0] for m in maps.values()); y0 = min(m['bounds'][1] for m in maps.values())
x1 = max(m['bounds'][2] for m in maps.values()); y1 = max(m['bounds'][3] for m in maps.values())
W, H = (x1 - x0) // S + 2, (y1 - y0) // S + 2
ground = Image.new('RGB', (W, H)); gmask = Image.new('L', (W, H), 0)
_tex = {}
def tex(path):
    if path not in _tex: _tex[path] = Image.open(path.replace('res://', 'godot/')).convert('RGBA')
    return _tex[path]
for m in maps.values():
    for g in m['ground']:
        im = Image.open(g['file'].replace('res://', 'godot/')).convert('RGBA')
        sm = im.resize((max(1, im.width // S), max(1, im.height // S)), Image.BOX)
        p = ((g['x'] - x0) // S, (g['y'] - y0) // S)
        ground.paste(sm.convert('RGB'), p, sm.getchannel('A')); gmask.paste(255, p, sm.getchannel('A').point(lambda v: 255 if v > 128 else 0))
G = np.asarray(ground).astype(int); GM = np.asarray(gmask) > 0
def colour(c):
    x, y = int((CW * (c[0] - c[1]) - x0) / S), int((CH * (c[0] + c[1]) - y0) / S)
    if x < 3 or y < 2 or x >= W - 3 or y >= H - 2 or not GM[y, x]: return None
    return G[y - 1:y + 2, x - 3:x + 4].reshape(-1, 3).mean(0)
wc = np.array([v for v in (colour(c) for c in walk) if v is not None])
lo = np.percentile(wc, 1.5, axis=0) - 2; hi = np.percentile(wc, 98.5, axis=0) + 2
LO_DARK = lo - np.array([24, 22, 18])     # shaded cobbles and dark flagstones (Mark, 13 Dec: the street by the Market Hall)
def watery(v):
    # the river and the docks: greenish, with little blue in it, never brighter in red than in green
    return v[1] >= v[0] * 0.97 and v[2] < v[1] * 0.72
DARK = False      # shaded ground is let in only at the end, so it doesn't change which houses come out
PLOTS = set()   # where removed houses stood: their slab counts as street once they are gone (15 Dec)
def cobbled(c):
    if not inside(c): return False
    v = colour(c)
    if c in PLOTS:
        # a removed house's plot is street, but never at the water's edge (15 Dec: plots by the river let you
        # walk into it): nothing watery within two squares
        if v is None or watery(v): return False
        for dx in range(-2, 3):
            for dy in range(-2, 3):
                w = colour((c[0] + dx, c[1] + dy))
                if w is not None and (watery(w) or (w[2] < 0.66 * w[1] and w[0] < 118 and w[1] < 100 and w[0] > w[1])):
                    return False   # water, or the brown river mud
        return (v >= LO_DARK).all() and (v <= hi).all()
    if v is None or watery(v): return False
    if v[2] < 0.66 * v[1]: return False   # river mud, never street (15 Dec: the Ankh fell inside the cobble range)
    if (v >= lo).all() and (v <= hi).all():
        return True
    # Darker than the usual cobbles: only stone (grey-brown), never grass, a pond or a field.
    # ...and never the Ankh: river mud is far less blue than stone (blue about 0.55 of green against 0.8 for
    # cobbles). Without this the whole river at the bend became street (Mark, 13 Dec: people walking on water).
    return DARK and (v >= LO_DARK).all() and (v <= hi).all() and v[0] >= 1.05 * v[1] and 0.68 * v[1] <= v[2] <= 0.9 * v[1]

# ---- what stands where
def cell(x, y):
    u, v = x / CW, y / CH
    return (round((u + v) / 2), round((v - u) / 2))
_base = {}
def front_of(sp):
    key = (sp['tex'], tuple(sp['src']))
    if key not in _base:
        s = sp['src']; a = np.asarray(tex(sp['tex']).crop((s[0], s[1], s[0] + s[2], s[1] + s[3])))[..., 3] > 40
        ys, xs = np.where(a)
        _base[key] = None if len(xs) < 50 else (xs.min(), int(np.median(xs[ys >= ys.max() - 2])), xs.max(), ys.max(), ys.min())
    b = _base[key]
    if b is None: return None
    d = sp['dst']; sx, sy = d[2] / sp['src'][2], d[3] / sp['src'][3]
    lx, cx, rx, by, top = b
    return cell(d[0] + cx * sx, d[1] + by * sy - CH), max(1, round((cx - lx) * sx / CW)), max(1, round((rx - cx) * sx / CW)), (by - top) * sy
things = {}
for f, m in maps.items():
    for sp in m['sprites']:
        if sp.get('flat'): continue
        k = (sp['tex'], tuple(round(v) for v in sp['dst']))
        if k in things: things[k]['in'].append(f); continue
        r = front_of(sp)
        if not r: continue
        F, L, R, h = r
        cells = {(F[0] - i, F[1] - j) for i in range(L) for j in range(R)}
        ordinary = 'landmark' not in sp and '/u-' in sp['tex'] and sp['dst'][2] < 1000 and (L >= 3 or R >= 3 or h > 200)
        things[k] = {'cells': cells, 'house': ordinary, 'in': [f], 'F': F, 'size': L * R}
def footprints(skip=()):
    foot = {}
    for k, t in things.items():
        if k in skip: continue
        for c in t['cells']: foot.setdefault(c, []).append(k)
    return foot

NB = ((1, 0), (-1, 0), (0, 1), (0, -1))
def open_ground(walk_now, foot):
    """Cobbles next to where you can already walk, with nothing standing on them."""
    new = set(); q = deque(walk_now)
    seen = set(walk_now)
    while q:
        c = q.popleft()
        for dx, dy in NB:
            n = (c[0] + dx, c[1] + dy)
            if n in seen: continue
            seen.add(n)
            if n in foot or n in shut_by_landmarks or not cobbled(n): continue
            new.add(n); q.append(n)
    return new

foot = footprints()
added = open_ground(walk, foot)
walk2 = walk | added
print('open cobbles made walkable:', len(added))

# ---- houses in the way: two spots a few steps apart that take a long walk round
protected = set()
for k, t in things.items():
    if not t['house']: continue
    near = {(c[0] + dx, c[1] + dy) for c in t['cells'] for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    if near & set(doors): protected.add(k)
def bfs(a, w, limit):
    seen = {a: 0}; q = deque([a])
    while q:
        c = q.popleft(); d = seen[c]
        if d >= limit: continue
        for dx, dy in NB:
            n = (c[0] + dx, c[1] + dy)
            if n in w and n not in seen: seen[n] = d + 1; q.append(n)
    return seen
def line(a, b):
    n = max(abs(b[0] - a[0]), abs(b[1] - a[1]))
    return [(round(a[0] + (b[0] - a[0]) * i / n), round(a[1] + (b[1] - a[1]) * i / n)) for i in range(1, n)]
D = 8
def blocked_pairs(w, foot):
    score = Counter(); pairs = 0
    for a in w:
        if a[0] % 3 or a[1] % 3: continue
        dist = None
        for dx, dy in ((D, 0), (0, D), (D, D), (D, -D)):
            b = (a[0] + dx, a[1] + dy)
            if b not in w: continue
            if dist is None: dist = bfs(a, w, 3 * D + 2)
            straight = abs(dx) + abs(dy)
            if dist.get(b, 999) <= 1.6 * straight + 2: continue
            hit = set()
            for c in line(a, b):
                for k in foot.get(c, ()): hit.add(k)
            if not hit or any(not things[k]['house'] for k in hit): continue   # something else is in the way: leave it
            pairs += 1
            for k in hit: score[k] += 1.0 / len(hit)
    return score, pairs
removed = set()
# A street prop (a stall, a bench, a notice board) standing inside another building's footprint, with that
# building drawn in front of it: you only ever see it when the building fades, as a stall inside a house
# (Mark's play test, 10 and 13 Dec: the stall by Colon). Never the city wall, never a lamp.
_foot0 = footprints()
for k, t in things.items():
    w = k[1][2]
    if '/u-' not in k[0] or not (80 <= w <= 170): continue
    for o in _foot0.get(t['F'], ()):
        if o != k and o[1][2] >= 180 and things[o]['size'] >= 4 and k[1][1] + k[1][3] < o[1][1] + o[1][3]:
            removed.add(k)
            break
print('props buried inside buildings taken out:', len(removed))
total_houses = sum(1 for t in things.values() if t['house'])
LIMIT = int(total_houses * float(os.environ.get('OPEN_SHARE', '0.07')))
for rnd in range(14):
    foot = footprints(removed)
    score, pairs = blocked_pairs(walk2, foot)
    print('round', rnd, 'blocked ways', pairs, 'houses in the way', len(score), 'removed so far', len(removed))
    took = 0; touched = set()
    for k, s in score.most_common():
        if s < float(os.environ.get('OPEN_SCORE', '1.0')) or len(removed) >= LIMIT: break
        if k in protected: continue
        t = things[k]
        if t['cells'] & touched: continue            # one house of a clump at a time
        if sum(1 for c in t['cells'] if cobbled(c)) < 0.6 * len(t['cells']): continue   # no cobbles painted under it
        removed.add(k); took += 1
        touched |= {(c[0] + dx, c[1] + dy) for c in t['cells'] for dx in range(-3, 4) for dy in range(-3, 4)}
    foot = footprints(removed)
    walk2 = walk | open_ground(walk, foot)
    if took == 0: break
# Filler houses standing in front of a landmark's door and hiding it (Mark's 13 Dec play test, #286: a cream house
# jammed against Ramkin House, a slate one between its gates and the Bandstand). A named building's front door should
# be seen from the street. Only ordinary houses with no door of their own, drawn in front of the door (their foot
# lower on screen) with the door point inside their picture.
# Older doors that now have a landmark of their own (Opera House #527, Temple of Small Gods and Thieves' Guild #531).
NAMED_DOORS = {'opera', 'temple', 'guild-thieves'}
def _named(d): return str(d.get('id', '')).startswith('landmark:') or d.get('id') in NAMED_DOORS
_own_door = {c for c, d in doors.items() if not _named(d)}
_lm_doors = {tuple(d.get('door', d['cell'])) for d in doors.values() if _named(d)}
_hiding = 0
_lm_removed = set()
for k, t in things.items():
    if not t['house'] or k in removed: continue
    near = {(c[0] + dx, c[1] + dy) for c in t['cells'] for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    if near & _own_door: continue
    x, y, w, h = k[1]
    fy = CH * (t['F'][0] + t['F'][1])
    for D in _lm_doors:
        px, py = CW * (D[0] - D[1]), CH * (D[0] + D[1])
        if x + 0.12 * w < px < x + 0.88 * w and y + 0.1 * h < py < y + h and fy > py:
            removed.add(k); _hiding += 1; _lm_removed.add(k)
            if os.environ.get('SHOW_HIDING'): print('  hides', D, k[0].split('/')[-1], 'at', t['F'])
            break
print('filler houses hiding a landmark door taken out:', _hiding)
# ...and filler houses built into a landmark: standing against its footprint with a third or more of their picture
# over the landmark's (the cream house against Ramkin House's left wing; a house almost wholly over Hobson's).
_lm = {(sp['tex'], tuple(round(v) for v in sp['dst'])) for m in maps.values() for sp in m['sprites'] if 'landmark' in sp}
_lm = [k for k in _lm if k in things]
_inside = 0
for k, t in things.items():
    if not t['house'] or k in removed: continue
    near = {(c[0] + dx, c[1] + dy) for c in t['cells'] for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
    if near & _own_door: continue
    hx, hy, hw, hh = k[1]
    for L in _lm:
        if not (near & things[L]['cells']): continue
        lx, ly, lw, lh = L[1]
        ox = max(0, min(hx + hw, lx + lw) - max(hx, lx)); oy = max(0, min(hy + hh, ly + lh) - max(hy, ly))
        if ox * oy > 0.3 * hw * hh:
            removed.add(k); _inside += 1; _lm_removed.add(k)
            break
print('filler houses built into a landmark taken out:', _inside)
# Lone houses standing in the middle of a path (Mark's play test, 16 Dec: "buildings in the middle of paths"):
# an ordinary house with no door, touching no other building, with walkable street all round it. Taken out and
# its plot paved as street. Houses joined to others in a row or block stay: they make the streets.
DARK = True    # the shaded paving is street in the game too
_walk_now = walk | open_ground(walk, footprints(removed))
DARK = False
_foot_now = footprints(removed)
_lone = 0
_dbg = Counter()
for k, t in sorted(things.items(), key=lambda kt: kt[1]['F']):
    if not t['house'] or k in removed or k in protected: continue
    _ring = {(c[0] + dx, c[1] + dy) for c in t['cells'] for dx in (-1, 0, 1) for dy in (-1, 0, 1)} - t['cells']
    if any(o != k and (things[o]['house'] or things[o]['size'] >= 4) for c in _ring for o in _foot_now.get(c, ())): continue   # joined to another building
    _dbg['alone'] += 1
    _dbg['walk%d' % (10 * sum(1 for c in _ring if c in _walk_now) // len(_ring))] += 1
    if sum(1 for c in _ring if c in _walk_now) < 0.9 * len(_ring): continue
    # ground painted under it (pave-plots lays street over the slab), and never by the water
    if any(colour(c) is None or watery(colour(c)) for c in t['cells']): continue
    removed.add(k); _lone += 1
print('lone houses in the middle of a path taken out:', _lone, _dbg)
# Houses merged into a neighbour's picture, picked out by eye (#548: two roofs cut across each other). Taken
# out unless they carry a door; the neighbour stays. tools/open-streets-remove.json lists them by picture name and where they stand.
_pick = json.load(open('tools/open-streets-remove.json'))['remove'] if os.path.exists('tools/open-streets-remove.json') else []
_picked = 0
for k, t in things.items():
    if k in removed or [k[0].split('/')[-1].split('.')[0], k[1][0], k[1][1]] not in _pick: continue
    if k in protected:
        print('  kept (has a door):', k[0].split('/')[-1]); continue
    removed.add(k); _picked += 1
print('houses merged into a neighbour taken out:', _picked)
# Steps and porches left behind by houses taken out (15 Dec: a stoop standing alone in Ramkin's square): a small
# picture lying mostly in the foot of a removed house's picture goes with it.
_gone = [k for k in removed if things.get(k, {}).get('house')]
_stoops = 0
for k, t in things.items():
    if k in removed or t['house'] or not ('/u-' in k[0] or '/canvas-' in k[0]): continue
    x, y, w, h = k[1]
    if not (40 <= w <= 200 and h <= 200): continue
    # a painted piece (canvas-) only goes with a house cleared for a landmark: never a wall piece by an edge house
    for g in (_gone if '/u-' in k[0] else [g for g in _gone if g in _lm_removed]):
        gx, gy, gw, gh = g[1]
        fy0 = gy + 0.45 * gh
        ox = max(0, min(x + w, gx + gw) - max(x, gx)); oy = max(0, min(y + h, gy + gh) - max(y, fy0))
        if ox * oy > 0.6 * w * h:
            removed.add(k); _stoops += 1
            break
print('steps and porches of removed houses taken out:', _stoops)
# The house blocks at the edges of the map (Mark, 14 Dec, #480: "remove them and make streets"): ordinary houses
# in the outer band, between the last streets and the edge of the painted city. Never a landmark, a house with a
# door, the wall or a gate; only where the ground under it is painted, so no black gaps. The cobbles under them
# become street, joined to the streets beside them.
DARK = True     # the darker paving counts as street from here on (river and fields still never do)
def _outside(c):
    return colour(c) is None
_all = set(walk2)
for _t in things.values(): _all |= _t['cells']
_X0, _X1 = min(c[0] for c in _all) - 4, max(c[0] for c in _all) + 4
_Y0, _Y1 = min(c[1] for c in _all) - 4, max(c[1] for c in _all) + 4
EDGE_BAND = 10
_dist = {}; _q = deque()
for _x in range(_X0, _X1 + 1):
    for _y in range(_Y0, _Y1 + 1):
        if _outside((_x, _y)): _dist[(_x, _y)] = 0; _q.append((_x, _y))
while _q:
    _c = _q.popleft(); _d = _dist[_c]
    if _d >= EDGE_BAND + 2: continue
    for _dx, _dy in NB:
        _n = (_c[0] + _dx, _c[1] + _dy)
        if _X0 <= _n[0] <= _X1 and _Y0 <= _n[1] <= _Y1 and _n not in _dist: _dist[_n] = _d + 1; _q.append(_n)
_edge = 0
for k, t in things.items():
    if not t['house'] or k in removed or k in protected: continue
    if min(_dist.get(c, 99) for c in t['cells']) > EDGE_BAND: continue
    # On the city's cobbles only: never the farms and barns in the fields outside the wall (their brown yards
    # pass for paving, so look at what is round them: fields are green).
    def _stone(c):
        v = colour(c)
        return v is not None and cobbled(c) and v[2] >= 0.66 * v[1]   # fields and river are far less blue than stone
    if sum(1 for c in t['cells'] if _stone(c)) < 0.6 * len(t['cells']): continue
    _ring = {(c[0] + dx, c[1] + dy) for c in t['cells'] for dx in range(-3, 4) for dy in range(-3, 4)} - t['cells']
    _field = sum(1 for c in _ring if colour(c) is not None and colour(c)[2] < 0.66 * colour(c)[1])
    if _field > 0.3 * len(_ring): continue
    removed.add(k); _edge += 1
print('edge house blocks taken out:', _edge)
# Last of all, the shaded cobbles and dark flagstones next to the streets (Mark, 13 Dec: the wide street by
# the Market Hall was painted a shade too dark to count, so you couldn't walk on it). No more houses come out.
# Whatever an earlier build Mark played took out stays out (tools/open-streets-keep.json), so close calls settled
# differently on a rerun never bring a house back.
_keep = {tuple(k) for k in json.load(open('tools/open-streets-keep.json'))['keep']}
_kept = 0
for k in things:
    if k not in removed and (k[0].split('/')[-1], *k[1]) in _keep:
        removed.add(k); _kept += 1
print('kept out from the last played build:', _kept)
# The plot each removed house stood on, slab and all (the lower part of its picture, where its ground is painted),
# less anything still standing there. tools/godot-pave-plots.py paints the same squares as street.
_stand = footprints(removed)
for k in removed:
    if not things.get(k, {}).get('house'): continue
    x, y, w, h = k[1]
    for c in things[k]['cells']: PLOTS.add(c)
    # cells whose centre lies in the lower half of the picture's middle
    cx0, cx1, cy0, cy1 = x + 0.1 * w, x + 0.9 * w, y + 0.55 * h, y + h
    for a in range(int(min(cx0 / CW + cy0 / CH, cx1 / CW + cy1 / CH) / 2) - 2, int((cx1 / CW + cy1 / CH) / 2) + 3):
        for b in range(int((cy0 / CH - cx1 / CW) / 2) - 2, int((cy1 / CH - cx0 / CW) / 2) + 3):
            px, py = CW * (a - b), CH * (a + b)
            if cx0 <= px <= cx1 and cy0 <= py <= cy1 and (a, b) not in _stand:
                PLOTS.add((a, b))
print('plot squares of removed houses:', len(PLOTS))
DARK = True
walk2 = walk | open_ground(walk, footprints(removed))
added = walk2 - walk
print('houses taken out:', len(removed), 'of', total_houses, 'ordinary houses;', 'squares opened:', len(added))

# ---- write it down, district by district
HX, HY, S8 = 690, 390, 8
def solid(m, cells):
    """The squares whose whole screenful of ground is painted in this district (as tools/godot-city-link.py)."""
    gx0, gy0, gx1, gy1 = m['bounds']
    Wm, Hm = (gx1 - gx0) // S8 + 1, (gy1 - gy0) // S8 + 1
    mask = np.zeros((Hm, Wm), bool)
    for t in m['ground']:
        im = Image.open(t['file'].replace('res://', 'godot/')).getchannel('A')
        im = im.resize((max(1, im.width // S8), max(1, im.height // S8)), Image.BOX)
        x, y = int(t['x'] - gx0) // S8, int(t['y'] - gy0) // S8
        a = np.array(im) > 215
        mask[y:y + a.shape[0], x:x + a.shape[1]] |= a[:Hm - y, :Wm - x]
    sat = np.pad(mask.astype(np.int32).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    out = set()
    for (cx, cy) in cells:
        x, y = 28 * (cx - cy), 14 * (cx + cy)
        if not (gx0 + 40 <= x <= gx1 - 40 and gy0 + 60 <= y <= gy1 - 30): continue
        if not mask[(y - gy0) // S8, (x - gx0) // S8]: continue
        vx = min(max(x, gx0 + HX), gx1 - HX); vy = min(max(y, gy0 + HY), gy1 - HY)
        ax, bx = max(0, (vx - HX - gx0) // S8), min(Wm, (vx + HX - gx0) // S8)
        ay, by = max(0, (vy - HY - gy0) // S8), min(Hm, (vy + HY - gy0) // S8)
        full = sat[by, bx] - sat[ay, bx] - sat[by, ax] + sat[ay, ax]
        if full >= 0.997 * (bx - ax) * (by - ay): out.add((cx, cy))
    return out
# The city is one piece on the PC: a square is good if the ground all round it is painted by some district.
SAT = np.pad(GM.astype(np.int32).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
def view_painted(c):
    x, y = 28 * (c[0] - c[1]), 14 * (c[0] + c[1])
    vx = min(max(x, x0 + HX), x1 - HX); vy = min(max(y, y0 + HY), y1 - HY)
    ax, bx = max(0, (vx - HX - x0) // S), min(W, (vx + HX - x0) // S)
    ay, by = max(0, (vy - HY - y0) // S), min(H, (vy + HY - y0) // S)
    return SAT[by, bx] - SAT[ay, bx] - SAT[by, ax] + SAT[ay, ax] >= 0.997 * (bx - ax) * (by - ay)
# Near the ragged edge of the painted ground the view would show bare black if it sat on you, so there the
# view is held a little way back: each such square carries how far (world pixels) to shift it.
RX, RY, STEP = 330, 190, 15
_gx, _gy = np.meshgrid(np.arange(-RX, RX + 1, STEP), np.arange(-RY, RY + 1, STEP))
_gx = _gx.ravel(); _gy = _gy.ravel(); _cost = np.hypot(_gx, _gy * 1.6)
def painted_at(xs, ys):
    vx = np.clip(xs, x0 + HX, x1 - HX); vy = np.clip(ys, y0 + HY, y1 - HY)
    ax = np.maximum(0, (vx - HX - x0) // S); bx = np.minimum(W, (vx + HX - x0) // S)
    ay = np.maximum(0, (vy - HY - y0) // S); by = np.minimum(H, (vy + HY - y0) // S)
    return (SAT[by, bx] - SAT[ay, bx] - SAT[by, ax] + SAT[ay, ax]) >= 0.997 * (bx - ax) * (by - ay)
good = set(); shift = {}
for c in added:
    x, y = 28 * (c[0] - c[1]), 14 * (c[0] + c[1])
    ok = painted_at(x + _gx, y + _gy)
    if not ok.any(): continue
    k = int(np.argmin(np.where(ok, _cost, 1e9)))
    good.add(c)
    if _gx[k] or _gy[k]: shift[c] = [int(_gx[k]), int(_gy[k])]
print('squares that need the view held back:', len(shift))
# keep only what still joins on to the streets
grow_all = set(); q = deque(walk); seen = set(walk)
while q:
    c = q.popleft()
    for dx, dy in NB:
        n = (c[0] + dx, c[1] + dy)
        if n in good and n not in seen: seen.add(n); grow_all.add(n); q.append(n)
print('of the open cobbles, joined to the streets and safe to stand on:', len(grow_all))
def solid_any(m, cells):
    """The squares that sit on this district's own painted ground."""
    out = set(); masks = []
    for t in m['ground']:
        im = Image.open(t['file'].replace('res://', 'godot/')).getchannel('A')
        masks.append((t['x'], t['y'], np.array(im.resize((max(1, im.width // S8), max(1, im.height // S8)), Image.BOX)) > 215))
    for c in cells:
        x, y = 28 * (c[0] - c[1]), 14 * (c[0] + c[1])
        for tx, ty, a in masks:
            px, py = int(x - tx) // S8, int(y - ty) // S8
            if 2 <= px < a.shape[1] - 2 and 2 <= py < a.shape[0] - 2 and a[py - 2:py + 3, px - 2:px + 3].all(): out.add(c); break
    return out
rec = {'files': {}, 'plots': sorted([list(c) for c in PLOTS])}
claimed = set()
for f, m in maps.items():
    gx0, gy0, gx1, gy1 = m['bounds']
    grow = {c for c in grow_all if gx0 + 40 <= 28 * (c[0] - c[1]) <= gx1 - 40 and gy0 + 60 <= 14 * (c[0] + c[1]) <= gy1 - 30} & solid_any(m, grow_all)
    def _out(sp):
        d = sp['dst']
        return not inside(cell(d[0] + d[2] / 2, d[1] + d[3] - CH))
    gone = [sp for sp in m['sprites'] if ((sp['tex'], tuple(round(v) for v in sp['dst'])) in removed and not sp.get('flat')) or _out(sp)]
    m['sprites'] = [sp for sp in m['sprites'] if sp not in gone]
    shut = [c for c in m['walk'] if not inside(tuple(c))]
    m['walk'] = [c for c in m['walk'] if inside(tuple(c))] + sorted([list(c) for c in grow])
    _ia = index['areas'][area_of[f]]
    shut_index = [c for c in _ia['walk'] if not inside(tuple(c))]
    _ia['walk'] = [c for c in _ia['walk'] if inside(tuple(c))] + sorted([list(c) for c in grow])
    lights_out = [l for l in m.get('lights', []) if not inside(cell(l[0], l[1]))]
    if lights_out: m['lights'] = [l for l in m['lights'] if l not in lights_out]
    doors_old = {}
    for d in m['doors']:
        if inside(tuple(d.get('door', d['cell']))) and inside(tuple(d['cell'])): continue
        # a gate outside the round wall: brought in to the nearest street square on the line to the middle
        doors_old[d['id']] = {'cell': list(d['cell']), 'door': list(d.get('door', d['cell']))}
        gx, gy = d.get('door', d['cell']); best = None
        for i in range(1, 400):
            t = i / 400.0
            c = (round(gx + (_wall['centre'][0] - gx) * t), round(gy + (_wall['centre'][1] - gy) * t))
            if inside(c) and (c in walk or c in grow_all):
                best = c; break
        if best: d['cell'] = list(best); d['door'] = list(best)
    claimed |= grow
    m['view'] = {'%d,%d' % c: shift[c] for c in sorted(grow) if c in shift}
    rec['files'][f] = {'walk': sorted([list(c) for c in grow]), 'sprites': gone, 'shut': shut, 'shut_index': shut_index, 'lights': lights_out, 'doors': doors_old}
    if os.environ.get('OPEN_DEBUG'): print(area_of[f], 'squares', len(grow), 'houses out', len(gone))
print('squares written:', len(claimed), 'of', len(added))
for f, m in maps.items(): json.dump(m, open(f, 'w'))
json.dump(index, open('godot/data/city-index.json', 'w'))
json.dump(rec, open(REC, 'w'))

# Pave the plots the houses stood on, so they read as street (Mark, 14 Dec).
import runpy
if not os.environ.get("NO_PAVE"):
    runpy.run_path("tools/godot-pave-plots.py")
