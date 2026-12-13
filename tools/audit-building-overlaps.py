#!/usr/bin/env python3
"""Find overlapping non-flat city sprites; write only the reports in build/."""

from dataclasses import dataclass
from functools import lru_cache
import hashlib
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


ALPHA_THRESHOLD = 100
MIN_AREA = 900
MAX_FOOT_DISTANCE = 40
MAX_PREVIEWS = 40


@dataclass
class Sprite:
    tex: str
    src: tuple
    dst: tuple  # Original values for locating the placement in the manifests.
    raster: tuple  # Integer world x, y, width, height.
    old_depth: float
    depth: float
    landmark: bool
    mask: np.ndarray
    bounds: tuple  # Half-open tight world bounds of mask.

    @property
    def foot(self):
        return self.bounds[3] - 1

    def to_json(self):
        return {"tex": self.tex, "dst": self.dst, "landmark": self.landmark, "old_depth": self.old_depth, "depth": self.depth}


@dataclass
class Overlap:
    a: Sprite
    b: Sprite
    area: int
    square: tuple
    order_flip: bool = False

    def to_json(self):
        return {
            "a": self.a.to_json(),
            "b": self.b.to_json(),
            "landmark": self.a.landmark or self.b.landmark,
            "area": self.area,
            "square": self.square,
            "order_reversal": self.order_flip,
            "foot_gap": abs(self.a.foot - self.b.foot),
        }


@lru_cache(maxsize=12)
def texture(godot, tex):
    path = godot / tex.removeprefix("res://")
    with Image.open(path) as img:
        return img.convert("RGBA")


def crop_and_scale(image, src, size):
    x, y, w, h = src
    crop = image.crop((x, y, x + w, y + h))
    if crop.size != size:
        crop = crop.resize(size, Image.Resampling.BILINEAR)
    return crop


@lru_cache(maxsize=128)
def opaque_shape(godot, tex, src, size):
    # Resize alpha before testing it, just as the image is scaled to the dst.
    alpha = crop_and_scale(texture(godot, tex).getchannel("A"), src, size)
    mask = np.asarray(alpha) > ALPHA_THRESHOLD
    rows = np.flatnonzero(mask.any(axis=1))
    if not rows.size:
        return None
    cols = np.flatnonzero(mask.any(axis=0))
    x0, x1 = int(cols[0]), int(cols[-1]) + 1
    y0, y1 = int(rows[0]), int(rows[-1]) + 1
    return mask[y0:y1, x0:x1].copy(), (x0, y0, x1, y1)


@lru_cache(maxsize=None)
def image_digest(godot, tex):
    return hashlib.sha256((godot / tex.removeprefix("res://")).read_bytes()).digest()


def load_sprites(godot):
    districts = [
        p for p in sorted((godot / "data").glob("city-*.json"))
        if p.name not in {"city-index.json", "city-cases.json"}
    ]
    if not districts:
        raise SystemExit("No city district manifests found. Run from the repository root.")

    anchor_path = godot / "data/building-depth.json"
    anchors = json.loads(anchor_path.read_text()) if anchor_path.exists() else {}
    seen = set()
    sprites = {}
    for district in districts:
        with district.open(encoding="utf-8") as stream:
            data = json.load(stream)
        for entry in data["sprites"]:
            if entry["flat"] or entry["dst"][2] >= 1000:
                continue
            tex = entry["tex"]
            dst = tuple(entry["dst"])
            raster = tuple(map(round, dst))
            src = tuple(map(round, entry["src"]))
            # A district-local path is not a new physical placement.
            # Distinct paintings in the same slot still need to be reported.
            key = image_digest(godot, tex), src, raster
            if key in seen:
                if entry.get("landmark") and key in sprites:
                    sprites[key].landmark = True
                continue
            seen.add(key)
            x, y, w, h = raster
            if w <= 0 or h <= 0:
                continue  # No pixels on the world raster.
            try:
                shape = opaque_shape(godot, tex, src, (w, h))
            except OSError as error:
                raise SystemExit(f"{district}: cannot read {tex}: {error}") from error
            if shape is None:
                continue
            mask, (x0, y0, x1, y1) = shape
            front, width = anchors.get(tex.removeprefix("res://assets/city/"), (1.0, 1.0))
            old_depth = dst[1] + dst[3] - dst[2] / 4
            depth = dst[1] + dst[3] * front - dst[2] * width / 4
            sprites[key] = Sprite(
                tex, src, dst, raster, old_depth, depth, bool(entry.get("landmark")),
                mask, (x + x0, y + y0, x + x1, y + y1),
            )
    return len(districts), list(sprites.values())


def overlap(a, b):
    ax0, ay0, ax1, ay1 = a.bounds
    bx0, by0, bx1, by1 = b.bounds
    x0, y0 = max(ax0, bx0), max(ay0, by0)
    x1, y1 = min(ax1, bx1), min(ay1, by1)
    if x1 <= x0 or y1 <= y0 or (x1 - x0) * (y1 - y0) <= MIN_AREA:
        return None
    intersection = (
        a.mask[y0 - ay0:y1 - ay0, x0 - ax0:x1 - ax0]
        & b.mask[y0 - by0:y1 - by0, x0 - bx0:x1 - bx0]
    )
    area = int(np.count_nonzero(intersection))
    if area <= MIN_AREA:
        return None
    # The centre is the centroid of the overlapping pixels, not the centre
    # of the destination rectangles; pixel centres are at n + 0.5.
    yy, xx = np.nonzero(intersection)
    x = x0 + float(xx.mean()) + 0.5
    y = y0 + float(yy.mean()) + 0.5
    square = (round((x / 28 + y / 14) / 2), round((y / 14 - x / 28) / 2))
    return Overlap(a, b, area, square)


def find_pairs(sprites):
    # Sweep the lowest opaque rows; avoid comparing unrelated districts.
    ordered = sorted(sprites, key=lambda s: (s.foot, s.tex, s.raster))
    pairs = []
    start = 0
    for i, b in enumerate(ordered):
        while b.foot - ordered[start].foot > 180:
            start += 1
        for j in range(start, i):
            a = ordered[j]
            flip = (a.old_depth - b.old_depth) * (a.depth - b.depth) < 0
            if not flip and b.foot - a.foot > MAX_FOOT_DISTANCE:
                continue
            pair = overlap(a, b)
            if pair is not None:
                pair.order_flip = flip
                pairs.append(pair)
    return sorted(pairs, key=lambda pair: -pair.area)


def draw_pair(godot, pair):
    sprites = sorted((pair.a, pair.b), key=lambda s: (s.depth, s.foot))
    left = min(s.raster[0] for s in sprites)
    top = min(s.raster[1] for s in sprites)
    right = max(s.raster[0] + s.raster[2] for s in sprites)
    bottom = max(s.raster[1] + s.raster[3] for s in sprites)
    panel = Image.new("RGBA", (right - left, bottom - top), (0, 0, 0, 0))
    for s in sprites:
        x, y, w, h = s.raster
        image = crop_and_scale(texture(godot, s.tex), s.src, (w, h))
        panel.alpha_composite(image, (x - left, y - top))
    return panel.crop(panel.getbbox())


def contact_sheet(godot, pairs):
    count = min(len(pairs), MAX_PREVIEWS)
    cols = min(5, max(1, count))
    rows = (max(1, count) + cols - 1) // cols
    tile_w, tile_h = 325, 228
    header = 38
    sheet = Image.new("RGB", (cols * tile_w, header + rows * tile_h), "#212024")
    draw = ImageDraw.Draw(sheet)
    draw.text((9, 11), f"BUILDING OVERLAPS  |  {count} of {len(pairs)} pairs", fill="#f7e8cc")
    if not count:
        draw.text((9, header + 15), "No qualifying overlaps.", fill="#f7e8cc")
    for i, pair in enumerate(pairs[:count]):
        left = (i % cols) * tile_w
        top = header + (i // cols) * tile_h
        draw.rectangle((left + 2, top + 2, left + tile_w - 3, top + tile_h - 3), fill="#3e3a39")
        panel = draw_pair(godot, pair)
        panel.thumbnail((tile_w - 20, tile_h - 57), Image.Resampling.LANCZOS)
        position = (left + (tile_w - panel.width) // 2, top + 9 + (tile_h - 57 - panel.height) // 2)
        sheet.paste(panel, position, panel)
        a, b = (Path(s.tex).name for s in (pair.a, pair.b))
        draw.text((left + 9, top + tile_h - 43), f"#{i + 1:02} | {pair.area:,} px^2 | square {pair.square}", fill="#f7e8cc")
        for j, name in enumerate((a, b)):
            label = name if len(name) <= 52 else name[:49] + "..."
            draw.text((left + 9, top + tile_h - 28 + 12 * j), label, fill="#e2d8c8")
    return sheet


def main():
    root = Path.cwd()
    godot = root / "godot"
    districts, sprites = load_sprites(godot)
    pairs = find_pairs(sprites)
    for pair in pairs:
        print(f"{pair.area:>8,} px^2  square {pair.square}  "
              f"{pair.a.tex} @ {pair.a.dst} / {pair.b.tex} @ {pair.b.dst}")
    build = root / "build"
    build.mkdir(exist_ok=True)
    with (build / "building-overlaps.json").open("w", encoding="utf-8") as stream:
        json.dump([p.to_json() for p in pairs], stream, indent=2)
        stream.write("\n")
    contact_sheet(godot, pairs).save(build / "building-overlaps.png")
    print(f"Found {len(pairs):,} pairs across {len(sprites):,} opaque placements "
          f"in {districts} districts.")


if __name__ == "__main__":
    main()
