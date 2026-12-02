extends RefCounted
## The captured parts of the city, how they join, and which one holds a place.

const LINKS := {"watch-square": ["centre", "hidepark"], "centre": ["watch-square", "shades", "south", "east"],
	"hidepark": ["watch-square", "northwest"], "shades": ["centre"], "south": ["centre"], "northwest": ["hidepark"], "east": ["centre"]}
const NAMES := {"watch-square": "Watch Square", "centre": "the city centre", "hidepark": "Hide Park", "shades": "the Shades",
	"south": "the Temple and the guild yards", "northwest": "Lantern Row and the Old Crypt", "east": "the University quarter"}

## Where each district sits in the city (its middle square), for the map.
const CENTRES := {"watch-square": Vector2i(126, 132), "centre": Vector2i(115, 245), "hidepark": Vector2i(150, 66),
	"shades": Vector2i(62, 250), "south": Vector2i(102, 292), "northwest": Vector2i(80, 58), "east": Vector2i(172, 250)}
const SHORT := {"watch-square": "Watch Square", "centre": "City centre", "hidepark": "Hide Park", "shades": "The Shades",
	"south": "Small Gods", "northwest": "Lantern Row", "east": "University"}

static var _walk := {}


static var _doors := {}


static func _load(area: String) -> void:
	if _walk.has(area):
		return
	var d: Dictionary = {}
	var doors: Array = []
	var path := "res://data/city-%s.json" % area
	if FileAccess.file_exists(path):
		var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for c in parsed["walk"]:
			d[Vector2i(c[0], c[1])] = true
		doors = parsed["doors"]
	_walk[area] = d
	_doors[area] = doors


static func walk_of(area: String) -> Dictionary:
	_load(area)
	return _walk[area]


static func doors_of(area: String) -> Array:
	_load(area)
	return _doors[area]


static func spot_in(area: String, at: Vector2i, reach := 6) -> Variant:
	## The nearest walkable square to a place, if it is in this district.
	var w := walk_of(area)
	var best = null
	var bd := 1e9
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var c := at + Vector2i(dx, dy)
			if w.has(c) and dx * dx + dy * dy < bd:
				bd = dx * dx + dy * dy
				best = c
	return best


static func area_of(at: Vector2i) -> String:
	for a in LINKS:
		if spot_in(a, at) != null:
			return a
	return ""


static func next_hop(from: String, to: String) -> String:
	## The district to walk into next on the way from one to another.
	if from == to:
		return from
	var prev := {from: ""}
	var queue: Array = [from]
	while not queue.is_empty():
		var a: String = queue.pop_front()
		for b in LINKS.get(a, []):
			if not prev.has(b):
				prev[b] = a
				queue.append(b)
	if not prev.has(to):
		return ""
	var step := to
	while prev[step] != from:
		step = prev[step]
	return step
