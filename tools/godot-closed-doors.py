#!/usr/bin/env python3
"""Closed doors over black doorways (Mark's play test; ChatGPT's orders #473-#479).

For every room in godot/data/rooms.json, a door painted for it as godot/assets/rooms/fx/<room id>-door-closed.webp
(and -night.webp to match a night painting) is recorded as room['closed_door']: the pictures and the leaf's outline in
the painting's own pixels. room.gd draws it over the painting, under the people, and clicking the leaf takes you
out. Runs at the end of tools/godot-street-daynight.py, so it survives the other tools rewriting rooms.json."""
import json, os
import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.spatial import ConvexHull

FX, P = 'godot/assets/rooms/fx/', 'godot/data/rooms.json'
data = json.load(open(P))
n = 0
for r in data['rooms']:
    # ChatGPT names the pictures by the short name (smithy-door-closed), the rooms are lm-shop-smithy: try both.
    rid = r['id']
    names = [rid] + [rid[len(pre):] for pre in ('lm-shop-', 'lm-', 'shop-') if rid.startswith(pre)]
    day = night = None
    for nm in names:
        for d in (FX + nm + '-door-closed.webp', FX + nm + '-door-closed-day.webp'):
            if os.path.exists(d): day = d; night = FX + nm + '-door-closed-night.webp'; break
        if day: break
    if not day or r['id'].endswith('-back'):
        r.pop('closed_door', None)
        continue
    im = Image.open(day).convert('RGBA')
    size = Image.open(r['image'].replace('res://', 'godot/')).size
    if im.size != size:      # painted for an older picture of the room: it would sit in the wrong place
        print('  skipped', r['id'], '- door is', im.size, 'but the painting is', size)
        r.pop('closed_door', None)
        continue
    a = np.asarray(im)[..., 3] > 60
    lab, k = ndimage.label(a)
    assert k, (r['id'], 'empty door picture')
    biggest = 1 + int(np.argmax(ndimage.sum(a, lab, range(1, k + 1))))
    ys, xs = np.nonzero(lab == biggest)
    pts = np.stack([xs, ys], 1)[:: max(1, len(xs) // 3000)]
    leaf = [[int(pts[i][0]), int(pts[i][1])] for i in ConvexHull(pts).vertices]
    door = {'image': 'res://' + day[len('godot/'):], 'leaf': leaf}
    if os.path.exists(night):
      if Image.open(night).size == size:
        door['night'] = 'res://' + night[len('godot/'):]
    r['closed_door'] = door
    n += 1
# Rooms painted small in the middle of a big canvas (13 Dec: the Scrivener's office looked tiny on screen): record
# the painted part, so the camera can frame that instead of the empty black round it.
framed = 0
for r in data['rooms']:
    r.pop('frame', None)
    im = np.asarray(Image.open(r['image'].replace('res://', 'godot/')).convert('RGB'))
    ys, xs = np.nonzero(im.max(2) > 16)
    x0, y0, x1, y1 = int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())
    if (x1 - x0) * (y1 - y0) < 0.4 * im.shape[0] * im.shape[1]:
        r['frame'] = [x0, y0, x1, y1]
        framed += 1
print(framed, 'small rooms framed to their painting')
json.dump(data, open(P, 'w'), indent=1)
print(n, 'rooms with a painted closed door')
