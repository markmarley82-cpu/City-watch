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
