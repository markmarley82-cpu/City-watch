#!/usr/bin/env python3
"""Daylight and night paintings for the street rooms (ChatGPT's fixture-lighting pass, #363, #365, #366, #368).

The street rooms cut their foreground from the painting itself, so each needs only its painting: the daylight
one replaces the room's painting, the night one is added as room['night'] in godot/data/rooms.json, and the
room uses it after dusk (room.gd). Run after tools/godot-landmark-rooms.py. Sizes must match the room's own."""
import json, os
from PIL import Image
SRC, OUT, P = 'art-review/rooms-daylight-v1/', 'godot/assets/rooms/', 'godot/data/rooms.json'
# painting name in the game -> source name under SRC (street/ unless noted); None = keep the daytime painting
PAIRS = {n: 'street/' + n for n in ['apothecary', 'butcher', 'cobbler', 'corner-provision-shop', 'pawnbroker',
         'upper-room-stationer', 'cooper', 'cooper-workshop', 'dye-workshop', 'rope-maker', 'ship-chandler',
         'timber-repair-workshop', 'cloth-workers-counter', 'corner-bakery', 'curry-house',
         'lantern-and-quill-bookshop', 'mended-drum-big', 'seamstress-workroom']}
NIGHT_ONLY = {'smithy': 'street-smithy-night'}
# The older guild and landmark rooms, by room id: night paintings only (#430-#432: #438, #444, #447).
NIGHT_BY_ID = {n: n + '-night' for n in ['guild-alchemists', 'guild-assassins', 'guild-bakers', 'guild-beggars',
    'guild-butchers', 'guild-fools', 'guild-lawyers', 'guild-musicians', 'guild-thieves', 'landmark-archives',
    'landmark-bank', 'landmark-crypt', 'landmark-market', 'landmark-mint', 'landmark-netshack', 'landmark-opera',
    'landmark-palace', 'landmark-post-office', 'landmark-temple', 'landmark-warehouse', 'street-watch-outpost']}
data = json.load(open(P))
done = 0
for r in data['rooms']:
    name = os.path.basename(r['image'])[:-5]
    if name in PAIRS:
        day_src, night_src = SRC + PAIRS[name] + '-day.webp', SRC + PAIRS[name] + '-night.webp'
    elif name in NIGHT_ONLY:
        day_src, night_src = None, SRC + NIGHT_ONLY[name] + '.webp'
    elif r['id'] in NIGHT_BY_ID or (r['id'].startswith('street-') and os.path.exists(SRC + r['id'] + '-night.webp')):
        day_src, night_src = None, SRC + NIGHT_BY_ID.get(r['id'], r['id'] + '-night') + '.webp'
    else:
        continue
    if not os.path.exists(night_src) or (day_src and not os.path.exists(day_src)):
        print('missing art for', name); continue
    size = Image.open(OUT + name + '.webp').size
    if day_src:
        day = Image.open(day_src).convert('RGB')
        assert day.size == size, (name, 'day', day.size, size)
        day.save(OUT + name + '.webp', 'WEBP', quality=92, method=6)
    night = Image.open(night_src).convert('RGB')
    assert night.size == size, (name, 'night', night.size, size)
    night.save(OUT + name + '-night.webp', 'WEBP', quality=92, method=6)
    r['night'] = {'image': 'res://assets/rooms/' + name + '-night.webp'}
    done += 1
json.dump(data, open(P, 'w'), indent=1)     # the same style as tools/godot-landmark-rooms.py
print(done, 'street rooms with day and night')
import runpy
runpy.run_path('tools/godot-closed-doors.py')     # doors last: the other tools rewrite rooms.json
runpy.run_path('tools/godot-tips.py')            # rewritten tooltips last of all (tip-rewrites.json)
