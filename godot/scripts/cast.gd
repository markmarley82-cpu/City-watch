extends RefCounted
## The character art (title-poster style): street sheets (6x2 cells: idle, walk) and
## combat sheets (6x9 cells, the fight rows). tools/godot-cast.py installs them into
## assets/cast and measures each figure into data/cast.json.

const CELL := Vector2i(320, 448)
## Old sheet names that go by another name in the new set.
const ALIAS := {"dwarf": "dwarf-combat"}

static var _data := {}


static func _load() -> void:
	if not _data.is_empty():
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/cast.json"))
	_data = parsed if typeof(parsed) == TYPE_DICTIONARY else {"street": {}, "combat": {}}


static func has(kind: String, name: String) -> bool:
	_load()
	return _data[kind].has(name)


static func sheet(kind: String, name: String) -> Dictionary:
	## {"path", "cell", "foot", "visible"} for a figure.
	_load()
	var m: Dictionary = _data[kind][name]
	return {"path": "res://assets/cast/%s/%s.webp" % [kind, name], "cell": CELL,
		"foot": Vector2(float(m["foot"][0]), float(m["foot"][1])), "visible": float(m["visible"]), "walks": bool(m.get("walks", true))}


static func for_path(path: String, prefer := "street"):
	## The new sheet that replaces an old one, going by its file name; null if none.
	_load()
	var name := path.get_file().get_basename()
	var kinds := [prefer, "combat" if prefer == "street" else "street"]
	for kind in kinds:
		if _data[kind].has(name):
			return sheet(kind, name)
	if prefer == "combat" and ALIAS.has(name) and _data["combat"].has(ALIAS[name]):
		return sheet("combat", ALIAS[name])
	return null
