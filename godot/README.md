# City Watch: Godot version

The start of the PC version of City Watch, made in Godot 4. The browser game in
`dist/` carries on as before.

## What's in it so far (1 Dec 2026)

- **Watch duty**: all 19 City cases from the browser game, read from the same
  data (`data/city-cases.json`, a copy of `dist/cases/city-cases.json`): take a
  case, follow leads, question people, make choices, collect clues in the
  Notebook and file your report for merit and coins. Rank follows merit.
  Until the streets exist, "Go to" takes you straight to a place.
- **The opening and your first case**: a new game starts with the sign-up form
  at the Watch House desk (your name and the oath; you get your badge), then
  the alarm: a thief on Brass Bridge. Run there with Nobby, talk to the robbed
  carter, chase the lad into a dead-end yard and fight him. He tells you a man
  in a carrier's coat paid him, and that becomes "The Bridge That Was Closed"
  (CW-NC-01, ported from `dist/cases/bridge-closure.mjs`, Nobby route): the
  notice, the dispatch clerk's tally, watching the collector, the signed order,
  and Mr Hobb, who fights alongside his collector unless you make him pay the
  carters back. Every route files a report for merit. `scripts/bridge_case.gd`.
- **Fights**: a side-on, turn-based fight screen (title screen → "Test fight:
  the bridge lookout"). You and Nobby against the lad in a flat cap on Brass
  Bridge. Attack, Skill (truncheon smash, shield bash, guard), Item (Dibbler's
  sausages: +20 stamina, −10 health, not at 10 health or less; bandages),
  Talk / Arrest and Run, with a "which one?" choice when there are two
  opponents (Hobb and his collector).
  Talk / Arrest and Run. Health and stamina bars, a "whose turn" banner, hints
  that teach the controls, and Death watching from the side when you're nearly
  done for. Mouse, or keys 1–5, arrows, Enter and Esc. Rules in
  `scripts/battle_logic.gd`, screen in `scripts/battle.gd`.
- **The morning papers**, each laid out like the British paper it sends up
  (title screen → "Read the morning papers", or "Papers" on the duty screen;
  T / I to switch, mouse wheel to read on, Esc to put down):
  - *The Times* is an old London broadsheet, the paper of record: nameplate with
    ears, six narrow columns of close type, small ads and public notices filling
    the left-hand columns as the real Times front page did until 1966, plain
    capital column heads, one small engraving, letters "To the Editor", and your
    doings under "Police Intelligence". No big headlines.
  - *The Inquirer* is a red-top tabloid after the approved concept art: a huge
    splash headline and deck over one big picture, the story in two columns, a
    boxed side story, and a red "Inside" strip of teasers (the "puff").
  The city's news leads; your doings rise with your rank. Small cases start as a
  line (Police Intelligence / Copper Corner), bigger ones like the Bridge case
  one step up, rising to a column story and finally the lead or the splash.
  A new edition comes out with every report. Ambient copy from
  `data/editorial.json` (the browser game's own); Bridge copy from
  `dist/newspapers/watch-news.mjs`. `scripts/news.gd`, `scripts/newspaper.gd`.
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
- `godot --headless --script res://tests/battle.gd`: plays the lookout fight
  1,000 times each with a sensible player, an attack-only player and a random one.
- `godot --headless --script res://tests/bridge.gd`: plays every route through
  the Bridge case.
- `tests/shots.gd`, `tests/battle_shots.gd`, `tests/bridge_shots.gd`, `tests/news_shots.gd` and `tests/duty_shots.gd` save screenshots (need a display,
  set `SHOTS_DIR`).
