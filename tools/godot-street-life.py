#!/usr/bin/env python3
"""Derive non-colliding ambient prop anchors from the PC district artwork.
Run from the repository root: python3 tools/godot-street-life.py
Requires Pillow and NumPy. Only the placement JSON is written.
"""
from collections import Counter, defaultdict
from functools import lru_cache
import hashlib
import json
import math
import os
from pathlib import Path
import re

import numpy as np
from PIL import Image

DATA = Path("godot/data")
OUT = DATA / "street-life.json"
ROUGH = {"shades", "south", "d03", "d04", "d06", "d07", "d10", "d15", "d16"}
STEPS = ((-1, 0), (1, 0), (0, -1), (0, 1))
# #239: zero-based, left to right then top to bottom.
TRADE = {
    0:r"cobbler|shoemaker", 1:r"clockmaker", 2:r"pawnbroker|second.hand (?:tailor|counter)",
    3:r"tavern|coaching inn|mended drum|the bucket|troll.s head|butcher.s eagle|the stab in the back|biers|singing hippos",
    4:r"bakery|bakeshop", 5:r"stationer|scrivener", 6:r"fortune teller|astrologer|magical supplies",
    7:r"smithy|blacksmith|ironmonger|iron workshop", 8:r"fishmonger", 9:r"pie shop",
    10:r"tea rooms|coffee house|coffee stall", 11:r"wigmaker", 12:r"milliner|outfitter|costumier",
    13:r"goldsmith|jeweller", 14:r"music shop|instrument maker", 15:r"florist",
    16:r"locksmith", 17:r"lamp shop", 18:r"candle maker|corner chandler", 19:r"cooper|barrel.maker",
    20:r"rope.walk|rope.maker|net loft|netmender", 21:r"ship.?s? chandler|boatwright",
    22:r"barber", 23:r"apothecary", 24:r"bookbinder|bookshop|lantern & quill",
    25:r"engraver", 26:r"glassblower|wine merchant|gin shop|distillery", 27:r"farrier|livery stable",
    28:r"sailmaker", 29:r"undertaker", 30:r"provision|delicatessen|butcher.s shop|counting house",
    31:r"pet shop",
}
MATCH = [16] + [n for n in TRADE if n != 16]  # Locksmith before the combined ironwork counter.
# The Corner Bakery's approved facade already has its own painted loaf sign.
# Do not mount a second one on the same shop.
BAKED_SIGN_DOORS = {"bakery"}


def world(c):
    return (28 * (c[0] - c[1]), 14 * (c[0] + c[1]))


def res(path):
    return Path("godot") / path.removeprefix("res://")


def jitter(*values):
    return int.from_bytes(hashlib.blake2s(repr(values).encode(), digest_size=4).digest(), "big")


@lru_cache(maxsize=128)
def pixels(path, src):
    x, y, w, h = src
    with Image.open(res(path)) as im:
        return np.asarray(im.convert("RGBA").crop((x, y, x+w, y+h)))


def crop(s):
    return pixels(s["tex"], tuple(s["src"]))


def projected(s, u, v):
    x, y, w, h = s["dst"]
    return (x + u * w / s["src"][2], y + v * h / s["src"][3])


def ink(s, x, y):
    sx, sy, w, h = s["dst"]
    if not (sx <= x < sx + w and sy <= y < sy + h):
        return False
    im = crop(s)
    return im[int((y-sy)*im.shape[0]/h), int((x-sx)*im.shape[1]/w), 3] > 110


def ground_sort(s):
    x, y, w, h = s["dst"]
    return y + h - w/4


def profile(a):
    opaque = a[:, :, 3] > 125
    return np.where(opaque.any(axis=0), opaque.argmax(axis=0), opaque.shape[0])


@lru_cache(maxsize=None)
def chimney(path, src):
    """Look for narrow, nearly-flat raised silhouettes with vertical sides.
    Reject long ridges, spires, diagonals and slopes; no arbitrary roof-centre fallback.
    """
    im = pixels(path, src)
    h, w = im.shape[:2]
    roof = profile(im)
    candidates = []
    for i in range(6, w-6):
        y = int(roof[i])
        if y > h * .42:
            continue
        margin = min(i, w-1-i, max(7, round(w * .15)))
        if margin < 6 or y > int(roof[i-2:i+3].min())+2:
            continue
        l = r = i
        while l > 0 and i-l < margin and abs(int(roof[l-1])-y) <= 3:
            l -= 1
        while r < w-1 and r-i < margin and abs(int(roof[r+1])-y) <= 3:
            r += 1
        width = r-l+1
        if not 4 <= width <= max(10, min(32, w*.18)) or i != (l+r)//2:
            continue
        if l < 3 or r+4 >= w or y+8 >= h:
            continue
        lrise = int(np.median(roof[l-3:l]))-y
        rrise = int(np.median(roof[r+1:r+4]))-y
        rise = min(lrise, rrise)
        if rise < max(6,h*.012) or rise > h*.20:
            continue
        if not np.all(im[y+5:y+8, i-1:i+2, 3] > 120):
            continue
        # A cap/brick pot usually has a fairly dark or warm little isometric
        # opening, as opposed to the pale verge at the top of a gable.
        cap = im[y+2:y+6, i-1:i+2, :3].mean(axis=(0,1))
        if cap.mean() > 183 or cap[2] > cap[0]+6:
            continue
        candidates.append((min(rise,25)+width*.35-cap.mean()/30, i, y+3))
    return max(candidates)[1:] if candidates else None


@lru_cache(maxsize=None)
def perch(path, src):
    im = pixels(path, src)
    roof = profile(im)
    h, w = im.shape[:2]
    best = None
    for x in range(7, w-7):
        y = int(roof[x])
        strip = roof[x-7:x+8]
        if not 5 <= y < h*.62 or np.ptp(strip) > 8:
            continue
        if not np.all(im[y+7, x-5:x+6,3] > 125):
            continue
        color = np.median(im[y+5:y+8,x-5:x+6,:3],axis=(0,1))
        if color[1] > color[0]+5 or color[2] > color[0]+9:
            continue  # not a hedge or blue fixture
        candidate = (abs(x-w*.46) + y*.08, x, y+4)
        if best is None or best > candidate:
            best = candidate
    return best[1:] if best else None


def snap(x):
    return int(round(x))


def trade(d):
    s = d["name"].lower()
    if "museum" in s or "guild" in s or "hospital" in s:
        return None
    return next((j for j in MATCH if re.search(TRADE[j], s)), None)


def doors_of(d):
    return {tuple(d["cell"]), tuple(d.get("door", d["cell"]))}


def register(buckets, s, width=192):
    x,y,w,h = s["dst"]
    for a in range(math.floor(x/width), math.floor((x+w)/width)+1):
        for b in range(math.floor(y/width), math.floor((y+h)/width)+1):
            buckets[a,b].append(s)


def lake_points(d):
    # Seed on the lake (not the River Ankh); classify the wet pixels from the
    # actual ground plates. Coordinates are the centre of the park lake's
    # painted tile, not positions of any ducks.
    seed = (3504, 2605)
    tile = next(a for a in d["ground"]
                if a["x"] <= seed[0] < a["x"]+2048 and a["y"] <= seed[1] < a["y"]+2048)
    with Image.open(res(tile["file"])) as im:
        p = np.asarray(im.convert("RGB"))
    x0,y0 = tile["x"],tile["y"]
    seen = []
    for y in range(seed[1]-112,seed[1]+114,14):
        for x in range(seed[0]-200,seed[0]+201,14):
            patch = p[y-y0-9:y-y0+10,x-x0-13:x-x0+14].astype("int16")
            if patch.size:
                r,g,b = np.moveaxis(patch,2,0)
                water = (r<=110)&(g>75)&(g<=100)&(r-g<11)&(b>43)&(b<70)
                if water.mean() > .92:
                    seen.append((x,y))
    return sorted(seen,key=lambda p:jitter(*p))


def main():
    index = json.loads((DATA/"city-index.json").read_text())["areas"]
    districts = {a:json.loads((DATA/f"city-{a}.json").read_text()) for a in index}
    doors = {}
    door_areas = defaultdict(set)
    for area,d in districts.items():
        for q in d["doors"]:
            doors.setdefault(q["id"],q)
            door_areas[q["id"]].add(area)
    door_points = {world(c) for d in doors.values() for c in doors_of(d)}
    blocked = set()
    named = defaultdict(list)
    buildings = {}
    by_area = defaultdict(list)
    for area,d in districts.items():
        for s in d["sprites"]:
            if s["flat"] or s["dst"][2]>=1000:
                continue
            key=tuple(math.trunc(math.trunc(v)/3) for v in s["dst"])
            if "landmark" in s:
                blocked.add(key)
                register(named,s)
            by_area[area].append(key)
            if key not in buildings:
                buildings[key] = (s,set())
            buildings[key][1].add(area)
    bins = defaultdict(list)
    eligible={}
    for key,(s,areas) in buildings.items():
        if key in blocked:
            continue
        w,h = s["dst"][2:]
        if 55 <= w < 560 and 30 <= h < 760:
            eligible[key] = (s,areas)
            s["_key"]=key
            register(bins,s)

    def named_ink(x,y):
        return any(ink(s,x,y) for s in named.get((math.floor(x/192),math.floor(y/192)),()))

    def supports(x,y):
        return [s for s in bins.get((math.floor(x/192),math.floor(y/192)),()) if ink(s,x,y)]

    def clear(x,y,r=24):
        return not any(abs(px-x)<r and abs(py-y)<r for px,py in door_points)

    def in_area(p,a):
        l,t,r,b=districts[a]["bounds"]
        return l <= p[0] <= r and t <= p[1] <= b

    props=[]
    occupied=defaultdict(list)

    def add(kind, pos, areas, sort_y=None, **meta):
        x,y=map(snap,pos)
        if not areas or not clear(x,y,22) or named_ink(x,y):
            return False
        gap=meta.pop("gap",60)
        if any((x-u)**2+(y-v)**2<gap*gap for u,v in occupied[kind]):
            return False
        occupied[kind].append((x,y))
        props.append({"kind":kind,"at":[x,y],"areas":sorted(areas),
                      "sort_y":snap(y if sort_y is None else sort_y),**meta})
        return True

    # Identified by their pictured shop (doors themselves do not carry a
    # house texture ID). Sample the actual dark pot opening inside each
    # verified cap's source-pixel region, never a guessed roof centre.
    pot_guides = {
        "u-35cbb440aa0a.webp": ("new-smithy", (305, 7, 335, 20)),
        "u-f67f87396b47.webp": ("bakery", (337, 47, 351, 56)),
    }
    hot = {}
    for key,(s,areas) in eligible.items():
        guide = pot_guides.get(Path(s["tex"]).name)
        if guide and guide[0] in doors:
            ident, (l,t,r,b) = guide
            sx,sy,w,h = s["dst"]
            x,y = world(doors[ident].get("door",doors[ident]["cell"]))
            if sx-40 <= x <= sx+w+40 and y-120 <= sy+h <= y+130:
                cap = crop(s)[t:b,l:r]
                if cap.size and cap[:,:,3].mean() > 175:
                    shade = cap[:,:,:3].mean(axis=2)
                    yy,xx = np.where((shade <= np.percentile(shade,30)) & (cap[:,:,3]>175))
                    if len(xx):
                        hot[key] = (ident, (l+float(np.median(xx)), t+float(np.median(yy))))

    sampled=Counter()
    for key,(s,areas) in sorted(eligible.items()):
        w,h=s["dst"][2:]
        thick=key in hot
        if not thick and (h<105 or w<65 or jitter(key)%4):
            continue
        p=hot[key][1] if thick else chimney(s["tex"], tuple(s["src"]))
        sampled["probed"]+=1
        if p is None:
            continue
        sampled["pots"]+=1
        at=projected(s,*p)
        if not any(in_area(at,a) for a in areas):
            continue
        add("chimney-smoke-thick" if thick else "chimney-smoke",at,areas,ground_sort(s)+1,
            scale=.47 if thick else .40,gap=54, **({"trade_door":hot[key][0]} if thick else {}))

    for area,d in districts.items():
        lows=[]
        for key in set(by_area[area]):
            if key not in eligible:
                continue
            s,_=eligible[key]
            x,y,w,h=s["dst"]
            if not (60<=w<=260 and 34<=h<=108 and h<.90*w):
                continue
            p=perch(s["tex"],tuple(s["src"]))
            if p:
                at=projected(s,*p)
                if in_area(at,area):
                    lows.append((jitter(key),at,s))
        n=0
        for _,at,s in sorted(lows,key=lambda q:q[0]):
            if add("cat-on-wall",at,{area},ground_sort(s)+1,scale=.31,gap=350):
                n+=1
                if n==3:
                    break

    # Try genuine narrow lanes between two painted walls. Test both rope
    # endpoints and a clear centre above a walkable street square.
    walk={tuple(c) for d in districts.values() for c in d["walk"]}
    for area in sorted(ROUGH & districts.keys()):
        d=districts[area]
        cells=sorted(map(tuple,d["walk"]),key=lambda c:jitter(area,c))
        made=0
        rats=0
        for cell in cells:
            x,y=world(cell)
            if not in_area((x,y),area) or not clear(x,y,69):
                continue
            # Dec 2026 play test: the lines hung in mid-air over the street with neither end on a wall.
            # Left out unless WASHING=1.
            if os.environ.get("WASHING") == "1" and made<5 and all((x-u)**2+(y-v)**2>=360**2 for u,v in occupied["washing-line"]):
                for half in (40,49,59,68,79):
                    ly,ry = y-88-half/2,y-88+half/2
                    left=supports(x-half,ly)
                    right=supports(x+half,ry)
                    if not left or not right or left[-1]["_key"]==right[-1]["_key"]:
                        continue
                    middle=(x,y-88)
                    if any(supports(xx,yy) or named_ink(xx,yy) for xx,yy in
                           ((x,y-88),(x,y-70),(x-half/2,y-55),(x+half/2,y-55))):
                        continue
                    angle=math.atan2(ry-ly,2*half)
                    scale=math.hypot(2*half,ry-ly)/256
                    # Ropes attach at y=76 in the asset; art anchor is (128,224).
                    at=(middle[0]-math.sin(angle)*148*scale,middle[1]+math.cos(angle)*148*scale)
                    if add("washing-line",at,{area},max(ground_sort(left[-1]),ground_sort(right[-1]))+1,
                           scale=round(scale,4),angle=round(angle,5),gap=360):
                        made+=1
                        break
            if rats < 5 and all((x-u)**2+(y-v)**2>=300**2 for u,v in occupied["rat-drain-peek"]):
                for dx,dy in STEPS:
                    if (cell[0]+dx,cell[1]+dy) in walk:
                        continue
                    ox,oy=world((dx,dy))
                    at=(x+.62*ox,y+.62*oy)
                    # Keep the opening over the kerb, not inside painted masonry.
                    if not supports(at[0],at[1]-6) and add("rat-drain-peek",at,{area},scale=.19,gap=300):
                        rats+=1
                        break
            if rats>=5 and made>=5:
                break

    for at in lake_points(districts["hidepark"]):
        if len(occupied["hide-park-duck"])>=4:
            break
        add("hide-park-duck",at,{"hidepark"},scale=.28,gap=86)

    skipped=[]
    for ident,d in sorted(doors.items()):
        if ident in BAKED_SIGN_DOORS:
            continue
        sign=trade(d)
        if sign is None:
            continue
        px,py=world(d.get("door",d["cell"]))
        stand=world(d["cell"])
        options=[]
        for dx in (-80,-72,-64,-56,-48,-40,39,47,55,63,71):
            if abs(dx+13)<35 or abs(px+dx+13-stand[0])<32:
                continue
            for dy in (-83,-72,-63,-94,-54):
                x,y=px+dx,py+dy
                # The sign is anchored to a wall outside the door path and
                # never painted onto a named sprite. Reserve the sign's footprint.
                if any(named_ink(x+u,y+v) for u in (0,9,18,28,35) for v in (0,9,20,29)):
                    continue
                support=supports(x,y) or supports(x-4,y)
                if not support:
                    continue
                score=abs(dx)+abs(dy+71)*.7
                options.append((score,x,y,max(ground_sort(s) for s in support)))
        # Dec 2026 play test: the added bracket signs floated over roofs and in the street, and the
        # painted shop fronts already carry their own signs. Left out unless SHOP_SIGNS=1.
        if os.environ.get("SHOP_SIGNS") != "1":
            continue
        for _,x,y,sy in sorted(options):
            if add("shop-sign",(x,y),door_areas[ident],sy+2,door=ident,cell=sign,scale=.176,gap=31):
                break
        else:
            skipped.append(ident)

    # Stable data and ordering across runs; do not touch any source manifest.
    result={"schema":1,"placements":sorted(props,key=lambda s:(s["kind"],s["at"],s.get("door","")))}
    OUT.write_text(json.dumps(result,separators=(",",":"))+"\n")
    print("Chimney probes:",dict(sampled),"matched fire doors:",sorted(x[0] for x in hot.values()))
    print("Street-life placements:",dict(sorted(Counter(p["kind"] for p in props).items())))
    print("Trade doors without a safe mounting point:",len(skipped),", ".join(skipped))


if __name__=="__main__":
    main()
