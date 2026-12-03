extends RefCounted
## The recruit you play: three human looks, a dwarf and a troll (Mark: playable
## species are human, dwarf and troll). Sheets are the browser game's HD recruit
## art: dist/assets/recruit-art-hd (fights, 256×192 cells) and
## dist/guild-interiors/assets/recruit-motion-hd (rooms, 192×192 cells).

const LIST := {
	"human": {"name": "Human", "card": "City lad", "file": "watch-recruit", "visible": 117.0, "size": 1.0,
		"blurb": "The standard recruit. Fits the uniform, mostly."},
	"human-female": {"name": "Human", "card": "City lass", "file": "watch-recruit-female", "visible": 117.0, "size": 1.0,
		"blurb": "The Watch takes anyone who can walk, talk and stop a cart."},
	"human-dark": {"name": "Human", "card": "Docks lad", "file": "watch-recruit-dark", "visible": 117.0, "size": 1.0,
		"blurb": "Born in the city, knows which streets bite."},
	"dwarf": {"name": "Dwarf", "card": "Dwarf", "file": "dwarf-recruit", "visible": 88.0, "size": 0.74,
		"blurb": "Short, stubborn and very hard to knock over."},
	"troll": {"name": "Troll", "card": "Troll", "file": "troll-recruit", "visible": 154.0, "size": 1.33,
		"blurb": "Big, slow to anger, and the helmet needed a bit of work."},
}
const ORDER := ["human", "human-female", "human-dark", "dwarf", "troll"]


static func current(game) -> Dictionary:
	var id := str(game.state.get("recruit", {}).get("look", "human"))
	return LIST[id] if LIST.has(id) else LIST["human"]


static func has_breastplate(game) -> bool:
	# Same Lance-Constable threshold as the existing +5 HP in BattleLogic.equip.
	return game != null and game.rank_level() >= 1


static func compose(body_path: String, plate_path: String, armoured: bool) -> Texture2D:
	var body := load(body_path) as Texture2D
	if not armoured or not ResourceLoader.exists(plate_path):
		return body
	var img: Image = body.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var plate: Image = (load(plate_path) as Texture2D).get_image()
	if plate.is_compressed():
		plate.decompress()
	plate.convert(Image.FORMAT_RGBA8)
	img.blend_rect(plate, Rect2i(Vector2i.ZERO, plate.get_size()), Vector2i.ZERO)
	return ImageTexture.create_from_image(img)


static func fight_sheet(look: Dictionary, folder: String, armoured := false) -> Texture2D:
	var base := "res://assets/recruit-hd/" + folder + "/" + str(look["file"])
	return compose(base + "-body.webp", base + "-watch-breastplate.webp", armoured)


static func room_sheet(look: Dictionary, armoured := false) -> Texture2D:
	var base := "res://assets/recruit/" + str(look["file"])
	return compose(base + "-body.webp", base + "-watch-breastplate.webp", armoured)


static func set_room_atlas(frames: SpriteFrames, tex: Texture2D) -> void:
	# Replace pixels only: keep the same animation, layout, timing and sprite position.
	for anim in [&"idle", &"walk"]:
		for i in frames.get_frame_count(anim):
			var frame := frames.get_frame_texture(anim, i) as AtlasTexture
			frame.atlas = tex
