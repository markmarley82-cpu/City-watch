#!/usr/bin/env python3
"""Put the street art pass (#549) into the game's ground sheets, and check it.

  python3 tools/street-pass-apply.py OVERLAY.webp X Y        paint one world-space overlay in
  python3 tools/street-pass-apply.py --check                 check every ground sheet against git HEAD

OVERLAY is painted at world scale (1 pixel = 1 world pixel); X Y is the world position of its top-left
pixel. Its transparent pixels change nothing. Every ground sheet it covers, in every district, gets the
same pixels, so district copies always line up. Each sheet keeps its own size and its alpha exactly;
the colour is only changed where the sheet already has ground (alpha > 0). Sheets are written lossless
and listed in tools/street-pass-signed.json, so tools/godot-pave-plots.py never paints over them.

--check: for every ground sheet changed since HEAD (or listed as signed), its size and alpha must match
HEAD; prints a pass/fail line. (Doors and walkable squares are map data: art never moves them.)
"""
import glob, io, json, subprocess, sys
import numpy as np
from PIL import Image

SIGNED = 'tools/street-pass-signed.json'


def sheets():
    for f in sorted(glob.glob('godot/data/city-*.json')):
        if f.endswith(('index.json', 'cases.json')):
            continue
        for g in json.load(open(f))['ground']:
            yield f, g['file'].replace('res://', 'godot/'), g['x'], g['y']


def head(path):
    r = subprocess.run(['git', 'show', 'HEAD:' + path], capture_output=True)
    return None if r.returncode else np.asarray(Image.open(io.BytesIO(r.stdout)).convert('RGBA'))


def apply(overlay, ox, oy):
    ov = np.asarray(Image.open(overlay).convert('RGBA'))
    oh, ow = ov.shape[:2]
    signed = json.load(open(SIGNED))
    done = 0
    for _, path, x, y in sheets():
        im = np.asarray(Image.open(path).convert('RGBA')).copy()
        h, w = im.shape[:2]
        x0, y0, x1, y1 = max(x, ox), max(y, oy), min(x + w, ox + ow), min(y + h, oy + oh)
        if x0 >= x1 or y0 >= y1:
            continue
        s = im[y0 - y:y1 - y, x0 - x:x1 - x]
        o = ov[y0 - oy:y1 - oy, x0 - ox:x1 - ox]
        a = (o[..., 3:4].astype(np.float32) / 255.0) * (s[..., 3:4] > 0)
        if not a.any():
            continue
        s[..., :3] = np.clip(s[..., :3] * (1 - a) + o[..., :3] * a + 0.5, 0, 255).astype(np.uint8)
        Image.fromarray(im, 'RGBA').save(path, lossless=True)
        if path not in signed['sheets']:
            signed['sheets'].append(path)
        done += 1
        print('painted', path)
    signed['sheets'].sort()
    json.dump(signed, open(SIGNED, 'w'), indent=1)
    print(done, 'sheets painted')


def check():
    signed = set(json.load(open(SIGNED))['sheets'])
    changed = set(subprocess.run(['git', 'diff', '--name-only', 'HEAD', '--', 'godot/assets/city'],
                                 capture_output=True, text=True).stdout.split())
    bad = 0
    n = 0
    for _, path, _, _ in sheets():
        if path not in changed and path not in signed:
            continue
        n += 1
        now = np.asarray(Image.open(path).convert('RGBA'))
        was = head(path)
        if was is None:
            continue
        if now.shape != was.shape:
            print('SIZE CHANGED', path, was.shape, now.shape); bad += 1; continue
        moved = int((now[..., 3] != was[..., 3]).sum())
        if moved:
            print('ALPHA CHANGED', path, moved, 'pixels'); bad += 1
    print('sheets checked:', n, '| problems:', bad, '|', 'PASS' if bad == 0 else 'FAIL')
    return bad == 0


if __name__ == '__main__':
    if sys.argv[1:2] == ['--check']:
        sys.exit(0 if check() else 1)
    apply(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
