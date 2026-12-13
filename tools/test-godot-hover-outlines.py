#!/usr/bin/env python3
"""Run the importer as a CLI against minimal game-shaped fixtures."""
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from PIL import Image, ImageDraw

IMPORTER = Path(sys.argv[1] if len(sys.argv) > 1 else 'tools/godot-hover-outlines.py').resolve()
with TemporaryDirectory() as tmp:
    root = Path(tmp)
    src = root / 'art-review/hover-outlines-v1'
    src.mkdir(parents=True)
    (root / 'godot/data').mkdir(parents=True)
    (root / 'godot/rooms').mkdir(parents=True)
    rooms = [
        {'id': 'guild-thieves', 'image': 'res://rooms/t.webp', 'hotspots': [{'id': 'counter'}]},
        {'id': 'guild-beggars', 'image': 'res://rooms/b.webp', 'hotspots': [{'id': 'counter'}, {'id': 'three-balls'}]},
    ]
    (root / 'godot/data/rooms.json').write_text(json.dumps({'rooms': rooms}))
    for room in rooms:
        Image.new('RGB', (130, 60)).save(root / room['image'].replace('res://', 'godot/'))
    for key, x in [('guild-thieves--counter', 10), ('guild-beggars--counter', 70)]:
        im = Image.new('RGBA', (130, 60))
        ImageDraw.Draw(im).rectangle((x, 10, x + 20, 30), outline='white', width=2)
        im.save(src / f'{key}.png')
    im = Image.new('RGBA', (130, 60))
    for x in [10, 50, 90]:
        ImageDraw.Draw(im).ellipse((x, 10, x + 20, 30), outline='white', width=2)
    im.save(src / 'three-balls.png')
    run = lambda **kw: subprocess.run([sys.executable, str(IMPORTER)], cwd=root, text=True, capture_output=True, **kw)
    run(check=True)
    shapes = json.loads((root / 'godot/data/hover-shapes.json').read_text())
    assert set(shapes) == {'guild-thieves--counter', 'guild-beggars--counter', 'three-balls'}
    assert max(p[0] for p in shapes['guild-thieves--counter'][0]) == 30
    assert min(p[0] for p in shapes['guild-beggars--counter'][0]) == 70
    balls = shapes['three-balls']
    assert len(balls) == 3
    for x, poly in zip([10, 50, 90], balls):
        assert min(p[0] for p in poly) == x and max(p[0] for p in poly) == x + 20
    for key in shapes:
        with Image.open(root / 'godot/assets/rooms/outlines' / f'{key}.webp') as output:
            assert output.size == (130, 60)
    (src / 'three-balls.png').rename(src / 'counter.png')
    rejected = run()
    assert rejected.returncode != 0 and 'ambiguous hotspot' in rejected.stderr
    (src / 'counter.png').unlink()
    Image.new('RGBA', (129, 60), 'white').save(src / 'three-balls.png')
    rejected = run()
    assert rejected.returncode != 0 and 'does not match room' in rejected.stderr
print('PASS: separate duplicate assets, three disconnected balls, exact size, and reject ambiguous filenames')
