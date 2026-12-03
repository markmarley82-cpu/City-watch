# City Watch: Godot version

The start of the PC version of City Watch, made in Godot 4. The browser game in
`dist/` carries on as before.

## What's in it so far (1 Dec 2026)

- **Watch Square streets**: walk out of the Watch House into the browser game's
  own streets around Watch Square (title screen → "Walk Watch Square", or "Go
  outside" on the duty screen). WASD or click to walk; buildings in front of you
  fade so you can see yourself. Walk up to the Watch House, the smithy, the
  cobbler or the ship chandler and press E (or the Enter button) to go in;
  leaving puts you back on the street. The scenery is recorded from the browser
  game's renderer with `tools/capture-city.cjs` and converted by
  `tools/godot-city-convert.py` into `assets/city/watch-square/` and
  `data/city-watch-square.json` (ground, buildings, walkable squares, doors).
  Townspeople from the browser game's street figures (and the new opening
  cast's pie seller and clerk) wander the square; walk up and press E to hear
  what they think. Street incidents now happen as you walk (pickpocket, brawl,
  cart, lost child), and their fights bring you back to the same spot.
  `scripts/city.gd`, `scripts/street_people.gd`.
- **Sign-up**: choose your recruit (three human looks, a dwarf or a troll, from
  the browser game's HD recruit sheets), write your name and sign the oath. The
  oath is read at runtime from the browser game's own file
  (`../dist/watch-oath/watch-oath.js`), so open this project from inside the
  full repository and both versions show the same oath (or put it in
  `data/oath.txt`). Without either, a stand-in is shown. Your look is
  used in fights and in the shops. `scripts/looks.gd`.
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
- **Promotions and partners**: merit raises your rank. Lance-Constable (8)
  gives you a breastplate (+5 health in fights), Constable (22) an iron-bound
  truncheon (harder hits), Corporal (40) lets you choose your partner. Vimes
  tells you each time. Partners each fight their own way: Nobby trips people,
  Carrot makes Talk / Arrest work far more often, Angua stops anyone running,
  Detritus hits enormously but misses a lot, Cheery patches you up.
  `scripts/partners.gd`.
- **Music and sound**: the browser game's own music (all CC0, credits in
  `assets/audio/*/CREDITS*.txt`), changing with the scene: a town theme on the
  title, patrol tunes on the beat, quiet indoor pieces at the Watch House and in
  shops, and a chase tune in fights, crossfading between them. Fight sounds
  (truncheon, punches, misses, guards, falls, cuffs), page turns, the pencil for
  clues, bells for rewards, doors in shops. `scripts/audio.gd`.
- **Settings** (title screen): fullscreen (or F11 anywhere), music on/off, music
  and effects volume. Saved in `user://settings.cfg`.
- **Narrator footnotes**: dry asides with an asterisk that slide in at the
  bottom (at the top during fights): about places the first and second time you
  go there, and about fights, arrests, chases, merit and the papers. No repeats
  until every line has been used, with a cooldown between them, remembered in
  your save. Lines from `dist/cw-footnotes.js` (`data/footnotes.json`).
  `scripts/footnotes.gd`.
- **Walking your beat** between cases (duty screen → "Walk your beat"): street
  incidents ported from `dist/cases/street-incidents.mjs`, taken in turn: a
  pickpocket, a brawl, a cart in the road and a lost child. Each is a choice;
  grabbing the pickpocket or breaking up the brawl (a docker and a dwarf) starts
  a fight. Each pays a little merit, and the papers report the latest one using
  the browser game's copy. `scripts/incidents.gd`.
- **Shops on touch screens**: Talk/Look and Leave buttons in the corner (same as E and Esc).
- **Shopkeeper faces**: the new portraits from PR #36 show beside the shopkeeper
  when you talk to them in the shops.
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
- **The morning papers**, matching the browser game's newspaper reader and art
  (title screen → "Read the morning papers", or "Papers" on the duty screen;
  T / I to switch, mouse wheel to read on, Esc to close): one tall sheet of
  newsprint with the paper's own nameplate, the lead story with its engraving,
  then ruled sections pairing a story and captioned picture with a column of
  boxed classifieds, notices and letters. The Inquirer is the same sheet with
  its red-top nameplate and capital headlines. The city's news leads; your
  doings rise with your rank, from a boxed line ("Police intelligence" /
  "Copper corner") to a section story to the lead. `scripts/news.gd`,
  `scripts/newspaper.gd`.
- **Saving**: progress saves itself after every step (`user://save.json`).
  "Start again" on the title screen wipes it.

- The 13 street shops from the browser game, with their paintings, shopkeepers,
  things to look at and walls you can't walk through (`data/rooms.json`, copied
  from `dist/guild-interiors/rooms.json`).
- The Watch recruit, walking and standing, from the same sprite sheets.
- Keyboard and mouse: WASD or the arrow keys to walk, click to walk somewhere,
  E (or Space) to look or talk, Esc to leave the room.
- You can walk behind door frames and counters.

## Playing it in a browser (phones too)

A web build is published with the browser game at
https://markmarley82-cpu.github.io/City-watch/godot/ . Turn a phone sideways.
Rebuild it with `tools/build-godot-web.sh /path/to/godot` (needs Godot 4.3 and
its web export templates); it writes `dist/godot/`.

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
- `godot --headless --script res://tests/incidents.gd`: walks the beat through
  every incident and choice and checks the papers report them.
- `godot --headless --script res://tests/bridge.gd`: plays every route through
  the Bridge case.
- `tests/shots.gd`, `tests/battle_shots.gd`, `tests/bridge_shots.gd`, `tests/news_shots.gd` and `tests/duty_shots.gd` save screenshots (need a display,
  set `SHOTS_DIR`).

## The city: seven districts, cases on the map

Watch Square, the city centre (over Brass Bridge), Hide Park (north) and the
Shades with the Market and quay (west of the centre) are captured from the
browser city (`tools/capture-city.cjs`, `tools/godot-city-convert.py`) and
joined by walk-on exits (`tools/godot-city-link.py`). A city case in hand shows
its next lead on the map with a marker, or the way to the district it's in;
every case place is now on the streets, with the south (Temple, bakers,
butchers), the northwest (Lantern Row, Old Crypt) and the University quarter
(the bookshop) added. Test: `tests/city_cases.gd`.
On the web each district except Watch Square is its own download,
`dist/godot/city-<name>.pck`, fetched when you first walk there
(`tools/pack_districts.gd`, run by `tools/build-godot-web.sh`). Test a district
directly with `index.html?area=<name>`.

## PC play

Starts fullscreen on first run. Settings has display (fullscreen, exclusive,
window sizes), v-sync, volumes and rebindable keys (`scripts/audio.gd` holds
all settings, saved to `user://settings.cfg`). The title screen has Continue
(back to the street you left), New game and Load game with three save slots
(`user://save.json`, `save-2.json`, `save-3.json`). In the streets, doors and
people light up under the mouse and a click walks you over to go in or talk;
N opens the notebook and M the district map. Twelve street incidents
(`scripts/incidents.gd`), some day- or night-only, put their people on the
street, and your partner talks as you walk (`Partners.CHATTER`).
Tests: `tests/pc_shots.gd`, `tests/lost_child.gd`, `tests/incidents.gd`.

## Finding your way

A gold dotted trail on the cobbles leads to the marker (your case's next lead,
or a place you picked). The corner minimap shows the district's streets, doors
(gold), ways out (blue), the trail and you; click it to walk there. M opens the
big district map (click to walk), "Directions to a place…" (pick any door in
the city and be led there across districts) and "Whole city", where you can go
straight to any district you've already walked to. Plain lodgings and small
shops share existing rooms (`SHARED_ROOMS` in `main.gd`) until they get art.

## Checking the real build

`tests/pack_shots.gd`, `pack_bridge.gd` (PICK=first|last|proof), `pack_rooms.gd`
and `pack_misc.gd` run against the exported pack, not the project, so they
catch what only breaks once built (like files outside `res://`):
`godot --main-pack build/windows/CityWatch.pck --script godot/tests/pack_rooms.gd`.
Run them after `tools/build-godot-windows.sh` and before saying a build is good.

## One continuous city

The city is 25 overlapping captures ("districts", `tools/godot-districts.json`)
sharing one grid of street squares. `tools/godot-city-link.py` works out where
you can walk in each (anywhere the view has painted ground), and writes
`data/city-index.json`. In the game (`scripts/districts.gd`, `city.gd`
`_try_cross`) walking or clicking past the edge of one district hands you to the
next at the same square; there are no exit points. Guidance (`_towards`) follows
a city-wide path. Pictures of the last few districts stay loaded and neighbours
are read in the background. About two thirds of the browser city's street
squares are walkable; the rest is the unpainted rim.
Tests: `tests/crossing.gd` (walk to every district), `tests/edge_keys.gd`.
To add ground: add a centre to `godot-districts.json`, capture, convert, link.

## City life

`city.gd` `_city_life`: street people run errands by time of day (`ERRANDS`:
market in the morning, taverns in the evening, lodgings at night) and go in at
the door; some greet the uniform as you pass (`GREETINGS`, by district mood,
rank and whether you've been in the papers); shops shut 22:00–06:00
(`_shut_for_night`); districts have a mood (`MOODS`: rough, grand, plain) that
changes who is about and which incidents happen. Carts (`_move_carts`) deliver
by trade. `audio.gd` `ambience()` layers street, crowd, river and hearth loops,
quieter at night, plus footsteps. Test: `tests/city_life.gd`, `cart_shots.gd`.

## Notebook, Dis-organiser and oath folio

`scripts/notebook.gd` is the Watch Notebook: the open two-page ledger (`assets/ui/watch-notebook-open.webp`, art #67)
with seven tabs: Cases, Evidence, Suspects, Witnesses, Timeline, My Notes (typed, saved in `state["notes"]`) and
Clippings. It opens over the streets (N) and the duty desk. The Dis-organiser is the little box bottom right
(`watch-disorganiser-pocket.webp`, four cells: closed, alert, tired, exhausted). It stays shut until clicked, then
the imp gives the time and your orders; tired from midnight, exhausted from three, as in the browser game.
The oath is signed on its own folio (`watch-oath-signing-folio.webp`); the words still come from `data/oath.txt`.
Check with `tests/book_shots.gd` and `tests/oath_shot.gd`.

Eleven more doors open (art #59-#62): Palace waiting room, Royal Bank, Royal Mint, Temple of Small Gods, Guild
Archives, Old Crypt, cloth counter, dye works, lodging parlour, seamstress and a Shades tenement room; the Post
Office, Market Hall, Dock Warehouse and Opera House now have keepers.

## Lighting

At night the streets use `shaders/street_light.gdshader`: the dark is laid over the finished picture and every lamp in
view (up to 48, from each district's `lights`) lifts it again, with a slow flicker; your lantern does the same round
you. A soft bloom (0.3) is on. Each night picks its own weather in `city.gd` (`NIGHTS`: clear, moonlit, dark or fog).
Rain, cast shadows and the fake-depth emboss are in the shader and `City.fx` but off: they need more work.
Rooms use `shaders/room_light.gdshader`: dimmer and warmer, with painted fires and candles glowing.
Settings has one switch, "Lamp light at night and firelight indoors", which goes back to the old flat tint.
Samples: `tests/light_shots.gd`.

## The cast (title-poster style)

Every figure now comes from one painted set: `assets/cast/street/<name>.webp` (6x2 cells of 320x448: idle, walk) and
`assets/cast/combat/<name>.webp` (6x9 cells: idle, walk, attack, guard, hit, shove, restrain, surrender, down).
`tools/godot-cast.py` installs them from `art-review/characters-v2` and measures each figure into `data/cast.json`
(height and where the feet are). `scripts/cast.gd` looks sheets up; anything that still asks for an old sheet by
file name gets the new one of the same name. Recruits: `recruit-<look>` and `recruit-<look>-plate` (worn from
Lance-Constable). Partners: `partner-<id>`. Keepers stand as the first idle frame. Check with `tests/cast_shots.gd`.

## Fights: tells and counters

Each foe shows what he is about to do before his turn (`BattleLogic.INTENTS`, a plate over his head and the hint
line): a big swing (Guard: take nothing and hit back free), a grab (Shield bash or Shove first; a guard won't stop
it), bolting (Trip him), or out of breath (Truncheon smash does half as much again). His first move is a plain
swing and his second a big one, so the opening fight teaches the guard. New moves: Trip (floors him, next hit +3),
Shove (Lance-Constable; +3 on a floored or off-balance foe), Whistle (Constable; once a fight, partner acts twice).
Blows shake the screen, spark and knock back. `tests/battle.gd` plays each fight 1000 times in four styles;
`tests/counter_shots.gd` shows a tell and a counter on screen.

Partner specials (`BattleLogic.SPECIALS`, command 6, once a fight, in place of your move) follow the browser game's
patrol mentors and Quill's partner lore file on Mark's Google Drive
(`CW_QUILL_Partner_Lore_Uniforms_Weapons_Skills_Traits_v1.0`): Nobby distracts, Carrot appeals, Angua intercepts,
Cheery spots an opening, and Detritus levels the Piecemaker (his converted siege bow) as a warning. It is never
fired at people: the lore file is firm on that. Cheery has no axe, for the same reason.

## City cases on the street: talk, search, proof

Cases no longer play as panels of text. People in the case in hand stand at their spots (`_case_witnesses`,
`WITNESS_SHEETS`). What they say comes up over their heads a couple of lines at a time (`talk`, E or click to go on,
Escape to skip). A clue slides in as a notebook card and your partner may pass a remark. Scenes listed in
`data/case-extras.json` are searched by hand: you look at each thing and the clue is written when you have seen
the ones that matter (14 scenes so far). Filing is two steps: say what happened, then tick the notes that prove it
(`_pick_proof`, `_judge_proof`); a wrong note gets the officer's reply and another go. A filed case gets a stamp
and the merit and coins rise off your head. `tests/case_show.gd` walks the pilot (The Sack With Two Tags).

Legwork (`data/case-extras.json`, `_start_trail`, `_start_watch`, `_tick_job`): four scenes are a **trail** you walk
along (cart tracks, ruts, lights) and two are a **stake-out** (keep back, stand still, fill the bar while he goes
about his business; get too close and he notices). A pointer shows over the rooftops. The clock counts while a
case is open (`active.minutes`): filed within ten hours it earns +2 merit for prompt work, after thirty it has gone
cold and earns 2 less. The Dis-organiser tells you where you stand. `tests/legwork.gd` plays one of each.
