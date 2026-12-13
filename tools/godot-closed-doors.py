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
    day = FX + r['id'] + '-door-closed.webp'
    if not os.path.exists(day):
        r.pop('closed_door', None)
        continue
    im = Image.open(day).convert('RGBA')
    size = Image.open(r['image'].replace('res://', 'godot/')).size
    assert im.size == size, (r['id'], 'door', im.size, 'painting', size)
    a = np.asarray(im)[..., 3] > 60
    lab, k = ndimage.label(a)
    assert k, (r['id'], 'empty door picture')
    biggest = 1 + int(np.argmax(ndimage.sum(a, lab, range(1, k + 1))))
    ys, xs = np.nonzero(lab == biggest)
    pts = np.stack([xs, ys], 1)[:: max(1, len(xs) // 3000)]
    leaf = [[int(pts[i][0]), int(pts[i][1])] for i in ConvexHull(pts).vertices]
    door = {'image': 'res://' + day[len('godot/'):], 'leaf': leaf}
    night = FX + r['id'] + '-door-closed-night.webp'
    if os.path.exists(night):
        assert Image.open(night).size == size, (r['id'], 'night door')
        door['night'] = 'res://' + night[len('godot/'):]
    r['closed_door'] = door
    n += 1
json.dump(data, open(P, 'w'), indent=1)
print(n, 'rooms with a painted closed door')
