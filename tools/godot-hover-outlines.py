#!/usr/bin/env python3
"""Hover outlines for things you can look at in rooms (ChatGPT, #454/#455; Mark, 13 Dec: "only when hovered
over should light up").

Each outline in art-review/hover-outlines-v1/ is named for the room spot it belongs to (lm-shop-cobbler-2.png)
and painted at the room picture's own size. It is copied into the game, and the shape it draws round is worked
out from it (the hull of the stroke, a little inside it) so pointing anywhere on the object counts, not just
the floor in front of it. Shapes go to godot/data/hover-shapes.json in the room picture's pixels. Safe to run
again."""
import glob, json, os
import numpy as np
from PIL import Image
from scipy.spatial import ConvexHull
from scipy import ndimage

SRC, OUT, DATA = 'art-review/hover-outlines-v1/', 'godot/assets/rooms/outlines/', 'godot/data/hover-shapes.json'
rooms = {r['id']: r for r in json.load(open('godot/data/rooms.json'))['rooms']}
spots = {h['id']: r for r in rooms.values() for h in r.get('hotspots', [])}
os.makedirs(OUT, exist_ok=True)
shapes = {}
for f in sorted(glob.glob(SRC + '*.png')):
    sid = os.path.basename(f)[:-4]
    room = spots.get(sid)
    assert room is not None, ('no room spot called', sid)
    im = Image.open(f).convert('RGBA')
    day = Image.open(room['image'].replace('res://', 'godot/'))
    assert im.size == day.size, (sid, im.size, day.size)
    a = np.asarray(im)[..., 3]
    # In the game the line has to read as lit at a glance (Mark: "light up"): ChatGPT's own line, kept where it
    # is, at full strength in lantern gold, with a soft glow either side of it.
    line = ndimage.binary_dilation(a > 40, iterations=1)
    glow = ndimage.gaussian_filter(line.astype(np.float32), 5) * 2.2
    alpha = np.clip(np.maximum(line * 1.0, np.minimum(glow, 1.0) * 0.55), 0, 1)
    rgb = np.where(line[..., None], np.array([255, 236, 170]), np.array([255, 196, 90]))
    lit = np.dstack([rgb, (alpha * 255)]).astype(np.uint8)
    Image.fromarray(lit, 'RGBA').save(OUT + sid + '.webp', 'WEBP', lossless=True, method=6)
    ys, xs = np.nonzero(a > 40)
    pts = np.stack([xs, ys], 1)[:: max(1, len(xs) // 4000)]
    hull = ConvexHull(pts)
    shapes[sid] = [[int(pts[i][0]), int(pts[i][1])] for i in hull.vertices]
json.dump(shapes, open(DATA, 'w'), indent=0)
print(len(shapes), 'hover outlines')
