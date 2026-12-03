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


static var _composed := {}


static func compose(body_path: String, plate_path: String) -> Texture2D:
	## The body sheet with the Watch breastplate painted over it.
	var key := body_path + "|" + plate_path
	if _composed.has(key):
		return _composed[key]
	var img: Image = (load(body_path) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if ResourceLoader.exists(plate_path):
		var plate: Image = (load(plate_path) as Texture2D).get_image()
		if plate.is_compressed():
			plate.decompress()
		plate.convert(Image.FORMAT_RGBA8)
		if plate.get_size() == img.get_size():
			# The armour must never add a floating silhouette outside its wearer.
			# Preserve the body's edge coverage, including antialiased pixels.
			var coverage := img.get_data()
			img.blend_rect(plate, Rect2i(Vector2i.ZERO, plate.get_size()), Vector2i.ZERO)
			var pixels := img.get_data()
			for i in range(3, pixels.size(), 4):
				pixels[i] = coverage[i]
			img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, pixels)
		else:
			push_error("Armour sheet dimensions do not match " + body_path)
	var texture := ImageTexture.create_from_image(img)
	_composed[key] = texture
	return texture


static func fight_sheet(look: Dictionary, folder: String) -> Texture2D:
	var base := "res://assets/recruit-hd/" + folder + "/" + str(look["file"])
	return compose(base + "-body.webp", base + "-watch-breastplate.webp")


static func room_sheet(look: Dictionary) -> Texture2D:
	var base := "res://assets/recruit/" + str(look["file"])
	return compose(base + "-body.webp", base + "-watch-breastplate.webp")

