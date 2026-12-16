#!/usr/bin/env python3
"""Paves the plots left where houses were taken out (Mark, 14 Dec: "remove them and make streets according to lore").

tools/godot-open-streets.py takes ordinary houses out to open the streets, but the painted ground under each house
still shows its stone slab, so the gap looked like an empty building plot. This covers each plot with real paving
from the open street close by. No new art: only the city's own painted cobbles, moved.

Second version (Mark, 15 Dec: "one big square at a time in a jagged pattern ... should have curves"): the first
version copied one diamond per map square from a different spot each time, so every plot edge stepped like a
staircase and the stones changed size from square to square. Now each plot is one smooth shape (the squares
blurred together, so its edges curve), filled with one continuous piece of nearby paving of the same kind of stone,
in pieces of about a house front at most, blended into each other and into the street round them.

It always starts from the ground as painted before any paving (BASE_REF, read from git), so running it again gives
the same picture instead of paving over its own paving. Run after godot-open-streets.py."""
import glob, json, os, io, subprocess
import numpy as np
import cv2
from PIL import Image

CW, CH = 28.0, 14.0
SIGNED = set(json.load(open('tools/street-pass-signed.json'))['sheets']) if os.path.exists('tools/street-pass-signed.json') else set()
BASE_REF = os.environ.get('BASE_REF', 'b72d4640')     # the last commit before plots were paved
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

def base_image(path):
    """The ground sheet as it was before any paving."""
    try:
        blob = subprocess.run(['git', 'show', '%s:%s' % (BASE_REF, path)], capture_output=True, check=True).stdout
        return Image.open(io.BytesIO(blob)).convert('RGBA')
    except subprocess.CalledProcessError:
        return Image.open(path).convert('RGBA')       # a sheet that didn't exist then has never been paved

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
print('plots:', len(plots), 'squares; paving', len(target), 'from', len(source_ok), 'street squares')

TILE_W, TILE_H = 220, 130        # the biggest single piece of copied paving (about a house front)
SMOOTH = 9.0                     # how much the square-by-square outline is rounded off (pixels)
FEATHER = 5.0                    # how soft the edge of each piece is


def diamonds(cells, centre, shape, grow=1.0):
    m = np.zeros(shape, np.uint8)
    pts = []
    for c in cells:
        x, y = centre(c)
        pts.append(np.array([[x - CW * grow, y], [x, y - CH * grow], [x + CW * grow, y], [x, y + CH * grow]], np.int32))
    if pts: cv2.fillPoly(m, pts, 255)
    return m


changed_sheets = 0
for f, m in maps.items():
    x0, y0 = min(g['x'] for g in m['ground']), min(g['y'] for g in m['ground'])
    sheets = []
    for g in m['ground']:
        path = g['file'].replace('res://', 'godot/')
        sheets.append((g, path, base_image(path)))
    x1 = max(g['x'] + im.width for g, _, im in sheets); y1 = max(g['y'] + im.height for g, _, im in sheets)
    orig = np.zeros((y1 - y0, x1 - x0, 4), np.uint8)
    for g, _, im in sheets: orig[g['y'] - y0:g['y'] - y0 + im.height, g['x'] - x0:g['x'] - x0 + im.width] = np.asarray(im)
    H, W = orig.shape[:2]
    def centre(c): return int(CW * (c[0] - c[1]) - x0), int(CH * (c[0] + c[1]) - y0)
    def on(c):
        x, y = centre(c)
        return 0 <= x < W and 0 <= y < H
    mine = [c for c in sorted(target) if on(c) and orig[centre(c)[1], centre(c)[0], 3] > 0]
    out = orig[..., :3].astype(np.float32)
    if mine:
        painted = orig[..., 3] > 200
        # Where paving may be copied from: open street, well clear of the plots, fully painted.
        src = diamonds([c for c in source_ok if on(c)], centre, (H, W), 1.05) > 0
        src = cv2.erode((src & painted).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
        # The plots as one smooth shape: the squares, blurred together and cut again, so edges curve.
        raw = diamonds(mine, centre, (H, W), 1.12)
        shape = cv2.GaussianBlur(raw.astype(np.float32), (0, 0), SMOOTH) > 127
        shape &= orig[..., 3] > 0
        # How coarse the stones are, everywhere: big setts, small cobbles and flags read differently.
        lum = cv2.cvtColor(orig[..., :3], cv2.COLOR_RGB2GRAY).astype(np.float32)
        b9 = cv2.blur(lum, (9, 9))
        coarse = np.sqrt(np.maximum(cv2.blur((b9 - cv2.blur(b9, (31, 31))) ** 2, (31, 31)), 0))
        n, lab, stats, cent = cv2.connectedComponentsWithStats(shape.astype(np.uint8), 8)
        src_pts = np.array([centre(c) for c in source_ok if on(c)])
        pieces = 0
        for k in range(1, n):
            bx, by, bw, bh, area = stats[k]
            if area < 20: continue
            # Big plots in pieces; each piece a single run of paving, its edges blended. A piece with no clean
            # run of street big enough nearby is split in four and tried again, down to about two squares.
            todo = [(tx, ty, TILE_W, TILE_H) for ty in range(by, by + bh, TILE_H) for tx in range(bx, bx + bw, TILE_W)]
            while todo:
                tx, ty, tw, th = todo.pop()
                pad = max(8, min(24, tw // 6))
                ax0, ay0 = max(0, tx - pad), max(0, ty - pad)
                ax1, ay1 = min(W, tx + tw + pad), min(H, ty + th + pad)
                if ax1 - ax0 < 4 or ay1 - ay0 < 4 or tw < 1 or th < 1: continue
                piece = (lab[ay0:ay1, ax0:ax1] == k)
                core = np.zeros_like(piece); core[ty - ay0:ty - ay0 + th, tx - ax0:tx - ax0 + tw] = True
                piece &= cv2.dilate(core.astype(np.uint8), np.ones((2 * pad + 1, 2 * pad + 1), np.uint8)) > 0
                if piece.sum() < 20: continue
                ys, xs = np.where(piece)
                cx, cy = xs.mean() + ax0, ys.mean() + ay0
                ringm = (cv2.dilate(piece.astype(np.uint8), np.ones((41, 41), np.uint8)) > 0) & ~piece
                ring_src = ringm & src[ay0:ay1, ax0:ax1]
                want = float(np.median(coarse[ay0:ay1, ax0:ax1][ring_src])) if ring_src.sum() > 50 else None
                want_col = orig[ay0:ay1, ax0:ax1, :3][ring_src].reshape(-1, 3).mean(0) if ring_src.sum() > 50 else None
                d2 = (src_pts[:, 0] - cx) ** 2 + (src_pts[:, 1] - cy) ** 2
                best, best_score = None, None
                need = 0.96 if tw > 60 else 0.85
                for i in np.argsort(d2, kind='stable')[:160]:
                    dx, dy = int(round(src_pts[i, 0] - cx)), int(round(src_pts[i, 1] - cy))
                    sy0, sx0 = ay0 + dy, ax0 + dx
                    if sx0 < 0 or sy0 < 0 or sx0 + (ax1 - ax0) > W or sy0 + (ay1 - ay0) > H: continue
                    if src[sy0:sy0 + (ay1 - ay0), sx0:sx0 + (ax1 - ax0)][piece].mean() < need: continue
                    got = float(np.median(coarse[sy0:sy0 + (ay1 - ay0), sx0:sx0 + (ax1 - ax0)][piece]))
                    score = (abs(got - want) / (want + 1.0) if want is not None else 0.0) + 0.0004 * float(np.sqrt(d2[i]))
                    if want_col is not None:
                        # and the same colour of stone: grey flags stay grey, brown cobbles brown
                        col = orig[sy0:sy0 + (ay1 - ay0), sx0:sx0 + (ax1 - ax0), :3][piece].reshape(-1, 3).mean(0)
                        score += float(np.abs(col - want_col).mean()) / 40.0
                    if best_score is None or score < best_score:
                        best, best_score = (dx, dy), score
                if best is None:
                    if tw > 60:
                        hw, hh = tw // 2, th // 2
                        todo += [(tx, ty, hw, hh), (tx + hw, ty, tw - hw, hh), (tx, ty + hh, hw, th - hh), (tx + hw, ty + hh, tw - hw, th - hh)]
                    continue
                dx, dy = best
                a = cv2.GaussianBlur(piece.astype(np.float32), (0, 0), FEATHER)[..., None]
                a *= (orig[ay0:ay1, ax0:ax1, 3:4] > 0)
                patch = orig[ay0 + dy:ay1 + dy, ax0 + dx:ax1 + dx, :3].astype(np.float32)
                reg = out[ay0:ay1, ax0:ax1]
                reg[:] = reg * (1 - a) + patch * a
                pieces += 1
        print(os.path.basename(f), 'paved', len(mine), 'squares in', pieces, 'pieces')
    canvas = orig.copy()
    canvas[..., :3] = np.clip(out + 0.5, 0, 255).astype(np.uint8)
    for g, path, im in sheets:
        part = canvas[g['y'] - y0:g['y'] - y0 + im.height, g['x'] - x0:g['x'] - x0 + im.width]
        now = np.asarray(Image.open(path).convert('RGBA'))
        if now.shape == part.shape and np.array_equal(part, now): continue
        if os.path.relpath(path) in SIGNED: continue   # hand-painted by the street art pass (#549): never painted over
        Image.fromarray(part, 'RGBA').save(path, quality=90)
        changed_sheets += 1
print('ground sheets repainted:', changed_sheets)
