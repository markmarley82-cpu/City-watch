# Who does what in this repository

Mark's instruction, 3 December 2026: **Claude is the code lead. ChatGPT supplies art only.**

## If you are ChatGPT, Codex or any other art contributor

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
