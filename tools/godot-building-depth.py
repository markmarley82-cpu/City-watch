#!/usr/bin/env python3
"""Bake depth anchors for padded street-house sprites. Run from repository root.

Measured once from the source alpha, not by reading textures back from the GPU
as the player crosses district seams. Named landmarks, bridges and props keep
their existing anchors. No placement, path or door data is modified.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

from PIL import Image

HOUSE = re.compile(r"/u-[0-9a-f]+\.webp$")
DATA = Path("godot/data")
DEST = DATA / "building-depth.json"


def build():
    rows = {}
    processed = {}
    seen = set()
    for path in sorted(DATA.glob("city-*.json")):
        district = json.loads(path.read_text())
        for s in district.get("sprites", []):
            tex = s["tex"]
            if s["flat"] or "landmark" in s or not HOUSE.search(tex):
                continue
            x, y, w, h = s["src"]
            if x or y or s["dst"][2] < 180 or s["dst"][3] < 160 or s["dst"][2] >= 1000:
                continue
            if tex in seen:
                continue
            seen.add(tex)
            raw = Path("godot/" + tex.removeprefix("res://"))
            fingerprint = (hashlib.sha256(raw.read_bytes()).digest(), w, h)
            if fingerprint not in processed:
                with Image.open(raw) as im:
                    # Ignore nearly transparent pixels and avoid using the
                    # picture's padding as the front edge of the building.
                    alpha = im.convert("RGBA").getchannel("A").crop((0, 0, w, h))
                    processed[fingerprint] = alpha.point(lambda a: 255 if a > 100 else 0).getbbox()
            bounds = processed[fingerprint]
            if not bounds:
                continue
            l, t, r, b = bounds
            if (r - l) / w * s["dst"][2] < 100 or (b - t) / h * s["dst"][3] < 115:
                continue
            # Front vertex (normalised height), and width of the isometric
            # silhouette (normalised width). The runtime scales both exactly.
            rows[tex.removeprefix("res://assets/city/")] = [round(b / h, 6), round((r - l) / w, 6)]
    return rows


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="fail if the checked-in anchors differ")
    args = ap.parse_args()
    rows = build()
    text = "{\n" + ",\n".join(f"  {json.dumps(k)}: {json.dumps(rows[k])}" for k in sorted(rows)) + "\n}\n"
    if args.check:
        if not DEST.exists() or DEST.read_text() != text:
            raise SystemExit(f"{DEST} is stale: run python3 tools/godot-building-depth.py")
    else:
        DEST.write_text(text)
    print(f"{len(rows)} street-house depth anchors")


if __name__ == "__main__":
    main()
