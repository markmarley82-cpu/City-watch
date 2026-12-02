extends RefCounted
## The captured parts of the city, how they join, and which one holds a place.

const LINKS := {"watch-square": ["centre", "hidepark"], "centre": ["watch-square", "shades", "south", "east"],
	"hidepark": ["watch-square", "northwest"], "shades": ["centre"], "south": ["centre"], "northwest": ["hidepark"], "east": ["centre"]}
const NAMES := {"watch-square": "Watch Square", "centre": "the city centre", "hidepark": "Hide Park", "shades": "the Shades",
	"south": "the Temple and the guild yards", "northwest": "Lantern Row and the Old Crypt", "east": "the University quarter"}

static var _walk := {}


static func walk_of(area: String) -> Dictionary:
	if not _walk.has(area):
		var d: Dictionary = {}
		var path := "res://data/city-%s.json" % area
		if FileAccess.file_exists(path):
			for c in JSON.parse_string(FileAccess.get_file_as_string(path))["walk"]:
				d[Vector2i(c[0], c[1])] = true
		_walk[area] = d
	return _walk[area]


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
