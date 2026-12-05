#!/usr/bin/env python3
"""Adds the landmark rooms (art-review/rooms-v3) to godot/data/rooms.json.

Every one is painted on the barrel-maker's room plan, so they share its floor, door and door frame.
Furniture stands in a band along the two back walls; the rest of the floor is open.
A keeper is listed for each and only appears once their street sheet is in the cast.
Safe to run again."""
import json, shutil, os
p = 'godot/data/rooms.json'
data = json.load(open(p))
rooms = [r for r in data['rooms'] if not r['id'].startswith('lm-')]
cooper = next(r for r in rooms if r['id'] == 'street-cooper')
B, R, F, L = cooper['floor']
def P(a, b):
    """a = along the back-left wall away from the corner (0..1), b = along the back-right wall (0..1)."""
    return [round(B[0] + a * (L[0] - B[0]) + b * (R[0] - B[0]), 5), round(B[1] + a * (L[1] - B[1]) + b * (R[1] - B[1]), 5)]
LEFT, RIGHT = 0.30, 0.27
obstacles = [[P(0, 0), P(1, 0), P(1, LEFT), P(0, LEFT)], [P(0, 0), P(0, 0.9), P(RIGHT, 0.9), P(RIGHT, 0)]]
door_frame = [cooper['foreground'][0]]
ROOMS = [
 ('bucket-taproom', 'The Bucket', 'mr-cheese', 'Mr Cheese', [
   ('The bar', (0.55, 0.42), 'Three pumps, a slate with nothing chalked on it, and a shine worn into the wood by a great many elbows in uniform.'),
   ('The helmet rack', (0.33, 0.36), 'A row of pegs at copper height. Leaving your helmet here means you are off duty. Nobody has ever agreed on what leaving your truncheon means.'),
   ('The fire', (0.38, 0.45), 'Small, steady and never allowed to go out. It is the only thing in the room that crackles.')],
  'Evening. It is quiet in here because the customers like it quiet, and the customers are all your lot. The usual, or are you asking questions? Questions are extra.'),
 ('times-pressroom', 'The Ankh-Morpork Times', 'times-editor', 'the editor', [
   ('The press', (0.3, 0.42), 'Black iron, big as a wardrobe and smelling of hot metal and ink. Tomorrow is in there somewhere, back to front.'),
   ('The type cases', (0.7, 0.42), 'Hundreds of little lead letters in hundreds of little boxes. The box for the letter e is nearly empty. It always is.'),
   ('The editor’s desk', (0.38, 0.55), 'Paper in drifts, a spike of notes, and a pencil chewed at one end and sharpened to a point at the other.')],
  'The Watch! Good. Is it true about the business at the bridge? No, don’t tell me what I can’t print, tell me what I can. Start with your name, and spell it.'),
 ('gimlets-cafe', 'Gimlet’s Hole Food Delicatessen', 'gimlet', 'Gimlet', [
   ('The counter', (0.6, 0.42), 'Stone, low and scrubbed. The griddle spits. What is on it is small, and has a tail, and you were warned by the sign.'),
   ('The bread rack', (0.33, 0.36), 'Loaves stacked like cannon shot. One has a label tied to it: ‘display only, do not drop’.'),
   ('The benches', (0.38, 0.5), 'Dwarf height. You could sit, if you did not mind your knees meeting your chin.')],
  'Rat and chips, rat and cream cheese, or rat. It’s all rat, copper. Some of it is very nearly all rat. You eating or looming?'),
 ('stab-in-the-back-bar', 'The Stab in the Back', '', '', [
   ('The bar', (0.55, 0.42), 'Dark wood and a great many bottles, most of them props. The real ones are kept where a tenor cannot reach.'),
   ('The playbills', (0.38, 0.35), 'Years of first nights pasted one over another. A pair of stage swords hangs across them, blunted by law and by use.'),
   ('The piano', (0.38, 0.7), 'An upright with a ring on the lid from every glass in the house. Two keys stick. Everybody knows which, and sings round them.')], ''),
 ('trolls-head-bar', 'The Troll’s Head', '', '', [
   ('The bar', (0.55, 0.42), 'Planks on barrels. The planks are newer than the barrels, and the nails are newer than the planks.'),
   ('The head', (0.75, 0.42), 'Stone, tusked and mounted over the bar. The regulars say it is carved. Nobody has asked a troll.'),
   ('The mended table', (0.38, 0.55), 'Held together with rope and a grudge. It has been used as a table, a door and, once, an argument.')], ''),
 ('dwarf-bread-museum-hall', 'The Dwarf Bread Museum', 'museum-keeper', 'the keeper', [
   ('The great loaf', (0.7, 0.42), 'It sits under glass like a boulder with a crust. The card is blank where the date should be. Nobody is sure, and nobody wants to be.'),
   ('The throwing buns', (0.4, 0.42), 'A neat row, each one chipped. They have all been thrown, and they have all come back.'),
   ('The bread axe', (0.38, 0.55), 'Baked, not forged, and kept behind a velvet rope. The rope is for your safety.')],
  'A visitor! Mind the rope. Everything in here is battle bread or travelling bread, and all of it is harder than your helmet. Would you like the tour? It is very short. People leave.'),
 ('artificers-workshop-room', 'Artificers’ Workshop', '', '', [
   ('The bench', (0.6, 0.42), 'A vice, a dozen clock movements with their insides out, and brass tubes sorted by a system known to one person.'),
   ('The forge', (0.33, 0.36), 'Small, hot and worked by a bellows with a patch on it. The patch has a patch.'),
   ('The harp frame', (0.38, 0.5), 'Half built and already beautiful. A tag on it gives a name and the words ‘paid in full’, underlined.')], ''),
 ('toy-shop-room', 'Short Street Toy Shop', 'toymaker', 'the toymaker', [
   ('The soldiers', (0.6, 0.42), 'Wooden regiments, painted to the last button. One has been set a little apart from the rest, and has a very small black eye.'),
   ('The rocking horse', (0.38, 0.5), 'Dappled grey, real horsehair tail. It has been ridden to the ends of the world and back to this shop a thousand times.'),
   ('The dolls’ house', (0.38, 0.72), 'Every room furnished, every tiny window glazed. Somebody has put a tiny Watch helmet on the tiny hat stand.')],
  'Careful round the horse, officer, he kicks. Wood, paint and patience, that’s all it is. Children can tell if you skimp on the patience.'),
]
n = 0
for file, name, keeper, keeper_name, spots, line in ROOMS:
    src = 'art-review/rooms-v3/' + file + '.webp'
    if not os.path.exists(src): continue
    shutil.copyfile(src, 'godot/assets/rooms/lm-' + file + '.webp')
    hs = [{'id': 'lm-%s-%d' % (file, i), 'title': t, 'stand': P(*ab), 'text': text, 'kind': 'examine', 'radius': 0.045} for i, (t, ab, text) in enumerate(spots)]
    room = {'id': 'lm-' + file, 'name': name, 'image': 'res://assets/rooms/lm-' + file + '.webp', 'floor': cooper['floor'], 'entry': cooper['entry'],
            'humanHeight': cooper['humanHeight'], 'foreground': door_frame, 'obstacles': obstacles, 'hotspots': hs}
    if keeper:
        room['npc'] = {'actorId': 'lm-' + keeper, 'name': keeper_name[0].upper() + keeper_name[1:], 'position': P(0.36, 0.34),
                       'image': 'res://assets/cast/street/' + keeper + '.webp', 'visibleHeight': 340, 'footX': 148, 'footY': 428,
                       'relativeHeight': 1, 'nativeFacing': 'left', 'region': [0, 0, 320, 448], 'optional': True}
        hs.append({'id': 'lm-%s-talk' % file, 'title': 'Speak with ' + keeper_name, 'stand': P(0.44, 0.42), 'text': line, 'kind': 'talk', 'radius': 0.05, 'needs_npc': True})
    rooms.append(room); n += 1
data['rooms'] = rooms
json.dump(data, open(p, 'w'), indent=1)
print(n, 'landmark rooms')
