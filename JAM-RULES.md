# The Point jam: rules for this branch (read first)

This branch, `jam/the-point`, is City Watch's entry for **The Point** game jam on itch.io
(https://itch.io/jam/point). The entry is **not finished**. Any AI working on it follows these rules.

## Mark's rules for working on it
- **Never change `main`.** Not by merging, pushing, rebasing or reverting. You may read and copy from `main`.
- All jam work goes on `jam/the-point` only.
- Don't call the entry finished or submit it. Mark decides when it is done.

## The jam's rules
- **Dates:** submissions 1 Dec 2026 22:22 to 15 Dec 2026 22:22. Judging runs for 2 weeks after.
- **Theme: "The Point".** Entries must relate to the theme.
- **HTML5 export is required.** The game must be playable in the browser on itch.io.
- No racism, sexism or any other form of discrimination.
- Teams of any size, any engine. **AI is allowed.**
- **Premade assets are allowed, but the entry must say what portion is used.**
- Judged by other entrants and the public on **Theme, Fun, Art, Audio, Innovation**.

## itch.io limits for browser games
- At most **1000 files** and **500 MB** unpacked, no single file over **200 MB**.
- The game is about 5,500 files, so the itch.io upload is built with
  `python3 tools/jam-itch/build.py`, which packs `dist/` into about 12 files
  (`city-watch-the-point-itch.zip`). It fails if the result breaks a limit.

## How the theme is used so far
- **Opening:** the robbed carter describes the thief and you point him out among the people at the Brass Bridge rail.
- **End of the Bridge case:** you line up three carriers, point the finger at the culprit (Mr Hobb), then point
  to the evidence that proves it (his crooked H mark). Pointing right first time earns an extra merit.

## No Discworld names in the jam entry (Mark, 2 Dec 2026)
The jam build swaps Discworld names for original ones; the map, art and characters stay.
This happens only when the itch.io build is made (`tools/jam-itch/renames.json`, applied by
`tools/jam-itch/build.py` to the copy it packs). `dist/` itself, on this branch and on main,
keeps the Discworld names. To change a name, edit `renames.json`.
Main renames: Ankh-Morpork → Murkhaven, the Ankh → the Murk, Nobby → Skeets (Corporal Pottle),
Colon → Sergeant Bunce, Vimes → Commander Harrow, Carrot → Captain Lumley, Angua → Vell,
Dibbler → Honest Stubbs, Unseen University → Fogbound College, Pseudopolis Yard → Puddle Yard,
the Shades → the Sumps, the Mended Drum → the Cracked Kettle, the Patrician → the Provost.
The Watch oath is rewritten, the Inquirer masthead picture is repainted, and the campaign ending
(ceremony, service record and memorial) is replaced by a "Thanks for playing" screen
(all in tools/jam-itch/overrides/).
