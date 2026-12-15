# Art (ChatGPT): a lived-in city

Mark, 15 December 2026: make the city feel lived in, like a proper world from the books. One big job. The plan it
serves is `docs/LIVED-IN-PLAN.md`; read it and `docs/lore/CITY-WATCH-LORE-BIBLE.md` (section 6, "Communities and
everyday life") first.

Hand in **one pull request per batch below**, in order (A first), all in one go without stopping between them. Art only: image files in the folders named,
nothing under `godot/scripts/`, `godot/data/`, `godot/scenes/`, `godot/tests/` or `tools/`. Claude wires everything
and checks it in the game.

---

## The whole job, for ChatGPT (one block)

```
ART JOB: A LIVED-IN CITY (City Watch, Godot PC build). Repo markmarley82-cpu/City-watch.
Read first: docs/LIVED-IN-PLAN.md and docs/lore/CITY-WATCH-LORE-BIBLE.md section 6. Lore is king (Snuff era).
Art only. Do not wire anything; Claude does that.

WORK WITHOUT STOPPING. Mark has to keep typing "continue" when you stop after every small piece: do not do that.
Do not stop to report, summarise, ask questions or check in between figures, files or batches. Make every file
in a batch, then open that batch's pull request, then go straight on to the next batch in the same turn, A to E.
Only stop when all five batches are handed in, or if you truly cannot go on (then say exactly why, once).
If you run out of room in one reply, end with the single word CONTINUING and pick up at the very next file.

STYLE FOR EVERYTHING: match the title-poster look already in godot/assets/cast/street/ (painted storybook
caricature, warm and human, natural tones, NOT big-head anime, NOT photo-realistic). Put troll.webp, dwarf.webp,
townswoman.webp and mrs-cake.webp beside every new figure and make sure it sits with them. No text on figures.
Lossless transparent WebP. Every frame of a figure keeps the same foot point and the same scale.

STREET FIGURE SHEET (used for every new figure in A and C):
- 1920 x 1344 px, 6 columns x 3 rows, cells 320 x 448.
- Row 0 (y=0): idle, 6 frames, breathing/shifting weight.
- Row 1 (y=448): walk cycle, 6 frames, walking to the RIGHT (the game mirrors for left). Real steps, feet planted.
- Row 2 (y=896): BUSY loop, 6 frames, the figure doing its own thing (listed per figure). Loops cleanly.
- Feet centred at about x=150, y=428 in every cell. Nothing touches a cell edge.
- Visible height in the cell: human adult 330-350 px, dwarf 230-245, troll 400-430, child 215-230.
- Save to godot/assets/cast/street/<id>.webp. In the PR list each id, its visible height and foot point.

BATCH A: MORE KINDS OF FOLK (street figure sheets)
 1 troll-hauler: big old troll, lichen and moss on shoulders, sack apron. Busy: heaves a sack onto his shoulder.
 2 troll-young: smaller young troll in a too-small waistcoat. Busy: crunches a lump of coke like a snack.
 3 troll-woman: troll matron, shawl, string of polished stones. Busy: chatting, big hand gestures.
 4 dwarf-woman: dwarf woman, full beard, iron helmet, leather skirt-apron (dwarf women have beards). Busy: haggling, counting on fingers.
 5 dwarf-elder: old dwarf, long white beard tucked in belt, chainmail. Busy: taps the cobbles with a small hammer, listening.
 6 dwarf-apprentice: young dwarf, short beard, tool bag. Busy: counts coins into a pouch.
 7 lamplighter: lamplighter with a long pole and wick. Busy: reaches up and lights a lamp.
 8 street-sweeper: doorstep sweeper, besom broom. Busy: sweeping.
 9 washerwoman: sleeves rolled, basket of laundry. Busy: shakes out and pegs a sheet.
10 street-preacher: thin preacher of some small god, home-made sandwich board left BLANK. Busy: preaching, arm raised.
11 clacks-runner: boy with a satchel of clacks messages. Busy: reads a slip, scratches head.
12 gentlewoman: well-off lady with a parasol, for the grand streets. Busy: looks down her nose, fans herself.
13 goblin-porter: goblin porter carrying a bundle on his back, a working man with his own dignity (lore section 6). Busy: sets the bundle down, rubs his back.
14 golem: clay golem labourer, the chem slot in the forehead, plain work clothes, a small slate on a string. Busy: writes on the slate.
15 child-ball: street kid with a rag football. Busy: keepy-up with the ball.
16 child-hopscotch: street kid, girl. Busy: hopscotch.

BATCH B: BUSY LOOPS FOR FOLK ALREADY IN THE GAME
For each id below, ONE strip 1920 x 448 (6 frames of 320 x 448), the same figure, same scale and same foot point
as its existing sheet in godot/assets/cast/street/<id>.webp, so it lines up frame for frame.
Save to godot/assets/cast/street/<id>-busy.webp.
 docker: rolls a barrel along.  fish-vendor: holds up a fish and calls out.  produce-vendor: shouts with a hand to his mouth.
 townswoman: gossiping, hand on hip.  urchin: plays marbles, crouched.  dwarf: sharpens an axe on a stone.
 troll: leans on a wall, scratches his head.  inquirer-seller: waves a paper, shouting.  dibbler: offers a sausage-in-a-bun.
 scholar: reads a book while walking on the spot.  seamstress: threads a needle.  drover: leans on his stick.

BATCH C: SIDE QUEST FIGURES (street figure sheets, same spec as A)
17 librarian: the Librarian of Unseen University, a large orangutan, no clothes, dignified. Walk: knuckle-walking. Busy: holds up one finger ("Ook").
18 swamp-dragon: small swamp dragon, about knee height to a man (visible height 120 px, feet at the same foot point). Idle: wings flicking. Walk: waddle. Busy: cheeks puffing, small green flame, getting overexcited.
19 vampire-ribbon: thin, very polite vampire in a black frock coat with a black ribbon on the lapel (League of Temperance). Busy: lifts his hat.
20 clacks-towerman: clacks operator in a leather coat, fingerless gloves. Busy: works shutter levers.
21 clacks-manager: smooth young manager, waistcoat, ledger under arm. Busy: crosses something out.
22 flower-girl: poor flower girl with a basket. Busy: holds out a sprig of lilac.
23 fake-beggar: "beggar" whose rags are too clean and whose boots are brand new. Busy: rattles a tin cup.
24 poor-man-boots: thin working man in cracked cardboard-soled boots. Busy: looks down at his wet feet, sighs.

BATCH D: RALPH FETCHES A TREAT (Ledgsay's shop, same art as godot/assets/rooms/fx/loop-ralph.webp)
- Two sheets: godot/assets/rooms/fx/ralph-fetch.webp (day) and ralph-fetch-night.webp (night), lit to match the
  stationer paintings like loop-ralph and loop-ralph-night.
- Each 1408 x 432, 8 columns x 3 rows, cells 176 x 144, the same Ralph at the same scale as loop-ralph.
- Row 0: gets up from his bed, stretches, ears up (8 frames; the bed is NOT in these frames, Ralph only).
- Row 1: trotting to the RIGHT, a clean 8-frame loop (the game mirrors and moves him).
- Row 2: nose down, eats the biscuit, tail wagging, looks up pleased (8 frames).
- Plus godot/assets/rooms/fx/ralph-bed-empty.webp and ralph-bed-empty-night.webp: his bed alone, same size and
  position as in loop-ralph, with a bundle of tickets tied with string just showing under the blanket.

BATCH E: QUEST ITEMS AND EVIDENCE
E1. Item icons: godot/assets/ui/quest-items.webp, 1024 x 256, 8 columns x 2 rows, cells 128 x 128, painted like
    godot/assets/ui/shop-items.webp. In this order, row 0: dog biscuit; sausage-in-a-bun; bag of charcoal;
    heavy loaf; loaf of dwarf bread; overdue library book (old, chained-library style); sprig of lilac; small sack of
    coffee beans marked UBERWALD. Row 1: pair of good boots; pair of cheap cracked boots; bundle of toll tickets tied with string;
    Thieves' Guild receipt; golem's slate; clacks slip; tin begging cup; a small blank card (spare).
E2. Evidence close-ups, each 1000 x 720, like godot/assets/evidence/takings-book.webp, saved to
    godot/assets/evidence/<id>.webp. Painted, readable handwriting or print, era-right paper and ink:
    thieves-register: a page of the Thieves' Guild register for one night: columns date, street, member, licence no.,
          receipt issued. One line reads "Mr Ferret" on a street where an older line, months back, already shows a
          receipt issued to the same house.
    golem-receipt: a golem's paper of ownership. Text: "Received of the golem TUMBLESTONE the sum of four hundred
          dollars, being his own price in full. He belongs to himself." Signed, dated, wax seal.
    no-contract-note: a threatening note on cream paper, too fine for the job: "Your name has been put down.
          A fee of fifty dollars to the bearer will see it taken off. A FRIEND." No Guild crest.
    assassins-ledger: a page of the Assassins' Guild client book, neat columns (date, client, fee, status), with no
          entry for "Mr Thimble, Merchant".
    pitch-book: Queen Molly's pitch book for the Beggars' Guild, by street, in heavy handwriting; "Scoone Avenue:
          vacant" underlined.
    rune-bar: a close-up of a dark wooden bar top with an ugly dwarfish rune freshly carved, splinters still bright.
    overhead-slip: a clacks tower working slip listing the overhead codes; the line "GNU John Dearheart" with a
          pencil line through it, and a manager's initials beside it.
    loaf-file: a loaf broken open on a counter with an iron file baked inside.
    toll-bundle: a bundle of unused toll tickets tied with string, the same ticket design as
          godot/assets/evidence/toll-ticket-new.webp, sharp new seal.
    lilac-grave: a weathered gravestone in the Small Gods graveyard at dusk with an empty jar where a sprig of lilac
          should be. No legible names.

CHECKLIST FOR EACH PR: sheet sizes exact; every cell decoded; foot point the same in every frame; no cell edge
touched; style matches the existing street figures side by side (attach a side-by-side picture); list every file
with size, grid and what it is for. Say what you did NOT check.
```

---

## Notes for Claude when the art lands

- Street figures: add to `godot/scripts/street_people.gd` (3-row sheets: idle, walk, busy) and `godot/data/cast.json`
  via `tools/godot-cast.py`; existing figures get the busy strip from `<id>-busy.webp`.
- Ralph: `ralph-fetch` rows (stand, trot, eat) and `ralph-bed-empty` for the bed after he leaves it.
- Quest item icons replace placeholders in `godot/scripts/wares.gd` and the quest code.
