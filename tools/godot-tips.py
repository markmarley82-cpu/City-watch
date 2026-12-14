#!/usr/bin/env python3
"""Applies godot/data/tip-rewrites.json to godot/data/rooms.json: rewritten room tooltips (Mark, 14 Dec 2026).

The room tools rebuild rooms.json from their own text, so rewrites live in their own file and go in last.
Runs at the end of tools/godot-street-daynight.py. Stops with an error if a room or tooltip it names is gone,
so a rewrite is never lost without anyone noticing."""
import json, os

P, T = 'godot/data/rooms.json', 'godot/data/tip-rewrites.json'
data = json.load(open(P))
rewrites = {k: v for k, v in json.load(open(T)).items() if not k.startswith('_')}
rooms = {r['id']: r for r in data['rooms']}
done = 0
for rid, tips in rewrites.items():
    assert rid in rooms, f'tip-rewrites.json: no room {rid}'
    spots = {h.get('id'): h for h in rooms[rid].get('hotspots', [])}
    for hid, new in tips.items():
        assert hid in spots, f'tip-rewrites.json: no tooltip {hid} in {rid}'
        spots[hid]['text'] = new['text']
        if 'title' in new:
            spots[hid]['title'] = new['title']
        done += 1
text = json.dumps(data, indent=1)          # all at once, then swapped in: a crash never leaves it half-written
open(P + '.tmp', 'w').write(text)
os.replace(P + '.tmp', P)
print(done, 'tooltips rewritten')
