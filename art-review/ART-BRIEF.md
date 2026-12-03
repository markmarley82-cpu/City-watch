# Art brief for ChatGPT (kept in step with issue #96)

## Read first
Read `AGENTS.md`. **Image files only. Do not change any code, data, tests or tools, and do not wire the art in.** Claude does that.

Credits are limited, so this is the **one master art brief**, in priority order. Do the jobs in order and stop when you run out; a finished Job 1 is worth more than four half-done jobs. Each job is a small number of images.

Style for everything: the **title poster** look (`godot/assets/ui/title-poster.webp`) and the existing cast in `art-review/characters-v2/`: painted storybook caricature. Not realistic, not anime. Original designs, not copied from any existing illustration.

---

## Job 1 (one image): Sergeant Colon, street sheet
He stands in Watch Square handing out every case, and a desk constable is standing in for him.

- File: `art-review/characters-v2/sergeant-colon.webp` (in that folder directly, **not** in a subfolder).
- Lossless transparent WebP, **1920 × 896**: 6 columns × 2 rows of **320 × 448** cells. Row 1 = idle, 6 frames (breathing, a shift of weight). Row 2 = walk, 6 frames, feet alternating properly.
- In every cell: figure centred on **x = 156**, soles on **y = 428**, facing down-left like the rest of the cast. Nothing crosses into the next cell.
- Size: about **335 px** head to sole and about 190 px wide. For scale, Carrot is 365 px tall in his sheet, Nobby 270.
- Who he is: a stout, red-faced Watch sergeant of very long service. Breastplate that no longer quite meets round the middle, sergeant's stripes, old Watch helmet, comfortable boots. The look of a man who has found the safest place to stand. Match the face in `godot/assets/portraits/colon.webp`.

## Job 2 (one image): buttons that fit the game
Mark does not like the current buttons (dark leather plate with brass studs and pale text, `godot/assets/ui/leather-plate.webp`): they look like a stock interface stuck over a painted game. Replace them with something that belongs to the title poster and the notebook art (`godot/assets/ui/watch-notebook-open.webp`).

- File: `art-review/ui-v1/button-plates.webp`
- Lossless transparent WebP, **340 × 440**: four plates stacked, each **340 × 110**, in this order top to bottom: **normal**, **hover** (a little brighter, as if catching lamplight), **pressed** (a little darker and pushed in), **key cap** (see below).
- Each of the first three is the same plate in a different state. It is stretched to any width, so: all ornament lives in the **corners (40 px wide, 30 px tall)**; the edges between corners repeat cleanly; the middle is plain and even with **no texture that would smear when stretched**. No text, no icons.
- Look: hand-painted like a small Ankh-Morpork shop sign or a worn Watch duty-board tag: aged cream or parchment-coloured face with a painted dark border and modest brass corner pins, slightly uneven like real signwriting. It must read well with **dark brown text** on it, over both day and night street scenes. Not glossy, not leather, not metal-heavy.
- Fourth plate, the key cap: within its 340 × 110 strip, a single **96 × 96** square tile at the left (x 0 to 96, y 7 to 103), rest of the strip empty. A small painted wooden or brass tag for showing a key such as "E" or "1"; plain middle, no letter on it.

## Job 3 (one image): the rest of the on-screen furniture
Everything below is currently drawn in code as plain boxes and triangles. One sheet replaces it all, in the same hand-painted sign-and-parchment look as the button plates in Job 2.

- File: `art-review/ui-v1/hud-sheet.webp`
- Lossless transparent WebP, **1024 × 512**. Each piece sits exactly in the rectangle given (x, y of its top-left corner, then width × height). Leave the rest of the sheet empty. No text or letters on any piece.
  1. **Speech bubble**: at (0, 0), 300 × 200. Cream paper with a thin dark painted edge, slightly uneven. It is stretched, so keep all character in the **40 px corners**, edges that repeat cleanly, plain middle.
  2. **Bubble tail**: at (320, 0), 48 × 40. A small downward-pointing tail in the same paper and edge, flat along its top so it joins the bubble.
  3. **Case line plate**: at (0, 220), 340 × 80. A long narrow dark plate for one line of pale text at the top of the screen, like a painted wooden street-name board. Stretched: 30 px corners, plain middle.
  4. **Minimap frame**: at (400, 0), 256 × 256. A worn brass or dark wood frame, **32 px thick, with the middle fully transparent**. Stretched: all detail in the corners.
  5. **Rubber stamp frame**: at (0, 320), 512 × 192. A blank office rubber-stamp impression: double ruled border with rounded corners, rough and patchy like real ink, **middle empty** (the word is added in code). Paint it in **pure white** on transparent so the game can tint it red or green. 48 px corners.
  6. **Pointer, gold**: at (700, 0), 64 × 80. A small hanging lantern or brass arrow pointing down, tip at the bottom centre (x 32, y 78). It bobs over a person's head.
  7. **Pointer, red**: at (780, 0), 64 × 80. The same pointer in a warm warning red, for someone you are chasing.
  8. **Ground ring**: at (700, 100), 128 × 64. A soft glowing chalk-yellow ellipse seen in perspective, marking where to walk to. Soft edges, mostly transparent in the middle.

## Job 4 (one sheet): a fight sheet for the salvage rig's owner
The case "Lights on the River" ends in a fight with the rig's owner, and he is borrowing the pickpocket's body.

- File: `art-review/characters-v2/combat/rig-owner.webp`
- Same format as every combat sheet in that folder: lossless transparent WebP, **1920 × 4032**, 6 columns × 9 rows of 320 × 448 cells. Rows in order: idle, walk, attack, guard, hit, shove, restrain, surrender, down. Six frames each. Centred on x = 156, soles on y = 428, facing down-left, nothing crossing into the next cell.
- Who he is: the same man as the street sheet `art-review/characters-v2/ship-chandler.webp` (same face, build and height), dressed for the river: sea boots, oilskin, and a **boathook** held in both hands. He attacks with a wide sweep of the boathook, guards with it held across his body, and in "surrender" he has dropped it and sat down on a coil of rope.

## Job 5 (one image): evidence you pick up in the street
Clues lying in the street are currently a gold glint. One sheet replaces all of them.

- File: `art-review/evidence-v1/evidence-sheet.webp`
- Lossless transparent WebP, **1792 × 768**: 7 columns × 3 rows of **256 × 256** cells, one object per cell, centred, nothing touching the cell edge.
- Each object is seen from **above and slightly in front**, to match the city's high viewpoint, sitting on a soft dark contact shadow, painted like the city's street clutter. They are shown small (about 45 px) on the cobbles, so each needs **one bold, readable shape and strong light-dark contrast**; no fine detail that vanishes when small. No text that needs reading.
- Cells, in this exact order, left to right:
  - Row 1: oilskin raincoat, folded · paper receipt · notice nailed to a scrap of board · tied bread sack · mail sack with two tags · muddy cart ruts · empty pie tin
  - Row 2: permit with a red wax seal · blue-glass lantern · wage book, open · small brass pin and gear · slip of paper tucked in a book · worn Watch badge · big iron hinge on painted canvas
  - Row 3: very large fish under a sheet · two receipts side by side · pot of bilious green paint · thick ledger, closed · curl of brass filings · small toothed timing wheel · bronze handbell on its side

## Job 6 (one image): street props for incidents and endings
Things that happen in the street currently have people but no objects.

- File: `art-review/evidence-v1/street-props-sheet.webp`
- Lossless transparent WebP, **1536 × 768**: 4 columns × 2 rows of **384 × 384** cells, one object per cell, centred, bottom of the object on **y = 340**, soft contact shadow, nothing touching the cell edge.
- Same viewpoint and paint as the city's own street clutter (carts, barrels, stalls in `godot/assets/city/watch-square/`): seen from above and slightly in front. Shown at about 60 to 110 px, so bold shapes.
- Cells, in this exact order:
  - Row 1: farm cart tipped over with one wheel off · big beer barrel on its side, rolling · ladder (leaning, drawn as if against a wall to its right) · washing line strung between two short poles, full of washing
  - Row 2: hawker's tray on a folding stand, steaming · handcart with a huge fish under a sheet · bronze temple bell upside down on a handcart · barrow loaded with four tied sacks

## Job 7 (eight small strips): painted hit effects for fights
Exactly as specified in issue #95. Do the first four first if credits are short: `hit-light`, `hit-heavy`, `hit-counter`, `block`.

## Job 8 (one image, a test): a figure drawn from the city's viewpoint
Mark's note on the current build: the figures "stand out like they don't belong". The cause is viewpoint. The city is painted from high up, looking down at an angle; the cast is drawn almost straight-on at eye level. This job is **one test sheet** so we can see the fix in the game before spending credits on the whole cast.

- File: `art-review/characters-v2/pilot-topdown/recruit-human.webp` (new subfolder, so it does not replace anything).
- Same format as every street sheet: lossless transparent WebP, **1920 × 896**, 6 × 2 cells of 320 × 448, row 1 idle, row 2 walk, centred on x = 156, soles on y = 428, facing down-left.
- The same character as `art-review/characters-v2/recruit-human.webp` (same face, kit and colours), but **seen from the same high angle as the buildings**: you see the top of the helmet and shoulders, the body is foreshortened, and the feet are clearly planted on the ground. About 300 px tall in the cell because of the foreshortening.
- Light him the way the buildings in `godot/assets/city/watch-square/` are lit, and mute the colours a little toward the city's palette. Keep the caricature style; only the viewpoint and lighting change.
- In the pull request, show his new idle frame pasted on a crop of a Watch Square ground tile next to the current one.

## Job 9 (three sheets, the expensive one): Detritus and the Piecemaker
Exactly as specified in issue #94. Leave this until everything above is done.

---

## Pass/fail for every job
- Exact pixel sizes and cell grids as written; transparent background; nothing outside its own cell.
- Same painted hand as the existing cast and city.
- Files only in `art-review/`. No other files touched.

## In the pull request
One contact sheet PNG per job, and one line per file confirming its size and grid.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
