# Art brief for ChatGPT (kept in step with issue #114)

## Read first
Read `AGENTS.md`. **Image files only. Do not change any code, data, tests or tools, and do not wire the art in.** Claude does that.

This is the **next-level brief**: everything from the last brief (#96) is in the game. Jobs are in priority order; do them in order, finish each before the next, and stop when credits run out.

Style for everything: the title-poster caricature look of the existing cast in `art-review/characters-v2/`. Original designs, not copied from any existing illustration.

**The standard street sheet** (used by Jobs 1 and 3): lossless transparent WebP, **1920 × 896**, 6 columns × 2 rows of **320 × 448** cells. Row 1 = idle (6 frames, breathing or a small fidget). Row 2 = **a real six-frame walk**: left foot forward, passing, right foot forward, passing, arms swinging opposite the legs, frame 6 leading back into frame 1. In every cell the figure is centred on **x = 156** with soles on **y = 428**, facing down-left, and nothing crosses into the next cell. For scale: Nobby is 270 px tall in his cell, Carrot 365.

---

## Job 1 (six sheets + six portraits): the people each case ends with
Every case now ends on the street with one particular person: someone you chase, or someone who walks up for the last word. At the moment they are played by ordinary townsfolk who do not look like the description the game speaks aloud. Six of them are described in so many words, so draw those six.

Each needs a standard street sheet at `art-review/characters-v2/<name>.webp` **and** a portrait at `art-review/characters-v2/portraits/<name>.webp` (**256 × 256**, head and shoulders, same framing as the other portraits there, transparent background).

1. `lad-red-cap`: a quay lad of about fifteen in a **bright red knitted cap**, too-short trousers, a paste brush sticking out of one pocket. Quick and shifty. About 285 px tall. His walk row is a **run**.
2. `phantom-watchman`: a skinny message-runner dressed up as a watchman: a **Watch helmet thirty years out of date and a size too big** that slips over his eyes, a faded tunic, and a "badge" that is plainly **the lid of a jam jar**. Earnest, not sinister. About 300 px. His walk row is a **trot**.
3. `tight-coat-man`: an embarrassed middle-aged man in an **oilskin raincoat two sizes too small**, brass buttons straining, sleeves ending well above the wrists. About 320 px. An awkward, apologetic walk.
4. `barrow-man`: a heavy-set man with **flour up both sleeves** and a floury apron, baker's cap pulled low. About 325 px. His walk row is a **lumbering run**.
5. `fish-debtor`: a big, aggrieved dock hand with rolled sleeves, a **fish-scale-spattered leather apron** and a docker's hook at his belt. About 335 px. His walk row is a **run**.
6. `drawings-man`: a thin, nervous draughtsman in an ink-stained coat with a **long roll of technical drawings under one arm** and a pencil behind his ear. About 315 px. A quick, stiff walk, clutching the roll.

## Job 2 (eight sheets): the recruit runs and picks things up
The player's own figure only has "stand" and "walk". When you hold Run they just walk faster, and when you pick up a clue nothing happens. One extra sheet per recruit fixes both.

For each of the eight existing recruit sheets (`recruit-human`, `recruit-human-plate`, `recruit-human-dark`, `recruit-human-dark-plate`, `recruit-human-female`, `recruit-human-female-plate`, `recruit-dwarf`, `recruit-dwarf-plate`; skip the troll for now) add a new file beside it: `art-review/characters-v2/<same name>-actions.webp`.

- Same format as the standard street sheet: 1920 × 896, 6 × 2 cells of 320 × 448, same centre (x = 156) and foot line (y = 428), same person, kit, colours and height as that recruit's existing sheet.
- **Row 1 = run**, six frames: a proper leaning run, longer stride than the walk, one hand holding the helmet on or the truncheon steady.
- **Row 2 = pick something up**, six frames, played once: (1) standing; (2) bending; (3) crouched, reaching down to the ground in front; (4) lifting a small object; (5) straightening, looking at it in the hand; (6) tucking it away, back to standing. The feet do not move.

## Job 3 (four sheets): street animals in the same style as the people
The dog, goose, cat and pigeons are from an older, more realistic set and are very small. Redraw them as characters in the cast's style, each on a standard street sheet (the animal is small inside its 320 × 448 cell; keep feet or paws on **y = 428**, centred on x = 156).

- `art-review/characters-v2/sausage-dog.webp`: a small scruffy terrier with a **string of sausages in its mouth**. About 95 px tall. Row 1 sitting, wagging. Row 2 running flat out, sausages streaming behind.
- `art-review/characters-v2/market-goose.webp`: a large, self-important white goose. About 125 px tall. Row 1 standing, head turning. Row 2 waddling, neck stretched forward.
- `art-review/characters-v2/street-cat.webp`: a lean alley cat. About 75 px tall. Row 1 sitting, washing a paw. Row 2 trotting.
- `art-review/characters-v2/street-pigeons.webp`: a group of three pigeons. About 60 px tall. Row 1 pecking at the cobbles. Row 2 taking off (wings up, lifting, gone by frame 6: frame 6 nearly empty).

## Job 4 (one image): map and fight furniture
The big map and the bars in fights are still plain shapes drawn in code. One more sheet in the same hand as `art-review/ui-v1/hud-sheet.webp`.

- File: `art-review/ui-v1/map-sheet.webp`, lossless transparent WebP, **1024 × 512**. Each piece exactly in its rectangle (x, y of top-left, then width × height); leave the rest empty. No text or letters.
  1. **Map parchment**: (0, 0), 384 × 256. Aged map paper with faint stains and fold lines, slightly darker at the edges. It is stretched: all character in the **48 px corners and edges**, an even plain middle.
  2. **Compass rose**: (400, 0), 160 × 160. Hand-inked, eight points, no letters.
  3. **Marker, you**: (576, 0), 64 × 64. A tiny Watch helmet seen from the front.
  4. **Marker, door**: (648, 0), 64 × 64. A small arched doorway.
  5. **Marker, case**: (720, 0), 64 × 64. A small open notebook with a pencil.
  6. **Marker, trouble**: (792, 0), 64 × 64. A small brass whistle.
  7. **Marker, street name scroll**: (576, 80), 256 × 48. A small blank banner scroll, stretched: ends in the outer 24 px.
  8. **Bar frame**: (0, 272), 320 × 40. An empty brass-and-wood frame for a health bar, **middle transparent**, stretched: caps in the outer 20 px.
  9. **Bar fill, green**: (0, 320), 64 × 24, and **bar fill, amber**: (72, 320), 64 × 24. Painted enamel strips that tile sideways; no end caps.
  10. **Turn banner**: (0, 360), 420 × 72. A painted ribbon banner for the words "Your turn", blank, stretched: tails in the outer 60 px.

## Job 5 (four sheets, last): the carts
`godot/assets/carts/` holds four cart-and-driver sheets in the older style. Only if everything above is done: repaint each **at exactly the same size, grid and positions** (577 × 1153, 4 columns × 8 rows, one row per direction, four frames each) in the cast's painted style, drivers as caricatures, horses with more character. Save as `art-review/carts-v2/<same file name>`.

---

## Pass/fail for every job
- Exact pixel sizes, grids, centres and foot lines as written; lossless transparent WebP; nothing outside its own cell or rectangle.
- Walk and run rows really move: legs clearly in different positions frame to frame, feet alternating.
- Same painted hand as the existing cast.
- Files only in `art-review/`. No other files touched.

## In the pull request
One pull request per job, with a contact sheet PNG and one line per file confirming its size and grid.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
