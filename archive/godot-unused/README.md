# Files taken out of the game (16 December 2026)

Mark asked for an audit of old files the game no longer uses. These were in `godot/assets/` but nothing in the
game's scripts, data or scenes loads them (checked by name, by built-up name such as `story-case-%s`, and by
the code that loads each kind of file). They are kept here, under the same paths, in case any is wanted again;
the game's build no longer carries them.

- `assets/recruit/`, `assets/recruit-hd/`: the old recruit sheets, replaced by the painted cast sheets (`cast.json`).
- `assets/fighters/mentor-*`, `p3_dwarf_01`, `opening-lookout-portrait`: old fight and partner pictures.
- `assets/ui/book/organiser-*`, `notebook-landscape`: the old Dis-organiser and notebook (now `watch-disorganiser-pocket`, `watch-notebook-open`).
- `assets/evidence/toll-ticket-*`, `assets/props/toll-board`: toll pictures never wired (ChatGPT uses them as references).
- `assets/river/river-rowboat`, `river-barge`, `assets/audio/ambience/city-b`, unused fight sound takes, `CrimsonText-SemiBold`.
- `assets/portraits/opening-runner`, `assets/people/opening-runner`, two closed-door pictures that were the wrong size.

Also deleted: 67 test screenshots (175 MB) that had been committed into `godot/`, so they were packed into the game.
`godot/.gitignore` now keeps screenshots out.
