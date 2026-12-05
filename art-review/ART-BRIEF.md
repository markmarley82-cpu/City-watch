# Art jobs: go inside the landmarks, meet who runs them, and ten more named places

**Art only. No code, no game files.** Claude places everything. Period: the ***Snuff* era** (clacks everywhere, the Times printing, **no railway, nothing steam-driven**). All designs our own: do not copy any published Discworld illustration. **No lettering anywhere** (the game writes names).

Do the jobs **in this order**, one pull request per job, titled "Art: job 1 rooms" and so on. If credits run short, stop and open the PR with what is finished. Add one contact-sheet PNG per PR.

---

## Job 1: eight rooms, so the player can walk into the new landmarks

Folder `art-review/rooms-v3/`. One file per room, **1536 × 1024 WebP**.

**Template: copy the layout of `godot/assets/rooms/cooper.webp` exactly.** Same canvas, same plain black background, same cut-away view (two back walls standing, two front walls cut down to a low stone kerb), **same floor outline in the same place**, and **the same open door frame in the same place on the right-hand wall**. The player walks on this floor, so:

- Furniture only **against the two back walls, within about 150 px of the wall foot**, plus any "island" named below, which must stay in the **back half** of the floor.
- Keep the **front half of the floor and a clear path from the door** completely empty.
- No people, no animals. Warm lamp light like the template.

| File | Room | What is in it |
|---|---|---|
| `bucket-taproom.webp` | The Bucket, the Watch's pub | A short plain bar along the back-left wall with three pumps and a slate (blank); a small fire on the back-right wall; two scrubbed tables with stools against the wall; a rack of Watch helmets and a row of truncheons on pegs. Quiet and worn, not rowdy. |
| `times-pressroom.webp` | The Ankh-Morpork Times | Island: one big iron **hand printing press** in the back corner. Type cases along the back-left wall; an editor's desk heaped with paper and a spike of notes on the back-right; bundles of printed papers tied with string; an inky apron on a hook. |
| `gimlets-cafe.webp` | Gimlet's Hole Food Delicatessen | Dwarf café: **low** stone counter along the back-left wall with a griddle and hanging sausages; low benches and tables by the back-right wall; a rack of battle-bread; a brazier. Everything dwarf height. |
| `stab-in-the-back-bar.webp` | The Stab in the Back | Theatre pub: dark wood bar on the back-left with bottles; old playbills (blank shapes) and a pair of crossed prop swords on the back-right wall; a battered upright piano; velvet stools. |
| `trolls-head-bar.webp` | The Troll's Head | The roughest bar in the city: a plank bar on barrels along the back-left, a cracked mirror, a boarded window on the back-right, one table mended with rope, a stone troll's head mounted over the bar. |
| `dwarf-bread-museum-hall.webp` | The Dwarf Bread Museum | Three glass cases against the back walls: a boulder of a loaf, a row of throwing buns, a bread axe-head on a stand. A velvet rope on brass posts, a donation box, dust. |
| `artificers-workshop-room.webp` | Artificers' workshop | Long bench along the back-left with a vice, clock movements and brass tubes; a wall of hung tools on the back-right; a half-built harp frame; a small forge with bellows in the back corner. |
| `toy-shop-room.webp` | Short Street toy shop | Shelves of wooden soldiers, dolls and spinning tops on both back walls; a counter on the back-left with a till; a rocking horse and a big dolls' house against the back-right wall. |

## Job 2: eight people who run them

Same format as every street character already in `art-review/characters-v2/` (use `sergeant-colon.webp` there as the template): **1920 × 896 WebP, transparent, grid 6 columns × 2 rows, each cell 320 × 448. Row 1 = six idle frames, row 2 = six walking frames that really step** (legs move), feet on the same ground line as the template, facing down-right. Title-poster caricature look, same as the rest of the cast.

Plus a portrait for each: `art-review/characters-v2/portraits/<same name>.webp`, **256 × 256**, head and shoulders, same framing as the portraits already in that folder.

| File (in `art-review/characters-v2/`) | Who |
|---|---|
| `mr-cheese.webp` | Landlord of the Bucket: thin, mild, aproned, drying a tankard, used to coppers and silence. |
| `times-editor.webp` | Editor of the Times: neat young man in a slightly-too-good coat, notebook and pencil, ink on his cuffs. |
| `times-iconographer.webp` | The Times's picture-taker: a thin vampire in black with **dark glasses**, opera cape, carrying a boxy picture-box on a tripod. Cheerful, not frightening. |
| `gimlet.webp` | Dwarf café owner: stout, one hard eye, greasy apron over mail, a ladle. |
| `mrs-cake.webp` | Small round landlady in an enormous flowery hat, shawl, handbag held like a weapon. |
| `harga.webp` | Greasy-spoon cook: huge, stained vest and apron, a frying pan, a rag over one shoulder. |
| `museum-keeper.webp` | Elderly dwarf curator: spectacles, tidy beard, duster and a ring of keys. |
| `toymaker.webp` | Stooped, kindly toymaker in a leather apron, a wooden soldier in one hand and a small brush in the other. |

## Job 3: ten more landmark buildings (batch C)

**Exactly the same rules, canvas sizes, front-corner position, `-lights` file and corner-sign rule as batch A and B** (see `art-review/landmarks-v1/BRIEF.md`). Folder `art-review/landmarks-v2/`, files `<name>.webp` and `<name>-lights.webp`. Classes: S = 4×4 cells, 576 × 960 · M = 5×5, 688 × 1104 · L = 6×6, 800 × 1200. Front corner of the foundation at `x = 64 + 56 × w`, `y = height − 64`.

**New this time:** keep each building's own picture **low in front and tall at the back**, and put nothing important on the lowest 150 px of the right-front wall: neighbours often overlap that corner in the game.

| # | File name | Class | Place | What it is and how it should look |
|---|---|---|---|---|
| C1 | `ramkin-house` | L | Scoone Avenue, Ankh | The Commander's home: a big, old, comfortable mansion gone slightly shabby. Ivy, tall chimneys, a gravel sweep, stone dragons on the gateposts, one window with fresh glass and scorch marks. |
| C2 | `lady-sybil-hospital` | L | Goose Gate | The Lady Sybil Free Hospital: plain, clean, new brick, tall windows, a covered porch with a bench, a lamp with a **white** glass. Sign: a **hand holding a lamp**. |
| C3 | `the-tanty` | L | Off the Yard | The old city prison: a squat grey block with tiny barred windows, a heavy studded gate, a gallows platform on the flat roof, rooks. |
| C4 | `royal-art-museum` | L | Broad Way | Grand columns, wide steps, a carved pediment (figures only, no letters), tall doors, banners with a **picture-frame** device. |
| C5 | `hobsons-livery-stable` | L | Morpork | A stable built upward: a huge ugly multi-storey block with ramps instead of stairs, open arches on every level, hay hoists, a dung cart. Sign: a **horse's head**. |
| C6 | `harry-kings-yard` | M | Down by the river | The yard gate of the city's muck-and-recycling king: high brick wall, wide double gate, sorted heaps and barrels seen over the wall, a smart painted gatehouse. Sign: a **crowned bucket**. |
| C7 | `biers` | S | A back lane | The bar for the undead: steps going **down** to a basement door under an ordinary shuttered house, a bat-shaped iron lamp bracket, no sign at all. |
| C8 | `boffo-joke-shop` | S | Tenth Egg Street | A joke and novelty shop: bright peeling paint, a window of false noses, masks, wigs and a pointy hat on a stand. Sign: a **grinning mask with a red nose**. |
| C9 | `shatta` | S | The Maul | A very smart dwarf fashion shop: polished stone front, a big plate window with fine mail and gowns on dummies, velvet curtains, brass lamps. Sign: a **silver hammer and needle**. |
| C10 | `curry-gardens` | S | Corner of God Street and Blood Alley | A Klatchian eating house: yellow plaster, a striped awning, lanterns, clay ovens smoking in a side yard, strings of chillies. Sign: a **steaming bowl**. |

## Job 4: one sheet of street furniture

`art-review/landmarks-v2/street-furniture-sheet.webp`: **2048 × 512**, grid **8 columns × 2 rows of 256 px cells**, transparent, one free-standing item centred in each cell with 16 px clear margin, same view and light as the buildings. **Everything stands on its own foot (no wall brackets).** Leave every board blank.

Row 1: street-name post (one blank plank on a post) · two-armed finger post (blank arms) · Watch notice board on legs (blank) · horse trough with a pump · iron water pump · public bench · Times seller's stand with stacked papers (blank board) · Inquirer seller's stand, gaudier (blank board)

Row 2: pillar post box · small clacks relay pole with four shutters · stack of night-soil buckets with a crowned-bucket mark · dragon kennel with a stovepipe · brazier with a night-watchman's stool · handcart of coal · barrel-organ on wheels · row of three dustbins with a cat-sized gap

## Check before each PR

Sizes exactly as stated. Rooms match the cooper template's floor and door. Character walk rows really step. No letters, nothing clipped.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


---

# Also open: issue #127, ground patches and shopfronts

**Art only. No code.** Period: the *Snuff* era. No lettering anywhere. Do this **after issue #125**. One pull request per job.

These make each street look like itself underfoot and along its walls.

## Job 1: one sheet of ground patches

`art-review/landmarks-v2/street-ground-sheet.webp`: **2048 × 1024**, grid **4 columns × 2 rows of 512 px cells**, transparent.

Each cell holds one **flat patch lying on the ground**, seen in the city's 2:1 isometric view: a soft-edged diamond about **440 px wide and 220 px tall**, centred in the cell, **edges feathered to nothing over the last 40 px** so it melts into any cobbles. Nothing standing up, no shadows of objects, no hard outline. Painted to sit on the game's brown-grey cobbles (see any file in `godot/assets/city/centre/`).

Row 1: trampled straw and sawdust (cattle market) · coal dust and cinders (Treacle Mine Road) · wet mud with two cart ruts (the Shades) · a shallow puddle reflecting sky
Row 2: fish scales, brine and a few shells (docks) · wood shavings and brass filings (Artificers) · torn paper, ink spots and a dropped quill (Bookkeepers) · fallen lilac petals (Small Gods)

## Job 2: eight plain shopfronts, two for each of four streets

Exactly the same rules as the landmark batches (`art-review/landmarks-v1/BRIEF.md`): one building per file, transparent, 2:1 isometric at 2× (cell diamond 112 × 56), light from upper left, **class S: footprint 4×4, canvas 576 × 960, front corner of the foundation at (288, 896)**, door on the left-front wall, one picture sign at the front corner, plus a `-lights` file. Keep the picture low in front, taller at the back.

Folder `art-review/landmarks-v2/`.

| File name | Street | What it is |
|---|---|---|
| `artificers-clockmaker` | Street of Cunning Artificers | Narrow shop, window full of clock faces, a big clock over the door (no numerals, just marks). Sign: a **pendulum**. |
| `artificers-instrument-maker` | Street of Cunning Artificers | Workshop with fiddles and a harp in the window, wood stacked to season under a lean-to. Sign: a **fiddle**. |
| `bookkeepers-counting-house` | Street of Bookkeepers | Sober grey stone, tall narrow windows, iron grilles, a brass plate (blank), a clerk's lamp in every window. Sign: **stacked coins**. |
| `bookkeepers-law-stationer` | Street of Bookkeepers | Dark green shopfront, window of ledgers, ribbon-tied deeds and sealing wax. Sign: a **quill through a scroll**. |
| `treacle-dwarf-ironmonger` | Treacle Mine Road | Low stone shop, dwarf-height door, racks of picks, shovels and pans outside, a grindstone. Sign: a **crossed pick and shovel**. |
| `treacle-dwarf-bakery` | Treacle Mine Road | Low stone bakery, a forge-like oven chimney, loaves like boulders on a slab, an anvil used as a counter. Sign: a **loaf on an anvil**. |
| `docks-net-loft` | The docks | Tall tarred timber loft, nets hung from the upper door on a hoist, floats and coils of rope. Sign: a **net float**. |
| `docks-smokehouse` | The docks | Squat brick smokehouse with a tall smoking chimney, racks of split fish under an awning, barrels. Sign: a **fish on a hook**. |

🤖 Generated with [Claude Code](https://claude.com/claude-code)


---

# Also open: proper rooms, each a different shape

**Art only. No code.** Period: the *Snuff* era. No lettering anywhere. **This replaces the eight small rooms from issue #125 job 1.** Mark's verdict on those: "all the same layout, one tiny room". That was the brief's fault (it said copy the barrel-maker's room). These must each be **a different shape, and much bigger**.

Do them in the order listed, **one pull request per room** (three files each), so nothing is lost if credits run short.

## Rules for every room

- Folder `art-review/rooms-v4/`. **Three files per room, all exactly the same pixel size** (the size given in the table):
  1. `<name>.webp`: **the painting.** Cut-away isometric interior on plain black, same view, light and paint style as `godot/assets/rooms/cooper.webp` and `godot/assets/rooms/mended-drum-big.webp`. Back walls standing, front walls cut down low so the floor is seen. No people, no animals.
  2. `<name>-walk.png`: **the floor plan.** Same canvas. **Pure white (#FFFFFF) exactly where a person's feet can stand, pure black (#000000) everywhere else** (walls, furniture, the footprint of every object, outside the room). Hard edges, no grey. On it, three kinds of marker dot, each a filled circle 36 px across:
     - **one pure red (#FF0000) dot** on the floor just inside the street door (where the player arrives);
     - **one pure blue (#0000FF) dot** where the keeper stands (behind the bar or counter; it may be on black);
     - **three to five pure green (#00FF00) dots**, each on white floor right in front of something worth looking at.
  3. `<name>-front.webp`: **the front layer.** Same canvas, transparent, holding **only** the parts of the painting a person walks *behind*: the cut-down front walls, door frames, pillars, bannisters, hanging lamps, and any furniture that stands between the viewer and walkable floor. Pixel-for-pixel the same as those parts of the painting.
- **Scale: a standing human is 228 px tall. An ordinary door is 260 px tall.** Do not shrink the furniture to fit more in; make the room bigger.
- Every walkway at least **110 px wide** on the plan. Every part of the room reachable from the red dot.
- **Do not make floor white directly behind a tall object** (a bar, a press, a pillar) for the height of that object: either leave it black or put the object in the front layer.
- In the pull request text, say what each green dot is in front of, left to right.

## The rooms

| # | Name | Canvas | Shape and contents |
|---|---|---|---|
| 1 | `bucket` | 2304 × 1536 | **L-shaped** taproom. Long arm: a plain bar with three pumps and a slate along the back wall, four scrubbed tables with stools, a rack of Watch helmets and a row of truncheons on pegs. Short arm: a snug with a small fire, two settles and a dartboard (no numbers). Stairs going up in the corner. Quiet and worn, not rowdy. |
| 2 | `times` | 2560 × 1536 | **Long print hall in three bays.** Left bay: the big iron hand press on a stone base, ink drums, drying lines of printed sheets overhead. Middle bay: composing tables and tall cases of type, bundles of papers tied with string. Right bay: a glassed-in editor's office in the corner with a desk heaped with paper and a spike of notes, and wide cart doors with a hand truck. |
| 3 | `gimlets` | 2048 × 1280 | **Two low vaulted cellar rooms joined by a wide arch.** Front room: low stone tables and benches at dwarf height, a brazier. Back room: a stone counter with a griddle and a hood, hanging sausages, racks of battle-bread, barrels. Everything low; a human would stoop. |
| 4 | `stab-in-the-back` | 2304 × 1536 | **Wide room with a horseshoe bar in the middle** (people walk right round it; the bar's inside is black on the plan). A tiny stage with a battered upright piano at one end, three velvet booths along the back wall, playbills (blank shapes) and crossed stage swords, a coat stand of costumes. |
| 5 | `trolls-head` | 2048 × 1536 | **Split level.** You come in on an upper landing with a plank bar on barrels and a stone troll's head mounted above it; five broad steps go down to a sunken pit with rope-mended tables, an upturned bench and a boarded window. A cracked mirror, a low fire. |
| 6 | `dwarf-bread-museum` | 2560 × 1280 | **Long narrow gallery with three alcoves** off the back wall. Six glass cases (a boulder of a loaf, throwing buns, a bread axe, drop scones like shields, a very old crust on velvet, a broken loaf with a helmet dent), velvet ropes on brass posts, a central plinth, a ticket desk and donation box by the door. Dusty and earnest. |
| 7 | `artificers-workshop` | 2048 × 1536 | **Workshop and glass-roofed yard side by side.** Workshop: long benches with vices, clock movements, brass tubes, a wall of tools, a small forge and bellows. Yard through a wide opening: a half-built machine with wings and pulleys under a skylight, a harp frame, timber racks, a wooden gallery above reached by a ladder (gallery is not walkable). |
| 8 | `toy-shop` | 2048 × 1280 | **Shop in front, workroom behind through an arch.** Shop: bow window, counter and till, shelves of wooden soldiers, dolls and tops, a rocking horse, a big dolls' house on a stand. Workroom: a bench with half-painted toys, pots of paint, a lathe, shavings. |
| 9 | `treacle-mine-watch-house` | 2304 × 1536 | **Charge room with two cells and a back office.** A duty desk and day book facing the door, a bench for the public, wanted posters (blank faces only), a weapons rack, two barred cells along one wall, a stove with a kettle, stairs up. |
| 10 | `seamstresses-guild` | 2304 × 1536 | **A grand front hall with a parlour off it.** Sweeping staircase with a polished bannister, a reception desk with a bell, potted palms; parlour with sofas, a card table, a harpsichord, heavy curtains. Tasteful, nothing rude. |
| 11 | `mrs-cakes` | 2048 × 1536 | **Hall, parlour and kitchen in a row.** Hall with a hat stand and a board of room keys; parlour with a round table under a fringed lamp, a crystal ball under a cloth, antimacassars; kitchen with a black range and a very large dog basket. |
| 12 | `hargas` | 2304 × 1280 | **Long greasy eating room with a kitchen behind a serving hatch.** Two rows of bare tables and benches, a counter with a tea urn, a slate (blank); kitchen with a huge range, frying pans, a stock pot, a back door. Steam and fat-shine. |

## Check before each PR

All three files the same size as the table. Plan is pure black and white plus the red, blue and green dots only. Front layer lines up with the painting. Human scale 228 px. No letters.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


---

# Also open: batch D, more shopfronts, people and clutter

**Art only. No code.** Period: the *Snuff* era (no railway, nothing steam-driven). No lettering anywhere. All designs our own. Do this **after issues #131 and #127**. Jobs in order, one pull request per job, a contact-sheet PNG in each. If credits run short, stop and open the PR with what is finished.

This is more of what has worked: named places, street-by-street shopfronts, street clutter and street people.

---

## Job 1: ten more landmark buildings (batch D)

Same rules as batches A to C (`art-review/landmarks-v1/BRIEF.md`): one building per file, transparent, 2:1 isometric at 2× (cell diamond 112 × 56), light from upper left, door on the left-front wall, one picture sign at the front corner, plus a `-lights` file. **Classes: S = 4×4 cells, canvas 576 × 960 · M = 5×5, 688 × 1104 · L = 6×6, 800 × 1200. Front corner of the foundation at `x = 64 + 56 × w`, `y = height − 64`.** Keep each picture low in front and tall at the back.

Folder `art-review/landmarks-v3/`, files `<name>.webp` and `<name>-lights.webp`.

| # | File name | Class | Place | What it is and how it should look |
|---|---|---|---|---|
| D1 | `temple-of-blind-io` | L | Street of Small Gods | The chief god's temple: heavy stone, a great dome, bronze doors, a ring of carved eyes round the frieze (the god has none in his face), wide worn steps. |
| D2 | `temple-of-offler` | M | Street of Small Gods | The crocodile god's temple: squat, sandy stone, two carved crocodile heads flanking the door, a brazier where sausages are offered, birds on the roof. |
| D3 | `crumleys` | L | The Maul | The city's big department store: a long smart frontage of plate windows with dressed displays, striped awnings, a revolving-looking grand door, flags (plain). Sign: a **ribboned parcel**. |
| D4 | `morecombe-slant-honeyplace` | M | Pleaders' Row | Very old law chambers: black stone, narrow shuttered windows, an iron-bound door, bat-shaped lamp brackets, everything a little cobwebbed and very expensive. Sign: **scales over a coffin-shaped plate**. |
| D5 | `teemer-and-spools` | M | Morpork | High-class printers: tall clean brick, big north windows, a loading door with paper reams on a trolley, a brass plate (blank). Sign: a **composing stick and a roll of paper**. |
| D6 | `burleigh-and-stronginthearm` | S | Street of Cunning Artificers | Weapon makers to the gentry: polished dark shopfront, a window of crossbows and swords on velvet, iron grilles. Sign: a **crossbow**. |
| D7 | `chalkys-yard` | M | Morpork | A troll builder's merchant: a walled yard of stacked stone, sand heaps, clay pipes and big pots, a lean-to office with a troll-height door. Sign: a **trowel and brick**. |
| D8 | `bearhuggers-distillery` | M | Morpork | A whiskey distillery: brick, a fat copper still-head and pipe poking through the roof, barrels on a ramp, a faint haze. Sign: a **bear hugging a barrel**. |
| D9 | `dolly-sisters-watch-house` | S | Dolly Sisters | A small district Watch house: converted shop, blue lamp, barred window, a notice board, a bench outside. |
| D10 | `cockbill-street-house` | S | Cockbill Street | The poorest respectable house in the city: tiny, crooked, patched, but with a **scrubbed white doorstep** and clean curtains. No sign. |

## Job 2: eight more plain shopfronts, two for each of four more streets

Same rules, **class S** (576 × 960, front corner at (288, 896)), with `-lights`. Folder `art-review/landmarks-v3/`.

| File name | Street | What it is |
|---|---|---|
| `small-gods-candle-maker` | Street of Small Gods | Window of votive candles in every size, wax drips down the sill. Sign: a **candle**. |
| `small-gods-relic-shop` | Street of Small Gods | Trays of amulets, holy water bottles and little idols, incense smoke from the door. Sign: a **hand with an eye**. |
| `shades-gin-shop` | The Shades | A leaning gin shop, hatch counter on the street, cracked panes, barrels chained down. Sign: a **tin cup**. |
| `shades-rag-and-bone` | The Shades | Open-fronted rag-and-bone store, heaps of old clothes, bones in a tub, a handcart. Sign: a **bone and a boot**. |
| `ankh-milliner` | Park Lane | Elegant bow window of hats on stands, cream paint and gilt, a boot scraper and bay trees in tubs. Sign: a **plumed hat**. |
| `ankh-wine-merchant` | Park Lane | Dark green front, bottles racked in the window, cellar flap open with a barrel ramp. Sign: a **bunch of grapes**. |
| `sator-magic-supplies` | Sator Square | Crooked shop of jars, dried things and crystal balls, a faint octarine (greenish-purple) glow in the window, a stuffed alligator hanging inside. Sign: a **star in a circle**. |
| `sator-coffee-house` | Sator Square | Steamed-up windows, a brass coffee roaster turning outside, small tables and chairs under an awning. Sign: a **steaming cup**. |

## Job 3: eight more street people

Same format as every street character in `art-review/characters-v2/` (template `sergeant-colon.webp`): **1920 × 896 WebP, transparent, 6 columns × 2 rows, cells 320 × 448. Row 1 six idle frames, row 2 six walking frames that really step.** Title-poster caricature look. No portraits needed.

| File (in `art-review/characters-v2/`) | Who |
|---|---|
| `wizard.webp` | Fat senior wizard: pointy hat, robe, staff with a knob on the end, pipe. |
| `student-wizard.webp` | Thin student wizard: too-short robe, armful of books, hat slipping. |
| `docker.webp` | Stevedore with a sack on one shoulder, neckerchief, hook in his belt. |
| `drover.webp` | Cattle drover: long coat, stick, flat hat, mud to the knees. |
| `clerk-woman.webp` | Brisk counting-house clerk: sleeve protectors, ledger under one arm, pencil behind the ear. |
| `seamstress.webp` | Respectable needlewoman: sewing basket, pincushion on her wrist, measuring tape round her neck. |
| `watchman-beat.webp` | An ordinary constable on the beat: breastplate, helmet, truncheon, bell. |
| `nobleman.webp` | Ankh gentleman: tall hat, cane, coat with too many buttons, nose in the air. |

## Job 4: a second sheet of street clutter

`art-review/landmarks-v3/street-props-sheet-2.webp`: **2048 × 1024, 8 columns × 4 rows of 256 px cells**, transparent, one **free-standing** item per cell (no wall brackets), 16 px clear margin, same view and light as the buildings.

1. Street of Small Gods: small roadside shrine · offering bowl on a pillar · rack of lit candles · bundle of incense sticks in a jar · collection box on a post · stone idol with flowers · prayer flags on a pole · sleeping priest's stool and umbrella
2. The Shades: sagging washing line between two posts · broken cart on one wheel · rat trap and a dead-rat string · heap of rubbish with a boot · rain barrel with a board over it · shuttered street stove · stack of patched crates · knife-grinder's wheel
3. Ankh and Park Lane: bay tree in a tub · clipped box ball in a tub · carriage lamp on a post · iron boot scraper · mounting block · ornamental urn with flowers · sedan chair set down · small fountain
4. Sator Square and the University: stack of old spell-books tied with string · cracked crystal ball on a stand · octagonal drain cover with a faint glow · broomstick in a rack · brass telescope on a tripod · cage with a sulky raven · signpost of wizard hats (hat pegs) · a lost left boot that is slightly smoking

🤖 Generated with [Claude Code](https://claude.com/claude-code)


---

# Also open: issue #151

**Art only. No code.** Period: the *Snuff* era (no railway, nothing steam-driven). No lettering anywhere. All designs our own. Jobs in order, one pull request per job, a contact-sheet PNG in each. If credits run short, stop and open the PR with what is finished.

## Job 1: outsides for sixteen more street buildings, two for each of eight streets

These give the streets that still look like anywhere their own fronts.

Same rules as every landmark batch (`art-review/landmarks-v1/BRIEF.md`): one building per file, transparent, the city's 2:1 isometric view drawn at 2× (ground cell diamond 112 × 56 px), light from the upper left, human door 140 px tall, **door on the left-front wall, windows on both front walls, one picture sign on a bracket at the front corner**, no people, no ground, no cast shadow. Keep the picture low in front and taller at the back.

**All class S: footprint 4×4 cells, canvas exactly 576 × 960, front (lowest) corner of the foundation at exactly (288, 896), left corner at (64, 784), right corner at (512, 784).**

Each needs its night file `<name>-lights.webp`: same canvas, transparent except the window panes and lanterns that glow, painted warm yellow-orange, pixel-aligned with the day file. **The game now uses these, so every building must have real lit windows (at least four panes and the door lantern).**

Folder `art-review/landmarks-v4/`.

| File name | Street | What it is |
|---|---|---|
| `filigree-goldsmith` | Filigree Street | Fine goldsmith's: barred bow window with a few pieces on velvet, a heavy studded door, a guard's stool. Sign: a **gold ring**. |
| `filigree-wigmaker` | Filigree Street | Wig and powder shop: window of wigs on wooden heads, powder-white dust on the sill, a striped pole. Sign: a **curled wig**. |
| `cheapside-pie-shop` | Cheapside | Hot pie shop: open hatch with pies steaming on a slab, a chimney, a slate (blank), crumbs and a hopeful bench. Sign: a **pie with a bite out**. |
| `cheapside-pawnbroker` | Cheapside | Crowded pawnshop: window jammed with clocks, boots, a trumpet and a birdcage, iron grille. Sign: **three brass balls**. |
| `short-street-cobbler` | Short Street | Cobbler's: boots hung in rows round the door, a last and bench in the window, leather scraps. Sign: a **boot**. |
| `short-street-barber` | Short Street | Barber and tooth-puller: a chair seen through the window, a bowl and razor strop, a jar of teeth. Sign: a **razor and comb**. |
| `brewer-street-brewery` | Brewer Street | Small brewhouse: wide dray doors, barrels stacked on a ramp, a hoist, steam from a louvred roof. Sign: a **foaming tankard**. |
| `brewer-street-cooperage` | Brewer Street | Cooper's yard front: half-made barrels, hoops on pegs, a shaving horse, stacked staves under a lean-to. Sign: a **barrel**. |
| `broad-way-bank-agent` | Lower Broad Way | A money-changer's: polished stone front, small high windows, a brass grille, a strongbox being wheeled in on a trolley (no people). Sign: **scales and a coin**. |
| `broad-way-outfitter` | Lower Broad Way | Gentlemen's outfitter: tall window with coats and hats on stands, a striped awning, a boot scraper. Sign: a **top hat and glove**. |
| `wharfinger-chandler` | Wharfinger Street | Ship's chandler: lanterns, blocks and coils of rope hung outside, tar barrels, an anchor leaning on the wall. Sign: an **anchor**. |
| `wharfinger-customs-shed` | Wharfinger Street | Customs shed: long low weatherboard, a counter window with a brass scale, stacked crates with chalk marks (marks only, no words), a flagpole with a plain pennant. Sign: a **key over waves**. |
| `sheer-street-laundry` | Sheer Street | Steam laundry: washing lines on the roof, coppers boiling in a side yard, baskets of linen, steamed windows. Sign: a **washtub**. |
| `sheer-street-pawn-tailor` | Sheer Street | Second-hand tailor: racks of coats on the pavement side, a dummy in the window, a pressing iron on a stand. Sign: **scissors**. |
| `yard-coffee-stall-house` | Pseudopolis Yard | All-night coffee house used by the Watch: a serving hatch with an urn, mugs on hooks, a bench, a lantern always lit. Sign: a **mug with a badge-shaped handle**. |
| `yard-theatrical-costumier` | Pseudopolis Yard | Costumier to the Opera: window of masks, a helmet with horns, a swan's wing, sequins. Sign: a **mask and a feather**. |

## Job 2: redraw the walking rows of the eight street people

The eight sheets from issue #132 (`wizard`, `student-wizard`, `docker`, `drover`, `clerk-woman`, `seamstress`, `watchman-beat`, `nobleman` in `art-review/characters-v2/`) are the right size and their idle rows are good, but **their walk rows barely differ from the idle rows: the feet shuffle and nothing else moves, so they slide along the street.** They are not in the game for that reason.

Replace the same eight files (same names, same folder, same 1920 × 896 sheet, 6 × 2 cells of 320 × 448). Keep row 1 (idle) exactly as it is. **Redraw row 2 as a real six-frame walk cycle**, matching `art-review/characters-v2/sergeant-colon.webp` row 2 for how much moves:

- frame 1 contact (right foot forward, heel down), 2 down, 3 passing, 4 contact (left foot forward), 5 down, 6 passing;
- the **legs clearly swap** between frames 1 and 4, knees bend, the body bobs about 6 px, arms or whatever is carried swing opposite the legs, skirts and robes swing with the stride;
- feet stay on the same ground line as the idle row (lowest pixel at y = 428 in each cell), figure centred the same way, facing down-right like the template.

## Check before each PR

Canvas sizes and the front-corner pixel exactly as stated. Day and `-lights` files line up pixel for pixel, and every building has lit windows. Walk rows: frames 1 and 4 must look clearly different from each other and from the idle row. No letters, no people on buildings, nothing clipped.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


---

# Also open: next round after #151

**Art only. No code.** Period: the *Snuff* era (no railway, nothing steam-driven). No lettering anywhere. All designs our own. Do this **after issue #151**. Jobs in order; pull requests as each job says; a contact-sheet PNG in each. If credits run short, stop and open the PR with what is finished.

---

## Job 1: eight more rooms, for landmarks that are still outside-only

**One pull request per room.** Same three-file format as issue #131, which worked well. Folder `art-review/rooms-v5/`. All three files of a room exactly the canvas size in the table.

1. `<name>.webp`: **the painting.** Cut-away isometric interior on plain black, same view, light and paint style as `art-review/rooms-v4/bucket.webp`. Back walls standing, front walls cut down low. No people, no animals.
2. `<name>-walk.png`: **the floor plan.** Pure white (#FFFFFF) where feet can stand, pure black (#000000) everywhere else, hard edges. Marker dots, filled circles 36 px across: **one red (#FF0000)** just inside the street door; **one blue (#0000FF)** where the keeper stands; **exactly four green (#00FF00)**, each on white floor in front of something worth looking at.
3. `<name>-front.webp`: **the front layer.** Transparent; holds, pixel for pixel as painted, **every thing a person can walk behind**: the cut-down front walls, door frames, arches, pillars, and **every free-standing piece of furniture, whole** (bars, tables, counters, cases, statues).

Rules:
- **A standing human is 228 px tall; an ordinary door is 260 px.**
- **Every walkway at least 120 px wide on the plan** (one room last time was too narrow). Everything reachable from the red dot.
- **Changed from last time:** the game now sorts the front layer by depth, so floor **behind** a bar, table or arch **may be white**. Let people walk all the way round things.
- Painted stairs that are not meant to be climbed stay black on the plan.
- In the pull request text, say what each green dot is in front of, left to right.

| # | Name | Canvas | Shape and contents |
|---|---|---|---|
| 1 | `singing-hippos` | 2304 × 1536 | **Two rooms and a yard door.** A bright, well-kept public bar with a long counter, brass rail and hand pumps; a back room with a skittle alley; hippo jugs on a shelf, a stuffed fish, window seats. |
| 2 | `butchers-eagle` | 2304 × 1280 | **Long low drovers' taproom.** A row of high-backed settles making stalls down one side, a huge open hearth with a spit, sawdust floor, a tally board (blank), drovers' sticks in a barrel, a serving hatch. |
| 3 | `curry-gardens` | 2048 × 1536 | **Dining room with a kitchen yard beyond an open archway.** Low tables with cushions and two with chairs, brass lamps, hanging rugs; yard with two clay ovens, a spice bench, sacks, strings of chillies. |
| 4 | `biers` | 2048 × 1280 | **A cellar bar down a flight of steps** (steps walkable). Low arched ceiling, a bar made from an old sarcophagus lid, coffin-shaped booths, cobwebbed candelabra, a large dog bowl by the fire, bottles of odd colours. Friendly, not frightening. |
| 5 | `boffo-joke-shop` | 2048 × 1280 | **Shop in an L round a central island counter.** Walls of masks, false noses, wigs and pointy hats on stands; barrels of rubber things; a rack of costumes; a workbench in the short arm with a half-painted mask. |
| 6 | `royal-art-museum` | 2560 × 1536 | **Grand gallery with a rotunda at one end.** Big gilt-framed paintings along the back walls (painted as vague landscapes and portraits, nothing copied), four statues on plinths you can walk round, a velvet rope, a guard's chair, and in the rotunda **one enormous empty frame** on the wall with a rope in front of it. |
| 7 | `dragon-sanctuary` | 2304 × 1536 | **A row of six brick pens down one side and a workroom on the other.** Each pen has a scorched back wall, a straw bed and a water bucket (no dragons painted); workroom with a stone sink, shelves of ointment jars, heavy gloves, a coal bin, a visitors' book on a stand. |
| 8 | `crumleys` | 2560 × 1536 | **Department-store ground floor: a wide hall with four island counters** you can walk round (gloves and ribbons, china, hats, toys), a grand staircase at the back (not walkable), a cash desk with overhead wires, tall display cases along the walls, a doormat and brass doors. |

## Job 2: seven more people

**One pull request.** Same format as the cast in `art-review/characters-v2/` (template `sergeant-colon.webp`): 1920 × 896 WebP, transparent, 6 columns × 2 rows of 320 × 448 cells, row 1 six idle frames, **row 2 a real six-frame walk** (legs clearly swap between frames 1 and 4, body bobs, arms swing; lowest pixel at y = 428). Plus a 256 × 256 portrait each in `art-review/characters-v2/portraits/`.

| File | Who |
|---|---|
| `trolls-head-barman.webp` | Barman of the Troll's Head: a scarred, enormous man in a leather apron, a club hanging from his belt, wiping a mug with a rag that makes it dirtier. |
| `stab-barmaid.webp` | Landlady of the Stab in the Back: ex-chorus, big hair, bigger voice, feather boa over a practical apron. |
| `artificer.webp` | Master artificer: wiry, magnifying lenses pushed up on the forehead, waistcoat full of tools, oil-stained fingers. |
| `hippos-landlord.webp` | Landlord of the Singing Hippos: round, cheerful, sleeves rolled, a hippo-shaped jug in hand. |
| `curry-cook.webp` | Klatchian cook: turban, long apron, ladle, proud moustache. |
| `museum-guard.webp` | Art museum attendant: too-big uniform coat, peaked cap, a ring of keys, bored to stone. |
| `dragon-keeper.webp` | Sanctuary helper: stout young woman in thick leather armour with scorch marks, heavy gloves, eyebrows mostly missing, a coal scuttle. |

## Job 3: outsides for twelve more street buildings, two for each of six more streets

**One pull request.** Same rules as issue #151 job 1: class S, footprint 4×4, **canvas exactly 576 × 960, front corner of the foundation at exactly (288, 896)**, door on the left-front wall, one picture sign at the front corner, and a `-lights` file with real lit windows. Folder `art-review/landmarks-v5/`.

| File name | Street | What it is |
|---|---|---|
| `upper-broad-way-stationer` | Upper Broad Way | Smart stationer by the Palace: window of sealing wax, ribbon and inkstands, a brass door plate (blank). Sign: an **inkwell**. |
| `upper-broad-way-clerks-eating-house` | Upper Broad Way | Clerks' eating house: steamed windows, a row of identical hats on pegs seen inside, a menu board (blank). Sign: a **knife and fork**. |
| `salis-street-music-shop` | Salis Street | Music shop by the Opera: fiddles and a tuba in the window, sheet-music racks (blank sheets), a metronome. Sign: a **lyre**. |
| `salis-street-florist` | Salis Street | Florist to the stage door: buckets of flowers crowding the pavement side, bouquets in the window, ribbons. Sign: a **rose**. |
| `body-street-undertaker` | Body Street | Sober undertaker: black paint, frosted window with a single urn, a hand bier leaning in a side passage. Sign: an **hourglass**. |
| `body-street-apothecary` | Body Street | Apothecary: big coloured carboys in the window, drawers and jars seen inside, a mortar by the step. Sign: a **mortar and pestle**. |
| `dimwell-rope-walk` | Dimwell Street | Rope-maker's: long low shed end, coils and hanks hung outside, a spinning wheel frame, tarred posts. Sign: a **knot**. |
| `dimwell-sailmaker` | Dimwell Street | Sail loft: wide upper doors with a hoist, canvas rolls, a bench with palm and needle, patched sail drying. Sign: a **sail**. |
| `three-lamps-lamp-shop` | Three Lamps Lane | Lamp and oil shop: window crowded with lanterns of every size, oil jars, wicks on cards; three lit lamps over the door. Sign: **three lamps**. |
| `three-lamps-locksmith` | Three Lamps Lane | Locksmith: a giant iron key over the door, window of padlocks and strongboxes, a grinding wheel. Sign: a **key**. |
| `edgeway-coaching-inn` | Edgeway Road | Small coaching inn: arched carriage entrance, a mounting block, a lantern over the arch, trunks stacked by the door. Sign: a **coach wheel**. |
| `edgeway-farrier` | Edgeway Road | Farrier's forge: open front with anvil and hearth glow, horseshoes nailed round the door, a hitching rail and trough. Sign: a **horseshoe**. |

## Job 4: one sheet of Sator Square and market clutter that fits tight spaces

**One pull request.** `art-review/landmarks-v5/street-props-sheet-3.webp`: **2048 × 512, 8 columns × 2 rows of 256 px cells**, transparent, one free-standing item per cell, 16 px clear margin, same view and light as the buildings. **Each item narrow: no wider than 150 px in its cell**, so it fits against a wall.

Row 1: narrow vegetable barrow · second-hand book barrow · tray of charms on a trestle · hot-chestnut tin on a brazier · fortune-teller's folding booth (closed curtain) · knife-and-scissor seller's tray on legs · flower seller's bucket stand · ballad seller's rack (blank sheets)
Row 2: milk churn pair · stack of egg crates · basket of live crabs · ladder with a paint pot · sandwich board (blank) · rain butt · sack barrow with two sacks · lost-property box with a single glove

## Check before each PR

Sizes exactly as stated. Room plans pure black and white plus the dots, four green dots each, walkways 120 px or more. Front layers line up with their paintings. Walk rows really step. Light sheets have lit windows. No letters, nothing clipped.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


---

# Also open: round after #152

**Art only. No code.** Period: the *Snuff* era (no railway, nothing steam-driven). No lettering anywhere. All designs our own. Jobs in order; pull requests as each job says; a contact-sheet PNG in each. If credits run short, stop and open the PR with what is finished.

---

## Job 1: ten more landmark rooms

**One pull request per room.** Exactly the three-file format and rules of issue #152 job 1 (painting, `-walk.png` plan with one red, one blue and **exactly four green** dots, `-front.webp` front layer holding every thing a person can walk behind; human 228 px, door 260 px, walkways 120 px or wider, floor behind furniture may be white, unclimbable stairs black). Style reference `art-review/rooms-v4/bucket.webp`. Folder `art-review/rooms-v6/`.

| # | Name | Canvas | Shape and contents |
|---|---|---|---|
| 1 | `university-great-hall` | 2560 × 1536 | **Vast dining hall.** Two long tables with benches running the length, a high table across the far end on a dais (dais walkable), a huge fireplace, banners (plain), a gallery above (not walkable), a trolley of covered dishes, an organ's pipes in one corner. |
| 2 | `ramkin-house` | 2560 × 1536 | **Hall, drawing room and library in a row** through wide doorways. Hall with a suit of armour and a dragon-proof umbrella stand; drawing room with worn sofas, a portrait wall (vague faces), a tea table; library with ladders, a globe and a desk heaped with Watch paperwork. |
| 3 | `lady-sybil-hospital` | 2304 × 1536 | **A ward and a dispensary.** Ward: two rows of iron beds with screens, a stove, a nurse's desk. Dispensary through an arch: shelves of bottles, a marble counter, scales, a sink, a row of clean white coats. Plain and very clean. |
| 4 | `the-tanty` | 2304 × 1536 | **Prison block round a central yard.** A gatehouse lobby with a desk and key board, a corridor of four cells with heavy doors (two open, showing a cot and bucket), and a small stone yard with a drain and a gallows platform's steps (steps not walkable). |
| 5 | `temple-of-blind-io` | 2560 × 1536 | **Round domed nave.** A ring of pillars you can walk between, a great statue on a central plinth (robed, face smooth where the eyes would be, small eyes carved round the plinth), an altar with offerings, rows of low benches, candle stands. |
| 6 | `hobsons-livery-stable` | 2304 × 1536 | **Stable built on ramps.** A ground-floor aisle between stalls (half-doors, no horses painted), a wide ramp going up (not walkable), a tack room with saddles and harness, a hay hoist, a tally desk by the door. |
| 7 | `inquirer-office` | 2048 × 1280 | **Cramped, loud newsroom.** A smaller, flashier press than the Times's; desks crammed at angles; walls papered with lurid picture proofs (blank shapes); a speaking tube; a dog basket; a locked cupboard. |
| 8 | `burleigh-and-stronginthearm` | 2048 × 1536 | **Showroom in front, proving range behind.** Showroom: crossbows and swords on velvet-lined wall racks, a glass counter, a ledger. Range through an open door: a long narrow alley with straw butts at the end and a firing bench. |
| 9 | `teemer-and-spools` | 2304 × 1536 | **Printing works in two halls.** Front office with a counter and sample books; works with two big presses, guillotine, drying racks, reams on trolleys, a strong room with a barred door at the back. |
| 10 | `bearhuggers-distillery` | 2304 × 1536 | **Still room and barrel store.** Two tall copper pot stills with swan necks and a tangle of pipe, a mash tun, a furnace door; store with barrels racked three high you can walk between, a tasting table with one glass. |

## Job 2: six shared shop interiors, each a different shape

**One pull request per room.** Same three-file format and rules. These serve the plain shopfronts on each street, so keep them free of any one shop's goods where the table says "bare". Folder `art-review/rooms-v6/`.

| # | Name | Canvas | Shape and contents |
|---|---|---|---|
| 11 | `shop-craft` | 2048 × 1280 | **Workshop with a counter across the front third.** Bench along the back with a vice and hand tools, a small forge or stove, shelves of part-made work, wood and metal stock in a rack. |
| 12 | `shop-fine` | 2048 × 1280 | **L-shaped showroom.** Glass counter, velvet display stands (bare), a tall mirror, a cushioned chair for the customer, a strongbox behind the counter. |
| 13 | `shop-food` | 2048 × 1280 | **Shop with a serving hatch to a back kitchen.** Marble slab counter, hooks and shelves (bare), a chopping block, an oven in the back room, flour sacks, a cat-sized gap under the door. |
| 14 | `shop-eating-house` | 2304 × 1280 | **Narrow eating room with booths down one side** and a counter with an urn down the other; a slate (blank); a stove; a coat rack. |
| 15 | `shop-dockside` | 2304 × 1280 | **Long shed store.** Open rafters, coils of rope and nets hung from beams, crates and barrels in rows you can walk between, a clerk's high desk by the door, wide cart doors at the far end. |
| 16 | `shop-office` | 2048 × 1280 | **Front office with two clerk's desks and an inner room.** High stools, ledgers on shelves, a letter press, a safe in the inner room, a bench for clients, a clock with no numerals. |

## Job 3: eight more keepers

**One pull request.** Same format as issue #152 job 2 (1920 × 896 sheet, 6 × 2 cells of 320 × 448, row 2 a real six-frame walk, lowest pixel at y = 428, template `sergeant-colon.webp`; plus a 256 × 256 portrait each in `art-review/characters-v2/portraits/`).

| File (in `art-review/characters-v2/`) | Who |
|---|---|
| `university-bledlow.webp` | A University bledlow (porter): bowler hat, striped waistcoat, huge ring of keys, immovable. |
| `ramkin-butler.webp` | The Ramkin butler: tall, grave, tailcoat, white gloves, a silver tray under one arm. |
| `hospital-doctor.webp` | A brisk doctor: rolled sleeves, long apron, black bag, spectacles on his forehead. |
| `tanty-warder.webp` | An old prison warder: stooped, kindly, enormous keys, a mug of tea, a tin of rat poison under one arm. |
| `priest-of-io.webp` | A plump priest: robes with small eye emblems, a staff, a collecting plate held hopefully. |
| `stable-hand.webp` | A stable lad: flat cap, straw in his hair, pitchfork, boots two sizes too big. |
| `inquirer-hack.webp` | A tabloid newsman: loud checked coat, bowler pushed back, notebook, a grin with too many teeth. |
| `weaponsmith.webp` | A dwarf weaponsmith in a fine waistcoat over mail, measuring callipers, a crossbow stock under one arm. |

## Job 4: outsides for the last named streets and for Hide Park

**One pull request.** Buildings: same rules as issue #152 job 3 (class S, footprint 4×4, **canvas exactly 576 × 960, front corner at exactly (288, 896)**, door on the left-front wall, one picture sign at the corner, `-lights` file with real lit windows). Folder `art-review/landmarks-v6/`.

| File name | Street | What it is |
|---|---|---|
| `holofernes-bookbinder` | Holofernes Street | Bookbinder: presses seen through the window, leather skins hung to dry, gold-tooled spines in a rack. Sign: a **closed book**. |
| `holofernes-engraver` | Holofernes Street | Engraver: copper plates and a magnifier in the window, proofs pegged on a line (blank). Sign: a **burin and plate**. |
| `polestaff-pole-shop` | Polestaff Lane | Seller of poles, staves and walking sticks: bundles stood outside by height, a rack of canes. Sign: a **staff**. |
| `polestaff-pet-shop` | Polestaff Lane | Pet and vermin shop: cages (shapes only, no animals), a tank, sacks of seed, a "swamp dragon accessories" barrel of fire tongs. Sign: a **birdcage**. |
| `quilldaisy-scriveners` | Quilldaisy Street | Public letter-writer: an open window with a writing slope, pots of quills, sealing wax, a waiting bench. Sign: a **quill**. |
| `quilldaisy-tea-rooms` | Quilldaisy Street | Genteel tea rooms: lace half-curtains, a cake stand in the window, a brass kettle sign bracket, flower boxes. Sign: a **teapot**. |
| `dont-look-back-fortune-teller` | Don't Look Back Lane | Fortune teller: purple door, beaded curtain, a crystal ball in the window, stars and moons cut into the shutters. Sign: an **open eye in a hand**. |
| `dont-look-back-lodgings` | Don't Look Back Lane | Cheap lodging house: tall, thin, washing on every sill, a row of boots on the step, a slate of rooms (blank). Sign: a **bed**. |
| `the-cut-fishmonger` | The Cut | Fishmonger: sloped marble slab under an awning, ice and seaweed, a scale, barrels of brine. Sign: a **fish**. |
| `the-cut-boatwright` | The Cut | Boatwright: a half-built skiff on trestles in an open-fronted shed, steam-bending box, oars in a rack. Sign: an **oar and adze**. |
| `broken-moons-astrologer` | Plaza of Broken Moons | Astrologer and almanac seller: a brass orrery in the window, star charts (no letters), a telescope on the roof. Sign: a **crescent moon**. |
| `broken-moons-glassblower` | Plaza of Broken Moons | Glassblower: a glowing furnace mouth seen inside, shelves of coloured bottles and globes, a blowing iron rack. Sign: a **glass flask**. |

And four Hide Park pieces, **class M (footprint 5×5, canvas exactly 688 × 1104, front corner at exactly (344, 1040))**, each with a `-lights` file:

| File name | What it is |
|---|---|
| `hide-park-gates` | The park's grand iron gates between two stone piers topped with lamps, a short run of railings each side, a keeper's sentry box. |
| `hide-park-bandstand` | An octagonal bandstand: iron columns, a pointed roof with a weathervane, steps, music stands (empty). |
| `hide-park-boathouse` | A timber boathouse on a small jetty, rowing boats stacked on a rack, oars, a ticket window (blank board). |
| `hide-park-speakers-corner` | Speakers' corner: three soapboxes and a small railed platform, a notice board (blank), trampled grass, a lamp post. |

## Job 5: the Pork Futures Warehouse (Mark asked for this one by name)

**One pull request.** The warehouse where pork that does not exist yet is stored until it does. It stands on Morpork Road, with its main door on Morpork Street. It is always bitterly cold.

**Outside:** `art-review/landmarks-v6/pork-futures-warehouse.webp` and `-lights.webp`. **Class L: footprint 6×6 cells, canvas exactly 800 × 1200, front corner of the foundation at exactly (400, 1136)**; all other rules as the landmark batches. A big, blank, windowless brick warehouse with a wide iron-bound double door on the left-front wall and a small wicket door in it. **Frost on everything**: white rime on the brick, icicles along the eaves and the door lintel, a faint cold mist rolling out under the door, frozen puddles at the foot of the wall. A hoist beam. Sign at the front corner: a **pig, drawn only in outline, as if not yet filled in**. `-lights`: one cold blue-white lantern over the wicket door (the only building whose light is not warm).

**Inside:** three files in `art-review/rooms-v6/`, name `pork-futures-warehouse`, **canvas 2560 × 1536**, same format and rules as Job 1 (painting, `-walk.png` with one red, one blue and exactly four green dots, `-front.webp`). **A huge cold store and a small office.** Store: rows of iron rails with meat hooks, and hanging from them **rows of pig carcasses painted pale, see-through and not quite there** (outlines and a ghost of colour, the far wall visible through them); ice on the walls and rafters, breath-mist, frost ferns on the floor, a few crates under tarpaulin. You can walk between the rows. Office in one corner, glassed in: a small stove (the only warm light), a high desk, ledgers of trades, a hat stand with a very thick coat.

## Check before each PR

Sizes exactly as stated. Room plans pure black and white plus the dots, four green dots each. Front layers line up with their paintings. Walk rows really step. Light sheets have lit windows. No letters, nothing clipped.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
