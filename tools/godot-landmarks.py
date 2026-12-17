import shutil
import glob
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
ART3 = 'art-review/landmarks-v3/'
ART_DIRS = (ART, ART2, ART3, 'art-review/landmarks-v4/', 'art-review/landmarks-v5/', 'art-review/landmarks-v6/', 'art-review/landmarks-v7/')
OUT = 'godot/assets/city/landmarks/'
DATA = 'godot/data/landmarks.json'
CW, CH = 28.0, 14.0
os.makedirs(OUT, exist_ok=True)
sites = json.load(open('tools/godot-landmark-sites.json'))
files = [f for f in sorted(glob.glob('godot/data/city-*.json')) if not f.endswith(('index.json', 'cases.json'))]
maps = {f: json.load(open(f)) for f in files}
index = json.load(open('godot/data/city-index.json'))

# ---- first put back whatever tools/godot-open-streets.py did (it runs after this tool, and must be run again)
if os.path.exists('godot/data/open-streets.json'):
    _os = json.load(open('godot/data/open-streets.json'))
    for f, u in _os.get('files', {}).items():
        if f not in maps: continue
        m = maps[f]; _added = {tuple(c) for c in u['walk']}
        m['walk'] = [c for c in m['walk'] if tuple(c) not in _added]
        m['sprites'] += u['sprites']; m['sprites'].sort(key=lambda s: s.get('order', 0))
        m.pop('view', None)
        _a = index['areas'][os.path.basename(f)[5:-5]]
        _a['walk'] = [c for c in _a['walk'] if tuple(c) not in _added]
        m['walk'] += u.get('shut', []); _a['walk'] += u.get('shut_index', [])
        m.setdefault('lights', []).extend(u.get('lights', []))
        for _d in m['doors']:
            if _d['id'] in u.get('doors', {}): _d.update(u['doors'][_d['id']])
    os.remove('godot/data/open-streets.json')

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

# ---- sites that only say roughly where: find open ground with a clear front, and remember it
all_doors = list({tuple(d['cell']) for m in maps.values() for d in m['doors']} | {tuple(d['door']) for m in maps.values() for d in m['doors'] if 'door' in d})
def crowds_door(cells):
    """Would a building on these squares stand within two squares of somebody's door?"""
    xs = [c[0] for c in cells]; ys = [c[1] for c in cells]
    x0, x1, y0, y1 = min(xs) - 2, max(xs) + 2, min(ys) - 2, max(ys) + 2
    return any(x0 <= d[0] <= x1 and y0 <= d[1] <= y1 for d in all_doors)
claimed = set()
core = set()
def claim(F, n):
    for x in range(F[0] - n, F[0] + 2):
        for y in range(F[1] - n, F[1] + 2): core.add((x, y))
    for x in range(F[0] - n - 2, F[0] + 4):
        for y in range(F[1] - n - 2, F[1] + 4): claimed.add((x, y))
for s in sites:
    if 'front' in s: claim(tuple(s['front']), s['size'])
# The named streets, so a building that belongs on a street is put on that street.
street_lines = {}
if os.path.exists('godot/data/streets.json'):
    for st in json.load(open('godot/data/streets.json'))['streets']:
        street_lines[st['name']] = [st['line']] + st.get('more', [])
STREET_ALIAS = {'the docks': 'The Docks', 'the Shades': 'The Shades', 'the Cattle Market': 'The Cattle Market'}
def off_street(c, lines):
    best = 1e9
    for line in lines:
        for a, b in zip(line, line[1:]):
            t = max(0, min(1, ((c[0] - a[0]) * (b[0] - a[0]) + (c[1] - a[1]) * (b[1] - a[1])) / max(1, (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2)))
            best = min(best, ((c[0] - a[0] - t * (b[0] - a[0])) ** 2 + (c[1] - a[1] - t * (b[1] - a[1])) ** 2) ** 0.5)
    return best
def box_of(lines, near, pad):
    pts = [q for line in lines for q in line] if lines else [near]
    return (min(q[0] for q in pts) - pad, min(q[1] for q in pts) - pad, max(q[0] for q in pts) + pad, max(q[1] for q in pts) + pad)
_houses = None
def houses():
    """Every ordinary house: the square at its front corner, snapped to the real corner of the closed ground."""
    global _houses
    if _houses is None:
        _houses = []
        seen = set()
        for m in maps.values():
            for sp in m['sprites']:
                if sp.get('flat') or sp['dst'][2] >= 1000 or 'landmark' in sp: continue
                k = tuple(round(v) for v in sp['dst'])
                if k in seen: continue
                seen.add(k)
                r = front_of(sp)
                if not r: continue
                _houses.append((snap(r[0]), r[1], r[2], r[3]))
    return _houses
_fronts = None
def house_fronts():
    global _fronts
    if _fronts is None: _fronts = {F for F, w, d, h in houses() if w >= 3 or d >= 3 or h > 200}
    return _fronts
def tight_site(n, near, lines, limit):
    """A full street: stand it on mostly open ground, clearing away small street clutter (a tree, a lamp,
    a crate) and keeping only a narrow margin. Returns (front square, mirrored?)."""
    x0, y0, x1, y1 = box_of(lines, near, limit)
    best = None
    for fx in range(x0, x1 + 1):
        for fy in range(y0, y1 + 1):
            k = off_street((fx, fy), lines) if lines else abs(fx - near[0]) + abs(fy - near[1])
            if k > limit or (best is not None and k >= best[0]): continue
            cells = {(x, y) for x in range(fx - n + 1, fx + 1) for y in range(fy - n + 1, fy + 1)}
            if cells & core or len(cells & walk) < n * n - n: continue
            if crowds_door(cells): continue
            grown = {(x, y) for x in range(fx - n, fx + 2) for y in range(fy - n, fy + 2)}
            if grown & house_fronts(): continue
            if min(abs(c[0] - fx) + abs(c[1] - fy) for c in all_doors) < 5: continue
            left = all((x, fy + a) in walk for x in range(fx - n + 1, fx + 1) for a in (1, 2))
            right = all((fx + a, y) in walk for y in range(fy - n + 1, fy + 1) for a in (1, 2))
            if not (left or right): continue
            best = (k, (fx, fy), not left)
    return (best[1], best[2]) if best else None
def open_site(n, near, lines, limit):
    """Open ground with a clear front: on the building's own street if it has one, else by the spot given."""
    x0, y0, x1, y1 = box_of(lines, near, limit)
    best = None
    for deep in (5, 4, 3):
        for fx in range(x0, x1 + 1):
            for fy in range(y0, y1 + 1):
                k = off_street((fx, fy), lines) if lines else abs(fx - near[0]) + abs(fy - near[1])
                if k > limit or (best is not None and k >= best[0]): continue
                cells = {(x, y) for x in range(fx - n + 1, fx + 1) for y in range(fy - n + 1, fy + 1)}
                if not cells <= walk or cells & claimed: continue
                if cells & house_fronts(): continue
                if crowds_door(cells): continue
                if not all((fx + a, fy + b) in walk for a in range(0, deep + 1) for b in range(0, deep + 1)): continue
                if not all((x, fy + a) in walk for x in range(fx - n + 1, fx + 2) for a in (1, 2, 3)): continue
                if not all((fx + a, y) in walk for y in range(fy - n + 1, fy + 2) for a in (1, 2, 3)): continue
                if min(abs(c[0] - fx) + abs(c[1] - fy) for c in all_doors) < 7: continue
                best = (k, (fx, fy))
        if best: return best[1]
    return None
def house_site(n, near, lines, limit, clear=False):
    """No open ground on the street: take the place of the ordinary houses that front it.
    Returns (front square, mirrored?) - mirrored when only the right-hand wall faces the street."""
    best = None
    plain = [(F, w, d, h) for F, w, d, h in houses() if 2 <= w <= 6 and 2 <= d <= 6 and h <= 470]
    big = [(F, w, d, h) for F, w, d, h in houses() if not (w <= 6 and d <= 6 and h <= 470) and w >= 2]
    for F, w, d, h in plain:
        if w < 3 or d < 3: continue
        k = off_street(F, lines) if lines else abs(F[0] - near[0]) + abs(F[1] - near[1])
        if k > limit or (best is not None and k >= best[0]): continue
        cells = {(x, y) for x in range(F[0] - n + 1, F[0] + 1) for y in range(F[1] - n + 1, F[1] + 1)}
        # "clear": the site is to be on its street even if more houses and a little more street go
        if cells & claimed or len(cells & walk) > (4 if clear else 2) * n: continue
        if crowds_door(cells): continue
        if min(abs(c[0] - F[0]) + abs(c[1] - F[1]) for c in all_doors) < (4 if clear else 6): continue
        # nothing big may stand in or right beside it
        grown = {(x, y) for x in range(F[0] - n - 1, F[0] + 3) for y in range(F[1] - n - 1, F[1] + 3)}
        if any(F2 in grown for F2, w2, d2, h2 in big): continue
        left = sum(1 for x in range(F[0] - n + 1, F[0] + 1) if (x, F[1] + 1) in walk and (x, F[1] + 2) in walk) / n
        right = sum(1 for y in range(F[1] - n + 1, F[1] + 1) if (F[0] + 1, y) in walk and (F[0] + 2, y) in walk) / n
        if max(left, right) < (0.5 if clear else 0.75): continue
        best = (k, F, left < max(right, 0.5) if clear else left < 0.75)
    return (best[1], best[2]) if best else None
found_new = False
for s in sites:
    if 'front' in s: continue
    if not any(os.path.exists(d + s['name'] + '.webp') for d in ART_DIRS): continue      # its picture has not arrived yet
    lines = street_lines.get(STREET_ALIAS.get(s.get('street', ''), s.get('street', '')), [])
    near = s.get('near') or (lines[0][len(lines[0]) // 2] if lines else None)
    F = None
    for limit in ((2, 4, 7, 11, 14) if lines else (14, 24, 34)):
        F = open_site(s['size'], near, lines, limit) if not s.get('clear') else None
        if F is None:
            got = house_site(s['size'], near, lines, limit, bool(s.get('clear')))
            if got:
                F = got[0]
                if got[1]: s['mirror'] = True
        if F: break
    if F is None and lines:
        for limit in (6, 10, 14):
            got = tight_site(s['size'], near, lines, limit)
            if got:
                F = got[0]
                if got[1]: s['mirror'] = True
                break
    for limit in (20, 30, 40):
        if F is None and lines:
            F = open_site(s['size'], near, lines, limit)
    if F is None:
        print('  nowhere on', s.get('street') or 'the map', 'for', s['name']); continue
    s['front'] = list(F); claim(F, s['size']); found_new = True
    if lines: print('  %s: %d square(s) from %s' % (s['name'], round(off_street(F, lines)), s['street']))
if found_new:
    open('tools/godot-landmark-sites.json', 'w').write('[\n' + ',\n'.join(' ' + json.dumps(x) for x in sites) + '\n]\n')
sites = [s for s in sites if 'front' in s and any(os.path.exists(d + s['name'] + '.webp') for d in ART_DIRS)]

undo = {'files': {f: {'sprites': [], 'walk': [], 'lights': []} for f in files}, 'index': {}}
out = []
order = 900000

# ---- a house the landmark mostly hides, standing in the same row: it pokes out round the landmark (Mark, 8 Dec)
_alpha = {}
def opaque(sp):
    """The sprite's solid pixels at a quarter of its drawn size, with its world box."""
    k = (sp['tex'], tuple(sp['src']), tuple(round(v) for v in sp['dst']))
    if k not in _alpha:
        im = Image.open('godot/' + sp['tex'][6:]).convert('RGBA')
        x, y, w, h = sp['src']
        a = im.crop((x, y, x + w, y + h)).getchannel('A').resize((max(1, round(sp['dst'][2] / 4)), max(1, round(sp['dst'][3] / 4))))
        _alpha[k] = np.asarray(a) > 100
    return _alpha[k]
def same_plot(sp, lm_mask, lm_dst):
    """True when most of the house is covered by the landmark and their feet are on the same row."""
    m = opaque(sp)
    if m.sum() < 40: return False
    hx, hy = sp['dst'][0] / 4, sp['dst'][1] / 4
    lx, ly = lm_dst[0] / 4, lm_dst[1] / 4
    ox0, oy0 = max(hx, lx), max(hy, ly)
    ox1, oy1 = min(hx + m.shape[1], lx + lm_mask.shape[1]), min(hy + m.shape[0], ly + lm_mask.shape[0])
    if ox1 - ox0 < 2 or oy1 - oy0 < 2: return False
    a = m[round(oy0 - hy):round(oy1 - hy), round(ox0 - hx):round(ox1 - hx)]
    b = lm_mask[round(oy0 - ly):round(oy1 - ly), round(ox0 - lx):round(ox1 - lx)]
    n = min(a.shape[0], b.shape[0]), min(a.shape[1], b.shape[1])
    both = (a[:n[0], :n[1]] & b[:n[0], :n[1]]).sum()
    foot_h = hy + np.where(m.any(1))[0].max(); foot_l = ly + np.where(lm_mask.any(1))[0].max()
    return both > 0.30 * m.sum() and abs(foot_h - foot_l) * 4 < 70

# Pictures placed by hand, not on the standard canvas (Ledgsay's signed shop, #426): the tool leaves the game copy,
# its place on the street and its height alone (tools/godot-landmark-hand.json). Without this, every run shrank it.
HAND = {'upper-broad-way-stationer': json.load(open('tools/godot-landmark-hand.json'))} if os.path.exists('tools/godot-landmark-hand.json') else {}
for s in sites:
    name, F, n = s['name'], tuple(s['front']), s['size']
    day = Image.open(next(d for d in ART_DIRS if os.path.exists(d + name + '.webp')) + name + '.webp').convert('RGBA')
    ax, ay = 64 + 56 * n, day.height - 64
    if s.get('mirror'):
        day = day.transpose(Image.FLIP_LEFT_RIGHT); ax = day.width - ax
    box = day.getbbox()
    crop = day.crop(box)
    small = crop.resize((round(crop.width * .75), round(crop.height * .75)), Image.LANCZOS)
    if name not in HAND:
        small.save(OUT + name + '.webp', 'WEBP', quality=90, method=6)
    px, py = CW * (F[0] - F[1]), CH * (F[0] + F[1]) + CH          # the front corner on the ground
    dst = [px - ax * .5 + box[0] * .5, py - ay * .5 + box[1] * .5, crop.width * .5, crop.height * .5]
    cells = {(x, y) for x in range(F[0] - n + 1, F[0] + 1) for y in range(F[1] - n + 1, F[1] + 1)}
    sprite = {'tex': 'res://assets/city/landmarks/' + name + '.webp', 'src': [0, 0, small.width, small.height],
              'dst': [round(v, 2) for v in dst], 'flat': False, 'order': order, 'landmark': name}
    if name in HAND:
        sprite.update({k: HAND[name]['sprite'][k] for k in ('src', 'dst')})
        dst = list(HAND[name]['sprite']['dst'])      # so its height on the street (lift) comes out as before
    order += 1
    lit_src = next((d + name + '-lights.webp' for d in ART_DIRS if os.path.exists(d + name + '-lights.webp')), None)
    if lit_src:
        lit = Image.open(lit_src).convert('RGBA')
        if lit.size == day.size or s.get('mirror'):
            if s.get('mirror'): lit = lit.transpose(Image.FLIP_LEFT_RIGHT)
            if lit.size == day.size and np.asarray(lit)[..., 3].max() > 60:
                lit.crop(box).resize(small.size, Image.LANCZOS).save(OUT + name + '-lights.webp', 'WEBP', quality=88, method=6)
                sprite['glow'] = 'res://assets/city/landmarks/' + name + '-lights.webp'
    lights = [[round(px - CW * n / 2, 1), round(py - CH * n / 2 + 16, 1)], [round(px + CW * n / 2, 1), round(py - CH * n / 2 + 16, 1)]]
    gone = 0
    lm_mask = np.asarray(small.getchannel('A').resize((max(1, round(dst[2] / 4)), max(1, round(dst[3] / 4))))) > 100
    for f, m in maps.items():
        b = m['bounds']
        if not (dst[0] < b[2] and dst[0] + dst[2] > b[0] and dst[1] < b[3] and dst[1] + dst[3] > b[1]): continue
        keep = []
        for sp in m['sprites']:
            hit = False
            if not sp.get('flat') and sp['dst'][2] < 1000 and 'landmark' not in sp:
                r = front_of(sp)
                if any(t in sp['tex'] for t in s.get('replace', [])):
                    hit = True      # an old painting of the same building, which this one replaces (the Opera House, #527)
                elif r and r[1] >= 2 and r[2] >= 2 and snap(r[0]) in cells:
                    assert r[1] <= 7 and r[2] <= 7 and r[3] <= 480, (name, 'would remove something big', sp['tex'])
                    hit = True
                elif r and r[0] in cells and r[1] < 3 and r[2] < 3 and r[3] <= 260:
                    hit = True      # a tree, a lamp, a crate
                elif sp['dst'][2] <= 700 and sp['dst'][3] <= 900 and same_plot(sp, lm_mask, dst):
                    hit = True      # a house beside the plot that the landmark mostly hides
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
door_squares = {tuple(d['cell']) for m in maps.values() for d in m['doors']}
def shut(cells):
    cells = set(cells) - door_squares        # nothing is ever stood on somebody's doorstep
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
def pinches(c, w):
    """Would something standing on this square leave less than two squares to pass on either line through it?"""
    def run(dx, dy):
        n = 0; x, y = c[0] + dx, c[1] + dy
        while (x, y) in w and n < 6: n += 1; x += dx; y += dy
        return n
    a, b, cc, d = run(1, 0), run(-1, 0), run(0, 1), run(0, -1)
    return (a > 0 and b > 0 and max(a, b) < 2) or (cc > 0 and d > 0 and max(cc, d) < 2) or max(a, b, cc, d) < 2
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
def sheet3(name):
    im = Image.open(ART3 + name + '.webp').convert('RGBA')
    im.resize((round(im.width * 0.75), round(im.height * 0.75)), Image.LANCZOS).save(OUT + name + '.webp', 'WEBP', quality=90, method=6)
    return im, 0.75
signs2, ks2 = sheet3('street-props-sheet-2')
SHEETS = {'': (signs, ks, 'street-signs-sheet'), '2': (signs2, ks2, 'street-props-sheet-2')}
if os.path.exists('art-review/landmarks-v5/street-props-sheet-3.webp'):
    im3 = Image.open('art-review/landmarks-v5/street-props-sheet-3.webp').convert('RGBA')
    im3.resize((round(im3.width * 0.75), round(im3.height * 0.75)), Image.LANCZOS).save(OUT + 'street-props-sheet-3.webp', 'WEBP', quality=90, method=6)
    SHEETS['3'] = (im3, 0.75, 'street-props-sheet-3')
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
        if hidden((CW * (x - y), CH * (x + y) + 9)) or pinches(c, w): continue
        spots.append(c)
    spots.sort(key=lambda c: (seg_dist(c, job['line']), c))
    todo = list(job['cells'])
    for c in spots:
        if not todo: break
        if any(abs(c[0] - p[0]) + abs(c[1] - p[1]) < 5 for p in placed): continue
        row, col = todo.pop(0)
        wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
        im_, k_, nm_ = SHEETS[job.get('sheet', '')]
        put(piece(im_, k_, nm_, 256, row, col, (wx, wy + 9), SC))
        shut({c}); placed.append(c); count += 1
    job['_left'] = todo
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
            if pinches(c, w): continue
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
# whatever found no wall to stand against goes on any free spot along its street
for job in dress['props']:
    todo = job.get('_left', [])
    line = job['line']
    tries = 0
    while todo and tries < 40:
        tries += 1
        a, b = line[(tries - 1) % (len(line) - 1)], line[(tries - 1) % (len(line) - 1) + 1]
        t = ((tries * 37) % 100) / 100.0
        target = (round(a[0] + (b[0] - a[0]) * t), round(a[1] + (b[1] - a[1]) * t))
        c = free_spot(target, job['reach'], 5)
        if c is None: continue
        row, col = todo.pop(0)
        im_, k_, nm_ = SHEETS[job.get('sheet', '')]
        wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
        put(piece(im_, k_, nm_, 256, row, col, (wx, wy + 9), SC))
        shut({c}); placed.append(c); count += 1
    if todo: print('  no room for', len(todo), 'thing(s) on', job['street'])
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

# ---- what lies underfoot: straw at the market, coal dust on Treacle Mine Road, and so on
ground = Image.open(ART2 + 'street-ground-sheet.webp').convert('RGBA')
ground.resize((1024, 512), Image.LANCZOS).save(OUT + 'street-ground-sheet.webp', 'WEBP', quality=88, method=6)
import random
rnd = random.Random(7)
patches = 0
for job in dress.get('ground', []):
    w = now_walk()
    spots = [c for c in sorted(w) if seg_dist(c, job['line']) <= job['reach'] and all((c[0] + a, c[1] + b) in w for a in (-1, 0, 1) for b in (-1, 0, 1))]
    rnd.shuffle(spots)
    laid = []
    for c in spots:
        if len(laid) >= job['count']: break
        if any(abs(c[0] - q[0]) + abs(c[1] - q[1]) < 5 for q in laid): continue
        laid.append(c)
        row, col = rnd.choice(job['cells'])
        wx, wy = CW * (c[0] - c[1]), CH * (c[0] + c[1])
        order += 1
        put({'tex': 'res://assets/city/landmarks/street-ground-sheet.webp', 'src': [col * 256 + 12, row * 256 + 64, 232, 128],
             'dst': [round(wx - 72, 2), round(wy - 40, 2), 145, 80], 'flat': True, 'order': order, 'landmark': 'dressing'})
        patches += 1
print(patches, 'ground patches laid')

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
assert lost <= 12, f'{lost} squares can no longer be reached'
if lost > 0:
    # a pocket or two walled in behind something: closed, so nobody is ever put there
    pocket = reach(walk, start) - reach(after, start) - (walk - after)
    shut(pocket)
    after -= pocket
    print('closed', len(pocket), 'walled-in square(s)')
for st in out:
    c = tuple(st['stand'])
    if c not in after:
        c = min(after, key=lambda a: abs(a[0] - c[0]) + abs(a[1] - c[1]))
        assert abs(c[0] - st['stand'][0]) + abs(c[1] - st['stand'][1]) <= 4, (st['name'], 'nowhere to stand')
        st['stand'] = list(c)
for m in maps.values():
    for d in m['doors']:
        assert tuple(d['cell']) in after or not any(tuple(d['cell']) == tuple(c) for c in (walk - after)), ('a door has been closed off', d['id'], d['cell'])
# ordinary houses that have been given a night sheet of their own (same canvas as the day picture)
HOUSE_GLOWS = {'res://assets/city/northwest/u-bc7d446a5d68.webp': 'art-review/lantern-row/u-bc7d446a5d68-lights.webp'}
for tex, src in HOUSE_GLOWS.items():
    dst = 'godot/' + tex[len('res://'):-5] + '-lights.webp'
    if Image.open(src).size == Image.open('godot/' + tex[len('res://'):]).size:
        Image.open(src).save(dst, 'WEBP', lossless=True)
        for m in maps.values():
            for sp in m['sprites']:
                if sp['tex'] == tex: sp['glow'] = 'res://' + dst[len('godot/'):]
# The commonest ordinary houses have a night sheet too (art-review/house-lights-v1, same canvas as the day
# picture). About two placements in three are lit, chosen by where the house stands, so a row is not all alike.
import zlib
os.makedirs('godot/assets/city/lights', exist_ok=True)
lit = {}
for src in sorted(glob.glob('art-review/house-lights-v1/*-lights.webp')):
    name = os.path.basename(src)[:-len('-lights.webp')]
    shutil.copy(src, 'godot/assets/city/lights/' + name + '-lights.webp')
    lit[name + '.webp'] = 'res://assets/city/lights/' + name + '-lights.webp'
for m in maps.values():
    for sp in m['sprites']:
        base = os.path.basename(sp['tex'])
        if base in lit and 'landmark' not in sp:
            if zlib.crc32(('%s %d %d' % (base, round(sp['dst'][0]), round(sp['dst'][1]))).encode()) % 3 != 0:
                sp['glow'] = lit[base]
            else:
                sp.pop('glow', None)
for f, m in maps.items(): json.dump(m, open(f, 'w'))
json.dump(index, open('godot/data/city-index.json', 'w'))
undo['files'] = {f: u for f, u in undo['files'].items() if u['sprites'] or u['walk'] or u['lights']}
json.dump({'landmarks': out, 'posts': posts, 'undo': undo}, open(DATA, 'w'))
print('ok:', len(out), 'landmarks; streets still joined up')
