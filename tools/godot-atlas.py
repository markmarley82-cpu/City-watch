#!/usr/bin/env python3
"""The illustrated city atlas (art-review/atlas-v1) made ready for the PC game's map screen.

Each detail tile is ground + buildings + bridges flattened into one picture; the street-name and
place-name sheets stay separate so the game shows one set at a time.
World to detail pixels: (world - (-10500, -500)) * 4/15; six 1600 x 1280 tiles, three across, two down."""
import os, shutil
from PIL import Image
SRC = 'art-review/atlas-v1/'
OUT = 'godot/assets/ui/atlas/'
os.makedirs(OUT, exist_ok=True)
for c in range(3):
    for r in range(2):
        stem = SRC + 'citywide/atlas-detail-c%d-r%d-' % (c, r)
        base = Image.open(stem + 'ground.webp').convert('RGBA')
        assert base.size == (1600, 1280), base.size
        for layer in ('buildings', 'bridges'):
            top = Image.open(stem + layer + '.webp').convert('RGBA')
            assert top.size == base.size
            base.alpha_composite(top)
        base.convert('RGB').save(OUT + 'detail-%d-%d.webp' % (c, r), 'WEBP', quality=92, method=6)
        for layer in ('streets', 'places'):
            im = Image.open(stem + layer + '.webp').convert('RGBA')
            assert im.size == (1600, 1280)
            im.save(OUT + '%s-%d-%d.webp' % (layer, c, r), 'WEBP', lossless=True)
city = Image.open(SRC + 'atlas-city-base.webp'); assert city.size == (2400, 1280)
city.convert('RGB').save(OUT + 'city.webp', 'WEBP', quality=92, method=6)
labels = Image.open(SRC + 'atlas-city-labels.png').convert('RGBA'); assert labels.size == (2400, 1280)
labels.save(OUT + 'city-labels.webp', 'WEBP', lossless=True)
pins = Image.open(SRC + 'atlas-waypoint-indicators.png'); assert pins.size == (192, 64)
shutil.copy(SRC + 'atlas-waypoint-indicators.png', OUT + 'pins.png')
print('atlas ready:', len(os.listdir(OUT)), 'files')
