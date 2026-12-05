#!/usr/bin/env python3
"""Writes godot/data/streets.json: every named street as a line of map squares, who is seen on it,
and the lanes the landmarks stand on. Names come from dist/assets/city-v07/city-design.json."""
import json, re
d = json.load(open('dist/assets/city-v07/city-design.json'))
out = {}
# what each stretch of the old layout plan is called on a street sign (stretches not listed get no name)
NAMES = {'Bookkeepers -> Cunning Artificers': 'Street of Cunning Artificers', 'Bookkeepers -> Three Lamps': 'Street of Bookkeepers',
    'Three Lamps -> Short': 'Three Lamps Lane', 'Short -> Street of Small Gods': 'Short Street', 'Small Gods -> Bookkeepers': 'Street of Small Gods',
    'Filigree / Palace bank linkage': 'Filigree Street', 'Filigree -> Short Street': 'Filigree Street', 'Yard to Salis approach': 'Salis Street', 'Body Street Ankh receiving street': 'Body Street', 'R5 Misbegot Bridge - separate banks': 'Misbegot Bridge', 'Cheapside -> Filigree Street': 'Cheapside', 'Brewer to Contract landing': 'Brewer Street',
    'Lower Broad Way from Brass': 'Lower Broad Way', 'Upper Broad Way Palace leg': 'Upper Broad Way', 'Hubwards Gate to Upper Broad Way': 'Hubwards Gate',
    'Misbegot to Treacle Mine Road': 'Treacle Mine Road', 'Pon\'s Morpork to Sheer Street': 'Sheer Street', 'Wharfinger to Misbegot': 'Wharfinger Street',
    'Dimwell -> Wharfinger': 'Dimwell Street', 'C1 Body Street': 'Body Street', 'C2 Salis Street': 'Salis Street', 'Salis to Cut': 'The Cut',
    'Park Lane to Edgeway route': 'Park Lane', 'Edgeway to Rimwards approach': 'Edgeway Road', 'Hide Park perimeter footpath': 'Hide Park',
    'Morpork docks': 'The Docks', 'Cattle Market enters wider Shades': 'The Cattle Market', 'Shades -> trading streets': 'The Shades',
    'Pseudopolis Yard perimeter ARC': 'Pseudopolis Yard', 'Yard to Holofernes Street': 'Holofernes Street', 'Yard to Polestaff Lane': 'Polestaff Lane',
    'Yard to Quilldaisy': 'Quilldaisy Street', 'Polestaff -> Don\'t Look Back': 'Don\'t Look Back Lane', 'Broken Moons civic stair': 'Plaza of Broken Moons',
    'R1 New Bridge': 'New Bridge', 'R2 Brass Bridge': 'Brass Bridge', 'R3 Contract Bridge': 'Contract Bridge', 'R4 Pon\'s Bridge': 'Pon\'s Bridge',
    'R5 Misbegot Bridge': 'Misbegot Bridge'}
for r in d['relations']:
    line = r.get('engine_centreline')
    name = r['name']
    if not line or 'Case role' in name or r['kind'] not in ('STREET', 'BRIDGE', 'YARD', 'CUT'):
        continue
    name = NAMES.get(name)
    if name is None: continue
    if name in out:
        out[name].setdefault('more', []).append([[round(p[0]), round(p[1])] for p in line]); continue
    out[name] = {'name': name, 'line': [[round(p[0]), round(p[1])] for p in line], 'reach': max(3, round(r.get('width_cells', 4) / 2) + 2)}
extra = [('Gleam Street', [[24, 209], [48, 209]], 3), ('Elm Street', [[86, 247], [94, 247]], 3), ('Whirligig Alley', [[48, 254], [54, 254]], 3),
         ('Morphic Street', [[90, 68], [98, 68]], 3), ('Sator Square', [[186, 246], [194, 246]], 5), ('The Docks', [[24, 236], [42, 246]], 5)]
for n, line, reach in extra: out[n] = {'name': n, 'line': line, 'reach': reach}
# A landmark whose street the old plan never drew gets a short lane of that name at its own door.
LANES = {'the-bucket': 'Gleam Street', 'gimlets-delicatessen': 'Cable Street', 'ramkin-house': 'Scoone Avenue', 'lady-sybil-hospital': 'Goose Gate',
         'the-tanty': 'Lag Lane', 'boffo-joke-shop': 'Tenth Egg Street', 'crumleys': 'The Maul', 'curry-gardens': 'God Street',
         'morecombe-slant-honeyplace': 'Pleaders\u2019 Row', 'cockbill-street-house': 'Cockbill Street', 'dolly-sisters-watch-house': 'Dolly Sisters',
         'mrs-cakes-lodging-house': 'Elm Street', 'dwarf-bread-museum': 'Whirligig Alley', 'dragon-sanctuary': 'Morphic Street', 'stab-in-the-back': 'Pseudopolis Yard'}
# Morpork Street: from the river end by the docks, up through the Shades to Cockbill Street (where the
# Pork Futures Warehouse has its main door).
out['Morpork Street'] = {'name': 'Morpork Street', 'line': [[40, 250], [52, 256], [66, 258]], 'reach': 4}
import os
if os.path.exists('tools/godot-landmark-sites.json'):
    for site in json.load(open('tools/godot-landmark-sites.json')):
        lane = LANES.get(site['name'])
        if lane and 'front' in site:
            fx, fy = site['front']
            out[lane] = {'name': lane, 'line': [[fx - 7, fy + 2], [fx + 3, fy + 2]], 'reach': 4}
FOLK = [(('Treacle', 'Gleam', 'Cable', 'Whirligig'), ['dwarf', 'dwarf', 'troll', 'dwarf']),
        (('Artificers',), ['dwarf', 'young-citizen', 'p3_human_01']),
        (('Bookkeepers', 'Pleaders', 'Audit'), ['opening-clerk', 'clerk-woman', 'clerk-woman', 'scholar']),
        (('Sator', 'Alchemists', 'University'), ['wizard', 'student-wizard', 'student-wizard', 'scholar']),
        (('Wharfinger', 'Docks', 'Dimwell'), ['docker', 'docker', 'fish-vendor', 'urchin']),
        (('Cattle', 'Shambles', 'Chittling'), ['drover', 'drover', 'farmer', 'produce-vendor']),
        (('Elm', 'Shades', 'Cockbill'), ['urchin', 'goblin', 'tavern-worker', 'troll']),
        (('Sheer',), ['seamstress', 'tavern-worker', 'urchin']),
        (('Park Lane', 'Scoone', 'Morphic', 'King', 'Edgeway', 'Hide Park', 'The Cut'), ['nobleman', 'townswoman', 'nobleman', 'igor']),
        (('Small Gods', 'God Street'), ['townswoman', 'scholar', 'produce-vendor']),
        (('Pseudopolis', 'Broad Way', 'Salis', 'Brewer', 'Lag Lane'), ['watchman-beat', 'young-citizen', 'townswoman']),
        (('Short', 'Filigree', 'Cheapside', 'Maul', 'Tenth Egg'), ['tavern-worker', 'produce-vendor', 'young-citizen'])]
for s in out.values():
    for keys, folk in FOLK:
        if any(k in s['name'] for k in keys): s['folk'] = folk
json.dump({'streets': sorted(out.values(), key=lambda s: s['name'])}, open('godot/data/streets.json', 'w'), indent=1)
print(len(out), 'streets;', sum(1 for s in out.values() if 'folk' in s), 'with their own folk')
print(', '.join(sorted(out)))
