#!/usr/bin/env python3
"""The story cases (docs/STORY-PLAN.md, agreed by Mark on 11 December 2026), one per beat.

Adds them to godot/data/city-cases.json (first in Colon's list) and their street endings to
godot/data/case-extras.json. Run after tools/godot-inside-cases.py, which writes the places they use.
Original stories told in the Snuff-era city; Mr James Ledgsay and his brothers are original characters."""
import json
P, EX = 'godot/data/city-cases.json', 'godot/data/case-extras.json'
data, extras = json.load(open(P)), json.load(open(EX))

CASES = [{
    'id': 'CW-ST-01', 'title': 'The Licensed Purse', 'story': 1,
    'where': 'the Market and Upper Broad Way',
    'giverLine': 'Sergeant Colon: “Purse-snatcher working the Market, and cheeky with it: waves a bit of paper at anyone who shouts. Bring him in. And get yourself a pencil, Recruit. The Watch don’t run to pencils. There’s a stationer on Upper Broad Way, Mr Ledgsay. Very obliging.”',
    'brief': 'Get a pencil from Mr Ledgsay’s on Upper Broad Way. Ask at the Market about the purse-snatcher, then bring him in.',
    'clues': {
        'pencil': 'Mr Ledgsay, the stationer on Upper Broad Way, gave you a pencil and would not take a penny for it.',
        'seen': 'A stallholder at the Market describes the purse-snatcher: a lad in a red cap who waves a paper and shouts “Licensed!”.',
        'licence': 'You have the paper the purse-snatcher waved: a Thieves’ Guild licence, Member H. Spratt, No. 2214.',
        'collared': 'You collared the purse-snatcher yourself.',
    },
    'scenes': [
        {'id': 'pencil', 'place': 'in-stationer', 'spot': 'talk', 'label': 'Ask the stationer for a pencil',
         'title': 'Mr Ledgsay’s counter', 'speaker': 'Mr Ledgsay', 'kit': 'pencil',
         'text': 'A woman is showing him a receipt. He holds it up to the window, turns it over and hands it back. “Genuine, madam. Good paper, honest ink. No charge for looking.” Then he sees your badge, and smiles. “A new face.” He takes a pencil from the jar, sharpens it with three neat strokes and holds it out. “A copper wants a sharp pencil. No charge.”',
         'gives': ['pencil']},
        {'id': 'stallholder', 'place': 'market', 'spot': 'talk', 'label': 'Ask about the purse-snatcher',
         'title': 'At the Market', 'speaker': 'A stallholder',
         'text': '“Lad in a red cap, quick hands. Had my purse off the counter and then he had the nerve to wave a paper at me. ‘Licensed!’ he says. Licensed! Where’s my receipt, then? A proper Guild thief gives you a receipt.”',
         'gives': ['seen']},
    ],
    'file': {
        'place': 'colon', 'label': 'Report to Sergeant Colon', 'officer': 'Sergeant Colon',
        'title': 'Reporting: The Licensed Purse', 'prompt': '“Well? Did you get him, or did he get you?”',
        'reject': 'Colon squints at your notes. “That’s not what that says. Try again.”',
        'findings': [
            {'id': 'nicked', 'label': 'Collared him, and kept the licence he waved', 'requires': ['seen', 'licence', 'collared'],
             'outcome': 'full', 'merit': 6, 'coins': 1, 'summary': 'Purse-snatcher collared; his Guild licence kept.',
             'reply': '“Licensed, he says.” Colon turns the paper over. “Well, the Guild licenses thieving, but a proper Guild thief gives you a receipt, and he never. Keep that in your notebook, Recruit. The Guild’ll want a word with him, and so might we.”'},
            {'id': 'away', 'label': 'He got away, but you have the paper he waved', 'requires': ['seen', 'licence'],
             'outcome': 'partial', 'merit': 3, 'coins': 0, 'summary': 'Purse-snatcher got away; his Guild licence kept.',
             'reply': '“Gone, eh? They’re quick at that age. Still, you’ve got his bit of paper.” Colon squints at it. “Keep it in your notebook. Paper has a way of turning up again.”'},
        ],
    },
}]

FINALES = {
    'CW-ST-01': {'needs': ['seen'], 'place': 'market', 'who': 'lad-red-cap', 'length': 20, 'name': 'The lad in the red cap',
        'gives': ['licence'], 'gives_caught': ['collared'],
        'see': 'A lad in a red cap comes out of the crowd with somebody’s purse in his hand. He sees the uniform, and he is off.',
        'caught': 'He waves a folded paper under your nose. “I’m licensed! Thieves’ Guild! It says so!” It does say so: Member H. Spratt, Licence No. 2214. You keep it. He keeps quiet.',
        'lost': 'Gone, under a cart and through the crowd. But he dropped the paper he was waving: a Thieves’ Guild licence, Member H. Spratt, No. 2214. You pick it up.',
        'height': 50,
        'fight': {'kind': 'thief', 'name': 'The lad in the red cap', 'sheet': 'cutpurse',
            'intro': 'The lad backs against a wall, looks at the badge, looks at the street, and puts his fists up.',
            'won': ['Collared!', 'He sits down hard on the cobbles. The purse is still in his fist; he lets you have it.'],
            'lost': ['Slipped away', 'He ducks under your arm and is gone into the crowd.']}},
}

# ---- Beat 2: The Forged Permit, the first case Vimes gives you, with Sergeant Littlebottom (main.gd).
# The case already in the game keeps its seal, its wax comparison and the driver; the story adds the Thieves'
# Guild's true licence and the man in the long coat at the clerk's counter.
PLACES = {'thieves': {'name': 'the Thieves’ Guild registry', 'at': [135, 240, 'APRON:guild-thieves'], 'door': 'guild-thieves', 'spot': 'talk'}}
PERMIT = {
    'clues': {
        'key': 'Set beside a true Guild licence from Mr Boggis, the purse-snatcher’s licence has the little key by its number printed backwards. It is a forgery, and on the same paper as the permit.',
        'pad': 'A polite man in a long coat was buying a pad of ready-sealed permit forms at the clerk’s counter. He ran when he saw your badge. You have the pad.',
    },
    'scenes': [
        {'id': 'guild', 'place': 'thieves', 'spot': 'talk', 'label': 'Ask the Thieves’ Guild about the licence',
         'title': 'The Thieves’ Guild registry', 'speaker': 'Mr Boggis',
         'text': '“Spratt? Never heard of him, and I hear of everybody.” Mr Boggis takes a licence out of a drawer and lays it on the counter. “That is a licence. Ours. Put yours beside it and tell me what you see. If somebody is printing my members, officer, I should like to know who, before I find out myself.”'},
    ],
    'finding': {'id': 'paper', 'label': 'The permit and the thief’s licence are one forger’s work; the long-coat man sold the clerk ready-sealed forms',
        'requires': ['number', 'clerk', 'key', 'pad'], 'outcome': 'full', 'merit': 14, 'coins': 3,
        'summary': 'Permit and Guild licence shown to be forged on the same paper; the long-coat man was selling ready-sealed forms.',
        'reply': 'Colon looks at the permit, the licence and the pad of forms, all in a row. “Same paper,” he says slowly. “Same feel. Somebody’s got a printing shop and a lot of nerve.” He pushes them back across the desk. “Mister Vimes’ll want to see these. Don’t let them out of your sight.”'},
    'finale': {'kind': 'chase', 'needs': ['seal', 'clerk'], 'place': 'archives', 'who': 'matthew-ledgsay', 'length': 20,
        'name': 'The man in the long coat', 'gives': ['pad'], 'stamp': 'NICKED',
        'see': 'At the clerk’s counter a polite man in a long coat is buying a pad of permit forms, already sealed. He sees the badge, sets the pad down very carefully, and walks out. Then he runs.',
        'caught': '“I sell paper, officer. What people write on it is their own affair.” He gives his name as Smith, very politely. Nobody believes him, and you cannot hold a man for selling paper. You keep the pad.',
        'lost': 'He is gone round the corner, long coat flapping. He left the pad of forms on the counter: every one already sealed, and on very good paper.'},
}
data['places'].update(PLACES)
for c in data['cases']:
    if c['id'] != 'CW-SC-03':
        continue
    c['story'] = 2
    c['clues'].update(PERMIT['clues'])
    have = {sc['id'] for sc in c['scenes']}
    c['scenes'] += [sc for sc in PERMIT['scenes'] if sc['id'] not in have]
    c['file']['findings'] = [f for f in c['file']['findings'] if f['id'] != PERMIT['finding']['id']]
    c['file']['findings'].insert(0, PERMIT['finding'])
ex = extras.setdefault('CW-SC-03', {})
ex.setdefault('_case', {})['finale'] = PERMIT['finale']

# Matthew Ledgsay is the polite man in the long coat wherever he turns up (Mark approved his figure, #378).
nail = extras.get('CW-NC-12', {})
if 'watch-collector' in nail and 'watch' in nail['watch-collector']:
    nail['watch-collector']['watch']['who'] = 'matthew-ledgsay'
if '_case' in nail and 'finale' in nail['_case']:
    nail['_case']['finale']['who'] = 'matthew-ledgsay'

ids = {c['id'] for c in CASES}
data['cases'] = CASES + [c for c in data['cases'] if c['id'] not in ids]
for k, f in FINALES.items():
    extras[k] = {'_case': {'finale': f}}
json.dump(data, open(P, 'w'), ensure_ascii=False, indent=1)
open(P, 'a').write('\n')
json.dump(extras, open(EX, 'w'), ensure_ascii=False, indent=1)
open(EX, 'a').write('\n')
print(len(CASES), 'story case(s)')
