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
    'in-sanctuary': inside('dragon-sanctuary', 'the Sunshine Sanctuary for Sick Dragons'),
    'in-ramkin': inside('ramkin-house', 'Ramkin House'),
    'in-apothecary': inside('body-street-apothecary', 'the apothecary, Body Street'),
    'in-artmuseum': inside('royal-art-museum', 'the Royal Art Museum'),
    'in-engraver': inside('holofernes-engraver', 'the engraver, Holofernes Street'),
    'in-stationer': inside('upper-broad-way-stationer', 'the stationer, Upper Broad Way'),
    'in-goldsmith': inside('filigree-goldsmith', 'the goldsmith, Filigree Street'),
    'in-ragbone': inside('shades-rag-and-bone', 'the rag-and-bone store, the Shades'),
}


def filing(title, prompt, wrong, partial, full):
    return {'place': 'colon', 'label': 'Report to Sergeant Colon', 'officer': 'Sergeant Colon', 'title': title, 'prompt': prompt,
            'reject': 'Colon squints at your notes. “That’s not what this says, is it? Have another look.”',
            'findings': [
                {'id': 'overreach', 'label': wrong[0], 'requires': ['never'], 'reject': wrong[1]},
                {'id': 'partial', 'label': partial[0], 'requires': partial[1], 'outcome': 'partial', 'merit': 4, 'coins': 1, 'summary': partial[2], 'reply': partial[3]},
                {'id': 'full', 'label': full[0], 'requires': full[1], 'outcome': 'full', 'merit': 8, 'coins': 3, 'summary': full[2], 'reply': full[3]}]}


def scene(id, place, label, title, speaker, text, gives, requires=None, spot=None, needs=None, without=None):
    """needs: a thing from the shops you must be carrying for this lead (a pint is drunk, the rest are kept);
    without: what happens when you try it empty-handed. spot: which thing in the room, if not the keeper."""
    s = {'id': id, 'place': place, 'label': label, 'title': title, 'text': text, 'gives': gives}
    if speaker: s['speaker'] = speaker
    if requires: s['requires'] = requires
    if spot is not None: s['spot'] = spot
    if needs: s['needs'] = needs; s['without'] = without; s['optional'] = True   # you can still file what you have without it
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
 {'id': 'CW-IN-07', 'title': 'The Smoking Basket', 'where': 'the Sunshine Sanctuary',
  'giverLine': 'Sergeant Colon: “Her Ladyship’s dragon place is a hatchling short. Now a swamp dragon’s not a thing you steal, lad, on account of it goes off. So either somebody’s very brave or somebody’s very young. Tread careful. It’s Mister Vimes’s missus.”',
  'brief': 'Find the missing hatchling before it explodes, and find out who carried it off.',
  'clues': {'pen': 'The hatchling’s pen was unlatched, not forced, and it went quietly: it knew whoever lifted it. There is coal dust on the latch.',
            'scuttle': 'In the coal cellar at Ramkin House one scuttle is scorched black down one side, and the kitchen range has not needed a match for three days.',
            'salve': 'The apothecary sold a pot of burn salve and a pair of oven gloves to a scullery lad from Scoone Avenue, who paid in pennies and said it was for a friend.'},
  'scenes': [
      scene('pen', 'in-sanctuary', 'Look at the empty pen', 'One hatchling short', 'The dragon keeper', '“Latch lifted, straw not even kicked about. He went to somebody he knew, and he’s a nervous one, he hiccups.” The keeper shows you the latch. Your finger comes away black. “That’s not dragon. Dragons don’t leave coal. They leave where coal was.”', ['pen']),
      scene('cellar', 'in-ramkin', 'Search the coal cellar', 'Down the coal hole', '', 'With the lantern lit you can see the scuttles in a row, and one of them burned black down one side as if something small had sneezed in it. Upstairs the range is glowing. Nobody, the cook says, has had to light it since Tuesday.', ['scuttle'], ['pen'], 3, 'lantern', 'The cellar door opens on a darkness you could cut into bricks. Somewhere below, something hiccups, and for an instant there is a small blue light. You are not going down there without a lantern.'),
      scene('salve', 'in-apothecary', 'Ask who has been buying burn salve', 'For a friend', 'The apothecary', '“Burn salve? I sell it by the bucket up at the Sanctuary. But there was a lad in, kitchen whites, coal to the elbows. Wanted salve and the thickest gloves I had. Paid in pennies. Said it was for a friend who’d got a new pet.”', ['salve'], ['pen'])],
  'file': filing('Reporting: The Smoking Basket', '“Has it gone off? Tell me it’s not gone off.”',
      ('A thief broke into the Sanctuary for a dragon', '“Nobody breaks in for a thing that explodes when it’s upset,” says Colon. “And the latch was lifted. Think who a dragon lets pick it up.”'),
      ('The hatchling went with somebody it knew, who had coal on their hands', ['pen'], 'Hatchling removed by someone familiar; coal dust at the pen.', '“Somebody it knew, with coal on him.” Colon chews this. “That’s half the kitchens in Ankh. Find the kitchen, lad, before the kitchen finds out the hard way.”'),
      ('The Ramkin kitchen lad borrowed it to light the range; the hatchling is found, fat and well', ['pen', 'scuttle', 'salve'], 'Hatchling recovered from the Ramkin House coal cellar; kitchen lad cautioned.', '“Using a dragon for a firelighter.” Colon whistles. “I’ll say this, it’s enterprise. Her Ladyship’s given him a job at the Sanctuary, where he can be singed properly. No charge. Well found, and well done for taking a lamp.”'))},

 {'id': 'CW-IN-08', 'title': 'The Painting That Dried Twice', 'where': 'the Royal Art Museum',
  'giverLine': 'Sergeant Colon: “The Art Museum’s got a painting with a wet corner. Two hundred years old and it’s come up tacky. The curator says it’s a miracle or a crime and he’d like us to say which, on account of the insurance only pays for one.”',
  'brief': 'Find out why an old painting is wet, and where the real one is.',
  'clues': {'wet': 'The landscape on the gallery wall has fresh paint in one corner and a thumb smear in it. The frame is old; the canvas tacks are bright and new.',
            'label': 'Copied into your notebook: the label on the back of the frame gives the canvas as an inch shorter each way than the picture now in it.',
            'smock': 'The stationer sold a canvas cut to an odd size, and lampblack, to a thin man in a painter’s smock who works at the museum, cleaning pictures.',
            'plate': 'The engraver was asked to cut a little brass plate with the painter’s name, “for a gift”. He kept the sketch: it matches the plate on the frame.'},
  'scenes': [
      scene('wall', 'in-artmuseum', 'Look closely at the wet painting', 'Tacky', 'The curator', '“It’s the Wagon Stuck in the River. It has been stuck for two centuries and it has never been damp.” You look along the frame. Old gilt, old wood, and holding the canvas in, a row of tacks as bright as new pins. In one corner the mud is still wet.', ['wet'], None, 0),
      scene('back', 'in-artmuseum', 'Copy down the label on the back of the frame', 'The back of the picture', '', 'You write it down as it stands: maker, title, and the size of the canvas to the inch. Then you measure the picture in front of you with your pencil. It is an inch too big each way. This canvas was never made for this frame.', ['label'], ['wet'], 3, 'notebook', 'The label on the back is a thicket of faded figures, and the curator is already saying you cannot possibly lift it down. You would need to copy this out properly. You need a notebook.'),
      scene('stationer', 'in-stationer', 'Ask who buys canvas cut to size', 'An odd size', 'The stationer', '“Canvas? I mostly sell it by the yard. But there’s the gentleman from the museum, the picture cleaner. Thin. Smock. He wanted it cut exact, and lampblack, and umber. I said, touching up? He said, in a manner of speaking.”', ['smock'], ['wet']),
      scene('engraver', 'in-engraver', 'Ask about a small brass name plate', 'For a gift', 'The engraver', '“A name plate, antique style, scuffed a bit so it wouldn’t look new. For a gift, he said.” He turns his sketch round. It is the plate on the frame, letter for letter. “I did wonder who gives a man a name plate with somebody else’s name on.”', ['plate'], ['wet'])],
  'file': filing('Reporting: The Painting That Dried Twice', '“Miracle or crime? The man’s waiting.”',
      ('The painting has been stolen and sold abroad', '“Sold? You’ve not found a buyer, you’ve found a wet corner,” says Colon. “Where is it, lad? Don’t tell me where it might be.”'),
      ('The picture on the wall is a new copy in the old frame', ['wet', 'smock'], 'Painting on display is a recent copy; original not yet found.', '“A copy. Right.” Colon rubs his chin. “So where’s the real one? Man that thin can’t have walked out with a wagon under his coat.”'),
      ('The picture cleaner painted a copy and tacked it over the original, which is still in the frame behind it', ['wet', 'label', 'smock', 'plate'], 'Copy tacked over the original in its own frame; original recovered undamaged; cleaner detained.', '“Behind it. He hid a painting behind a painting.” Colon is impressed despite himself. “He was going to walk it out when the fuss died down. An inch, you say. Good job somebody writes things down. That’s the notebook earning its keep, that is.”'))},

 {'id': 'CW-IN-09', 'title': 'The Family Silver', 'where': 'Ramkin House',
  'giverLine': 'Sergeant Colon: “Spoons are going missing up at Ramkin House. One at a time, crested, the good ones. The butler’s too polite to say anybody’s thieving and too good at counting to say they’re not. Go and be tactful, lad. It’s the Commander’s spoons.”',
  'brief': 'Find out where the Ramkin spoons are going, and who is taking them.',
  'clues': {'count': 'The butler counts the silver nightly. Eleven crested spoons have gone in eleven weeks, always on the day the Sanctuary’s feed is mixed in the kitchen.',
            'melt': 'The goldsmith was offered a crested spoon to melt, already half melted, by a man with a handcart. He would not touch it: the crest was still plain.',
            'clinker': 'The rag-and-bone man buys the Sanctuary’s ash and clinker by the cartload. For eleven weeks he has been finding spoons in it, each one slightly swallowed.'},
  'scenes': [
      scene('butler', 'in-ramkin', 'Ask the butler about the spoons', 'A matter of eleven spoons', 'Willikins', '“I do not say taken, sir. I say absent.” He has a list, in a very small neat hand. Eleven spoons, eleven weeks, each on a Thursday. “Thursday is the day Cook mixes the dragons’ mash, sir. One mentions it only as a coincidence of the calendar.”', ['count']),
      scene('goldsmith', 'in-goldsmith', 'Ask about crested silver offered for melting', 'Already half done', 'The goldsmith', '“A spoon, crested, and run like a candle at one end. He said he’d found it. I said I could see where, it had been somewhere a great deal hotter than a pocket.” He would not buy it. “A fellow with a handcart. He smelled of cinders.”', ['melt'], ['count']),
      scene('ragbone', 'in-ragbone', 'Stand the rag-and-bone man a pint and ask about spoons', 'What comes out with the ashes', 'The rag-and-bone man', 'The pint goes down and the story comes up. “I has the clinker off the dragon place. Good clinker. And every week, in among it, there’s a spoon. Gone a bit soft, like. I never took ’em off nobody, officer. Them dragons was done with ’em.” He has ten in a sack. He is honestly proud of them.', ['clinker'], ['count'], None, 'pint', '“Spoons?” The rag-and-bone man looks at the rafters, the floor and the door. “Couldn’t say. Dry work, remembering.” He looks at your empty hands with meaning. He would remember better with a pint in front of him.')],
  'file': filing('Reporting: The Family Silver', '“Please tell me it’s not one of the staff.”',
      ('The butler has been stealing the silver', '“Willikins?” Colon goes pale. “You go and say that to him, lad, and I’ll hold your helmet. He’s the one that counted.”'),
      ('The spoons leave the house on the days the dragon mash is mixed', ['count', 'melt'], 'Spoons lost on feed-mixing days; one offered for melting; route not shown.', '“Thursdays, and they come out melted.” Colon looks unhappy. “I can see where this is going and I don’t like to say it in front of a spoon. Find me where they end up.”'),
      ('Nobody stole them: Cook stirs the dragon mash with the good spoons and the dragons swallow them', ['count', 'melt', 'clinker'], 'No theft. Spoons eaten with the dragon feed and recovered from the Sanctuary clinker, somewhat melted.', '“Eaten.” Colon closes his eyes. “Stirred in with the mash and eaten by dragons, and they’ve come out the other end in the ashes.” He opens them. “Ten back and a wooden spoon for Cook. I’ll let you tell Mister Vimes what his spoons have been through. Money well spent on that pint.”'))},
]

# The evidence picture for each case: its cell on assets/ui/case-evidence.webp.
for i, c in enumerate(CASES):
    c['picture'] = i
data['places'] = {k: v for k, v in data['places'].items() if not k.startswith('in-')}
data['places'].update(PLACES)
data['cases'] = [c for c in data['cases'] if not c['id'].startswith('CW-IN-')] + CASES
# How each case ends once you are back out on the street with enough in your notebook: someone bolts
# and you run them down ('chase', the default), or someone comes to find you ('meet').
FINALES = {
 # The three cases with nobody to blame get a meeting, not a chase (Mark, 13 Dec: "make it so").
 'CW-IN-01': {'kind': 'meet', 'needs': ['rail', 'twice', 'owed'], 'place': 'in-harga', 'who': 'harga', 'far': 8, 'name': 'Harga',
   'task': 'Harga has come looking for you: tell him how it stands.',
   'see': 'Harga of Harga’s House of Ribs is standing in the road in his apron, wiping his hands on it, which only moves the grease about. Word has reached him that the Watch has been asking about his pork.',
   'caught': '“Sold twice? The same pig?” Harga thinks about it, and a slow smile spreads across all of his chins. “And it’s not even born yet. Well, they can give me my money or they can give me my side, and I’ll have the side, thanks. Come round Tuesday. There’s a rib in it for you.”',
   'stamp': 'SQUARED', 'height': 58},
 'CW-IN-02': {'kind': 'meet', 'needs': ['source', 'bite', 'horse'], 'place': 'in-hobson', 'who': 'stable-hand', 'far': 8, 'name': 'The stable lad',
   'task': 'The stable lad from Hobson’s is waiting: hear him out.',
   'see': 'The stable lad from Hobson’s Livery is in the street with a head collar over his shoulder and straw in his hair, looking for a copper in a tin hat. That will be you.',
   'caught': '“Mister Hobson says sorry about the lady, and he’s paying the doctor.” He lowers his voice. “It’s the big bay. You get the one nearest the door, see, and he’s always nearest the door. He don’t mean nothing by it. Mostly. I’d keep your helmet on if you come by.”',
   'stamp': 'CLEARED', 'height': 56},
 'CW-IN-09': {'kind': 'meet', 'needs': ['count', 'melt', 'clinker'], 'place': 'in-ramkin', 'who': 'ramkin-butler', 'far': 8, 'name': 'Willikins',
   'task': 'Willikins is waiting for you: tell him about the spoons.',
   'see': 'Willikins is standing on the corner as if he has always stood there, holding a small cloth bag that clinks. He inclines his head perhaps a quarter of an inch, which from Willikins is a warm greeting.',
   'caught': '“Cook has been informed. Her ladyship laughed for some time.” He opens the bag: ten spoons, black as the grate, with a faint smell of brimstone. “They will polish. Most things do, with application.” He folds the bag away. “The dragons will be fed with a ladle from now on.”',
   'stamp': 'ACCOUNTED FOR', 'height': 58},
 'CW-IN-03': {'kind': 'meet', 'needs': ['ring', 'ticket'], 'place': 'in-pawn', 'who': 'tanty-warder', 'far': 8, 'name': 'The warder',
   'task': 'The warder has followed you: give him his key.',
   'see': 'The warder is standing across the street, turning his cap round and round in his hands. He has plainly been there some time, working up to it.',
   'caught': '“I was going to get it back Friday. I’d have had it back Friday.” He takes the key in both hands. “Twelve on the ring. I shan’t sleep till I’ve counted them all again. The men, I mean. Not the keys.”',
   'stamp': 'RETURNED', 'height': 56},
 'CW-IN-04': {'kind': 'meet', 'needs': ['seal', 'jug'], 'place': 'in-coaching', 'who': 'drayman', 'art': 'whisky-carter', 'far': 7, 'name': 'The carter',
   'task': 'The carter is waiting for you: have it out with him.',
   'see': 'A carter in a long coat is standing square in the road, looking at your notebook. Something under the coat goes glug. He is not, this time, going to run.',
   'says': '“Been asking after my round, have you? It’s my jug and my business, and no boy in a tin hat is taking either.”',
   'caught': '“It’s only the top inch! Nobody drinks the top inch!” He sits in the road and nurses his knuckles. “And I put back every drop I took out. Just not the same drops.”',
   'lost': 'He is over the yard wall, coat tails flying. But he left the dray, the horse knows its own way home, and Bearhugger’s know exactly whose round it is.', 'height': 56,
   'fight': {'kind': 'thief', 'name': 'The carter', 'sheet': 'whisky-carter',
     'intro': 'The carter puts the jug down carefully, out of harm’s way, and puts his fists up, in it.',
     'won': ['Collared!', 'He goes down on the cobbles, and the first thing he checks is the jug. It is not broken. He seems to feel that is the main thing.'],
     'lost': ['Gone, with the jug', 'He shoulders past and is away up the road with the jug under his arm, not spilling a drop.']}},
 'CW-IN-05': {'needs': ['peg', 'squirt'], 'place': 'in-boffo', 'who': 'student-wizard', 'walk_right': True, 'length': 18, 'name': 'The student',
   'see': 'A young man in a student’s robe is coming up the street with a hat box under each arm. He sees the uniform, and the hat boxes go one way and he goes the other.',
   'caught': '“It was only going to be for one dinner! He nods off in the soup, he’d never have known till it went off.” He looks at the boxes in the road. “The real one’s in the left. I’ve been ever so careful with it.”',
   'lost': 'Gone, robe hitched to the knees. Both hat boxes are still in the road, though, and one of them is dripping.', 'stamp': 'CAUGHT UP', 'height': 54},
 'CW-IN-06': {'kind': 'meet', 'needs': ['three', 'scone'], 'place': 'in-museum', 'who': 'museum-keeper', 'far': 8, 'name': 'The keeper of the museum',
   'task': 'The museum keeper has come out: tell him where his scone is.',
   'see': 'The keeper of the Dwarf Bread Museum has come out onto his step with an empty velvet cushion, looking up and down the street like a man who has lost a child.',
   'caught': '“In a relic shop? With a certificate?” He holds the cushion tighter. “It killed a troll, that scone. Well. Annoyed. I shall fetch it back myself, and I shall take the cushion, so it knows it is going home.”',
   'stamp': 'FOUND', 'height': 54},
 'CW-IN-07': {'needs': ['pen', 'salve'], 'place': 'in-apothecary', 'who': 'young-citizen', 'art': 'kitchen-boy', 'length': 20, 'name': 'The kitchen lad',
   'see': 'A scullery lad is hurrying along the kerb with a covered basket held out at arm’s length. The basket is smoking. He sees you, the basket hiccups, and he runs.',
   'caught': '“Don’t jog him! He goes off if you jog him!” The lad holds the basket out as far as his arms will go. Under the cloth something small and scaly burps a smoke ring. “I only wanted the range lit. Cook said if it was out again she’d have my ears.”',
   'lost': 'He is round the corner, basket and all. You can follow the smell of singed wicker most of the way to Scoone Avenue.', 'stamp': 'FOUND', 'height': 48},
 'CW-IN-08': {'kind': 'meet', 'needs': ['wet', 'smock', 'plate'], 'place': 'in-engraver', 'who': 'scholar', 'art': 'art-forger', 'far': 7, 'name': 'The picture cleaner',
   'task': 'The picture cleaner is watching you: go and have a word.',
   'see': 'A thin man in a painter’s smock has been watching the door you came out of, a rolled canvas under his arm. When you look at him he becomes very interested in a wall.',
   'says': '“You cannot prove a thing. And if you lay a finger on this canvas I shall… I shall hit you with it. It is very heavily varnished.”',
   'caught': '“It’s not stolen! It never left the building!” He clutches the roll to his chest. “This is only my practice one. The real one is behind mine, safe as houses. I am, in a sense, its keeper.”',
   'lost': 'He is fast for a man carrying a landscape. But he has paint to the elbows in a colour the stationer sold to exactly one customer.', 'height': 56,
   'fight': {'kind': 'thief', 'name': 'The picture cleaner', 'sheet': 'art-forger',
     'intro': 'The picture cleaner raises the rolled canvas like a club. It wobbles. He has plainly never hit anything in his life but means to start.',
     'won': ['Framed!', 'He sits down, out of breath, and unrolls the canvas to see if it is creased. It is. He looks more upset about that than about the handcuffs.'],
     'lost': ['Slipped away', 'He ducks under your arm and is gone down an alley, canvas and all.']}},
}
EX = 'godot/data/case-extras.json'
extras = json.load(open(EX))
for k in [k for k in extras if k.startswith('CW-IN-')]: del extras[k]
for k, f in FINALES.items(): extras[k] = {'_case': {'finale': f}}

# ---- the older cases go indoors too: when a lead says "the Mended Drum", you go into the Mended Drum and
# talk to somebody there, rather than read a panel on the step outside (blind review of build 107, and Mark,
# 8 December 2026). Place -> the door of the building; True if the room has a keeper to talk to.
OLD_INDOORS = {
    'drum': ('drum', True), 'temple': ('temple', True), 'dealer': ('service:shop:used-goods', True),
    'archives': ('archives', True), 'netshack': ('net', True), 'books': ('books', True),
    'lawyers': ('guild-lawyers', True), 'alchemists': ('guild-alchemists', True), 'bakers': ('guild-bakers', True),
    'musicians': ('guild-musicians', True), 'market': ('market', True),
    'alley': ('alley', False), 'shades': ('shades', False),
}
OUTSIDE = ('follow', 'watch')
TALKY = ('ask', 'talk', 'question', 'interview', 'speak', 'press', 'confront', 'tell', 'hear', 'put it to', 'show')
INDOOR_NAMES = {'market': 'the Market Hall'}
for place, (door, keeper) in OLD_INDOORS.items():
    if place in INDOOR_NAMES and data['places'][place]['name'] != INDOOR_NAMES[place]:
        data['places'][place]['street_name'] = data['places'][place]['name']
        data['places'][place]['name'] = INDOOR_NAMES[place]
    data['places'][place]['door'] = door
    data['places'][place]['spot'] = 'talk' if keeper else 0
for c in data['cases']:
    if c['id'].startswith('CW-IN'): continue
    look = {}
    for sc in c['scenes']:
        if sc['place'] not in OLD_INDOORS: continue
        if str(sc.get('label', '')).lower().startswith(OUTSIDE):
            # Following tracks and watching a door are done in the street, on the step where they always were.
            twin = sc['place'] + '-street'
            if twin not in data['places']:
                was = data['places'][sc['place']]
                held = was.get('street_name', was['name'])
                data['places'][twin] = {'name': held if any(w in held for w in ('approach', 'steps', 'gutter', 'corner', 'yard')) else 'the street outside ' + held[4:] if held.startswith('the ') else 'the street outside ' + held, 'at': was['at']}
            sc['place'] = twin
            continue
        keeper = OLD_INDOORS[sc['place']][1]
        if keeper and str(sc.get('label', '')).lower().startswith(TALKY):
            sc['spot'] = 'talk'
        else:
            n = look.get(sc['place'], 0); look[sc['place']] = n + 1
            sc['spot'] = n % 3
json.dump(extras, open(EX, 'w'), ensure_ascii=False, indent=1)
json.dump(data, open(P, 'w'), ensure_ascii=False, indent=1)
print(len(CASES), 'inside cases;', len(PLACES), 'places inside buildings;', len(data['cases']), 'cases in all')
