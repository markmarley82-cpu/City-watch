# Who does what in this repository

Mark's instruction, 3 December 2026: **Claude is the code lead. ChatGPT supplies art only.**

## ⛔ STOP: read this first

Mark's instruction, 8 December 2026. **Everything stops. No more graphics, no more fixes, no more jobs, from
Claude or from ChatGPT, until the story is resolved.**

The game has 28 small cases that do not connect and nobody above a sergeant to answer to. The one job now is
the story that ties them together. It needs a deep dive with Mark first; nothing is written, painted or built
until he has agreed the shape. Do not open a pull request, start an art job or pick anything off a list.
See `docs/STATUS.md`. This notice comes off only when Mark says so.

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
