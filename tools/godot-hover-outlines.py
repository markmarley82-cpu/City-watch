#!/usr/bin/env python3
"""Import native-size room hover-outlines and room-picture hit polygons.

Unique hotspot IDs keep their existing filename/key, e.g. lm-shop-cobbler-2.
A duplicate hotspot ID is ambiguous and must be named room-id--hotspot-id,
e.g. guild-thieves--counter.png; the WebP and JSON key use the same stem.
A disconnected stroke yields one polygon per component, never one shared hull.
"""
import json
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.spatial import ConvexHull, QhullError

SRC = Path('art-review/hover-outlines-v1')
OUT = Path('godot/assets/rooms/outlines')
ROOMS = Path('godot/data/rooms.json')
DATA = Path('godot/data/hover-shapes.json')


def sources(rooms):
    by_spot = defaultdict(list)
    for room in rooms.values():
        for hotspot in room.get('hotspots', []):
            by_spot[hotspot['id']].append(room['id'])
    resolved = {}
    for src in sorted(SRC.glob('*.png')):
        sid = src.stem
        if '--' in sid:
            rid, sid = sid.split('--', 1)
            if rid not in by_spot.get(sid, []):
                raise ValueError(f'{src}: no hotspot {sid!r} in room {rid!r}')
        else:
            matches = by_spot.get(sid, [])
            if not matches:
                raise ValueError(f'{src}: no hotspot {sid!r}')
            if len(matches) != 1:
                expected = ', '.join(f'{rid}--{sid}.png' for rid in matches)
                raise ValueError(f'{src}: ambiguous hotspot; use one of {expected}')
            rid = matches[0]
        key = f'{rid}--{sid}' if len(by_spot[sid]) > 1 else sid
        if key in resolved:
            raise ValueError(f'{src}: more than one source outline for {key!r}')
        resolved[key] = (src, rooms[rid])
    return resolved


def polygons(stroke):
    # Eight-connected components keep diagonally painted strokes connected. Do
    # not dilate/close between components: close but separate objects must not
    # light up when the player points at the space between them.
    labels, _ = ndimage.label(stroke, structure=np.ones((3, 3), dtype=bool))
    result = []
    for component, bounds in enumerate(ndimage.find_objects(labels), start=1):
        ys, xs = np.nonzero(labels[bounds] == component)
        if len(xs) < 3:
            continue
        pts = np.stack([xs + bounds[1].start, ys + bounds[0].start], axis=1)
        try:
            hull = ConvexHull(pts)
        except QhullError:
            # A single mathematical line cannot act as a clickable area.
            continue
        result.append(pts[hull.vertices].tolist())
    return result


def bake(stroke, path):
    # Keep the artist's own contour in place. The visible effect is generated
    # separately from the geometry used for hit testing.
    line = ndimage.binary_dilation(stroke, iterations=1)
    glow = ndimage.gaussian_filter(line.astype(np.float32), 5) * 2.2
    alpha = np.maximum(line, np.minimum(glow, 1.0) * 0.55)
    rgb = np.where(line[..., None], np.array([255, 236, 170]), np.array([255, 196, 90]))
    lit = np.dstack([rgb, (alpha * 255)]).astype(np.uint8)
    Image.fromarray(lit, 'RGBA').save(path, 'WEBP', lossless=True, method=6)


def main():
    rooms = {room['id']: room for room in json.loads(ROOMS.read_text())['rooms']}
    resolved = sources(rooms)
    OUT.mkdir(parents=True, exist_ok=True)
    shapes = {}
    for key, (src, room) in resolved.items():
        with Image.open(src) as im, Image.open(room['image'].replace('res://', 'godot/', 1)) as day:
            if im.size != day.size:
                raise ValueError(f'{src}: outline size {im.size} does not match room {day.size}')
            stroke = np.asarray(im.convert('RGBA'))[..., 3] > 40
        shape = polygons(stroke)
        if not shape:
            raise ValueError(f'{src}: no usable outline polygons')
        bake(stroke, OUT / f'{key}.webp')
        shapes[key] = shape
    DATA.write_text(json.dumps(shapes, indent=0) + '\n')
    print(len(shapes), 'hover outlines')


if __name__ == '__main__':
    main()
