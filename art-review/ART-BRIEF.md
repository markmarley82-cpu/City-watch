# Art job: landmark buildings, so every street looks like itself

**Art only. No code, no game files, no changes outside `art-review/landmarks-v1/`.** Claude places everything in the game.

Mark wants to tell the streets apart by their buildings. These are named places from the books that stand in the city in the game's period. **Mark has set the period: the *Snuff* era** (after *Unseen Academicals*, before *Raising Steam*). So: the clacks is everywhere, the Post Office, Bank and Mint are busy, the Times is printing, there is **no railway and nothing steam-driven**, and goblins are only just starting to be seen in the city.

## Rules for every building (please follow exactly)

- **One building per file**, transparent background, WebP, painted in the same look as the city's existing houses. Match these three for angle, light, outline weight and colour: `godot/assets/city/centre/u-1c97f6c64cf2.webp`, `godot/assets/city/centre/u-93bb07589c6d.webp`, and `art-review/artisan-street-v1/smithy-day.webp`.
- **View:** the city's fixed 2:1 isometric view. Draw at **2× game size**: one ground cell is a diamond **112 px wide and 56 px tall**. Light from the upper left: the left-front wall is the brighter one.
- **Footprint and canvas** (w = cells along the left-front wall, d = cells along the right-front wall):

| Class | Footprint w×d | Canvas (px) |
|---|---|---|
| S | 4×4 | 576 × 960 |
| S-tall | 4×4 | 576 × 1400 |
| M | 5×5 | 688 × 1104 |
| L | 6×6 | 800 × 1200 |
| Tower | 4×4 | 576 × 2048 |

- **Where the building sits on the canvas:** the **front (lowest) corner of the foundation** is at `x = 64 + 56 × w`, `y = canvas height − 64`. From there the left-front wall's foot runs up-left 56 px across / 28 px up per cell; the right-front wall's foot runs up-right the same. So for class S the front corner is at (288, 896), the left corner at (64, 784), the right corner at (512, 784). The foundation must fill that diamond and not go outside it; roofs, signs and chimneys may overhang.
- **Scale:** an ordinary human door is **140 px tall**. Storey height about 190 px.
- **These are corner buildings:** both front walls face a street. Put the main door on the **left-front wall**, windows on both, and **one hanging sign on a bracket at the front corner** so it reads from both streets.
- **No lettering anywhere.** Signs are pictures only (the game writes the names).
- **No people, no animals, no ground, no cast shadow on the ground**, nothing cut off at the canvas edge.
- **Second file for night:** same name with `-lights`, same canvas, fully transparent except the window panes and lanterns that glow at night, painted warm yellow-orange. Pixel-aligned with the day file.
- Game copy and designs must be our own: do not copy any published Discworld illustration or cover.

Files go in `art-review/landmarks-v1/`, named exactly as below: `<name>.webp` and `<name>-lights.webp`.
**One pull request per batch, titled "Art: landmarks batch A" / "batch B". Do batch A first, in the order listed; if credits run short, stop wherever you are and open the PR with what is finished.**

## Batch A (most wanted)

| # | File name | Class | Place | What it is and how it should look |
|---|---|---|---|---|
| A1 | `the-bucket` | S | Gleam Street, off Treacle Mine Road | The Watch's own pub: quiet, plain, a little shabby, nobody else drinks there. Two storeys, low door, small leaded windows. Sign: a wooden **bucket**. |
| A2 | `times-office` | M | Gleam Street, beside the Bucket | The *Ankh-Morpork Times*: a big old shed turned print works. Wide double doors, tall windows black with ink, bundles of newspapers and a paper cart by the door, a stovepipe. Sign: a **printing press**. |
| A3 | `inquirer-office` | S | Gleam Street, facing the Times | The rival paper, cheaper and louder: narrow front, gaudy red paintwork, stacks of papers tied with string, pasted bills on the wall (blank shapes, no words). Sign: a big **staring eye**. |
| A4 | `treacle-mine-watch-house` | M | Treacle Mine Road | The old Night Watch station, rebuilt after it burned: squat, solid stone and brick, newer brick than its neighbours, barred ground-floor windows, a **blue lamp** over the door, a notice board. |
| A5 | `seamstresses-guild` | M | Corner of Sheer Street and Treacle Mine Road | A surprisingly smart guild hall: clean painted front, flower boxes, lace curtains, a polished door with a brass knocker. Tasteful, nothing rude. Sign: a **needle and thread**. |
| A6 | `gimlets-delicatessen` | S | Corner of Cable Street and Treacle Mine Road | A dwarf café: **low door and low windows** (dwarf height, about 100 px door), heavy stone lintels, iron shutters, a smoking flue, strings of sausages in the window. Sign: a **rat on a skewer**. |
| A7 | `stab-in-the-back` | S | Pseudopolis Yard, corner of Salis Street, facing the Opera House | A stage-door pub for singers and scene-shifters: dark timber, bottle-glass windows, old playbills on the wall (blank shapes). Sign: a **dagger through a theatre mask**. |
| A8 | `mrs-cakes-lodging-house` | S-tall | Elm Street | A tall, thin, respectable-but-odd boarding house for the undead and the unusual: four narrow storeys, heavy curtains, **shuttered attic**, a **large dog flap** in the front door, a bat box under the eaves. Sign: none; a brass plate by the door. |
| A9 | `hargas-house-of-ribs` | S | The docks | A greasy all-night eating house: steamed-up windows, a fat chimney pouring smoke, barrels and crates by the wall, a stained awning. Sign: a **rack of ribs**. |
| A10 | `dwarf-bread-museum` | S | Whirligig Alley | A tiny, dusty, earnest museum: narrow stone front, a glass case in the window holding one **loaf like a boulder** and a bread shaped like an axe head. Sign: a **loaf crossed with a hammer**. |

## Batch B

| # | File name | Class | Place | What it is and how it should look |
|---|---|---|---|---|
| B1 | `tower-of-art` | Tower | Unseen University | The oldest building in the city, 800 feet of it: a huge, ugly, crumbling round stone tower, no windows to speak of, small turrets and battlements at the top, moss, ivy and birds' nests growing out of the cracks. Fill the canvas height. No `-lights` file needed. |
| B2 | `university-gates` | L | Sator Square | The great gates of the University: a massive stone gatehouse with two enormous octagon-studded doors (one with a small wicket door), carved owls, a porter's window. |
| B3 | `gong-tower` | S-tall | Street of Bookkeepers at Audit Alley | A slim square clerk's time tower: a big bronze **gong** hanging in an open arch at the top with a striker, a ledger-neat front, a small door. |
| B4 | `artificers-workshop` | S | Street of Cunning Artificers | A working craftsman's shop, open-fronted: benches under a propped shutter, clock faces, cogs, half-built instruments (a harp frame), tools on pegs. Sign: a **cogwheel and compasses**. |
| B5 | `leonards-old-workshop` | S | Street of Cunning Artificers | A shuttered inventor's workshop, long locked up: boarded windows, odd contraptions rusting on the roof (a wind vane with wings, a pulley arm, a big brass lens), a padlocked door. No sign. |
| B6 | `short-street-toy-shop` | S | Short Street | A bright bow-windowed toy shop: a window crowded with wooden soldiers, a rocking horse, a dolls' house, paper streamers. Sign: a **jack-in-the-box**. |
| B7 | `trolls-head` | S | The Shades | The roughest pub in the city: leaning, soot-black, patched with planks, one window boarded, a door that has been kicked in and mended many times. Sign: a carved **stone troll's head**. |
| B8 | `butchers-eagle` | S | The cattle market | A drovers' pub: broad low front, mounting block and hitching rail, hay and a water trough, sawdust at the door. Sign: an **eagle holding a cleaver**. |
| B9 | `small-gods-cemetery` | M | Behind the Temple of Small Gods | Not a building: a small walled graveyard filling the 5×5 diamond. Low stone wall with an iron gate on the left-front side, crooked headstones, long grass, and a **lilac tree in bloom**. `-lights` file: one lantern at the gate. |
| B10 | `singing-hippos` | S | Pseudopolis Yard, corner of Lower Broad Way, facing the Watch House | A cheerful, well-kept pub: cream plaster, green woodwork, window boxes. Sign: two **hippos singing**. |
| B11 | `dragon-sanctuary` | M | Morphic Street, Ankh | The Sunshine Sanctuary for Sick Dragons: a sturdy brick building with **scorch marks round the windows and doors**, thick walls, iron shutters, a row of little kennels with stovepipes, buckets of coal. Sign: a small **dragon curled in a sun**. |
| B12 | `clacks-tower` | S-tall | Any rooftop row | A message tower: a small square brick base with a tall timber lattice mast and a grid of **eight square shutters** at the top (some open, some shut), ladder and platform. `-lights` file: the shutter lamps. |

## Two prop sheets (after the buildings)

**`street-signs-sheet.webp`**: 2048 × 1024, a grid of **8 columns × 4 rows of 256 px cells**, transparent, one item centred in each cell with 12 px clear margin, same view and light as the buildings. Small things Claude scatters along a street so it reads at a glance. Row by row:

1. Street of Cunning Artificers: hanging cogwheel sign · clock-face sign · workbench with vice · crate of brass tubes · anvil on a block · rack of tools · half-built clock case · barrel of springs
2. Street of Bookkeepers / Pleaders: hanging quill-and-ledger sign · abacus sign · stack of ledgers tied with tape · clerk's high stool and desk · scales sign · deed box · notice board (blank) · ink barrel
3. Treacle Mine Road (dwarf quarter): hanging pick-and-loaf sign · iron brazier · rack of axes for sale (shop goods) · stack of dwarf bread · low stone bench · mine lantern on a post · treacle barrel with a tap · small ore cart
4. Docks and cattle market: coil of rope · anchor · stack of fish crates · net on a drying frame · cattle pen hurdle · hay bale stack · water trough · tally board (blank)

**`street-stalls-sheet.webp`**: 2048 × 1024, a grid of **4 columns × 2 rows of 512 px cells**, transparent, one market stall per cell, foot of the stall 40 px above the cell's bottom edge, no people: dwarf ironmonger's stall · dwarf bread and rat-on-a-stick stall · Sator Square vegetable stall · Sator Square second-hand book stall · charm and amulet stall · fishmonger's slab · old-clothes stall · hot chestnut brazier cart.

## Check before you open the PR

- Canvas sizes exactly as the table. Front corner exactly at the stated pixel.
- Day and `-lights` files line up pixel for pixel.
- No letters, no people, no ground, nothing clipped.
- Include one contact sheet PNG per batch so Mark can look at them on his phone.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
