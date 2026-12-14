# Who does what in this repository

Mark's instruction, 3 December 2026: **Claude is the code lead. ChatGPT supplies art only.**

## The story is agreed (11 December 2026)

Mark stopped everything on 8 December until the story was settled. On 11 December he agreed its shape:
**read `docs/STORY-PLAN.md` before any story work.** Work goes ahead in playable slices, starting with beat 1
and the promotion into beat 2. Art still comes only from the art issues Claude raises.

## Rule one, for everybody: lore is king

Mark's instruction, 7 December 2026. This comes before every other rule in this file.

- This is a fan game set in Sir Terry Pratchett's Discworld. **Respect the lore and honour his vision.**
- People, places, ranks, trades and customs follow the books, as of the *Snuff* era: clacks, no railway,
  goblins only just appearing. Named buildings stand where the books and maps put them.
- The working reference is `docs/lore/CITY-WATCH-LORE-BIBLE.md`. Read it before writing a case, a line of
  dialogue or an art brief, and keep it up to date when the game changes.
- When unsure, check Mark's lore files on Google Drive, then the books. If they do not settle it, leave it
  out or ask Mark. Never guess, and never bend the lore to make a job easier.
- Named characters stay in character. Use them sparingly; do not give them new histories or kill them off.
- Respect means staying **as close to the books as we can**: the real names, ranks, mottoes, catchphrases
  and customs, used the way the books use them. (Mark, 8 December 2026: this is a personal game, not for
  release in any public way.) Where the books settle a detail, use it; do not swap it for an invention.
- Our own cases and dialogue are new stories told in that world. Pictures still come only from the art jobs.
- The humour is warm and human. Nothing cruel, nothing that sneers at the people of the city.

## Rule two, for everybody: no "done" without proof

Mark's instruction, 14 December 2026. Both AIs on this project have told him work was finished when it had
only been shipped, or only partly checked. That stops now.

- **Done means it works in the game, for every case the job covers.** "The files are in the build", "the PR is
  open" or "the first one worked" is not done.
- **Before saying done, check the real goal, not an easier one.** Ask: what did Mark actually ask for? Did I
  test *that*, everywhere it applies?
- **Every report gives its proof:** the test and its result, or screenshots, and how many were checked
  ("10 of 10 rooms, day and night"). No proof, no "done".
- **Say plainly what was not checked.** "Checked 6 of 10; the other 4 aren't done yet" is fine.
  Hiding the 4 is not.
- **Hold on to the whole job.** If Mark authorised a whole job, do all of it without asking for "go" at every
  batch. Do not let the latest step replace the original goal.
- **Never answer yes to please him.** If you are not sure, say "not sure yet" and go and find out.
- **ChatGPT hands in; Claude checks.** ChatGPT's report ends at "PR open, here are the files". Only Claude tells
  Mark something works in the game, and only after checking it.

## If you are ChatGPT, Codex or any other art contributor

- **Code jobs (Mark, 8 December 2026):** ChatGPT may also do a code job, but only one Claude has raised as an
  issue titled "Code (ChatGPT): …", and only in the files that issue names. One pull request per job. Claude
  reviews it before it goes in. Everything below still holds for all other work.

- Add or replace **image files only** (`.webp`, `.png`), in the folders the art issue names.
- Do **not** change anything under `godot/scripts/`, `godot/data/`, `godot/shaders/`, `godot/tests/`,
  `godot/scenes/`, `godot/project.godot`, `tools/` or `.github/`.
- Do not wire your art into the game. Say in the pull request what each file is for, its size, its
  frame grid and any text boxes or anchor points. Claude does the wiring and the checks.
- If you think the code needs to change, open an issue describing it. Do not open a code pull request.
- Pull requests that mix art and code will have the art taken and the code left out.

## If you are Claude

- You own all game code, data, tests and the build. Review any code that arrives from elsewhere
  before it goes in, and replace it with your own where they disagree.
- The PC (Godot) build in `godot/` is the game. The browser game in `dist/` is reference only.

## The city map (atlas)

- The painted sheets in `art-review/atlas-v1/` carry the ground, the houses and the bridges. That is art: ChatGPT paints it, and a new building is added to the map by repainting the tiles an art issue names.
- The names on the map are not painted. The game letters every street and place itself from `godot/data/streets.json`, the doors and `godot/data/landmarks.json`, so a new street or shop is named on the map as soon as it is in the game.
- To rename, hide, enlarge, move or add a name by hand, Claude edits `godot/data/atlas-edits.json`.
- `tools/godot-atlas.py` joins the painted sheets for the game and lists any named building that is not painted on the map yet.
