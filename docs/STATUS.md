# City Watch: where things stand

One page, kept up to date by Claude. Last updated: 15 December 2026.

## 15 December: a lived-in city (plan: docs/LIVED-IN-PLAN.md, art: issue #520)

**In the code and checked:**
- Street jobs: 19 kinds, dealt from a shuffled deck so the same kind never comes twice running. They pay 2–3 merit, a fight pays 3, and a lead pays 5–6. Three have a second step that turns up on the next stretch of street (pickpocket → fence, talk → debt, ask/knock → candles). `tests/incidents.gd`: 19 of 19 kinds met, second steps met, FAILS 0.
- 16 side quests, 4 at each rank from Recruit to Corporal. Whoever has the trouble waits on the street and calls you over; they're not on Colon's list or the duty board. Three of them end in a fight or a chase. `side_quest_street`: 16 of 16 start from the street (screenshots). `side_quest_play`: 16 of 16 played through in the real rooms and streets and filed in full. Both FAILS 0.
- New things to buy for them: a dog biscuit, charcoal and lilac. Before you take a side quest on, the tooltip on the thing it needs says who has been asking about it.
- Street life: folk walk further, stop in pairs to chat (with a "…" bubble), and queue at sellers. `street_moments`: Watch Square 14 of 23 chatted, all 23 walked more than 8 squares; Centre 8 of 23 chatted.
- Bug sweep: every test in `godot/tests` was run. One failure was mine (the items test didn't know the new things you can buy) and it's fixed. The others fail the same way on clean main: tool scripts that need environment variables (edge_view, room_depth, shades_mouth, checks, walk_overlay), stale pack scripts (pack_bridge, case_show, pack_flow), and sound_check's rain level.

**Waiting on art (#520), not checked:** 16 new folk (more trolls, dwarfs, kids and trades), the "busy" animations, Ralph walking over to eat the biscuit (only narrated for now), and the quest item icons. The new folk stay hidden until their art arrives.
**Not checked:** side quest fights and chases (the test counts them as won); the rest of the room tooltips weren't rewritten. Promotions may come faster now that the street jobs pay more and the side quests add merit; the merit thresholds are unchanged, as Mark asked.

**The game right now:** the consolidated build, everything finished on 9 December in one download.
Download: https://github.com/markmarley82-cpu/City-watch/releases/download/godot-pc-latest/CityWatch-windows.zip

# ⛔ The freeze is still on, for everything not listed here

**Mark, 8 December, 23:30:** everything stops until the story is resolved. On 9 December Mark cleared the
jobs below, and at 23:54 said to put every finished loose end into one build, all approved.

**Rule one: lore is king.** It sticks to the spirit of Sir Terry Pratchett.

---

## In this build (new on 9 December)

| What | Where it came from |
|---|---|
| **The chase.** The lad runs round the block, about 82 squares, not 11. Walk after him and it takes about 11 seconds; run and cut the corner and you head him off. The red dashes follow him. | #303 |
| **The whistle.** A big red arrow at the edge of the screen points to the trouble, and the red dashes lead there. | #304 |
| **Cheery's permit comparison.** In The Forged Permit, set the collected permit beside Cheery's reference. Every row can be picked; a wrong pick shows nothing; the wrong number, once found, is ringed and kept with the case, even after filing. | #308, art #307 |
| **Notebook bookmarks.** The seven tabs are bookmarks tucked into the top of the pages; the one in use stands prouder. | #310 |
| **Notebook wear by rank.** Wired, with ChatGPT's first wear art. It is too faint to notice; a stronger pass is asked for in #312. | #310, art #311 |
| **Behind buildings.** When a building hides you, a wider window opens through it (and through the buildings beside it) so you can see the street you are in. The red dashes show faintly over rooftops, so the way never seems to stop at a wall. First pass, aimed at the mouth of the Shades. | branch fix/shades-hidden-streets |
| **The compact Music Shop.** ChatGPT's smaller room, with the four things to look at re-ordered to match. | art #299 |

## Fixed on 10 December, after checking the build

| What | |
|---|---|
| **The lad could vanish mid-chase.** Go through a door or reload during the chase and he was gone, with the game still telling you to collar him in an empty yard. Now he is standing where he stopped. | fixed |
| **Door prompts during the chase.** "Enter Smithy" no longer pops up while you are after him. | fixed |
| **The permit case contradicted its pictures.** It said the seal was crooked and the wrong red, and the issuing clerk explained the seal away at the end. Both now fit Mark's ruling that the seal is not the clue. | fixed |
| **Spotting the wrong number counted for nothing.** There is now a better report for Colon that needs the wrong number and the clerk's name. | fixed |

## New on the evening of 10 December

| What | |
|---|---|
| **Rooms are lit by daylight in the day.** The game was dimming every room to an orange half-light at any hour. Now a room shows as painted by day, and warm lamplight comes up from dusk. | code |
| **The compact florist**, in daylight. Smaller, cooler, and it matches its outside. | art #301 |
| **Stronger notebook wear.** You can tell a Recruit's book from a Corporal's at a glance. | art #313 |
| **The Witnesses page** keeps what each witness said and where, even after the case is filed. | ChatGPT's code #314, reviewed |

## Not in this build, on purpose

| What | Why |
|---|---|
| The other notebook pages: Suspects, Timeline, Clippings | Not started. Witnesses is done |
| The pet shop (#300) | Sent back to ChatGPT: still too big, and brick outside but plaster inside |
| ChatGPT's story critique (#302) | Words only. Its points are already in the story notes |

## What the notebook check found (job #305), still to do

- Evidence was only sentences. **Started:** the permit comparison is the first picture evidence.
- Witness notes keep nothing of what was said.
- The Suspects page only works for the Brass Bridge case.
- The notebook does not open indoors. Only the permit comparison does, so far.
- Finding the wrong number does not yet change how you can file The Forged Permit. Left alone on purpose.
- The notebook button on the street is small and easy to miss.

---

## Working on the play test, from 10 December 22:45 (Mark said go)

Agreed by Mark, Claude and ChatGPT: `docs/playtest-2026-12-10/PROPOSAL.md` and ChatGPT's review. Split so nobody treads on anyone:

| Who | What | Job |
|---|---|---|
| 🔧 Claude | The Brass Bridge trip, carter to chase to report; clicking on the streets (right-click walks); fight wording; the notebook's Close; street incidents | this page |
| 🎨 ChatGPT | A genuine and a fake Watch notice for the Brass Bridge comparison | #326 |
| 🎨 ChatGPT | The smithy fire, a small looping pilot | #327 |
| 🔧 ChatGPT | Rooms: hover tips instead of gold triangles, click the doorway to leave, doorway and feet, the cobbler's boots (`room.gd` only) | #328 |
| 🔧 ChatGPT | The title on the main menu | #329 |
| 🎨 ChatGPT | Already open: pet shop redo (#300), stationer redo (#318), old-house list (#319, waits on Mark), fight mock-ups (#325, waits on Mark) | |
| 👤 Mark | Which cases belong to which rank (needed before cases are locked by rank) | |

## Mark's play test, 10 December evening: the notes

About half an hour: the opening, the chase, two street incidents, three shops. Further than ever before.
Mark took screenshots in order. Who does what is Claude's first guess, to agree before any work.

**Good**
- The lantern icon shows on Windows.
- The chase: "a good chase", long route, ducking down alleys.
- The guard counter works. The domestic (rolling pin, tankard) is "a good touch". The cobbler's looks well; the smithy looks nice.
- The whistle arrow led him to the purse snatching.

**Opening case**
- 🔧 Gold circle and arrow beside the carter with nobody there; the lookout only appears when you walk into it.
- 🔧 The text says he was cornered in a dead-end yard; on the map it was not one.
- 🔧 Nobby's "Street distraction": nothing says what it does. It said the lad was on the floor; he never went down.
- 🔧 After the fight the lad vanishes (maybe behind a building) but "ask what he was doing" still works.
- 🔧/story **The notice tells you its own clues** ("upside-down Watch stamp, no officer, no end time"). Mark: "I should have to discover that", as with the permit comparison.
- 🔧 Two doors open straight onto the river by the Watch Outpost; the one you need is hidden. Red line leads to an empty spot (probably the notice).
- 🔧 Screens crowded: big text, too many options, hard to tell what is going on.
- 🔧/story Closing: the only way on was "close the case, man behind it not proved" or give up. It felt like it gave up on him.
- 🔧 Back in Watch Square, Colon was not standing at his arrow; clicking the empty arrow made him talk and pay 3 merit.

**Street incidents**
- 🔧 Purse snatch: "he's gone" while still in plain sight, then he vanished.
- 🔧 Push the cart: good, but over before he realised he had done it.
- 🔧 Fight wording: "Shield bash" with no shield; "talk him into giving up" when fighting her.
- Idea: throw a Dibbler sausage. Idea: siding with one party in a domestic (both were arrested).

**Rooms**
- 🔧 **Gold triangles everywhere, hard to click** (the keeper stands over them), and they mark things that do not matter. Mark's rule: no markers on ordinary things. Hover for a second or so and a small text box pops from the cursor's bottom right; move on and nothing shows. Gold markers only for what matters to the story, small clues included.
- 🔧 Layering problems inside and outside (two cobbler's screenshots). The smithy door frame: no door, a black square missing from the wall behind.
- 🔧 No way to leave a room by clicking: only E.
- 🎨 Pet shop "looks terrible" (old room; the redo is with ChatGPT).
- 🎨 Rooms should feel alive with their trade: the smith hammering, bellows pumping, fire roaring, a bit of smoke. All rooms, each with its own.
- Lore: the cobbler should sell a cheap pair and a dear pair of boots (Vimes's Boots theory).

**Controls and screens**
- 🔧 **Right-click to walk, left-click to use.** He kept walking into buildings by accident.
- 🔧 The notebook's Close button does not work.
- 🔧 No title text on the main screen.
- Windows "protected your PC" warning: harmless; a paid signing certificate is the only cure.

**Asked about:** day and night duty shifts. There are none yet (see Ideas).

## THE BIG ONE: the story

**Not built. The shape is drafted and waits for Mark to agree it.**
Notes: [docs/STORY-NOTES.md](STORY-NOTES.md)

Where it stands after the brainstorm with ChatGPT on 9 December (all of it a proposal until Mark says so):

- **The idea:** the helpful stationer who checks everyone's papers for free is the man behind the forgeries.
  He wants a paid, compulsory seal on every paper, with himself running it. Mark liked "the villain is selling
  the cure".
- **Six beats** from Recruit to Corporal, using the four ranks the game already has.
- **A twist Mark agreed:** you catch the forger and the fakes carry on.
- **Small:** the opening and two existing cases carry the thread, plus about three new ones. The rest stay
  ordinary Watch work.
- **Mark's test for every idea:** lore, fun, serves the game, not complicated.
- **Dropped by Mark:** the Engravers' Guild (old news by this era).
- **Still open:** his name; whether Leonard of Quirm is cut; whether you would spot the matching paper yourself.

What the game has today, checked against its own case data: all 28 cases open from the start, most tiny,
none connected, no Patrician, and rank does little.

---

## Everything Mark has raised: NOT done yet

**Who does it:** 🎨 = art, so it is **ChatGPT's**. 🔧 = code, so it is **Claude's**. 👤 = waiting on **Mark**.
Claude never does art. If a job needs both, the art comes first.

| Who | What you said | Where it stands |
|---|---|---|
| 🔧 Claude | The chase after the lookout is far too short | **Done, in this build** |
| 🔧 Claude | A whistle sounds and nothing shows where it came from | **Done, in this build** |
| 🔧 Claude | The Shades and the outer streets look walled off by ordinary houses | **First pass in this build.** The ground was always walkable; the way in was hidden behind buildings. Now you can see through, and the dashes show over roofs. Tell me if it still looks shut |
| 🔧 Claude | Buildings overlap and are layered wrongly (by the Engraver, the Outfitter, the Bookbinder) | Not started. ChatGPT's tool to list them is in the project but not used yet |
| 🔧 Claude | Some "talk to" markers have nobody standing there | Partly. Witnesses now get the mark over their head, but I have not checked every case. If a figure is missing, drawing it is 🎨 ChatGPT's |
| 🔧 Claude | The compact Music Shop | **Done, in this build** |
| 🎨 ChatGPT | Some old houses look low-resolution and a different style | 3 repainted as a trial, in the game. **Started 10 December (#316):** ChatGPT lists the other 44 for Mark to confirm, then repaints ten at a time |
| 🎨 ChatGPT | Shop interiors are too big for what is in them, too samey, too orange | **Started 10 December (#315):** six rooms of their own for the places nearest the start (Outfitter, Engraver, Bookbinder, Stationer, Apothecary, Gimlet's). Florist (#301) and pet shop (#300) are done and waiting for Claude to check |
| 🎨 ChatGPT | Interiors do not match the outside of the building | **Started 10 December**, as part of #315: each room painted to match its outside |
| 🎨 then 🔧 | Fights "need a little something more" (from 3 December) | **Started 10 December (#317):** ChatGPT paints three mock-up options for Mark to choose from. Nothing goes in the game until he picks |
| 👤 Mark | Movement and layering still worry you | Waiting for you to play and tell me |
| 👤 Mark | It is not quite the game you imagined | Open. Waiting for you to play one sitting straight through and say what you see |

## Everything Mark has raised: DONE (in earlier builds)

**Streets and moving about**
- Cobbles that look open can be walked on; 92 ordinary houses that blocked a way through are gone
- A paper seller standing by a door gets "talk", not "enter"
- The 40-foot lookout and the giant cart drivers are the right size

**Knowing what to do**
- A large "Next: …" line at the top middle, for every case
- A big button low in the middle of the screen for what you can do where you stand
- Works from a few steps away; you need not stand in the circle
- Several things to do are numbered: press the number, click, or walk to it
- Door rings only show close up, so they are not taken for case markers
- Closing a case says so, and warns when the man behind it is not proved
- The way is a red dashed line
- The banner no longer covers the notebook tabs

**Cases**
- Cases are walked, not played from the desk
- Leads happen inside the building they name (the Mended Drum, the Temple, the Market Hall, the guilds)
- Pointing at a witness picks the witness, not the door behind (tested on the clerk by the Watch Outpost)
- The robbed carter has his cart on Brass Bridge

**Rooms**
- Click the keeper to talk; the mark hangs over the keeper's head
- Six shops have a room of their own: music, pets, florist, barber, wine, goldsmith

**Start of the game**
- Your name is signed on the oath; the unreadable name box is gone
- No side buttons until you are sworn in
- The Watchman on the title painting is off the roof
- The exe has the game's own icon
- A loading screen

**Sound**
- Music and sound effects cut to well under half

**Papers and lore**
- Papers come from street sellers, not the main menu; Ron sells only the Times; the Inquirer has its own hawker
- Dwarf recruits send a fifth of their pay home
- "Lore is king" is rule one; book ranks (Captain Angua, Sergeant Littlebottom); the lore bible is in the project

**Street life**
- Chimney smoke, cats, washing lines, hanging shop signs, painted map marks

---

## Ideas (just riffing: not agreed, not started, nobody is working on them)

- **Day and night duty shifts** (Mark, 10 December). The game has a clock, day and night light and shops that shut, but no shifts. Not designed yet.

- **Good cop, bad cop.** How you finish fights gives you a name in the city. Always knocking people out gets you
  known as a bit of an ass. It should change **how the city treats you**, not make fights easier: a feared
  copper must not get a free ride just because everyone surrenders. Both ways should cost something (for
  example: feared, and witnesses clam up; fair, and people talk but chancers try their luck). The papers could
  pick it up. Mark, 8 December: the combat is pretty good but something is missing, some kind of progression.

## On hold, on purpose

- **The blind play-test review.** Not asked for. Mark wants the art sorted first.

## What ChatGPT is doing

- The three rank-wear pictures for the notebook (job #309).
- Checking Claude's fixes by eye.
- Everything else of its own is frozen: the florist and pet shop interiors (#300, #301) are painted and waiting.
- Its story critique (#302) is already folded into the story notes, so that pull request can be closed.

## What Mark needs to do

- Download the build above and play the opening: the oath, Brass Bridge, the chase. Then try the mouth of the Shades.
- If you get to The Forged Permit: record the seal in the Guild Archives and try the comparison.
- Say what is right and wrong. Claude collects the notes and starts nothing until you say go.

## How we work

- When Mark is giving notes, Claude listens and collects them. Nothing starts until Mark says go.
- Lore is king: stay as close to Sir Terry Pratchett's books as we can. Snuff era. A personal game, not for release.
- **Art is ChatGPT's, always.** Claude does not draw, paint or make pictures; it writes the art job and puts the result in.
- Claude leads the code. ChatGPT does code only on jobs Claude raises. No art drawn by code.
- Not tested: Windows. Claude's checks run on Linux.

## 11 Dec 2026, overnight: play-test fixes and a bug sweep (build 97943bf)
- In: right-click to walk / left-click to use (streets and rooms), click a room's doorway to leave, notebook Close
  on its own top layer, Brass Bridge trip fixes, thief stays chaseable in sight, visible cart push, incidents never
  behind houses.
- Sweep: every script and data file loads; all 99 tests run. Fixed: old saves missing bridge fields, delayed street
  actions outliving the street, cart's late line clearing the next incident, witness statements on a bare record.
- Out-of-date tests (not game faults): case_show, pack_bridge, pack_flow (old sign-up), shop (fight items changed
  shape); env-driven shot tests need their settings (checks ROW, edge_view, room_depth, shades_mouth, walk_overlay).
- Still to do: buildings drawn over each other (item 10, second half). ChatGPT: #326, #327, #328 (rest), #329.
