#!/usr/bin/env python3
"""Side quests (Mark, 15 December 2026: "side quests more than standard jobs", "eight's not a dozen",
"spread them out", "take some cues from the books"). Sixteen, four per rank, around the city.

Each starts with somebody on the street (they wait at their spot and call out when you come near), takes you
into a building or two, and is reported back to whoever started it. Each has a useful tip: a thing in a room
whose hover tip says plainly what you can do with it, and doing it moves the quest on.

Writes them into godot/data/city-cases.json (marked "side": true, so Colon never hands them out) with their
street places, and their endings into godot/data/case-extras.json. Run after tools/godot-story-cases.py.
Plan: docs/LIVED-IN-PLAN.md. Every quest is checked against docs/lore/CITY-WATCH-LORE-BIBLE.md."""
import json
P, EX = 'godot/data/city-cases.json', 'godot/data/case-extras.json'
data, extras = json.load(open(P)), json.load(open(EX))

# ---- Places: the street spots where each quest starts, and the rooms it takes you into.
PLACES = {
    'sq-short-street': {'name': 'Short Street, by the cobbler’s', 'at': [115, 268, 'STREET']},
    'in-cobbler': {'name': 'the cobbler’s, Short Street', 'at': [115, 270, 'DOOR'], 'door': 'landmark:short-street-cobbler', 'spot': 'talk'},
    'in-cockbill': {'name': 'a house on Cockbill Street', 'at': [82, 287, 'DOOR'], 'door': 'landmark:cockbill-street-house', 'spot': 'talk'},
    'sq-thieves': {'name': 'outside the Thieves’ Guild', 'at': [133, 243, 'STREET']},
    'sq-market': {'name': 'the Market Hall approach', 'at': [61, 271, 'STREET']},
    'sq-elm-street': {'name': 'Elm Street, by Mrs Cake’s', 'at': [89, 246, 'STREET']},
    'in-mrscake': {'name': 'Mrs Cake’s Lodging House', 'at': [89, 248, 'DOOR'], 'door': 'landmark:mrs-cakes-lodging-house', 'spot': 'talk'},
    'sq-morphic': {'name': 'Morphic Street', 'at': [99, 57, 'STREET']},
    'sq-lag-lane': {'name': 'Lag Lane, by the Tanty', 'at': [141, 124, 'STREET']},
    'in-bakery': {'name': 'the Corner Bakery', 'at': [74, 276, 'APRON:bakery'], 'door': 'bakery', 'spot': 'talk'},
    'sq-hobson': {'name': 'outside Hobson’s Livery Stable', 'at': [97, 211, 'STREET']},
    'sq-whirligig': {'name': 'Whirligig Alley, by the Dwarf Bread Museum', 'at': [50, 258, 'STREET']},
    'sq-trolls-head': {'name': 'the Shades, by the Troll’s Head', 'at': [88, 259, 'STREET']},
    'in-trolls-head': {'name': 'the Troll’s Head', 'at': [88, 257, 'DOOR'], 'door': 'landmark:trolls-head', 'spot': 'talk'},
    'in-ironmonger': {'name': 'the dwarf ironmonger, Treacle Mine Road', 'at': [34, 202, 'DOOR'], 'door': 'landmark:treacle-dwarf-ironmonger', 'spot': 'talk'},
    'sq-sator': {'name': 'Sator Square, by the University gates', 'at': [176, 150, 'STREET']},
    'in-uu': {'name': 'Unseen University', 'at': [173, 148, 'DOOR'], 'door': 'landmark:university-gates', 'spot': 'talk'},
    'sq-assassins': {'name': 'outside the Assassins’ Guild', 'at': [112, 241, 'STREET']},
    'assassins': {'name': 'the Assassins’ Guild', 'at': [114, 239, 'APRON:guild-assassins'], 'door': 'guild-assassins', 'spot': 'talk'},
    'sq-biers': {'name': 'the Shades, by Biers', 'at': [94, 259, 'STREET']},
    'in-biers': {'name': 'Biers', 'at': [94, 257, 'DOOR'], 'door': 'landmark:biers', 'spot': 'talk'},
    'in-yard-coffee': {'name': 'the coffee house, Pseudopolis Yard', 'at': [110, 135, 'DOOR'], 'door': 'landmark:yard-coffee-stall-house', 'spot': 'talk'},
    'sq-polestaff': {'name': 'Polestaff Lane, by the pet shop', 'at': [134, 137, 'STREET']},
    'in-petshop': {'name': 'the pet shop, Polestaff Lane', 'at': [134, 135, 'DOOR'], 'door': 'landmark:polestaff-pet-shop', 'spot': 'talk'},
    'sq-beggars': {'name': 'outside the Beggars’ Guild', 'at': [166, 279, 'STREET']},
    'beggars': {'name': 'the Beggars’ Guild', 'at': [168, 277, 'APRON:guild-beggars'], 'door': 'guild-beggars', 'spot': 'talk'},
    'sq-temple': {'name': 'behind the Temple of Small Gods', 'at': [118, 292, 'STREET']},
    'in-florist': {'name': 'the florist, Salis Street', 'at': [114, 116, 'DOOR'], 'door': 'landmark:salis-street-florist', 'spot': 'talk'},
    'sq-clacks': {'name': 'the foot of the Clacks Tower', 'at': [127, 206, 'STREET']},
    'in-clacks': {'name': 'the Clacks Tower', 'at': [127, 204, 'DOOR'], 'door': 'landmark:clacks-tower', 'spot': 'talk'},
}


def report(officer, title, prompt, findings):
    return {'officer': officer, 'title': 'Reporting: ' + title, 'prompt': prompt,
            'reject': '“That’s not what happened, is it?” Have another look at your notes.', 'findings': findings}


Q = []

# ================================================================ RECRUIT
# 1. The Boots theory (Men at Arms): a good pair lasts ten years; the poor man buys cheap boots and wet feet.
Q.append({'id': 'CW-SQ-01', 'title': 'The Dear Boots', 'rank': 0, 'where': 'Short Street and Cockbill Street',
    'starter': {'place': 'sq-short-street', 'speaker': 'The cobbler', 'sheet': 'cobbler', 'call': '“Officer! A moment, if you’ve got one. I’ve been robbed, in a small way.”'},
    'giverLine': 'The cobbler: “The good boots. The dear pair, out of the window, gone in the night. Ten years’ wear in those, and they took them and left a pair of my cheap ones behind, soaked through. Somebody knew the difference, officer.”',
    'brief': 'Find out who took the dear boots from the cobbler’s window on Short Street.',
    'clues': {
        'swap': 'The thief left the cheap boots behind: cardboard soles, worn through, wet. A man who had paid for cheap boots more than once.',
        'prints': 'Wet prints of good new soles lead from the cobbler’s down towards Cockbill Street.',
        'found': 'In a house on Cockbill Street a working man is wearing the dear boots. He says he has bought cheap boots every winter for ten years and never once had dry feet.',
        'paid': 'You paid part of the price of the boots yourself, and the man will pay the rest a penny a week.',
        'nicked': 'You took the boots back and booked the man for theft.'},
    'scenes': [
        {'id': 'window', 'place': 'in-cobbler', 'spot': 1, 'label': 'Look at the gap on the wall of boots', 'title': 'The wall of boots',
         'speaker': 'The cobbler',
         'text': 'A gap where the good pair stood, and on the floor beneath it, a pair of the cobbler’s cheapest, dark with water. The soles are cardboard and hope. “Ten dollars, the good ones,” says the cobbler. “Last you ten years. Those are three, and they last a winter, if it’s a dry one.”',
         'gives': ['swap']},
        {'id': 'prints', 'place': 'sq-short-street', 'label': 'Follow the wet prints', 'title': 'Good soles', 'speaker': '',
         'requires': ['swap'],
         'text': 'Wet prints, from new soles with every nail in place, going away down the street. Somebody walked a long way last night in good boots and enjoyed every step. They turn off towards Cockbill Street.',
         'gives': ['prints']},
        {'id': 'house', 'place': 'in-cockbill', 'spot': 'talk', 'label': 'Ask about the boots', 'title': 'Dry feet', 'speaker': 'The householder',
         'requires': ['prints'],
         'text': 'He is wearing them. He doesn’t try to hide it. “Ten years I’ve bought cheap boots, officer. Thirty dollars, all told, and wet feet every winter. I could have had the good ones three times over, if I’d ever had ten dollars at once.” He looks at his feet as if they belonged to a richer man. “One night. I wanted to know what it was like.”',
         'choice': {'prompt': 'The boots are on his feet and the cobbler wants them back.', 'options': [
             {'id': 'pay', 'label': 'Put two dollars down yourself; he pays the rest a penny a week', 'gives': ['found', 'paid'],
              'text': 'He stares at the coins. Then he shakes your hand, hard. The cobbler, when you tell him, grumbles, and then writes it in his book as a sale.'},
             {'id': 'book', 'label': 'Take the boots back and book him', 'gives': ['found', 'nicked'],
              'text': 'He takes them off slowly, the way a man takes off a good coat for the last time, and puts his wet ones back on.'}]}},
    ],
    'file': report('The cobbler', 'The Dear Boots', '“Well? Have you got my boots?”', [
        {'id': 'paid', 'label': 'A poor man took them; he is paying for them, and you put down the first of it', 'requires': ['found', 'paid'],
         'outcome': 'full', 'merit': 9, 'coins': 0, 'summary': 'The boots taken by a poor man in cheap ones; sold to him on the slate.',
         'reply': '“A penny a week.” The cobbler shakes his head, and smiles despite himself. “It’s the boots, see. The rich man’s boots last, so he’s rich. The poor man’s don’t, so he stays poor. I just make ’em. You’re a soft touch, officer. Don’t tell anyone I said it was right.”'},
        {'id': 'nicked', 'label': 'A poor man took them; boots returned and the man booked', 'requires': ['found', 'nicked'],
         'outcome': 'full', 'merit': 8, 'coins': 1, 'summary': 'The boots recovered from a man on Cockbill Street; booked for theft.',
         'reply': '“Back in the window.” The cobbler puts them there, then stands looking at them a while. “Ten years he’s been buying my cheap ones, you say.” He doesn’t say anything else.'},
        {'id': 'half', 'label': 'Somebody in cheap boots took them, heading for Cockbill Street', 'requires': ['swap', 'prints'],
         'outcome': 'partial', 'merit': 4, 'coins': 0, 'summary': 'The thief traced towards Cockbill Street.',
         'reply': '“Cockbill Street. Well, that narrows it down to everyone who can’t afford boots.”'}]),
})

# 2. The Thieves' Guild: a licensed theft comes with a receipt, and a receipt keeps you safe for the year.
Q.append({'id': 'CW-SQ-02', 'title': 'Robbed Twice', 'rank': 0, 'where': 'the Thieves’ Guild',
    'starter': {'place': 'sq-thieves', 'speaker': 'An indignant gentleman', 'sheet': 'nobleman', 'call': '“You there! Watchman! I demand to be robbed properly!”'},
    'giverLine': 'An indignant gentleman: “I was robbed in the spring, officer, entirely properly. Licensed man, very civil, gave me a receipt. And I was robbed again last night! I have the receipt! It is good for the year! I have paid my dues to the system!”',
    'brief': 'Find out who robbed the gentleman a second time, receipt or no receipt.',
    'clues': {
        'receipt': 'The gentleman’s receipt from the Thieves’ Guild, issued in the spring, good for twelve months from the date.',
        'register': 'The Guild register shows the second robbery was done by a licensed member, Mr Ferret, on a busy night, without checking the street book.',
        'made-good': 'The Guild has returned the gentleman’s watch and fined Mr Ferret a month’s takings, as the rules say.'},
    'scenes': [
        {'id': 'receipt', 'place': 'sq-thieves', 'label': 'Look at the gentleman’s receipt', 'title': 'Received with thanks', 'speaker': 'An indignant gentleman',
         'text': 'He holds it up as if it were a writ. Thieves’ Guild, Ankh-Morpork. Received of the bearer: one purse, contents eleven dollars, with thanks. Valid twelve months. It is signed with a flourish and stamped. He has had it framed.',
         'gives': ['receipt']},
        {'id': 'register', 'place': 'thieves', 'spot': 0, 'label': 'Check last night’s jobs in the register', 'title': 'The register', 'speaker': 'Mr Boggis',
         'requires': ['receipt'],
         'text': 'Every licensed job in the city, by night and by street, in a careful hand. Mr Boggis runs a fat finger down last night’s page and stops, and sighs. “Ferret. Busy night, didn’t check the street book.” He looks pained. “A receipt is a receipt, officer. We are not animals.”',
         'gives': ['register']},
        {'id': 'boggis', 'place': 'thieves', 'spot': 'talk', 'label': 'Ask Mr Boggis to put it right', 'title': 'The rules are the rules', 'speaker': 'Mr Boggis',
         'requires': ['register'],
         'text': '“It will be put right.” A watch is produced from a drawer, polished, and a note written to the gentleman with the Guild’s apologies. “And Mr Ferret will be giving up a month’s takings to the widows’ fund. Do tell the gentleman. We like our clients to feel valued.”',
         'gives': ['made-good']},
    ],
    'file': report('An indignant gentleman', 'Robbed Twice', '“Well? Was I robbed improperly?”', [
        {'id': 'full', 'label': 'A licensed man robbed you by mistake; the Guild has returned your watch and fined him', 'requires': ['register', 'made-good'],
         'outcome': 'full', 'merit': 8, 'coins': 1, 'summary': 'A second, improper robbery put right by the Thieves’ Guild.',
         'reply': 'He takes the watch, and the Guild’s letter, and reads the letter twice. “Apologies,” he says. “From thieves.” He seems, on the whole, more pleased than if he had never been robbed at all.'},
        {'id': 'half', 'label': 'It was a licensed member who forgot to check', 'requires': ['register'],
         'outcome': 'partial', 'merit': 4, 'coins': 0, 'summary': 'The second robber named, but nothing returned.',
         'reply': '“Forgot! I shall write to the Times.”'}]),
})

# 3. Gaspode (Moving Pictures, Men at Arms): the talking dog who sells what he knows for food. Nobody else hears him.
Q.append({'id': 'CW-SQ-03', 'title': 'Gaspode’s Price', 'rank': 0, 'where': 'the Market and the Shades',
    'starter': {'place': 'sq-market', 'speaker': 'A stallholder', 'sheet': 'street-stallholder', 'call': '“Officer! Somebody’s had my cash box, and nobody saw a thing!”'},
    'giverLine': 'A stallholder: “Off the back of the stall, cash box and all, while I was serving. Nobody saw anything. Nobody ever sees anything round here. Only that scruffy dog, and he’s no use.”',
    'brief': 'Find the stallholder’s cash box. Somebody saw something. Possibly the dog.',
    'clues': {
        'nobody': 'Nobody at the Market saw who took the cash box. Only a small scruffy dog was watching.',
        'dog': 'The scruffy dog, for a pie, said: “Tall lad, green scarf, went down Crooked Alley. And I never said nothing.” Then he said woof.',
        'box': 'The cash box was under a bed at Crooked Alley House, lock forced, most of the money still in it.'},
    'scenes': [
        {'id': 'ask', 'place': 'sq-market', 'label': 'Ask round the stalls', 'title': 'Nobody saw anything', 'speaker': 'A porter',
         'text': '“Didn’t see.” “Wasn’t looking.” “Was looking, didn’t see.” A small dog the colour of an old doormat sits by the next stall, scratching. When you look at him, he stops, and looks at your pockets.',
         'gives': ['nobody']},
        {'id': 'dog', 'place': 'sq-market', 'label': 'Give the scruffy dog a pie', 'title': 'Woof', 'speaker': 'The scruffy dog',
         'requires': ['nobody'], 'needs': 'pie', 'without': 'The dog looks at your empty hands, and then at you, as one professional to another. Something hot from a shop might change his mind.',
         'text': 'The pie goes in two bites. Then, from about knee height, quite distinctly: “Tall lad, green scarf, went down Crooked Alley with it under his coat. And I never said nothing, right?” When you look down, the dog says “Woof”, as if reading it off a card.',
         'gives': ['dog']},
        {'id': 'box', 'place': 'alley', 'spot': 2, 'label': 'Look under the bed', 'title': 'Under the bed', 'speaker': '',
         'requires': ['dog'],
         'text': 'Under the bed, behind a broken chair: a cash box, the lock forced with something clumsy. Most of the money is still in it. A green scarf is caught on a nail above, like a signature.',
         'gives': ['box']},
    ],
    'file': report('A stallholder', 'Gaspode’s Price', '“Did you find it? Who saw?”', [
        {'id': 'full', 'label': 'A lad in a green scarf took it to Crooked Alley; here is your cash box', 'requires': ['dog', 'box'],
         'outcome': 'full', 'merit': 8, 'coins': 2, 'summary': 'The cash box found in Crooked Alley House on a tip.',
         'reply': '“Green scarf! I know him!” He counts the money, twice. “But who told you?” You find you would rather not say. Somewhere behind the stall, a small dog sniggers.'}]),
})

# 4. Mrs Cake (Reaper Man): a medium with a talent for answering questions before you ask them.
Q.append({'id': 'CW-SQ-04', 'title': 'Before You Ask', 'rank': 0, 'where': 'Elm Street and the Bucket',
    'starter': {'place': 'sq-elm-street', 'speaker': 'A worried woman', 'sheet': 'worried-mother', 'call': '“Officer, my husband’s gone missing. Two days now.”'},
    'giverLine': 'A worried woman: “Two days, officer. He lodges at Mrs Cake’s when we’ve had words, and Mrs Cake says he’s not there. Only she said it before I’d knocked.”',
    'brief': 'Find the missing husband. Ask Mrs Cake. Try to keep up.',
    'clues': {
        'cake': 'Mrs Cake answered every question before you asked it, and one you hadn’t thought of: he is at the Bucket, he is quite all right, and it is about the mother-in-law.',
        'bucket': 'The husband is at the Bucket, hiding from his mother-in-law, who has come to stay for a month.'},
    'scenes': [
        {'id': 'cake', 'place': 'in-mrscake', 'spot': 'talk', 'label': 'Ask Mrs Cake about her lodger', 'title': 'Mrs Cake', 'speaker': 'Mrs Cake',
         'text': '“No, he’s not here, yes, he was, two nights ago, the Bucket, no, he’s quite all right, it’s the mother-in-law, and two sugars, I’ve already put them in.” There is a cup of tea on the table, at your place, steaming. You hadn’t said a word. You are fairly sure you hadn’t decided to come in.',
         'gives': ['cake']},
        {'id': 'bucket', 'place': 'in-bucket', 'spot': 'talk', 'label': 'Ask after a man who’s been here two days', 'title': 'In the corner', 'speaker': 'The barman',
         'requires': ['cake'],
         'text': 'He is in the corner, behind a newspaper held upside down. “Is she still there?” he whispers. “Her mother? A month, she’s staying. A month!” He lowers the paper an inch. “Tell my wife I love her. Tell her mother I’ve joined the army.”',
         'gives': ['bucket']},
    ],
    'file': report('A worried woman', 'Before You Ask', '“Did you find him?”', [
        {'id': 'full', 'label': 'He’s at the Bucket, safe, hiding from your mother', 'requires': ['cake', 'bucket'],
         'outcome': 'full', 'merit': 8, 'coins': 0, 'summary': 'The missing husband found at the Bucket, hiding from his mother-in-law.',
         'reply': 'She folds her arms. “Hiding from my mother.” A long pause. “That’s fair, actually.” She goes off towards the Bucket with an expression that suggests the army might have been safer.'}]),
})

# ================================================================ LANCE-CONSTABLE
# 5. Swamp dragons (Guards! Guards!): bad diet, overexcitement, and a tendency to explode. Lady Sybil's sanctuary.
Q.append({'id': 'CW-SQ-05', 'title': 'The Excitable Dragon', 'rank': 1, 'where': 'Morphic Street and the Sunshine Sanctuary',
    'starter': {'place': 'sq-morphic', 'speaker': 'The sanctuary keeper', 'sheet': 'dragon-keeper', 'call': '“Officer! Don’t shout, don’t run, and don’t, whatever you do, excite it!”'},
    'giverLine': 'The sanctuary keeper: “One of ours got out of the first pen. Little chap, been off his food. He’s up the street somewhere eating whatever he can find, and if he finds the wrong thing, well. Bits of him will be found over a wide area. And bits of the street.”',
    'brief': 'Get the escaped swamp dragon home before he eats the wrong thing and goes off bang.',
    'clues': {
        'pen': 'The first pen at the Sanctuary is empty, the latch nosed open. Lady Sybil’s chart says he is on charcoal only: anything rich sets him off.',
        'charcoal': 'You have a bag of plain charcoal, the safe sort.',
        'home': 'The swamp dragon followed the charcoal home, hiccupping small green flames, and went to sleep in his pen.'},
    'scenes': [
        {'id': 'pen', 'place': 'in-sanctuary', 'spot': 1, 'label': 'Look at the empty pen', 'title': 'The first pen',
         'speaker': 'The sanctuary keeper',
         'text': 'Empty, the latch nosed open. A chart on the post in Lady Sybil’s firm hand: CHARCOAL ONLY. NO COKE. NO OIL. NO SULPHUR. ABSOLUTELY NO CURRY. “He gets excited,” says the keeper, “and when they get excited, they go off.” He makes a small, sad gesture that means bang.',
         'gives': ['pen']},
        {'id': 'street', 'place': 'sq-morphic', 'label': 'Coax him with the charcoal', 'title': 'Here, boy', 'speaker': '',
         'requires': ['pen'], 'needs': 'charcoal', 'spend': True,
         'without': 'He is under a cart, eyeing a lamp-oil can and hiccupping. You need something safe to tempt him with. The smithy sells charcoal.',
         'text': 'He is under a cart with his head in a lamp-oil can, which is the wrong thing. You crouch and rattle the bag of charcoal. His ears go up. He backs out, hiccups a small green flame that singes your eyebrows, and waddles after the bag all the way back to the Sanctuary, making a noise like a kettle that loves you.',
         'gives': ['charcoal', 'home']},
    ],
    'file': report('The sanctuary keeper', 'The Excitable Dragon', '“Is he… all in one piece?”', [
        {'id': 'full', 'label': 'He followed the charcoal home and he’s asleep in his pen', 'requires': ['home'],
         'outcome': 'full', 'merit': 9, 'coins': 1, 'summary': 'An escaped swamp dragon coaxed home with charcoal.',
         'reply': 'The keeper looks at your eyebrows, or what is left of them. “Lady Sybil will want to thank you herself. She’ll probably give you a dragon.” He sees your face. “That’s meant kindly. It’s the highest honour she knows.”'}]),
})

# 6. The Tanty, the city's prison, and the oldest trick in the world.
Q.append({'id': 'CW-SQ-06', 'title': 'A Heavy Loaf', 'rank': 1, 'where': 'the Tanty and the Corner Bakery',
    'starter': {'place': 'sq-lag-lane', 'speaker': 'The Tanty warder', 'sheet': 'tanty-warder', 'call': '“Here, Watch. Have a look at this and tell me I’m wrong.”'},
    'giverLine': 'The Tanty warder: “Prisoner in the second cell gets a loaf brought every Thursday by his sister. Lovely bread. Only the bars on his window are getting thinner, officer, and he’s not eating the crusts.”',
    'brief': 'Find out what is being baked into the loaves for the Tanty.',
    'clues': {
        'bars': 'The bars on the second cell are scored, fresh and bright. Crumbs on the sill.',
        'loaf': 'At the Corner Bakery a loaf ordered for the Tanty is far heavier than bread should be. Inside: an iron file.',
        'sister': 'The prisoner’s sister owned up: her brother is in for a debt, and she had heard the Tanty was cold.'},
    'scenes': [
        {'id': 'cell', 'place': 'in-tanty', 'spot': 3, 'label': 'Look at the second cell window', 'title': 'The second cell', 'speaker': 'The warder',
         'text': 'The bars are scored, bright and new, about a third of the way through. On the sill, a few crumbs of good white bread. The prisoner is lying on his bunk with his hands behind his head, looking innocent in the way only a guilty man can manage.',
         'gives': ['bars']},
        {'id': 'loaf', 'place': 'in-bakery', 'spot': 1, 'label': 'Weigh the loaf put by for the Tanty', 'title': 'Heavier than bread has any right to be', 'speaker': 'The baker',
         'requires': ['bars'],
         'text': 'It is on the shelf with a ticket on it: FOR THE TANTY, THURSDAY. You pick it up and nearly drop it. The baker looks at the ceiling. When you break it open, there is an iron file inside, baked in neatly, with a little note: EAT THE MIDDLE FIRST.',
         'choice': {'prompt': 'The baker swears he only bakes what he is paid to bake, and the sister is waiting outside.', 'options': [
             {'id': 'talk', 'label': 'Talk to the sister', 'gives': ['loaf', 'sister'],
              'text': 'She owns up at once. “He’s in for a debt, officer. Eleven dollars. And it’s cold in there.” You tell her the Tanty has blankets. She didn’t know. She cries a bit, which is worse than shouting.'},
             {'id': 'evidence', 'label': 'Keep the loaf as evidence', 'gives': ['loaf'],
              'text': 'You wrap the loaf in your handkerchief. It is evidence. It is also, you notice, very good bread.'}]}},
    ],
    'file': report('The Tanty warder', 'A Heavy Loaf', '“Well? Am I wrong?”', [
        {'id': 'full', 'label': 'His sister baked a file into the Thursday loaf; she didn’t know the Tanty had blankets', 'requires': ['loaf', 'sister'],
         'outcome': 'full', 'merit': 9, 'coins': 1, 'summary': 'A file baked into a prisoner’s loaf; the bars replaced.',
         'reply': 'The warder turns the file over in his fingers. “Blankets. She thought we didn’t have blankets.” He puts the file in his pocket. “I’ll see he gets an extra one. And I’ll have that window seen to before Thursday.”'},
        {'id': 'half', 'label': 'There was a file baked into his bread', 'requires': ['loaf'],
         'outcome': 'partial', 'merit': 5, 'coins': 0, 'summary': 'A file found in a loaf for the Tanty.',
         'reply': '“Oldest trick there is. Still works, mind.”'}]),
})

# 7. Golems (Feet of Clay): people of clay, who may buy themselves; a golem's word is written on his slate.
Q.append({'id': 'CW-SQ-07', 'title': 'Paid For', 'rank': 1, 'where': 'Hobson’s Livery Stable and the quay',
    'starter': {'place': 'sq-hobson', 'speaker': 'The stable lad', 'sheet': 'stable-hand', 'call': '“Officer! They’re saying the golem done it, and he never!”'},
    'giverLine': 'The stable lad: “A load of oats went missing off the cart, and the carter’s saying the golem took it. Golem never takes nothing. He writes everything down. But nobody listens to a golem, do they?”',
    'brief': 'Find out what happened to the load of oats, and whether the golem took it.',
    'clues': {
        'slate': 'The golem, Tumblestone, wrote it on his slate: he unloaded every sack at the quay and was given a chit for them. He has the chit. And a paper that says he belongs to himself.',
        'quay': 'At the quay the oats were loaded onto a barge, signed for by the carter, not the golem, and sold at the far end.',
        'chit': 'The quay chit is in the carter’s hand, not the golem’s.'},
    'scenes': [
        {'id': 'slate', 'place': 'in-hobson', 'spot': 0, 'label': 'Read what the golem has written on his slate', 'title': 'The tack room', 'speaker': 'Tumblestone',
         'text': 'He is waiting in the tack room, very still. When you come in he writes, slowly and neatly, and holds up the slate: ALL SACKS TO THE QUAY. I HAVE THE CHIT. He hands you a folded paper too. It is not the chit. It says he paid four hundred dollars for himself, in full, and belongs to himself. He wants you to read it first.',
         'gives': ['slate']},
        {'id': 'quay', 'place': 'quay', 'label': 'Ask about a load of oats', 'title': 'Signed for', 'speaker': 'The dock clerk',
         'requires': ['slate'],
         'text': '“Oats? Went on a barge upriver, this morning. Carter signed for ’em.” The clerk shows you the book. The name is the carter’s, in the carter’s hand. “The golem just carried. Golems don’t sign for barges. Who’d let ’em?”',
         'gives': ['quay', 'chit']},
    ],
    'file': report('The stable lad', 'Paid For', '“Did the golem do it?”', [
        {'id': 'full', 'label': 'The carter sold the oats upriver and blamed the golem', 'requires': ['slate', 'chit'],
         'outcome': 'full', 'merit': 10, 'coins': 1, 'summary': 'A carter who sold his own load blamed a golem; the golem cleared.',
         'reply': 'The lad punches the air. Behind him, the golem writes on his slate and holds it up for you: THANK YOU. Then, after a moment, under it, smaller: NOBODY HAS ASKED ME BEFORE.'}]),
})

# 8. Dwarf bread: hard enough to be a weapon, and honoured as one (the Dwarf Bread Museum, Whirligig Alley).
Q.append({'id': 'CW-SQ-08', 'title': 'The Missing Exhibit', 'rank': 1, 'where': 'the Dwarf Bread Museum and the Mended Drum',
    'starter': {'place': 'sq-whirligig', 'speaker': 'The museum keeper', 'sheet': 'museum-keeper', 'call': '“Officer! Theft! A national treasure! Well, a loaf.”'},
    'giverLine': 'The museum keeper: “A battle crumpet, officer. Four hundred years old and not a crumb out of place. Gone off its plinth. If anybody tries to eat it they’ll lose their teeth, and if anybody throws it, they’ll lose a great deal more.”',
    'brief': 'Find the stolen battle crumpet before somebody uses it.',
    'clues': {
        'plinth': 'The plinth is empty. A label reads: DO NOT TOUCH. DO NOT DROP. DO NOT ATTEMPT TO EAT. Somebody has, at least, not eaten it.',
        'drum': 'At the Mended Drum last night a man won a fight with a single throw of “a rock with a crust on”. The barman kept it behind the bar.',
        'crumpet': 'You have the battle crumpet back, undamaged. The table it hit was not so lucky.'},
    'scenes': [
        {'id': 'plinth', 'place': 'in-museum', 'spot': 2, 'label': 'Look at the empty plinth', 'title': 'The plinth', 'speaker': 'The keeper',
         'text': 'An empty plinth, a velvet cushion with a round dent in it, and a label: DO NOT TOUCH. DO NOT DROP. DO NOT ATTEMPT TO EAT. Under the cushion, a ticket for a free pint at the Mended Drum, dropped by somebody in a hurry.',
         'gives': ['plinth']},
        {'id': 'drum', 'place': 'drum', 'spot': 0, 'label': 'Ask about last night’s fight', 'title': 'Behind the bar', 'speaker': 'The barman',
         'requires': ['plinth'],
         'text': '“One throw,” says the barman, with respect. “Bloke stood on a chair and threw it, and the other bloke went down like a sack, and the table went in half, and the thing just bounced.” He reaches under the bar and lifts it out with both hands. Not a crumb out of place.',
         'gives': ['drum', 'crumpet']},
    ],
    'file': report('The museum keeper', 'The Missing Exhibit', '“Is it… whole?”', [
        {'id': 'full', 'label': 'It was thrown in a fight at the Drum. Not a crumb out of place', 'requires': ['crumpet'],
         'outcome': 'full', 'merit': 9, 'coins': 1, 'summary': 'A stolen battle crumpet recovered from the Mended Drum, intact.',
         'reply': 'The keeper turns it over, looking for damage, and finds none. His eyes are wet. “Four hundred years,” he says. “And it can still knock a man down.” He puts it back on its cushion. “They don’t bake them like this any more. They’re not allowed to.”'}]),
})

# ================================================================ CONSTABLE
# 9. After Thud!: Koom Valley is old history and old grudges. Settle it with what happened, not with who they are.
Q.append({'id': 'CW-SQ-09', 'title': 'An Old Grudge', 'rank': 2, 'where': 'the Troll’s Head and Treacle Mine Road',
    'starter': {'place': 'sq-trolls-head', 'speaker': 'The barman of the Troll’s Head', 'sheet': 'trolls-head-barman', 'call': '“Copper. You want to see this before somebody else does.”'},
    'giverLine': 'The barman of the Troll’s Head: “Somebody carve a dwarf word in my table. Bad word. Now my regulars want to go down Treacle Mine Road and talk to dwarfs. Not with talking. You find out who, before they do.”',
    'brief': 'Find out who carved the rune at the Troll’s Head, before the trolls go looking for a dwarf to blame.',
    'clues': {
        'rune': 'The rune carved into the mended table at the Troll’s Head is an old dwarfish insult, freshly cut with a narrow blade.',
        'wrong': 'The dwarf ironmonger says the rune is cut backwards, the way it looks in a book, not the way a dwarf’s hand would cut it. No dwarf did this.',
        'stirrer': 'A human was buying drinks in dwarf bars and troll bars both, and betting on how soon there would be a fight.',
        'collared': 'You collared the man who carved the rune: a bookmaker who wanted a riot to bet on.'},
    'scenes': [
        {'id': 'table', 'place': 'in-trolls-head', 'spot': 2, 'label': 'Look at the carving on the table', 'title': 'The mended table', 'speaker': 'The barman',
         'text': 'Cut into the table, fresh and pale: a dwarfish rune, and not a friendly one. The barman will not say what it means. A troll at the next table says it for him, loudly, and the room goes quiet in the way rooms do just before furniture starts moving.',
         'gives': ['rune']},
        {'id': 'ironmonger', 'place': 'in-ironmonger', 'spot': 'talk', 'label': 'Show the ironmonger a sketch of the rune', 'title': 'Cut backwards', 'speaker': 'The ironmonger',
         'requires': ['rune'],
         'text': 'The ironmonger looks at your sketch for a long time, then laughs, which you were not expecting. “That’s cut backwards, constable. Right to left, the way it looks in a book. A dwarf’s hand doesn’t go that way, not even a dwarf who means it.” The sketch comes back across the counter. “Somebody wants trolls to think a dwarf did this. Ask who’s been buying the drinks.”',
         'gives': ['wrong']},
        {'id': 'drinks', 'place': 'drum', 'spot': 'talk', 'label': 'Ask who’s been buying rounds for trolls and dwarfs', 'title': 'Generous', 'speaker': 'The barman',
         'requires': ['wrong'],
         'text': '“Funny you should ask. Bloke in a checked waistcoat. Buys a round for the dwarfs in here, then a round for the trolls up the road, every night this week. Takes bets, too. Asked me what odds I’d give on a fight by Friday.” He polishes a glass. “He’s outside the Troll’s Head now, I shouldn’t wonder.”',
         'gives': ['stirrer']},
    ],
    'file': report('The barman of the Troll’s Head', 'An Old Grudge', '“So. Which dwarf?”', [
        {'id': 'full', 'label': 'No dwarf. A bookmaker cut it, to start a fight he could bet on. He’s collared', 'requires': ['wrong', 'stirrer', 'collared'],
         'outcome': 'full', 'merit': 12, 'coins': 2, 'summary': 'A rune carved to start a troll–dwarf fight; the bookmaker behind it arrested.',
         'reply': 'The barman looks at the table for a long time. “A human,” he says. “For money.” He puts the word round his regulars, and you hear the room let out its breath. Somebody sends a round down to the dwarfs on Treacle Mine Road. Nobody bets on anything.'},
        {'id': 'half', 'label': 'No dwarf cut it: it’s cut backwards, from a book', 'requires': ['wrong'],
         'outcome': 'partial', 'merit': 5, 'coins': 0, 'summary': 'The rune shown not to be a dwarf’s work.',
         'reply': '“Backwards.” He thinks about that. “Then who?” You don’t know yet. Neither does he. That is the trouble.'}]),
})

# 10. The Librarian of Unseen University: an orangutan, a librarian, and never, ever to be called the M-word.
Q.append({'id': 'CW-SQ-10', 'title': 'Overdue', 'rank': 2, 'where': 'Unseen University and the Lantern & Quill',
    'starter': {'place': 'sq-sator', 'speaker': 'A student wizard', 'sheet': 'student-wizard', 'call': '“Excuse me! Officer! Are you any good with… with librarians?”'},
    'giverLine': 'A student wizard: “A book’s gone from the Library. A rare one. The Librarian is very upset, and when the Librarian is upset, things get… pulled off. Could you help? Please? He likes the Watch. Mostly.”',
    'brief': 'Find the book missing from the University Library and return it. Be polite to the Librarian.',
    'clues': {
        'ook': 'The Librarian showed you, by mime, the shape of the missing book: big, chained, with a brass clasp.',
        'shop': 'The missing book is on sale at the Lantern & Quill, sold to the bookseller by a student who needed the money.',
        'returned': 'You returned the book to the Library.'},
    'scenes': [
        {'id': 'librarian', 'place': 'in-uu', 'spot': 'talk', 'label': 'Ask for the Librarian', 'title': 'The Librarian', 'speaker': 'The bledlow',
         'text': 'The bledlow fetches him. He arrives on his knuckles, a large and dignified orangutan, and looks at you over the top of nothing at all. You explain. He listens, then shows you the book by mime: big, very big, a chain, a clasp. “Ook,” he says, firmly, which you take to mean that is all.',
         'choice': {'prompt': 'He waits, politely, for you to say something.', 'options': [
             {'id': 'polite', 'label': '“I’ll find it, sir.”', 'gives': ['ook'],
              'text': 'He looks at you a moment longer, then nods once and pats your helmet, gently, with a hand that could fold a door. You have been approved of.'},
             {'id': 'mword', 'label': '“Right you are, Mister Monkey.”', 'gives': ['ook'],
              'text': 'The next thing you know you are sitting in the fountain in Sator Square, and your helmet is on the University roof. The bledlow, leaning over the wall, says you can still look for the book. From out here.'}]}},
        {'id': 'shop', 'place': 'books', 'spot': 2, 'label': 'Ask about a big chained book', 'title': 'The desk', 'speaker': 'The bookseller',
         'requires': ['ook'],
         'text': '“That? A student brought it in yesterday. Said it was his grandfather’s.” The chain is still on it, cut. The University crest is on the clasp. The bookseller goes slowly pale. “It’s… it’s not his grandfather’s, is it. Oh gods. Take it. Take it now. Tell Him I didn’t know.”',
         'gives': ['shop', 'returned']},
    ],
    'file': report('A student wizard', 'Overdue', '“Did you find it? Is he still upset?”', [
        {'id': 'full', 'label': 'A student sold it to the Lantern & Quill. It’s back in the Library', 'requires': ['shop', 'returned'],
         'outcome': 'full', 'merit': 9, 'coins': 1, 'summary': 'A rare book stolen from the University Library recovered from a bookshop.',
         'reply': 'The student goes very quiet. “A student,” he says. “Which student?” You tell him. He looks relieved it wasn’t him, then worried it might be someone he lent money to. From somewhere inside the Library comes a long, satisfied “Ook”.'}]),
})

# 11. The Assassins' Guild keeps every contract on its books. A note without a contract is not the Guild's.
Q.append({'id': 'CW-SQ-11', 'title': 'No Such Contract', 'rank': 2, 'where': 'the Assassins’ Guild',
    'starter': {'place': 'sq-assassins', 'speaker': 'Mr Thimble, merchant', 'sheet': 'nobleman', 'call': '“Officer! I have been… I believe I have been put down. By the Guild.”'},
    'giverLine': 'Mr Thimble, merchant: “A note under my door. My name has been put down, it says, and for fifty dollars to the bearer it will be taken off again. I am not an important man, officer. Who would pay to have me inhumed?”',
    'brief': 'Find out whether there is really a contract on Mr Thimble, and who wrote the note.',
    'clues': {
        'note': 'The note: “Your name has been put down. A fee of fifty dollars to the bearer will see it taken off. A FRIEND.” No Guild crest. The paper is better than the job deserves: thick, smooth, and it doesn’t curl in the damp.',
        'ledger': 'The Assassins’ Guild client book has no contract on Mr Thimble. Lord Downey says the Guild does not send notes, does not take fees from the client, and does not sign itself A FRIEND.',
        'collared': 'You collared the man who came to collect the fifty dollars at Mr Thimble’s door.'},
    'scenes': [
        {'id': 'note', 'place': 'sq-assassins', 'label': 'Read the note', 'title': 'A FRIEND', 'speaker': 'Mr Thimble, merchant',
         'text': 'Cream paper, good ink, a careful hand: “Your name has been put down. A fee of fifty dollars to the bearer will see it taken off. A FRIEND.” No crest, no seal. The paper is better than the job deserves: thick, smooth, and it doesn’t curl in the damp.',
         'gives': ['note']},
        {'id': 'ledger', 'place': 'assassins', 'spot': 1, 'label': 'Ask to see the client book', 'title': 'Every contract, every fee', 'speaker': 'Lord Downey',
         'requires': ['note'],
         'text': 'Lord Downey runs one long finger down the page, then turns the book so you can see. No Thimble. “The Guild does not send notes, constable. The Guild does not take money from the client. And the Guild,” he says, holding the note at arm’s length, “has never in its history signed itself A FRIEND.” He hands it back. “Do let us know who did. We take an interest in our reputation.”',
         'gives': ['ledger']},
    ],
    'file': report('Mr Thimble, merchant', 'No Such Contract', '“Am I going to be… inhumed?”', [
        {'id': 'full', 'label': 'There’s no contract. It was extortion, and the collector is collared', 'requires': ['ledger', 'collared'],
         'outcome': 'full', 'merit': 11, 'coins': 2, 'summary': 'A false assassination note exposed; the collector arrested.',
         'reply': 'Mr Thimble sits down on his own step, quite suddenly. “Not even worth killing,” he says, and then, after some thought, “which is wonderful.” He presses two dollars on you and goes in to tell his wife he is not, after all, important.'},
        {'id': 'half', 'label': 'There’s no contract with the Guild. The note is a fake', 'requires': ['ledger'],
         'outcome': 'partial', 'merit': 5, 'coins': 0, 'summary': 'A false assassination note exposed.',
         'reply': '“A fake.” He breathes out. “But someone is still coming for fifty dollars.” He is right. They are.'}]),
})

# 12. The Uberwald League of Temperance: vampires who have sworn off blood and wear the black ribbon. Some keep
# going on something else instead (Maladicta's coffee, Monstrous Regiment). Take that away and they get… twitchy.
Q.append({'id': 'CW-SQ-12', 'title': 'Black Ribbon', 'rank': 2, 'where': 'Biers and Pseudopolis Yard',
    'starter': {'place': 'sq-biers', 'speaker': 'Igor', 'sheet': 'igor', 'call': '“Conthtable! A moment, if you pleathe. It’th rather urgent.”'},
    'giverLine': 'Igor: “Thomebody hath taken the gentleman’th coffee, thir. Hith thpecial Uberwald roatht. He ith a Black Ribboner, eleven yearth on the wagon, and the coffee ith what keepth him there. Without it he ith… getting ideath. Could you find it before he doeth thomething he’ll be thorry for?”',
    'brief': 'Find the Black Ribboner’s stolen coffee before he stops being able to think about anything else.',
    'clues': {
        'ribbon': 'At Biers a thin vampire with a black ribbon is sitting very still, gripping the bar. Eleven years without blood. He keeps looking at people’s necks, and then very hard at the ceiling.',
        'sack': 'The coffee house on Pseudopolis Yard bought a sack of Uberwald roast this morning, cheap, from a pot-boy who said it was “going spare”.',
        'beans': 'You brought the Uberwald roast back to Biers. The vampire had three cups and is himself again.'},
    'scenes': [
        {'id': 'bar', 'place': 'in-biers', 'spot': 1, 'label': 'Look at the vampire at the bar', 'title': 'The black ribbon', 'speaker': 'Igor',
         'text': 'Everyone at the bar wears a little black ribbon, and nobody is drinking anything red. One of them, thin and polite, is gripping the bar with both hands. His knuckles are whiter than the rest of him, which is saying something. He looks at your neck, catches himself, and stares very hard at the ceiling. “Forgive me, constable,” he says. “It has been a long morning.”',
         'gives': ['ribbon']},
        {'id': 'coffee', 'place': 'in-yard-coffee', 'spot': 2, 'label': 'Ask about the strong coffee', 'title': 'The urn', 'speaker': 'The waiter',
         'requires': ['ribbon'],
         'text': '“That? Uberwald roast. Got a whole sack this morning, cheap, off a pot-boy who said it was going spare.” He sniffs the urn proudly. “Strongest coffee in the city. Two customers have taken their own pulse.” When you explain where it came from, he goes rather pale and fetches the sack himself.',
         'gives': ['sack', 'beans']},
    ],
    'file': report('Igor', 'Black Ribbon', '“Did you find it, thir?”', [
        {'id': 'full', 'label': 'The pot-boy sold it to the coffee house. Here it is', 'requires': ['ribbon', 'beans'],
         'outcome': 'full', 'merit': 10, 'coins': 1, 'summary': 'A Black Ribboner’s coffee recovered before anything regrettable happened.',
         'reply': 'Three cups later the vampire lets go of the bar, adjusts his ribbon and thanks you with tremendous dignity. “One does not like to think,” he says, “what one might have done.” Igor sees you out. “Thank you, thir. The pot-boy will be thpoken to. By me. Thoftly.”'}]),
})

# ================================================================ CORPORAL
# 13. Mark's idea (15 Dec): Ralph's tip says his nose never misses a treat. Drop one, he gets up, and his bed holds a clue.
Q.append({'id': 'CW-SQ-13', 'title': 'Ralph’s Nose', 'rank': 3, 'after': ['CW-ST-03'], 'where': 'the pet shop and Mr Ledgsay’s',
    'starter': {'place': 'sq-polestaff', 'speaker': 'The pet seller', 'sheet': 'p3_human_02', 'call': '“Corporal! Funny thing. You’ll want to hear this.”'},
    'giverLine': 'The pet seller: “Mr Ledgsay’s old dog, Ralph. Twenty years he’s bought that dog the same biscuits every Friday. This Friday, none. Said Ralph’s off his food and won’t get out of his bed. That dog’s never been off his food in his life, Corporal. Something’s in that bed he’s guarding.”',
    'brief': 'Get Ralph out of his bed at Mr Ledgsay’s and see what he is lying on. His nose never misses a treat.',
    'clues': {
        'biscuit': 'You bought Ralph’s usual biscuits at the pet shop on Polestaff Lane.',
        'bed': 'Under Ralph’s blanket at Mr Ledgsay’s: a bundle of toll tickets, unused, tied with string, every seal sharp and new. Ralph was lying on them because they smell of the man who brings his biscuits on a Friday.'},
    'scenes': [
        {'id': 'seller', 'place': 'in-petshop', 'spot': 'talk', 'label': 'Ask for Ralph’s usual', 'title': 'Ralph’s usual', 'speaker': 'The pet seller',
         'text': '“The beef ones. Always the beef ones.” He shows you the jar. “A penny each, and you won’t need more than one. That dog would get up off his deathbed for a beef biscuit.” Buy one from his counter.',
         'gives': ['biscuit']},
        {'id': 'ralph', 'place': 'in-stationer', 'spot': 5, 'label': 'Drop a biscuit for Ralph', 'title': 'Ralph', 'speaker': '',
         'requires': ['biscuit'], 'needs': 'biscuit', 'spend': True, 'ralph': True,
         'without': 'Ralph opens one eye. There is nothing in your hand that interests him. The pet shop on Polestaff Lane sells his biscuits.',
         'text': 'Mr Ledgsay is in the back. You drop the biscuit on the floor by the counter. Nothing happens. Then one grey ear lifts, and the nose wakes up before the rest of him. Ralph gets up, stretches every inch, trots over with great dignity and eats it. While he is busy, you lift his blanket. Underneath: a bundle of toll tickets, unused, tied with string, every seal sharp and new.',
         'gives': ['bed']},
    ],
    'file': report('Sergeant Colon', 'Ralph’s Nose', '“What’s the dog got to do with anything?”', [
        {'id': 'full', 'label': 'Unused toll tickets, sharp seals, hidden in Mr Ledgsay’s dog’s bed', 'requires': ['bed'],
         'outcome': 'full', 'merit': 10, 'coins': 0, 'summary': 'Unused toll tickets found under the stationer’s dog.',
         'reply': 'Colon looks at the bundle for a long time without touching it. “In the dog’s bed.” He lowers his voice. “Mister Vimes says let him run, Corporal. Let him think he’s clever. Put that in your notebook, and put it somewhere safe, and say nothing to nobody.” He pauses. “Good dog, was he?” Very good dog.'}]),
})
Q[-1]['file']['place'] = 'colon'

# 14. The Beggars' Guild (Queen Molly; Foul Ole Ron, a Walking Along Shouting At People Man): pitches are kept by street.
Q.append({'id': 'CW-SQ-14', 'title': 'The Wrong Pitch', 'rank': 3, 'where': 'the Beggars’ Guild and Scoone Avenue',
    'starter': {'place': 'sq-beggars', 'speaker': 'Foul Ole Ron', 'sheet': 'foul-ole-ron', 'call': 'Foul Ole Ron is shouting at you. This is not unusual. But he is shouting your name.'},
    'giverLine': 'Foul Ole Ron: “Millennium hand and shrimp! Buggrit! Said I was begging on Scoone Avenue! Never been! Never! Bugger the posh!” Gaspode, sitting beside him, translates without moving his lips: “He says he’s been blamed for begging on a rich street, and he’s been fined by the Guild, and it wasn’t him. Pie later.”',
    'brief': 'Find out who has been begging on Scoone Avenue in Foul Ole Ron’s name.',
    'clues': {
        'book': 'Queen Molly’s pitch book has Scoone Avenue down as vacant: no Guild beggar is allowed there.',
        'fake': 'The man begging on Scoone Avenue wears new boots and clean rags, takes in more than the whole Guild, and gives his name as Ron.',
        'collared': 'You collared the fake beggar on Scoone Avenue, new boots and all.'},
    'scenes': [
        {'id': 'book', 'place': 'beggars', 'spot': 1, 'label': 'Ask to see the pitch book', 'title': 'Every pitch in the city', 'speaker': 'Queen Molly',
         'text': 'Every pitch in the city, by street, in a hand you could cut cheese with. Queen Molly turns to Scoone Avenue with one finger: VACANT, underlined twice. “Nobody begs there. The rich don’t give. They call the Watch.” She narrows her eyes. “So who’s been taking from it, and using our Ron’s name?”',
         'gives': ['book']},
        {'id': 'avenue', 'place': 'sq-beggars', 'label': 'Ask the Guild runners about Scoone Avenue', 'title': 'New boots', 'speaker': 'A Guild runner',
         'requires': ['book'],
         'text': '“Bloke on Scoone Avenue every afternoon. Clean rags, new boots, says his name’s Ron. Takes more in a day than Ron does in a year, ’cos he says please.” The runner spits. “Not a Guild man. Not a beggar at all. He goes home in a cab.”',
         'gives': ['fake']},
    ],
    'file': report('Foul Ole Ron', 'The Wrong Pitch', '“Buggrit?”', [
        {'id': 'full', 'label': 'A fake beggar in new boots was using your name. He’s collared and your fine is off', 'requires': ['book', 'fake', 'collared'],
         'outcome': 'full', 'merit': 11, 'coins': 1, 'summary': 'A fake beggar using Foul Ole Ron’s name arrested on Scoone Avenue.',
         'reply': 'Ron looks at you, and says something long and complicated about shrimp. Gaspode says: “He says thank you, and the Guild’s took his fine off, and you’re all right for a copper.” He pauses. “I added the last bit. He was thinking it.”'},
        {'id': 'half', 'label': 'It wasn’t Ron: Scoone Avenue is no Guild pitch, and a man in new boots is using his name', 'requires': ['book', 'fake'],
         'outcome': 'partial', 'merit': 5, 'coins': 0, 'summary': 'A fake beggar found using Foul Ole Ron’s name.',
         'reply': '“Buggrit,” says Ron, which Gaspode says means “and is he still out there?” He is.'}]),
})

# 15. Night Watch: the graves behind the Temple of Small Gods, and the lilac. Kept quiet and respectful.
Q.append({'id': 'CW-SQ-15', 'title': 'Lilac', 'rank': 3, 'where': 'the Temple of Small Gods and Salis Street',
    'starter': {'place': 'sq-temple', 'speaker': 'An old woman tending the graves', 'sheet': 'townswoman', 'call': 'An old woman by the graveyard wall catches your eye, and nods you over.'},
    'giverLine': 'An old woman tending the graves: “The old graves at the back, Corporal. Seven of them. Somebody puts lilac on them, always has, out of season or not. And somebody’s been taking it. Every morning, gone. It’s not right. Not those graves.”',
    'brief': 'Find out who has been taking the lilac from the old graves behind the Temple of Small Gods, and put it back.',
    'clues': {
        'jars': 'The jars on the seven old graves are empty, the water still in them. Taken early, carefully, by somebody small.',
        'florist': 'The Salis Street florist bought lilac this morning from a flower girl, out of season, and sold it again at a price that is also out of season.',
        'girl': 'The flower girl has been taking lilac off the graves to sell, because it is the only lilac in the city in winter. She did not know whose graves they were.',
        'replaced': 'You put fresh lilac back on the seven graves.'},
    'scenes': [
        {'id': 'jars', 'place': 'sq-temple', 'label': 'Look at the old graves', 'title': 'Seven graves', 'speaker': '',
         'text': 'Seven old stones at the back, plain, the names worn soft. A jar on each, with water in it and nothing else. Small footprints in the frost between them, going carefully, so as not to step on anyone.',
         'gives': ['jars']},
        {'id': 'florist', 'place': 'in-florist', 'spot': 3, 'label': 'Ask about the lilac', 'title': 'Out of season', 'speaker': 'The florist',
         'requires': ['jars'],
         'text': '“Lilac, out of season, at a price that is also out of season,” says the florist, not quite meeting your eye. “A girl brings it in every morning. I don’t ask where. Nobody else has lilac in winter.” There is a bunch left on the counter, for sale.',
         'gives': ['florist']},
        {'id': 'replace', 'place': 'sq-temple', 'label': 'Put lilac back on the seven graves', 'title': 'Lilac', 'speaker': '',
         'requires': ['jars'], 'needs': 'lilac', 'spend': True,
         'without': 'The jars are empty. The florist on Salis Street has lilac.',
         'text': 'You put a sprig in each jar, one, two, all seven. It takes longer than it should. When you straighten up, a small girl with a flower basket is watching you from the gate, and does not run.',
         'gives': ['replaced']},
        {'id': 'girl', 'place': 'sq-temple', 'label': 'Talk to the girl at the gate', 'title': 'The flower girl', 'speaker': 'A flower girl',
         'requires': ['replaced', 'florist'],
         'text': '“I didn’t know they was anybody’s,” she says. “They’re just old. Nobody comes.” You tell her who comes, every year, and why. She listens with her whole face. Then she takes the last sprig out of her own basket and puts it in the eighth jar, the one at the end that you hadn’t noticed was there.',
         'gives': ['girl']},
    ],
    'file': report('An old woman tending the graves', 'Lilac', '“Well?”', [
        {'id': 'full', 'label': 'A flower girl took it to sell; she didn’t know. The lilac is back, and she put some there herself', 'requires': ['replaced', 'girl'],
         'outcome': 'full', 'merit': 10, 'coins': 0, 'summary': 'Lilac taken from the old graves at the Temple of Small Gods; put back.',
         'reply': 'The old woman looks at the seven jars, and the eighth, for a long time. “They’d have liked that,” she says. “Some of them would have arrested her, mind. But they’d have liked it.” She pats your arm and goes. Truth, Justice, Freedom, Reasonably Priced Love, and a Hard-boiled Egg, somebody has scratched on the wall, years ago, and nobody has ever cleaned it off.'},
        {'id': 'half', 'label': 'The lilac’s back on the graves', 'requires': ['replaced'],
         'outcome': 'partial', 'merit': 5, 'coins': 0, 'summary': 'Lilac put back on the old graves.',
         'reply': '“And tomorrow?” she says. You don’t know who takes it. Not yet.'}]),
})

# 16. Going Postal: the clacks overhead keeps a dead man's name moving. "A man is not dead while his name is still spoken."
Q.append({'id': 'CW-SQ-16', 'title': 'In the Overhead', 'rank': 3, 'where': 'the Clacks Tower',
    'starter': {'place': 'sq-clacks', 'speaker': 'An old tower-man', 'sheet': 'clacks-towerman', 'call': '“Corporal. Got a minute? It’s not a crime. It ought to be.”'},
    'giverLine': 'An old tower-man: “There’s a name in the overhead, Corporal. Always has been. Goes up and down the line, never stops, nobody pays for it. Now there’s a new manager says it’s wasted shutter-time and it’s to come off. He took it off last night. You can’t do that. You can’t.”',
    'brief': 'Find out who took the name out of the clacks overhead, and get it put back.',
    'clues': {
        'codebook': 'In the tower’s code book, the overhead line “GNU John Dearheart” has a pencil line through it and a manager’s initials beside it. Below it, untouched: “GNU Terry Pratchett”.',
        'operator': 'The operator says the GNU code means: send the message on, don’t log it, turn it round at the end of the line. A man is not dead while his name is still spoken.',
        'back': 'The manager agreed, after a conversation with you and twelve tower-men, to put the name back in the overhead.'},
    'scenes': [
        {'id': 'codebook', 'place': 'in-clacks', 'spot': 3, 'label': 'Look at the overhead codes', 'title': 'The code book', 'speaker': '',
         'text': 'Rows of codes, the overhead, the messages that keep the line itself running. You work your way down them, shutter by shutter. Halfway down: GNU John Dearheart. A neat pencil line through it, and beside it, initials, and “wasted shutter-time”, underlined. One line further on, in older ink that nobody has dared to touch: GNU Terry Pratchett.',
         'gives': ['codebook']},
        {'id': 'operator', 'place': 'in-clacks', 'spot': 'talk', 'label': 'Ask the operator what GNU means', 'title': 'GNU', 'speaker': 'The operator',
         'requires': ['codebook'],
         'text': '“G, send it on. N, don’t log it. U, turn it round at the end of the line.” He doesn’t look up from the levers. “John Dearheart built half this line and died on it. So his name goes up and down for ever. A man’s not dead while his name is still spoken.” He pulls a lever. “The other one? Been in the overhead longer than any of us. Nobody knows who put it there. Somebody who made a lot of people very happy, the old hands say, and that’s enough.” Another lever. “That manager’s never climbed a tower in his life.”',
         'gives': ['operator']},
        {'id': 'manager', 'place': 'in-clacks', 'spot': 1, 'label': 'Have a word with the manager at the lever bank', 'title': 'Wasted shutter-time', 'speaker': 'The manager',
         'requires': ['operator'],
         'text': 'He is young and smooth and has a ledger, and he explains about efficiency for some time. Then he looks out of the window. Twelve tower-men are standing at the foot of the tower, not working, looking up. He looks at you, and at them, and at the ledger. He rubs out the pencil line.',
         'gives': ['back']},
    ],
    'file': report('An old tower-man', 'In the Overhead', '“Well? Is he back?”', [
        {'id': 'full', 'label': 'The manager took it out to save shutter-time. It’s back in the overhead', 'requires': ['codebook', 'back'],
         'outcome': 'full', 'merit': 10, 'coins': 0, 'summary': 'A name restored to the clacks overhead.',
         'reply': 'The old man looks up at the tower. The shutters are clattering, the way they always do, and somewhere in all that, going up the line and coming back, there is a name. “Thank you, Corporal,” he says. He doesn’t say anything else. He doesn’t need to.'}]),
})

# ---- Endings on the street: a fight or a chase, from the finale code the story cases use.
FINALES = {
    'CW-SQ-09': {'kind': 'meet', 'needs': ['stirrer'], 'place': 'sq-trolls-head', 'who': 'p3_human_01', 'far': 5,
        'name': 'The man in the checked waistcoat', 'gives_caught': ['collared'], 'stamp': 'NICKED', 'height': 56,
        'task': 'A man in a checked waistcoat is outside the Troll’s Head, taking bets. Have a word.',
        'see': 'He sees the uniform, and the look on your face, and the sketch of the rune in your hand. He has a narrow knife in his waistcoat pocket and he goes for it.',
        'caught': 'The knife has wood shavings on the blade. Fresh ones. “It was a joke,” he says. “A bit of fun. Odds of eleven to two on a riot by Friday.” Nobody is laughing, least of all the troll who has come out to listen.',
        'lost': 'He is off into the Shades, faster than a man that shape should manage. But he dropped his betting book, and every page is trolls against dwarfs.',
        'fight': {'kind': 'thief', 'name': 'The bookmaker', 'sheet': 'drunk-brawler',
            'intro': 'He comes at you with the little knife, the one with the wood shavings on it.',
            'won': ['Collared', 'He sits down hard in the gutter. The knife goes in your pocket, shavings and all.'],
            'lost': ['He ran for it', 'He is away into the Shades with his book of odds.']}},
    'CW-SQ-11': {'kind': 'meet', 'needs': ['ledger'], 'place': 'sq-assassins', 'who': 'tight-coat-man', 'far': 5,
        'name': 'The bearer', 'gives_caught': ['collared'], 'stamp': 'NICKED', 'height': 56,
        'task': 'Somebody has come to Mr Thimble’s door for fifty dollars. Be there.',
        'see': 'A man in a borrowed black coat knocks on Mr Thimble’s door and holds out his hand. He turns, and sees you, and the coat was clearly not made for running.',
        'caught': '“It’s a living,” he says. “Nobody checks with the Guild. Nobody dares.” You did.',
        'lost': 'He is off up the street in a black coat that is far too long for him, and trips over it twice. He gets away, but not with the fifty dollars.',
        'fight': {'kind': 'thief', 'name': 'The bearer', 'sheet': 'opening-collector',
            'intro': 'He decides he is an assassin after all, briefly.',
            'won': ['Collared', 'The black coat comes off in your hand, and he comes with it.'],
            'lost': ['Gone', 'He is off up the street with his coat flapping.']}},
    'CW-SQ-14': {'needs': ['fake'], 'place': 'sq-beggars', 'who': 'street-beggar', 'art': 'fake-beggar', 'length': 18, 'height': 56,
        'name': 'The man in new boots', 'gives_caught': ['collared'], 'stamp': 'NICKED',
        'see': 'Coming back from Scoone Avenue with a heavy cup: clean rags, new boots. He sees the stripes and he is off, and the new boots are very good for running.',
        'caught': 'His cup is heavier than a month of Ron’s. His name, it turns out, is not Ron. It is Mr Pettigrew, and he has a house.',
        'lost': 'The new boots carry him clear. But he dropped the cup, and a card with his real address on it.',
        'fight': {'kind': 'thief', 'name': 'The man in new boots', 'sheet': 'cutpurse',
            'intro': 'Cornered, he puts up his fists, which are very clean.',
            'won': ['Collared', 'He sits down on the cobbles in his clean rags, which are clean no longer.'],
            'lost': ['Away', 'He is off in his very good boots.']}},
}

# Speakers on the street who should be standing there when you come to them (their figure).
SPEAKERS = {'A porter': 'produce-vendor', 'The scruffy dog': 'gaspode', 'A Guild runner': 'urchin', 'A flower girl': 'flower-girl'}

# Evidence to look at closely after a scene (art #520 E): quest, scene -> picture.
SHOW = {('CW-SQ-02', 'register'): 'thieves-register', ('CW-SQ-06', 'loaf'): 'loaf-file',
        ('CW-SQ-07', 'slate'): 'golem-receipt', ('CW-SQ-09', 'table'): 'rune-bar',
        ('CW-SQ-11', 'note'): 'no-contract-note', ('CW-SQ-11', 'ledger'): 'assassins-ledger',
        ('CW-SQ-13', 'ralph'): 'toll-bundle', ('CW-SQ-14', 'book'): 'pitch-book',
        ('CW-SQ-15', 'jars'): 'lilac-grave', ('CW-SQ-16', 'codebook'): 'overhead-slip'}

for q in Q:
    q['side'] = True
    q.setdefault('file', {})
    q['file'].setdefault('place', q['starter']['place'])
    who = q['file']['officer'].split(',')[0]
    if who.split(' ')[0] in ('The', 'A', 'An'):
        who = who[0].lower() + who[1:]
    q['file'].setdefault('label', 'Report back to ' + who)
    for sc in q['scenes']:
        if sc.get('speaker') in SPEAKERS:
            sc['sheet'] = SPEAKERS[sc['speaker']]
        if (q['id'], sc['id']) in SHOW:
            sc['show'] = 'res://assets/evidence/%s.webp' % SHOW[(q['id'], sc['id'])]

ids = {q['id'] for q in Q}
data['cases'] = [c for c in data['cases'] if c['id'] not in ids] + Q
data['places'].update(PLACES)
for k in list(extras):
    if k.startswith('CW-SQ-') and k not in FINALES:
        del extras[k]
for k, f in FINALES.items():
    extras[k] = {'_case': {'finale': f}}
json.dump(data, open(P, 'w'), ensure_ascii=False, indent=1)
open(P, 'a').write('\n')
json.dump(extras, open(EX, 'w'), ensure_ascii=False, indent=1)
open(EX, 'a').write('\n')
print(len(Q), 'side quest(s):', ', '.join('%s (rank %d)' % (q['title'], q['rank']) for q in Q))
