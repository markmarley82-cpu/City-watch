#!/usr/bin/env python3
"""The illustrated city atlas (art-review/atlas-v1) made ready for the PC game's map screen.

The painted sheets carry the ground, the houses and the bridges, and this tool only joins them: it
draws nothing of its own. The NAMES on the map are lettered by the game itself from streets.json,
the doors and landmarks.json (godot/data/atlas-edits.json renames, hides, enlarges, nudges or adds
one), so a new street or shop is named on the map with no repainting.

A named building that is not painted on the sheets yet is listed at the end: that is an art job.
tools/godot-atlas-drawn.json says which buildings are painted; add to it when a repainted tile arrives.

World to detail pixels: (world - (-10500, -500)) * 4/15; six 1600 x 1280 tiles, three across, two down."""
import glob, json, os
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
city = Image.open(SRC + 'atlas-city-base.webp'); assert city.size == (2400, 1280)
city.convert('RGB').save(OUT + 'city.webp', 'WEBP', quality=92, method=6)
labels = Image.open(SRC + 'atlas-city-labels.png').convert('RGBA'); assert labels.size == (2400, 1280)
labels.save(OUT + 'city-labels.webp', 'WEBP', lossless=True)
pins = Image.open(SRC + 'atlas-waypoint-indicators.png'); assert pins.size == (192, 64)
pins.save(OUT + 'pins.png')
marks = Image.open(SRC + 'atlas-marks.png'); assert marks.size == (512, 128)   # eight 64 px marks: door, shut door, you, trail, case, trouble, way out, spare
marks.save(OUT + 'marks.png')
# The painted name sheets are not used: the game letters the names itself.
for old in glob.glob(OUT + 'streets-*') + glob.glob(OUT + 'places-*'):
    os.remove(old)
print('atlas ready')
drawn = json.load(open('tools/godot-atlas-drawn.json'))['landmarks']
for l in json.load(open('godot/data/landmarks.json'))['landmarks']:
    n = l['name']
    if n not in drawn or abs(l['front'][0] - drawn[n][0]) + abs(l['front'][1] - drawn[n][1]) > 1:
        x, y = (l['pos'][0] + 10500) * 4 / 15, (l['pos'][1] + 500) * 4 / 15
        print('  not painted on the map yet (art job): %s, %dx%d squares, front corner at detail pixel (%d, %d) = tile c%d-r%d (%d, %d)'
              % (l['label'], l['size'], l['size'], x, y, x // 1600, y // 1280, x % 1600, y % 1280))
