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

ART = 'art-review/rooms-v4/'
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
  [('The counter', 'Stone, low and scrubbed. The griddle spits. What is on it is small, and has a tail, and you were warned by the sign.'),
   ('The arch', 'Cut wide and low by someone who measured in dwarfs. You duck. Everyone your height ducks, and the regulars watch to see if you remember on the way out.'),
   ('The benches', 'Dwarf height. You could sit, if you did not mind your knees meeting your chin.'),
   ('The brazier', 'It keeps the cellar at the temperature of a comfortable mine, which is to say warm, close and faintly of coal.')]),
 ('stab-in-the-back', 'The Stab in the Back', '', '', '',
  [('The stage piano', 'An upright with a ring on the lid from every glass in the house. Two keys stick. Everybody knows which, and sings round them.'),
   ('The costume stand', 'A king’s robe, a ghost’s sheet and half a horse. The stage swords above are blunted by law and by use.'),
   ('The horseshoe bar', 'Built so the barman can reach a tenor from any side. Most of the bottles are props. The real ones are kept low.'),
   ('The booths', 'Red velvet, worn bald where elbows go. More parts have been promised in these booths than were ever written.')]),
 ('trolls-head', 'The Troll’s Head', '', '', '',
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
 ('artificers-workshop', 'Artificers’ Workshop', '', '', '',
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

made = 0
for name, sign, keeper, keeper_name, line, spots in ROOMS:
    if not os.path.exists(ART + name + '.webp'): continue
    paint = Image.open(ART + name + '.webp').convert('RGB')
    W, H = paint.size
    paint.save(OUT + 'lm-' + name + '.webp', 'WEBP', quality=92, method=6)
    front = Image.open(ART + name + '-front.webp').convert('RGBA')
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
    entry = settle(*dots(red)[0])
    greens = [settle(x, y) for x, y in dots(green)]
    assert len(greens) == len(spots), (name, len(greens), 'green dots for', len(spots), 'write-ups')
    hs = [{'id': 'lm-%s-%d' % (name, i), 'title': t, 'stand': [round(x / W, 5), round(y / H, 5)], 'text': text, 'kind': 'examine', 'radius': 0.03}
          for i, ((x, y), (t, text)) in enumerate(zip(greens, spots))]
    room = {'id': 'lm-' + name, 'name': sign, 'image': 'res://assets/rooms/lm-' + name + '.webp', 'walk': 'res://assets/rooms/lm-' + name + '-walk.png',
            'front': 'res://assets/rooms/lm-' + name + '-front.webp', 'front_depth': 'res://assets/rooms/lm-' + name + '-depth.png', 'entry': [round(entry[0] / W, 5), round(entry[1] / H, 5)],
            'humanHeight': 228, 'hotspots': hs}
    if keeper and keeper in cast and dots(blue):
        bx, by = dots(blue)[0]
        # where you stand to talk: the nearest open floor to the keeper, a good pace clear of them
        tx, ty = settle(bx, by, (bx, by), 150)
        c = cast[keeper]
        room['npc'] = {'actorId': 'lm-' + keeper, 'name': keeper_name[0].upper() + keeper_name[1:], 'position': [round(bx / W, 5), round(by / H, 5)],
                       'image': 'res://assets/cast/street/' + keeper + '.webp', 'visibleHeight': c['visible'], 'footX': c['foot'][0], 'footY': c['foot'][1],
                       'relativeHeight': 1, 'nativeFacing': 'right', 'region': [0, 0, 320, 448], 'optional': True}
        hs.append({'id': 'lm-%s-talk' % name, 'title': 'Speak with ' + keeper_name, 'stand': [round(tx / W, 5), round(ty / H, 5)],
                   'text': line, 'kind': 'talk', 'radius': 0.035, 'needs_npc': True})
    rooms.append(room); made += 1
data['rooms'] = rooms
json.dump(data, open(p, 'w'), indent=1)
print(made, 'landmark rooms')
