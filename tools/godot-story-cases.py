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
    'giverLine': 'Sergeant Colon: “Purse-snatcher working the Market, and cheeky with it: waves a bit of paper at anyone who shouts. Bring him in. And get yourself a pencil, Recruit. The Watch don’t run on pencils. There’s a stationer on Upper Broad Way, Mr Ledgsay. Very obliging.”',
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
         'text': 'He is holding a customer’s receipt up to the window when you come in. He turns it over, writes Genuine across the back in a very tidy hand, and pins it on the counter to be collected. “Good paper, honest ink. No charge for looking.” Then he sees your badge, and smiles. “A new face.” He takes a pencil from the jar, sharpens it with three neat strokes and holds it out. “A copper wants a sharp pencil. No charge.”',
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
}, {
    # ---- Beat 3, Constable: follow the paper to the press and arrest the forger, Mark Ledgsay, who will not say
    # who pays him. Given by Vimes at the Constable promotion (main.gd); after The Forged Permit on the board.
    'id': 'CW-ST-02', 'title': 'The Back Room', 'story': 3, 'after': ['CW-SC-03'], 'rank': 2,
    'where': 'the Guild Archives, Holofernes Street and Upper Broad Way',
    'giverLine': 'Sergeant Colon: “Mister Vimes says somebody’s printing permits, licences and anything else with a seal on it, on good paper, by the pad. Find the press, he says. Find who works it. Bring him in. His words, not mine; mine have more sitting down in them.”',
    'brief': 'Ask the clerk where the pads came from, find the press, and arrest whoever is printing. Get the plates.',
    'clues': {
        'tuesday': 'The issuing clerk admits the man in the long coat brought ready-sealed pads every Tuesday and paid him a shilling to stamp the top sheet. The ink smelt of an engraver’s shop.',
        'backroom': 'The engraver on Holofernes Street lets his back room to a quiet young man who works at night and pays on time, in new coins.',
        'petition': 'Mr Ledgsay, the stationer, looked at the forged permit for nothing, called it a forgery, and asked you to sign his petition for a proper city seal office.',
        'forger': 'You arrested the young man in the engraver’s back room, at a little press, with a half-printed sheet of permits. He gives his name as Mark and nothing else.',
        'plates': 'You seized the engraved plates: a Watch notice, a city permit and a Thieves’ Guild licence, with the little key cut backwards. Cheery says they are cut in an old style, the way nobody has cut seals for thirty years.',
    },
    'scenes': [
        {'id': 'clerk-again', 'place': 'archives', 'spot': 'talk', 'label': 'Ask the clerk where the pads came from',
         'title': 'The issuing clerk', 'speaker': 'The issuing clerk',
         'text': '“Every Tuesday. Polite man, long coat. A pad of forms, already sealed, and a shilling for me to stamp the top one so it looked issued.” He will not look at you. “I never asked where he had them printed. The ink smelt of an engraver’s, the good black kind. I thought he was saving me work.”',
         'gives': ['tuesday']},
        {'id': 'engraver', 'place': 'in-engraver', 'spot': 'talk', 'label': 'Ask the engraver about the back room',
         'title': 'The engraver, Holofernes Street', 'speaker': 'The engraver',
         'text': '“The back room? Let to a young fellow. Quiet. Works nights, mostly, and pays on the nail in new coins, which is more than I can say for anybody else on this street.” He glances at the door at the back. “He’s in there now, I should think. He usually is.”',
         'gives': ['backroom']},
        # The arrest, in the back room itself (#390; Mark, 12 Dec): the engraver shows you through.
        {'id': 'press', 'place': 'in-engraver-back', 'spot': 'talk', 'label': 'Arrest the young printer', 'requires': ['tuesday', 'backroom'],
         'title': 'The engraver’s back room', 'speaker': 'The young printer',
         'text': 'He finishes pulling the sheet before he looks up: a dozen of the city’s seals, still wet. He puts it down very carefully, and raises his hands. “I only print what I’m asked to print.” He gives his name as Mark, and nothing else. “I’m not saying who. You can ask all night.” Then, quieter: “It won’t stop with me, you know. It was never about me.” You take the plates off the press. They are still warm.',
         'gives': ['plates', 'forger']},
        {'id': 'ledgsay', 'place': 'in-stationer', 'spot': 'talk', 'label': 'Show Mr Ledgsay the forged permit',
         'title': 'Mr Ledgsay’s counter', 'speaker': 'Mr Ledgsay',
         'text': 'He holds the permit up to the window and sighs. “A forgery, officer, and not even a good one. Look at the wax.” No charge, of course. Then he slides a sheet across the counter, already half full of signatures, and holds out a pen. “This is why the city needs a proper seal office. One seal, checked, on every paper. A small fee. Would you sign? The Bakers have.”',
         'choice': {'prompt': 'The pen is held out. The ink is very good.', 'options': [
             {'id': 'sign', 'label': 'Sign his petition', 'gives': ['petition'], 'sets': {'petition': 'signed'},
              'text': 'You sign. He blots it for you himself, and beams. “A copper who understands paper. Come back any time, officer. I hear all sorts across this counter.”'},
             {'id': 'refuse', 'label': 'Say you’ll think about it', 'gives': ['petition'], 'sets': {'petition': 'refused'},
              'text': '“Of course, officer. Of course.” He takes the sheet back and smooths it flat, and for a moment he is not smiling. Then he is again. “Do think about it.”'}]}},
    ],
    'file': {
        'place': 'colon', 'label': 'Report to Sergeant Colon', 'officer': 'Sergeant Colon',
        'title': 'Reporting: The Back Room', 'prompt': '“Go on. Who’s been printing the city?”',
        'reject': 'Colon squints at your notes. “That’s not what this says. Have another look.”',
        'findings': [
            {'id': 'press', 'label': 'The forger and his plates, taken at the press in the engraver’s back room',
             'requires': ['tuesday', 'backroom', 'forger', 'plates'], 'outcome': 'full', 'merit': 16, 'coins': 4,
             'summary': 'Forger arrested at his press with the plates; he will not say who pays him.',
             'reply': 'Colon turns a plate over in his fingers: the little key, cut backwards. “Well, that’s the press stopped.” He frowns. “Won’t say who pays him, though. Somebody does. Lads like that don’t buy paper this good on what a back room earns.” He drops the plate on the desk. “Mister Vimes says it’s not finished. When he says that, it never is.”'},
        ],
    },
}, {
    # ---- Beat 4, Corporal: a real detour, then a toll for it with a sharp new seal: somebody is still printing.
    # Watching and a scrap, no paper-comparing (Mark, 11 Dec). Given by Vimes at the Corporal promotion.
    'id': 'CW-ST-03', 'title': 'The Detour Toll', 'story': 4, 'after': ['CW-ST-02'], 'rank': 3,
    'where': 'Short Street',
    'giverLine': 'Sergeant Colon: “Mister Vimes has the Brass Bridge mended, proper this time, and the carts sent round by Short Street. His notice, his signature, not a penny to pay. He says if anybody charges for that detour, he wants to know who. So do I. I’ve been round Short Street. It isn’t.”',
    'brief': 'Find out who is charging a toll on Vimes’s free detour, watch how it works, and bring the collectors in.',
    'clues': {
        'toll': 'A carter on Short Street paid a penny for the free detour and got a ticket for it, with a crisp new seal.',
        'collectors': 'Two hired men work a trestle toll on Short Street. At noon a polite man in a long coat collects the takings and goes.',
        'round': 'You found him by his old round from the washing fines: Market side first, then down to the toll. The same collector, still collecting, with the forger in the cells. A familiar face is not proof of who sends him.',
        'sharp': 'Mr Ledgsay came to help. He says the seal on the toll ticket is freshly cut: somebody has new plates.',
        'tickets': 'The collectors’ satchel: a book of toll tickets, every seal sharp and new, on paper better than the job deserves.',
        'collared2': 'You collared the bigger of the two collectors at the toll.',
    },
    'scenes': [
        {'id': 'carter', 'place': 'short-street', 'spot': 'talk', 'label': 'Ask the carter about the toll',
         'title': 'Short Street', 'speaker': 'A carter',
         'text': '“Free, they said. Commander Vimes’s own notice. Then round the corner there’s a trestle and two big lads and a board: Detour Toll, one penny.” He shows you the ticket. “Very official. Look at that seal. Sharp as you like.”',
         'gives': ['toll']},
        {'id': 'round', 'place': 'market', 'spot': 'talk', 'label': 'Watch the long coat’s old round', 'requires': ['toll'],
         'requiresFiled': {'CW-NC-12': ['collector']}, 'unless': ['collectors'], 'title': 'The Market side, before noon', 'speaker': '',
         'text': 'You saw his round once, for the washing fines: the Market side first, always. You wait there, and there he is, long coat and all, strolling as if he owns the morning. He goes straight down to Short Street, takes a bag from two big men at a trestle with a painted board, and strolls away towards the river. The toll is his round now. The forger is in the cells, and the money still goes the same way.',
         'gives': ['collectors', 'round']},
        {'id': 'watch', 'place': 'short-street', 'spot': 'talk', 'label': 'Watch the toll from a doorway', 'requires': ['toll'], 'unless': ['round'],
         'title': 'From a doorway on Short Street', 'speaker': '',
         'text': 'You find a doorway with a view and a smell, and wait. Two big men, a trestle and a painted board. Every cart stops; every carter pays; every carter gets a ticket. At noon a polite man in a long coat strolls up, takes the bag, says something that makes them laugh, and strolls away towards the river. He does not look back. He has never needed to.',
         'gives': ['collectors']},
        {'id': 'ledgsay-toll', 'place': 'short-street', 'spot': 'talk', 'label': 'Talk to Mr Ledgsay, who has come to help', 'requires': ['collectors'],
         'title': 'Mr Ledgsay, helping', 'speaker': 'Mr Ledgsay',
         'text': 'Mr Ledgsay has come down from Upper Broad Way, he says, because he heard there was trouble with papers. He takes a ticket from a carter, holds it to the light, and frowns. “Freshly cut, officer. Somebody has new plates.” He hands it back with a sad little smile. “You see how it is. Catch one printer and another sets up. A city without a proper seal office is a city that will always be forged.”',
         'gives': ['sharp']},
    ],
    'file': {
        'place': 'colon', 'label': 'Report to Sergeant Colon', 'officer': 'Sergeant Colon',
        'title': 'Reporting: The Detour Toll', 'prompt': '“Well? Who’s charging for Mister Vimes’s free road?”',
        'reject': 'Colon squints at your notes. “That’s not what this says. Have another go.”',
        'findings': [
            {'id': 'toll', 'label': 'Hired collectors on a toll with fresh-cut seals; the long-coat man takes the money',
             'requires': ['toll', 'collectors', 'sharp', 'tickets', 'collared2'], 'outcome': 'full', 'merit': 18, 'coins': 4,
             'summary': 'Toll stopped, collector arrested; fresh plates somewhere, and the long-coat man takes the money.',
             'reply': 'Colon turns a ticket over. “New plates, and the printer’s in the cells. So somebody’s paid for another.” He jerks a thumb at the cells. “Your big lad says the gentleman in the long coat hired them. Never gave a name. Gave very good money.” He sets the ticket down. “Mister Vimes says to tell you: next time the long coat goes out collecting, he wants him followed. All the way.”'},
            {'id': 'toll-stopped', 'label': 'The toll stopped and the tickets seized; the collectors got away',
             'requires': ['toll', 'collectors', 'sharp', 'tickets'], 'outcome': 'partial', 'merit': 9, 'coins': 1,
             'summary': 'Toll stopped and tickets seized; the collectors got away.',
             'reply': '“Well, the carts are through for nothing, which is what Mister Vimes wanted.” Colon frowns at the sharp new seal. “But somebody’s still printing, and that long coat’s still walking about.”'},
        ],
    },
}, {
    # ---- Beat 5, the last night: with your own lance-constable, follow the long coat; wait and prove it, or stop
    # it early (traders safe, Ledgsay not proved). What Ledgsay lets slip depends on the petition. Then the Palace.
    'id': 'CW-ST-04', 'title': 'The Last Night', 'story': 5, 'after': ['CW-ST-03'], 'rank': 3, 'patrolSince': {'case': 'CW-ST-03', 'count': 3},
    'where': 'Upper Broad Way and the Shades, after dark',
    'giverLine': 'Sergeant Colon: “Mister Vimes says the long coat goes out collecting again, and when he does, you follow him. All the way. And you’re taking Lance-Constable Spindle. He’s new. Bring him back.”',
    'brief': 'Find out when the long coat goes collecting, follow his lantern after dark, and choose your moment.',
    'clues': {
        'spindle': 'Lance-Constable Spindle is yours for the night: very new, very keen, helmet a size too big.',
        'tonight': 'The long coat is out collecting tonight.',
        'followed': 'You followed the long coat’s lantern after dark, down into the Shades. At every door: “Twopence. Lamp money, by order of the Watch.” The Watch ordered no such thing.',
        'watched': 'You watched him finish: twopence a door, “lamp money, by order of the Watch”, every penny written in his little book.',
        'stopped': 'You stopped the collection at the last three doors. They kept their pennies tonight; the rest had already paid.',
        'book': 'The long coat’s takings book: every penny, street by street, headed “For J.”, the last tally “For Father”, signed M. Ledgsay. Tucked inside, a folded note: “Shades tonight, to the last doors. Twopence a door. Call it lamp money, by order of the Watch. J.” Who wrote it: the same small upright hand, the J with the hook, that you saw Mr Ledgsay write tonight. What it asks: exactly what you watched his brother do, door by door.',
        'hand': 'An ordinary sample of Mr Ledgsay’s writing: very tidy, small, upright, the J with a little hook at the top.',
        'collared3': 'You arrested the long coat, who gave his name at last: Matthew Ledgsay.',
    },
    'scenes': [
        {'id': 'spindle', 'place': 'colon', 'spot': 'talk', 'label': 'Meet your lance-constable',
         'title': 'Watch Square', 'speaker': 'Sergeant Colon',
         'text': '“This is Lance-Constable Spindle. He’s yours.” Spindle salutes with the wrong hand, corrects it, and knocks his helmet over his eyes. “Sir! I mean, Corporal! I mean—” “Keep him alive,” says Colon. “That’s the whole of the job, really. The rest is just walking.”',
         'gives': ['spindle']},
        {'id': 'slip', 'place': 'in-stationer', 'spot': 'talk', 'label': 'Drop in on Mr Ledgsay', 'requires': ['spindle'],
         'requiresStory': {'petition': 'signed'}, 'title': 'Mr Ledgsay’s counter', 'speaker': 'Mr Ledgsay',
         'text': 'He is pleased to see you; you signed, after all. He chats about paper, and the weather, and the Bakers. Then, wrapping a parcel: “My brother’s out on his rounds again tonight, poor fellow. Works far too hard. I do worry about him, down in the Shades after dark.” He ties the string with a neat little bow, and writes the label while you watch: “Mrs Cake, Elm Street. Paid. J. Ledgsay.” Very tidy. The J has a little hook at the top.',
         'gives': ['tonight', 'hand']},
        {'id': 'shut', 'place': 'ledgsay-door', 'spot': 'talk', 'label': 'Look in at Mr Ledgsay’s', 'requires': ['spindle'],
         'unlessStory': {'petition': 'signed'}, 'title': 'Upper Broad Way, late', 'speaker': '',
         'text': 'The shop is shut early: a card in the window, CLOSED, in a very tidy hand. Through the glass, a lamp burns in the back room and two cups stand on the counter. Somebody has called, and somebody is going out. Spindle presses his nose to the glass. You pull him back before it leaves a mark. Pinned under the card, a note for callers: “Parcels with Mrs Huggs next door. J. Ledgsay, Stationer.” Very tidy. The J has a little hook at the top.',
         'gives': ['tonight', 'hand']},
        {'id': 'follow', 'place': 'shades-street', 'spot': 'talk', 'label': 'Follow the lantern after dark', 'requires': ['tonight'], 'clock': 1320,
         'title': 'The Shades, after dark', 'speaker': '',
         'text': 'You find the lantern on Upper Broad Way and keep it two streets ahead. The long coat goes down into the Shades, door to door, unhurried. At every door, a hand comes out with pennies, and at every door the same words: “Twopence. Lamp money, by order of the Watch.” Nobody argues. Spindle opens his mouth to say the Watch never ordered any such thing. You put a hand on his shoulder, and he shuts it again.',
         'gives': ['followed']},
        {'id': 'decide-night', 'place': 'shades-street', 'label': 'Choose your moment', 'requires': ['followed'],
         'title': 'The last doors', 'speaker': '',
         'text': 'Three doors left. If you wait, you see the whole of it, the book and all, and some of these people pay once more. If you move now, the last three keep their pennies; but a man with a bag of pennies that nobody will swear to is only a man with a bag.',
         'choice': {'prompt': 'Spindle looks at you. So does the dark.', 'options': [
             {'id': 'wait', 'label': 'Wait, and watch him finish', 'gives': ['watched'], 'sets': {'ending': 'proved'},
              'text': 'You wait. Three doors, three hands, three lots of pennies, and each one written in a little book by the light of the lantern. Spindle is shaking. So, a little, are you.'},
             {'id': 'stop', 'label': 'Stop it now', 'gives': ['stopped'], 'sets': {'ending': 'stopped'},
              'text': 'You step out with your lantern raised and say, loudly, that the Watch is here and nobody owes anybody anything. The last three doors shut. The long coat looks at you for a long moment, bows very slightly, and walks away with a bag of other people’s pennies. Not one of them will say what they paid for. In the Shades, money in a bag proves nothing, and he knows it.'}]}},
    ],
    'file': {
        'place': 'colon', 'label': 'Report to Sergeant Colon', 'officer': 'Sergeant Colon',
        'title': 'Reporting: The Last Night', 'prompt': '“Well? And is Spindle still in one piece?”',
        'reject': 'Colon squints at your notes. “That’s not what happened. Try again.”',
        'findings': [
            {'id': 'proved', 'label': 'The long coat is Matthew Ledgsay, collecting on Mr Ledgsay’s written order, in Mr Ledgsay’s own hand; arrested',
             'requires': ['spindle', 'tonight', 'hand', 'followed', 'watched', 'book', 'collared3'], 'outcome': 'full', 'merit': 25, 'coins': 6,
             'summary': 'Matthew Ledgsay arrested with his takings book, “For J.”, “For Father”, and James’s note. The Ledgsays proved.',
             'reply': 'Colon reads the last page twice, and the note. “For J. For Father.” He closes the book very gently. “Mister Vimes has gone up Upper Broad Way himself. Took his good truncheon, and didn’t need it.” He looks at Spindle, who is still in one piece. “And you’re wanted at the Palace. Comb your hair.”'},
            {'id': 'proved-away', 'label': 'The book is Matthew Ledgsay’s, collecting on Mr Ledgsay’s written order, in Mr Ledgsay’s own hand; he got away',
             'requires': ['spindle', 'tonight', 'hand', 'followed', 'watched', 'book'], 'outcome': 'full', 'merit': 22, 'coins': 5,
             'summary': 'The takings book, signed M. Ledgsay, and James’s note in his own hand. The Ledgsays proved; Matthew still out.',
             'reply': 'Colon reads the last page twice, and the note. “For J. For Father.” He closes the book very gently. “Mister Vimes has gone up Upper Broad Way himself. As for the brother, he’s a man with a lantern in a city full of us. We’ll have him by Tuesday.” He looks at Spindle. “And you’re wanted at the Palace. Comb your hair.”'},
            {'id': 'stopped-early', 'label': 'The collection stopped and the traders safe; nothing to hold him on',
             'requires': ['spindle', 'tonight', 'followed', 'stopped'], 'outcome': 'partial', 'merit': 14, 'coins': 2,
             'summary': 'The last three doors kept their pennies; nobody hurt; the petition dead; the Ledgsays not proved.',
             'reply': '“Last three doors kept their pennies, and nobody got hurt. That’s a night’s work.” Colon sighs. “But the long coat walked, and Mr Ledgsay is selling paper this morning same as ever. Not proved.” He brightens a bit. “Mind you, word’s got round there was Watch on the street at night. The Bakers have took their names off his petition, and half of Short Street with them. Nobody wants a seal office that brings coppers to the door.” He shrugs. “You’re wanted at the Palace anyway. Comb your hair.”'},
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
        'fight': {'kind': 'thief', 'name': 'The lad in the red cap', 'sheet': 'lad-red-cap', 'scale': 0.82,
            'intro': 'The lad backs against a wall, looks at the badge, looks at the street, and puts his fists up.',
            'won': ['Collared!', 'He sits down hard on the cobbles. The purse is still in his fist; he lets you have it.'],
            'lost': ['Slipped away', 'He ducks under your arm and is gone into the crowd.']}},
    'CW-ST-04': {'kind': 'meet', 'needs': ['watched'], 'place': 'shades-street', 'who': 'matthew-ledgsay-lantern', 'far': 6,
        'name': 'The man in the long coat', 'gives': ['book'], 'gives_caught': ['collared3'], 'stamp': 'NICKED', 'height': 50,
        'show': 'res://assets/evidence/takings-book.webp',
        'task': 'The long coat is turning for home: step out and stop him.',
        'see': 'He writes the last pennies in his little book by the lantern, and turns for home. You step out. Spindle steps out too, slightly too early, and falls over a bucket.',
        'caught': 'He looks at your stripes, and at Spindle getting up, and at the little book in his own hand. He holds it out without being asked, a folded note still tucked in it, and gives his name at last: Matthew Ledgsay. “James said you were the careful sort,” he says. “He was right. He usually is.”',
        'lost': 'He is gone into the dark, lantern and all. But he dropped the little book when Spindle fell over the bucket, and the bucket is still there, and so is the book, with a folded note tucked in it.'},
    'CW-ST-03': {'kind': 'meet', 'needs': ['toll', 'collectors', 'sharp'], 'place': 'short-street', 'who': 'docker', 'far': 6,
        'name': 'The toll collector', 'gives': ['tickets'], 'gives_caught': ['collared2'], 'stamp': 'NICKED', 'height': 50,
        'task': 'Shut the toll on Short Street: tell the collectors it is over.',
        'see': 'You walk up to the trestle. The bigger collector puts down the money bag, looks at your stripes, looks at his mate, and rolls up his sleeves.',
        'caught': 'He sits on his own trestle, which gives. “Gentleman paid us,” he says, to the cobbles. “Long coat. Very polite. Never said his name.” His mate is long gone. The satchel of tickets is not.',
        'lost': 'They are off down Short Street, which takes a while. They leave the satchel: a book of tickets, every seal sharp and new.',
        'fight': {'kind': 'thief', 'name': 'The toll collector', 'sheet': 'shades-bruiser',
            'intro': 'The bigger collector rolls up his sleeves. His mate holds the money bag and looks for the nearest corner.',
            'won': ['Toll closed', 'He sits down on his own trestle, which gives. The carts go through for nothing.'],
            'lost': ['They ran for it', 'They are off down Short Street, which takes a while, but they are gone.']}},
}

# ---- Beat 2: The Forged Permit, the first case Vimes gives you, with Sergeant Littlebottom (main.gd).
# The case already in the game keeps its seal, its wax comparison and the driver; the story adds the Thieves'
# Guild's true licence and the man in the long coat at the clerk's counter.
PLACES = {'shades-street': {'name': 'the Shades, after dark', 'at': [82, 246, 'STREET']},
          'ledgsay-door': {'name': 'outside Mr Ledgsay’s, Upper Broad Way', 'at': [157, 283, 'STREET']},
          'short-street': {'name': 'Short Street', 'at': [115, 262, 'STREET']},
          'thieves': {'name': 'the Thieves’ Guild registry', 'at': [124, 255, 'APRON:guild-thieves'], 'door': 'guild-thieves', 'spot': 'talk'}}
PERMIT = {
    'clues': {
        'key': 'Set beside a true Guild licence from Mr Boggis, the purse-snatcher’s licence has the little key by its number printed backwards. It is a forgery, and on the same paper as the permit.',
        'pad': 'A polite man in a long coat was buying a pad of ready-sealed permit forms at the clerk’s counter. He ran when he saw your badge. You have the pad.',
        'likecoat': 'The man at the clerk’s counter fits the neighbour’s description from the washing fines in the Shades: long coat, very polite. A possible match, no more.',
        'samecoat': 'You have seen him before. The man at the clerk’s counter is the collector you watched working the Market side for the washing fines in the Shades: the same face, the same coat, the same unhurried walk.',
    },
    'scenes': [
        {'id': 'guild', 'place': 'thieves', 'spot': 'talk', 'label': 'Ask the Thieves’ Guild about the licence',
         'title': 'The Thieves’ Guild registry', 'speaker': 'Mr Boggis',
         'text': '“Spratt? Never heard of him, and I hear of everybody.” Mr Boggis takes a licence out of a drawer and lays it on the counter. “That is a licence. Ours. Put yours beside it and tell me what you see. If somebody is printing my members, officer, I should like to know who, before I find out myself.”'},
        # #396: The Fine on the Nail, filed. Seen him yourself: you know him. Only heard of him: he might be the one.
        {'id': 'samecoat', 'place': 'archives', 'spot': 'talk', 'label': 'Think back: you’ve seen that coat before', 'requires': ['pad'],
         'requiresFiled': {'CW-NC-12': ['collector']}, 'optional': True, 'title': 'Outside the Guild Archives', 'speaker': '',
         'text': 'It nags at you all the way down the steps, and then you have it. The Market side, the washing fines in the Shades: a long coat tapping each notice and holding out his hand. The same face. The same unhurried walk, until he saw your badge. You write it down, and you do not write down who he works for, because you do not know. Yet.',
         'gives': ['samecoat']},
        {'id': 'likecoat', 'place': 'archives', 'spot': 'talk', 'label': 'Think back: a long coat, very polite', 'requires': ['pad'],
         'requiresFiled': {'CW-NC-12': ['fraud']}, 'optional': True, 'title': 'Outside the Guild Archives', 'speaker': '',
         'text': 'Long coat, very polite. That is what the neighbour in the Shades said about the man who took her three coins for the Watch’s washing fine. It could be him. Half the city owns a long coat, and the other half is very polite to coppers. You write it down as a maybe.',
         'gives': ['likecoat']},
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
PLACES['in-engraver-back'] = dict(data['places']['in-engraver'], name='the engraver’s back room, Holofernes Street',
                                  room='lm-engraver-back', through='Go through to the back room')
data['places'].update(PLACES)
for c in data['cases']:
    if c['id'] != 'CW-SC-03':
        continue
    c['story'] = 2
    c['clues'].update(PERMIT['clues'])
    mine = {sc['id'] for sc in PERMIT['scenes']}
    c['scenes'] = [sc for sc in c['scenes'] if sc['id'] not in mine] + PERMIT['scenes']      # replaced, so edits here take
    c['file']['findings'] = [f for f in c['file']['findings'] if f['id'] != PERMIT['finding']['id']]
    c['file']['findings'].insert(0, PERMIT['finding'])
    # #398: the story starts from this report, so Colon takes only the whole of it. A thin report used to close
    # the case and lock the licence and the pad away. The wrong answer (arresting the driver) stays.
    c['file']['findings'] = [f for f in c['file']['findings'] if f['id'] in ('paper', 'overreach')]
    c['file']['not_yet'] = ('“Mister Vimes wants the lot, not half of it.” Colon counts on his fingers. “Is the permit really what it says? '
                            'Put it beside the true seal in your notebook. Is that thief’s licence one of the Guild’s? Ask Mr Boggis, and put it '
                            'beside his. And who sells sealed forms by the pad? Watch the clerk’s counter. Then come back.”')
ex = extras.setdefault('CW-SC-03', {})
ex.setdefault('_case', {})['finale'] = PERMIT['finale']

# #396: if the permit case is already filed, watching the collector here is the moment you know him.
for c in data['cases']:
    if c['id'] != 'CW-NC-12':
        continue
    c['clues']['samecoat'] = ('You have seen him before: the collector is the man in the long coat who bolted from the clerk’s counter at '
                              'the Guild Archives, leaving his pad of sealed forms. The same face, the same coat.')
    c['scenes'] = [sc for sc in c['scenes'] if sc['id'] != 'samecoat-back']
    if True:
        c['scenes'].append({'id': 'samecoat-back', 'place': 'market', 'spot': 'talk', 'label': 'Think back: you’ve seen that coat before',
            'requires': ['collector'], 'requiresFiled': {'CW-SC-03': []}, 'optional': True, 'title': 'The Market side', 'speaker': '',
            'text': 'You know that walk. The clerk’s counter at the Guild Archives: a polite man in a long coat who set a pad of sealed forms down very carefully, and ran. The same man, collecting for a Watch that never asked him to. You write it down. Who he works for, you still do not know.',
            'gives': ['samecoat']})

# Matthew Ledgsay is the polite man in the long coat wherever he turns up (Mark approved his figure, #378).
nail = extras.get('CW-NC-12', {})
if 'watch-collector' in nail and 'watch' in nail['watch-collector']:
    nail['watch-collector']['watch']['who'] = 'matthew-ledgsay'
if '_case' in nail and 'finale' in nail['_case']:
    nail['_case']['finale']['who'] = 'matthew-ledgsay'

# ---- The patrol cases open by rank (docs/STORY-PLAN.md: about seven per rank). 0 Recruit, 1 Lance-Constable,
# 2 Constable, 3 Corporal. Short street jobs first; the long cases and the ones that end in a fight later.
# A case not listed here is open from the start.
RANK = {}
for r, ids_ in enumerate([
        ['CW-SC-01', 'CW-SC-02', 'CW-SC-05', 'CW-SC-06', 'CW-SC-08', 'CW-SC-09', 'CW-SC-11', 'CW-SC-13'],
        ['CW-SC-03', 'CW-SC-07', 'CW-SC-10', 'CW-SC-12', 'CW-SC-14', 'CW-NC-08', 'CW-NC-12', 'CW-IN-01', 'CW-IN-03'],
        ['CW-NC-05', 'CW-NC-43', 'CW-IN-05', 'CW-IN-06', 'CW-IN-07', 'CW-IN-09'],
        ['CW-MY-01', 'CW-SC-04', 'CW-IN-02', 'CW-IN-04', 'CW-IN-08']]):
    for i in ids_:
        RANK[i] = r

# ---- The thread: every forgery is on paper "better than the job deserves" (thick, smooth, does not curl in
# the damp). Players meet it in the patrol cases before Vimes says it aloud. One sentence added to the scene
# where the paper is looked at; nothing else changes.
PAPER = ' The paper is better than the job deserves: thick, smooth, and it doesn’t curl in the damp.'
THREAD = {('CW-NC-12', 'read-fine'): PAPER,
          ('CW-SC-14', 'collector'): ' He shows you the repair chit: a proper-looking form, sealed.' + PAPER}

# ---- The city remembers (#330): near where a case happened, once it is filed, somebody may say so in passing.
REMEMBER = {
    'CW-ST-01': ('market', 'Got my purse back, officer. Receipt and all.'),
    'CW-NC-08': ('drum', 'Two pegs by the Drum door now. Your doing, they say.'),
    'CW-NC-12': ('shades', 'No more fines on the doors since you came round.'),
    'CW-NC-05': ('quay', 'Bread came the right way this week. Folded twice.'),
    'CW-NC-43': ('quay', 'That sack got where it was going, officer.'),
    'CW-SC-14': ('lantern', 'Lamp’s lit, and nobody’s charging for the dark.'),
    'CW-IN-04': ('in-bucket', 'The Bucket’s whisky takes the varnish off again.'),
    'CW-SC-03': ('archives', 'Carts are through by the Archives again. Proper permits.'),
    'CW-ST-03': ('short-street', 'Free road, like the notice says. Mister Vimes’s notice.'),
    'CW-ST-04': ('shades-street', 'Nobody’s come collecting since. Not a soul. Odd, that.'),
}

for c in data['cases'] + CASES:     # the story cases too: they join the list below
    if c['id'] in REMEMBER:
        c['remember'] = {'place': REMEMBER[c['id']][0], 'line': REMEMBER[c['id']][1]}
    if c['id'] in RANK:
        c['rank'] = RANK[c['id']]
    for sc in c['scenes']:
        add = THREAD.get((c['id'], sc['id']))
        if add and add.strip() not in sc['text']:
            sc['text'] = sc['text'] + add

# ---- Mr Ledgsay at his door: passing his shop after a story case is filed, he has a word, once. The second
# depends on whether you signed his petition (state story.petition).
data['doorway'] = [
    {'id': 'ledgsay-permits', 'after': 'CW-SC-03', 'place': 'in-stationer', 'speaker': 'Mr Ledgsay',
     'text': 'Mr Ledgsay is at his door, sweeping a step that is already clean. “Forged permits, they tell me. Dreadful. A whole city running on paper and nobody checking it.” He leans on the broom. “That is all a seal office would be, officer. Somebody checking.”'},
    {'id': 'ledgsay-printer', 'after': 'CW-ST-02', 'place': 'in-stationer', 'speaker': 'Mr Ledgsay',
     'byPetition': {
        'signed': 'Mr Ledgsay waves from his doorway as if you were old friends. “A printer, they say! Well done, officer, well done.” He lowers his voice. “Of course, while there is no seal office there will always be another. Do drop in. I hear all sorts.”',
        'refused': 'Mr Ledgsay nods from his doorway, polite and cool. “A printer, they say. Well done.” He does not come down the step. “There will always be another, officer. Unless something changes.”',
        'none': 'Mr Ledgsay nods from his doorway. “A printer, they say! Well done, officer.” He smiles. “There will always be another, of course. Unless something changes.”'}},
]

ids = {c['id'] for c in CASES}
data['cases'] = CASES + [c for c in data['cases'] if c['id'] not in ids]
for c in CASES:
    if c['id'] not in FINALES and extras.get(c['id'], {}).get('_case', {}).get('finale'):
        del extras[c['id']]['_case']['finale']     # a finale since replaced (CW-ST-02: the arrest is in the back room now)
for k, f in FINALES.items():
    extras[k] = {'_case': {'finale': f}}
json.dump(data, open(P, 'w'), ensure_ascii=False, indent=1)
open(P, 'a').write('\n')
json.dump(extras, open(EX, 'w'), ensure_ascii=False, indent=1)
open(EX, 'a').write('\n')
print(len(CASES), 'story case(s)')
