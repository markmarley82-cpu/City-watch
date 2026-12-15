import shutil
#!/usr/bin/env python3
"""Adds the landmark rooms (art-review/rooms-v4) to godot/data/rooms.json.

Each room comes as three pictures: the painting, a floor plan (white = floor you can stand on, a red
dot where you come in, a blue dot where the keeper stands, green dots in front of things worth a
look) and a front layer drawn over you. The plan's dots are read here; the write-ups below go with
the green dots from left to right. Safe to run again."""
import json, os, glob
import numpy as np
from PIL import Image
from scipy import ndimage

NEWEST = {'scrivener', 'milliner', 'wigmaker', 'chandler', 'costumier', 'candle-maker', 'undertaker', 'bank-agent', 'counting-house', 'coffee-house', 'tea-rooms', 'fortune-teller', 'locksmith', 'ironmonger', 'goldsmith', 'shop-stationer', 'outfitter', 'engraver', 'apothecary', 'bookbinder', 'gimlets'}   # #315 batch 1 (#320-#324): rooms of their own, 12 Dec 2026
# Earlier: # shop-stationer: Mr Ledgsay's shop, repainted (#318)   # #348, 11 Dec 2026: the compact daylight Goldsmith in rooms-v10
ART_DIRS = ['art-review/rooms-v4/', 'art-review/rooms-v5/', 'art-review/rooms-v6/', 'art-review/rooms-v7/', 'art-review/rooms-v8/', 'art-review/rooms-v9/', 'art-review/rooms-v10/', 'art-review/rooms-v11/', 'art-review/rooms-v12/']
OUT = 'godot/assets/rooms/'
p = 'godot/data/rooms.json'
data = json.load(open(p))
rooms = [r for r in data['rooms'] if not r['id'].startswith('lm-')]
for old in glob.glob(OUT + 'lm-*'): os.remove(old)
cast = json.load(open('godot/data/cast.json'))['street']

# name, sign over the door, keeper sheet, how you address them, their line, then (title, text) for each green dot left to right
ROOMS = [
 ('bucket', 'The Bucket', 'mr-cheese', 'Mr Cheese',
  'Evening. It is quiet in here because the customers like it quiet, and the customers are all your lot. The usual, or are you asking questions? Questions are extra.',
  [('The bar', 'Three pumps, a slate with nothing chalked on it, and a shine worn into the wood by a great many elbows in uniform.'),
   ('The helmet rack', 'A row of pegs at copper height. Leaving your helmet here means you are off duty. Nobody has ever agreed what leaving your truncheon means.'),
   ('The stairs', 'They go up to rooms nobody rents and a landlord who sleeps lightly. The third step creaks. Every copper in the city knows to skip it.'),
   ('The snug', 'A small fire, two settles and a dartboard with no numbers, because the arguments about the score were worse than the darts.')]),
 ('times', 'The Ankh-Morpork Times', 'times-editor', 'the editor',
  'The Watch! Good. Is it true about the business at the bridge? No, don’t tell me what I can’t print, tell me what I can. Start with your name, and spell it.',
  [('The press', 'Black iron on a stone base, big as a wardrobe and smelling of hot metal and ink. Tomorrow is in there somewhere, back to front.'),
   ('The composing tables', 'Hundreds of little lead letters in hundreds of little boxes. The box for the letter e is nearly empty. It always is.'),
   ('The bundles', 'Today’s paper, tied with string and counted in dozens. By noon it will be wrapping fish. By evening somebody will believe every word.'),
   ('The editor’s office', 'Glass on three sides so he can see the news coming. Paper in drifts, a spike of notes, and a pencil chewed at one end.')]),
 ('gimlets', 'Gimlet’s Hole Food Delicatessen', 'gimlet', 'Gimlet',
  'Rat and chips, rat and cream cheese, or rat. It’s all rat, copper. Some of it is very nearly all rat. You eating or looming?',
  [('The bread shelf', 'Dwarf bread, sausages and a crock of pickles. The bread is the kind you could shoe a horse with. Nobody here thinks that is a fault.'),
   ('The cheese counter', 'Wheels of hard yellow cheese on stone, and a knife that has never once been asked to be gentle.'),
   ('The glass dome', 'Something pink under glass, and a stand of pies. The pies are labelled by what they are not, which is a dwarf kindness.'),
   ('The jars', 'Pickled eggs, pickled onions and a jar at the back that is pickled something with a tail. Gimlet will tell you if you ask. Do not ask.')]),
 ('stab-in-the-back', 'The Stab in the Back', 'stab-barmaid', 'the landlady',
  'Darling, if you\u2019re here about last night, nobody saw anything, and they all saw it from very good seats. Drink? The Watch pays, I notice. Eventually.',
  [('The stage piano', 'An upright with a ring on the lid from every glass in the house. Two keys stick. Everybody knows which, and sings round them.'),
   ('The costume stand', 'A king’s robe, a ghost’s sheet and half a horse. The stage swords above are blunted by law and by use.'),
   ('The horseshoe bar', 'Built so the barman can reach a tenor from any side. Most of the bottles are props. The real ones are kept low.'),
   ('The booths', 'Red velvet, worn bald where elbows go. More parts have been promised in these booths than were ever written.')]),
 ('trolls-head', 'The Troll’s Head', 'trolls-head-barman', 'the barman',
  'We don’t get many coppers in here. We get some. They don’t come twice. What’ll it be, and will you be wanting it in a glass or to go, quick?',
  [('The pit fire', 'A pot on a tripod over a few bricks. Nobody asks what is in the pot. It has been the same pot for years and possibly the same stew.'),
   ('The steps', 'Five broad steps down to the pit. People have gone down them walking, falling and thrown, and the steps do not mind which.'),
   ('The mended table', 'Held together with rope and a grudge. It has been used as a table, a door and, once, an argument.'),
   ('The head', 'Stone, tusked and mounted over the bar. The regulars say it is carved. Nobody has asked a troll.')]),
 ('dwarf-bread-museum', 'The Dwarf Bread Museum', 'museum-keeper', 'the keeper',
  'A visitor! Mind the rope. Everything in here is battle bread or travelling bread, and all of it is harder than your helmet. Would you like the tour? It is very short. People leave.',
  [('The great loaf', 'It sits under glass like a boulder with a crust, beside a neat row of throwing buns. Every bun is chipped. They have all been thrown, and they have all come back.'),
   ('The bread axe', 'Baked, not forged, and hung beside drop scones the size of shields. The velvet rope is for your safety.'),
   ('The plinth', 'One loaf, alone, lit from above. The card is blank where the date should be. Nobody is sure, and nobody wants to be.'),
   ('The old crust', 'A very old crust on velvet, and next to it a loaf with a dent in it exactly the shape of a helmet. The helmet is not on display. It did not survive.')]),
 ('artificers-workshop', 'Artificers’ Workshop', 'artificer', 'the artificer',
  'Don’t touch that. Or that. That one you can touch, it’s already broken. If it ticks, turns or flies I can mend it. If it thinks, try the University.',
  [('The clockmaker’s bench', 'A vice, a dozen clock movements with their insides out, and brass tubes sorted by a system known to one person.'),
   ('The forge', 'Small, hot and worked by a bellows with a patch on it. The patch has a patch.'),
   ('The winged machine', 'Canvas wings, pulleys and a seat. It is under a skylight, which shows either great confidence or a plan for getting it out.'),
   ('The harp frame', 'Half built and already beautiful. A tag on it gives a name and the words ‘paid in full’, underlined.')]),
 ('toy-shop', 'Short Street Toy Shop', 'toymaker', 'the toymaker',
  'Careful round the horse, officer, he kicks. Wood, paint and patience, that’s all it is. Children can tell if you skimp on the patience.',
  [('The dolls’ house', 'Every room furnished, every tiny window glazed. Somebody has put a tiny Watch helmet on the tiny hat stand.'),
   ('The workbench', 'Half-painted soldiers drying in ranks. One has been set a little apart from the rest, and has a very small black eye.'),
   ('The lathe', 'Worked by a foot on a treadle. The shavings on the floor are curled like pigs’ tails and smell of pear wood.'),
   ('The counter', 'A till with a bell, a jar of marbles and a sign with no words on it, only a drawing of a hand not touching a spinning top.')]),
 ('treacle-mine-watch-house', 'Treacle Mine Road Watch House', 'watchman-beat', 'the duty constable',
  'Treacle Mine Road. If you’re from the Yard, sign the book. If you’re not from the Yard, sign the other book. Kettle’s on, cells are empty, and that’s a good night.',
  [('The cells', 'Two of them, swept, with a blanket each. The bars are newer than the walls. The old ones went in the fire with the old building.'),
   ('The back office', 'A desk, a lamp and a drawer that sticks. Reports go in the drawer. Nobody has seen one come out.'),
   ('The duty desk', 'The day book lies open with a pencil on a string. The string is short, because pencils walk.'),
   ('The public bench', 'Polished by people waiting to report a theft, a neighbour or a feeling. It faces the wanted board, which gives them something to read.')]),
 ('seamstresses-guild', 'Guild of Seamstresses', 'seamstress', 'the lady at the desk',
  'Good evening, officer. The Guild is always pleased to assist the Watch. You will find everything here is in order, licensed and paid up. Do wipe your boots.',
  [('The parlour sofas', 'Deep, plush and arranged for conversation. A workbasket sits on one arm with a real needle in it, for form’s sake.'),
   ('The card table', 'Green baize, a deck squared neatly in the middle. The house does not cheat. The house does not need to.'),
   ('The staircase', 'It sweeps. The bannister is polished to a mirror, and the carpet is held by brass rods that somebody shines every single day.'),
   ('The reception desk', 'A ledger, a brass bell and a vase of flowers. The ledger is in excellent order. It is a Guild, after all.')]),
 ('mrs-cakes', 'Mrs Cake’s Lodging House', 'mrs-cake', 'Mrs Cake',
  'Yes it is, and no he isn’t, he went out at dusk like always. Oh. You hadn’t asked yet. I do apologise, I had my premonition switched on. Do go on, I’ll try to keep behind you.',
  [('The dog basket', 'Very large, with a blanket and a bone you would not want to meet the owner of. The lodger it belongs to pays his rent on time and is no trouble three weeks in four.'),
   ('The range', 'Black-leaded till it gleams. A kettle the size of a bucket is always just about to boil.'),
   ('The parlour table', 'A fringed lamp, antimacassars on every chair and something round under a cloth. The cloth is to stop it staring.'),
   ('The hat stand', 'Hats, a cloak, a board of room keys. One hook has no key, only a label that says ‘comes in by the window’.')]),
 ('hargas', 'Harga’s House of Ribs', 'harga', 'Harga',
  'It’s all-you-can-eat for a dollar. That don’t mean all you want, it means all you can. You want fried slice with that? Everyone wants fried slice.',
  [('The kitchen', 'A range like a furnace, a row of pans black as the Ankh and a stock pot that has been topped up, not emptied, since before your time.'),
   ('The tables', 'Bare boards, scrubbed with sand. Each has a salt pot, a bottle of something brown and a history.'),
   ('The tea urn', 'It hisses at the hatch. The tea is the colour of a brick and will hold a spoon upright for some seconds.'),
   ('The benches', 'By the door, for those who need to sit down before the walk home. Harga considers this a compliment.')]),
 ('singing-hippos', 'The Singing Hippos', 'hippos-landlord', 'the landlord',
  'Welcome to the Hippos! Clean glasses, honest measure and no singing before nine. After nine I can\u2019t promise anything. The Yard\u2019s only across the way, so mind who you insult.',
  [('The brass rail', 'Polished daily. The pumps have little china hippos for handles, and every one has had an ear glued back on.'),
   ('The window seat', 'The best seat in the house, with a view straight across the Yard to the Watch House door. Sergeants have been known to supervise from here.'),
   ('The skittle alley', 'Nine pins, a worn lane and a chalk tally. The lane slopes a little to the left. Regulars call this local knowledge.'),
   ('The yard door', 'Out to the barrels and the privy. Bolted from the inside after dark, which has disappointed several people leaving in a hurry.')]),
 ('butchers-eagle', 'The Butcher\u2019s Eagle', 'eagle-landlord', 'the landlord',
  'Drovers drink first and count after, which is why I count first. You’ll be Watch. Wipe your boots, it’s a respectable house, apart from the floor.',
  [('The serving hatch', 'Beer comes through it and money goes back. A barrel beside it holds the drovers\u2019 sticks, each one notched by its owner.'),
   ('The first stall', 'High-backed settles make a little wooden room of each table. Deals for whole herds are shaken on in these, and argued about in the next one along.'),
   ('The tally board', 'Columns of chalk strokes, five-barred like gates. Nobody but the drovers can read it, and they do not always agree.'),
   ('The hearth', 'Big enough to roast an ox, and on market days it does. The spit is turned by whoever lost the last bet.')]),
 ('curry-gardens', 'The Curry Gardens', 'curry-cook', 'the cook',
  'You want it hot, Watch-hot or Klatchian-hot? Watch-hot is what you say you want. Klatchian-hot is what I eat. There is a bucket of water by the door. It does not help.',
  [('The cushion table', 'Low, brass-topped and ringed with cushions. Sitting down is easy. Getting up after the meal is a matter for you and your knees.'),
   ('The brass lamps', 'Pierced brass, throwing stars on the ceiling. The little hearth under them keeps a pot of something dark and patient.'),
   ('The kitchen arch', 'The smell comes through here first, and the heat a moment after. Strings of chillies hang like warnings.'),
   ('The clay ovens', 'Two of them, out in the yard, glowing at the mouth. Bread goes in flat and comes out in the time it takes to say so.')]),
 ('biers', 'Biers', 'biers-barman', 'Igor',
  'Good evening, thur. We therve everyone here, and one or two thingth that are not, thtrictly, anyone. The uthual? Ah. You are new. You have not got a uthual yet.',
  [('The stairs', 'Down from the street, worn in the middle. Some of the regulars do not use them. Some of the regulars do not need the door.'),
   ('The bar', 'A stone lid from something old and important, laid flat and polished. The bottles behind it are colours drinks should not be.'),
   ('The booths', 'Shaped a little like coffins, which the customers find restful. The cushions are very good. Some of them have been sat on for centuries.'),
   ('The fireside', 'A warm alcove, a rug, and a very large bowl with a name on it that has been tactfully turned to the wall.')]),
 ('boffo-joke-shop', 'Boffo Novelty and Joke Emporium', 'boffo-shopkeeper', 'the shopkeeper',
  'Forty years I have sold laughter, officer. Whoopee cushions. Dribble glasses. Custard, in season. I have never seen what people find funny in it. Do not shake my hand, it is for sale.',
  [('The false noses', 'A whole wall of them, in every size and one or two colours not found on people. Above hang the pointy hats, sold separately from the warts.'),
   ('The mask island', 'Grinning, weeping, snarling, all with empty eyes. You have the feeling of being watched by a crowd that is not there.'),
   ('The costume rack', 'A wizard, a pirate, half a horse and a watchman. The watchman costume is rather better kept than your uniform.'),
   ('The workbench', 'A half-painted mask on a stand, one side laughing already and the other still plain. The brush is wet.')]),
 ('royal-art-museum', 'Royal Art Museum', 'museum-guard', 'the attendant',
  'No touching, no leaning, no breathing on the varnish. The big one\u2019s gone, yes. Everyone asks. It was fifty feet long and somebody walked out with it. I only looked away to blink.',
  [('The gallery wall', 'Landscapes with cows, portraits of people who paid to look thinner, and one painting of a bowl of fruit that nobody has ever liked.'),
   ('The seated statue', 'A marble thinker on a plinth, chin on fist. Somebody has left a toffee wrapper in his other hand.'),
   ('The rotunda statue', 'A hero with a sword and very few clothes. The label has been removed, and nobody now remembers what he was a hero of.'),
   ('The empty frame', 'Enormous, gilt and holding nothing but wall. A rope keeps you back from it, as if the absence might be damaged.')]),
 ('dragon-sanctuary', 'Sunshine Sanctuary for Sick Dragons', 'dragon-keeper', 'the keeper',
  'Mind the third pen, he\u2019s got a cough, and when they cough you want to be somewhere else. Don\u2019t pat anything. They like it, and then they get excited, and then we need a new wall.',
  [('The visitors\u2019 book', 'Signed by a good many ladies and one or two brave gentlemen. Several pages are singed at the edge.'),
   ('The first pen', 'Clean straw, a scorched back wall and a small heap of coal with tooth marks. The occupant is out, or asleep, or was.'),
   ('The water buckets', 'One by every pen and two spare. They are not for the dragons to drink.'),
   ('The last pens', 'The brickwork here is newer than the rest. There is a neat patch in the roof too, about the size of a small explosion.')]),
 ('crumleys', 'Crumley\u2019s', 'clerk-woman', 'the assistant',
  'Good day, officer. Gloves and ribbons to your left, china straight on, hats beyond, toys by the stair. Cash goes up the wire and change comes down. Nothing in this shop walks out by itself.',
  [('The hat island', 'Hats on stands at every height, like a crowd with no people under it. One has a whole stuffed bird, and the bird looks embarrassed.'),
   ('Gloves and ribbons', 'Drawers within drawers, each with a brass label holder and no label. The assistants know them all by the sound they make.'),
   ('The china island', 'Tea services stacked in towers. A small card with a drawing of an elbow and a cross through it stands on the counter.'),
   ('The toy island', 'Wooden animals two by two, a fort, a drum. The good ones are on the top shelf, where children can see them and not reach.')]),
 ('university-great-hall', 'Unseen University', 'university-bledlow', 'the bledlow',
  'Visitors by appointment, tradesmen by the back, Watch by sufferance. Don’t touch the food, it’s been counted. Don’t touch the wizards, they’ve been fed.',
  [('The organ', 'More pipes than a brewery and a stop marked with a small skull. It has not been played since the incident. The incident has its own plaque.'),
   ('The high table', 'Set for nine courses on a dais, so the senior wizards can be seen to be eating. The chairs are reinforced.'),
   ('The long benches', 'Worn into shallow dips by generations of students. The dips are deepest nearest the kitchen door.'),
   ('The dish trolley', 'Silver covers the size of shields. One is rattling very slightly, and the others have moved away from it.')]),
 ('ramkin-house', 'Ramkin House', 'ramkin-butler', 'Willikins',
  'His Grace is not at home, which is to say he is at work. Her Ladyship is with the dragons. You may wait in the hall. You may not wait on the good rug.',
  [('The hall armour', 'A suit of armour holding, with great dignity, an umbrella stand of scorched iron. Everything in this hall has been singed at least once.'),
   ('The tea table', 'Sofas that have kept the shape of a great many aunts, and a tea table laid for two with one cup already gone cold.'),
   ('The globe', 'A library globe with the hub at the top. Somebody has stuck a small pin in Ankh-Morpork and a much smaller one where a husband ought to be on holiday.'),
   ('The paperwork desk', 'Watch reports in drifts, each one signed and most of them swearing. A cigar has burned a neat groove in the edge of the desk.')]),
 ('lady-sybil-hospital', 'Lady Sybil Free Hospital', 'hospital-doctor', 'the doctor',
  'Is it bleeding, broken or on fire? No? Then you can wait. If it is all three, you’re a watchman and you know where the bandages are. Wash your hands. Yes, again.',
  [('The ward screens', 'Clean linen on iron frames. Behind them somebody is snoring with the steady contentment of the recently stitched.'),
   ('The bedside aisle', 'Every bed made with corners you could cut cheese on. A chart hangs at the foot of each, written in a hand that for once can be read.'),
   ('The dispensary counter', 'Marble, brass scales and rows of brown bottles. The labels are pictures: a stomach, a head, a foot. Nobody here assumes you can read.'),
   ('The sink', 'Scrubbed white, with a bar of yellow soap worn to a sliver. A row of clean coats hangs beside it, like doctors with the doctors taken out.')]),
 ('the-tanty', 'The Tanty', 'tanty-warder', 'the warder',
  'Come to see one of ours, sir? They’re all in. They generally are. Mind the yard, it’s been swept. We like to keep it nice for them as only sees it the once.',
  [('The old platform', 'Timber steps up to a platform that is kept freshly painted. It is the best-maintained thing in the prison.'),
   ('The yard drain', 'An iron grating in the middle of the yard. Over the years a good many spoons have gone down it, an inch of tunnel at a time.'),
   ('The first cell', 'A cot, a bucket and a calendar scratched on the wall. Whoever kept it stopped counting some way short of the end.'),
   ('The second cell', 'Swept and empty, with the door stood open. In the Tanty an open door is the most unsettling thing there is.')]),
 ('temple-of-blind-io', 'Temple of Blind Io', 'priest-of-io', 'the priest',
  'Io sees all, my son, which is a comfort to some and a great worry to others. The plate is by the door. He sees that too.',
  [('The altar', 'Loaves, coins, a chicken that is taking no part in proceedings. The offerings are collected at dusk, for the god, by the priests.'),
   ('The low benches', 'Hard on purpose. A comfortable worshipper, the priests hold, is one who has stopped paying attention.'),
   ('The great statue', 'Robed and stern, the face smooth where eyes should be. The eyes are carved round the plinth instead, and they seem to follow you. Several do.'),
   ('The far pillars', 'Thick as old trees and holding up a dome you could lose a small temple in. One has a tide-mark of candle smoke at head height.')]),
 ('hobsons-livery-stable', 'Hobson’s Livery Stable', 'stable-hand', 'the stable lad',
  'Mr Hobson says you can have any horse you like as long as it’s the one nearest the door. That one bites. They all bite, but that one means it.',
  [('The tack room', 'Saddles on pegs, harness in loops, and a smell of leather and neatsfoot oil strong enough to lean on.'),
   ('The hay hoist', 'A rope, a hook and a trapdoor in every floor above. Bales go up and other things come down, and you learn not to stand under it.'),
   ('The stalls', 'Half-doors down both sides, each with a number and a chewed top edge. Something behind one of them shifts its weight and breathes at you.'),
   ('The ramp', 'It goes up and round and up again, floor after floor of horses. Nobody is sure how many floors. Mr Hobson charges for all of them.')]),
 ('inquirer-office', 'The Ankh-Morpork Inquirer', 'inquirer-hack', 'the newsman',
  'The Watch! Marvellous. ‘Copper Tells All.’ You haven’t told me anything? Doesn’t matter, I’ve already written it. Did the woman really give birth to a cobra? She did now.',
  [('The picture proofs', 'A wall of them: a two-headed calf, a rain of soup, a man who is his own uncle. The sorting desk below is labelled only with exclamation marks.'),
   ('The speaking tube', 'It runs down to the press and up to the proprietor. The writers shout facts down it and the proprietor shouts better ones back.'),
   ('The hand press', 'Smaller and louder than the one across the street. It prints in a great hurry, as if afraid the story will be checked.'),
   ('The locked cupboard', 'A stout cupboard with a new padlock, and beside it a dog basket with nobody in it. A label on the cupboard reads, in a drawing, ‘lawyers’.')]),
 ('burleigh-and-stronginthearm', 'Burleigh & Stronginthearm', 'weaponsmith', 'Mr Stronginthearm',
  'A Watch crossbow? Standard issue, three dollars, pulls to the left. For eleven I can sell you one that goes where you point it. For fifty, one that goes where you meant.',
  [('The range targets', 'Straw butts at the end of a long, narrow alley. The bull is shot to rags. So, rather worryingly, is a patch of wall a yard to the left.'),
   ('The firing bench', 'A bench with a vice for testing the pull, and a tally of bolts loosed today. The tally is in fives. There are a great many fives.'),
   ('The glass counter', 'Triggers, sights and little brass oil cans, laid out on velvet like jewellery. The ledger beside them is chained to the counter.'),
   ('The sword display', 'Blades on a velvet wall, from gentleman’s smallsword to something a troll might use as a toothpick. Chairs are provided for those who need to sit down after the prices.')]),
 ('teemer-and-spools', 'Teemer & Spools', 'teemer-printer', 'the master printer',
  'Mind the sheets, they are wet and they are worth more than you are. No offence. They are worth more than I am. That is the whole trouble with printing things people want.',
  [('The sample books', 'Fat books of letterheads, invitations and stamps, every page perfect. The office smells of gum and good paper.'),
   ('The first press', 'It prints so finely you could count the hairs on a portrait. The sheets drying above it are worth more than the press.'),
   ('The second press', 'A trolley of blank reams waits beside it, each ream counted, sealed and signed for. Paper here is watched like gold.'),
   ('The strong room', 'A barred door at the back with two locks and no keyhole on this side. What they print in there, they do not put in the sample books.')]),
 ('bearhuggers-distillery', 'Bearhugger’s Distillery', 'distillery-cooper', 'the cellarman',
  'Every cask chalked, weighed and written down, and every one tasted, for quality. It is a hard job but I am not a well man and I do not complain. Mind the step. There is no step.',
  [('The copper stills', 'Two of them, tall as a house, with swan necks and a tangle of pipe that seems to have been fitted by someone who had been sampling.'),
   ('The mash tun', 'It bubbles to itself above a furnace door. The smell would stun a horse. The men who work here no longer notice it, or much else.'),
   ('The tasting table', 'One table, one glass. The glass is very small and very clean, and the mark it has left on the wood is very old.'),
   ('The barrel store', 'Racked three high and chalked with years. The oldest are at the back, in the dark, getting better and more dangerous.')]),
 ('pork-futures-warehouse', 'Pork Futures Warehouse', 'pork-clerk', 'the clerk',
  'Sh-shut the door. Forty years I have kept these books and I have never once been warm. It is all there, officer. Or it will be. That is rather the point of it.',
  [('The tarped crates', 'Stencilled, roped and furred with frost. Whatever is inside was packed before it was strictly speaking there to pack.'),
   ('The far rail', 'Sides of pork on hooks, and you can see the wall through them. They have been bought and sold a dozen times and have yet to be pigs.'),
   ('The near rail', 'Rime on every hook. The cold does not come from ice. It comes from all that pork waiting, very hard, to happen.'),
   ('The glass office', 'A stove, a ledger and a coat heavy enough to stand up alone. The ledger is ruled for pigs received, pigs owed and pigs pending.')]),
 ('tower-of-art', 'The Tower of Art', 'student-wizard', 'a student',
  'Eight thousand, eight hundred and eighty-eight steps, they say. I got to forty and had my lunch. Nobody counts past the first landing, they only say they do.',
  [('The picnic', 'A cloth, half a pie and a bottle, abandoned on the flags. Whoever it belonged to went up for the view and has not been seen since breakfast.'),
   ('The rope and bucket', 'A rope goes up into the dark further than a rope should. The bucket at the bottom has a nest in it.'),
   ('The stair', 'The first turn of it, worn into a groove by a few thousand years of wizards who wished they had not started.'),
   ('The desk', 'A porter’s desk nobody has sat at in a century. Names are scratched in the stone beside it, some of them in letters that are no longer used.')]),
 ('gong-tower', 'The Gong Tower', 'scholar', 'the gong-keeper',
  'I strike the hours by the candle, and the candle is right because I say so. If the city wanted the real time it should not have bought a gong.',
  [('The time candle', 'Marked off in hours down its length. It is burning a little faster than it ought, so in this part of the city it is always slightly later.'),
   ('The gong', 'Bronze, taller than a man, with a dent in the middle the exact shape of noon.'),
   ('The cot', 'Made up tight as a drum. The keeper sleeps in snatches of fifty-nine minutes.'),
   ('The kettle', 'It sings when it boils, on a note a shade under the gong’s. The keeper finds this disrespectful and keeps the lid off.')]),
 ('leonards-old-workshop', 'Leonard of Quirm’s Old Workshop', '', '', '',
  [('The sheeted machines', 'Shapes under dust sheets: a wheel, a crank, something with too many arms. The dust has been disturbed on one, by someone who then thought better of it.'),
   ('The gear bench', 'Cogs sorted by size down to ones you would need tweezers and a calm mind to pick up. A half-built thing sits among them, plainly meant to peel something.'),
   ('The flying thing', 'Hung from the rafters, all struts and stretched skin, with one wing. The other wing is said to be somewhere over the river.'),
   ('The drawings', 'Pinned to the wall in dozens, in a hand that runs backwards. In the margin of every one is the same small sketch of a cup of tea.')]),
 ('temple-of-offler', 'The Temple of Offler', 'priest-of-io', 'the priest',
  'The god takes the smell of the sausages, my son. What is left over is, regrettably, only sausage, and it would be wasteful to let it go cold.',
  [('The statue', 'Offler the Crocodile God, six arms and a great many teeth. The teeth have been polished by generations of birds who are, theologically, his dentists.'),
   ('The sausage altar', 'A grille over hot coals, and a column of fragrant smoke going up to heaven. The priests on this duty are noticeably stouter than the others.'),
   ('The pillar', 'Carved with crocodiles nose to tail all the way up. At about hand height they have been rubbed smooth for luck.'),
   ('The side chapel', 'Small, dim and full of offering bowls. Most hold coins. One holds a single, very good sausage, with a note.')]),
 ('dolly-sisters-watch-house', 'Dolly Sisters Watch House', 'watchman-beat', 'the desk constable',
  'Quiet? It’s Dolly Sisters. We had a lost dog Tuesday and we’re still writing it up. Sign the book, mind the stove, and don’t wake the cells.',
  [('The front desk', 'An occurrence book open at today, with one entry: “Nothing, again.” The pen is on a string. The string has been chewed.'),
   ('The left cell', 'Door open, blanket folded. A regular’s name is chalked over the bunk, with his preferred nights.'),
   ('The right cell', 'Door open, and a truncheon rack and a row of capes hung inside it to dry, there being nowhere else.'),
   ('The stove', 'Black, hot and crowned with a kettle. The notice board beside it holds a great many papers, all of them blank side out.')]),
 ('cockbill-street-house', 'Cockbill Street', 'townswoman', 'the householder',
  'You’ll wipe your feet. We’ve not got much in Cockbill Street but what we’ve got is clean, and it’s paid for, and nobody here has ever owed a penny or asked for one.',
  [('The bed', 'Behind a curtain, made up square with a darned quilt. The darns are neater than the quilt ever was.'),
   ('The dresser', 'Three plates, set on edge like trophies. They are for best. Best has not come yet but the plates are ready.'),
   ('The range', 'Blackleaded till it shines, with a very small fire in it. The coal scuttle beside it is counted out by the lump.'),
   ('The scullery', 'A stone sink, a scrubbing brush worn to a stump and a doorstep you could eat your dinner off, if you had one.')]),
 ('hide-park-boathouse', 'The Boathouse', 'docker', 'the boatman',
  'Tuppence the half hour, and you bring back both oars. You’d be surprised. Mostly it’s courting couples, and they’d not notice if the boat came back without them.',
  [('The boat racks', 'Rowing boats stacked keel up, each with a number and a name. Number seven is called Mabel and is said to pull to the left.'),
   ('The ticket hatch', 'A brass grille, a roll of tickets and a tin for the tuppences. The tin has been nailed down.'),
   ('The slip', 'A boat sits half in the water on greased timbers. The lake laps at it, green and patient.'),
   ('The oars', 'Stood in a row along the wall like pikes in an armoury, and counted twice a day.')]),
 ('clacks-tower', 'Clacks Tower', 'young-citizen', 'the operator',
  'Don’t touch the levers. Don’t breathe on the levers. There’s a message halfway across the continent that’s got to go through this room and it’s not waiting for a copper.',
  [('The ladder', 'Up through a hatch to the shutters, with the rungs worn hollow. A coil of rope and a sack of spare parts wait at the foot.'),
   ('The lever bank', 'A frame of handles, each one working a shutter overhead. The operators play them like an organ, and curse like one too.'),
   ('The stool', 'Worn to a shine by a great many anxious nights. The mugs beside it are numbered so nobody drinks the wrong tea in the dark.'),
   ('The code book', 'Open on its slope, columns of signals in a tight hand. Some pages are thumbed black. Those are the ones that mean trouble.')]),
 ('music-shop', 'Music Shop', 'guild-musicians-clerk', 'the instrument seller',
  'Look, by all means. Touch, if you must. Play, and I shall need to see your Guild card, and so will the gentlemen from the Guild, who are quicker than the Watch and not nearly so kind.',
  [('The drums', 'Stacked by size, the smallest on top. It has been tested by every child who ever came in, and shows it.'),
   ('The lutes and fiddles', 'A row on pegs along the wall, bellies glowing. Each has a ticket with a price and, underneath in smaller writing, the price for people who can actually play.'),
   ('The harp', 'Taller than you and gilded, standing in the bay window where the street can see it. It hums very faintly when a cart goes by, as if it were thinking of joining in.'),
   ('The luthier’s bench', 'Something with half its strings lies open under a lamp, beside a pot of glue. Brass horns hang above, waiting for somebody with the breath for them.')]),
 ('pet-shop', 'Pet Shop', 'dragon-keeper', 'the pet seller',
  'Everything in here is healthy, friendly and house-trained, officer, and I will thank you not to put your finger in that one. Or that one. Best keep your hands in your pockets, really.',
  [('The bird cages', 'Stacked to the ceiling and all talking at once. A blue one near the top has learned to do the Watch bell, and does it whenever a watchman comes in.'),
   ('The tank', 'Green water, weed, and a fish that is mostly jaw. The glass has a notice shape pasted on it and a set of tooth marks beside that.'),
   ('The baskets and the parrot', 'Kittens asleep in a heap, sacks of seed, and a red parrot on a perch watching the kittens the way a landlord watches lodgers.'),
   ('The iron pen', 'A small swamp dragon dozes behind bars, hiccuping. The wall above is scorched black in a pattern that says it does this often.')]),
 ('florist', 'Florist', 'townswoman', 'the florist',
  'Weddings on the left, funerals on the right, and "I am very sorry and it will not happen again" straight ahead. Which is it? You have the look of straight ahead.',
  # the compact room (#301): green dots left to right are the potting bench, the slab, the wreaths, the buckets
  [('The potting room', 'A bench of pots, a watering can and trays of seedlings under the window. Somebody talks to them. You can tell by how well they are doing.'),
   ('The counter', 'A cold slate slab with ribbon on reels and a bell. A made-up posy waits to be collected by someone who is, by the look of the ribbon, in a great deal of trouble.'),
   ('The wreaths', 'Hung on the wall in three sizes. The middle size is the popular one: big enough to show respect, small enough to carry on a cart.'),
   ('The cut flowers', 'Buckets on stepped stands, lilies to violets, standing in water so cold it hurts to look at. The floor is wet and always will be.')]),
 ('barber', 'Barber', 'drawings-man', 'the barber',
  'Short back and sides, or the shave? Sit down, sit down. A man in a chair with a razor at his throat tells you everything, officer. You should try it at the Yard.',
  [('The waiting bench', 'Worn leather and a pile of old newspapers gone soft at the corners. Men wait here for an hour to hear ten minutes of news.'),
   ('The shelf of bottles', 'Tonics, pomades and something green that promises hair. The barber is bald, which he says is honest advertising.'),
   ('The chairs', 'Two great red chairs that tip back, facing two mirrors. The floor round them is a drift of every colour of hair in the city.'),
   ('The copper', 'A hot-towel copper, polished like a helmet and steaming gently. The folded towels on top are the cleanest things in the street.')]),
 ('wine-merchant', 'Wine Merchant', 'p3_human_02', 'the wine merchant',
  'Mind the steps, it is cool down here for a reason. We do not sell by the mug, officer. We sell by the dozen, to people who send a servant. But you may certainly look.',
  [('The barrels', 'Great tuns on their sides, chalked with years and vineyards. One at the end is tapped and has a small cup on a chain, for the trade.'),
   ('The tasting table', 'A bottle open, three glasses poured and a bowl for spitting in. Nobody in Ankh-Morpork has ever been known to use the bowl.'),
   ('The bottle racks', 'Hundreds of necks laid in rows under the arches, dusty at the top where the good ones are and the short customers cannot reach.'),
   ('The ledger desk', 'A slope, a pen and a book of who owes what. By the size of the book, the better the street, the slower it pays.')]),
 ('goldsmith', 'Goldsmith', 'dwarf', 'the goldsmith',
  'Good gold, officer. Dwarf-worked and weighed in front of you. You will forgive the bars. It is not that I do not trust the Watch. It is that I do not trust anybody.',
  [('The rings', 'A glass case of rings on dark cloth. Each has a tiny ticket turned face down, so that you have to ask, and so that he can watch you ask.'),
   ('The barred hatch', 'Through the grille you can see the bench: a small furnace glowing, a pair of scales, and a draw-plate for pulling wire finer than hair.'),
   ('The chains', 'Gold chain by the yard and a few made pieces. A mayoral sort of chain sits in the middle, waiting for a city that can afford a mayor.'),
   ('The strongbox', 'Iron, studded and bolted through the floor into something underneath. The lock has three keyholes and, they say, only one of them is real.')]),
 ('outfitter', 'Gentlemen’s Outfitter', 'p3_human_01', 'the tailor',
  'Good afternoon, officer. Measure twice, cut once, and never ask a gentleman his waist. Is this about a coat? It is usually about a coat.',
  [('The shelves', 'Bolts of good wool, folded by colour, and a dummy in a waistcoat that fits it better than it will fit any customer.'),
   ('The counter', 'Shirts in tissue, collars in boxes and a ledger of who has paid. The second list is shorter.'),
   ('The mirror', 'Tall, oval and very kind. Every gentleman who stands in front of it looks two inches taller and a stone lighter.'),
   ('The window', 'A long coat on a stand, the sort a man wears to look respectable on a cold night. There is a ticket on it. You do not look at the price.')]),
 ('engraver', 'Engraver', 'teemer-printer', 'the engraver',
  'Mind the plates, they bruise if you look at them hard. Visiting cards, bookplates, the odd brass nameplate. What can I cut for the Watch?',
  [('The bench', 'A loupe, a row of burins and a copper plate half cut with a vine leaf. One slip and it is a different leaf.'),
   ('The plates', 'Copper plates on the counter, polished till they look wet. Each one is a picture back to front, waiting for ink.'),
   ('The window seat', 'A bench under the good light, with a folded cloth. The best work in this street is done here at noon and nowhere else.'),
   ('The press', 'A small hand press with a sheet still on the bed. Good black ink, the kind that does not smudge, and smells of it.')]),
 ('apothecary', 'Apothecary', 'apothecary', 'the apothecary',
  'If it is for a cough, left. If it is for a headache, right. If it is for a husband, I shall need to ask some questions first.',
  [('The jars', 'Shelves of stoppered jars, books on the top shelf and an hourglass. Every jar has a label in a hand only one man can read.'),
   ('The drawers', 'A hundred small drawers and a counter with scales and a mortar. The smell is lavender on top and something much older underneath.'),
   ('The great bottles', 'Glass carboys of amber, blue and red in the window, lit by the day behind them. They are not for sale. They are for the window.'),
   ('The still', 'A little copper still on a desk, ticking as it cools. Whatever comes out of it is, the apothecary says, medicinal.')]),
 ('bookbinder', 'Bookbinder', 'upper-room-stationer', 'the bookbinder',
  'Come in, come in. Shut the door, the glue sets if there is a draught. Are you here about a book, or are you here about a book that somebody would rather was not bound?',
  [('The press', 'A screw press with a stack of new books squeezed flat in it, so the boards dry true.'),
   ('The case', 'A glass case of finished work in red and plum leather, gilt on the spines. The best one is a book of sermons. Nobody has opened it.'),
   ('The sewing frame', 'Sections of paper hanging on cords, stitched one at a time. It is slow, and the binder is proud that it is slow.'),
   ('The glue pot', 'A pot on a little stove, keeping warm. It smells of hoof and patience.')]),
 # #393 batch 2 (#463-#468): six more shops get rooms of their own. Green dots left to right.
 ('scrivener', 'Public Scrivener', 'guild-lawyers-clerk', 'the scrivener',
  'Letters written, read and answered, a penny a page. Love letters are extra, on account of the spelling having to be better.',
  [('The bench', 'A bench for customers, worn smooth. People sit here with their caps in their hands and say “Dear Mum”, and then nothing for a long time.'),
   ('The rack', 'Pigeonholes of letters waiting to be called for, each tied with string and a name. Some have been waiting a long while.'),
   ('The desk', 'A sloping desk, a sand-shaker and three good pens. The scrivener writes fast and never looks at the page.'),
   ('The window', 'A window on Quilldaisy Street with the best light in the room. Every word written in here was written in it.')]),
 ('milliner', 'Milliner', 'seamstress', 'the milliner',
  'Hats for every head, officer, except yours, which the city has already spoken for. A pity. You have the brow for a feather.',
  [('The hats', 'Hats on stands at head height, so the room seems full of very quiet ladies.'),
   ('The ribbons', 'Reels of ribbon in every colour, and a pair of scissors that has never cut anything else.'),
   ('The feathers', 'Feathers in a tall jar: ostrich, peacock, and something green that no bird in Ankh-Morpork will admit to.'),
   ('The mirror', 'A long mirror, tilted kindly. Nobody has ever looked bad in a hat in this mirror. Outside is another matter.')]),
 ('wigmaker', 'Wigmaker', 'p3_human_01', 'the wigmaker',
  'Wigs for the bench, the bar, the stage and the bald. Discretion included. I have never seen your head, and you have never seen mine.',
  [('The stove', 'A little stove with curling tongs warming on top. The room smells of hot hair and lavender.'),
   ('The booth', 'A powdering booth with a curtain, for putting white powder on a wig without putting it on the customer. Mostly.'),
   ('The hanks', 'Hanks of hair hung up to dry, sorted by colour. You decide not to ask where it comes from. The wigmaker decides not to say.'),
   ('The wigs', 'Wigs on wooden heads in a row: a judge, a barrister, and one very large one for a soprano who is no longer allowed in the Opera.')]),
 ('chandler', 'Ship’s Chandler', 'ship-chandler', 'the chandler',
  'Rope, tar, lamps and ship’s biscuit. If it floats, or ought to, I sell something for it.',
  [('The ropes', 'Coils of rope by the fathom, hemp and manila, and a smell of tar that stays in your clothes for a week.'),
   ('The lanterns', 'Ship’s lanterns, brass and tin, with thick glass for weather. A Watchman could do worse on a wet night.'),
   ('The compass', 'A compass in a brass bowl, the needle steady. It points north, which on the Ankh is mostly a matter of opinion.'),
   ('The oilskins', 'Oilskins and sou’westers on pegs, stiff with wax. They keep out the rain and, the chandler says, most of the river.')]),
 ('costumier', 'Theatrical Costumier', 'guild-musicians-clerk', 'the costumier',
  'Kings, beggars and swamp dragons, officer, all hired by the night. The Opera is very hard on its kings.',
  [('The rack', 'A rack of costumes: a cardinal, a pirate and three shepherdesses. The shepherdesses have seen hard use.'),
   ('The cutting table', 'Chalk, pins and half a doublet. The other half is on an actor somewhere, being a very short prince.'),
   ('The dragon', 'A dragon costume for two, green and gold, its head on a stand. The back half has a small window and a note: “Mind the steps”.'),
   ('The crown', 'A crown of painted tin and glass jewels beside a long mirror. Every actor who tries it on stands a little straighter. So do Watchmen.')]),
 ('candle-maker', 'Candle Maker', 'cooper', 'the candle-maker',
  'Tallow for kitchens, beeswax for temples, and for the Street of Small Gods, candles in every colour a god has ever asked for. Some of them are very particular.',
  [('The wick', 'Spools of wick and a twisting frame. The candle-maker can tell a bad wick by the smell when it burns, and so, eventually, can everybody.'),
   ('The dipping frame', 'A frame hung with candles half made, dipped and dipped again, one thin layer at a time.'),
   ('The vat', 'A vat of warm tallow with a skin on top. It smells of sheep, which is where it came from.'),
   ('The candles', 'Candles by the bundle, plain and coloured, and a few black ones on a high shelf, sold only to people who can say what they are for.')]),
 # #435 (#439-#443, #446, #448, #449): eight shops get rooms of their own. Green dots left to right.
 ('undertaker', 'Undertaker', 'opening-clerk', 'the undertaker',
  'Do come in. Mind the step. People are inclined to trip in here, and then of course they are very nearly in the right place.',
  [('The ledger', 'A long black ledger of names and dates in a beautiful hand. The last column is headed “Paid”. A good many entries are still waiting.'),
   ('The urn', 'A stone urn in an arched niche, on show. It is a sample. The undertaker is keen that you understand it is a sample.'),
   ('The chairs', 'Two good chairs and a vase of white flowers, for families. The cushions are firm. Nobody has ever wanted to sit comfortably in here.'),
   ('The coffin', 'Best elm under a black cloth, brass handles, on trestles. Nailed down properly, the undertaker says, which in this city is the part people really pay for.')]),
 ('bank-agent', 'Money-Changer', 'opening-trader', 'the money-changer',
  'Dollars, pennies, Genuan crowns, Klatchian rhinu. Since Mister Lipwig’s paper money we even change paper for paper, at a small charge, naturally.',
  [('The bench', 'A long bench for people waiting to be told what their money is worth. It is worn smooth in the middle by a great deal of patience.'),
   ('The strongbox', 'An iron strongbox behind the rail, three locks, with ledgers stacked on top. The ledgers, the agent says, are worth more than the box.'),
   ('The counter', 'A brass grille over the counter with a gap just wide enough for coins and not quite wide enough for a hand. Scales, a loupe and a little bell.'),
   ('The cart', 'A small iron-bound chest on wheels, for taking the day’s money to the Royal Bank. It goes with two large men, and a third large man walking behind.')]),
 ('counting-house', 'Counting House', 'clerk-woman', 'the clerk',
  'Quietly, please, they are adding. Every time somebody speaks a clerk loses his place, and then it is all to do again from the top of the column.',
  [('The ledger desk', 'A desk with a ledger open at a long column of figures. The pen has stopped halfway down. Somebody is about to find a mistake.'),
   ('The abacus', 'A big abacus on the counter, the beads worn bright. Faster than any clerk, the head clerk says, and it never asks for Hogswatch off.'),
   ('The stove', 'An iron stove, lit, with one chair beside it. That is the head clerk’s chair. Everybody else keeps warm by working.'),
   ('The high desks', 'High desks and tall stools by the window, set so that a clerk can neither sit back nor see out.')]),
 ('coffee-house', 'Coffee House', 'tavern-worker', 'the waiter',
  'Klatchian coffee? Small cups. Very small. Trust me on this, officer, and don’t have a second unless you want to see next Tuesday.',
  [('The tables', 'Little round tables and bentwood chairs, close enough to overhear your neighbour. That, the regulars say, is the point of a coffee house.'),
   ('The newspapers', 'The Times and the Inquirer on wooden poles, so nobody walks off with them. The Inquirer is the more read. Nobody admits it.'),
   ('The urn', 'A great copper urn and a grinder on the counter, hissing gently. The smell alone would wake a Watchman off nights.'),
   ('The window seats', 'Seats in the window under the awning, for being seen in. The best one has a view of the square and a wizard asleep in the next chair.')]),
 ('tea-rooms', 'Tea Rooms', 'stab-barmaid', 'the tea-room lady',
  'Table for one, dear? Sit by the window, you look peaky. Tea and a bun, and I shan’t hear a word about paying until you have finished both.',
  [('The lace table', 'A small table with a lace cloth and a little vase of pinks. The cloth is darned in one corner, so neatly you have to look for it.'),
   ('The cake stand', 'A cake stand in the bay window, three tiers high, set where the street can see it. It is the best-dressed thing on Quilldaisy Street.'),
   ('The side table', 'A side table laid ready: cups, saucers and a sugar bowl with tongs. In here, the tongs are used.'),
   ('The bun counter', 'Buns under glass, a teapot in a knitted cosy, and a plate of rock cakes that live up to the name.')]),
 ('fortune-teller', 'Fortune Teller', 'townswoman', 'the fortune teller',
  'I knew you were coming. No, really, I saw you through the window. Sit down, dear. Cross my palm and I shall tell you what you were going to do anyway.',
  [('The shelves', 'Books on dreams, palms and tea leaves, a brass orrery, and a jar with the lid tied on. The books have been read. The jar has not been opened.'),
   ('The table', 'A round table with a crystal ball and the cards laid out in a cross. The top card is the Tower. It is always the Tower. It gets people’s attention.'),
   ('The window', 'Candles and a second crystal ball in the window, for the street. That one is glass. The good one is glass too, but she does not say so.'),
   ('The booth', 'A curtained booth with a fat cat asleep on the cushion. Asked about the future, the cat has never once been wrong. It predicts dinner.')]),
 ('locksmith', 'Locksmith', 'smithy', 'the locksmith',
  'Locks, keys and the springs that go between. If you have lost a key I can make you one. If you have found one, I should like to know whose it is.',
  [('The forge', 'A small forge at the back under a hood, for the iron work. Keys are filed cold. Locks are made hot and then argued with.'),
   ('The bench', 'A bench with a vice, files in a rack and a lock in pieces, the wards laid out in order. Disturb the order and it is another hour.'),
   ('The key wall', 'Keys hanging in rows, big as a hand down to small as a fingernail, each with a paper label. No names, only numbers, and the book with the numbers is locked.'),
   ('The strongboxes', 'Padlocks and strongboxes on the shelves. One is labelled “Unpickable”. Underneath, in smaller writing: “So far”.')]),
 ('ironmonger', 'Dwarf Ironmonger', 'dwarf', 'the ironmonger',
  'Iron by the pound, nails by the hundred, chain by the yard. Dwarf-made, all of it. If it bends, bring it back and I will show you how you bent it.',
  [('The counter', 'A counter hung with chain and hooks, a box of hinges, and scales a dwarf has checked twice and trusted neither time.'),
   ('The nail bins', 'Drawers of nails sorted by size, down to tacks. Every drawer has a rune on it. The runes, the dwarf says, say “nails”.'),
   ('The front display', 'Pans, picks and shovels out in the front arcade where the street can see them. The shovels are human-sized. The picks are not.'),
   ('The anvil', 'An old black anvil in the far nook, polished on top by use. It has a name. The dwarf will not tell you what it is.')]),
 ('law-stationer', 'Law Stationer', 'guild-lawyers-clerk', 'the law stationer',
  'Affidavits, conveyances, writs of every colour. If it wants a seal, a signature and a great deal of waiting, we have the paper for it.',
  # #374 / #452: green dots left to right are the copying desk, the deed boxes, the counter, the tape and wax
  [('The copying desk', 'A clerk’s desk with a fair copy half done, every letter the same height as its neighbour. The ink is the lasting sort. Lawyers like a thing to outlast the client.'),
   ('The deed boxes', 'Black tin deed boxes up to the ceiling, each lettered with a family name in white paint. Some of the families have died out. The boxes have not.'),
   ('The counter', 'Printed forms in neat stacks: wills, leases, bills of sale, and a form for objecting to other forms. Every one has a space marked “Seal of the issuing office”.'),
   ('The tape and wax', 'Reels of pink tape and sticks of red sealing wax. The tape ties the bundle, and the wax tells you nobody has untied it. That is the theory.')]),
 ('engraver-back', 'The Engraver’s Back Room', 'mark-ledgsay', 'the young printer',
  'He does not stop working when you come in. “Engraver said there was a copper asking.”',
  [('The plates', 'Copper plates laid out to dry, each a seal cut back to front. The little key on the corner is cut backwards, the way only a careful hand would do it.'),
   ('The ink bench', 'Good black ink, the kind that does not smudge, rolled out thin on a slab. The same smell as the clerk’s pads.'),
   ('The proof', 'A half-printed sheet of permits, still wet: the city’s own seal, a dozen to a sheet, ready for somebody to cut and sell.'),
   ('The press', 'A low hand press, warm to the touch. It has been working all night, and it was not printing visiting cards.')]),
 ('shop-cobbler', 'Cobbler', 'cobbler', 'the cobbler',
  'Thin soles cost less today, officer. Good stitched ones won’t have you paying twice by next winter.',
  [('The leather rack', 'Hides rolled like carpets, each chalked with the beast and the year. The thick ones at the bottom are for people who walk for a living.'),
   ('The wall of boots', 'Thin soles beside thick stitched boots. The cheap pair is already curling at the heel.'),
   ('The stitching horse', 'A bench with a wooden jaw to hold the work, and a row of lasts, each one the foot of a customer. One is enormous. It has a name chalked on it and the name is a rock.'),
   ('The window bench', 'Set in the light, where the fine work is done. Awls, wax, thread, and a half-soled boot with the hole still in it for all the street to see.')]),
 ('shop-clockmaker', 'Clockmaker', 'artificer', 'the clockmaker',
  'They are all right, officer. Every one. It is merely that they are each right about a slightly different moment. Please do not lean on the glass.',
  [('The back room', 'Behind a curtain: a bench under a lamp, and a clock in pieces so small that someone has been breathing very carefully.'),
   ('The drawers', 'A hundred little drawers of wheels, springs and screws, none of them labelled. He knows. He would know in the dark.'),
   ('The glass counter', 'Watches laid on velvet, ticking not quite together. Among the tiny tools is an eyeglass on a stand, staring at nothing.'),
   ('The tall clock', 'Taller than a man and slower than one. It strikes the hour a little after everything else, as if it had waited to be sure.')]),
 ('shop-pawnbroker', 'Pawnbroker', 'pawnbroker', 'the pawnbroker',
  'I lend on anything a man can carry in and I never ask where he carried it from. Tickets are a week. After a week it is not yours, it is stock.',
  [('The three balls', 'Brass, hung inside the window where nobody can pinch them. They have been pawned themselves, twice, in hard years.'),
   ('The instruments', 'A row of fiddles, a horn and something with too many strings. Musicians pawn them on Monday and redeem them on Friday, regular as rent.'),
   ('The locked cage', 'The good things: rings, a watch, a set of teeth. The padlock is the most expensive thing in the shop and is not for sale.'),
   ('The ticketed shelves', 'Odds and ends, each with a ticket: a boot, a birdcage, a wooden leg. Somebody, somewhere, is hopping and hoping.')]),
 ('shop-tavern', 'Taproom', 'tavern-worker', 'the tapster',
  'Beer, strong beer, or the one we don’t name. Watch drinks at the end of the bar where I can see it. No offence. It is where I can see everybody.',
  [('The snug', 'Through an arch, two benches and a table nobody can overhear. The snug has heard more plans than the Palace and kept them better.'),
   ('The barrels', 'Racked behind the bar and chalked. The one on the end is turned to the wall, which is what you do with a barrel you are ashamed of.'),
   ('The bar', 'Long, scarred and wiped with the same cloth since the old king. The pumps have handles worn to the shape of one hand.'),
   ('The fireside', 'A settle black with age and a fire that has not been let out in forty years. The dartboard beside it has no numbers. Everyone knows what they are.')]),
 ('shop-bakery', 'Bakery', 'guild-bakers-worker', 'the baker',
  'Up at three, officer, same as you lot going home. Bread waits for no man. Mind the trays, and no, there are no ends. People always ask about the ends.',
  [('The oven', 'Brick, and never cold. The long wooden peel leans beside it, scorched black at the blade from a lifetime of going in.'),
   ('The kneading bench', 'A trough worn into a smooth hollow by forty years of fists. The dough in it is having a rest, which is more than the baker gets.'),
   ('The counter', 'Brass scales and a set of weights. The Guild checks them twice a year, and the baker checks the Guild’s weights right back.'),
   ('The bread racks', 'Loaves on the slant so the street can see them: long, round, plaited, and one very small hard one at the end for dwarf customers.')]),
 ('shop-stationer', 'J. Ledgsay, Stationer', 'james-ledgsay', 'Mr Ledgsay',
  'Good paper, honest ink, officer. Bring me anything you are not sure of and I will look at it for nothing. A city runs on paper; somebody ought to make sure it is the right paper.',
  [('The display case', 'Sealing wax in every red the city allows, seal-stamps standing in a row like little soldiers, and one letter sealed so neatly it seems a shame to open it.'),
   ('The pigeonholes', 'Paper in every weight from love letter to writ. Each hole is ticketed with a sample, and one sample has been answered.'),
   ('The writing desk', 'For customers, with a pen on a chain. The blotter is a history of the street written backwards.'),
   ('The counter', 'Brass scales for weighing letters, a jar of pencils, and a tray of papers he has checked today, every one marked Genuine in a tidy hand.')]),
 ('shop-fortune', 'Parlour', 'townswoman', 'the fortune teller',
  'I knew you were coming. No, really, I saw you through the window. Sit down, dear. Cross my palm and I shall tell you what you were going to do anyway.',
  [('The jars and charms', 'Dried things, bright things and things in jars that have turned to look at you. The charms are priced. The jars are not for sale and would not want to go.'),
   ('The crystal ball', 'On a round table between two chairs. It shows the room upside down, and you in it, looking as if you had already heard the bad news.'),
   ('The crocodile', 'Stuffed, and hung from the ceiling, as is proper. It has seen a great many futures go by underneath and been right about most of them.'),
   ('The waiting nook', 'A bead curtain, a hard chair and a view of the door. People sit here deciding whether they really want to know.')]),
 ('shop-smithy', 'Smithy', 'smithy', 'the smith',
  'Stand clear of the sparks and say it loud, I’ve the hearing of an anvil. Locks, hinges, shoes and gates. If it’s iron I make it, and if it’s broken iron I say who made it.',
  [('The shoeing bay', 'A hitching rail, a worn patch of floor and a bucket of nails. The rail has been kicked by experts.'),
   ('The forge', 'The fire sits banked and red under the hood, and the bellows breathe by themselves a little after each pull, like something asleep.'),
   ('The anvil', 'Bright on top where the hammer falls and black everywhere else. It rings one note, and the smith can tell the weather by it.'),
   ('The ironwork counter', 'Finished work for sale: hinges, a row of locks, a pair of tongs. Every lock has its key tied on with string, which seems trusting.')]),
 ('shop-craft', 'Workshop', 'young-citizen', 'the journeyman',
  'Master’s out. I can take an order, take a message or take the blame, those being the three things a journeyman is for.',
  [('The stock rack', 'Wood and metal in lengths, sorted by a system of chalk marks. The good stuff is at the bottom, where it is hardest to pinch.'),
   ('The workbench', 'A vice, a row of hand tools worn to the shape of one particular hand, and a job half done under a cloth.'),
   ('The forge', 'Small and banked low. It ticks as it cools, like something thinking.'),
   ('The side shelves', 'Part-made work waiting for its other parts. Each piece has a paper tag with a drawing of the customer’s face.')]),
 ('shop-fine', 'Showroom', 'townswoman', 'the proprietress',
  'Do come in, officer, and do wipe your feet. Everything is priced, nothing is cheap, and the mirror tells the truth, so I would not look in it after a night shift.',
  [('The first stand', 'A velvet stand, empty for the moment. The best piece is always out being admired by someone who cannot afford it.'),
   ('The second stand', 'Another, with a faint ring in the velvet where something heavy and valuable usually sits.'),
   ('The glass counter', 'Polished till it is hard to see. A strongbox squats behind it with the smug look of a thing that knows what it holds.'),
   ('The mirror', 'Tall, in a gilt frame, with a chair set before it for the customer. The chair is very comfortable. People decide to buy things in it.')]),
 ('shop-food', 'Shop', 'produce-vendor', 'the shopkeeper',
  'Fresh today. Well, fresh this week. Fresh in the sense of not actually moving. What can I do you for, officer?',
  [('The marble counter', 'Cold, clean and scarred by generations of knives. Hooks and shelves stand bare behind it, scrubbed for the next delivery.'),
   ('The shop table', 'A scale with brass weights, each weight a little lighter than it says. This is traditional and nobody minds.'),
   ('The chopping block', 'A whole section of tree, hollowed in the middle by years of the same cut in the same place.'),
   ('The kitchen door', 'Flour sacks by the back door, and at the bottom of the door a gap exactly the size of a cat, with a polished edge.')]),
 ('shop-eating-house', 'Eating House', 'tavern-worker', 'the waiter',
  'Sit anywhere. Not there. It’s the stew or the other. The other’s the stew from yesterday. Tea comes with it whether you want it or not.',
  [('The stove', 'It keeps the room warm and the windows running wet. A kettle the colour of a boot sits on top, permanently about to boil.'),
   ('The centre booth', 'High-backed and private. Initials are carved in the table, and one neat hole that might once have been a knife making a point.'),
   ('The second booth', 'A salt pot, a mustard pot and a pot nobody has opened in living memory.'),
   ('The coat stand', 'Hung with identical black coats. The regulars can tell their own by the smell of their own pipe.')]),
 ('shop-dockside', 'Store', 'docker', 'the storeman',
  'If it came off a ship it’s in here, and if it’s in here it’s in the book. Mostly. Mind your head on the nets.',
  [('The cart doors', 'Wide enough for a wagon and scored by a thousand hubs. A cold draught comes under them straight off the river.'),
   ('The first racks', 'Crates stencilled with marks from ports you have never heard of. One is ticking. The storeman says it is a clock. Probably.'),
   ('The stock aisle', 'Barrels in rows you can walk between. The floor is tacky with something that was once inside one of them.'),
   ('The nets', 'Hung from the beams to dry, smelling of tar and tide. Rope lies beneath in coils thick as a man’s arm.')]),
 ('shop-office', 'Office', 'clerk-woman', 'the clerk',
  'Name, business, and which of the three forms. No, not that one. Nobody ever wants that one, and it is the only one we have plenty of.',
  [('The client bench', 'Hard, narrow and set where the draught from the door finds it. Clients who wait here become reasonable quite quickly.'),
   ('The clerk’s desk', 'A high stool, a sloped desk and a ledger with a ribbon in it. The pen is laid exactly parallel to the edge.'),
   ('The safe', 'In the inner room, painted green, with a brass wheel. Whatever the firm is really for is in there.'),
   ('The letter press', 'An iron press for taking copies. Every letter that leaves this office leaves its ghost behind in a book.')]),
 ('vimes-office', 'Commander Vimes’s office', 'commander-vimes', 'Commander Vimes',
  'Sit down. No, stand up, you look more like a copper standing up. Right. Have a look at that.',
  [('The coat stand', 'An old helmet, dented in places that tell stories, hangs over a cape that has seen more rain than any duke ought to. There is a ducal coronet somewhere in the building. It is not here.'),
   ('The desk', 'A scuffed desk, and on it a permit with the wax seal turned to the light, as though somebody wanted you to see it.'),
   ('The window', 'It looks down on the yard: the comings and goings of the Watch, and the gate where the city comes to complain.'),
   ('The in-tray', 'Paperwork, stacked with great care so that it can all be ignored at once.')]),
 ('oblong-office', 'The Oblong Office', 'lord-vetinari', 'Lord Vetinari',
  'Do sit down. The chair is not comfortable. It is not meant to be.',
  [('The bookcase', 'Books, every one of them read, none of them for show. There is a gap where one has been taken down and not yet put back.'),
   ('The chair', 'The chair for visitors. It is hard, and slightly too low, and nobody has ever sat in it for long.'),
   ('The desk', 'Almost nothing on it: a lamp, a pen, and one sheet of paper turned face down.'),
   ('The window', 'The city, all of it, laid out below. From here it looks almost as if it works.')])
]

def depth_map(front_alpha, paint_rgb):
    """For every pixel of the front layer, how far down the picture the thing it belongs to stands.

    The cut-down front walls (whatever has nothing but the black outside beneath it) are always in
    front. Every other piece (an arch, a bar, a pillar, a table) stands on the line under its lowest
    points: the hull strung beneath it, so an arch's span sits on the line between its two feet, and
    where a piece meets the front wall that meeting point is one of its feet."""
    H, W = front_alpha.shape
    out = np.full((H, W), 65535, dtype=np.uint32)
    dark = paint_rgb.sum(axis=2) < 24
    kerb = np.zeros_like(front_alpha)
    for x in range(W):
        col = front_alpha[:, x]
        if not col.any(): continue
        ys = np.where(col)[0]
        bottom = ys.max()
        below = dark[bottom + 1:bottom + 40, x]
        if bottom >= H - 2 or (len(below) and below.mean() > 0.8):
            # the lowest run in this column is front wall
            y = bottom
            while y >= 0 and col[y]: y -= 1
            kerb[y + 1:bottom + 1, x] = True
    rest = front_alpha & ~kerb
    lab, k = ndimage.label(rest, structure=np.ones((3, 3)))
    near_kerb = ndimage.binary_dilation(kerb, iterations=3)
    for i in range(1, k + 1):
        m = lab == i
        if m.sum() < 60:
            continue
        xs_any = np.where(m.any(axis=0))[0]
        pts = []
        for x in xs_any:
            ys = np.where(m[:, x])[0]
            pts.append((x, ys.max()))
        # where the piece joins the front wall, it stands at that join
        touch = m & near_kerb
        if touch.any():
            tx = np.where(touch.any(axis=0))[0]
            for x in tx:
                pts.append((x, np.where(touch[:, x])[0].max()))
        pts.sort()
        # the hull strung underneath (largest y): monotone chain, keeping only turns that bulge downward
        hull = []
        for q in pts:
            while len(hull) >= 2:
                (x1, y1), (x2, y2) = hull[-2], hull[-1]
                if (x2 - x1) * (q[1] - y1) - (y2 - y1) * (q[0] - x1) >= 0: hull.pop()
                else: break
            if hull and hull[-1][0] == q[0]:
                if q[1] > hull[-1][1]: hull[-1] = q
                continue
            hull.append(q)
        hx = np.array([h[0] for h in hull]); hy = np.array([h[1] for h in hull])
        base = np.interp(xs_any, hx, hy)
        for x, b in zip(xs_any, base):
            out[m[:, x], x] = int(min(65534, round(b / H * 65535)))
    img = np.zeros((H, W, 3), dtype=np.uint8)
    img[..., 0] = out >> 8; img[..., 1] = out & 255
    return Image.fromarray(img).resize((W // 2, H // 2), Image.NEAREST)


def dots(mask):
    lab, k = ndimage.label(mask)
    out = []
    for i in range(1, k + 1):
        ys, xs = np.where(lab == i)
        if len(xs) > 200: out.append((float(xs.mean()), float(ys.mean())))
    return sorted(out)

# Keepers moved off the furniture (room picture pixels), from the keeper placement audit (issues #208, #210).
# Look-at spots beyond the four green dots. #391/#394: Mark Ledgsay Senior's portrait in James's own shop (the
# portrait is painted into rooms-v12/shop-stationer.webp). Only "a family portrait" until the story names him.
# Its spot is in front of Ralph's bed (#508), not on it: he lies under the portrait.
EXTRA_SPOTS = {'shop-stationer': [((1195, 635), 'A family portrait',
    'A stern man in a good brown coat, painted with more care than skill. Somebody dusts the frame every day.',
    {'after': 'CW-ST-04', 'after_finding': 'proved', 'title_after': 'Mark Ledgsay Senior', 'look': [round(1270 / 2048, 5), round(399 / 1280, 5)]})]}
KEEPER_AT = {'bucket': (348, 436), 'artificers-workshop': (689.78, 888), 'seamstresses-guild': (1880, 856),
             'shop-food': (760.89, 753.33), 'times': (1875.56, 824), 'treacle-mine-watch-house': (1672, 936), 'trolls-head': (1116.44, 632)}
# Keepers who are not human height (a dwarf is about three quarters).
KEEPER_HEIGHT = {'gimlets': 0.74, 'bucket': 0.9, 'burleigh-and-stronginthearm': 0.74}
# A counter painted on a sheet of its own, drawn between the keeper behind it and the customer in front:
# the picture (same size as the room, same corner) and how far down the room its front edge stands.
COUNTERS = {'bucket': ('art-review/graphics-audit/bucket-bar/lm-bucket-bar-front.webp', 535)}

# Rooms painted in a daylight and a night version, each lit only by what is painted in it (#351-#359, 11 Dec 2026).
# Each pair is a base painting and its foreground (path + '.webp', path + '-front.webp'), same size and outline.
R7, DV = 'art-review/rooms-v7/', 'art-review/rooms-daylight-v1/'
DAYNIGHT = {
    'dolly-sisters-watch-house': (None, DV + 'lm-dolly-sisters-watch-house-night'),   # #430/#433 (#438, #450)
    'the-tanty': (None, DV + 'lm-the-tanty-night'),   # #430/#433 (#438, #450)
    'treacle-mine-watch-house': (None, DV + 'lm-treacle-mine-watch-house-night'),   # #430/#433 (#438, #450)
    'dragon-sanctuary': (None, DV + 'lm-dragon-sanctuary-night'),   # #430/#433 (#438, #450)
    'dwarf-bread-museum': (None, DV + 'lm-dwarf-bread-museum-night'),   # #430/#433 (#438, #450)
    'lady-sybil-hospital': (None, DV + 'lm-lady-sybil-hospital-night'),   # #430/#433 (#438, #450)
    'mrs-cakes': (None, DV + 'lm-mrs-cakes-night'),   # #430/#433 (#438, #450)
    'ramkin-house': (None, DV + 'lm-ramkin-house-night'),   # #430/#433 (#438, #450)
    'royal-art-museum': (None, DV + 'lm-royal-art-museum-night'),   # #430/#433 (#438, #450)
    'seamstresses-guild': (None, DV + 'lm-seamstresses-guild-night'),   # #430/#433 (#438, #450)
    'university-great-hall': (None, DV + 'lm-university-great-hall-night'),   # #430/#433 (#438, #450)
    'shop-bakery': (R7 + 'shop-bakery-daylight', R7 + 'shop-bakery-night'),
    'shop-clockmaker': (R7 + 'shop-clockmaker-daylight', R7 + 'shop-clockmaker-night'),
    'shop-pawnbroker': (R7 + 'shop-pawnbroker-daylight', R7 + 'shop-pawnbroker-night'),
    'boffo-joke-shop': (DV + 'lm-boffo-joke-shop', DV + 'lm-boffo-joke-shop-night'),
    'crumleys': (DV + 'lm-crumleys', DV + 'lm-crumleys-night'),
    'toy-shop': (DV + 'lm-toy-shop', DV + 'lm-toy-shop-night'),
    'hobsons-livery-stable': (DV + 'lm-hobsons-livery-stable-day', DV + 'lm-hobsons-livery-stable-night'),
    'teemer-and-spools': (DV + 'lm-teemer-and-spools-day', DV + 'lm-teemer-and-spools-night'),
    'bearhuggers-distillery': (DV + 'lm-bearhuggers-distillery-day', DV + 'lm-bearhuggers-distillery-night'),
    # #360-#370: the same pass for more rooms. A None daylight keeps the current daytime painting.
    'shop-fortune': (DV + 'fortune-parlour-day', DV + 'fortune-parlour-night'),
    'goldsmith': (None, DV + 'lm-goldsmith-night'),
    'music-shop': (None, DV + 'lm-music-shop-night'),
    # #379: the Times, the Inquirer and the Artificers' workshop.
    'times': ('art-review/source-lit-rooms/presses-and-artificers/lm-times-day', 'art-review/source-lit-rooms/presses-and-artificers/lm-times-night'),
    'inquirer-office': ('art-review/source-lit-rooms/presses-and-artificers/lm-inquirer-office-day', 'art-review/source-lit-rooms/presses-and-artificers/lm-inquirer-office-night'),
    'artificers-workshop': ('art-review/source-lit-rooms/presses-and-artificers/lm-artificers-workshop-day', 'art-review/source-lit-rooms/presses-and-artificers/lm-artificers-workshop-night'),
    'vimes-office': ('art-review/rooms-v11/vimes-office-day', 'art-review/rooms-v11/vimes-office-night'),
    'oblong-office': ('art-review/rooms-v11/oblong-office-day', 'art-review/rooms-v11/oblong-office-night'),
    # #390: the engraver's back room on Holofernes Street, Mark junior's press (Mark, 12 Dec: it stays at the engraver's).
    'shop-stationer': (None, 'art-review/rooms-v10/stationer-night'),   # #405/#408: rebased on the current room, portrait kept
    'outfitter': (None, DV + 'lm-outfitter-night'),
    'engraver': (None, DV + 'lm-engraver-night'),
    'apothecary': (None, DV + 'lm-apothecary-night'),
    'gimlets': (None, DV + 'lm-gimlets-night'),
    'bookbinder': (None, DV + 'lm-bookbinder-night'),
    'pet-shop': (None, 'art-review/rooms-v9/pet-shop'),   # #300: the plum-brick pet shop, lamplit at night
    'law-stationer': (None, 'art-review/rooms-v11/law-stationer-night'),   # #452
    'engraver-back': ('art-review/rooms-v12/engraver-back-day', 'art-review/rooms-v12/engraver-back-night'),
}
for _n in ['curry-gardens', 'hargas', 'burleigh-and-stronginthearm', 'barber', 'shop-cobbler', 'wine-merchant', 'biers',
           'bucket', 'trolls-head', 'butchers-eagle', 'singing-hippos', 'stab-in-the-back']:
    DAYNIGHT[_n] = (DV + 'lm-' + _n + '-day', DV + 'lm-' + _n + '-night')

# #350/#406: closed doors over the black arches (2048 x 1280 overlays at 0,0). No night plate: the day door, dimmed.
FX = 'godot/assets/rooms/fx/'
ENTRY_AT = {'shop-office': (903, 870)}   # #427: just inside the newly shut door, not on it
DOORS = {'goldsmith': (FX + 'goldsmith-door-closed.webp', None),
         'shop-bakery': (FX + 'bakery-door-closed-day.webp', FX + 'bakery-door-closed-night.webp'),
         'shop-office': (FX + 'shop-office-door-closed.webp', None)}   # #424/#427: the Scrivener's and the other offices' door
def with_door(img, overlay, dim=None):
    o = Image.open(overlay).convert('RGBA')
    assert o.size == img.size, (overlay, o.size, img.size)
    if dim is not None:
        r, g, b, a = o.split()
        o = Image.merge('RGBA', (r.point(lambda v: v * dim), g.point(lambda v: v * dim), b.point(lambda v: v * dim * 1.15), a))
    out = img.convert('RGBA')
    out.alpha_composite(o)
    return out.convert('RGB')

made = 0
for name, sign, keeper, keeper_name, line, spots in ROOMS:
    # Rooms repainted later take their newest folder; the rest keep the folder they were built from.
    ART = next((d for d in (ART_DIRS[::-1] if name in NEWEST else ART_DIRS) if os.path.exists(d + name + '.webp') or os.path.exists(d + name + '-day.webp')), None)
    if ART is None: continue
    # Where a room comes in daylight and lamplight (#300, #301), the game shows the daylight one for now.
    day = '-day' if os.path.exists(ART + name + '-day.webp') and os.path.exists(ART + name + '-day-front.webp') else ''
    paint = Image.open(ART + name + day + '.webp').convert('RGB')
    W, H = paint.size
    pair = DAYNIGHT.get(name)
    if pair is None and os.path.exists(DV + 'lm-' + name + '-night.webp') and os.path.exists(DV + 'lm-' + name + '-night-front.webp'):
        pair = (None, DV + 'lm-' + name + '-night')     # night paintings found by name (#485-#488)
    if pair and (pair[0] is None or os.path.exists(pair[0] + '.webp')) and os.path.exists(pair[1] + '.webp'):
        if pair[0] is not None:
            paint = Image.open(pair[0] + '.webp').convert('RGB')
            assert paint.size == (W, H), (name, 'daylight painting', paint.size)
        night = Image.open(pair[1] + '.webp').convert('RGB')
        assert night.size == (W, H), (name, 'night painting', night.size)
        if name in DOORS:
            night = with_door(night, DOORS[name][1] or DOORS[name][0], None if DOORS[name][1] else 0.42)
        night.save(OUT + 'lm-' + name + '-night.webp', 'WEBP', quality=92, method=6)
        Image.open(pair[1] + '-front.webp').convert('RGBA').save(OUT + 'lm-' + name + '-night-front.webp', 'WEBP', quality=92, method=6)
    else:
        pair = None
    if name in DOORS:
        paint = with_door(paint, DOORS[name][0])
    paint.save(OUT + 'lm-' + name + '.webp', 'WEBP', quality=92, method=6)
    front = Image.open((pair[0] + '-front.webp') if pair and pair[0] is not None else (ART + name + day + '-front.webp')).convert('RGBA')
    front.save(OUT + 'lm-' + name + '-front.webp', 'WEBP', quality=92, method=6)
    depth_map(np.asarray(front)[..., 3] > 60, np.asarray(paint).astype(int)).save(OUT + 'lm-' + name + '-depth.png')
    a = np.asarray(Image.open(ART + name + '-walk.png').convert('RGB')).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    red, blue, green = (r > 180) & (g < 90) & (b < 90), (b > 180) & (r < 90) & (g < 90), (g > 180) & (r < 90) & (b < 90)
    white = (r > 128) & (g > 128) & (b > 128)
    walk = white | red | green
    # a keeper's dot on open floor is floor too
    for bx, by in dots(blue):
        ring = walk[int(by) - 30:int(by) + 31, int(bx) - 30:int(bx) + 31]
        if ring.mean() > 0.4: walk |= blue
    plan = Image.fromarray((walk * 255).astype('uint8')).resize((W // 4, H // 4), Image.NEAREST)
    plan.save(OUT + 'lm-' + name + '-walk.png')
    # standing spots are pulled a little way in from the edge of the floor, so they can always be reached
    lab, _k = ndimage.label(walk)
    main = lab == lab[int(dots(red)[0][1]), int(dots(red)[0][0])]
    inner = ndimage.binary_erosion(main, iterations=26)
    iy, ix = np.where(inner)
    def settle(x, y, clear_of=None, gap=0):
        d = (ix - x) ** 2 + (iy - y) ** 2
        if clear_of is not None:
            d = np.where((ix - clear_of[0]) ** 2 + (iy - clear_of[1]) ** 2 > gap ** 2, d, 1e18)
        i = int(np.argmin(d))
        return float(ix[i]), float(iy[i])
    entry = settle(*ENTRY_AT.get(name, dots(red)[0]))
    greens = [settle(x, y) for x, y in dots(green)]
    assert len(greens) == len(spots), (name, len(greens), 'green dots for', len(spots), 'write-ups')
    hs = [{'id': 'lm-%s-%d' % (name, i), 'title': t, 'stand': [round(x / W, 5), round(y / H, 5)], 'text': text, 'kind': 'examine', 'radius': 0.03}
          for i, ((x, y), (t, text)) in enumerate(zip(greens, spots))]
    for i, (near, t, text, extra) in enumerate(EXTRA_SPOTS.get(name, [])):
        x, y = settle(*near, clear_of=min(greens, key=lambda g: (g[0] - near[0]) ** 2 + (g[1] - near[1]) ** 2), gap=70)
        hs.append(dict({'id': 'lm-%s-x%d' % (name, i), 'title': t, 'stand': [round(x / W, 5), round(y / H, 5)], 'text': text, 'kind': 'examine', 'radius': 0.03}, **extra))
    room = {'id': 'lm-' + name, 'name': sign, 'image': 'res://assets/rooms/lm-' + name + '.webp', 'walk': 'res://assets/rooms/lm-' + name + '-walk.png',
            'front': 'res://assets/rooms/lm-' + name + '-front.webp', 'front_depth': 'res://assets/rooms/lm-' + name + '-depth.png', 'entry': [round(entry[0] / W, 5), round(entry[1] / H, 5)],
            'humanHeight': 228, 'hotspots': hs}
    if pair:
        room['night'] = {'image': 'res://assets/rooms/lm-' + name + '-night.webp', 'front': 'res://assets/rooms/lm-' + name + '-night-front.webp'}
    if name == 'pork-futures-warehouse':
        # cold enough to see your breath, except in the glass office with its stove
        room['breath'] = round(1750 / W, 5)
        shutil.copy('art-review/effects-v1/pork-futures-breath.webp', 'godot/assets/rooms/fx-breath.webp')
    if keeper and keeper in cast and dots(blue):
        bx, by = dots(blue)[0]
        if name in KEEPER_AT and name not in COUNTERS:
            bx, by = KEEPER_AT[name]
        # where you stand to talk: the nearest open floor to the keeper, a good pace clear of them
        tx, ty = settle(bx, by, (bx, by), 150)
        if name in KEEPER_AT:
            bx, by = KEEPER_AT[name]
        if name in COUNTERS:
            layer = Image.open(COUNTERS[name][0]).convert('RGBA')
            assert layer.size == (W, H), (name, 'counter sheet', layer.size)
            layer.save(OUT + 'lm-' + name + '-counter.webp', 'WEBP', lossless=True)
            room['layers'] = [{'image': 'res://assets/rooms/lm-' + name + '-counter.webp', 'y': COUNTERS[name][1]}]
            if pair:
                # The counter cut again from the night painting, so it is lit the same as the room behind it.
                nl = Image.open(pair[1] + '.webp').convert('RGBA')
                nl.putalpha(layer.getchannel('A'))
                nl.save(OUT + 'lm-' + name + '-night-counter.webp', 'WEBP', lossless=True)
                room['night']['layers'] = [{'image': 'res://assets/rooms/lm-' + name + '-night-counter.webp', 'y': COUNTERS[name][1]}]
        c = cast[keeper]
        room['npc'] = {'actorId': 'lm-' + keeper, 'name': keeper_name[0].upper() + keeper_name[1:], 'position': [round(bx / W, 5), round(by / H, 5)],
                       'image': 'res://assets/cast/street/' + keeper + '.webp', 'visibleHeight': c['visible'], 'footX': c['foot'][0], 'footY': c['foot'][1],
                       'relativeHeight': KEEPER_HEIGHT.get(name, 1), 'nativeFacing': 'right', 'region': [0, 0, 320, 448], 'optional': True}
        hs.append({'id': 'lm-%s-talk' % name, 'title': 'Speak with ' + keeper_name, 'stand': [round(tx / W, 5), round(ty / H, 5)],
                   'text': line, 'kind': 'talk', 'radius': 0.035, 'needs_npc': True})
    rooms.append(room); made += 1
# The Butchers' Guild worker stood on the worktable: down onto the near-side floor, and you speak to him from there.
for r in rooms:
    if r['id'] == 'guild-butchers':
        r['npc']['position'] = [0.364583, 0.609375]
        for h in r['hotspots']:
            if h.get('kind') == 'talk': h['stand'] = [0.45, 0.668]
data['rooms'] = rooms
json.dump(data, open(p, 'w'), indent=1)
print(made, 'landmark rooms')
