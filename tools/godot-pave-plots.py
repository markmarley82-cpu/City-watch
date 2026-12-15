#!/usr/bin/env python3
"""Paves the plots left where houses were taken out (Mark, 14 Dec: "remove them and make streets according to lore").

tools/godot-open-streets.py takes ordinary houses out to open the streets, but the painted ground under each house
still shows its stone slab, so the gap looked like an empty building plot. This clones real cobbles from the
nearest open street onto each plot, a diamond at a time with soft edges, so the plot reads as street. No new art:
only the city's own painted cobbles, moved. Run after godot-open-streets.py. Running it again gives the same
picture: the cobbles are only ever taken from street that is never painted over."""
import glob, json, os, hashlib
import numpy as np
from PIL import Image

CW, CH = 28.0, 14.0
REC = 'godot/data/open-streets.json'
rec = json.load(open(REC))
files = [f for f in sorted(glob.glob('godot/data/city-*.json')) if not f.endswith(('index.json', 'cases.json'))]
maps = {f: json.load(open(f)) for f in files}

def cell(x, y):
    u, v = x / CW, y / CH
    return (round((u + v) / 2), round((v - u) / 2))
_tex, _base = {}, {}
def tex(p):
    if p not in _tex: _tex[p] = Image.open(p.replace('res://', 'godot/')).convert('RGBA')
    return _tex[p]
def footprint(sp):
    """The squares a house stands on (as godot-open-streets.py works them out)."""
    key = (sp['tex'], tuple(sp['src']))
    if key not in _base:
        s = sp['src']; a = np.asarray(tex(sp['tex']).crop((s[0], s[1], s[0] + s[2], s[1] + s[3])))[..., 3] > 40
        ys, xs = np.where(a)
        _base[key] = None if len(xs) < 50 else (xs.min(), int(np.median(xs[ys >= ys.max() - 2])), xs.max(), ys.max())
    b = _base[key]
    if b is None: return set()
    d = sp['dst']; sx, sy = d[2] / sp['src'][2], d[3] / sp['src'][3]
    lx, cx, rx, by = b
    F = cell(d[0] + cx * sx, d[1] + by * sy - CH)
    L, R = max(1, round((cx - lx) * sx / CW)), max(1, round((rx - cx) * sx / CW))
    return {(F[0] - i, F[1] - j) for i in range(L) for j in range(R)}

NB8 = [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy]
plots, standing = set(), set()
for f, u in rec['files'].items():
    for sp in u['sprites']: plots |= footprint(sp)
plots |= {tuple(c) for c in rec.get('plots', [])}     # whole plots, slab and all, from godot-open-streets.py
for m in maps.values():
    for sp in m['sprites']:
        if not sp.get('flat'): standing |= footprint(sp)
walk = set()
for m in maps.values(): walk |= {tuple(c) for c in m['walk']}
ring = {(c[0] + dx, c[1] + dy) for c in plots for dx in range(-2, 3) for dy in range(-2, 3)}
# The slab's pale rim runs a little past the walls: pave the squares round it too, where they are street.
target = (plots | (ring & walk)) - standing
near = target | {(c[0] + dx, c[1] + dy) for c in target for dx, dy in NB8}
near |= {(c[0] + dx, c[1] + dy) for c in near for dx, dy in NB8}
source_ok = sorted(walk - near - standing)
src_arr = np.array(source_ok)
print('plots:', len(plots), 'squares; paving', len(target), 'from', len(source_ok), 'street squares')

# A soft diamond a little bigger than a square, so neighbouring patches blend instead of showing seams.
PW, PH = int(CW * 1.5), int(CH * 1.5)
yy, xx = np.mgrid[-PH:PH + 1, -PW:PW + 1]
dist = np.abs(xx) / (CW * 1.0) + np.abs(yy) / (CH * 1.0)          # 1.0 on the square's own edge
ALPHA = np.clip((1.45 - dist) / 0.5, 0, 1)[..., None]             # solid inside, fading out past the edge

changed_sheets = 0
for f, m in maps.items():
    x0, y0 = min(g['x'] for g in m['ground']), min(g['y'] for g in m['ground'])
    sheets = [(g, Image.open(g['file'].replace('res://', 'godot/')).convert('RGBA')) for g in m['ground']]
    x1 = max(g['x'] + im.width for g, im in sheets); y1 = max(g['y'] + im.height for g, im in sheets)
    canvas = np.zeros((y1 - y0, x1 - x0, 4), np.uint8)
    for g, im in sheets: canvas[g['y'] - y0:g['y'] - y0 + im.height, g['x'] - x0:g['x'] - x0 + im.width] = np.asarray(im)
    orig = canvas.copy()
    out = canvas[..., :3].astype(np.float32)
    H, W = canvas.shape[:2]
    def centre(c): return int(CW * (c[0] - c[1]) - x0), int(CH * (c[0] + c[1]) - y0)
    def inside(px, py): return PW <= px < W - PW and PH <= py < H - PH
    def painted(px, py): return orig[py - PH:py + PH + 1, px - PW:px + PW + 1, 3].min() > 200
    _gcache = {}
    def _coarse(px, py):
        # How big the stones are: how much of the patch's light and shade survives a 9-pixel blur.
        if (px, py) not in _gcache:
            lum = orig[py - PH:py + PH + 1, px - PW:px + PW + 1, :3].astype(np.float32).mean(2)
            k = 9
            pad = np.pad(lum, k // 2, mode='edge')
            cs = pad.cumsum(0).cumsum(1)
            cs = np.pad(cs, ((1, 0), (1, 0)))
            blur = (cs[k:, k:] - cs[:-k, k:] - cs[k:, :-k] + cs[:-k, :-k]) / (k * k)
            _gcache[(px, py)] = float(blur.std())
        return _gcache[(px, py)]
    mine = [c for c in sorted(target) if inside(*centre(c)) and orig[centre(c)[1], centre(c)[0], 3] > 0]
    if not mine: continue
    for c in mine:
        tx, ty = centre(c)
        # one of the nearest open street squares, chosen the same way every run
        d2 = (src_arr[:, 0] - c[0]) ** 2 + (src_arr[:, 1] - c[1]) ** 2
        pick = None
        for i in np.argsort(d2, kind='stable')[:40]:
            s = tuple(src_arr[i]); sx, sy = centre(s)
            if inside(sx, sy) and painted(sx, sy):
                if pick is None: pick = []
                pick.append((sx, sy))
                if len(pick) >= 12: break
        if not pick: continue
        # Copy the paving most common round here, not just the nearest: by the Lady Sybil the nearest street is
        # the plaza's big setts, and copied onto ordinary cobbles they looked like spilled boulders (15 Dec).
        grain = sorted(pick, key=lambda q: _coarse(q[0], q[1]))
        mid = _coarse(*grain[len(grain) // 2])
        pick = [q for q in pick if abs(_coarse(*q) - mid) <= 0.25 * mid + 1.0] or grain[len(grain) // 2:len(grain) // 2 + 1]
        sx, sy = pick[int(hashlib.md5(repr(c).encode()).hexdigest(), 16) % len(pick)]
        patch = orig[sy - PH:sy + PH + 1, sx - PW:sx + PW + 1, :3].astype(np.float32)
        a = ALPHA * (orig[ty - PH:ty + PH + 1, tx - PW:tx + PW + 1, 3:4] > 0)
        reg = out[ty - PH:ty + PH + 1, tx - PW:tx + PW + 1]
        reg[:] = reg * (1 - a) + patch * a
    canvas[..., :3] = np.clip(out + 0.5, 0, 255).astype(np.uint8)
    for g, im in sheets:
        part = canvas[g['y'] - y0:g['y'] - y0 + im.height, g['x'] - x0:g['x'] - x0 + im.width]
        if np.array_equal(part, orig[g['y'] - y0:g['y'] - y0 + im.height, g['x'] - x0:g['x'] - x0 + im.width]): continue
        Image.fromarray(part, 'RGBA').save(g['file'].replace('res://', 'godot/'), quality=90)
        changed_sheets += 1
    print(os.path.basename(f), 'paved', len(mine))
print('ground sheets repainted:', changed_sheets)
