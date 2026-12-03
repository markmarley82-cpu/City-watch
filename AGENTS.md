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
