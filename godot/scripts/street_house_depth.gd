extends RefCounted
## Transparent padding is artwork storage, not part of a building footprint.
## Anchors are baked from source art by tools/godot-building-depth.py.

const PREFIX := "res://assets/city/"
const DATA := "res://data/building-depth.json"
# The old converter treated this wide roof near the Sailmaker as ground.
# All four district copies belong to the same modular street building.
const RAISED_ROOFS := {"canvas-6b69f247a22b.webp": 1927.0}
static var _anchors: Dictionary = {}
static var _loaded := false


static func is_raised_roof(texture_path: String) -> bool:
	return RAISED_ROOFS.has(texture_path.get_file())


static func sort_y(texture_path: String, dst: Array) -> float:
	if is_raised_roof(texture_path):
		return RAISED_ROOFS[texture_path.get_file()]
	if not _loaded:
		_loaded = true
		var doc = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		if doc is Dictionary:
			_anchors = doc
	var key := texture_path.trim_prefix(PREFIX)
	var a: Array = _anchors.get(key, [1.0, 1.0])
	# The near corner of a 2:1 diamond is one-quarter of its width
	# below the centre. Use the painted width, not the full image width.
	return float(dst[1]) + float(dst[3]) * float(a[0]) - float(dst[2]) * float(a[1]) / 4.0
