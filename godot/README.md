# City Watch: Godot version

The start of the PC version of City Watch, made in Godot 4. The browser game in
`dist/` carries on as before.

## What's in it so far (1 Dec 2026)

- **Watch duty**: all 19 City cases from the browser game, read from the same
  data (`data/city-cases.json`, a copy of `dist/cases/city-cases.json`): take a
  case, follow leads, question people, make choices, collect clues in the
  Notebook and file your report for merit and coins. Rank follows merit.
  Until the streets exist, "Go to" takes you straight to a place.
- **Saving**: progress saves itself after every step (`user://save.json`).
  "Start again" on the title screen wipes it.

- The 13 street shops from the browser game, with their paintings, shopkeepers,
  things to look at and walls you can't walk through (`data/rooms.json`, copied
  from `dist/guild-interiors/rooms.json`).
- The Watch recruit, walking and standing, from the same sprite sheets.
- Keyboard and mouse: WASD or the arrow keys to walk, click to walk somewhere,
  E (or Space) to look or talk, Esc to leave the room.
- You can walk behind door frames and counters.

## Opening it

1. Download Godot 4 (the standard version, not .NET) from https://godotengine.org/download
   and unzip it. There's nothing to install.
2. Run Godot, choose **Import**, and pick `project.godot` in this folder.
3. Press **F5** (or the ▶ button at the top right) to play.

## Checks

- `godot --headless --script res://tests/smoke.gd`: every room opens, and every
  shopkeeper and thing to look at can be reached from the door.
- `godot --headless --script res://tests/cases.gd`: plays every City case to
  its full finding (uses its own save file).
- `tests/shots.gd` and `tests/duty_shots.gd` save screenshots (need a display,
  set `SHOTS_DIR`).
