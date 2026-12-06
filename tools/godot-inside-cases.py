#!/usr/bin/env python3
"""The 'inside' cases: city cases whose leads are followed into the named buildings.

Adds them (and the places they use) to godot/data/city-cases.json. A place with a "door" is inside
that building: the street marker leads to the door, and the lead is taken up in the room, at the
keeper ("spot": "talk") or at one of the things to look at ("spot": 0 for the first, and so on).
Original stories. Run again after tools/godot-landmarks.py, since the doors can move."""
import json
P = 'godot/data/city-cases.json'
data = json.load(open(P))
marks = {l['name']: l for l in json.load(open('godot/data/landmarks.json'))['landmarks']}


def inside(landmark, name, spot='talk'):
    l = marks[landmark]
    return {'name': name, 'at': [l['stand'][0], l['stand'][1], 'DOOR'], 'door': l['door'], 'spot': spot}


PLACES = {
    'in-pork': inside('pork-futures-warehouse', 'the Pork Futures Warehouse', 3),
    'in-counting': inside('bookkeepers-counting-house', 'the counting-house, Street of Bookkeepers'),
    'in-harga': inside('hargas-house-of-ribs', 'Harga’s House of Ribs'),
    'in-inquirer': inside('inquirer-office', 'the Inquirer office'),
    'in-hospital': inside('lady-sybil-hospital', 'the Lady Sybil Free Hospital'),
    'in-hobson': inside('hobsons-livery-stable', 'Hobson’s Livery Stable'),
    'in-times': inside('times-office', 'the Times office'),
    'in-tanty': inside('the-tanty', 'the Tanty'),
    'in-locksmith': inside('three-lamps-locksmith', 'the locksmith, Three Lamps Lane'),
    'in-pawn': inside('cheapside-pawnbroker', 'the pawnbroker, Cheapside'),
    'in-bucket': inside('the-bucket', 'the Bucket'),
    'in-bearhugger': inside('bearhuggers-distillery', 'Bearhugger’s Distillery', 3),
    'in-coaching': inside('edgeway-coaching-inn', 'the coaching inn, Edgeway Road'),
    'in-hall': inside('university-gates', 'the Great Hall, Unseen University'),
    'in-milliner': inside('ankh-milliner', 'the milliner’s'),
    'in-boffo': inside('boffo-joke-shop', 'Boffo’s Novelty and Joke Emporium', 0),
    'in-io': inside('temple-of-blind-io', 'the Temple of Blind Io'),
    'in-relics': inside('small-gods-relic-shop', 'the relic shop, Street of Small Gods'),
    'in-museum': inside('dwarf-bread-museum', 'the Dwarf Bread Museum'),
}


def filing(title, prompt, wrong, partial, full):
    return {'place': 'colon', 'label': 'Report to Sergeant Colon', 'officer': 'Sergeant Colon', 'title': title, 'prompt': prompt,
            'reject': 'Colon squints at your notes. “That’s not what this says, is it? Have another look.”',
            'findings': [
                {'id': 'overreach', 'label': wrong[0], 'requires': ['never'], 'reject': wrong[1]},
                {'id': 'partial', 'label': partial[0], 'requires': partial[1], 'outcome': 'partial', 'merit': 4, 'coins': 1, 'summary': partial[2], 'reply': partial[3]},
                {'id': 'full', 'label': full[0], 'requires': full[1], 'outcome': 'full', 'merit': 8, 'coins': 3, 'summary': full[2], 'reply': full[3]}]}


def scene(id, place, label, title, speaker, text, gives, requires=None):
    s = {'id': id, 'place': place, 'label': label, 'title': title, 'text': text, 'gives': gives}
    if speaker: s['speaker'] = speaker
    if requires: s['requires'] = requires
    return s


CASES = [
 {'id': 'CW-IN-01', 'title': 'Pork That Isn’t There', 'where': 'the Pork Futures Warehouse',
  'giverLine': 'Sergeant Colon: “Pork Futures Warehouse says they’ve been robbed. Forty sides of pork gone. Thing is, lad, it’s pork that hasn’t happened yet, so I’m not rightly sure what a thief would carry it off in. Go and count something.”',
  'brief': 'Find out whether anything was taken from the warehouse, and if not, why the books say so.',
  'clues': {'rail': 'The ledger in the glass office has forty sides entered against rail two. Rail two has thirty-nine hooks. It has always had thirty-nine hooks.',
            'twice': 'The counting-house sold the same future pig to two buyers on the same afternoon, a page apart, in two different inks.',
            'owed': 'Harga bought the fortieth side in good faith and has a menu printed for it. He would like either a pig or his money, and he is not fussy which.'},
  'scenes': [
      scene('ledger', 'in-pork', 'Read the warehouse ledger', 'The ledger in the glass office', '', 'The ledger is ruled for pigs received, pigs owed and pigs pending. Forty sides stand against rail two. You go out into the cold and count the hooks twice, breath smoking. Thirty-nine, and no gap where a fortieth ever hung.', ['rail']),
      scene('clerk', 'in-counting', 'Ask who sold the fortieth side', 'A matter of two inks', 'The clerk', '“Sold? Everything’s sold. That’s what a future is, officer, a thing sold before it’s there.” The page shows the same pig going to two buyers, once in black and once in a hopeful blue. “Ah. That’ll be the afternoon the black ran out.”', ['twice'], ['rail']),
      scene('harga', 'in-harga', 'Ask Harga about his missing pork', 'Ribs, eventually', 'Harga', '“I paid for forty sides, I got thirty-nine and a letter. I’ve a menu printed, look. All you can eat. It doesn’t say ‘of what there is’.” He is not after anyone’s neck. He is after a pig.', ['owed'], ['rail'])],
  'file': filing('Reporting: Pork That Isn’t There', '“Well? Has there been a robbery or hasn’t there?”',
      ('A thief carried off forty sides of pork', '“Carried off pork that isn’t born yet?” says Colon. “I’d like to see the sack. Count again, lad.”'),
      ('Nothing was stolen: the books show one side more than the rail holds', ['rail'], 'No theft; ledger and rail disagree by one side.', '“So nothing’s gone, there’s just more written down than there is,” says Colon. “That’s not a crime, that’s a Tuesday. Find out whose pen it was next time.”'),
      ('No theft: one future pig was sold twice, and Harga is owed a side or his money', ['rail', 'twice', 'owed'], 'No theft. One side sold twice by the counting-house; the buyer to be made whole.', '“Sold the same pig twice and it’s not even a pig yet.” Colon shakes his head with something like respect. “No cells for that. They pay Harga back and buy more ink. Nicely counted, lad.”'))},

 {'id': 'CW-IN-02', 'title': 'Watchman Bites Woman', 'where': 'Gleam Street and the hospital',
  'giverLine': 'Sergeant Colon: “The Inquirer says one of ours bit a woman on Short Street. Bit her. I’ve had Nobby in and looked at his teeth and I’d rather not have. Find out who bit who before Mister Vimes reads it.”',
  'brief': 'Find out what bit the woman, and get the paper to say so.',
  'clues': {'source': 'The Inquirer’s only witness is “a man in a pub” who was told it by another man. Nobody at the paper has met the woman.',
            'bite': 'The doctor dressed the bite. It is a hand wide, the teeth are flat, and whatever did it had been eating hay.',
            'horse': 'The woman hired a horse from Hobson’s that morning: the one nearest the door. The stable lad says that one bites, and has a book of people it has bitten.'},
  'scenes': [
      scene('hack', 'in-inquirer', 'Ask where the story came from', 'Sources close to a pub', 'The newsman', '“It’s solid. I had it from a man in the Bucket who had it from a man who was nearly there.” He has not spoken to the woman. He has, he says with pride, spoken to a great many people about her.', ['source']),
      scene('doctor', 'in-hospital', 'Ask the doctor about the bite', 'A bite the width of a hand', 'The doctor', '“A watchman? Not unless you’ve started recruiting from the knacker’s. Flat teeth, a hand across, and I picked hay out of it. I’ve seen that bite before. I see it about once a week.”', ['bite']),
      scene('stable', 'in-hobson', 'Ask at Hobson’s who hired a horse', 'The one nearest the door', 'The stable lad', '“Lady on Short Street? Took the one nearest the door. I did say.” He fetches a greasy book. It is a list of names, with dates, and beside each one a small drawing of teeth.', ['horse'], ['bite']),
      scene('editor', 'in-times', 'Give the Times the true account', 'A correction, with relish', 'The editor', '“A horse. Hobson’s horse. And they printed a watchman.” The editor is already writing. “We shan’t gloat. We shall merely be right, on the front page, in large type.”', [], ['horse'])],
  'file': filing('Reporting: Watchman Bites Woman', '“Tell me it wasn’t Nobby.”',
      ('A watchman did bite her', '“You’ve not got one person who saw it,” says Colon. “You’ve got a man in a pub. I’ve been a man in a pub. Try again.”'),
      ('The story has no witness, and the bite was not made by a man', ['source', 'bite'], 'Story unsourced; bite not human.', '“Not one of ours, then. Good.” Colon breathes out. “But ‘not us’ isn’t the same as ‘who’. People like a who.”'),
      ('She was bitten by a hired horse from Hobson’s; no watchman was involved', ['source', 'bite', 'horse'], 'Bite traced to a livery horse; newspaper story unfounded.', '“A horse.” Colon savours it. “Bitten by a horse and they blamed the Watch. I’ll have that cut out and pinned up. Well done, lad. Keep away from the one nearest the door.”'))},

 {'id': 'CW-IN-03', 'title': 'The Spare Key', 'where': 'the Tanty',
  'giverLine': 'Sergeant Colon: “Warder at the Tanty’s come in very quiet to say a key’s gone missing. Not a prisoner. A key. He’d like it found before anybody counts either. Off you go, and try not to look like you’re counting.”',
  'brief': 'Find the Tanty’s missing key and find out whether anyone has used it.',
  'clues': {'ring': 'The warder’s ring holds eleven keys and a twelfth hook. The hook is worn bright: the key came off it often, and by hand.',
            'copy': 'The locksmith was asked last week to price a copy of a large old key “for a gate”. He would not cut it without a letter. The customer wore a warder’s coat.',
            'ticket': 'The pawnbroker holds a large iron key against two dollars, pledged by a man who said it was “only the spare”. The ticket is in the warder’s own name.'},
  'scenes': [
      scene('warder', 'in-tanty', 'Look at the warder’s key ring', 'Eleven keys', 'The warder', '“They’re all in. Every man. I count them like my own children.” He holds up the ring. Eleven keys and one bare hook, worn bright as a coin. “It’ll have dropped off. Things do drop off.”', ['ring']),
      scene('smith', 'in-locksmith', 'Ask about a key cut for a gate', 'No letter, no key', 'The journeyman', '“Big old thing, all wards. He wanted a copy quick and cheap. Master says no letter, no key, not for a lock that size.” He thinks. “Nice coat he had. Grey. Brass buttons with little gates on.”', ['copy'], ['ring']),
      scene('pawn', 'in-pawn', 'Ask about a pledged key', 'Only the spare', 'The pawnbroker', '“I don’t ask what a thing opens. I ask what it weighs.” The key comes out of a drawer with a ticket tied on. Two dollars, one week, and a name written carefully by a man not used to lying.', ['ticket'], ['ring'])],
  'file': filing('Reporting: The Spare Key', '“Is anybody out who should be in?”',
      ('A prisoner stole the key and has escaped', '“He says they’re all in, and he counts them like children,” says Colon. “You want to tell the Patrician there’s one loose, you want more than a hook.”'),
      ('The key was taken off the ring by hand, and somebody tried to have it copied', ['ring', 'copy'], 'Key removed deliberately; a copy was refused.', '“So it didn’t drop off.” Colon frowns. “That’s half of it. Where’s the key, though? A key’s like a cat. It’s always somewhere.”'),
      ('The warder pawned the spare himself; nobody has used it and nobody is out', ['ring', 'ticket'], 'Key pawned by the warder for two dollars; recovered; no escape.', '“Pawned the key to the Tanty for two dollars.” Colon is quiet for a moment. “We’ll get it out of hock from the tea money and say no more. A man that short doesn’t need a charge, he needs a pay day.”'))},

 {'id': 'CW-IN-04', 'title': 'Short Measure', 'where': 'the Bucket',
  'giverLine': 'Sergeant Colon: “Mr Cheese at the Bucket says his Bearhugger’s has gone thin. Now that’s our pub, lad. That’s where the Watch drinks. This is the nearest thing to a crime against the city I’ve seen all year.”',
  'brief': 'Find out where the whisky is being watered between the distillery and the Bucket.',
  'clues': {'seal': 'The seal on Mr Cheese’s cask has been lifted and pressed back. The wax is the right colour. The thumbprint in it is not the distillery’s stamp.',
            'chalk': 'At Bearhugger’s every cask is chalked with its year and its weight when it leaves. The Bucket’s cask left full.',
            'jug': 'The coaching inn on Edgeway Road sells a “house spirit” by the jug. It tastes exactly like Bearhugger’s. The carter stops there every delivery day.'},
  'scenes': [
      scene('cheese', 'in-bucket', 'Look at the cask Mr Cheese complains of', 'A thumb in the wax', 'Mr Cheese', '“I know my own stock. That used to take the varnish off the bar.” He turns the cask. The seal is whole, the wax the proper red, and in the middle of it, instead of a little bear, there is a thumb.', ['seal']),
      scene('racks', 'in-bearhugger', 'Check the chalk marks on the barrels', 'Chalked full', '', 'Every cask on the rack carries a year and a weight in chalk, and the dray book by the door repeats them. The Bucket’s cask went out last week at full weight. Whatever happened to it happened on the road.', ['chalk']),
      scene('inn', 'in-coaching', 'Ask about the inn’s house spirit', 'By the jug', 'The tapster', '“House spirit. Don’t ask which house.” The jug smells of the Bucket on a good night. “Carter brings it Thursdays. Does us a price. Then he tops up at our pump before he goes, I always thought for the horse.”', ['jug'], ['seal'])],
  'file': filing('Reporting: Short Measure', '“Who’s been at the Watch’s whisky?”',
      ('Mr Cheese is watering his own stock', '“Cheese?” Colon looks at you as at a man who has insulted a church. “He’s the one who complained. Think it through.”'),
      ('The cask left the distillery full and was opened on the way', ['seal', 'chalk'], 'Cask tampered with between distillery and tavern.', '“Opened on the road. So it’s the carter or it’s pixies.” Colon nods slowly. “Find me where it goes, lad. Whisky doesn’t just leave. It arrives somewhere.”'),
      ('The carter draws off the top at the coaching inn and tops the cask up from their pump', ['seal', 'chalk', 'jug'], 'Carter selling drawn-off whisky at the Edgeway inn and watering the cask.', '“Sells the top and waters the bottom.” Colon cracks his knuckles. “I’ll have a word with him myself. Several words. Mr Cheese’ll stand you one for this, and it’ll be the proper stuff.”'))},

 {'id': 'CW-IN-05', 'title': 'A Hat Goes Missing', 'where': 'Unseen University',
  'giverLine': 'Sergeant Colon: “A wizard’s lost his hat. Says it was stolen out of the Great Hall during dinner, which if you’ve seen wizards at dinner is the one time you could take the tablecloth as well. They want it back before he notices he’s cold.”',
  'brief': 'Find the wizard’s hat and how it left the Great Hall.',
  'clues': {'peg': 'The hat was left on the peg by the door, as always. The bledlow saw a student leave early carrying “a hat, which is what they’re for”.',
            'order': 'The milliner has an order for a pointed hat to exact measurements, paid for with a university laundry token. It is to be collected tonight.',
            'squirt': 'Boffo’s sold one “Wizzard’s Surprise” last week: a pointed hat that squirts water from the tip when the wearer nods. The buyer asked how like a real one it looked.'},
  'scenes': [
      scene('bledlow', 'in-hall', 'Ask the bledlow who left early', 'Hats, as such', 'The bledlow', '“Stolen? Nobody steals in Hall. They borrow, loudly.” He considers. “One of the young gentlemen went out before the cheese with a hat under his arm. I didn’t stop him. Carrying a hat isn’t against the Lore.”', ['peg']),
      scene('milliner', 'in-milliner', 'Ask about orders for pointed hats', 'To measure', 'The milliner', '“A wizard’s hat? I’ve one on the block now. Very exact he was, down to the wear on the brim.” The order slip is pinned with a laundry token stamped UU. “He wanted it to pass for an old one.”', ['order'], ['peg']),
      scene('boffo', 'in-boffo', 'Look over the joke hats', 'The Wizzard’s Surprise', '', 'Between the false noses and the itching powder is a gap on the shelf and a card: THE WIZZARD’S SURPRISE, he nods, they laugh. The day book has one sold, to a young man who asked whether it would fool somebody who was mostly asleep.', ['squirt'], ['peg'])],
  'file': filing('Reporting: A Hat Goes Missing', '“Have they got their hat?”',
      ('A thief broke into the Great Hall for the hat', '“Broke in? During dinner? Past that bledlow?” Colon snorts. “Nobody broke anything. Somebody walked.”'),
      ('A student carried the hat out, and a copy is being made at the milliner’s', ['peg', 'order'], 'Hat taken by a student; a copy ordered.', '“So a student’s got it and he’s having one made like it.” Colon scratches his head. “But what for? There’s a joke in this and I don’t like not getting it.”'),
      ('A student’s prank: the real hat is safe, and a squirting joke hat was to be left in its place', ['peg', 'order', 'squirt'], 'Student prank; real hat returned; joke hat confiscated.', '“He was going to swap it for one that squirts.” Colon’s shoulders shake. “No charge. I’ll take the joke hat in as evidence. For safe keeping. In the mess room.”'))},

 {'id': 'CW-IN-06', 'title': 'The Holy Scone', 'where': 'the Temple of Blind Io',
  'giverLine': 'Sergeant Colon: “Temple of Blind Io’s got a relic turned up on Small Gods’ street for sale. And the Dwarf Bread Museum’s lost an exhibit. I’m not a detecting man, lad, but I’ve a feeling. Mind how you tell either of them.”',
  'brief': 'Find out what the relic is, whose it is, and get it back to them without starting a holy war.',
  'clues': {'stone': 'The temple’s Sacred Stone of Io is round, grey, a hand across and very slightly crumbly. It was given by a grateful dwarf sixty years ago.',
            'three': 'The relic shop has three Sacred Stones for sale, all with certificates. Two are pumice. The third has a museum label under the wax.',
            'scone': 'The museum’s missing exhibit is a battle scone of the Koom Valley period, round, grey and a hand across. The keeper lent it “to a religious gentleman, for an afternoon”.'},
  'scenes': [
      scene('priest', 'in-io', 'Ask the priest about the relic', 'The Sacred Stone', 'The priest', '“The Stone is where it has always been, on its cushion.” It is. It is round and grey and when he lifts it a few crumbs fall. “It weeps,” he says firmly. “In a dry way.”', ['stone']),
      scene('relics', 'in-relics', 'Look at the relics for sale', 'Three stones, three certificates', 'The shopkeeper', '“All genuine. I’ve the certificates, I wrote them myself.” Two of the stones float in the font. The third sinks like judgement, and under its wax seal is the corner of a card with an exhibit number.', ['three'], ['stone']),
      scene('keeper', 'in-museum', 'Ask about the missing exhibit', 'On loan', 'The keeper', '“A battle scone. Koom Valley. Killed a troll, they say, though mainly it annoyed him.” The case is empty. “A priest asked to borrow it for a comparison. He said theirs had always looked familiar.”', ['scone'], ['stone'])],
  'file': filing('Reporting: The Holy Scone', '“Go on. Is it holy or is it bread?”',
      ('The relic shop stole the temple’s Stone', '“The temple’s still got its Stone, you saw it,” says Colon. “You can’t steal a thing that’s sat on its cushion.”'),
      ('The stone on sale carries a museum label: it is an exhibit, not a relic', ['stone', 'three'], 'Stone for sale identified as museum property.', '“So the one in the shop’s off a shelf.” Colon nods. “Take it back to the museum, then. And the temple’s one? No, don’t tell me yet.”'),
      ('Both are dwarf battle scones: the museum’s was borrowed by a priest and sold on, and goes back', ['stone', 'three', 'scone'], 'Museum scone recovered from the relic shop; the temple’s Stone is the same kind of thing and stays where it is.', '“They’ve been praying to a scone for sixty years.” Colon lowers his voice. “We’ll not write that part down. Museum gets theirs back, temple keeps theirs, and everybody carries on believing what they like. That’s religion, that is.”'))},
]

# The evidence picture for each case: its cell on assets/ui/case-evidence.webp.
for i, c in enumerate(CASES):
    c['picture'] = i
data['places'] = {k: v for k, v in data['places'].items() if not k.startswith('in-')}
data['places'].update(PLACES)
data['cases'] = [c for c in data['cases'] if not c['id'].startswith('CW-IN-')] + CASES
json.dump(data, open(P, 'w'), ensure_ascii=False, indent=1)
print(len(CASES), 'inside cases;', len(PLACES), 'places inside buildings;', len(data['cases']), 'cases in all')
