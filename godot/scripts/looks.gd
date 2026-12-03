extends RefCounted
## The recruit you play: three human looks, a dwarf and a troll (Mark: playable
## species are human, dwarf and troll). Sheets are the browser game's HD recruit
## art: dist/assets/recruit-art-hd (fights, 256×192 cells) and
## dist/guild-interiors/assets/recruit-motion-hd (rooms, 192×192 cells).

const LIST := {
	"human": {"name": "Human", "card": "City lad", "file": "watch-recruit", "visible": 340.0, "cast": "recruit-human", "size": 1.0,
		"blurb": "The standard recruit. Fits the uniform, mostly."},
	"human-female": {"name": "Human", "card": "City lass", "file": "watch-recruit-female", "visible": 340.0, "cast": "recruit-human-female", "size": 1.0,
		"blurb": "The Watch takes anyone who can walk, talk and stop a cart."},
	"human-dark": {"name": "Human", "card": "Docks lad", "file": "watch-recruit-dark", "visible": 340.0, "cast": "recruit-human-dark", "size": 1.0,
		"blurb": "Born in the city, knows which streets bite."},
	"dwarf": {"name": "Dwarf", "card": "Dwarf", "file": "dwarf-recruit", "visible": 240.0, "cast": "recruit-dwarf", "size": 0.74,
		"blurb": "Short, stubborn and very hard to knock over."},
	"troll": {"name": "Troll", "card": "Troll", "file": "troll-recruit", "visible": 419.0, "cast": "recruit-troll", "size": 1.33,
		"blurb": "Big, slow to anger, and the helmet needed a bit of work."},
}
const ORDER := ["human", "human-female", "human-dark", "dwarf", "troll"]


static func current(game) -> Dictionary:
	var id := str(game.state.get("recruit", {}).get("look", "human"))
	return LIST[id] if LIST.has(id) else LIST["human"]


static func has_breastplate(game) -> bool:
	# Same Lance-Constable threshold as the existing +5 HP in BattleLogic.equip.
	return game != null and game.rank_level() >= 1


const CELL := Vector2i(320, 448)


static func _cast_name(look: Dictionary, armoured: bool) -> String:
	return str(look["cast"]) + ("-plate" if armoured else "")


static func foot(look: Dictionary) -> Vector2:
	return load("res://scripts/cast.gd").sheet("street", str(look["cast"]))["foot"]


static func fight_path(look: Dictionary, armoured := false) -> String:
	## The combat sheet: nine rows of six 320x448 cells.
	return load("res://scripts/cast.gd").sheet("combat", _cast_name(look, armoured))["path"]


static func room_sheet(look: Dictionary, armoured := false) -> Texture2D:
	## The street and room sheet: idle and walk rows of six 320x448 cells.
	return load(load("res://scripts/cast.gd").sheet("street", _cast_name(look, armoured))["path"])


static func set_room_atlas(frames: SpriteFrames, tex: Texture2D) -> void:
	# Replace pixels only: keep the same animation, layout, timing and sprite position.
	for anim in [&"idle", &"walk"]:
		for i in frames.get_frame_count(anim):
			var frame := frames.get_frame_texture(anim, i) as AtlasTexture
			frame.atlas = tex
