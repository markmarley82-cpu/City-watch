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
cast = {'cell': list(CELL), 'street': {}, 'combat': {}}
for kind, pattern in (('street', '*.webp'), ('combat', 'combat/*.webp')):
    os.makedirs(os.path.join(OUT, kind), exist_ok=True)
    for f in sorted(glob.glob(os.path.join(SRC, pattern))):
        name = os.path.basename(f)[:-5]
        im = Image.open(f).convert('RGBA')
        want = (1920, 896) if kind == 'street' else (1920, 4032)
        if im.size != want:
            print('SKIP', kind, name, im.size); continue
        box = im.crop((0, 0) + CELL).split()[3].point(lambda a: 255 if a > 40 else 0).getbbox()
        if box is None:
            print('EMPTY', kind, name); continue
        # Feet: the middle of the lowest band of the figure.
        low = im.crop((0, box[3] - 24, CELL[0], box[3])).split()[3].point(lambda a: 255 if a > 40 else 0).getbbox()
        cast[kind][name] = {'visible': box[3] - box[1], 'foot': [round((low[0] + low[2]) / 2), box[3] - 4], 'wide': box[2] - box[0]}
        shutil.copyfile(f, os.path.join(OUT, kind, name + '.webp'))
n = 0
for f in glob.glob(os.path.join(SRC, 'portraits/*.webp')):
    shutil.copyfile(f, os.path.join(ROOT, 'godot/assets/portraits', os.path.basename(f))); n += 1
json.dump(cast, open(os.path.join(ROOT, 'godot/data/cast.json'), 'w'), indent=1, sort_keys=True)
print(len(cast['street']), 'street sheets,', len(cast['combat']), 'combat sheets,', n, 'portraits')
for kind in ('street', 'combat'):
    for k, v in cast[kind].items(): print(kind, k, v)
