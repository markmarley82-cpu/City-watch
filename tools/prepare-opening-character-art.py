#!/usr/bin/env python3
"""Package the recovered City-Watch-Opening-Cast.zip paintings for issue #23.

Usage: python3 tools/prepare-opening-character-art.py UNPACKED/opening-characters-v1
Requires Pillow. No repainting, interpolation of poses, or synthetic rotations.
"""
import argparse
import hashlib
import json
import shutil
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'art-review/opening-characters-v1'
PEOPLE = ['runner', 'trader', 'carter', 'lookout', 'clerk', 'hobb', 'collector']
ACTIONS = ['idle', 'walk', 'attack', 'guard', 'hit', 'shove', 'restrain', 'surrender', 'down']
FIGHTERS = ['hobb', 'lookout', 'collector']
CW, CH = 128, 160


def cell(atlas, row, col):
    return atlas.crop((col * CW, row * CH, (col + 1) * CW, (row + 1) * CH))


def backdrop(size, kind):
    colors = {'pale': (224, 216, 195), 'dark': (38, 43, 43), 'cobbles': (89, 85, 76)}
    im = Image.new('RGB', size, colors[kind])
    if kind == 'cobbles':
        d = ImageDraw.Draw(im)
        for y in range(0, size[1], 14):
            for x in range(-28 if (y // 14) % 2 else 0, size[0], 56):
                d.rounded_rectangle((x + 1, y + 1, x + 54, y + 12), radius=3,
                                    fill=(105, 101, 90), outline=(68, 66, 59))
    return im


def reviews(atlases):
    board = backdrop((len(PEOPLE) * 160, 350), 'dark')
    draw = ImageDraw.Draw(board)
    for i, name in enumerate(PEOPLE):
        x = i * 160
        draw.text((x + 8, 8), name, fill=(245, 231, 194))
        im = cell(atlases[name], 0, 0)
        board.paste(im, (x + 16, 25), im)
        portrait = Image.open(OUT / f'opening-{name}-portrait.webp').convert('RGBA')
        board.paste(portrait, (x + 32, 215), portrait)
    board.save(OUT / 'contact-sheet.webp', lossless=True, method=6)
    for title, names, rows in [('idle-walk-review', PEOPLE, [0, 1]),
                               ('combat-review', FIGHTERS, list(range(2, 9)))]:
        frames = []
        for f in range(6):
            board = backdrop((len(names) * 160, len(rows) * 184 + 28), 'dark')
            draw = ImageDraw.Draw(board)
            for i, name in enumerate(names):
                draw.text((i * 160 + 8, 8), name, fill=(245, 231, 194))
                for j, row in enumerate(rows):
                    draw.text((i * 160 + 6, j * 184 + 29), ACTIONS[row], fill=(245, 231, 194))
                    im = cell(atlases[name], row, f)
                    board.paste(im, (i * 160 + 16, j * 184 + 45), im)
            frames.append(board)
        frames[0].save(OUT / f'{title}.webp', save_all=True, append_images=frames[1:],
                       duration=160, loop=0, lossless=True, method=6)
    # Every pose, on three opaque surfaces: inspect actual composited alpha.
    for kind in ['pale', 'dark', 'cobbles']:
        board = backdrop((18 * CW, 9 * CH + 24), kind)
        d = ImageDraw.Draw(board)
        for i, name in enumerate(FIGHTERS):
            d.text((i * 6 * CW + 8, 6), name, fill=(150, 90, 30))
            im = atlases[name]
            board.paste(im, (i * 6 * CW, 24), im)
        board.save(OUT / f'alpha-{kind}.webp', lossless=True, method=6)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    entries, atlases = [], {}
    for name in PEOPLE:
        atlas_name = f'opening-{name}.webp'
        atlas = Image.open(args.source / atlas_name).convert('RGBA')
        assert atlas.size == (768, 1440), atlas_name
        if name == 'lookout':
            # Original guard frame 0 looks right. Use the intact left-facing
            # painted guard frame 1 at both attack bookends and guard start.
            left_guard = cell(atlas, 3, 1)
            for row, col in [(2, 0), (2, 5), (3, 0)]:
                atlas.paste(left_guard, (col * CW, row * CH))
            atlas.save(OUT / atlas_name, lossless=True, method=6)
        else:
            shutil.copyfile(args.source / atlas_name, OUT / atlas_name)
        atlases[name] = atlas
        portrait_name = f'opening-{name}-portrait.webp'
        shutil.copyfile(args.source / portrait_name, OUT / portrait_name)
        entries.extend([
            dict(id=f'opening-{name}', file=atlas_name,
                 realRows=ACTIONS if name in FIGHTERS else ACTIONS[:2],
                 frameSize=[128, 160], grid=[6, 9], footPoint=[64, 152], reviewOnly=True),
            dict(id=f'opening-{name}', file=portrait_name, realRows=[], reviewOnly=True),
        ])
    (OUT / 'manifest.json').write_text(json.dumps(entries, indent=2) + '\n')
    reviews(atlases)
    print(f'Prepared {len(entries)} character files in {OUT}')


if __name__ == '__main__':
    main()
