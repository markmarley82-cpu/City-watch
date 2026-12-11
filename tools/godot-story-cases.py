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

ids = {c['id'] for c in CASES}
data['cases'] = CASES + [c for c in data['cases'] if c['id'] not in ids]
for k, f in FINALES.items():
    extras[k] = {'_case': {'finale': f}}
json.dump(data, open(P, 'w'), ensure_ascii=False, indent=1)
open(P, 'a').write('\n')
json.dump(extras, open(EX, 'w'), ensure_ascii=False, indent=1)
open(EX, 'a').write('\n')
print(len(CASES), 'story case(s)')
