# City Watch: where things stand

One page, kept up to date by Claude. Last updated: 9 December 2026, 23:30.

**The game right now:** build #111. **Unchanged today.** Nothing below is in it until Mark says "merge".
Download: https://github.com/markmarley82-cpu/City-watch/releases/download/godot-pc-latest/CityWatch-windows.zip

# ⛔ The freeze is still on, with four jobs Mark has cleared

**Mark, 8 December, 23:30:** everything stops until the story is resolved. That still stands for everything
not named here. On 9 December Mark said "go" to these, one at a time, and nothing else:

1. The three fixes: the chase, the whistle, and the mouth of the Shades.
2. The notebook as an investigation tool, starting with one scene: Cheery's permit comparison (job #305).
3. Notebook bookmarks and rank wear (job #309).

**Rule one: lore is king.** It sticks to the spirit of Sir Terry Pratchett.

---

## Finished and waiting for Mark to say "merge"

Each is on its own branch, tested on Linux, and **not in the download**. Merging builds a new download.

| Pull request | What it does | Tests |
|---|---|---|
| [#303](https://github.com/markmarley82-cpu/City-watch/pull/303) | **The chase.** The lad ran 11 squares and it was over in 1.9 seconds. Now he runs round the block, about 82 squares. Walk and it takes about 11 seconds; run and cut the corner and you head him off in about 7. The red dashes follow him. | 0 fails |
| [#304](https://github.com/markmarley82-cpu/City-watch/pull/304) | **The whistle.** A big red arrow at the edge of the screen points to the trouble, and the red dashes lead there. Before, the only sign was a tiny triangle half under a plate. | 0 fails |
| [#308](https://github.com/markmarley82-cpu/City-watch/pull/308) | **Cheery's permit comparison.** In The Forged Permit, set the collected permit beside Cheery's reference in the notebook. Every row can be picked; a wrong pick shows nothing; find the wrong number and it is ringed and kept with the case, even after filing. Includes ChatGPT's permit art (#307). | 17 checks, 0 fails |
| [#310](https://github.com/markmarley82-cpu/City-watch/pull/310) | **Notebook bookmarks and rank wear.** The seven tabs are bookmarks tucked into the top of the pages; the one in use stands prouder. The book's wear by rank is wired and waits for the art. Sits on top of #308. | 0 fails at 720p and 1080p |

**Merge order if you want all of it:** 303, 304, then 308, then 310.

## In hand

| Who | What | Where it stands |
|---|---|---|
| 🎨 ChatGPT | Three rank-wear pictures for the notebook (job #309) | File names and measurements are on the job. Not delivered yet |
| 🔧 Claude | The mouth of the Shades: people and paths hidden behind buildings | Next. ChatGPT's check says the ground is walkable and the path is just hidden, so it is draw order, not the ground |
| 🔧 Claude | One shop, outside against inside: is it wired wrong or painted wrong | After the Shades |

## What the notebook check found (job #305), still to do

- Evidence was only sentences. **Started:** the permit comparison is the first picture evidence.
- Witness notes keep nothing of what was said.
- The Suspects page only works for the Brass Bridge case.
- The notebook does not open indoors. Only the permit comparison does, so far.
- Finding the wrong number does not yet change how you can file The Forged Permit. Left alone on purpose.
- The notebook button on the street is small and easy to miss.

---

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
| 🔧 Claude | The chase after the lookout is far too short | **Fixed, waiting to be merged** (#303) |
| 🔧 Claude | A whistle sounds and nothing shows where it came from | **Fixed, waiting to be merged** (#304) |
| 🔧 Claude | The Shades and the outer streets look walled off by ordinary houses | Next. Cleared by Mark. The ground can be walked; the way in is hidden behind buildings |
| 🔧 Claude | Buildings overlap and are layered wrongly (by the Engraver, the Outfitter, the Bookbinder) | Not started. ChatGPT's tool to list them is in the project but not used yet |
| 🔧 Claude | Some "talk to" markers have nobody standing there | Partly. Witnesses now get the mark over their head, but I have not checked every case. If a figure is missing, drawing it is 🎨 ChatGPT's |
| 🔧 Claude | The compact Music Shop | Art is in. The room is rebuilt on my side but **not in the game**. Waiting on your go |
| 🎨 ChatGPT | Some old houses look low-resolution and a different style | 3 repainted as a trial, in the game. 44 more to paint. 👤 **Waits on your verdict** on those three |
| 🎨 ChatGPT | Shop interiors are too big for what is in them, too samey, too orange | Florist (#301) and pet shop (#300) reworked and waiting. Frozen: not looked at or put in |
| 🎨 ChatGPT | Interiors do not match the outside of the building | Not started |
| 🎨 then 🔧 | Fights "need a little something more" (from 3 December) | Not started. Needs deciding what "more" is first |
| 👤 Mark | Movement and layering still worry you | Waiting for you to play and tell me |
| 👤 Mark | It is not quite the game you imagined | Open. Waiting for you to play one sitting straight through and say what you see |

## Everything Mark has raised: DONE (in build #111)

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

- Say **"merge"** when you want the four finished jobs in a new download. Claude then checks the built game.
- Say **"next"** for the Shades.
- Read the story shape in the story notes when you feel like it, and say what is right and wrong with it.

## How we work

- When Mark is giving notes, Claude listens and collects them. Nothing starts until Mark says go.
- Lore is king: stay as close to Sir Terry Pratchett's books as we can. Snuff era. A personal game, not for release.
- **Art is ChatGPT's, always.** Claude does not draw, paint or make pictures; it writes the art job and puts the result in.
- Claude leads the code. ChatGPT does code only on jobs Claude raises. No art drawn by code.
- Not tested: Windows. Claude's checks run on Linux.
