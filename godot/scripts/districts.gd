extends RefCounted
## The captured parts of the city. They share one grid of street squares, so the
## game hands you from one to the next as you walk. Built by tools/godot-city-link.py
## into data/city-index.json.

const NAMES := {"watch-square": "Watch Square", "centre": "the city centre", "hidepark": "Hide Park", "shades": "the Shades",
	"south": "the Temple and the guild yards", "northwest": "Lantern Row and the Old Crypt", "east": "the University quarter",
	"d01": "the Bank and the Mint", "d02": "Least Gate", "d03": "the south-west streets", "d04": "the river bend",
	"d05": "the east bank", "d06": "the Docks", "d07": "the north quays", "d08": "the University", "d09": "Broad Way",
	"d10": "the riverside storehouses", "d11": "the guild yards", "d12": "the north-east wall", "d13": "the east wall",
	"d14": "the University back streets", "d15": "Shambling Gate", "d16": "the west riverside", "d17": "the bookshop streets",
	"d18": "the Opera quarter", "d19": "Brass Bridge", "d20": "the upper bridge"}
## Districts big enough to name on the city map.
const SHORT := {"watch-square": "Watch Square", "centre": "City centre", "hidepark": "Hide Park", "shades": "The Shades",
	"south": "Small Gods", "northwest": "Lantern Row", "east": "University", "d01": "Bank & Mint", "d02": "Least Gate",
	"d06": "The Docks", "d07": "North quays", "d09": "Broad Way", "d15": "Shambling Gate", "d18": "Opera House"}

static var _areas := {}      # id -> {"bounds": Rect2, "centre": Vector2i, "walk": {cell: true}, "doors": [...]}
static var _links := {}
static var _union := {}      # cell -> true, every street square in any district
static var _loaded := false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var path := "res://data/city-index.json"
	if not FileAccess.file_exists(path):
		return
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for id in parsed["areas"]:
		var a: Dictionary = parsed["areas"][id]
		var w := {}
		for c in a["walk"]:
			var cell := Vector2i(c[0], c[1])
			w[cell] = true
			_union[cell] = true
		var b: Array = a["bounds"]
		_areas[id] = {"bounds": Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1]), "centre": Vector2i(a["centre"][0], a["centre"][1]),
			"walk": w, "doors": a["doors"]}
	_links = parsed["links"]


static func all() -> Array:
	_load()
	return _areas.keys()


static func name_of(area: String) -> String:
	return NAMES.get(area, "the streets beyond")


static func short_of(area: String) -> String:
	return SHORT.get(area, "Streets")


static func links(area: String) -> Array:
	_load()
	return _links.get(area, [])


static func centre(area: String) -> Vector2i:
	_load()
	return _areas[area]["centre"] if _areas.has(area) else Vector2i(126, 132)


static func walk_of(area: String) -> Dictionary:
	_load()
	return _areas[area]["walk"] if _areas.has(area) else {}


static func doors_of(area: String) -> Array:
	_load()
	return _areas[area]["doors"] if _areas.has(area) else []


static func anywhere(cell: Vector2i) -> bool:
	## Is this a street square in any district?
	_load()
	return _union.has(cell)


static func world(c: Vector2i) -> Vector2:
	return Vector2(28.0 * (c.x - c.y), 14.0 * (c.x + c.y))


static func depth(area: String, cell: Vector2i) -> float:
	## How far inside a district's painted ground a square is.
	var r: Rect2 = _areas[area]["bounds"]
	var p := world(cell)
	return minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))


static func best_for(cell: Vector2i, not_area := "", also: Array = []) -> String:
	## The district to stand in for a square: one that holds it (and as many of the
	## squares ahead as possible), as deep inside its ground as can be.
	_load()
	var best := ""
	var score := -INF
	for id in _areas:
		if id == not_area or not _areas[id]["walk"].has(cell):
			continue
		var s := depth(id, cell)
		for c in also:
			if _areas[id]["walk"].has(c):
				s += 400.0
			else:
				break
		if s > score:
			score = s
			best = id
	return best


static func spot_in(area: String, at: Vector2i, reach := 6) -> Variant:
	## The nearest walkable square to a place, if it is in this district.
	var w := walk_of(area)
	return _nearest(w, at, reach)


static func spot_anywhere(at: Vector2i, reach := 6) -> Variant:
	_load()
	return _nearest(_union, at, reach)


static func _nearest(w: Dictionary, at: Vector2i, reach: int) -> Variant:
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
	var spot = spot_anywhere(at)
	return best_for(spot) if spot != null else ""


static var _grid: AStarGrid2D


static func path(from: Vector2i, to: Vector2i) -> Array:
	## The way on foot between two squares anywhere in the city (squares, in order).
	_load()
	if not _union.has(from) or not _union.has(to):
		return []
	if _grid == null:
		# One search grid for the whole city, built the first time a way is asked for.
		_grid = AStarGrid2D.new()
		_grid.region = Rect2i(-8, -8, 336, 400)
		_grid.cell_size = Vector2(1, 1)
		_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
		_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
		_grid.update()
		_grid.fill_solid_region(_grid.region, true)
		for c in _union:
			if _grid.region.has_point(c):
				_grid.set_point_solid(c, false)
	if not _grid.region.has_point(from) or not _grid.region.has_point(to):
		return []
	return Array(_grid.get_id_path(from, to))
