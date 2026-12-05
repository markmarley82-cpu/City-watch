#!/usr/bin/env python3
"""Stands the named landmark buildings (art-review/landmarks-v1) in the Godot city.

  python3 tools/godot-landmarks.py

Sites are in tools/godot-landmark-sites.json: front = the map square at the building's front corner,
size = squares along each front wall. Each landmark takes the place of the ordinary house standing
there: that house's picture is taken out, the landmark's squares are closed to walking, and its
picture is stored at 1.5x drawn size. Safe to run again: it first puts back what the last run took
out (kept in godot/data/landmarks.json).
"""
import json, os, glob
from collections import deque
import numpy as np
from PIL import Image

ART = 'art-review/landmarks-v1/'
ART2 = 'art-review/landmarks-v2/'
OUT = 'godot/assets/city/landmarks/'
DATA = 'godot/data/landmarks.json'
CW, CH = 28.0, 14.0
os.makedirs(OUT, exist_ok=True)
sites = json.load(open('tools/godot-landmark-sites.json'))
files = [f for f in sorted(glob.glob('godot/data/city-*.json')) if not f.endswith(('index.json', 'cases.json'))]
maps = {f: json.load(open(f)) for f in files}
index = json.load(open('godot/data/city-index.json'))

# ---- put back whatever the last run changed
if os.path.exists(DATA):
    old = json.load(open(DATA)).get('undo', {})
    for f, u in old.get('files', {}).items():
        if f not in maps: continue
        m = maps[f]
        m['sprites'] = [s for s in m['sprites'] if 'landmark' not in s] + u['sprites']
        m['sprites'].sort(key=lambda s: s.get('order', 0))
        m['walk'] += u['walk']
        m['lights'] = [l for l in m.get('lights', []) if l not in u['lights']]
        m['doors'] = [d for d in m['doors'] if not str(d['id']).startswith('landmark:')]
    for a, cells in old.get('index', {}).items():
        index['areas'][a]['walk'] += cells
for a in index['areas'].values():
    a['doors'] = [d for d in a['doors'] if not str(d['id']).startswith('landmark:')]

def cell(x, y):
    u, v = x / CW, y / CH
    return (round((u + v) / 2), round((v - u) / 2))

walk = set()
for m in maps.values(): walk |= {tuple(c) for c in m['walk']}

_base = {}
def front_of(sp):
    """The map square under a building picture's lowest point, and its rough footprint."""
    key = (sp['tex'], tuple(sp['src']))
    if key not in _base:
        im = Image.open(sp['tex'].replace('res://', 'godot/')).convert('RGBA')
        s = sp['src']; a = np.asarray(im.crop((s[0], s[1], s[0] + s[2], s[1] + s[3])))[..., 3] > 40
        ys, xs = np.where(a)
        _base[key] = None if len(xs) < 50 else (xs.min(), int(np.median(xs[ys >= ys.max() - 2])), xs.max(), ys.max(), ys.min())
    b = _base[key]
    if b is None: return None
    d = sp['dst']; sx, sy = d[2] / sp['src'][2], d[3] / sp['src'][3]
    lx, cx, rx, by, top = b
    f = cell(d[0] + cx * sx, d[1] + by * sy - CH)
    return f, round((cx - lx) * sx / CW), round((rx - cx) * sx / CW), (by - top) * sy

def snap(f):
    best = None
    for dx in range(-3, 4):
        for dy in range(-3, 4):
            F = (f[0] + dx, f[1] + dy)
            if F not in walk and (F[0] + 1, F[1]) in walk and (F[0], F[1] + 1) in walk:
                k = abs(dx) + abs(dy)
                if best is None or k < best[0]: best = (k, F)
    return best[1] if best else f

def reach(w, start):
    seen = {start}; q = deque([start])
    while q:
        x, y = q.popleft()
        for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if n in w and n not in seen: seen.add(n); q.append(n)
    return seen

undo = {'files': {f: {'sprites': [], 'walk': [], 'lights': []} for f in files}, 'index': {}}
out = []
order = 900000
for s in sites:
    name, F, n = s['name'], tuple(s['front']), s['size']
    day = Image.open((ART if os.path.exists(ART + name + '.webp') else ART2) + name + '.webp').convert('RGBA')
    ax, ay = 64 + 56 * n, day.height - 64
    if s.get('mirror'):
        day = day.transpose(Image.FLIP_LEFT_RIGHT); ax = day.width - ax
    box = day.getbbox()
    crop = day.crop(box)
    small = crop.resize((round(crop.width * .75), round(crop.height * .75)), Image.LANCZOS)
    small.save(OUT + name + '.webp', 'WEBP', quality=90, method=6)
    px, py = CW * (F[0] - F[1]), CH * (F[0] + F[1]) + CH          # the front corner on the ground
    dst = [px - ax * .5 + box[0] * .5, py - ay * .5 + box[1] * .5, crop.width * .5, crop.height * .5]
    cells = {(x, y) for x in range(F[0] - n + 1, F[0] + 1) for y in range(F[1] - n + 1, F[1] + 1)}
    sprite = {'tex': 'res://assets/city/landmarks/' + name + '.webp', 'src': [0, 0, small.width, small.height],
              'dst': [round(v, 2) for v in dst], 'flat': False, 'order': order, 'landmark': name}
    order += 1
    lights = [[round(px - CW * n / 2, 1), round(py - CH * n / 2 + 16, 1)], [round(px + CW * n / 2, 1), round(py - CH * n / 2 + 16, 1)]]
    gone = 0
    for f, m in maps.items():
        b = m['bounds']
        if not (dst[0] < b[2] and dst[0] + dst[2] > b[0] and dst[1] < b[3] and dst[1] + dst[3] > b[1]): continue
        keep = []
        for sp in m['sprites']:
            hit = False
            if not sp.get('flat') and sp['dst'][2] < 1000 and 'landmark' not in sp:
                r = front_of(sp)
                if r and r[1] >= 2 and r[2] >= 2 and snap(r[0]) in cells:
                    assert r[1] <= 7 and r[2] <= 7 and r[3] <= 480, (name, 'would remove something big', sp['tex'])
                    hit = True
            if hit: undo['files'][f]['sprites'].append(sp); gone += 1
            else: keep.append(sp)
        m['sprites'] = keep + [sprite]
        shut = [c for c in m['walk'] if tuple(c) in cells]
        undo['files'][f]['walk'] += shut
        m['walk'] = [c for c in m['walk'] if tuple(c) not in cells]
        m.setdefault('lights', []).extend(lights); undo['files'][f]['lights'] += lights
    for a, area in index['areas'].items():
        shut = [c for c in area['walk'] if tuple(c) in cells]
        if shut:
            undo['index'].setdefault(a, []).extend(shut)
            area['walk'] = [c for c in area['walk'] if tuple(c) not in cells]
    # where you stand to look at it: outside the middle of the left-front wall (the door side)
    stand = (F[0] - n // 2, F[1] + 2) if not s.get('mirror') else (F[0] + 2, F[1] - n // 2)
    out.append({'name': name, 'label': s['label'], 'street': s['street'], 'front': list(F), 'size': n, 'stand': list(stand),
                'pos': [round(px, 1), round(py - CH * n, 1)], 'lift': round(max(0.0, (py - CH * n) - dst[1] - 30), 1)})
    print(f"{name}: at {F}, took out {gone} picture(s), closed {len(cells & walk)} walked square(s)")

# ---- small things along the streets, and market stalls
dress = json.load(open('tools/godot-street-dressing.json'))
SC = 0.32
def sheet(name, cell_px):
    im = Image.open(ART + name + '.webp').convert('RGBA')
    k = 0.75
    small = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    small.save(OUT + name + '.webp', 'WEBP', quality=90, method=6)
    return im, k
def now_walk():
    w = set()
    for m in maps.values(): w |= {tuple(c) for c in m['walk']}
    return w
def shut(cells):
    for f, m in maps.items():
        gone = [c for c in m['walk'] if tuple(c) in cells]
        if gone:
            undo['files'][f]['walk'] += gone
            m['walk'] = [c for c in m['walk'] if tuple(c) not in cells]
    for a, area in index['areas'].items():
        gone = [c for c in area['walk'] if tuple(c) in cells]
        if gone:
            undo['index'].setdefault(a, []).extend(gone)
            area['walk'] = [c for c in area['walk'] if tuple(c) not in cells]
def put(sp):
    d = sp['dst']
    for f, m in maps.items():
        b = m['bounds']
        if d[0] < b[2] and d[0] + d[2] > b[0] and d[1] < b[3] and d[1] + d[3] > b[1]:
            m['sprites'].append(sp)
def piece(im, k, name, cell_px, row, col, foot, scale):
    a = np.asarray(im.crop((col * cell_px, row * cell_px, (col + 1) * cell_px, (row + 1) * cell_px)))[..., 3] > 40
    ys, xs = np.where(a)
    x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
    low = xs[ys >= y1 - 6]
    cx = (low.min() + low.max()) / 2
    global order
    order += 1
    return {'tex': 'res://assets/city/landmarks/' + name + '.webp',
            'src': [round((col * cell_px + x0) * k), round((row * cell_px + y0) * k), round((x1 - x0) * k), round((y1 - y0) * k)],
            'dst': [round(foot[0] - (cx - x0) * scale, 2), round(foot[1] - (y1 - y0) * scale, 2), round((x1 - x0) * scale, 2), round((y1 - y0) * scale, 2)],
            'flat': False, 'order': order, 'landmark': 'dressing'}
# four old houses that could be walked through: their insides are closed
for (fx, fy, w, d) in dress.get('solid', []):
    shut({(x, y) for x in range(fx - w + 2, fx) for y in range(fy - d + 2, fy)})
rects = []
for m in maps.values():
    for sp in m['sprites']:
        if not sp.get('flat') and sp['dst'][2] < 1000 and sp.get('landmark') != 'dressing':
            if front_of(sp) is None: continue
            lx, cx, rx, by, top = _base[(sp['tex'], tuple(sp['src']))]
            d = sp['dst']; sx, sy = d[2] / sp['src'][2], d[3] / sp['src'][3]
            rects.append([d[0] + lx * sx, d[1] + top * sy, (rx - lx) * sx, (by - top) * sy])
def hidden(pt):
    """Would something standing here be drawn across a building's picture?"""
    return any(r[0] + 10 < pt[0] < r[0] + r[2] - 10 and r[1] < pt[1] < r[1] + r[3] - 20 for r in rects)
keep_clear = [tuple(d['cell']) for m in maps.values() for d in m['doors']] + [tuple(o['stand']) for o in out]
def clear_of(c, gap):
    return all(abs(c[0] - k[0]) + abs(c[1] - k[1]) > gap for k in keep_clear)
def seg_dist(c, line):
    best = 1e9
    for (a, b) in zip(line, line[1:]):
        ax, ay, bx, by = a[0], a[1], b[0], b[1]
        t = max(0, min(1, ((c[0] - ax) * (bx - ax) + (c[1] - ay) * (by - ay)) / max(1, (bx - ax) ** 2 + (by - ay) ** 2)))
        best = min(best, abs(c[0] - ax - t * (bx - ax)) + abs(c[1] - ay - t * (by - ay)))
    return best
def sheet2(name, cell_px):
    im = Image.open(ART2 + name + '.webp').convert('RGBA')
    small = im.resize((round(im.width * 0.75), round(im.height * 0.75)), Image.LANCZOS)
    small.save(OUT + name + '.webp', 'WEBP', quality=90, method=6)
    return im, 0.75
signs, ks = sheet('street-signs-sheet', 256)
stalls, kt = sheet('street-stalls-sheet', 512)
placed = []
count = 0
for job in dress['props']:
    w = now_walk()
    spots = []
    for c in sorted(w):
        if seg_dist(c, job['line']) > job['reach'] or not clear_of(c, 3): continue
        x, y = c
        if ((x - 1, y) in w and (x, y - 1) in w): continue                      # must stand against a wall behind it
        if not all(n in w for n in ((x + 1, y), (x, y + 1), (x + 1, y + 1), (x + 2, y), (x, y + 2))): continue
        if hidden((CW * (x - y), CH * (x + y) + 9)): continue
        spots.append(c)
    spots.sort(key=lambda c: (seg_dist(c, job['line']), c))
    todo = list(job['cells'])
    for c in spots:
        if not todo: break
        if any(abs(c[0] - p[0]) + abs(c[1] - p[1]) < 5 for p in placed): continue
        row, col = todo.pop(0)
        wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
        put(piece(signs, ks, 'street-signs-sheet', 256, row, col, (wx, wy + 9), SC))
        shut({c}); placed.append(c); count += 1
    if todo: print('  no room for', len(todo), 'thing(s) on', job['street'])
for job in dress['stalls']:
    w = now_walk()
    best = None
    tx, ty = job['near']
    for fx in range(tx - 12, tx + 13):
        for fy in range(ty - 12, ty + 13):
            cells = {(fx, fy), (fx - 1, fy), (fx, fy - 1), (fx - 1, fy - 1)}
            ring = {(x, y) for x in range(fx - 3, fx + 3) for y in range(fy - 3, fy + 3)}
            if not ring <= w or not clear_of((fx, fy), 5): continue
            if hidden((CW * (fx - fy), CH * (fx + fy) + CH - 3)) or hidden((CW * (fx - fy), CH * (fx + fy) - 30)): continue
            if any(abs(fx - p[0]) + abs(fy - p[1]) < 6 for p in placed): continue
            k = abs(fx - tx) + abs(fy - ty)
            if best is None or k < best[0]: best = (k, (fx, fy), cells)
    if best is None:
        print('  no room for a stall near', job['near']); continue
    _, F2, cells = best
    px, py = CW * (F2[0] - F2[1]), CH * (F2[0] + F2[1]) + CH
    put(piece(stalls, kt, 'street-stalls-sheet', 512, job['cell'][0], job['cell'][1], (px, py - 3), SC))
    shut(cells); placed.append(F2); count += 1
# ---- street furniture: single pieces by the places they belong to, and a name post at each end of every named street
furn, kf = sheet2('street-furniture-sheet', 256)
def free_spot(target, reach, gap=4):
    w = now_walk()
    best = None
    tx, ty = target
    for x in range(tx - reach, tx + reach + 1):
        for y in range(ty - reach, ty + reach + 1):
            c = (x, y)
            if c not in w or not clear_of(c, 2): continue
            if not all(n in w for n in ((x + 1, y), (x, y + 1), (x + 1, y + 1))): continue
            if (x - 1, y) in w and (x, y - 1) in w and (x - 1, y - 1) in w and not ((x - 2, y) not in w or (x, y - 2) not in w): continue   # near a wall, not mid-street
            if hidden((CW * (x - y), CH * (x + y) + 9)): continue
            if any(abs(x - p[0]) + abs(y - p[1]) < gap for p in placed): continue
            k = abs(x - tx) + abs(y - ty)
            if best is None or k < best[0]: best = (k, c)
    return best[1] if best else None
door_cells = {str(d['id']): tuple(d['cell']) for m in maps.values() for d in m['doors']}
stands = {o['name']: tuple(o['stand']) for o in out}
for job in dress.get('singles', []):
    target = stands.get(job.get('at', '')) or door_cells.get(job.get('door', '')) or (tuple(job['near']) if 'near' in job else None)
    if target is None: continue
    c = free_spot(target, 8)
    if c is None: continue
    wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
    put(piece(furn, kf, 'street-furniture-sheet', 256, job['cell'][0], job['cell'][1], (wx, wy + 9), SC))
    shut({c}); placed.append(c); count += 1
posts = []
for st in json.load(open('godot/data/streets.json'))['streets']:
    if 'Bridge' in st['name']: continue
    ends = [st['line'][0], st['line'][-1]] if len(st['line']) > 1 and (abs(st['line'][0][0] - st['line'][-1][0]) + abs(st['line'][0][1] - st['line'][-1][1])) > 10 else [st['line'][0]]
    for e in ends:
        c = free_spot(tuple(e), 7, 5)
        if c is None: continue
        wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
        sp = piece(furn, kf, 'street-furniture-sheet', 256, 0, 0, (wx, wy + 9), SC)
        put(sp); shut({c}); placed.append(c); count += 1
        posts.append({'name': st['name'], 'pos': [round(sp['dst'][0] + sp['dst'][2] / 2, 1), round(sp['dst'][1], 1)]})
print(count, 'street things placed,', len(posts), 'of them street-name posts')

# ---- doors for the landmarks that have a room to go into
for st, s in zip(out, sites):
    if 'room' not in s: continue
    F, n = tuple(s['front']), s['size']
    c = (F[0] - n // 2, F[1] + 1) if not s.get('mirror') else (F[0] + 1, F[1] - n // 2)
    if c not in now_walk(): print('  no door square for', s['name']); continue
    door = {'id': 'landmark:' + s['name'], 'name': s['label'], 'cell': list(c), 'door': list(c)}
    wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
    for f, m in maps.items():
        b = m['bounds']
        if b[0] <= wx <= b[2] and b[1] <= wy <= b[3]: m['doors'].append(door)
    for a in index['areas'].values():
        if any(tuple(k) == c for k in a['walk']): a['doors'].append({'id': door['id'], 'name': door['name'], 'cell': list(c)})
    st['door'] = door['id']; st['room'] = s['room']

after = set()
for m in maps.values(): after |= {tuple(c) for c in m['walk']}
start = (127, 134)
start = min(after, key=lambda c: abs(c[0] - start[0]) + abs(c[1] - start[1]))
lost = len(reach(walk, start)) - len(reach(after, start)) - len(walk - after)
assert lost <= 0, f'{lost} squares can no longer be reached'
for st in out:
    c = tuple(st['stand'])
    if c not in after:
        c = min(after, key=lambda a: abs(a[0] - c[0]) + abs(a[1] - c[1]))
        assert abs(c[0] - st['stand'][0]) + abs(c[1] - st['stand'][1]) <= 4, (st['name'], 'nowhere to stand')
        st['stand'] = list(c)
for f, m in maps.items(): json.dump(m, open(f, 'w'))
json.dump(index, open('godot/data/city-index.json', 'w'))
undo['files'] = {f: u for f, u in undo['files'].items() if u['sprites'] or u['walk'] or u['lights']}
json.dump({'landmarks': out, 'posts': posts, 'undo': undo}, open(DATA, 'w'))
print('ok:', len(out), 'landmarks; streets still joined up')
