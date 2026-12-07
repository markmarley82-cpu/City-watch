#!/usr/bin/env python3
"""Installs the character art from art-review/characters-v2 into the Godot game.

  python3 tools/godot-cast.py

Copies the street sheets (6x2 cells of 320x448: idle, walk), the combat sheets
(6x9 cells: idle, walk, attack, guard, hit, shove, restrain, surrender, down) and
the portraits, and measures each figure so the game can stand it on the ground at
the right size: writes godot/data/cast.json with, per sheet, the figure's height
in pixels and where its feet are in the cell (from the first idle frame).
"""
import json, os, shutil, glob
from PIL import Image
ROOT = os.path.join(os.path.dirname(__file__), '..')
SRC = os.path.join(ROOT, 'art-review/characters-v2')
OUT = os.path.join(ROOT, 'godot/assets/cast')
CELL = (320, 448)
# Files that go in under the name the game already uses for that person.
RENAME = {('street', 'street-pie-seller'): 'opening-trader'}
cast = {'cell': list(CELL), 'street': {}, 'combat': {}}
for kind, pattern in (('street', '*.webp'), ('combat', 'combat/*.webp'), ('combat', 'fight/*.webp')):
    os.makedirs(os.path.join(OUT, kind), exist_ok=True)
    for f in sorted(glob.glob(os.path.join(SRC, pattern))):
        name = os.path.basename(f)[:-5]
        if kind == 'street' and name == 'opening-trader' and os.path.exists(os.path.join(SRC, 'street-pie-seller.webp')):
            continue   # the street "opening-trader" is the pie seller, not Mr Hobb
        name = RENAME.get((kind, name), name)
        im = Image.open(f).convert('RGBA')
        want = (1920, 896) if kind == 'street' else (1920, 4032)
        if im.size != want:
            print('SKIP', kind, name, im.size); continue
        box = im.crop((0, 0) + CELL).split()[3].point(lambda a: 255 if a > 40 else 0).getbbox()
        if box is None:
            print('EMPTY', kind, name); continue
        # Feet: the middle of the lowest band of the figure.
        low = im.crop((0, box[3] - 24, CELL[0], box[3])).split()[3].point(lambda a: 255 if a > 40 else 0).getbbox()
        # Does the walk row really walk? Compare the legs of neighbouring walk frames.
        import numpy as np
        arr = np.array(im).astype(int)
        moves = []
        for i in range(6):
            a = arr[448 + 300:896, i * 320:(i + 1) * 320]; b = arr[448 + 300:896, ((i + 1) % 6) * 320:((i + 1) % 6 + 1) * 320]
            m = (a[..., 3] > 40) | (b[..., 3] > 40)
            moves.append(float(np.abs(a[..., :3] - b[..., :3])[m].mean()) if m.any() else 0.0)
        cast[kind][name] = {'visible': box[3] - box[1], 'foot': [round((low[0] + low[2]) / 2), box[3] - 4], 'wide': box[2] - box[0], 'walks': sum(moves) / 6 > 8.0}
        shutil.copyfile(f, os.path.join(OUT, kind, name + '.webp'))
n = 0
for f in glob.glob(os.path.join(SRC, 'portraits/*.webp')):
    shutil.copyfile(f, os.path.join(ROOT, 'godot/assets/portraits', os.path.basename(f))); n += 1
for src, dst in (('effects/death.png', 'godot/assets/battle/death.png'), ('effects/watch-disorganiser-pocket.webp', 'godot/assets/ui/watch-disorganiser-pocket.webp')):
    if os.path.exists(os.path.join(SRC, src)):
        shutil.copyfile(os.path.join(SRC, src), os.path.join(ROOT, dst))
# Other art that drops straight in when it has been delivered.
for src, dst in (('art-review/ui-v1/map-sheet.webp', 'godot/assets/ui/map-sheet.webp'),):
    if os.path.exists(os.path.join(ROOT, src)):
        shutil.copyfile(os.path.join(ROOT, src), os.path.join(ROOT, dst)); print('installed', dst)
for f in glob.glob(os.path.join(ROOT, 'art-review/carts-v2/*.webp')):
    want = os.path.join(ROOT, 'godot/assets/carts', os.path.basename(f))
    if os.path.exists(want) and Image.open(f).size == Image.open(want).size:
        shutil.copyfile(f, want); print('installed cart', os.path.basename(f))
    else:
        print('SKIP cart', os.path.basename(f), Image.open(f).size)
json.dump(cast, open(os.path.join(ROOT, 'godot/data/cast.json'), 'w'), indent=1, sort_keys=True)
print(len(cast['street']), 'street sheets,', len(cast['combat']), 'combat sheets,', n, 'portraits')
for kind in ('street', 'combat'):
    for k, v in cast[kind].items(): print(kind, k, v)
