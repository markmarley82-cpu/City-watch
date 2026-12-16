extends Node2D

const Districts = preload("res://scripts/districts.gd")
const HouseDepth = preload("res://scripts/street_house_depth.gd")
## Walk the city streets. The scenery is the browser game's own, recorded from
## its renderer (tools/godot-city-convert.py): ground tiles, buildings, lamps
## and bridges at the same world pixels, with the same walkable squares and doors.
## World pixels: x = 28*(cx-cy), y = 14*(cx+cy) for cell (cx, cy).

signal enter_door(id: String, name: String)
signal leave_city
signal fight_requested(kind: String)
signal travel(to_area: String)
signal cross(to_area: String, cell: Vector2i, goal)

const CELL_W := 28.0
const CELL_H := 14.0
const HUMAN := 58.0        # a person's height in city pixels
const SPEED := 170.0       # city pixels per second (hold the run key to go faster)
const RUN := 1.65
const RUNNER_PACE := 215.0    # the lookout on the run: faster than your walk (170), slower than your run (280)
const RUNNER_SPURT := 300.0   # with you at his heels
const AXES := [Vector2(0.894, 0.447), Vector2(0.894, -0.447)]   # the way the streets run on screen

var data: Dictionary
var walkable := {}
var doors: Array = []
var area := "watch-square"
const AREA_NAMES := {"watch-square": "Pseudopolis Yard · Watch Square", "centre": "The city centre · around the Palace",
	"hidepark": "Hide Park · the north streets", "shades": "The Shades · Market and quay",
	"south": "Small Gods · the Temple and guild yards", "northwest": "Lantern Row · by the Old Crypt", "east": "The University quarter"}


func _place_name() -> String:
	if AREA_NAMES.has(area):
		return AREA_NAMES[area]
	var n: String = Districts.name_of(area)
	return n.trim_prefix("the ").substr(0, 1).to_upper() + n.trim_prefix("the ").substr(1)
var actors: Node2D
var player: Node2D
var player_sprite: AnimatedSprite2D
var camera: Camera2D
var route: Array = []
var ui: CanvasLayer
var prompt: Label
var enter_button: Button
var place_label: Label
var near_door = null
var tall: Array = []   # [sprite, holder] for buildings that can hide the player
var people: Array = []   # {node, sprite, info, route, wait, home}
var near_person = null
var walk_cells: Array = []
const PEOPLE_COUNT := 24
static var walked := 0.0
static var since_incident := 0.0
var panel: PanelContainer
var panel_box: VBoxContainer
var incidents
var bridge
var marker: Node2D
var arrow: Node2D
var task_label: Label
var runner: Node2D = null
var runner_route: Array = []
var runner_time := 0.0
var partner: Node2D
var partner_sprite: AnimatedSprite2D


## Pictures stay loaded for the last few districts, and the districts next door
## are read in the background, so walking from one into the next is quick.
static var _kept := {}        # area -> {path: Texture2D}
static var _kept_order: Array = []
static var _asked := {}       # path -> true, being read in the background
static var _parsed := {}      # area -> its data file


static func _district_data(id: String) -> Dictionary:
	if not _parsed.has(id):
		_parsed[id] = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-" + id + ".json"))
	return _parsed[id]


static func _picture(id: String, path: String) -> Texture2D:
	if not _kept.has(id):
		_kept[id] = {}
	var tex: Texture2D = _kept[id].get(path)
	if tex == null:
		if _asked.has(path):
			_asked.erase(path)
			tex = ResourceLoader.load_threaded_get(path)
		else:
			tex = load(path)
		_kept[id][path] = tex
	return tex


func _warm_neighbours() -> void:
	## Start reading the pictures of the districts you could walk into from here.
	if OS.has_feature("web"):
		return
	var near: Array = Districts.links(area)
	if not OS.has_feature("web"):
		return      # on a PC the streets ahead are read as you walk (see _stream)
	if parts.size() > 1:
		# Whatever could be wanted the next time the ground is laid out, a walk away in any direction.
		near = []
		var reach := Rect2(home_pos - Vector2(3600, 2100), Vector2(7200, 4200))
		for id in Districts.all():
			if FileAccess.file_exists("res://data/city-" + id + ".json"):
				var b: Array = _district_data(id)["bounds"]
				if Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1]).intersects(reach):
					near.append(id)
	for other in near:
		if _kept.has(other) or not FileAccess.file_exists("res://data/city-" + other + ".json"):
			continue
		var d := _district_data(other)
		var paths := {}
		for t in d["ground"]:
			paths[t["file"]] = true
		for sp in d["sprites"]:
			paths[sp["tex"]] = true
		for path in paths:
			if not _asked.has(path) and ResourceLoader.exists(path):
				_asked[path] = true
				ResourceLoader.load_threaded_request(path)


static var _figure_mat: ShaderMaterial


func _settle_figure(n: Node) -> void:
	## Anyone who walks on to the street gets the street's colouring.
	if _figure_mat == null:
		_figure_mat = ShaderMaterial.new()
		_figure_mat.shader = load("res://shaders/figure.gdshader")
	for ch in n.get_children():
		if ch is AnimatedSprite2D and ch.material == null:
			ch.material = _figure_mat
	if not n.child_entered_tree.is_connected(_settle_child):
		n.child_entered_tree.connect(_settle_child)


func _settle_child(ch: Node) -> void:
	if ch is AnimatedSprite2D and ch.material == null:
		ch.material = _figure_mat


static var carry = null     # {"pos": Vector2}: where you stood when the view moved on, to the pixel
var home_pos := Vector2.ZERO
var parts: Array = []


signal area_changed(to_area: String)

var loaded := {}            # district id -> what it put on the street
var sprite_nodes := {}      # a building's place on the map -> its node and which districts drew it
var walk_count := {}        # square -> how many loaded districts have it
var view_shift := {}        # square -> how far to hold the view back from you there, so no bare edge shows
var door_ids := {}
var light_keys := {}
var stream_pos := Vector2(INF, INF)
var stream_wait := 0.0
var stream_want: Array = []
var built := false
var street_life: Node2D


func _wanted_parts(first: String, at: Vector2) -> Array:
	## As few districts as will cover the streets within reach of a spot, most useful first.
	if OS.has_feature("web"):
		return [first]
	var want := Rect2(at - Vector2(2300, 1300), Vector2(4600, 2600))
	var need := {}
	var has := {}
	for id in Districts.all():
		if not FileAccess.file_exists("res://data/city-" + id + ".json"):
			continue
		var b: Array = _district_data(id)["bounds"]
		if not Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1]).intersects(want):
			continue
		var mine: Array = []
		for c in Districts.walk_of(id):
			if want.has_point(to_world(c)):
				mine.append(c)
				need[c] = true
		has[id] = mine
	var out: Array = []
	# What is already down stays first choice, so the set does not churn as you walk.
	var order: Array = [first] + loaded.keys()
	for id in order:
		if has.has(id) and not out.has(id):
			var useful: bool = id == first
			for c in has[id]:
				if need.has(c):
					useful = true
					break
			if useful:
				for c in has[id]:
					need.erase(c)
				out.append(id)
			has.erase(id)
	if not out.has(first):
		out.push_front(first)
	while not need.is_empty() and not has.is_empty():
		var best := ""
		var gain := 0
		for id in has:
			var n := 0
			for c in has[id]:
				if need.has(c):
					n += 1
			if n > gain:
				gain = n
				best = id
		if best == "":
			break
		for c in has[best]:
			need.erase(c)
		has.erase(best)
		out.append(best)
	return out


func _part_files(id: String) -> Array:
	var d: Dictionary = _district_data(id)
	var paths := {}
	for t in d["ground"]:
		paths[t["file"]] = true
	for sp in d["sprites"]:
		paths[sp["tex"]] = true
		if sp.has("glow"):
			paths[sp["glow"]] = true
	return paths.keys()


var requested := {}        # districts whose pictures are being read ahead of you
var load_queue: Array = []  # [district, picture path] still to read, a few each frame


func _drop_stale_requests() -> void:
	## Pictures read for a district you then turned away from are let go again, not hoarded.
	for id in requested.keys():
		if stream_want.has(id) or loaded.has(id) or adding.get("id", "") == id:
			continue
		load_queue = load_queue.filter(func(x): return x[0] != id)
		requested.erase(id)
		_kept.erase(id)


func _request_part(id: String) -> void:
	## Queue a district's pictures to be read, ground first.
	if requested.has(id):
		return
	requested[id] = true
	# Only what will actually be drawn: its ground, and the buildings nobody else has put up already.
	var d: Dictionary = _district_data(id)
	var need := {}
	for t in d["ground"]:
		need[t["file"]] = true
	for sp in d["sprites"]:
		var dst: Array = sp["dst"]
		if not sprite_nodes.has("%d,%d,%d,%d" % [int(dst[0]) / 3, int(dst[1]) / 3, int(dst[2]) / 3, int(dst[3]) / 3]):
			need[sp["tex"]] = true
	for path in need:
		if not (_kept.get(id, {}) as Dictionary).has(path) and ResourceLoader.exists(path):
			load_queue.append([id, path])


func _load_some() -> void:
	## Read pictures for the streets ahead, a few milliseconds' worth each frame, on the main
	## thread. (Reading them on another thread makes the renderer complain and can leave a
	## picture blank for a moment, which is a black patch in the street.)
	if load_queue.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	while not load_queue.is_empty() and Time.get_ticks_usec() - t0 < 4000:
		var item: Array = load_queue.pop_front()
		if not _kept.has(item[0]):
			_kept[item[0]] = {}
		if not _kept[item[0]].has(item[1]):
			_kept[item[0]][item[1]] = load(item[1])


func _part_ready(id: String) -> bool:
	if not requested.has(id):
		return true
	for x in load_queue:
		if x[0] == id:
			return false
	return true


var adding := {}            # the district being laid down a little each frame
var after_add: Array = []   # what still has to be worked out once the streets have changed


func _add_part(id: String) -> void:
	## Lay one district on the ground beside whatever is already there, all at once.
	if loaded.has(id):
		return
	_begin_part(id)
	while not adding.is_empty():
		_add_step(100000)


func _begin_part(id: String) -> void:
	adding = {"id": id, "d": _district_data(id), "rec": {"ground": [], "keys": [], "cells": []}, "gi": 0, "si": 0}


func _add_step(budget: int) -> void:
	## A slice of the work: one ground picture, or a few dozen buildings, or the streets themselves.
	var id: String = adding["id"]
	var d: Dictionary = adding["d"]
	var rec: Dictionary = adding["rec"]
	var grounds: Array = d["ground"]
	if int(adding["gi"]) < grounds.size():
		var todo := mini(grounds.size(), int(adding["gi"]) + maxi(1, budget / 40))
		for gi in range(int(adding["gi"]), todo):
			var t: Dictionary = grounds[gi]
			var s := Sprite2D.new()
			s.texture = _picture(id, t["file"])
			s.centered = false
			s.position = Vector2(t["x"], t["y"])
			s.z_index = -100
			add_child(s)
			rec["ground"].append(s)
		adding["gi"] = todo
		return
	var sprites: Array = d["sprites"]
	if int(adding["si"]) < sprites.size():
		var upto := mini(sprites.size(), int(adding["si"]) + budget)
		for si in range(int(adding["si"]), upto):
			_add_sprite(id, sprites[si], rec)
		adding["si"] = upto
		return
	_grid_ready()
	# Squares by the ragged edge of the painted ground: the view is held back there (tools/godot-open-streets.py).
	var held: Dictionary = d.get("view", {})
	for k in held:
		var at: PackedStringArray = str(k).split(",")
		view_shift[Vector2i(int(at[0]), int(at[1]))] = Vector2(held[k][0], held[k][1])
	for c in d["walk"]:
		var cell := Vector2i(c[0], c[1])
		walk_count[cell] = int(walk_count.get(cell, 0)) + 1
		walkable[cell] = true
		_grid.set_point_solid(cell, false)
		rec["cells"].append(cell)
	for dr in d["doors"]:
		if not door_ids.has(dr["id"]):
			var dd: Dictionary = (dr as Dictionary).duplicate(true)
			door_ids[dr["id"]] = dd
			doors.append(dd)
			if built:
				_add_door_mark(dd)
		else:
			# The same door in a second district: a district that can't reach the entrance gives a stand
			# square some way off. Whichever district loads first, use the square nearest the real entrance (#545).
			var had: Dictionary = door_ids[dr["id"]]
			if dr.has("door") and _door_gap(dr) < _door_gap(had) and walkable.has(Vector2i(int(dr["cell"][0]), int(dr["cell"][1]))):
				had["cell"] = (dr["cell"] as Array).duplicate()
				if dr.has("arrive"):
					had["arrive"] = dr["arrive"]
				if built:
					for m in door_marks:
						if is_instance_valid(m) and str((m as Node).get_meta("door_id", "")) == str(had["id"]):
							(m as Node).queue_free()
					_add_door_mark(had)
	for l in d.get("lights", []):
		var lk := Vector2i(int(l[0]) / 6, int(l[1]) / 6)
		if not light_keys.has(lk):
			light_keys[lk] = true
			data["lights"].append(l)
			if built:
				_add_lamp(l)
	loaded[id] = rec
	parts = loaded.keys()
	adding = {}
	requested.erase(id)


func _add_sprite(id: String, sp: Dictionary, rec: Dictionary) -> void:
	var dst: Array = sp["dst"]
	var key := "%d,%d,%d,%d" % [int(dst[0]) / 3, int(dst[1]) / 3, int(dst[2]) / 3, int(dst[3]) / 3]
	if sprite_nodes.has(key):
		var had: Dictionary = sprite_nodes[key]
		had["owners"] += 1
		rec["keys"].append(key)
		# The same house is in several districts, and only some of them carry its lit windows (#203):
		# whichever district loads first, the lights go on.
		if sp.has("glow") and not had.get("glow", false) and had["node"] is Node2D and (had["node"] as Node2D).get_child_count() > 0:
			var first := (had["node"] as Node2D).get_child(0) as Sprite2D
			if first != null and _add_glow(id, sp, dst, had["node"], first.position):
				had["glow"] = true
		return
	var tex: Texture2D = _picture(id, sp["tex"])
	if tex == null:
		return
	rec["keys"].append(key)
	var src: Array = sp["src"]
	var region := AtlasTexture.new()
	region.atlas = tex
	region.region = Rect2(src[0], src[1], src[2], src[3])
	var s := Sprite2D.new()
	s.texture = region
	s.centered = false
	s.scale = Vector2(dst[2] / maxf(1.0, src[2]), dst[3] / maxf(1.0, src[3]))
	var node: Node = s
	var entry = null
	var glowing := false
	if (sp["flat"] and not HouseDepth.is_raised_roof(sp["tex"])) or _is_deck(dst):
		# Flat things, and anything you walk on top of (a bridge), lie under everybody's feet.
		s.position = Vector2(dst[0], dst[1])
		s.z_index = -50 if sp["flat"] else -45
		add_child(s)
	else:
		# Sort the facade and its lights at the footprint, not the canvas edge.
		# The same holder is used by player occlusion and the temporary fade.
		var holder := Node2D.new()
		var sort_y: float = HouseDepth.sort_y(sp["tex"], dst)
		holder.position = Vector2(dst[0], sort_y)
		s.position = Vector2(0, dst[1] - sort_y)
		holder.add_child(s)
		glowing = sp.has("glow") and _add_glow(id, sp, dst, holder, s.position)
		actors.add_child(holder)
		node = holder
		if str(sp.get("landmark", "")) == "tower-of-art":
			_add_ravens(holder)
		if dst[3] > 70:
			entry = [s, holder, Rect2(dst[0], dst[1], dst[2], dst[3]), tex, Rect2(src[0], src[1], src[2], src[3])]
			tall.append(entry)
	sprite_nodes[key] = {"node": node, "owners": 1, "tall": entry, "glow": glowing}


static var _glow_mat: CanvasItemMaterial


func _add_glow(id: String, sp: Dictionary, dst: Array, holder: Node, at: Vector2) -> bool:
	## Its windows and lanterns, painted on a sheet of their own: lit as night comes on.
	var lit: Texture2D = _picture(id, sp["glow"])
	if lit == null:
		return false
	var g := Sprite2D.new()
	g.texture = lit
	g.centered = false
	g.scale = Vector2(dst[2] / maxf(1.0, float(lit.get_width())), dst[3] / maxf(1.0, float(lit.get_height())))
	g.position = at
	if _glow_mat == null:
		_glow_mat = CanvasItemMaterial.new()
		_glow_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	g.material = _glow_mat
	var n := night_amount()
	g.modulate = Color(1.5, 1.3, 1.0, n)
	g.visible = n > 0.02
	holder.add_child(g)
	window_glows.append(g)
	return true
var window_glows: Array = []     # the lit-window sheets of the landmark buildings in view


func _is_deck(dst: Array) -> bool:
	## Is this something people walk across and not a building? The only things
	## painted this wide in one piece are the river bridges.
	return dst[2] >= 1000.0


func _remove_part(id: String) -> void:
	if not loaded.has(id):
		return
	var rec: Dictionary = loaded[id]
	for n in rec["ground"]:
		n.queue_free()
	for key in rec["keys"]:
		var e: Dictionary = sprite_nodes[key]
		e["owners"] -= 1
		if int(e["owners"]) <= 0:
			if e["tall"] != null:
				tall.erase(e["tall"])
			(e["node"] as Node).queue_free()
			sprite_nodes.erase(key)
	for cell in rec["cells"]:
		var n: int = int(walk_count.get(cell, 1)) - 1
		if n <= 0:
			walk_count.erase(cell)
			walkable.erase(cell)
			_grid.set_point_solid(cell, true)
		else:
			walk_count[cell] = n
	loaded.erase(id)
	_kept.erase(id)        # let the pictures go; they are read again in the background if you come back
	parts = loaded.keys()


func _parts_changed(at_once := true) -> void:
	## The streets on the ground have changed: redo what is worked out from them.
	_lamp_cover.clear()      # the buildings in front of the lamps may have changed
	_lamp_ground.clear()
	_lamp_light.clear()
	var b: Array = []
	for id in loaded:
		var x: Array = _district_data(id)["bounds"]
		b = x.duplicate() if b.is_empty() else [minf(b[0], x[0]), minf(b[1], x[1]), maxf(b[2], x[2]), maxf(b[3], x[3])]
	data["bounds"] = b
	if camera != null:
		camera.limit_left = int(b[0])
		camera.limit_top = int(b[1])
		camera.limit_right = int(b[2])
		camera.limit_bottom = int(b[3])
	after_add = ["pieces", "carts", "minimap"]
	while at_once and not after_add.is_empty():
		_after_step()


func _after_step() -> void:
	var what: String = after_add.pop_front()
	if what == "pieces":
		_piece.clear()
		_label_pieces()
	elif built and what == "carts":
		_find_cart_runs()
	elif built and what == "minimap":
		_build_minimap_texture()
		if minimap != null:
			minimap.queue_redraw()


func _stream(delta: float) -> void:
	## The city comes and goes round you as you walk. Nothing is rebuilt, so nothing jumps.
	if OS.has_feature("web") or not built or player == null:
		return
	_load_some()
	# Work in hand is done a little every frame, so no single frame carries it all.
	if not adding.is_empty():
		_add_step(45)
		if adding.is_empty():
			_parts_changed(false)
		return
	if not after_add.is_empty():
		_after_step()
		return
	stream_wait -= delta
	if stream_wait > 0.0:
		return
	stream_wait = 0.25
	var here := _near_walkable(to_cell(player.position))
	if player.position.distance_to(stream_pos) > 320.0:
		stream_pos = player.position
		var home: String = Districts.best_for(here, "")
		if home == "":
			home = area
		stream_want = _wanted_parts(home, player.position)
		for id in stream_want:
			if not loaded.has(id):
				_request_part(id)
		if home != area:
			area = home
			area_changed.emit(area)
			if place_label != null:
				place_label.text = _place_name()
			var g = _game()
			if g != null:
				var visited: Array = g.state.get("visited", [])
				if not visited.has(area):
					visited.append(area)
					g.state["visited"] = visited
	var changed := false
	# One district at a time, and only once its pictures are read, so there is no stall.
	for id in stream_want:
		if not loaded.has(id) and _part_ready(id):
			_begin_part(id)
			return
	if not changed:
		var keep := Rect2(player.position - Vector2(2900, 1700), Vector2(5800, 3400))
		for id in loaded.keys():
			if stream_want.has(id) or id == area:
				continue
			var x: Array = _district_data(id)["bounds"]
			if not Rect2(x[0], x[1], x[2] - x[0], x[3] - x[1]).intersects(keep):
				_remove_part(id)
				changed = true
				break
	if changed:
		_parts_changed(false)
	_drop_stale_requests()
	_move_far_people()
	_refresh_street_life()


func _move_far_people() -> void:
	## Folk you have left a long way behind turn up again on the streets ahead, out of sight.
	for p in people:
		var node: Node2D = p["node"]
		if node.position.distance_to(player.position) < 1700.0 or p.get("talking", 0.0) > 0.0:
			continue
		for tries in 12:
			var ang := randf() * TAU
			var c: Vector2i = _near_walkable(to_cell(player.position + Vector2(cos(ang), sin(ang) * 0.6) * randf_range(950.0, 1400.0)))
			if walkable.has(c) and to_world(c).distance_to(player.position) > 800.0:
				node.position = to_world(c)
				node.visible = true
				p["home"] = c
				p["route"] = []
				p["wait"] = randf_range(0.5, 3.0)
				p.erase("errand")
				p["inside"] = 0.0
				_dress_person(p, _street_folk_for(c))
				break


func build(city_name: String, start_door := "watch") -> void:
	var _t0 := Time.get_ticks_msec()
	var d0: Dictionary = _district_data(city_name)
	area = city_name
	var at: Vector2 = to_world(Districts.centre(city_name))
	if carry != null:
		at = carry["pos"]
	elif start_door.begins_with("cell:"):
		var xy := start_door.substr(5).split(",")
		at = to_world(Vector2i(int(xy[0]), int(xy[1])))
	else:
		var found := false
		for d in d0["doors"]:
			if d["id"] == start_door:
				at = to_world(Vector2i(d["cell"][0], d["cell"][1]))
				found = true
		if not found:
			# The door you came out of is on another district's list: lay the streets out round it all the same.
			for other in Districts.all():
				for d in Districts.doors_of(other):
					if str(d["id"]) == start_door:
						at = to_world(Vector2i(d["cell"][0], d["cell"][1]))
						found = true
				if found:
					break
	home_pos = at
	data = {"name": d0["name"], "walk": d0["walk"], "doors": [], "lights": [], "bounds": (d0["bounds"] as Array).duplicate(), "exits": d0.get("exits", []) if OS.has_feature("web") else []}
	actors = Node2D.new()
	actors.y_sort_enabled = true
	# Figures are drawn far smaller than they were painted: smooth them, don't let them sparkle.
	actors.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	actors.child_entered_tree.connect(_settle_figure)
	add_child(actors)
	for id in _wanted_parts(city_name, at):
		_add_part(id)
	stream_want = loaded.keys()
	# Pictures kept from wherever you were last (before a room, a fight, a journey) are let go.
	if not OS.has_feature("web"):
		for k in _kept.keys():
			if not loaded.has(k):
				_kept.erase(k)
	for e in data.get("exits", []):
		doors.append({"id": "exit:" + str(e["to"]), "name": e["name"], "cell": e["cell"], "arrive": e["arrive"], "exit": true})
	if OS.has_feature("web"):
		while _kept.size() > 2:
			for k in _kept.keys():
				if k != city_name:
					_kept.erase(k)
					break

	if OS.get_environment("BUILD_TIMES") != "": print("  sprites ", Time.get_ticks_msec() - _t0, " n ", data["sprites"].size())
	_parts_changed()
	if OS.get_environment("BUILD_TIMES") != "": print("  pieces ", Time.get_ticks_msec() - _t0)
	_find_cart_runs()
	if OS.get_environment("BUILD_TIMES") != "": print("  carts ", Time.get_ticks_msec() - _t0)
	_add_street_life.call_deferred()
	_warm_neighbours()
	_add_door_marks()
	_add_trail()
	var seen_game = _game()
	if seen_game != null:
		var visited: Array = seen_game.state.get("visited", [])
		if not visited.has(area):
			visited.append(area)
			seen_game.state["visited"] = visited
	_add_lights()
	_add_player(_door_cell(start_door))
	if carry != null:
		if can_stand(carry["pos"]):
			player.position = carry["pos"]
		carry = null
	home_pos = player.position
	# Street folk keep to the streets around you, not the whole of what's loaded.
	for wc in walkable:
		var off: Vector2 = to_world(wc) - player.position
		if parts.size() <= 1 or (absf(off.x) < 2300.0 and absf(off.y) < 1300.0):
			walk_cells.append(wc)
	if walk_cells.is_empty():
		walk_cells.append(to_cell(player.position))
	_add_people()
	_add_partner()
	bridge = load("res://scripts/bridge_case.gd").new(get_tree().root.get_node("Game"))
	marker = Node2D.new()
	marker.z_index = 200
	var HudArt = load("res://scripts/ui.gd")
	var gem := Sprite2D.new()
	gem.texture = HudArt.pointer(false)
	gem.scale = Vector2(0.5, 0.5)
	gem.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	gem.position = Vector2(0, -86)
	marker.add_child(gem)
	var ring := Sprite2D.new()
	ring.texture = HudArt.ground_ring()
	ring.scale = Vector2(0.6, 0.6)
	ring.modulate.a = 0.85
	marker.add_child(ring)
	add_child(marker)
	camera = Camera2D.new()
	# Closer in on small screens (phones), so people are big enough to see.
	var small := DisplayServer.screen_get_size().x < 1200 or OS.has_feature("mobile") or OS.has_feature("web_ios") or OS.has_feature("web_android")
	camera.zoom = Vector2(2.0, 2.0) if small else Vector2(1.45, 1.45)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	var b: Array = data["bounds"]
	camera.limit_left = int(b[0])
	camera.limit_top = int(b[1])
	camera.limit_right = int(b[2])
	camera.limit_bottom = int(b[3])
	player.add_child(camera)
	camera.make_current()
	if OS.get_environment("BUILD_TIMES") != "": print("  to ui ", Time.get_ticks_msec() - _t0)
	_build_ui()
	if OS.get_environment("BUILD_TIMES") != "": print("  done ", Time.get_ticks_msec() - _t0)
	built = true
	if street_life == null:
		# moths, pigeons and the odd shower
		street_life = load("res://scripts/street_life.gd").new()
		street_life.city = self
		add_child(street_life)
	stream_pos = player.position


# ---------------------------------------------------------------- cells

static func to_world(c: Vector2i) -> Vector2:
	return Vector2(CELL_W * (c.x - c.y), CELL_H * (c.x + c.y))


static func to_cell(p: Vector2) -> Vector2i:
	var u := p.x / CELL_W
	var v := p.y / CELL_H
	return Vector2i(roundi((u + v) / 2.0), roundi((v - u) / 2.0))


func can_stand(p: Vector2) -> bool:
	return walkable.has(to_cell(p))


func _door_cell(id: String) -> Vector2i:
	if id.begins_with("cell:"):
		# Carrying on from a save: the square you were standing on.
		var xy := id.substr(5).split(",")
		var at := Vector2i(int(xy[0]), int(xy[1]))
		return _near_walkable(at, 12)
	for d in doors:
		if d["id"] == id:
			var c: Array = d.get("arrive", d["cell"])
			return Vector2i(c[0], c[1])
	# Not a door on these streets: somewhere to stand near where the streets were laid out.
	return _near_walkable(to_cell(home_pos), 12)


var mouse_walking := false
var hold_timer := 0.0


func _step_keys(dir: Vector2, dist: float) -> void:
	## Walk the way the keys point. Against a wall you slide along the street
	## instead of stopping, so one key will carry you down a slanting street.
	var from := player.position
	if _clear(from, from + dir * dist) and can_stand(from + dir * (dist + 6.0)):
		player.position = from + dir * dist
		return
	var options: Array = []
	for axis in AXES:
		var along: float = dir.dot(axis)
		if absf(along) > 0.15:
			options.append([absf(along), axis * signf(along)])
	options.sort_custom(func(a, b): return a[0] > b[0])
	for o in options:
		var step: Vector2 = o[1] * dist
		if can_stand(from + step) and can_stand(from + o[1] * (dist + 4.0)):
			player.position = from + step
			return
	if can_stand(from + dir * dist):
		player.position = from + dir * dist
		return
	for o in options:
		if can_stand(from + o[1] * dist):
			player.position = from + o[1] * dist
			return
	for s in [Vector2(dir.x, 0), Vector2(0, dir.y)]:
		if s != Vector2.ZERO and can_stand(from + s * dist):
			player.position = from + s * dist
			return


func _clear(a: Vector2, b: Vector2) -> bool:
	## Can you walk in a straight line from a to b?
	var n := int(ceil(a.distance_to(b) / 7.0))
	for i in range(1, n + 1):
		if not can_stand(a.lerp(b, float(i) / n)):
			return false
	return true


var far_goal = null         # somewhere clicked beyond the streets laid out so far: keep going till you get there
var far_wait := 0.0
var far_tries := 0


func _tick_far_goal(delta: float) -> void:
	if far_goal == null:
		return
	if not route.is_empty():
		far_tries = 0
		return
	far_wait -= delta
	if far_wait > 0.0 or _busy():
		return
	far_wait = 0.4
	far_tries += 1
	if player.position.distance_to(far_goal) < 60.0 or far_tries > 30:
		far_goal = null
		return
	walk_to(far_goal, true)


func walk_to(world: Vector2, keep_far := false) -> void:
	## Walk the player to a spot: straight lines where the way is clear, and if
	## the spot itself can't be reached, the nearest place to it that can.
	var from := to_cell(player.position)
	if not walkable.has(from):
		from = _near_walkable(from, 6)
	var want := to_cell(world)
	if not keep_far:
		far_goal = null
		far_tries = 0
	if not walkable.has(want) and not walkable.has(_near_walkable(want, 10)):
		# Past the streets on the ground just now: head along the way there, and carry on as more arrives.
		var far = Districts.spot_anywhere(want, 6)
		if far != null:
			var last = null
			for c in Districts.path(from, far):
				if not walkable.has(c) or not _same_piece(from, c):
					break
				last = c
			if last != null and last != from:
				far_goal = to_world(far)
				want = last
				world = to_world(last)
	# Straight to the square if it is street; otherwise to the nearest bit of street to it.
	var best := want if walkable.has(want) else _near_walkable(want, 10)
	var pts: Array = pathfind(from, best) if walkable.has(best) else []
	if pts.is_empty() and best != from:
		# Cut off from there (the far side of a wall): go as near as the streets you are on allow.
		var prev := {from: from}
		var queue: Array = [from]
		best = from
		var best_d := INF
		var i := 0
		while i < queue.size() and i < 4000:
			var c: Vector2i = queue[i]
			i += 1
			var dd := to_world(c).distance_squared_to(world)
			if dd < best_d:
				best_d = dd
				best = c
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				var n: Vector2i = c + d
				if walkable.has(n) and not prev.has(n):
					if d.x != 0 and d.y != 0 and not (walkable.has(c + Vector2i(d.x, 0)) and walkable.has(c + Vector2i(0, d.y))):
						continue
					prev[n] = c
					queue.append(n)
		var c2: Vector2i = best
		while c2 != from:
			pts.push_front(to_world(c2))
			c2 = prev[c2]
	if best == want and can_stand(world):
		pts.append(world)   # the exact spot, not the middle of its square
	# Pull the path straight: skip every corner you can see past.
	var out: Array = []
	var anchor := player.position
	var k := 0
	while k < pts.size():
		var far := k
		var j := mini(pts.size() - 1, k + 60)
		while j > k:
			if _clear(anchor, pts[j]):
				far = j
				break
			j -= 1
		out.append(pts[far])
		anchor = pts[far]
		k = far + 1
	route = out


var _grid: AStarGrid2D


func _grid_ready() -> void:
	if _grid != null:
		return
	_grid = AStarGrid2D.new()
	_grid.region = Rect2i(-8, -8, 336, 400)
	_grid.cell_size = Vector2(1, 1)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()
	_grid.fill_solid_region(_grid.region, true)


func pathfind(from: Vector2i, to: Vector2i) -> Array:
	## The way along the streets from one square to another, as points to walk through.
	if not walkable.has(to) or _grid == null or not _grid.region.has_point(to):
		return []
	if not walkable.has(from):
		from = _near_walkable(from)
		if not walkable.has(from):
			return []
	var out: Array = []
	var cells: Array = _grid.get_id_path(from, to)
	for i in range(1, cells.size()):
		out.append(to_world(cells[i]))
	return out


# ---------------------------------------------------------------- the player

var _player_armoured := false


func _add_player(cell: Vector2i) -> void:
	var Looks = load("res://scripts/looks.gd")
	var g = get_tree().root.get_node_or_null("Game")
	var look: Dictionary = Looks.current(g) if g != null else Looks.LIST["human"]
	_player_armoured = Looks.has_breastplate(g)
	var tex: Texture2D = Looks.room_sheet(look, _player_armoured)
	var frames := SpriteFrames.new()
	for anim in [["idle", 0, 5.0], ["walk", 1, 10.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = Rect2(c * Looks.CELL.x, anim[1] * Looks.CELL.y, Looks.CELL.x, Looks.CELL.y)
			frames.add_frame(anim[0], a)
	_add_player_actions(frames, look)
	player_sprite = AnimatedSprite2D.new()
	player_sprite.sprite_frames = frames
	player_sprite.animation_finished.connect(func():
		if player_sprite.animation == "pickup":
			player_sprite.play("idle"))
	player_sprite.centered = false
	player_sprite.offset = -Looks.foot(look)
	var k: float = HUMAN * float(look["size"]) / float(look["visible"])
	player_sprite.scale = Vector2(k, k)
	player_sprite.play("idle")
	player = Node2D.new()
	player.position = to_world(cell)
	var shadow: Sprite2D = load("res://scripts/ui.gd").shadow(13, 5, 0.55)
	player.add_child(shadow)
	player.add_child(player_sprite)
	actors.add_child(player)
	if g != null and not g.changed.is_connected(_refresh_player_armour):
		g.changed.connect(_refresh_player_armour)


func _add_player_actions(frames: SpriteFrames, look: Dictionary) -> void:
	## A proper run and a crouch to pick things up, when that recruit's actions sheet has been painted.
	var Cast = load("res://scripts/cast.gd")
	var name := str(look["cast"]) + ("-plate" if _player_armoured else "") + "-actions"
	if not Cast.has("street", name):
		name = str(look["cast"]) + "-actions"      # the plain one will do until the armoured one is in
	if not Cast.has("street", name):
		return
	var tex: Texture2D = load(Cast.sheet("street", name)["path"])
	for anim in [["run", 0, 13.0, true], ["pickup", 1, 9.0, false]]:
		if frames.has_animation(anim[0]):
			frames.remove_animation(anim[0])
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], anim[3])
		for c in 6:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = Rect2(c * 320, anim[1] * 448, 320, 448)
			frames.add_frame(anim[0], a)


func play_pickup() -> void:
	if is_instance_valid(player_sprite) and player_sprite.sprite_frames.has_animation("pickup"):
		player_sprite.play("pickup")


func _refresh_player_armour() -> void:
	if not is_instance_valid(player_sprite):
		return
	var g = get_tree().root.get_node_or_null("Game")
	var Looks = load("res://scripts/looks.gd")
	var armoured: bool = Looks.has_breastplate(g)
	if armoured == _player_armoured:
		return
	_player_armoured = armoured
	Looks.set_room_atlas(player_sprite.sprite_frames, Looks.room_sheet(Looks.current(g), armoured))
	_add_player_actions(player_sprite.sprite_frames, Looks.current(g))


var peek: ShaderMaterial


func _peek_material() -> ShaderMaterial:
	if peek == null:
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
uniform vec2 centre;
uniform float radius = 74.0;
varying vec2 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 d = (world - centre) * vec2(1.0, 0.8);
	COLOR.a *= mix(0.12, 1.0, smoothstep(radius * 0.55, radius, length(d)));
}"""
		peek = ShaderMaterial.new()
		peek.shader = sh
	return peek


var _pixels := {}   # texture -> Image, for seeing whether a building really covers you
const PEEK := 150.0   # how far the window reaches when you are behind a building (it was 74: a porthole)


func _hides_player(t: Array, feet = null) -> bool:
	## Is the player (or whoever stands at `feet`) actually behind this building's paint, not just inside its box?
	var base: Vector2 = player.position if feet == null else feet
	var tex: Texture2D = t[3]
	var img: Image = _pixels.get(tex)
	if img == null:
		img = tex.get_image()
		if img == null:
			return true
		if img.is_compressed():
			img.decompress()
		_pixels[tex] = img
	var rect: Rect2 = t[2]
	var src: Rect2 = t[4]
	# Hidden means most of you: a roof tip over your boots doesn't count.
	var covered := 0
	for up in [HUMAN * 0.95, HUMAN * 0.7, HUMAN * 0.45, HUMAN * 0.2]:
		var at: Vector2 = base + Vector2(0, -up)
		if not rect.has_point(at):
			continue
		var px := src.position + (at - rect.position) / rect.size * src.size
		if px.x >= 0 and px.y >= 0 and px.x < img.get_width() and px.y < img.get_height() and img.get_pixel(int(px.x), int(px.y)).a > 0.4:
			covered += 1
	return covered >= 2


func _spot_covered(at: Vector2) -> bool:
	## Would somebody (or a stall) standing here be hidden behind a building's paint?
	## Watch Square, 10 Dec: an incident's stall stood where only the see-through showed it.
	for t in tall:
		if (t[1] as Node2D).position.y > at.y and (t[2] as Rect2).has_point(at + Vector2(0, -HUMAN * 0.5)) and _hides_player(t, at):
			return true
	return false


func _has(item: String) -> bool:
	var g = _game()
	return g != null and int((g.state.get("kit", {}) as Dictionary).get(item, 0)) > 0


func _k(action: String) -> String:
	var a = get_tree().root.get_node_or_null("Audio")
	return a.key_name(action) if a != null else action


func _e() -> String:
	return "[%s]  " % _k("interact")


static var _prof := OS.get_environment("PROFILE") != ""
static var _prof_max := {}


func _prof_add(name: String, t0: int) -> void:
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	if ms > float(_prof_max.get(name, 0.0)):
		_prof_max[name] = ms


func _process(delta: float) -> void:
	# A pointer nobody has asked for lately is a leftover from a job that's over: put it away (play test,
	# 13 Dec: two gold arrows outside the Market Hall, one of them left from the lost lad).
	if job_pin != null and job_pin.visible and Engine.get_process_frames() - int(job_pin.get_meta("frame", 0)) > 3 and not talking() and not _busy():
		job_pin.visible = false
	# The instruction steps aside while the notebook, the map or a panel is open (it covered the notebook's tabs).
	# Here, before anything returns early: with the notebook open, nothing below ran and it stayed on top.
	if task_label != null:
		task_label.get_parent().modulate.a = 0.0 if (book != null and is_instance_valid(book)) or atlas_sheet != null or info_open or (panel != null and panel.visible) else 1.0
		_fit_task_plate()
	# If an overlay blocks the recruit during a pursuit, the runner and the clock wait too.
	# Dialogue has its own tick/advance path and must still be allowed to finish.
	if not talking() and _busy() and (_lad_running() or job.get("kind", "") == "chase"):
		_info_keys()   # still let the Notebook and map close with their usual keys
		return
	if delta > 0.1 and camera != null:
		camera.reset_smoothing()   # after a hitch, don't let the view swing past you
	if camera != null and player != null:
		var want: Vector2 = view_shift.get(to_cell(player.position), Vector2.ZERO)
		camera.offset = camera.offset.lerp(want, minf(1.0, delta * 3.0)) if camera.offset.distance_to(want) > 0.5 else want
	var was_talking := talking()
	var _p0 := Time.get_ticks_usec()
	_tick_clock(delta)
	if _prof: _prof_add("_tick_clock(delta)", _p0)
	if was_talking or talking():
		return   # someone is speaking: stand and listen
	var _p1 := Time.get_ticks_usec()
	_update_hover()
	if _prof: _prof_add("_update_hover()", _p1)
	var _p2 := Time.get_ticks_usec()
	_update_trail(delta)
	if _prof: _prof_add("_update_trail(delta)", _p2)
	save_timer += delta
	if save_timer > 15.0:
		save_where()
	if _info_keys():
		return
	var start := player.position
	var dir := _keys_dir()
	var pace := SPEED * (RUN if Input.is_action_pressed("run") else 1.0) * (1.12 if _has("boots") else 1.0)
	if dir != Vector2.ZERO:
		pending = null
		far_goal = null
		beyond = null
		mouse_walking = false
		route.clear()
		_step_keys(dir.normalized(), pace * delta)
	else:
		if mouse_walking and (not _busy()):
			# Hold the mouse button down and you keep walking towards the pointer.
			hold_timer -= delta
			if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
				mouse_walking = false
			elif hold_timer <= 0.0 and pending == null and _mouse().distance_to(player.position) > 40.0:
				hold_timer = 0.18
				walk_to(_mouse())
		var left := pace * delta
		while left > 0.0 and not route.is_empty():
			var target: Vector2 = route[0]
			var to_go := target - player.position
			if to_go.length() <= left:
				left -= to_go.length()
				player.position = target
				route.pop_front()
			else:
				player.position += to_go.normalized() * left
				left = 0.0
	if _busy():
		player.position = start
		route.clear()
	var moved := player.position - start
	walked += moved.length()
	_try_cross(delta, moved)
	since_incident += delta
	# Every so often, between cases, something happens on your beat.
	var on_case: bool = _game() != null and _game().active() != null
	if walked > (3600.0 if on_case else 900.0) and since_incident > (240.0 if on_case else 45.0) and (not _busy()) and job.is_empty() and incident_stage == "":
		_maybe_incident()
	if moved.length() > 0.01:
		if absf(moved.x) > 0.01:
			player_sprite.flip_h = moved.x > 0
		var gait := "run" if Input.is_action_pressed("run") and player_sprite.sprite_frames.has_animation("run") else "walk"
		if player_sprite.animation != gait:
			player_sprite.play(gait)
	elif player_sprite.animation != "idle" and player_sprite.animation != "pickup":
		player_sprite.play("idle")

	# Fade any building standing in front of the player, as the browser game does.
	var body := Rect2(player.position + Vector2(-14, -HUMAN), Vector2(28, HUMAN))
	var hidden := false
	for t in tall:
		if (t[1] as Node2D).position.y > player.position.y and (t[2] as Rect2).intersects(body) and _hides_player(t):
			hidden = true
			break
	# A soft window in the buildings around you, not a whole building gone ghostly. Once you are behind
	# one, the window is wide enough to show the street you are standing in, and it opens in every
	# building in front of that patch, not only the one over your head: you can see where you can go.
	var patch := Rect2(player.position + Vector2(-PEEK, -PEEK * 1.25 - HUMAN * 0.5), Vector2(PEEK * 2.0, PEEK * 2.5))
	for t in tall:
		var spr: Sprite2D = t[0]
		var open_it: bool = hidden and (t[1] as Node2D).position.y > player.position.y and (t[2] as Rect2).intersects(patch)
		if open_it and spr.material == null:
			spr.material = _peek_material()
		elif not open_it and spr.material != null:
			spr.material = null
	if peek != null:
		peek.set_shader_parameter("centre", player.position + Vector2(0, -HUMAN * 0.5))
		peek.set_shader_parameter("radius", PEEK)

	var _p3 := Time.get_ticks_usec()
	_move_people(delta)
	if _prof: _prof_add("_move_people(delta)", _p3)
	var _p4 := Time.get_ticks_usec()
	_move_partner(delta)
	if _prof: _prof_add("_move_partner(delta)", _p4)
	_move_runner(delta)
	_move_lost(delta)
	var _p5 := Time.get_ticks_usec()
	_move_carts(delta)
	_tick_ravens(delta)
	_tick_lamp_cover(delta)
	_tick_touches(delta)
	_tick_unloaders(delta)
	if _prof: _prof_add("_move_carts(delta)", _p5)
	var _p6 := Time.get_ticks_usec()
	_city_life(delta)
	if _prof: _prof_add("_city_life(delta)", _p6)
	var _p7 := Time.get_ticks_usec()
	_move_street_life(delta)
	if _prof: _prof_add("_move_street_life(delta)", _p7)
	if lantern_glow != null and lantern_glow.visible:
		lantern_glow.position = player.position + Vector2(0, -8)
	var _p8 := Time.get_ticks_usec()
	_case_people(delta)
	if _prof: _prof_add("_case_people(delta)", _p8)
	_partner_chatter(delta)
	var _p9 := Time.get_ticks_usec()
	_update_assignment()
	_show_near_door_marks()
	if _prof: _prof_add("_update_assignment()", _p9)

	# The nearest door within reach.
	near_door = null
	var here := to_cell(player.position)
	var best := 3.5
	for d in doors:
		var dist := Vector2(here - Vector2i(d["cell"][0], d["cell"][1])).length()
		if d.get("exit", false):
			dist -= 1.5   # the way onward wins over a shop door beside it
		if dist < best:
			best = dist
			near_door = d
	if _lad_running():
		near_door = null      # no "Enter Smithy" while you are after the lad: doors wait until he is cornered
	var here_actions: Array = bridge.actions_at(to_cell(player.position), 4.2) if bridge != null else []
	here_actions = here_actions.filter(func(a): return a[0] != "alarm")
	# Menu/Back works wherever you stand, even beside a case, an offer or the bridge (#547).
	if Input.is_action_just_pressed("leave") and not _busy():
		save_where()
		leave_city.emit()
		return
	if pending != null and pending["kind"] == "case" and route.is_empty() and not _busy():
		# You clicked the case's own mark or one of its people. Once you are there, get on with it; if
		# there is no way to it, let the click go (and never do some other thing you happen to be near).
		var gap: float = (pending["pos"] as Vector2).distance_to(player.position)
		if gap > 150.0:
			if Time.get_ticks_msec() - int(pending.get("at", 0)) > 1200:
				pending = null
		else:
			pending = null
			if not here_actions.is_empty():
				show_case_here()
				return
			var clicked_place := _case_place_here()
			if clicked_place != "":
				case_interact(clicked_place)
				return
	near_person = null
	if here_actions.is_empty():
		var pd := 46.0
		for p in people:
			var dd: float = (p["node"] as Node2D).position.distance_to(player.position)
			if dd < pd:
				pd = dd
				near_person = p
		if near_person != null and near_door != null:
			# Somebody standing by a doorway: whichever you are nearer is the one you mean, and a paper
			# seller always is (you came over to buy a paper, not to go indoors).
			var door_at: Vector2 = to_world(Vector2i(int(near_door["cell"][0]), int(near_door["cell"][1])))
			if near_person["info"].has("papers") or pd <= door_at.distance_to(player.position) + 6.0:
				near_door = null
			else:
				near_person = null
	var off := _offer() if here_actions.is_empty() else {}
	if not off.is_empty() and (not _busy()):
		var oc = off.get("cell", _case_cell(off["place"]))
		if oc != null and Vector2(here - oc).length() <= 4.2:
			prompt.text = _e() + "Hear %s out" % off.get("ask", off["who"])
			enter_button.text = "Hear %s out" % off.get("ask", off["who"])
			enter_button.visible = true
			if Input.is_action_just_pressed("interact"):
				take_offer()
			return
	var case_place := _case_place_here() if here_actions.is_empty() else ""
	if case_place != "" and (not _busy()):
		var first: Dictionary = _case_leads_at(case_place)[0]
		prompt.text = _e() + str(first["label"])
		enter_button.text = str(first["label"])
		enter_button.visible = true
		if Input.is_action_just_pressed("interact"):
			case_interact(case_place)
		return
	if here_actions.size() >= 2 and (not _busy()):
		# Several things to do here: they are set out round you, each a few paces off. Walk to one.
		if spot_choice.is_empty():
			show_case_here()
		prompt.text = ""
		enter_button.visible = false
		return
	if not here_actions.is_empty() and (not _busy()):
		prompt.text = _e() + str(here_actions[0][1])
		enter_button.text = str(here_actions[0][1])
		enter_button.visible = true
		if Input.is_action_just_pressed("interact"):
			show_case_here()
		return
	if near_door != null:
		var verb := "" if near_door.get("exit", false) else "Enter "
		if _is_open(near_door):
			prompt.text = _e() + verb + str(near_door["name"])
		else:
			prompt.text = str(near_door["name"]) + ("  ·  shut for the night" if _shut_for_night(near_door) else "  ·  shut")
		enter_button.text = verb + str(near_door["name"])
	elif near_person != null:
		prompt.text = _e() + _talk_to(near_person["info"])
		enter_button.text = "Talk"
	else:
		prompt.text = "Right-click to walk   ·   %s menu" % _k("leave")
	enter_button.visible = (near_door != null and _is_open(near_door)) or (near_door == null and near_person != null)
	if _busy():
		enter_button.visible = false
		prompt.text = ""
		return
	if pending != null and route.is_empty():
		# You clicked a door or a person: you've walked there, now do it.
		var what: Dictionary = pending
		pending = null
		if what["kind"] == "door" and not _lad_running() and _is_open(what["ref"]) and Vector2(to_cell(player.position) - Vector2i(what["ref"]["cell"][0], what["ref"]["cell"][1])).length() < 5.0:
			near_door = what["ref"]
			route.clear()
			save_where()
			enter_door.emit(str(near_door["id"]), str(near_door["name"]))
			return
		if what["kind"] == "case":
			# You clicked the case's own mark or one of its people: you are there, so get on with it.
			if not here_actions.is_empty():
				show_case_here()
			elif _case_place_here() != "":
				case_interact(_case_place_here())
			return
		if what["kind"] == "person" and (what["ref"]["node"] as Node2D).position.distance_to(player.position) < 90.0:
			_talk(what["ref"])
			return
	if Input.is_action_just_pressed("interact") and (near_door != null or near_person != null):
		_enter()


class LateStep extends Node:
	var step: Callable
	func _process(_delta: float) -> void:
		step.call()


func _sync_prompt() -> void:
	## One thing on screen says what the key does: the big button when there is one, the small line otherwise.
	if enter_button == null or prompt == null or not is_inside_tree():
		return
	if enter_button.visible and prompt.text != "":
		enter_button.text = "  " + prompt.text + "  "
		enter_button.reset_size()
	prompt.visible = not enter_button.visible


func _offer() -> Dictionary:
	## With no case in hand, the next one is offered out loud in Watch Square, not picked off a board.
	var g = _game()
	if g == null or g.active() != null or (bridge != null and bridge.in_progress()) or not g.has_recruit():
		return {}
	# Side quests (15 Dec) are not Colon's to give: whoever has the trouble waits on the street and calls you over.
	var side := _side_offer(g)
	if not side.is_empty():
		return side
	var avail: Array = g.available_cases().filter(func(x): return not x.get("side", false))
	if avail.is_empty():
		return {}
	var c: Dictionary = avail[0]
	var line := str(c.get("giverLine", ""))
	var cut := line.find(": ")
	var who := line.substr(0, cut) if cut > 0 else "Sergeant Colon"
	return {"case": c, "who": who, "text": line.substr(cut + 2) if cut > 0 else line, "place": "carrot" if who.contains("Carrot") else "colon"}


func _side_offer(g) -> Dictionary:
	## The nearest side quest whose starter is standing close by, in this district, if any.
	var here := to_cell(player.position)
	var best := {}
	var bd := 4.3
	for c in g.available_cases():
		if not c.get("side", false):
			continue
		var st: Dictionary = c["starter"]
		var cell = _side_cell(str(st["place"]))
		if cell == null:
			continue
		var d := Vector2(here - cell).length()
		if d < bd:
			bd = d
			var line := str(c.get("giverLine", ""))
			var cut := line.find(": ")
			var ask := str(st["speaker"]).split(",")[0]
			if ask.split(" ")[0] in ["The", "A", "An"]:
				ask = ask[0].to_lower() + ask.substr(1)
			best = {"case": c, "who": str(st["speaker"]), "ask": ask, "text": line.substr(cut + 2) if cut > 0 else line,
				"place": str(st["place"]), "side": true, "cell": cell}
	return best


func _side_starters() -> Array:
	## Side quests waiting in this district: [case, cell].
	var g = _game()
	var out: Array = []
	if g == null or g.active() != null or not g.has_recruit():
		return out
	for c in g.available_cases():
		if c.get("side", false):
			var cell = _side_cell(str(c["starter"]["place"]))
			if cell != null:
				out.append([c, cell])
	return out


var side_called := {}      # side quests whose starter has called out to you on this visit
var _side_cells := {}      # starter place -> its cell in this district (or null), worked out once


func _side_cell(place: String):
	## Where the starter stands: near their spot, but out in the open where you can see them, never behind a roof.
	if not _side_cells.has(place):
		var base = _case_cell_raw(place)
		var best = base
		if base != null and (_spot_covered(to_world(base)) or not _in_the_open(base)):
			var bd := 1e9
			for dy in range(-6, 7):
				for dx in range(-6, 7):
					var c: Vector2i = base + Vector2i(dx, dy)
					if not walkable.has(c) or _spot_covered(to_world(c)) or _spot_covered(to_world(c + Vector2i(-1, -1))):
						continue
					var d := Vector2(dx, dy).length() + (0.0 if _in_the_open(c) else 3.0)
					if d < bd and _same_piece(base, c):
						bd = d
						best = c
		_side_cells[place] = best
	return _side_cells[place]


func take_offer() -> void:
	var off := _offer()
	if off.is_empty():
		return
	var g = _game()
	var c: Dictionary = off["case"]
	var fig = witness_figs.get("__side:" + str(c["id"]) if off.get("side", false) else "__giver")
	if fig != null and not is_instance_valid(fig):
		fig = null
	var a = get_tree().root.get_node_or_null("Audio")
	talk(off["who"], str(off["text"]), fig if fig != null else partner_node(), func():
		if g.accept(c):
			if a != null:
				a.play("clue", 0.8)
			_gain("New case: " + str(c["title"]), Color("ffd36b"), 0.0))


func partner_node():
	return partner if is_instance_valid(partner) else null


func _enter() -> void:
	var off0 := _offer()
	if not off0.is_empty():
		var oc0 = off0.get("cell", _case_cell(off0["place"]))
		if oc0 != null and Vector2(to_cell(player.position) - oc0).length() <= 2.6:
			take_offer()
			return
	var cp := _case_place_here()
	if cp != "":
		case_interact(cp)
		return
	if bridge != null and not bridge.actions_at(to_cell(player.position)).filter(func(a): return a[0] != "alarm").is_empty():
		show_case_here()
		return
	if near_door == null and near_person != null:
		_talk(near_person)
		return
	if near_door != null:
		if not _is_open(near_door):
			return
		route.clear()
		save_where()
		enter_door.emit(str(near_door["id"]), str(near_door["name"]))


func _unhandled_input(event: InputEvent) -> void:
	# Left-click uses things (doors, people, the case); right-click walks. Clicking bare paving
	# with the left button does nothing, so a near miss never sends you off down the street.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if talking() or _busy():
			return
		pending = null
		walk_to(_mouse())
		beyond = null
		var far2 = Districts.spot_anywhere(to_cell(_mouse()), 3)
		if far2 != null and not _same_piece(_near_walkable(to_cell(player.position)), far2):
			beyond = _mouse()
		mouse_walking = true
		hold_timer = 0.25
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if talking():
			_next_talk()
			return
		if _busy():
			return
		if hover.is_empty():
			return
		var goal := to_cell(_mouse())
		pending = null
		if not hover.is_empty():
			# Click a door or a person: walk over and go in, or talk.
			pending = hover.duplicate()
			if hover["kind"] == "door":
				goal = Vector2i(hover["ref"]["cell"][0], hover["ref"]["cell"][1])
			elif hover["kind"] == "case":
				goal = _near_walkable(to_cell(hover["pos"]))
				pending["at"] = Time.get_ticks_msec()
			else:
				goal = to_cell((hover["ref"]["node"] as Node2D).position)
				hover["ref"]["talking"] = 8.0   # they wait for you
				hover["ref"]["route"] = []
		walk_to(to_world(goal) if not hover.is_empty() else _mouse())
		beyond = null
		if hover.is_empty():
			var far = Districts.spot_anywhere(to_cell(_mouse()), 3)
			if far != null and not _same_piece(_near_walkable(to_cell(player.position)), far):
				beyond = _mouse()
		mouse_walking = hover.is_empty()
		hold_timer = 0.25


# ---------------------------------------------------------------- mouse: point at doors and people

var door_open := Callable()   # set by main: can this door be gone through?


func _is_open(d: Dictionary) -> bool:
	if _shut_for_night(d):
		return false
	return d.get("exit", false) or not door_open.is_valid() or door_open.call(str(d["id"]))


func _shut_for_night(d: Dictionary) -> bool:
	## Shops and workshops lock up between ten at night and six in the morning.
	## The Watch, taverns, lodgings and the guilds keep their own hours.
	var h := fmod(_clock() / 60.0, 24.0)
	if h >= 6.0 and h < 22.0:
		return false
	if _case_inside(str(d.get("id", ""))):
		return false      # Watch business: they open up for a copper (Mark's play test, 13 Dec: the Market Hall)
	var n := str(d["name"]).to_lower()
	for keep in ["watch", "drum", "tavern", "inn", "lodging", "guild", "outpost", "curry", "temple", "tenement", "dwelling", " house"]:
		if n.contains(keep):
			return false
	return true


func _case_inside(door_id: String) -> bool:
	## Is there a lead for your case behind this door right now?
	var g = _game()
	if g == null or g.active() == null or door_id == "":
		return false
	var places: Dictionary = g.cases_data.get("places", {})
	for lead in g.open_leads(g.active_case(), g.active()):
		var p = places.get(str(lead.get("place", "")))
		if p is Dictionary and str(p.get("door", "")) == door_id:
			return true
	return false


var hover := {}          # {"kind": "door"/"person", "ref": the door or person}
var pending = null       # what you clicked, acted on when you get there
var hover_ring: Node2D
var hover_label: Label
var hovered_sprite: CanvasItem = null
var save_timer := 0.0
var fake_mouse = null    # tests point the mouse here (world px)


func _mouse() -> Vector2:
	return fake_mouse if fake_mouse != null else get_global_mouse_position()


func _ring(radius: float, colour: Color) -> Node2D:
	## A ring on the ground: the painted chalk ring, or a soft shadow when it is dark.
	var ring := Sprite2D.new()
	if colour.r < 0.2 and colour.g < 0.2:
		var g := GradientTexture2D.new()
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(1.0, 0.5)
		var gr := Gradient.new()
		gr.set_color(0, Color(0, 0, 0, colour.a * 1.6))
		gr.set_color(1, Color(0, 0, 0, 0))
		g.gradient = gr
		g.width = 64
		g.height = 64
		ring.texture = g
		ring.scale = Vector2(radius / 26.0, radius / 52.0)
		return ring
	ring.texture = load("res://scripts/ui.gd").ground_ring()
	ring.scale = Vector2(radius / 58.0, radius / 58.0)
	ring.modulate = Color(colour.r, colour.g, colour.b, minf(1.0, colour.a * 2.6))
	return ring


var door_marks: Array = []


func _show_near_door_marks() -> void:
	## A door's ring shows only when you are close enough for it to mean "you can go in here".
	for m in door_marks:
		if is_instance_valid(m):
			(m as Node2D).visible = (m as Node2D).position.distance_squared_to(player.position) < 200.0 * 200.0


func _door_gap(d: Dictionary) -> float:
	var at: Array = d.get("door", d["cell"])
	return Vector2(float(d["cell"][0]) - float(at[0]), float(d["cell"][1]) - float(at[1])).length()


func _add_door_marks() -> void:
	## A faint ring on the cobbles at every door you can use, and a brighter one for pointing.
	for d in doors:
		_add_door_mark(d)
	hover_ring = _ring(28.0, Color(1.0, 0.9, 0.55, 0.42))
	hover_ring.z_index = -39
	hover_ring.visible = false
	add_child(hover_ring)


func _add_door_mark(d: Dictionary) -> void:
	if not _is_open(d):
		return
	var mark := _ring(26.0, Color(1.0, 0.86, 0.5, 0.2) if not d.get("exit", false) else Color(0.6, 0.9, 1.0, 0.25))
	mark.position = to_world(Vector2i(d["cell"][0], d["cell"][1]))
	mark.z_index = -40
	mark.visible = false
	mark.set_meta("door_id", str(d.get("id", "")))
	add_child(mark)
	door_marks.append(mark)


func _update_hover() -> void:
	if hover_label == null:
		return
	var was := hover
	hover = {}
	var blocked := _busy() or get_viewport().gui_get_hovered_control() != null
	if not blocked:
		var m := _mouse()
		var best := 40.0
		# The people of the case in hand, and the spot the case points at, come before anything else:
		# pointing at the clerk means the clerk, not the door behind him.
		for id in case_figs:
			if str(id).begins_with("prop-") or not is_instance_valid(case_figs[id]):
				continue
			var at: Vector2 = (case_figs[id] as Node2D).position
			if (at + Vector2(0, -30)).distance_to(m) < 46.0:
				hover = {"kind": "case", "pos": at}
		for place in witness_figs:
			if hover.is_empty() and is_instance_valid(witness_figs[place]) and ((witness_figs[place] as Node2D).position + Vector2(0, -30)).distance_to(m) < 46.0:
				hover = {"kind": "case", "pos": (witness_figs[place] as Node2D).position}
		if hover.is_empty() and marker != null and marker.visible and minf(marker.position.distance_to(m), (marker.position + Vector2(0, -70)).distance_to(m)) < 52.0:
			hover = {"kind": "case", "pos": marker.position}
		for p in people:
			if not hover.is_empty():
				break
			var d: float = ((p["node"] as Node2D).position + Vector2(0, -26)).distance_to(m)
			if d < best:
				best = d
				hover = {"kind": "person", "ref": p}
		if hover.is_empty():
			best = 64.0
			for d in doors:
				var at := to_world(Vector2i(d["cell"][0], d["cell"][1]))
				var dist: float = minf(at.distance_to(m), (at + Vector2(0, -40)).distance_to(m))
				if dist < best:
					best = dist
					hover = {"kind": "door", "ref": d}
	if hovered_sprite != null and is_instance_valid(hovered_sprite):
		hovered_sprite.modulate = Color.WHITE
	hovered_sprite = null
	hover_ring.visible = false
	if hover.is_empty():
		hover_label.visible = false
		if not was.is_empty():
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		return
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	var text := ""
	if hover["kind"] == "door":
		var d: Dictionary = hover["ref"]
		hover_ring.position = to_world(Vector2i(d["cell"][0], d["cell"][1]))
		hover_ring.visible = _is_open(d)
		text = str(d["name"]) if d.get("exit", false) else ("Enter " + str(d["name"]) if _is_open(d) else str(d["name"]) + " (shut)")
	elif hover["kind"] == "case":
		text = task_label.text.trim_prefix("Next: ") if task_label != null else "The case"
	else:
		hovered_sprite = hover["ref"]["sprite"]
		hovered_sprite.modulate = Color(1.35, 1.3, 1.1)
		text = _talk_to(hover["ref"]["info"])
	hover_label.text = text
	hover_label.visible = true
	hover_label.position = get_viewport().get_mouse_position() + Vector2(22, 18)


func save_where() -> void:
	## Remember where you're standing, so Continue puts you back here.
	save_timer = 0.0
	var g = _game()
	if g == null:
		return
	var c := to_cell(player.position)
	g.state["where"] = {"area": area, "cell": [c.x, c.y]}
	g.save_game()


# ---------------------------------------------------------------- notebook and map

var info_open := false
const PAPER_PRICE := 1
var paper_sheet: Control
var _extras := {}
var book: Control
var imp_button: TextureButton
var imp_note: PanelContainer
var imp_text: Label
var imp_left := 0.0
var imp_mood_shown := ""


func _info_keys() -> bool:
	## N opens the notebook, M the map; either key, the menu key or the talk key shuts them.
	if compare_box != null and is_instance_valid(compare_box):
		if compare_box.has_meta("close") and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("leave")):
			(compare_box.get_meta("close") as Callable).call()
		return true      # the comparison (or a picture) takes its own keys
	var busy := _busy()
	if book != null and is_instance_valid(book):
		if not book.typing() and (Input.is_action_just_pressed("notebook") or Input.is_action_just_pressed("map")):
			book.close()
			return true
		return false
	if info_open and busy:
		if Input.is_action_just_pressed("leave") or Input.is_action_just_pressed("notebook") or Input.is_action_just_pressed("map"):
			_close_info()
			return true
		return false
	if busy:
		return false
	if Input.is_action_just_pressed("notebook"):
		show_notebook()
		return true
	if Input.is_action_just_pressed("map"):
		show_map()
		return true
	return false


func _close_info() -> void:
	info_open = false
	if book != null and is_instance_valid(book):
		book.close()
	if panel != null:
		panel.visible = false


func show_notebook(start := "Cases") -> void:
	## The leather Watch Notebook from the browser game.
	if book != null and is_instance_valid(book):
		return
	if panel != null:
		panel.visible = false
	info_open = true
	# Its own layer above the street's buttons: opened inside the HUD it sat under the Map and Menu row,
	# which caught clicks meant for the Close strap (Mark's play test, 10 Dec).
	var top := CanvasLayer.new()
	top.layer = 6
	add_child(top)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(holder)
	book = load("res://scripts/notebook.gd").open(holder, _game(), bridge, start)
	book.tree_exited.connect(top.queue_free)
	book.closed.connect(func():
		book = null
		info_open = false)


func _busy() -> bool:
	## A panel or the notebook is up: the streets wait.
	return (panel != null and panel.visible) or (book != null and is_instance_valid(book)) or paper_sheet != null or talking() \
		or (compare_box != null and is_instance_valid(compare_box))


func show_organiser() -> void:
	## The Dis-organiser: tap for the time and what you are meant to be doing.
	if imp_note.visible:
		imp_note.visible = false
		_tick_imp(0.0)
		return
	var lead := "No case in hand. The duty desk in the Watch House has the list."
	if task_label != null and task_label.get_parent().visible and task_label.text != "":
		lead = task_label.text
	var more := "What you have found so far is in the Notebook."
	var hour := int(_clock()) / 60
	if hour < 6 or hour >= 22:
		more += " Most shops are shut until six."
	var gq = _game()
	if gq != null and gq.active() != null and gq.active().has("minutes"):
		var spent := float(gq.active()["minutes"])
		if spent <= gq.PROMPT_MINUTES:
			more += " Case open %d hours: file within %d more for prompt work." % [int(spent / 60.0), int(ceil((gq.PROMPT_MINUTES - spent) / 60.0))]
		elif spent >= gq.COLD_MINUTES:
			more += " This case has gone cold. File it anyway."
		else:
			more += " Case open %d hours. It goes cold at %d." % [int(spent / 60.0), int(gq.COLD_MINUTES / 60.0)]
	imp_text.text = "%s\n\n%s\n%s" % [_clock_words(), lead, more]
	imp_note.visible = true
	imp_left = 9.0
	_tick_imp(0.0)


func _clock_words() -> String:
	var minute := int(_clock())
	var hour := minute / 60
	return "%d:%02d %s" % [(hour % 12) if hour % 12 != 0 else 12, minute % 60, "am" if hour < 12 else "pm"]


func _imp_mood() -> String:
	## As in the browser game: worn out in the small hours.
	var hour := int(_clock()) / 60
	if hour >= 3 and hour < 6:
		return "exhausted"
	if hour < 3:
		return "tired"
	return "alert"


func show_duty() -> void:
	_panel_clear("Duty")
	info_open = true
	var g = _game()
	_panel_text("%s  ·  %d merit  ·  %d coins" % [g.rank_name(), g.merit(), g.coins()], 20, Color("5a4426"))
	if task_label != null and task_label.get_parent().visible and task_label.text != "":
		_panel_text(task_label.text, 22, Color("3a2a16"))
	else:
		_panel_text("No case in hand. The duty desk in the Watch House has the list.", 22, Color("3a2a16"))
	_panel_button("Directions to a place…", show_directory)
	_panel_button("Open the notebook", func():
		_close_info()
		show_notebook())
	_panel_button("Save and go to the menu", func():
		save_where()
		leave_city.emit())
	_panel_button("Close", _close_info)


func _target_area() -> String:
	## The district the case in hand wants you in next ("" if none).
	if bridge != null and bridge.in_progress():
		return "watch-square"
	var g = _game()
	if g == null or g.active_case() == null:
		return ""
	var leads: Array = g.open_leads(g.active_case(), g.active())
	for lead in leads:
		if _case_cell(lead["place"]) != null:
			return area
	if leads.is_empty():
		return ""
	var p = g.cases_data["places"].get(leads[0]["place"])
	if leads[0]["place"] in ["desk", "colon", "carrot"]:
		return "watch-square"
	return Districts.area_of(Vector2i(p["at"][0], p["at"][1])) if p != null else ""


# ---------------------------------------------------------------- one city: walking on into the next district

var beyond = null          # a far spot you clicked, past the edge of this district
var cross_cool := 0.6
var last_dir := Vector2.ZERO


func _try_cross(delta: float, moved: Vector2) -> void:
	## At the edge of this district's ground, if the street carries on in another,
	## hand over to it at the same square.
	cross_cool -= delta
	if cross_cool > 0.0 or _busy() or runner != null or not incident_figs.is_empty() or lost_child != null:
		return
	if moved.length() > 0.01:
		last_dir = moved.normalized()
	var here := to_cell(player.position)
	if not OS.has_feature("web"):
		return      # on a PC there are no edges: see _stream
	# Clicked somewhere past the edge and walked as far as this district goes?
	if beyond != null and route.is_empty():
		var goal: Vector2 = beyond
		beyond = null
		var far = Districts.spot_anywhere(to_cell(goal), 3)
		if far != null and not _same_piece(_near_walkable(here), far):
			var way: Array = Districts.path(_near_walkable(here), far)
			for i in way.size():
				if not _same_piece(_near_walkable(here), way[i]):
					if i > 0 and Vector2(way[i - 1] - here).length() > 6.0:
						return   # couldn't get to the edge from here
					var to := Districts.best_for(way[i], area, way.slice(i + 1, i + 12))
					if to != "":
						cross_cool = 1.0
						save_where()
						cross.emit(to, way[i], goal)
					return
		return
	# Following the trail to where it leaves this district?
	if _edge_next != null and Engine.get_process_frames() - _edge_frame < 30 and Vector2(here - _edge_cell).length() <= 2.0:
		var to2 := Districts.best_for(_edge_next, area, _way.slice(_way.find(_edge_next) + 1, _way.find(_edge_next) + 12))
		if to2 != "":
			cross_cool = 1.0
			save_where()
			cross.emit(to2, _edge_next, null)
			return
	# Walking with the keys into the edge.
	if not route.is_empty():
		return
	if _keys_dir() == Vector2.ZERO:
		return
	for reach in [40.0, 70.0]:
		var probe := to_cell(player.position + _keys_dir().normalized() * reach)
		if walkable.has(probe):
			return
		for c in [probe, probe + Vector2i(1, 0), probe + Vector2i(0, 1), probe + Vector2i(-1, 0), probe + Vector2i(0, -1)]:
			if Districts.anywhere(c) and not walkable.has(c) and not Districts.path(_near_walkable(here), c).is_empty():
				var to := Districts.best_for(c, area)
				if to != "" and Districts.path(_near_walkable(here), c).size() < 12:
					cross_cool = 1.0
					save_where()
					cross.emit(to, c, null)
					return


# ---------------------------------------------------------------- finding your way

static var dest := {}    # where you've asked to be guided: {"area", "cell", "name"}
var trail: Node2D
var trail_over: Node2D
var trail_pts: PackedVector2Array = PackedVector2Array()
var trail_timer := 0.0
var mini_tex: ImageTexture
var mini_origin := Vector2.ZERO
var mini_scale := 1.0
var minimap: Control
const MINI_SIZE := Vector2(300, 200)


func _near_walkable(c: Vector2i, reach := 5) -> Vector2i:
	if walkable.has(c):
		return c
	var best := c
	var bd := INF
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			if walkable.has(c + Vector2i(dx, dy)) and dx * dx + dy * dy < bd:
				bd = dx * dx + dy * dy
				best = c + Vector2i(dx, dy)
	return best


func _dest_assignment() -> bool:
	## Guide to the place you picked: straight there, or along the streets towards it.
	var target: Vector2i = dest["cell"]
	if Vector2(to_cell(player.position) - target).length() <= 3.0:
		dest = {}
		return false
	var label := "Going to: " + str(dest["name"])
	if not walkable.has(target):
		label += "  ·  " + Districts.name_of(Districts.area_of(target))
	task_label.get_parent().visible = true
	task_label.text = label
	_point_marker(_towards(target))
	return true


var _edge_cell := Vector2i.ZERO   # where the guided way leaves this district…
var _edge_next = null             # …and the first square past it
var _edge_frame := -10
var _way: Array = []          # the city-wide way to the far place being guided to
var _way_to := Vector2i(-9999, -9999)
var _way_from := Vector2i(-9999, -9999)


var _piece := {}     # cell -> number of the joined-up piece of this district it belongs to


func _label_pieces() -> void:
	var n := 0
	for start in walkable:
		if _piece.has(start):
			continue
		n += 1
		_piece[start] = n
		var queue: Array = [start]
		var i := 0
		while i < queue.size():
			var c: Vector2i = queue[i]
			i += 1
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if walkable.has(c + d) and not _piece.has(c + d):
					_piece[c + d] = n
					queue.append(c + d)


func _same_piece(a: Vector2i, b: Vector2i) -> bool:
	return _piece.has(a) and _piece.get(a) == _piece.get(b)


func _towards(target: Vector2i) -> Vector2i:
	## Where to point for a place: the place itself if you can walk to it inside
	## this district, or the last square of this district on the way there (walk
	## on and the next district takes over).
	var here := _near_walkable(to_cell(player.position))
	_edge_next = null
	var near = target if walkable.has(target) else (null if Districts.anywhere(target) else Districts._nearest(walkable, target, 6))
	if near != null and _same_piece(here, near):
		return near
	var far = Districts.spot_anywhere(target, 8)
	if far == null:
		return here
	if far != _way_to or Vector2(here - _way_from).length() > 8.0 or _way.is_empty():
		_way = Districts.path(here, far)
		_way_to = far
		_way_from = here
	var last := here
	for c in _way:
		if not _same_piece(here, c):
			_edge_next = c
			break
		last = c
	_edge_cell = last
	_edge_frame = Engine.get_process_frames()
	return last


var _trail_dot: Texture2D = load("res://scripts/ui.gd").ground_ring()
var _trail_dash: Texture2D = load("res://assets/ui/trail-marks.png")


func _add_trail() -> void:
	## Gold dots along the cobbles from you to wherever the marker is.
	trail = Node2D.new()
	trail.z_index = -37
	add_child(trail)
	trail.draw.connect(_draw_trail.bind(trail))
	# The same dashes again, faint, over the rooftops: where a street runs behind a building the way
	# is still shown, so the dashes never seem to stop at a wall.
	trail_over = Node2D.new()
	trail_over.z_index = 190
	trail_over.modulate = Color(1, 1, 1, 0.34)
	add_child(trail_over)
	trail_over.draw.connect(_draw_trail.bind(trail_over))
	_build_minimap_texture()


func _draw_trail(on: Node2D) -> void:
	# A red dashed line along the way, as on an old adventure map (art-review/ui-v2/trail-marks.png,
	# six 64 px frames of one dash lying along +x). One dash per square, turned to lie along the route;
	# at a corner the dash is left out, so the line bends through a gap and not across it.
	var now := Time.get_ticks_msec() / 1000.0
	for i in range(1, trail_pts.size() - 1):
		var before: Vector2 = trail_pts[i] - trail_pts[i - 1]
		var after: Vector2 = trail_pts[i + 1] - trail_pts[i]
		if before.normalized().dot(after.normalized()) < 0.9:
			continue
		var frame := int(fposmod(now * 6.0 - float(i) * 0.5, 6.0))
		on.draw_set_transform(trail_pts[i], after.angle(), Vector2(0.5, 0.5))
		on.draw_texture_rect_region(_trail_dash, Rect2(-32, -32, 64, 64), Rect2(frame * 64, 0, 64, 64), Color(1, 1, 1, 1.0 if i > 2 else 0.5))
	on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _update_trail(delta: float) -> void:
	if trail == null:
		return
	if not trail_pts.is_empty():
		trail.queue_redraw()        # the ripple moves every frame
		trail_over.queue_redraw()
	trail_timer -= delta
	if trail_timer > 0.0:
		return
	trail_timer = 0.35
	var pts := PackedVector2Array()
	if incident_stage == "far" and incident_answered:
		# The whistle has gone: the dashes lead to the trouble until you get there or it passes.
		for p in pathfind(to_cell(player.position), _near_walkable(incident_spot)):
			pts.append(p)
	elif marker != null and marker.visible:
		var path: Array = pathfind(to_cell(player.position), _near_walkable(to_cell(marker.position)))
		for p in path:
			pts.append(p)
	trail_pts = pts
	trail.queue_redraw()
	trail_over.queue_redraw()
	if minimap != null:
		minimap.queue_redraw()


func _build_minimap_texture() -> void:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for c in walkable:
		var w := to_world(c)
		lo = Vector2(minf(lo.x, w.x), minf(lo.y, w.y))
		hi = Vector2(maxf(hi.x, w.x), maxf(hi.y, w.y))
	lo -= Vector2(40, 30)
	hi += Vector2(40, 30)
	mini_scale = minf(MINI_SIZE.x / (hi.x - lo.x), MINI_SIZE.y / (hi.y - lo.y))
	mini_origin = lo
	# Drawn at three times the size so the big map (M) is sharp too.
	var k := mini_scale * 3.0
	var img := Image.create(int(ceil((hi.x - lo.x) * k)), int(ceil((hi.y - lo.y) * k)), false, Image.FORMAT_RGBA8)
	var street := Color(0.52, 0.44, 0.31, 1.0)
	var block := Vector2i(int(ceil(36.0 * k)) + 1, int(ceil(20.0 * k)) + 1)
	for c in walkable:
		var at := (to_world(c) - lo) * k
		img.fill_rect(Rect2i(Vector2i(at) - block / 2, block), street)
	mini_tex = ImageTexture.create_from_image(img)


func _map_draw(on: Control, size: Vector2, names: bool) -> void:
	## The district's streets with doors, ways out, the trail, your goal and you.
	var k: float = minf(size.x / mini_tex.get_width(), size.y / mini_tex.get_height())
	var drawn := Vector2(mini_tex.get_size()) * k
	var off := (size - drawn) / 2.0
	on.draw_texture_rect(mini_tex, Rect2(off, drawn), false)
	var at := func(world: Vector2) -> Vector2: return off + (world - mini_origin) * mini_scale * 3.0 * k
	var MapArt = load("res://scripts/ui.gd")
	var painted: bool = MapArt.has_map_art()
	var font: Font = MapArt.serif()
	if painted and names:
		on.draw_texture_rect(MapArt.map_piece("compass"), Rect2(Vector2(size.x - 150, 14), Vector2(132, 132)), false, Color(1, 1, 1, 0.9))
	for i in range(0, trail_pts.size(), 2):
		on.draw_circle(at.call(trail_pts[i]), 2.0 if not names else 3.0, Color(1.0, 0.75, 0.2))
	for d in doors:
		if not _is_open(d):
			continue
		var p: Vector2 = at.call(to_world(Vector2i(d["cell"][0], d["cell"][1])))
		var is_exit: bool = d.get("exit", false)
		if painted and names:
			on.draw_texture_rect(MapArt.map_piece("door"), Rect2(p - Vector2(11, 11), Vector2(22, 22)), false)
		else:
			on.draw_circle(p, 5.0 if names else 3.5, Color("1d1408"))
			on.draw_circle(p, 3.6 if names else 2.4, Color("7fd0ff") if is_exit else Color("ffcf5a"))
		if names:
			var text: String = str(d["name"]).replace("Walk back to ", "To ").replace("Walk to ", "To ")
			on.draw_string_outline(font, p + Vector2(8, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 5, Color(0, 0, 0, 0.85))
			on.draw_string(font, p + Vector2(8, 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("bfe6ff") if is_exit else Color("fff0c8"))
	if marker != null and marker.visible:
		var m: Vector2 = at.call(marker.position)
		if painted and names:
			var ms := 30.0
			on.draw_texture_rect(MapArt.map_piece("case"), Rect2(m - Vector2(ms, ms) / 2.0, Vector2(ms, ms)), false)
		else:
			on.draw_arc(m, 7.0 if names else 5.5, 0, TAU, 20, Color("ff5a3c"), 2.5)
	if painted and names and incident_stage != "":
		var tr: Vector2 = at.call(to_world(incident_spot))
		var ts := 28.0 if names else 16.0
		on.draw_texture_rect(MapArt.map_piece("trouble"), Rect2(tr - Vector2(ts, ts) / 2.0, Vector2(ts, ts)), false)
	var me: Vector2 = at.call(player.position)
	if painted and names:
		var ys := 30.0
		on.draw_texture_rect(MapArt.map_piece("you"), Rect2(me - Vector2(ys, ys) / 2.0, Vector2(ys, ys)), false)
	else:
		on.draw_circle(me, 6.0 if names else 4.5, Color("1d1408"))
		on.draw_circle(me, 4.2 if names else 3.0, Color.WHITE)


func _map_click(on_size: Vector2, at: Vector2) -> void:
	## Click the map: walk there.
	var k: float = minf(on_size.x / mini_tex.get_width(), on_size.y / mini_tex.get_height())
	var off := (on_size - Vector2(mini_tex.get_size()) * k) / 2.0
	var world := (at - off) / (mini_scale * 3.0 * k) + mini_origin
	pending = null
	walk_to(world)


func _add_minimap(root: Control) -> void:
	var frame := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.05, 0.03, 0.82)
	sb.border_color = Color("6b5230")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(6)
	frame.add_theme_stylebox_override("panel", sb)
	frame.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	frame.offset_left = 20
	frame.offset_top = -MINI_SIZE.y - 36
	frame.offset_right = 20 + MINI_SIZE.x + 12
	frame.offset_bottom = -24
	frame.tooltip_text = "Click to walk there. %s opens the big map." % _k("map")
	root.add_child(frame)
	minimap = Control.new()
	minimap.custom_minimum_size = MINI_SIZE
	minimap.mouse_filter = Control.MOUSE_FILTER_PASS
	minimap.draw.connect(func(): _map_draw(minimap, minimap.size, false))
	minimap.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and (not _busy()):
			_map_click(minimap.size, e.position))
	frame.add_child(minimap)
	var rim := Panel.new()
	rim.add_theme_stylebox_override("panel", load("res://scripts/ui.gd").frame_style())
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	rim.offset_left = frame.offset_left - 10
	rim.offset_top = frame.offset_top - 10
	rim.offset_right = frame.offset_right + 10
	rim.offset_bottom = frame.offset_bottom + 10
	root.add_child(rim)


# ---------------------------------------------------------------- the atlas
#
# The painted sheets carry only the ground, the houses and the bridges. Every NAME on the map is
# lettered here from the game's own lists (streets.json, the doors, landmarks.json), so a new
# street, shop or building is on the map the moment it is in the game. data/atlas-edits.json
# renames, hides, enlarges, nudges or adds a name by hand.

const ATLAS_ORIGIN := Vector2(-10500, -500)      # the world spot at the atlas's top-left corner
const ATLAS_K := 4.0 / 15.0                       # atlas pixels to a world pixel
const ATLAS_SIZE := Vector2(4800, 2560)
const ATLAS_VIEW := Vector2(1080, 600)
const ATLAS_NEAR := 1.6                           # the closest zoom
static var _atlas_tex := {}
static var atlas_zoom := 0.8
static var _atlas_edits = null
static var _atlas_letters: Array = []            # the names, laid out once
static var _atlas_spots: Array = []              # the places they belong to
static var _atlas_lettered := false
var atlas_sheet: Control
var atlas_view := {}


func _atlas_pic(file: String) -> Texture2D:
	if not _atlas_tex.has(file):
		var path := "res://assets/ui/atlas/" + file
		_atlas_tex[file] = load(path) if ResourceLoader.exists(path) else null
	return _atlas_tex[file]


static func _atlas_json(path: String) -> Dictionary:
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			return parsed
	return {}


func _atlas_places() -> Array:
	## Every named place for the map, from the game's own lists: each door once, then the named
	## buildings that have no door. {key, name, pos, door, area, cell, big}
	if _atlas_edits == null:
		_atlas_edits = _atlas_json("res://data/atlas-edits.json")
	var rename: Dictionary = _atlas_edits.get("rename", {})
	var hide: Array = _atlas_edits.get("hide", [])
	var big: Array = _atlas_edits.get("big", [])
	var out: Array = []
	var seen := {}
	var sizes := {}
	var doorless: Array = []
	for l in _atlas_json("res://data/landmarks.json").get("landmarks", []):
		if l.has("door"):
			sizes[str(l["door"])] = int(l.get("size", 4))
		else:
			doorless.append(l)
	for a in Districts.all():
		for d in Districts.doors_of(a):
			var id := str(d["id"])
			if d.get("exit", false) or seen.has(id) or hide.has(id):
				continue
			seen[id] = true
			var c := Vector2i(d["cell"][0], d["cell"][1])
			out.append({"key": id, "name": str(rename.get(id, d["name"])), "pos": to_world(c), "door": d, "area": a, "cell": c,
				"big": big.has(id) or int(sizes.get(id, 0)) >= 6})
	for l in doorless:
		var key := str(l["name"])
		if not hide.has(key):
			out.append({"key": key, "name": str(rename.get(key, l["label"])), "pos": Vector2(l["pos"][0], l["pos"][1]), "door": null,
				"big": big.has(key) or int(l.get("size", 4)) >= 6})
	for x in _atlas_edits.get("extra", []):
		out.append({"key": str(x["name"]), "name": str(x["name"]), "pos": Vector2(x["world"][0], x["world"][1]), "door": null, "big": bool(x.get("big", false))})
	return out


static func _atlas_wrap(text: String, longest: int) -> Array:
	## A long name goes on two lines, split at the space nearest its middle.
	if text.length() <= longest or not text.contains(" "):
		return [text]
	var best := -1
	for i in text.length():
		if text[i] == " " and (best < 0 or absi(i - text.length() / 2) < absi(best - text.length() / 2)):
			best = i
	return [text.substr(0, best), text.substr(best + 1)]


static func _atlas_box(lines: Array, font: Font, size: int) -> Vector2:
	var wide := 0.0
	for line in lines:
		wide = maxf(wide, font.get_string_size(str(line), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
	return Vector2(wide + 14.0, lines.size() * font.get_height(size) * 0.9 + 6.0)


static func _atlas_free(box: Rect2, taken: Array, dots: Array, own: int) -> bool:
	## Is this spot on the paper clear of the names already lettered and of other places' door marks?
	if box.position.x < 4.0 or box.position.y < 4.0 or box.end.x > ATLAS_SIZE.x - 4.0 or box.end.y > ATLAS_SIZE.y - 4.0:
		return false
	var wide := box.grow(3.0)
	for other in taken:
		if wide.intersects(other):
			return false
	for i in dots.size():
		if i != own and wide.has_point(dots[i]):
			return false
	return true


func _atlas_lettering() -> Array:
	## The map's names, laid out once so that no two overlap: street names for the middle zoom,
	## place names for the close one. Each is {tier, lines, size, box, font, spot, lead}, in atlas pixels.
	if _atlas_lettered:
		return _atlas_letters
	_atlas_lettered = true
	var UI = load("res://scripts/ui.gd")
	_atlas_spots = _atlas_places()
	var rename: Dictionary = _atlas_edits.get("rename", {})
	var hide: Array = _atlas_edits.get("hide", [])
	var nudge: Dictionary = _atlas_edits.get("nudge", {})
	# Streets: the name sits on the street's own line, as near its middle as there is room.
	var italic: Font = UI.serif_italic()
	var taken: Array = []
	for s in _atlas_json("res://data/streets.json").get("streets", []):
		var key := str(s["name"])
		if hide.has(key) or (s["line"] as Array).is_empty():
			continue
		var pts: Array = []
		var whole := 0.0
		for c in s["line"]:
			var at := (to_world(Vector2i(c[0], c[1])) - ATLAS_ORIGIN) * ATLAS_K
			if not pts.is_empty():
				whole += (at - (pts[-1] as Vector2)).length()
			pts.append(at)
		var lines := _atlas_wrap(str(rename.get(key, key)), 18)
		var done := false
		for hand in [30, 25, 21]:      # a smaller hand before a street goes unnamed
			if done:
				break
			var size := _atlas_box(lines, italic, hand)
			for part in [0.5, 0.36, 0.64, 0.22, 0.78, 0.08, 0.92, 0.29, 0.71, 0.15, 0.85]:
				var want: float = whole * float(part)
				var at: Vector2 = pts[0]
				for i in range(1, pts.size()):
					var step: float = ((pts[i] as Vector2) - (pts[i - 1] as Vector2)).length()
					if want <= step or i == pts.size() - 1:
						at = (pts[i - 1] as Vector2).lerp(pts[i], clampf(want / maxf(step, 0.001), 0.0, 1.0))
						break
					want -= step
				if nudge.has(key):
					at += Vector2(nudge[key][0], nudge[key][1])
				var box := Rect2(at - size / 2.0, size)
				if nudge.has(key) or _atlas_free(box, taken, [], -1):
					taken.append(box)
					_atlas_letters.append({"tier": 0, "lines": lines, "size": hand, "box": box, "font": italic, "spot": null, "lead": null})
					done = true
					break
	# Places: the name sits beside the door mark, wherever there is room; the big houses go first.
	var plain: Font = UI.serif()
	var dots: Array = []
	for p in _atlas_spots:
		dots.append(((p["pos"] as Vector2) - ATLAS_ORIGIN) * ATLAS_K)
	var order: Array = range(_atlas_spots.size())
	order.sort_custom(func(a: int, b: int) -> bool:
		var pa: Dictionary = _atlas_spots[a]
		var pb: Dictionary = _atlas_spots[b]
		if nudge.has(pa["key"]) != nudge.has(pb["key"]):
			return nudge.has(pa["key"])
		if bool(pa["big"]) != bool(pb["big"]):
			return bool(pa["big"])
		var da: Vector2 = dots[a]
		var db: Vector2 = dots[b]
		return da.y < db.y if da.y != db.y else da.x < db.x)
	taken = []
	for i in order:
		var p: Dictionary = _atlas_spots[i]
		var lines := _atlas_wrap(str(p["name"]), 16)
		var fitted := false
		for fs in ([28, 23, 19] if p["big"] else [22, 18, 16]):      # a smaller hand before a place goes unnamed
			if fitted:
				break
			var size := _atlas_box(lines, plain, fs)
			var w := size.x / 2.0
			var h := size.y / 2.0
			var tries: Array = [Vector2(0, -h - 9), Vector2(0, h + 9), Vector2(w + 10, 0), Vector2(-w - 10, 0),
				Vector2(w + 4, -h - 7), Vector2(-w - 4, -h - 7), Vector2(w + 4, h + 7), Vector2(-w - 4, h + 7),
				Vector2(0, -h - 30), Vector2(0, h + 30), Vector2(w + 18, -h - 26), Vector2(-w - 18, -h - 26),
				Vector2(w + 18, h + 26), Vector2(-w - 18, h + 26), Vector2(0, -h - 52), Vector2(0, h + 52)]
			if nudge.has(p["key"]):
				tries = [Vector2(nudge[p["key"]][0], nudge[p["key"]][1])]
			for k in tries.size():
				var box := Rect2((dots[i] as Vector2) + (tries[k] as Vector2) - size / 2.0, size)
				if nudge.has(p["key"]) or _atlas_free(box, taken, dots, i):
					taken.append(box)
					# A name set well away from its door is tied to it with a fine line.
					var letter := {"tier": 1, "lines": lines, "size": fs, "box": box, "font": plain, "spot": p, "lead": dots[i] if k >= 8 else null}
					p["letter"] = letter
					_atlas_letters.append(letter)
					fitted = true
					break
	return _atlas_letters


func _show_atlas() -> void:
	## One printed map of the whole city. Far out it names the districts, closer the streets, closest the places.
	_panel_clear("Ankh-Morpork")
	info_open = true
	var UI = load("res://scripts/ui.gd")
	var font: Font = UI.serif()
	var sheet := Control.new()
	atlas_sheet = sheet
	sheet.custom_minimum_size = ATLAS_VIEW
	sheet.clip_contents = true
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sheet.mouse_default_cursor_shape = Control.CURSOR_DRAG
	var k_min := minf(ATLAS_VIEW.x / ATLAS_SIZE.x, ATLAS_VIEW.y / ATLAS_SIZE.y)
	var v := {"k": clampf(atlas_zoom, k_min, ATLAS_NEAR), "c": (player.position - ATLAS_ORIGIN) * ATLAS_K, "held": false, "moved": 0.0, "mouse": Vector2(-999, -999)}
	atlas_view = v
	var letters := _atlas_lettering()
	var spots := _atlas_spots
	var pins := _atlas_pic("pins.png")
	var ink := Color("3a2a16")
	var settle := func():
		# Never show past the edge of the paper.
		var half: Vector2 = sheet.size / 2.0 / float(v["k"])
		var c: Vector2 = v["c"]
		c.x = ATLAS_SIZE.x / 2.0 if half.x * 2.0 >= ATLAS_SIZE.x else clampf(c.x, half.x, ATLAS_SIZE.x - half.x)
		c.y = ATLAS_SIZE.y / 2.0 if half.y * 2.0 >= ATLAS_SIZE.y else clampf(c.y, half.y, ATLAS_SIZE.y - half.y)
		v["c"] = c
	var on_paper := func(world: Vector2) -> Vector2:
		return sheet.size / 2.0 + ((world - ATLAS_ORIGIN) * ATLAS_K - (v["c"] as Vector2)) * float(v["k"])
	var in_world := func(at: Vector2) -> Vector2:
		return ((at - sheet.size / 2.0) / float(v["k"]) + (v["c"] as Vector2)) / ATLAS_K + ATLAS_ORIGIN
	var spot_under := func(at: Vector2):
		## The place whose door mark or name is under the pointer (only while the places are showing).
		if float(v["k"]) < 1.0:
			return null
		var best = null
		var near := 18.0
		var top: Vector2 = sheet.size / 2.0 - (v["c"] as Vector2) * float(v["k"])
		for p in spots:
			var gap: float = ((on_paper.call(p["pos"]) as Vector2) - at).length()
			if gap < near:
				near = gap
				best = p
		if best == null:
			for p in spots:
				if p.has("letter"):
					var box: Rect2 = p["letter"]["box"]
					if Rect2(top + box.position * float(v["k"]), box.size * float(v["k"])).has_point(at):
						return p
		return best
	sheet.draw.connect(func():
		settle.call()
		var k: float = v["k"]
		var top: Vector2 = sheet.size / 2.0 - (v["c"] as Vector2) * k
		var seen := Rect2(Vector2.ZERO, sheet.size)
		sheet.draw_rect(seen, Color("e9d9b0"))
		# One set of names at a time: districts, then streets, then places.
		var streets_in := smoothstep(0.42, 0.52, k)
		var places_in := smoothstep(1.0, 1.12, k)
		if k < 0.52:
			var far := _atlas_pic("city.webp")
			if far != null:
				sheet.draw_texture_rect(far, Rect2(top, ATLAS_SIZE * k), false)
		else:
			for cx in 3:
				for cy in 2:
					var r := Rect2(top + Vector2(1600 * cx, 1280 * cy) * k, Vector2(1600, 1280) * k)
					if r.intersects(seen):
						var pic := _atlas_pic("detail-%d-%d.webp" % [cx, cy])
						if pic != null:
							sheet.draw_texture_rect(pic, r, false)
		if streets_in < 0.99:
			var names := _atlas_pic("city-labels.webp")
			if names != null:
				sheet.draw_texture_rect(names, Rect2(top, ATLAS_SIZE * k), false, Color(1, 1, 1, 1.0 - streets_in))
		var marks := _atlas_pic("marks.png")
		# One of the eight painted marks (art-review/atlas-v1/atlas-marks.png), centred on a spot.
		var mark := func(which: int, at: Vector2, size: float) -> void:
			if marks != null:
				sheet.draw_texture_rect_region(marks, Rect2(at - Vector2(size, size) / 2.0, Vector2(size, size)), Rect2(which * 64, 0, 64, 64))
		for i in range(0, trail_pts.size(), 2):
			mark.call(3, on_paper.call(trail_pts[i]), 44.0)
		var under = spot_under.call(v["mouse"])
		# The door marks: gold where you can go in now, grey where it is shut.
		if places_in > 0.5:
			for p in spots:
				if p["door"] == null:
					continue
				var at: Vector2 = on_paper.call(p["pos"])
				if seen.has_point(at):
					mark.call(0 if _is_open(p["door"]) else 1, at, 44.0)
		# The names.
		for n in letters:
			var a: float = places_in if int(n["tier"]) == 1 else streets_in * (1.0 - places_in)
			if a <= 0.02:
				continue
			var box: Rect2 = n["box"]
			var r := Rect2(top + box.position * k, box.size * k)
			if not r.intersects(seen):
				continue
			if n["lead"] != null:
				sheet.draw_line(top + (n["lead"] as Vector2) * k, r.get_center(), Color(ink, 0.55 * a), 1.2, true)
			sheet.draw_rect(r, Color(0.96, 0.91, 0.77, 0.86 * a))
			if under != null and n["spot"] == under:
				sheet.draw_rect(r, Color(ink, a), false, 2.0)
			var f: Font = n["font"]
			var fs := maxi(8, int(round(float(n["size"]) * k)))
			var step := f.get_height(fs) * 0.9
			var y := r.position.y + 3.0 * k + f.get_ascent(fs) * 0.95
			for line in n["lines"]:
				sheet.draw_string(f, Vector2(r.position.x, y), str(line), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs, Color(ink, a))
				y += step
		if marker != null and marker.visible:
			var m: Vector2 = on_paper.call(marker.position)
			mark.call(4, m, 56.0)
		if incident_stage != "":
			var tr: Vector2 = on_paper.call(to_world(incident_spot))
			mark.call(5, tr, 56.0)
		if not dest.is_empty() and pins != null:
			# The pin stands with its tip on the place you asked for.
			var g: Vector2 = on_paper.call(to_world(dest["cell"]))
			sheet.draw_texture_rect_region(pins, Rect2(g - Vector2(32, 57) * 0.7, Vector2(64, 64) * 0.7), Rect2(0, 0, 64, 64))
		var me: Vector2 = on_paper.call(player.position)
		mark.call(2, me, 60.0)
		if under != null and not under.has("letter"):
			# A place with no room for its name on the paper: the name shows while you point at it.
			var at: Vector2 = (on_paper.call(under["pos"]) as Vector2) + Vector2(10, -8)
			var wide: float = font.get_string_size(str(under["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			sheet.draw_rect(Rect2(at + Vector2(-5, -18), Vector2(wide + 10, 25)), Color(0.96, 0.9, 0.74, 0.95))
			sheet.draw_string(font, at, str(under["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink))
	var zoom_by := func(times: float, about: Vector2):
		var before: Vector2 = (about - sheet.size / 2.0) / float(v["k"]) + (v["c"] as Vector2)
		v["k"] = clampf(float(v["k"]) * times, k_min, ATLAS_NEAR)
		v["c"] = before - (about - sheet.size / 2.0) / float(v["k"])
		atlas_zoom = v["k"]
		sheet.queue_redraw()
	sheet.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton:
			if e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom_by.call(1.15, e.position)
			elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom_by.call(1.0 / 1.15, e.position)
			elif e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
				v["held"] = true
				v["moved"] = 0.0
			elif e.button_index == MOUSE_BUTTON_LEFT and v["held"]:
				v["held"] = false
				if float(v["moved"]) < 8.0:
					# A plain click: an open door takes you there by the streets; anywhere else you just walk to.
					var p = spot_under.call(e.position)
					if p != null and p["door"] != null and _is_open(p["door"]):
						dest = {"area": p["area"], "cell": p["cell"], "name": p["name"]}
					else:
						pending = null
						walk_to(p["pos"] if p != null else in_world.call(e.position))
					_close_info()
		elif e is InputEventMouseMotion:
			v["mouse"] = e.position
			if v["held"]:
				v["moved"] = float(v["moved"]) + e.relative.length()
				v["c"] = (v["c"] as Vector2) - e.relative / float(v["k"])
			sheet.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if (not v["held"] and spot_under.call(e.position) != null) else Control.CURSOR_DRAG
			sheet.queue_redraw())
	panel_box.add_child(sheet)
	_panel_text("Wheel to zoom: districts, then street names, then places. Drag to move the map. Click a name or a gold door to be led there, or anywhere else to walk to it.", 19, Color("5a4426"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_box.add_child(row)
	var mid := func(times: float): zoom_by.call(times, sheet.size / 2.0)
	for b in [["Closer", mid.bind(1.4), 130], ["Further", mid.bind(1.0 / 1.4), 130], ["Directions to a place…", show_directory, 250], ["Go to a district", show_map.bind(true), 210], ["Close  [%s]" % _k("map"), _close_info, 170]]:
		var btn: Button = UI.leather_button(b[0], b[1], 22)
		btn.custom_minimum_size = Vector2(b[2], 54)
		row.add_child(btn)


func show_map(whole_city := false) -> void:
	if whole_city:
		_show_city_map()
		return
	if ResourceLoader.exists("res://assets/ui/atlas/city.webp"):
		_show_atlas()
		return
	_panel_clear(_place_name())
	info_open = true
	var sheet := Control.new()
	sheet.custom_minimum_size = Vector2(900, 560)
	var back: StyleBox = StyleBoxFlat.new()
	(back as StyleBoxFlat).bg_color = Color(0.1, 0.075, 0.05)
	(back as StyleBoxFlat).set_corner_radius_all(6)
	if load("res://scripts/ui.gd").has_map_art():
		back = load("res://scripts/ui.gd").map_paper_style()
	sheet.draw.connect(func():
		sheet.draw_style_box(back, Rect2(Vector2.ZERO, sheet.size))
		_map_draw(sheet, sheet.size, true))
	sheet.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_map_click(sheet.size, e.position)
			_close_info())
	panel_box.add_child(sheet)
	_panel_text("Gold dots are doors you can use. Click anywhere on the map to walk there. The streets carry on past the edge: just keep walking.", 19, Color("5a4426"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_box.add_child(row)
	var UI = load("res://scripts/ui.gd")
	for b in [["Directions to a place…", show_directory], ["Whole city", show_map.bind(true)], ["Close  [%s]" % _k("map"), _close_info]]:
		var btn: Button = UI.leather_button(b[0], b[1], 22)
		btn.custom_minimum_size = Vector2(250, 54)
		row.add_child(btn)


func show_directory() -> void:
	## Pick anywhere in the city you can go into and be led there.
	_panel_clear("Where to?")
	info_open = true
	var UI = load("res://scripts/ui.gd")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(900, 600)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel_box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	var order: Array = [area]
	for a in Districts.all():
		if a != area and Districts.SHORT.has(a):
			order.append(a)
	for a in Districts.all():
		if not order.has(a):
			order.append(a)
	var named := {}
	var beyond: HFlowContainer = null
	for a in order:
		var fresh: Array = []
		for d in Districts.doors_of(a):
			var id := str(d["id"])
			if named.has(id) or named.has(d["name"]) or not (not door_open.is_valid() or door_open.call(id)):
				continue
			named[id] = true
			named[d["name"]] = true
			fresh.append(d)
		if fresh.is_empty():
			continue
		var flow: HFlowContainer = beyond
		if Districts.SHORT.has(a) or beyond == null:
			var head := Label.new()
			head.text = (Districts.short_of(a) + ("  (you are here)" if a == area else "")) if Districts.SHORT.has(a) else "Further out"
			head.add_theme_font_override("font", UI.serif_bold())
			head.add_theme_font_size_override("font_size", 24)
			head.add_theme_color_override("font_color", Color("3a2a16"))
			list.add_child(head)
			flow = HFlowContainer.new()
			flow.add_theme_constant_override("h_separation", 8)
			flow.add_theme_constant_override("v_separation", 8)
			list.add_child(flow)
			if not Districts.SHORT.has(a):
				beyond = flow
		for d in fresh:
			var c := Vector2i(d["cell"][0], d["cell"][1])
			var pick := func():
				dest = {"area": a, "cell": c, "name": str(d["name"])}
				_close_info()
			var btn: Button = UI.leather_button(str(d["name"]), pick, 19)
			btn.custom_minimum_size = Vector2(0, 44)
			flow.add_child(btn)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_box.add_child(row)
	if not dest.is_empty():
		var stop_guiding := func():
			dest = {}
			_close_info()
		row.add_child(UI.leather_button("Stop guiding me", stop_guiding, 22))
	row.add_child(UI.leather_button("Back to the map", show_map.bind(false), 22))


func _show_city_map() -> void:
	_panel_clear("Ankh-Morpork, as far as you've walked it")
	info_open = true
	var UI = load("res://scripts/ui.gd")
	var font: Font = UI.serif()
	var bold: Font = UI.serif_bold()
	var target := _target_area()
	var sheet := Control.new()
	sheet.custom_minimum_size = Vector2(820, 520)
	# Lay the districts out as they sit in the city (the same slanted view as the streets).
	var pts := {}
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for n in Districts.all():
		var w := to_world(Districts.centre(n))
		pts[n] = w
		lo = Vector2(minf(lo.x, w.x), minf(lo.y, w.y))
		hi = Vector2(maxf(hi.x, w.x), maxf(hi.y, w.y))
	for n in pts:
		pts[n] = Vector2(90, 60) + (pts[n] - lo) / (hi - lo) * Vector2(640, 380)
	var here := area
	sheet.draw.connect(func():
		for a in Districts.all():
			for b in Districts.links(a):
				if a < b:
					sheet.draw_dashed_line(pts[a], pts[b], Color("6b5230"), 4.0, 12.0)
		for n in pts:
			var at: Vector2 = pts[n]
			var big: float = 15.0 if Districts.SHORT.has(n) else 9.0
			sheet.draw_circle(at, big + 4.0, Color("3a2a16"))
			sheet.draw_circle(at, big, Color("e9b44c") if n == here else Color("d8c392"))
			if n == target:
				sheet.draw_arc(at, 28.0, 0, TAU, 40, Color("a8321e"), 4.0)
			var label: String = Districts.SHORT.get(n, "")
			sheet.draw_string(bold if n == here else font, at + Vector2(-150, 44), label, HORIZONTAL_ALIGNMENT_CENTER, 300, 20, Color("3a2a16"))
			if n == here:
				sheet.draw_string(font, at + Vector2(-150, 64), "you are here", HORIZONTAL_ALIGNMENT_CENTER, 300, 18, Color("7a3b12"))
			elif n == target:
				sheet.draw_string(font, at + Vector2(-150, 64), "your case", HORIZONTAL_ALIGNMENT_CENTER, 300, 18, Color("a8321e")))
	panel_box.add_child(sheet)
	_panel_text("The city is one piece: keep walking and the streets carry on. You can also go straight to any named district you have already walked through.", 19, Color("5a4426"))
	# Districts you've walked to before can be reached at once.
	var g = _game()
	var visited: Array = g.state.get("visited", []) if g != null else []
	var UI2 = load("res://scripts/ui.gd")
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	panel_box.add_child(row)
	for n in Districts.all():
		if n == area or not visited.has(n) or not Districts.SHORT.has(n):
			continue
		var go := func():
			_close_info()
			save_where()
			if g != null:
				g.state["clock"] = fmod(_clock() + 20.0, 1440.0)
			travel.emit(n)
		row.add_child(UI2.leather_button("Go to " + Districts.short_of(n), go, 20))
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_box.add_child(row2)
	row2.add_child(UI2.leather_button("This district", show_map.bind(false), 22))
	row2.add_child(UI2.leather_button("Close  [%s]" % _k("map"), _close_info, 22))


# ---------------------------------------------------------------- the Bridge case in the streets

func _update_assignment() -> void:
	if not dest.is_empty() and _dest_assignment():
		return
	var st: String = bridge.next_stop() if bridge != null else ""
	if (bridge == null or not bridge.in_progress()) and _case_assignment():
		return
	var off := _offer()
	if off.get("side", false):
		off = {}       # somebody close by with a side quest: no plate, no arrow, they are right there
	if not off.is_empty():
		# Nothing in hand: an officer in the square has something for you.
		var oc = _case_cell(off["place"])
		var g0 = _game()
		var p0 = g0.cases_data["places"].get(off["place"])
		var far0 = oc if oc != null else (Districts.spot_anywhere(Vector2i(p0["at"][0], p0["at"][1])) if p0 != null else null)
		if far0 != null:
			task_label.get_parent().visible = true
			task_label.text = "%s has a job for you — Watch Square" % off["who"]
			_point_marker(_towards(far0))
			return
	if bridge == null or not bridge.in_progress():
		marker.visible = false
		arrow.visible = false
		task_label.get_parent().visible = false
		return
	var p: Dictionary = bridge.page()
	var first: String = p["actions"][0][1] if not p["actions"].is_empty() else ""
	task_label.get_parent().visible = true
	if st == "":
		task_label.text = "Next: " + first
		marker.visible = false
		arrow.visible = false
		return
	var cell: Vector2i = bridge.STOPS[st]
	cell = _towards(cell)
	if runner != null and st == "alley":
		task_label.text = "Next: after the lad in the flat cap!" if not runner_route.is_empty() else "Next: collar the lad in the flat cap"
		cell = _near_walkable(to_cell(runner.position))    # the mark and the red dashes follow him, wherever he ends up
	else:
		var label: String = first
		var at_hand: Array = bridge.actions_at(to_cell(player.position), 4.2).filter(func(a): return a[0] not in ["alarm", "stand-down"])
		var here_too: Array = p["actions"].filter(func(a): return a[0] != "stand-down" and (bridge.stop_of(a[0]) == st or (st == "watch" and bridge.stop_of(a[0]) == "*")))
		if at_hand.size() >= 2:
			label = "Decide what to do"      # standing where there is a real choice: the plate does not pick one
			var st2: String = bridge.stop_of(at_hand[0][0])
			if bridge.STOP_NAMES.has(st2):
				label += " — " + str(bridge.STOP_NAMES[st2])
		elif here_too.size() >= 2 and here_too.all(func(a): return a[0] in ["clear", "observe", "reopen", "collector", "order", "arrest", "repay"]):
			label = "Decide what to do"      # a real choice: the plate does not pick one for you
		else:
			for a in here_too:
				label = a[1]
				break
		var where: String = bridge.STOP_NAMES[st]
		task_label.text = "Next: " + label if (label.to_lower().contains(where.to_lower()) or label.contains(" — ")) else "Next: %s — %s" % [label, where]
	marker.visible = true
	marker.position = to_world(cell)
	(marker.get_child(0) as Node2D).position.y = -86 + sin(Time.get_ticks_msec() / 250.0) * 6
	# An arrow at the edge of the screen when the place is out of sight.
	var view := get_viewport_rect().size
	var screen_pos := get_viewport().get_canvas_transform() * marker.position
	var on_screen := Rect2(Vector2(60, 90), view - Vector2(120, 180)).has_point(screen_pos)
	arrow.visible = not on_screen
	if not on_screen:
		var centre := view / 2.0
		var dir := (screen_pos - centre).normalized()
		var edge := centre + dir * minf((view.x / 2.0 - 70) / maxf(0.001, absf(dir.x)), (view.y / 2.0 - 90) / maxf(0.001, absf(dir.y)))
		arrow.position = edge
		arrow.rotation = dir.angle()


# ---------------------------------------------------------------- day and night

var lantern_glow: Sprite2D
var shade: CanvasModulate
var glow_layer: CanvasLayer
var clock_shown := -1
const MINUTES_PER_SECOND := 1.0   # a whole day in 24 minutes of walking


func _clock() -> float:
	var g = _game()
	return float(g.state.get("clock", 480.0)) if g != null else 480.0


func night_amount() -> float:
	## 0 by day, 1 at night, easing through dusk (18-21) and dawn (5-7).
	var h := fmod(_clock() / 60.0, 24.0)
	if h >= 7.0 and h < 18.0:
		return 0.0
	if h >= 18.0 and h < 21.0:
		return smoothstep(18.0, 21.0, h)
	if h >= 5.0 and h < 7.0:
		return 1.0 - smoothstep(5.0, 7.0, h)
	return 1.0


static var fancy_light := true    # real lamp light at night (off: the old flat tint)
## Extras on top of the lamp light. bloom/fog/rain/depth run 0..1.
static var fx := {"shadows": false, "bloom": 0.3, "fog": 0.0, "rain": 0.0, "depth": 0.0, "ambient": Color(0.2, 0.24, 0.42)}
static var auto_weather := true   # each night picks its own: clear, moonlit, dark or foggy
static var night_kind := ""
const NIGHTS := {
	"clear": {"fog": 0.0, "ambient": Color(0.2, 0.24, 0.42)},
	"moonlit": {"fog": 0.0, "ambient": Color(0.32, 0.4, 0.6)},
	"dark": {"fog": 0.0, "ambient": Color(0.11, 0.13, 0.25)},
	"fog": {"fog": 0.6, "ambient": Color(0.2, 0.24, 0.42)},
}


func _pick_night() -> void:
	if not auto_weather:
		return
	if night_amount() < 0.02:
		night_kind = ""
		return
	if night_kind != "":
		return
	var roll := randf()
	night_kind = "clear" if roll < 0.4 else ("moonlit" if roll < 0.6 else ("dark" if roll < 0.75 else "fog"))
	for k in NIGHTS[night_kind]:
		fx[k] = NIGHTS[night_kind][k]

var casts: Array = []    # {node, sprite, holder, cast, blob}


func _cast_for(node: Node2D, spr: AnimatedSprite2D) -> void:
	## A shadow thrown along the ground, away from the nearest lamp.
	var holder := Node2D.new()
	holder.show_behind_parent = true
	holder.visible = false
	var cast := AnimatedSprite2D.new()
	cast.sprite_frames = spr.sprite_frames
	cast.centered = spr.centered
	cast.offset = spr.offset
	cast.scale = spr.scale
	cast.modulate = Color(0, 0, 0, 0.4)
	holder.add_child(cast)
	node.add_child(holder)
	node.move_child(holder, 0)
	var blob = null
	for c in node.get_children():
		if c is Polygon2D:
			blob = c
	casts.append({"node": node, "sprite": spr, "holder": holder, "cast": cast, "blob": blob})


func _tick_casts() -> void:
	if casts.is_empty() and fx["shadows"] and player != null:
		_cast_for(player, player_sprite)
		if partner != null:
			_cast_for(partner, partner_sprite)
		for p in people:
			_cast_for(p["node"], p["sprite"])
	var on: bool = fancy_light and fx["shadows"] and night_amount() > 0.3
	var lamps: Array = data.get("lights", [])
	for c in casts:
		if not is_instance_valid(c["node"]):
			continue
		var holder: Node2D = c["holder"]
		var show := false
		if on and (c["node"] as Node2D).visible:
			var here: Vector2 = (c["node"] as Node2D).position
			var best := 380.0
			var from := Vector2.ZERO
			for l in lamps:
				var lp := Vector2(l[0], l[1] + 58)
				var d := Vector2(here.x - lp.x, (here.y - lp.y) * 1.75).length()
				if d < best:
					best = d
					from = lp
			if best < 380.0 and best > 14.0:
				show = true
				var dir := (here - from)
				dir.y *= 0.6
				dir = dir.normalized()
				var stretch := 0.55 + 0.9 * (best / 380.0)
				holder.transform = Transform2D(Vector2(1, 0), -dir * stretch, Vector2.ZERO)
				var spr: AnimatedSprite2D = c["sprite"]
				var cast: AnimatedSprite2D = c["cast"]
				cast.animation = spr.animation
				cast.frame = spr.frame
				cast.flip_h = spr.flip_h
				cast.modulate.a = 0.5 * (1.0 - best / 380.0) + 0.08
		holder.visible = show
		if c["blob"] != null:
			(c["blob"] as CanvasItem).visible = not show
var light_rect: ColorRect
var light_time := 0.0


func _add_fancy_light() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 1
	add_child(layer)
	light_rect = ColorRect.new()
	light_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	light_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/street_light.gdshader")
	light_rect.material = m
	layer.add_child(light_rect)


func _tick_fancy_light(delta: float) -> void:
	## Hands the lamps in view to the shader, each with a slow flicker of its own.
	if light_rect == null:
		return
	_pick_night()
	var n := night_amount()
	light_rect.visible = fancy_light and n > 0.02
	if not light_rect.visible:
		return
	light_time += delta
	var m: ShaderMaterial = light_rect.material
	var to_screen := get_viewport().get_canvas_transform()
	var view := get_viewport().get_visible_rect().size
	var zoom := to_screen.get_scale().x
	var at := PackedVector2Array()
	var power := PackedVector2Array()
	var reach := 330.0 * zoom
	var i := 0
	for p in data.get("lights", []):
		i += 1
		var lit_at = lamp_light_at(i - 1)
		if lit_at == null:
			continue      # the ground it lights is behind a building: no light on that roof
		var sp: Vector2 = to_screen * (lit_at as Vector2)
		if sp.x < -reach or sp.y < -reach or sp.x > view.x + reach or sp.y > view.y + reach:
			continue
		var flick := 1.0 + 0.05 * sin(light_time * (5.0 + (i % 5)) + i * 1.7) + 0.03 * sin(light_time * 13.0 + i)
		at.append(sp)
		power.append(Vector2(reach, 0.95 * flick))
		if at.size() >= 46:
			break
	if _has("lantern") and player != null:
		at.append(to_screen * (player.position + Vector2(0, -20)))
		power.append(Vector2(300.0 * zoom, 0.8 + 0.04 * sin(light_time * 9.0)))
	while at.size() < 48:
		at.append(Vector2.ZERO)
		power.append(Vector2(1, 0))
	m.set_shader_parameter("night", n)
	m.set_shader_parameter("cam", to_screen.affine_inverse() * Vector2.ZERO)
	m.set_shader_parameter("zoom", zoom)
	m.set_shader_parameter("clock", light_time)
	m.set_shader_parameter("bloom", float(fx["bloom"]))
	m.set_shader_parameter("fog", float(fx["fog"]))
	m.set_shader_parameter("rain", float(fx["rain"]))
	m.set_shader_parameter("depth", float(fx["depth"]))
	var amb: Color = fx["ambient"]
	m.set_shader_parameter("ambient", Vector3(amb.r, amb.g, amb.b))
	_tick_casts()
	m.set_shader_parameter("view", view)
	m.set_shader_parameter("count", mini(48, data.get("lights", []).size() + 1))
	m.set_shader_parameter("at", at)
	m.set_shader_parameter("power", power)


func _add_lights() -> void:
	shade = CanvasModulate.new()
	add_child(shade)
	_add_fancy_light()
	glow_layer = CanvasLayer.new()
	glow_layer.layer = 1
	glow_layer.follow_viewport_enabled = true
	add_child(glow_layer)
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.85, 0.55, 0.6))
	grad.set_color(1, Color(1.0, 0.6, 0.25, 0.0))
	grad.add_point(0.12, Color(1.0, 0.78, 0.45, 0.3))
	grad.add_point(0.5, Color(1.0, 0.7, 0.35, 0.08))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lamp_tex = tex
	_lamp_add = add
	for p in data.get("lights", []):
		_add_lamp(p)
	lantern_glow = Sprite2D.new()
	lantern_glow.texture = tex
	lantern_glow.material = add
	lantern_glow.scale = Vector2(1.7, 0.95)
	lantern_glow.visible = false
	glow_layer.add_child(lantern_glow)
	_apply_light()
	if night_amount() > 0.6:
		var a = get_tree().root.get_node_or_null("Audio")
		if a != null:
			a.scene("night")


var _lamp_tex: Texture2D
var _lamp_add: CanvasItemMaterial


func _add_lamp(p) -> void:
	var pool := Sprite2D.new()   # the pool of light on the cobbles
	pool.texture = _lamp_tex
	pool.material = _lamp_add
	pool.position = Vector2(p[0], p[1] + 64)
	pool.scale = Vector2(0.95, 0.48)
	pool.set_meta("pool", true)
	glow_layer.add_child(pool)
	var lamp := Sprite2D.new()   # the lantern itself
	lamp.texture = _lamp_tex
	lamp.material = _lamp_add
	lamp.position = Vector2(p[0], p[1])
	lamp.scale = Vector2(0.22, 0.22) if fancy_light else Vector2(0.16, 0.16)
	glow_layer.add_child(lamp)
	lamp_nodes.append([pool, lamp])
	if built:
		pool.modulate.a = night_amount()
		lamp.modulate.a = night_amount()
		pool.visible = not fancy_light


# ---------------------------------------------------------------- lamps behind buildings (#513)
## A lamp on the far side of a house: its bulb, its glow and its moths stayed on top of the roof in front
## of it, a light with nothing to make it. Now a lamp whose bulb is behind a building's paint is out of
## sight, unless that building has faded because you are walking behind it.

var lamp_nodes: Array = []        # [pool, bulb] for each lamp, in the order of data["lights"]
var _lamp_cover := {}             # lamp index -> the building in front of its bulb, or false
var _lamp_ground := {}            # lamp index -> the building in front of the ground it lights, or false
var _lamp_check := 0.0
const LAMP_FRONT := 30.0          # how far in front a building must stand (its own wall lamps are not behind it)


func lamp_hidden(i: int) -> bool:
	## Is the lantern itself out of sight behind a building in front of it?
	return _lamp_behind(i, _lamp_cover, 0.0)


func lamp_ground_hidden(i: int) -> bool:
	## Is the ground it lights out of sight? Then its light would only land on the roof in front.
	return _lamp_behind(i, _lamp_ground, 58.0)


var _lamp_light := {}             # lamp index -> where its light lands (Vector2), or false for nowhere you can see


func lamp_light_at(i: int):
	## Where this lamp's light falls: under it, or if that ground is behind a building, the nearest open
	## street close by (a lamp round the corner still lights the corner). Null if there is none.
	var lights: Array = data.get("lights", [])
	var under := Vector2(float(lights[i][0]), float(lights[i][1]) + 58.0)
	if not lamp_ground_hidden(i):
		return under
	if not _lamp_light.has(i):
		var best = false
		var bd := 95.0
		var c0 := to_cell(under)
		for dy in range(-4, 5):
			for dx in range(-4, 5):
				var c := c0 + Vector2i(dx, dy)
				if not walkable.has(c):
					continue
				var w := to_world(c)
				var d := w.distance_to(under)
				if d < bd and _lamp_occluder(w, w.y - LAMP_FRONT) is bool and _lamp_occluder(w + Vector2(0, -20), w.y - LAMP_FRONT) is bool:
					bd = d
					best = w
		_lamp_light[i] = best
	var at = _lamp_light[i]
	return null if at is bool else at


func _lamp_behind(i: int, cache: Dictionary, down: float) -> bool:
	var lights: Array = data.get("lights", [])
	if i < 0 or i >= lights.size():
		return false
	if not cache.has(i):
		var at := Vector2(float(lights[i][0]), float(lights[i][1]) + down)
		var foot := float(lights[i][1]) + 58.0
		if down == 0.0:
			cache[i] = _lamp_occluder(at, foot)
		else:
			# The pool of light: hidden only if most of it is under buildings, not one corner under a stall.
			var hit = false
			var n := 0
			for off in [Vector2.ZERO, Vector2(-48, 0), Vector2(48, 0), Vector2(0, -24), Vector2(0, 24)]:
				var h = _lamp_occluder(at + off, foot)
				if not h is bool:
					n += 1
					hit = h
			cache[i] = hit if n >= 4 else false
	var h = cache[i]
	if h is bool or not is_instance_valid(h[1]):
		return false
	# Unless you are behind that building yourself and it has opened a window round you: then you see it.
	var spr: Sprite2D = h[0]
	if peek != null and spr.material == peek and player != null:
		var at := Vector2(float(lights[i][0]), float(lights[i][1]) + down)
		if at.distance_to(player.position + Vector2(0, -HUMAN * 0.5)) < PEEK:
			return false
	return true


func _lamp_occluder(point: Vector2, lamp_foot: float):
	## The building whose paint is over this point and which stands well in front of the lamp, if any.
	for t in tall:
		var holder: Node2D = t[1]
		if not is_instance_valid(holder) or holder.position.y <= lamp_foot + LAMP_FRONT:
			continue
		var rect: Rect2 = t[2]
		if not rect.has_point(point) or rect.size.x < 110.0 or rect.size.y < 110.0:
			continue      # (a stall or a cart is not a building)
		var tex: Texture2D = t[3]
		var img: Image = _pixels.get(tex)
		if img == null:
			img = tex.get_image()
			if img == null:
				continue
			if img.is_compressed():
				img.decompress()
			_pixels[tex] = img
		var src: Rect2 = t[4]
		var px := src.position + (point - rect.position) / rect.size * src.size
		if px.x >= 0 and px.y >= 0 and px.x < img.get_width() and px.y < img.get_height() and img.get_pixel(int(px.x), int(px.y)).a > 0.5:
			return t
	return false


func _tick_lamp_cover(delta: float) -> void:
	_lamp_check -= delta
	if _lamp_check > 0.0:
		return
	_lamp_check = 0.25
	var n := night_amount()
	for i in lamp_nodes.size():
		var hide := lamp_hidden(i)
		var bulb: Sprite2D = lamp_nodes[i][1]
		if is_instance_valid(bulb):
			bulb.visible = not hide
		var pool: Sprite2D = lamp_nodes[i][0]
		if is_instance_valid(pool) and not fancy_light:
			pool.visible = not lamp_ground_hidden(i) and n > 0.02


func _apply_light() -> void:
	var n := night_amount()
	var dusk := Color(1.0, 0.8, 0.66)
	var night := Color(0.36, 0.4, 0.6)
	shade.color = Color.WHITE.lerp(dusk, minf(n * 2.0, 1.0)).lerp(night, maxf(n * 2.0 - 1.0, 0.0))
	if fancy_light:
		# The shader does the dark; keep only a warm cast at dusk here.
		shade.color = Color.WHITE.lerp(dusk, minf(n * 2.0, 1.0) * (1.0 - maxf(n * 2.0 - 1.0, 0.0)))
	shade.color = Color(shade.color.r * district_tint.r, shade.color.g * district_tint.g, shade.color.b * district_tint.b)
	var still: Array = []
	for g in window_glows:
		if is_instance_valid(g):
			(g as Sprite2D).modulate.a = n
			(g as Sprite2D).visible = n > 0.02
			still.append(g)
	window_glows = still
	glow_layer.visible = n > 0.02
	for c in glow_layer.get_children():
		(c as CanvasItem).modulate.a = n
		if c.has_meta("pool"):
			(c as CanvasItem).visible = not fancy_light
	if lantern_glow != null:
		lantern_glow.visible = _has("lantern") and n > 0.05 and not fancy_light


func _tick_imp(delta: float) -> void:
	if imp_button == null:
		return
	## The little box stays shut until you tap it; then the imp looks out.
	if imp_note.visible:
		imp_left -= delta
		if imp_left <= 0.0 or _busy():
			imp_note.visible = false
	var mood := _imp_mood() if imp_note.visible else "closed"
	if mood != imp_mood_shown:
		imp_mood_shown = mood
		var cell := AtlasTexture.new()
		cell.atlas = load("res://assets/ui/watch-disorganiser-pocket.webp")
		cell.region = Rect2(128 * ["closed", "alert", "tired", "exhausted"].find(mood), 0, 128, 128)
		imp_button.texture_normal = cell
	imp_button.tooltip_text = "Dis-organiser · %s" % _clock_words()


var _last_pos := Vector2.ZERO


func _tick_clock(delta: float) -> void:
	_tick_imp(delta)
	_tick_talk(delta)
	_case_witnesses(delta)
	if player != null:
		_stream(delta)
		_tick_job(delta, player.position.distance_to(_last_pos) > 0.5)
		_tick_incident()
		_tick_far_goal(delta)
		_tick_spot_choice(delta)
		_move_walkers(delta)
		_tick_landmarks()
		_tick_street(delta)
		_last_pos = player.position
	var gg = _game()
	if gg != null and gg.active() != null and not talking():
		# How long the case in hand has been open, in game minutes.
		gg.active()["minutes"] = float(gg.active().get("minutes", 0.0)) + delta * MINUTES_PER_SECOND
	_tick_fancy_light(delta)
	var g = _game()
	if g == null:
		return
	var before := night_amount()
	g.state["clock"] = fmod(_clock() + delta * MINUTES_PER_SECOND, 1440.0)
	var minute := int(_clock())
	if minute != clock_shown:
		clock_shown = minute
		if place_label != null:
			place_label.text = _place_name()
		_tick_imp(0.0)
		_apply_light()
		var after := night_amount()
		var a = get_tree().root.get_node_or_null("Audio")
		if a != null and before <= 0.6 and after > 0.6:
			a.scene("night")
		elif a != null and before >= 0.4 and after < 0.4:
			a.scene("patrol")


# ---------------------------------------------------------------- city cases on the map

func _game():
	return get_tree().root.get_node_or_null("Game")


func _case_cell(place: String) -> Variant:
	## Where a case place is in this district (null if elsewhere).
	if place.begins_with("sq-"):
		return _side_cell(place)      # a side quest's street spot: somewhere in the open
	return _case_cell_raw(place)


func _case_cell_raw(place: String) -> Variant:
	var g = _game()
	var p = g.cases_data["places"].get(place)
	if p == null:
		return null
	return Districts._nearest(walkable, Vector2i(p["at"][0], p["at"][1]), 6)


func _case_leads_at(place: String) -> Array:
	var g = _game()
	var c = g.active_case()
	if c == null:
		return []
	return g.open_leads(c, g.active()).filter(func(l): return l["place"] == place)


func _case_place_here() -> String:
	var g = _game()
	if g == null or g.active_case() == null:
		return ""
	var here := to_cell(player.position)
	for lead in g.open_leads(g.active_case(), g.active()):
		# Desk leads are done at the Watch House door: the sergeant brings the book out.
		var cell = _case_cell(lead["place"])
		if cell != null and Vector2(here - cell).length() <= 4.2 and not g.cases_data["places"].get(lead["place"], {}).has("door"):
			return lead["place"]      # (a lead inside a building is taken up indoors, not on the step)
	return ""


func _case_assignment() -> bool:
	## Show the next lead of the case in hand: a marker here, or the way to it.
	var g = _game()
	if g == null or g.active_case() == null:
		return false
	var c: Dictionary = g.active_case()
	var leads: Array = g.open_leads(c, g.active())
	if leads.is_empty():
		return false
	var here := to_cell(player.position)
	var best = null
	var best_lead: Dictionary = leads[0]
	var bd := 1e9
	for lead in leads:
		var cell = _case_cell(lead["place"])
		if cell != null and Vector2(here - cell).length() < bd:
			bd = Vector2(here - cell).length()
			best = cell
			best_lead = lead
	var where: String = g.place_name(best_lead["place"])
	if g.cases_data["places"].get(best_lead["place"], {}).has("door"):
		where += " (go inside)"
	task_label.get_parent().visible = true
	if best == null:
		# The lead is in another part of the city: point along the streets towards it.
		var p = g.cases_data["places"].get(best_lead["place"])
		var far = Districts.spot_anywhere(Vector2i(p["at"][0], p["at"][1])) if p != null else null
		if far == null:
			task_label.text = "Next: %s — %s" % [best_lead["label"], where]
			marker.visible = false
			arrow.visible = false
			return true
		best = _towards(far)
		task_label.text = "Next: %s — %s, in %s" % [best_lead["label"], where, Districts.name_of(Districts.area_of(far))]
	else:
		task_label.text = "Next: %s — %s" % [best_lead["label"], where]
		best = _towards(best)
	_point_marker(best)
	# When the one to speak to is standing there, the mark hangs over them, not over a square nearby.
	var waiting = _witness_node(best_lead["place"])
	if waiting != null and marker.visible and (waiting as Node2D).position.distance_to(marker.position) < 160.0:
		marker.position = (waiting as Node2D).position
	return true


func _point_marker(cell: Vector2i) -> void:
	marker.visible = true
	marker.position = to_world(cell)
	(marker.get_child(0) as Node2D).position.y = -86 + sin(Time.get_ticks_msec() / 250.0) * 6
	var view := get_viewport_rect().size
	var screen_pos := get_viewport().get_canvas_transform() * marker.position
	var on_screen := Rect2(Vector2(60, 90), view - Vector2(120, 180)).has_point(screen_pos)
	arrow.visible = not on_screen
	if not on_screen:
		var centre := view / 2.0
		var dir := (screen_pos - centre).normalized()
		arrow.position = centre + dir * minf((view.x / 2.0 - 70) / maxf(0.001, absf(dir.x)), (view.y / 2.0 - 90) / maxf(0.001, absf(dir.y)))
		arrow.rotation = dir.angle()


func case_interact(place: String) -> void:
	## E at a case spot: do the next thing here. No list to pick from.
	var leads := _case_leads_at(place)
	if leads.is_empty():
		return
	if leads[0].has("file"):
		_open_file(place)
	else:
		_begin_scene(leads[0]["scene"], place)


func show_case_lead(place: String) -> void:
	var g = _game()
	var name: String = g.place_name(place)
	_panel_clear(name.substr(0, 1).to_upper() + name.substr(1))
	var leads := _case_leads_at(place)
	if leads.is_empty():
		_panel_text("Nothing more for you here just now.", 22, Color("3a2a16"))
	for lead in leads:
		if lead.has("file"):
			_panel_button(lead["label"], _open_file.bind(place))
		else:
			_panel_button(lead["label"], _begin_scene.bind(lead["scene"], place))
	if place == "desk":
		var go_in := func():
			if panel != null:
				panel.visible = false
			save_where()
			enter_door.emit("watch", "Watch House")
		_panel_button("Go into the Watch House", go_in)
	_panel_button("Not yet", func(): panel.visible = false)


func _case_extra(s: Dictionary) -> Dictionary:
	var g = _game()
	var c = g.active_case()
	if c == null:
		return {}
	if _extras.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
		_extras = parsed if typeof(parsed) == TYPE_DICTIONARY else {"none": true}
	return _extras.get(c["id"], {}).get(s["id"], {})


func _case_meta() -> Dictionary:
	var c = _game().active_case()
	if c == null:
		return {}
	_case_extra({"id": "_"})
	return _extras.get(c["id"], {}).get("_case", {})


func _begin_scene(s: Dictionary, place: String) -> void:
	## Played from the street. Things are picked up, people say a line or two, and
	## where the case has been written that way a choice is made by what you do.
	if panel != null:
		panel.visible = false
	var extra := _case_extra(s)
	var g = _game()
	var need := str(s.get("needs", ""))
	if need != "":
		# Something from the shops (a pie for a dog that talks, charcoal for a dragon, lilac for the graves).
		var Wares = load("res://scripts/wares.gd")
		if Wares.count(g, need) <= 0:
			talk(str(s.get("speaker", "")), str(s.get("without", "You have not got what this needs.")) + " (You need: " + str(Wares.ITEMS[need]["name"]) + ".)", null)
			return
		if s.get("spend", false) or Wares.FIGHT_FOOD.has(need):
			Wares.use_up(g, need)
	if s.has("choice"):
		if extra.has("auto"):
			for o in s["choice"]["options"]:
				if o["id"] == extra["auto"]:
					var r: Dictionary = g.choose(g.active_case(), s, o)
					r["speaker"] = str(s.get("speaker", ""))
					r["say"] = extra.get("say", [])
					_step_result(r, place)
					return
		_run_scene(s, place)
		return
	if extra.has("trail"):
		_start_trail(s, place, extra["trail"])
		return
	if extra.has("watch"):
		_start_watch(s, place, extra["watch"])
		return
	var r2: Dictionary = g.play_scene(g.active_case(), s)
	if extra.has("say"):
		r2["say"] = extra["say"]
	elif extra.has("search"):
		# Something you pick up and turn over: what matters about it, in a line or two.
		var lines: Array = []
		for t in extra["search"]["things"]:
			if t.get("key", false):
				lines.append(str(t["text"]))
		r2["say"] = lines.slice(0, 2)
		r2["speaker"] = ""
	if extra.has("prop") and str(s.get("speaker", "")) == "":
		play_pickup()       # down on one knee for it, when the recruit has those frames
	if s.has("show"):
		r2["show"] = str(s["show"])    # the thing itself, held up to look at (art #520 E)
	_step_result(r2, place)


func _run_scene(s: Dictionary, place: String) -> void:
	var g = _game()
	var c: Dictionary = g.active_case()
	if s.has("choice"):
		var ask := func():
			_panel_clear(s["title"])
			_panel_text(s["choice"]["prompt"], 21, Color("3a2a16"))
			for o in s["choice"]["options"]:
				var label: String = o["label"] + ((" — " + o["tradeoff"]) if o.has("tradeoff") else "")
				_panel_button(label, _choose.bind(s, o, place))
			_panel_button("Decide later", func(): panel.visible = false)
		if panel != null:
			panel.visible = false
		talk(str(s.get("speaker", "")), _brief(s), _witness_node(place), ask)
		return
	var r: Dictionary = g.play_scene(c, s)
	_step_result(r, place)


func _choose(s: Dictionary, o: Dictionary, place: String) -> void:
	var g = _game()
	var r: Dictionary = g.choose(g.active_case(), s, o)
	r["speaker"] = ""
	_step_result(r, place)


func _step_result(r: Dictionary, place: String) -> void:
	## What happened is said out loud on the street; what you learned goes in the notebook.
	if panel != null:
		panel.visible = false
	var notes: Array = r.get("notes", [])
	var after := func():
		_clue_cards(notes)
		if not notes.is_empty():
			_partner_remark()
		if r.has("show"):
			_later(0.6, func(): open_picture(str(r["show"])))
	talk(str(r.get("speaker", "")), _brief(r), _witness_node(place), after)


static func _brief(r: Dictionary) -> String:
	## A line or two, not the whole page: the written lines if the scene has them,
	## otherwise the opening of its text. The notebook card carries the rest.
	var say: Array = r.get("say", [])
	if not say.is_empty():
		return " ".join(say.map(func(x): return str(x)))
	var parts := _chunks(str(r.get("text", "")), 170)
	return " ".join(parts.slice(0, 2))


# ---------------------------------------------------------------- looking round a scene yourself

func _start_search(s: Dictionary, place: String, search: Dictionary) -> void:
	var seen := {}
	var begin := func():
		_search_panel(s, place, search, seen, "")
	talk(str(s.get("speaker", "")), str(search.get("lead", "")), _witness_node(place), begin)


func _search_panel(s: Dictionary, place: String, search: Dictionary, seen: Dictionary, shown: String) -> void:
	_panel_clear(s["title"])
	var things: Array = search["things"]
	var left := 0
	for t in things:
		if t.get("key", false) and not seen.has(t["label"]):
			left += 1
	_panel_text("Look it over. What you notice goes in the notebook." if shown == "" else shown, 22, Color("3a2a16"))
	for t in things:
		var mark := "✓  " if seen.has(t["label"]) else "Look at:  "
		var look := func():
			seen[t["label"]] = true
			var a = get_tree().root.get_node_or_null("Audio")
			if a != null:
				a.play("page", 0.5)
			var still := 0
			for x in things:
				if x.get("key", false) and not seen.has(x["label"]):
					still += 1
			if still == 0:
				# Seen what matters: it is written down, in the scene's own words.
				if panel != null:
					panel.visible = false
				var g = _game()
				var r: Dictionary = g.play_scene(g.active_case(), s)
				var notes: Array = r.get("notes", [])
				var after := func():
					_clue_cards(notes)
					if not notes.is_empty():
						_partner_remark()
				talk("", str(t["text"]), null, after)
			else:
				_search_panel(s, place, search, seen, str(t["text"]))
		_panel_button(mark + str(t["label"]), look)
	_panel_button("Step back", func(): panel.visible = false)


# ---------------------------------------------------------------- following a trail and keeping watch

var job := {}            # the bit of legwork in hand: {"kind": "trail"/"watch", ...}
var job_bar: ProgressBar
var job_label: Label


func _job_hud(text: String, show_bar: bool) -> void:
	if job_label == null:
		var root: Control = ui.get_child(0)
		var box := VBoxContainer.new()
		box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		box.offset_top = 150
		box.offset_left = -330
		box.offset_right = 330
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(box)
		job_label = Label.new()
		job_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		job_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		job_label.custom_minimum_size = Vector2(660, 0)
		job_label.add_theme_font_size_override("font_size", 26)
		job_label.add_theme_color_override("font_color", Color("fff4d6"))
		job_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		job_label.add_theme_constant_override("outline_size", 8)
		box.add_child(job_label)
		job_bar = ProgressBar.new()
		job_bar.custom_minimum_size = Vector2(420, 18)
		job_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		job_bar.show_percentage = false
		job_bar.max_value = 1.0
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.08, 0.06, 0.04, 0.85)
		bg.set_corner_radius_all(6)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("ffd36b")
		fill.set_corner_radius_all(6)
		job_bar.add_theme_stylebox_override("background", bg)
		job_bar.add_theme_stylebox_override("fill", fill)
		box.add_child(job_bar)
	job_label.text = text
	job_label.get_parent().visible = text != ""
	job_bar.visible = show_bar


var job_pin: Node2D


func _pin_at(where: Vector2, colour: Color) -> void:
	## A bobbing pointer that shows over the rooftops, so you never lose the trail or your man.
	if job_pin == null:
		job_pin = Node2D.new()
		job_pin.z_index = 210
		var tri := Sprite2D.new()
		tri.scale = Vector2(0.45, 0.45)
		tri.position = Vector2(0, -26)
		job_pin.add_child(tri)
		add_child(job_pin)
	# Red for someone you are after, gold for anything else.
	var hot := colour.r > 0.9 and colour.g < 0.7
	if not job_pin.has_meta("hot") or job_pin.get_meta("hot") != hot:
		job_pin.set_meta("hot", hot)
		(job_pin.get_child(0) as Sprite2D).texture = load("res://scripts/ui.gd").pointer(hot)
	job_pin.visible = true
	job_pin.set_meta("frame", Engine.get_process_frames())
	job_pin.position = where + Vector2(0, -44.0 + 5.0 * sin(Time.get_ticks_msec() / 180.0))
	var tri0: Sprite2D = job_pin.get_child(0)
	tri0.position = Vector2(0, -26)
	tri0.rotation = 0.0
	tri0.scale = Vector2(0.45, 0.45)


func _end_job() -> void:
	if job_pin != null:
		job_pin.visible = false
	for n in job.get("marks", []):
		if is_instance_valid(n):
			n.queue_free()
	if job.has("node") and is_instance_valid(job["node"]):
		job["node"].queue_free()
	job = {}
	if job_label != null:
		_job_hud("", false)


func _far_cell(from: Vector2i, want: int, seed_text: String) -> Array:
	## A walk of about `want` squares from a spot, as a list of squares.
	var came := {from: from}
	var dist := {from: 0}
	var q: Array = [from]
	var ends: Array = []
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if dist[c] >= want:
			ends.append(c)
			continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if walkable.has(n) and not came.has(n):
				came[n] = c
				dist[n] = dist[c] + 1
				q.append(n)
	if ends.is_empty():
		# A small patch of street: take the farthest square there is.
		var far := from
		for c in dist:
			if dist[c] > dist[far]:
				far = c
		ends = [far]
	# Prefer an end that is far as the crow flies, so the trail goes somewhere.
	ends.sort_custom(func(x, y): return Vector2(x - from).length() > Vector2(y - from).length())
	var end: Vector2i = ends[absi(seed_text.hash()) % mini(3, ends.size())]
	var path: Array = [end]
	while path[0] != from:
		path.push_front(came[path[0]])
	return path


func _start_trail(s: Dictionary, place: String, t: Dictionary) -> void:
	_end_job()
	var from = _case_cell(place)
	if from == null:
		_run_scene(s, place)
		return
	var path := _far_cell(from, int(t.get("length", 14)), str(s["id"]))
	if path.size() < 5:
		_run_scene(s, place)
		return
	var marks: Array = []
	var kind := str(t.get("mark", "mud"))
	for i in range(1, path.size()):
		var m := Node2D.new()
		m.position = to_world(path[i])
		m.z_index = -38
		var along: Vector2 = (to_world(path[i]) - to_world(path[i - 1])).normalized()
		var side := Vector2(-along.y, along.x)
		var mark := Sprite2D.new()
		var mt := AtlasTexture.new()
		mt.atlas = load("res://assets/props/evidence-sheet.webp")
		var mi := 8 if kind == "light" else 5      # the blue lantern, or the cart ruts
		mt.region = Rect2((mi % 7) * 256, (mi / 7) * 256, 256, 256)
		mark.texture = mt
		mark.scale = Vector2(0.13, 0.13) if kind == "light" else Vector2(0.2, 0.2)
		if kind != "light":
			mark.flip_h = along.x * along.y < 0.0
			mark.modulate = Color(1, 1, 1, 0.9) if kind == "rut" else Color(1.0, 0.9, 0.78, 0.95)
		else:
			mark.position = Vector2(0, -8)
		m.add_child(mark)
		add_child(m)
		marks.append(m)
	job = {"kind": "trail", "scene": s, "place": place, "path": path, "marks": marks, "i": 0, "task": str(t.get("task", "Follow the trail"))}
	talk("", str(t.get("start", "")), null)


func _start_watch(s: Dictionary, place: String, t: Dictionary) -> void:
	_end_job()
	var from = _case_cell(place)
	if from == null:
		_run_scene(s, place)
		return
	# He goes about his business between a few spots a little way off.
	var path := _far_cell(from, 9, str(s["id"]))
	var pts: Array = [path[path.size() - 1], path[maxi(0, path.size() - 5)], path[path.size() - 1]]
	var side := _far_cell(path[path.size() - 1], 5, str(s["id"]) + "b")
	pts.append(side[side.size() - 1])
	# Better still, somewhere open, where you can actually see him.
	var open_spots: Array = []
	for cc in cart_cells:
		var dd := Vector2(Vector2i(cc) - from).length()
		if dd >= 5.5 and dd <= 9.5:
			open_spots.append(Vector2i(cc))
	if open_spots.size() >= 3:
		open_spots.sort_custom(func(x, y): return x.x + x.y * 3 < y.x + y.y * 3)
		pts = [open_spots[0], open_spots[open_spots.size() / 2], open_spots[open_spots.size() - 1], open_spots[open_spots.size() / 2]]
	var fig := _figure("res://assets/people/%s.webp" % str(t.get("who", "p3_human_01")), Vector2i(320, 448), Vector2(160, 428), 340.0, 57.0)
	fig.position = to_world(pts[0])
	job = {"kind": "watch", "scene": s, "place": place, "node": fig, "pts": pts, "k": 1, "pause": 1.0, "meter": 0.0,
		"task": str(t.get("task", "Keep watch: stand back and keep still")), "seen": str(t.get("seen", "He has noticed you. Back off.")), "warn": 0.0}
	talk("", str(t.get("start", "")), null)


func _tick_job(delta: float, moved: bool) -> void:
	if job.is_empty() or talking():
		return
	delta = minf(delta, 0.1)   # a hitch in the frame rate must not skip the watch
	if job["kind"] == "chase":
		_tick_chase(delta)
		return
	if job["kind"] == "meet":
		_tick_meet()
		return
	if job["kind"] == "trail":
		var path: Array = job["path"]
		var i: int = job["i"]
		_job_hud(str(job["task"]), false)
		# Pick up the marks in order; being near any later one counts too, so corners don't snag.
		var here := player.position
		for k in range(i, mini(i + 3, job["marks"].size())):
			if here.distance_to(to_world(path[k + 1])) < 40.0:
				for z in range(i, k + 1):
					var mk: Node2D = job["marks"][z]
					var tw := create_tween()
					tw.tween_property(mk, "modulate:a", 0.0, 0.5)
				job["i"] = k + 1
				var a = get_tree().root.get_node_or_null("Audio")
				if a != null and (k + 1) % 3 == 0:
					a.play("step", 0.5)
				break
		if job["i"] < job["marks"].size():
			_pin_at(to_world(path[int(job["i"]) + 1]) + Vector2(0, 40), Color("ffd36b"))
		if job["i"] >= job["marks"].size():
			var s: Dictionary = job["scene"]
			var place: String = job["place"]
			_end_job()
			_run_scene(s, place)
		return
	# A stake-out.
	var fig: Node2D = job["node"]
	var spr: AnimatedSprite2D = fig.get_child(0)
	if job["pause"] > 0.0:
		job["pause"] -= delta
		spr.play("idle")
	else:
		var target: Vector2 = to_world(job["pts"][job["k"]])
		var to_go := target - fig.position
		if to_go.length() < 4.0:
			job["k"] = (int(job["k"]) + 1) % job["pts"].size()
			job["pause"] = 1.6
		else:
			fig.position += to_go.normalized() * minf(to_go.length(), 60.0 * delta)
			spr.flip_h = (to_go.x > 0) != bool(spr.get_meta("faces_right", false))
			spr.play("walk")
	_pin_at(fig.position + Vector2(0, -20), Color("ff8a5c") if float(job["warn"]) > 0.0 else Color("9fd0ff"))
	var gap := Vector2(to_cell(player.position) - to_cell(fig.position)).length()
	job["warn"] = maxf(0.0, float(job["warn"]) - delta)
	if gap < 3.5:
		job["meter"] = maxf(0.0, float(job["meter"]) - delta * 0.5)
		if float(job["warn"]) <= 0.0:
			# He stops and looks, once, then carries on with his round.
			spr.flip_h = (player.position.x > fig.position.x) != bool(spr.get_meta("faces_right", false))
			job["pause"] = 1.2
		job["warn"] = 1.5
	elif gap <= 11.0 and not moved:
		job["meter"] = float(job["meter"]) + delta / 7.0
	_job_hud(str(job["seen"]) if job["warn"] > 0.0 else (str(job["task"]) if gap <= 11.0 else "You’ve lost sight of him. Get a little closer."), true)
	job_bar.value = job["meter"]
	if job["meter"] >= 1.0:
		var s2: Dictionary = job["scene"]
		var place2: String = job["place"]
		_end_job()
		_run_scene(s2, place2)


# ---------------------------------------------------------------- filing: say what happened, then show how you know

func _open_file(_place := "") -> void:
	## Reporting is walking up to the officer. They look at what you've got.
	var c: Dictionary = _game().active_case()
	var f: Dictionary = c["file"]
	if panel != null:
		panel.visible = false
	talk(str(f["officer"]), _brief({"text": str(f["prompt"])}), _witness_node(str(f["place"])), _auto_file)


func _auto_file() -> void:
	## The best report your notebook supports is the one that goes in.
	var g = _game()
	var c: Dictionary = g.active_case()
	var a: Dictionary = g.active()
	var best = null
	for f in c["file"]["findings"]:
		if not f.has("outcome") or not g.has_all(a, f.get("requires")):
			continue
		if best == null or (f["outcome"] == "full" and best["outcome"] != "full") or (f["outcome"] == best["outcome"] and int(f.get("merit", 0)) > int(best.get("merit", 0))):
			best = f
	if best == null:
		talk(str(c["file"]["officer"]), str(c["file"].get("not_yet", "“That’s not enough to write up yet. Go and find out what happened.”")), _witness_node(str(c["file"]["place"])))
		return
	_submit(best)


func _show_file(message: String) -> void:
	var g = _game()
	var c: Dictionary = g.active_case()
	var f: Dictionary = c["file"]
	_panel_clear(f["title"])
	if message != "":
		_panel_text(str(f["officer"]) + ": " + message, 21, Color("7a3b12"))
	_panel_text("What did you establish?", 22, Color("3a2a16"))
	for finding in f["findings"]:
		_panel_button(finding["label"], _pick_proof.bind(finding, []))
	_panel_button("Not yet — keep investigating", func(): panel.visible = false)


func _proof_need(finding: Dictionary) -> int:
	var req: Array = finding.get("requires", []) if finding.get("requires") != null else []
	return mini(2, req.filter(func(x): return x != "never").size())


func _pick_proof(finding: Dictionary, picked: Array) -> void:
	## "Show me how you know": tick the notes that prove what you just said.
	var g = _game()
	var c: Dictionary = g.active_case()
	var a: Dictionary = g.active()
	var need := maxi(1, _proof_need(finding))
	_panel_clear("How do you know?")
	_panel_text("“%s.”" % str(finding["label"]), 21, Color("3a2a16"))
	_panel_text("Pick the %s in your notebook that %s it.  (%d of %d picked)" % ["note" if need == 1 else "%d notes" % need, "proves" if need == 1 else "prove", picked.size(), need], 20, Color("5a4426"))
	if (a["clues"] as Array).is_empty():
		_panel_text("Your notebook is empty.", 20, Color("7a3b12"))
	for clue in a["clues"]:
		var text: String = g.clue_text(c, clue)
		if text == "":
			continue
		var short := text if text.length() <= 120 else text.substr(0, 117).rstrip(" ,.;") + "…"
		var on := picked.has(clue)
		var toggle := func():
			var now: Array = picked.duplicate()
			if on:
				now.erase(clue)
			elif now.size() < need:
				now.append(clue)
			_pick_proof(finding, now)
		_panel_button(("☑  " if on else "☐  ") + short, toggle)
	if picked.size() >= need:
		_panel_button("That’s my case", _judge_proof.bind(finding, picked))
	_panel_button("Say something else", _show_file.bind(""))


func _judge_proof(finding: Dictionary, picked: Array) -> void:
	var c: Dictionary = _game().active_case()
	var req: Array = finding.get("requires", []) if finding.get("requires") != null else []
	var wrong := req.has("never")
	for clue in picked:
		if not req.has(clue):
			wrong = true
	if wrong:
		var a = get_tree().root.get_node_or_null("Audio")
		if a != null:
			a.play("page", 0.6)
		var why: String = finding.get("reject", c["file"].get("reject", "Those notes don’t show that. Have another look."))
		if not req.has("never"):
			why = "“Those notes don’t prove that,” says %s. “Which ones do?”" % str(c["file"]["officer"])
		_show_file(why)
		return
	_submit(finding)


func _submit(finding: Dictionary) -> void:
	var g = _game()
	var c: Dictionary = g.active_case()
	var r: Dictionary = g.submit(c, finding)
	if not r["ok"]:
		_show_file(r["reject"])
		return
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null:
		a.play("case-closed" if r["outcome"] == "full" else "reward")
	if panel != null:
		panel.visible = false
	var full: bool = r["outcome"] == "full"
	var after := func():
		_stamp("CASE CLOSED" if full else "REPORT FILED", Color("7a1f14") if full else Color("5a4426"))
		if r["merit"] > 0:
			_gain("+%d merit" % r["merit"] + {"prompt": "  (prompt work +2)", "cold": "  (gone cold −2)"}.get(str(r.get("timing", "")), ""), Color("ffd36b"), 0.0)
		if r["coins"] > 0:
			_gain("+%d coins" % r["coins"], Color("e8e0c8"), 0.5)
		if int(r.get("home", 0)) > 0:
			_gain("%d sent home to the mine" % r["home"], Color("c9b48a"), 1.0)
	talk(str(c["file"]["officer"]), _brief({"text": str(r["reply"])}), _witness_node(str(c["file"]["place"])), after)


# ---------------------------------------------------------------- talk on the street: a few lines at a time, over whoever is speaking

var talk_box: PanelContainer
var talk_face: TextureRect
var talk_name: Label
var talk_text: Label
var talk_more: Label
var talk_lines: Array = []
var talk_i := 0
var talk_anchor: Node2D
var talk_done: Callable
var talk_wait := 0.0
var talk_shown := 0.0
const WITNESS_SHEETS := [["post office", "post-office-hall"], ["warehouse clerk", "bonded-warehouse"], ["dock clerk", "dock-warehouse"],
	["net-mender", "netmenders-shack"], ["baker", "corner-bakery"], ["clockmaker", "upper-room-stationer"], ["night porter", "lodging"],
	["porter", "produce-vendor"], ["driver", "drayman"], ["apprentice", "young-citizen"], ["dealer", "pawnbroker"],
	["resident", "townswoman"], ["neighbour", "p3_human_02"], ["stallholder", "street-stallholder"], ["carter", "opening-carter"], ["mr ledgsay", "james-ledgsay"], ["river", "rope-maker"],
	["boat", "ship-chandler"], ["regular", "tavern-worker"], ["pigment", "apothecary"], ["bell", "small-gods-temple"],
	["collector", "opening-collector"], ["doorman", "opera-house-foyer"], ["desk officer", "watch-outpost"], ["carrot", "partner-carrot"], ["colon", "sergeant-colon"]]


static func _chunks(text: String, limit := 210) -> Array:
	## Breaks a paragraph into bubble-sized pieces at sentence ends.
	var out: Array = []
	var cur := ""
	var piece := ""
	for i in text.length():
		var ch := text[i]
		piece += ch
		var end := (ch == "." or ch == "!" or ch == "?" or ch == "”") and (i + 1 >= text.length() or text[i + 1] == " ")
		if end or i == text.length() - 1:
			if cur != "" and (cur + piece).length() > limit:
				out.append(cur.strip_edges())
				cur = piece
			else:
				cur += piece
			piece = ""
	if cur.strip_edges() != "":
		out.append(cur.strip_edges())
	return out


func talking() -> bool:
	return talk_box != null and talk_box.visible


func talk(who: String, text: String, anchor: Node2D, done := Callable()) -> void:
	## Says something on the street, a couple of lines at a time. E or a click moves on.
	if text.strip_edges() == "":
		if done.is_valid():
			done.call()
		return
	_build_talk()
	talk_lines = _chunks(text)
	talk_i = 0
	talk_anchor = anchor if anchor != null and is_instance_valid(anchor) else player
	talk_done = done
	talk_name.text = who if who != "" else ""
	talk_name.visible = who != ""
	var face: Texture2D = load("res://scripts/ui.gd").portrait_for(who) if who != "" else null
	talk_face.texture = face
	talk_face.visible = face != null
	talk_text.add_theme_font_override("font", load("res://scripts/ui.gd").serif() if who != "" else load("res://scripts/ui.gd").serif_italic())
	route.clear()
	mouse_walking = false
	_show_talk_line()


func _show_talk_line() -> void:
	talk_text.text = str(talk_lines[talk_i])
	talk_more.text = "%s or click  ▸" % _k("interact") if talk_i < talk_lines.size() - 1 else "%s or click  ✓" % _k("interact")
	talk_box.visible = true
	talk_box.reset_size()
	talk_wait = 0.25
	talk_shown = 0.0
	if talk_anchor != null and is_instance_valid(talk_anchor) and talk_anchor != player and talk_anchor.get_child_count() > 0 and talk_anchor.get_child(0) is AnimatedSprite2D:
		var ta := talk_anchor.get_child(0) as AnimatedSprite2D
		ta.flip_h = (player.position.x > talk_anchor.position.x) != bool(ta.get_meta("faces_right", false))


func _next_talk() -> void:
	if not talking() or talk_wait > 0.0:
		return
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null:
		a.play("page", 0.35)
	talk_i += 1
	if talk_i < talk_lines.size():
		_show_talk_line()
		return
	talk_box.visible = false
	var done := talk_done
	talk_done = Callable()
	if done.is_valid():
		done.call()


func skip_talk() -> void:
	## Runs any talk through to its end at once (tests, and Escape).
	var guard := 0
	while talking() and guard < 60:
		guard += 1
		talk_wait = 0.0
		_next_talk()


func _tick_talk(delta: float) -> void:
	if not talking():
		return
	talk_wait -= delta
	talk_shown += delta
	var at: Vector2 = get_viewport().get_canvas_transform() * ((talk_anchor.position if talk_anchor != null and is_instance_valid(talk_anchor) else player.position) + Vector2(0, -78))
	var view := get_viewport().get_visible_rect().size
	var size := talk_box.size
	talk_box.position = Vector2(clampf(at.x - size.x / 2.0, 20, view.x - size.x - 20), clampf(at.y - size.y, 110, view.y - size.y - 150))
	if Input.is_action_just_pressed("interact"):
		_next_talk()
	elif Input.is_action_just_pressed("leave"):
		skip_talk()


func _build_talk() -> void:
	if talk_box != null:
		return
	var UI = load("res://scripts/ui.gd")
	talk_box = PanelContainer.new()
	talk_box.add_theme_stylebox_override("panel", load("res://scripts/ui.gd").bubble_style())
	talk_box.mouse_filter = Control.MOUSE_FILTER_STOP
	talk_box.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_next_talk())
	talk_box.visible = false
	ui.get_child(0).add_child(talk_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	talk_box.add_child(row)
	talk_face = TextureRect.new()
	talk_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	talk_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	talk_face.custom_minimum_size = Vector2(104, 104)
	talk_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(talk_face)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	row.add_child(col)
	talk_name = Label.new()
	talk_name.add_theme_font_override("font", UI.serif_bold())
	talk_name.add_theme_font_size_override("font_size", 22)
	talk_name.add_theme_color_override("font_color", Color("7a3b12"))
	col.add_child(talk_name)
	talk_text = Label.new()
	talk_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	talk_text.custom_minimum_size = Vector2(560, 0)
	talk_text.add_theme_font_size_override("font_size", 25)
	talk_text.add_theme_color_override("font_color", Color("2e2112"))
	col.add_child(talk_text)
	talk_more = Label.new()
	talk_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	talk_more.add_theme_font_size_override("font_size", 18)
	talk_more.add_theme_color_override("font_color", Color("8a6b3c"))
	col.add_child(talk_more)


# ---------------------------------------------------------------- the people of a city case stand where you will find them

var witness_figs := {}     # place -> node
var witness_timer := 0.0
var witness_case := ""


const WITNESS_RAW := {      # older sheets not in the cast list: cell, foot, visible height
	"opening-carter": [Vector2i(128, 160), Vector2(64, 152), 103.0],
}


func _place_side_starters() -> void:
	## Whoever has a side quest for you waits at their spot, and calls out once when you come near.
	var waiting := {}
	for pair in _side_starters():
		var c: Dictionary = pair[0]
		var key := "__side:" + str(c["id"])
		waiting[key] = true
		var cell: Vector2i = pair[1]
		if not witness_figs.has(key) or not is_instance_valid(witness_figs[key]):
			var sheet := str(c["starter"].get("sheet", "townswoman"))
			if load("res://scripts/cast.gd").for_path(sheet + ".webp") == null:
				continue
			var fig := _figure("res://assets/people/%s.webp" % sheet, Vector2i(320, 448), Vector2(160, 428), 340.0, 56.0)
			fig.position = to_world(cell)
			fig.set_meta("who", str(c["starter"]["speaker"]))
			witness_figs[key] = fig
		var d := Vector2(to_cell(player.position) - cell).length()
		if d < 11.0 and not side_called.has(key) and not talking():
			side_called[key] = true
			var a = get_tree().root.get_node_or_null("Audio")
			if a != null:
				a.play("clue", 0.4)
			load("res://scripts/footnotes.gd").show(ui.get_child(0), str(c["starter"]["speaker"]).split(",")[0] + ": " + str(c["starter"].get("call", "")), null)
	for key in witness_figs.keys():
		if str(key).begins_with("__side:") and not waiting.has(key):
			if is_instance_valid(witness_figs[key]):
				witness_figs[key].queue_free()
			witness_figs.erase(key)


func _witness_sheet(who: String) -> String:
	var w := who.to_lower()
	for pair in WITNESS_SHEETS:
		if w.contains(pair[0]):
			return pair[1]
	return ""


func _witness_node(place: String):
	var n = witness_figs.get(place)
	return n if n != null and is_instance_valid(n) else null


func _case_witnesses(delta: float) -> void:
	## Whoever you are to speak to in the case in hand waits at their spot.
	witness_timer -= delta
	if witness_timer > 0.0:
		return
	witness_timer = 0.6
	var g = _game()
	var c = g.active_case() if g != null else null
	var id: String = str(c["id"]) if c != null else ""
	if id != witness_case:
		for place in witness_figs:
			if is_instance_valid(witness_figs[place]):
				witness_figs[place].queue_free()
		witness_figs.clear()
		witness_case = id
	_case_props(c)
	if c == null:
		_place_side_starters()
		var off := _offer()
		if off.get("side", false):
			off = {}
			var g2 = _game()
			var main: Array = g2.available_cases().filter(func(x): return not x.get("side", false))
			if not main.is_empty():
				var mc: Dictionary = main[0]
				var ml := str(mc.get("giverLine", ""))
				var mcut := ml.find(": ")
				var mwho := ml.substr(0, mcut) if mcut > 0 else "Sergeant Colon"
				off = {"case": mc, "who": mwho, "place": "carrot" if mwho.contains("Carrot") else "colon"}
		var gplace := ""
		var gwho := ""
		if not off.is_empty():
			gplace = str(off["place"])
			gwho = str(off["who"])
		elif bridge != null and bridge.in_progress() and bridge.state().get("reopened", false):
			gplace = "colon"       # the opening case's report: Colon is there to hear it
			gwho = "Sergeant Colon"
		if gplace != "" and not witness_figs.has("__giver"):
			var gc = _case_cell(gplace)
			var gsheet := "partner-carrot" if gplace == "carrot" else "sergeant-colon"
			if gc != null and not (gsheet == "partner-carrot" and g.partner() == "carrot"):
				var gf := _figure("res://assets/people/%s.webp" % gsheet, Vector2i(320, 448), Vector2(160, 428), 340.0, 58.0)
				# He stands right under his gold arrow (he used to stand a pace off it, often behind a
				# building, so the arrow pointed at nobody: play test, 10 December).
				gf.position = to_world(gc)
				gf.set_meta("who", gwho)
				witness_figs["__giver"] = gf
		elif gplace == "" and witness_figs.has("__giver"):
			if is_instance_valid(witness_figs["__giver"]):
				witness_figs["__giver"].queue_free()
			witness_figs.erase("__giver")
		return
	_case_finale(c)
	var who := {}
	# Whoever you are to see next stands there, not just the first person the case ever puts at that spot
	# (bug sweep, 13 Dec: on Short Street the carter stood in for Mr Ledgsay).
	for lead in g.open_leads(c, g.active()):
		var sp := str(lead.get("scene", {}).get("speaker", ""))
		if sp != "" and not lead.has("file") and not who.has(lead["place"]):
			who[lead["place"]] = sp
	for sc in c["scenes"]:
		if str(sc.get("speaker", "")) != "" and not who.has(sc["place"]):
			who[sc["place"]] = str(sc["speaker"])
	if not who.has(c["file"]["place"]):
		who[c["file"]["place"]] = str(c["file"]["officer"])
	for place in who:
		if witness_figs.has(place):
			if is_instance_valid(witness_figs[place]) and str(witness_figs[place].get_meta("who", "")) == who[place]:
				continue
			if is_instance_valid(witness_figs[place]):
				witness_figs[place].queue_free()
			witness_figs.erase(place)
		var cell = _case_cell(place)
		var sheet := _witness_sheet(who[place])
		for sc2 in c["scenes"]:
			if str(sc2.get("place", "")) == place and sc2.has("sheet") and str(sc2.get("speaker", "")) == who[place]:
				sheet = str(sc2["sheet"])
		if c.has("starter") and place == str(c["starter"]["place"]) and who[place] == str(c["starter"]["speaker"]):
			sheet = str(c["starter"].get("sheet", sheet))
		if cell == null or sheet == "" or g.cases_data["places"].get(place, {}).has("door"):
			continue      # (somebody you go indoors to see is indoors, not waiting on the step)
		if sheet == "partner-carrot" and g.partner() == "carrot":
			continue   # he is already walking beside you
		var Cast = load("res://scripts/cast.gd")
		var fig: Node2D
		if WITNESS_RAW.has(sheet):
			var raw: Array = WITNESS_RAW[sheet]
			fig = _figure("res://assets/people/%s.webp" % sheet, raw[0], raw[1], raw[2], 57.0)
		elif Cast.for_path(sheet + ".webp") == null:
			continue
		else:
			fig = _figure("res://assets/people/%s.webp" % sheet, Vector2i(320, 448), Vector2(160, 428), 340.0, 58.0)
		var spot: Vector2i = cell
		for off in [Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1)]:
			if walkable.has(cell + off):
				spot = cell + off
				break
		fig.position = to_world(spot)
		fig.set_meta("who", who[place])
		witness_figs[place] = fig


# ---------------------------------------------------------------- things to find lie where they are, and cases end on the street

var prop_figs := {}       # place -> a glint on the ground


var _opening_checked := false


func _opening_line() -> void:
	## A new recruit's first moment on the street: the alarm, said out loud.
	if _opening_checked:
		return
	_opening_checked = true
	var g = _game()
	if g == null or bridge == null or not bridge.in_progress() or g.state.get("alarm_said", true):
		return
	if str(g.state["bridge"].get("stage", "")) != "robbery":
		return
	g.state["alarm_said"] = true
	var who: String = str(g.state.get("recruit", {}).get("name", "recruit"))
	talk("Sergeant Colon", "“Recruit %s, is it? Here’s your badge. Try not to lose it.” A runner skids into the yard: “Thief! On Brass Bridge! A carter’s been robbed!” Colon jerks a thumb. “Well, don’t stand there. Take Nobby. Follow the red dashes.”" % who, null)


func _case_props(c) -> void:
	_opening_line()
	## Anything to be found lies in the street where it is, with a small glint so you spot it.
	var want := {}
	if c != null:
		var g = _game()
		for lead in g.open_leads(c, g.active()):
			if lead.has("file") or lead["scene"].has("choice"):
				continue
			var place: String = lead["place"]
			if witness_figs.has(place) and str(lead["scene"].get("speaker", "")) != "":
				continue
			if _case_cell(place) != null and not want.has(place):
				want[place] = lead["scene"]
	for place in prop_figs.keys():
		var gone: bool = not want.has(place) or not is_instance_valid(prop_figs[place])
		if not gone and prop_figs[place].get_meta("scene", "") != str(want[place]["id"]):
			gone = true
		if gone:
			if is_instance_valid(prop_figs[place]):
				prop_figs[place].queue_free()
			prop_figs.erase(place)
	for place in want:
		if prop_figs.has(place):
			continue
		var idx := int(_case_extra(want[place]).get("prop", -1))
		var n: Node2D
		var glint_at := Vector2(10, -6)
		if idx >= 0:
			n = _prop("evidence", idx, 0.2)
			n.position = to_world(_case_cell(place)) + Vector2(12, 4)
			glint_at = Vector2(14, -34)
		else:
			n = Node2D.new()
			n.position = to_world(_case_cell(place))
			n.z_index = 195
			add_child(n)
		n.set_meta("scene", str(want[place]["id"]))
		var glint := Node2D.new()
		glint.position = glint_at
		glint.z_index = 195
		glint.z_as_relative = false
		var tip := Sprite2D.new()
		tip.texture = load("res://scripts/ui.gd").pointer(false)
		tip.scale = Vector2(0.34, 0.34)
		tip.position = Vector2(0, -16)
		glint.add_child(tip)
		n.add_child(glint)
		var tw := glint.create_tween().set_loops()
		tw.tween_property(glint, "position:y", glint_at.y - 7.0, 0.55).set_trans(Tween.TRANS_SINE)
		tw.tween_property(glint, "position:y", glint_at.y, 0.55).set_trans(Tween.TRANS_SINE)
		prop_figs[place] = n


func _prop(sheet: String, idx: int, size: float) -> Node2D:
	## A painted object standing in the street: a clue to pick up, or a cart in the road.
	var cell := 256 if sheet == "evidence" else 384
	var cols := 7 if sheet == "evidence" else 4
	var holder := Node2D.new()
	var spr := Sprite2D.new()
	var t := AtlasTexture.new()
	t.atlas = load("res://assets/props/%s.webp" % ("evidence-sheet" if sheet == "evidence" else "street-props-sheet"))
	t.region = Rect2((idx % cols) * cell, (idx / cols) * cell, cell, cell)
	spr.texture = t
	spr.scale = Vector2(size, size)
	# Stand it on its own bottom edge, so people walk in front of and behind it properly.
	spr.position = Vector2(0, -(cell * (0.34 if sheet == "evidence" else 0.39)) * size)
	holder.add_child(spr)
	actors.add_child(holder)
	return holder


func _case_finale(c: Dictionary) -> void:
	## How a case ends on the street: once you know enough, whoever did it shows up, and bolts.
	var meta := _case_meta()
	if not meta.has("finale") or not job.is_empty() or talking() or _busy():
		return
	var f: Dictionary = meta["finale"]
	var g = _game()
	var a: Dictionary = g.active()
	if str(a.get("finale", "")) != "" or not g.has_all(a, f.get("needs", [])):
		return
	# It happens wherever you are when the last piece falls into place.
	var from: Vector2i = _near_walkable(to_cell(player.position))
	var path := _far_cell(from, int(f.get("length", 20)), str(c["id"]) + "run")
	var kind := str(f.get("kind", "chase"))
	if path.size() < 3 and kind != "do":
		return
	if path.size() < 8 and kind == "chase":
		kind = "meet"      # nowhere to run: he gives himself up where he stands
	if kind == "do":
		# Nobody to catch: you put it right with your own hands.
		a["finale"] = "caught"
		g.state["merit"] = g.merit() + 1
		g.save_game()
		var au = get_tree().root.get_node_or_null("Audio")
		talk("", str(f.get("see", "")), null, func():
			if au != null:
				au.play("clue", 0.8)
			_stamp(str(f.get("stamp", "DONE")), Color("2f5d2a"))
			_gain("+1 merit", Color("ffd36b"), 0.2))
		return
	# Their own figure if it has been painted; otherwise the stand-in.
	var who := str(f.get("who", "young-citizen"))
	if f.has("art") and load("res://scripts/cast.gd").has("street", str(f["art"])):
		who = str(f["art"])
	var fig := _figure("res://assets/people/%s.webp" % who, Vector2i(320, 448), Vector2(160, 428), 340.0, float(f.get("height", 56.0)))
	if kind == "chase":
		fig.position = to_world(path[2])
		var route: Array = []
		for i in range(3, path.size()):
			route.append(to_world(path[i]))
		job = {"kind": "chase", "node": fig, "route": route, "far": 0.0, "f": f}
	else:
		# Someone to have a word with, a little way down the street.
		fig.position = to_world(path[mini(path.size() - 1, int(f.get("far", 9)))])
		job = {"kind": "meet", "node": fig, "f": f}
	if f.has("prop"):
		# What he had with him stays where he left it.
		var thing := _prop("street", int(f["prop"]), 0.34)
		thing.position = fig.position + Vector2(34, 8)
		var fade := thing.create_tween()
		fade.tween_interval(40.0)
		fade.tween_property(thing, "modulate:a", 0.0, 1.0)
		fade.tween_callback(thing.queue_free)
	talk("", str(f.get("see", "")), fig)


var case_fight = null       # the finale that turned into a fight: {"f", "fig"}


func _tick_meet() -> void:
	var fig: Node2D = job["node"]
	var f: Dictionary = job["f"]
	_job_hud(str(f.get("task", "Go and have a word.")), false)
	_pin_at(fig.position + Vector2(0, -20), Color("ffd36b"))
	var spr: AnimatedSprite2D = fig.get_child(0)
	spr.flip_h = (player.position.x > fig.position.x) != bool(spr.get_meta("faces_right", false))
	if fig.position.distance_to(player.position) > 70.0:
		if not fig.get_meta("walks", true):
			return      # no walking frames painted for this one yet: he stands and waits rather than slides
		# He has seen you too, and comes to meet you: nobody waits about like a signpost.
		job["think"] = float(job.get("think", 0.0)) - get_process_delta_time()
		if float(job["think"]) <= 0.0:
			job["think"] = 0.6
			job["route"] = pathfind(to_cell(fig.position), _near_walkable(to_cell(player.position)))
		var route: Array = job.get("route", [])
		if route.is_empty():
			spr.play("idle")
			return
		var to_go: Vector2 = route[0] - fig.position
		var step := 78.0 * minf(get_process_delta_time(), 0.1)
		if to_go.length() <= step:
			fig.position = route[0]
			route.pop_front()
		else:
			fig.position += to_go.normalized() * step
		if spr.animation != "walk":
			spr.play("walk")
		return
	spr.play("idle")
	job.erase("node")
	_end_job()
	if f.has("fight"):
		case_fight = {"f": f, "fig": fig}
		talk(str(f.get("name", "")), str(f.get("says", "")), fig, func(): fight_requested.emit(str(f["fight"]["kind"])))
		return
	_finale_done("caught", fig, f)


func _finale_done(done: String, fig: Node2D, f: Dictionary) -> void:
	var g = _game()
	g.active()["finale"] = done
	# What the ending hands you: the licence the purse-snatcher waved, caught or not; "collared" only if caught.
	var gets: Array = (f.get("gives", []) as Array).duplicate()
	if done == "caught":
		gets.append_array(f.get("gives_caught", []))
	for k in gets:
		if not (g.active()["clues"] as Array).has(k):
			(g.active()["clues"] as Array).append(k)
	var a = get_tree().root.get_node_or_null("Audio")
	if done == "caught":
		var spr: AnimatedSprite2D = fig.get_child(0)
		spr.play("idle")
		spr.flip_h = (player.position.x > fig.position.x) != bool(spr.get_meta("faces_right", false))
		if a != null:
			a.play("arrest" if str(f.get("stamp", "NICKED")) == "NICKED" else "clue")
		g.state["merit"] = g.merit() + 1
		var after := func():
			_stamp(str(f.get("stamp", "NICKED")), Color("7a1f14") if str(f.get("stamp", "NICKED")) == "NICKED" else Color("2f5d2a"))
			_gain("+1 merit", Color("ffd36b"), 0.2)
			if has_method("_partner_remark"):
				_later(1.6, func():
					if not talking() and job.is_empty():
						_partner_remark())
			var tw := fig.create_tween()
			tw.tween_interval(4.0)
			tw.tween_property(fig, "modulate:a", 0.0, 0.8)
			tw.tween_callback(fig.queue_free)
			if f.has("show"):
				_later(1.2, func(): open_picture(str(f["show"])))
		talk(str(f.get("name", "")), str(f.get("caught", "")), fig, after)
	else:
		fig.queue_free()
		if a != null:
			a.play("whistle", 0.5)
		talk("", str(f.get("lost", "")), null, (func(): open_picture(str(f["show"]))) if f.has("show") else Callable())
	g.save_game()


func _tick_chase(delta: float) -> void:
	var fig: Node2D = job["node"]
	var spr: AnimatedSprite2D = fig.get_child(0)
	var f: Dictionary = job["f"]
	_job_hud("After him!  Hold %s to run." % _k("run"), false)
	_pin_at(fig.position + Vector2(0, -20), Color("ff8a5c"))
	var gap := fig.position.distance_to(player.position)
	var route: Array = job["route"]
	var done := ""
	job["head"] = float(job.get("head", 0.0)) + delta
	if gap < 46.0 and float(job["head"]) > float(job.get("start", 0.0)):
		done = "caught"
	elif route.is_empty():
		# Out of road but still in sight: he keeps going, away from you. He is only "gone"
		# once you've lost sight of him (Mark's play test, 10 Dec).
		if gap < 200.0:
			done = "caught"
		else:
			var me := to_cell(player.position)
			var best: Array = []
			for k in 3:
				var p2 := _far_cell(_near_walkable(to_cell(fig.position)), 12, "onward%d-%d" % [k, int(job["head"] * 10.0)])
				if p2.size() >= 4 and (best.is_empty() or Vector2(p2[-1] - me).length() > Vector2(best[-1] - me).length()):
					best = p2
			if best.is_empty() or Vector2(best[-1] - me).length() < Vector2(to_cell(fig.position) - me).length():
				spr.play("idle")        # cornered: he stands there until you reach him
				job["far"] = 0.0
				return
			for i in range(1, best.size()):
				route.append(to_world(best[i]))
	if done == "" and not route.is_empty():
		job["far"] = float(job["far"]) + delta if gap > 620.0 else 0.0
		if float(job["far"]) > 2.5:
			done = "lost"
	if done == "":
		var target: Vector2 = route[0]
		var to_go := target - fig.position
		var step := 190.0 * delta
		if to_go.length() <= step:
			fig.position = target
			route.pop_front()
		else:
			fig.position += to_go.normalized() * step
			spr.flip_h = (to_go.x > 0) != bool((job.get("f", {}) as Dictionary).get("walk_right", false))   # some sheets walk facing right
		spr.play("walk")
		return
	var hook = job.get("on_done")
	job.erase("node")      # he stays where he is, caught, or is already gone
	_end_job()
	if hook != null:
		spr.play("idle")
		hook.call(done, fig)
		return
	if done == "caught" and f.has("fight"):
		# Run down, he turns and puts his fists up: the collar is a fight (after_fight finishes it).
		spr.play("idle")
		spr.flip_h = (player.position.x > fig.position.x) != bool(spr.get_meta("faces_right", false))
		case_fight = {"f": f, "fig": fig}
		talk(str(f.get("name", "")), str(f["fight"].get("intro", "")), fig, func(): fight_requested.emit(str(f["fight"]["kind"])))
		return
	_finale_done(done, fig, f)


# ---------------------------------------------------------------- feedback: notebook cards, stamps and gains

var card_queue: Array = []
var card_busy := false
const REMARKS := {
	"nobby": ["Write that down. Makes us look busy.", "Told you. Well, I would have.", "That’s worth a bob to someone."],
	"carrot": ["That’s very helpful. Do make a note of the time.", "Good. Now we know something we didn’t.", "I think that’s what Mister Vimes calls a Clue."],
	"angua": ["That fits with the way he was standing.", "Mm. Somebody’s been careless.", "Now we’re getting somewhere."],
	"detritus": ["Dat a clue? Dat a clue.", "I remember dat. For a bit.", "Write it big so I can read it."],
	"cheery": ["Don’t touch it. Just write it down.", "That’s consistent. I like consistent.", "Good. That’s evidence, not a guess."]}


func _partner_remark() -> void:
	var g = _game()
	if g == null or partner == null or randf() > 0.7:
		return
	var lines: Array = REMARKS.get(g.partner(), [])
	if not lines.is_empty():
		say_partner(lines[randi() % lines.size()])


func _clue_cards(notes: Array) -> void:
	for n in notes:
		card_queue.append(str(n))
	if not card_busy:
		_next_card()


func _next_card() -> void:
	if card_queue.is_empty():
		card_busy = false
		return
	card_busy = true
	var text: String = card_queue.pop_front()
	var UI = load("res://scripts/ui.gd")
	var root: Control = ui.get_child(0)
	var view := get_viewport().get_visible_rect().size
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UI.parchment_style())
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	card.add_child(col)
	var head := Label.new()
	head.text = "✎  Written in your notebook"
	head.add_theme_font_override("font", UI.serif_bold())
	head.add_theme_font_size_override("font_size", 22)
	head.add_theme_color_override("font_color", Color("7a3b12"))
	col.add_child(head)
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(620, 0)
	body.add_theme_font_size_override("font_size", 22)
	body.add_theme_color_override("font_color", Color("2e2112"))
	col.add_child(body)
	root.add_child(card)
	card.reset_size()
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null:
		a.play("clue", 0.7)
	var rest := Vector2(view.x / 2.0 - card.size.x / 2.0, 120)
	card.position = rest + Vector2(0, -60)
	card.modulate.a = 0.0
	card.pivot_offset = card.size / 2.0
	var hold := 2.2 + text.length() * 0.028
	var tw := create_tween()
	tw.tween_property(card, "position", rest, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(card, "modulate:a", 1.0, 0.2)
	tw.tween_interval(hold)
	# Then it is tucked away into the notebook, bottom right.
	tw.tween_property(card, "position", Vector2(view.x - 330, view.y - 190) - card.size / 2.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(card, "scale", Vector2(0.12, 0.12), 0.45)
	tw.parallel().tween_property(card, "modulate:a", 0.3, 0.45)
	tw.tween_callback(func():
		card.queue_free()
		_next_card())


func _stamp(text: String, colour: Color) -> void:
	## A rubber stamp across the middle of the screen.
	var UI = load("res://scripts/ui.gd")
	var root: Control = ui.get_child(0)
	var view := get_viewport().get_visible_rect().size
	var l := PanelContainer.new()
	l.add_theme_stylebox_override("panel", UI.stamp_style(colour))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var word := Label.new()
	word.text = text
	word.add_theme_font_override("font", UI.serif_bold())
	word.add_theme_font_size_override("font_size", 92)
	word.add_theme_color_override("font_color", colour)
	word.add_theme_color_override("font_outline_color", Color(0.98, 0.93, 0.8, 0.55))
	word.add_theme_constant_override("outline_size", 8)
	l.add_child(word)
	root.add_child(l)
	l.reset_size()
	l.pivot_offset = l.size / 2.0
	l.position = view / 2.0 - l.size / 2.0 - Vector2(0, 120)
	l.rotation = -0.09
	l.scale = Vector2(2.4, 2.4)
	l.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(l, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)


func _gain(text: String, colour: Color, delay: float) -> void:
	## "+10 merit" rising off your head.
	var root: Control = ui.get_child(0)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.modulate.a = 0.0
	root.add_child(l)
	l.reset_size()
	var at: Vector2 = get_viewport().get_canvas_transform() * (player.position + Vector2(0, -90)) - Vector2(l.size.x / 2.0, 0)
	l.position = at
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(l, "modulate:a", 1.0, 0.15)
	tw.parallel().tween_property(l, "position:y", at.y - 90, 1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


func show_case_here() -> void:
	## The Bridge case on the street: with one thing to do here, do it; a real
	## decision gets a short list, and nothing else does.
	var here := to_cell(player.position)
	var acts: Array = bridge.actions_at(here, 4.2).filter(func(x): return x[0] != "alarm")
	if acts.size() == 1:
		_case_act(acts[0][0])
		return
	if acts.is_empty():
		return
	_bridge_choice(acts)


var spot_choice := {}      # things to do here, laid out in the street: walk up to one


func _bridge_choice(acts: Array) -> void:
	## A real decision: one small box near the bottom of the screen, numbered, with nothing floating over the
	## street (Mark's play test, 10 December: the words over the cobbles were hard to read and crowded the view).
	_end_spot_choice()
	var box := PanelContainer.new()
	box.name = "choice-box"
	box.add_theme_stylebox_override("panel", load("res://scripts/ui.gd").bubble_style())
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	box.add_child(col)
	var head := Label.new()
	head.text = "What will you do?"
	head.add_theme_font_size_override("font_size", 20)
	head.add_theme_color_override("font_color", Color("6b5434"))
	col.add_child(head)
	var targets: Array = []
	for i in acts.size():
		var b := Button.new()
		b.text = "%d   %s" % [i + 1, str(acts[i][1])]
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size", 22)
		for key in ["font_color", "font_focus_color"]:
			b.add_theme_color_override(key, Color("3a2a16"))
		b.add_theme_color_override("font_hover_color", Color("8a3a12"))
		b.add_theme_color_override("font_pressed_color", Color("8a3a12"))
		var id := str(acts[i][0])
		b.pressed.connect(func():
			_end_spot_choice()
			_case_act(id))
		col.add_child(b)
		targets.append({"id": id})
	ui.get_child(0).add_child(box)
	box.reset_size()
	var view := get_viewport_rect().size
	box.position = Vector2((view.x - box.size.x) / 2.0, view.y - box.size.y - 150.0)
	spot_choice = {"targets": targets, "at": player.position, "box": box}


func _end_spot_choice() -> void:
	var box = spot_choice.get("box")
	if box != null and is_instance_valid(box):
		box.queue_free()
	spot_choice = {}


func _tick_spot_choice(delta: float) -> void:
	if spot_choice.is_empty() or talking():
		return
	var moving: bool = player.position.distance_to(spot_choice.get("last", player.position)) > 0.4
	spot_choice["last"] = player.position
	# The number keys pick one straight off.
	for i in (spot_choice["targets"] as Array).size():
		if Input.is_key_pressed(KEY_1 + i) and not _busy():
			var pick: String = spot_choice["targets"][i]["id"]
			_end_spot_choice()
			_case_act(pick)
			return
	# Wander off and the offer is withdrawn; come back and it is made again.
	if player.position.distance_to(spot_choice["at"]) > 420.0:
		_end_spot_choice()


func _case_act(id: String) -> void:
	_end_spot_choice()
	if id == "collar":
		# Save both the street position and the fight entry state in the same write below.
		var cell := to_cell(player.position)
		_game().state["where"] = {"area": area, "cell": [cell.x, cell.y]}
	var r: Dictionary = bridge.act(id)
	var a = get_tree().root.get_node_or_null("Audio")
	if r.has("fight"):
		if panel != null:
			panel.visible = false
		fight_requested.emit(r["fight"])
		return
	if id == "paid" and runner != null:
		runner.queue_free()      # questioned and sent on his way
		runner = null
	if id == "chase":
		if panel != null:
			panel.visible = false
		_start_chase()
		var F = load("res://scripts/footnotes.gd")
		F.show(ui.get_child(0), F.for_event(get_tree().root.get_node("Game"), "chase", true), null)
		return
	if a != null and r.get("text", "") != "":
		a.play("clue", 0.7)
	_case_result(r, "notice-bridge" if id == "notice" else "")


var compare_box: Control = null     # two documents side by side, open over the street


func open_picture(path: String) -> void:
	## One piece of evidence held up to look at (the long coat's takings book). Click, E or Esc puts it away.
	if not ResourceLoader.exists(path):
		return
	var top := CanvasLayer.new()
	top.layer = 6
	add_child(top)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.add_child(shade)
	var pic := TextureRect.new()
	pic.texture = load(path)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pic.offset_left = 160; pic.offset_right = -160; pic.offset_top = 90; pic.offset_bottom = -110
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(pic)
	var hint := Label.new()
	hint.text = "Click, %s or %s to put it away" % [_k("interact"), _k("leave")]
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_color", Color("e2c98f"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -80; hint.offset_bottom = -40
	top.add_child(hint)
	compare_box = shade      # the street waits while you look (see _busy)
	ui.visible = false
	var close := func():
		if is_instance_valid(top):
			compare_box = null
			ui.visible = true
			top.queue_free()
	shade.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: close.call())
	shade.set_meta("close", close)


func open_compare(which: String) -> void:
	## Two documents side by side, on their own layer above the street's buttons (like the notebook).
	var top := CanvasLayer.new()
	top.layer = 6
	add_child(top)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(holder)
	compare_box = load("res://scripts/compare.gd").open(holder, _game(), which)
	ui.visible = false      # the street's plates would show through behind its title
	compare_box.tree_exited.connect(func():
		compare_box = null
		ui.visible = true
		top.queue_free())


func _case_result(r: Dictionary, then_compare := "") -> void:
	if panel != null:
		panel.visible = false
	var after := func():
		if then_compare != "":
			open_compare(then_compare)
			return
		# "The lad bolts west": and he does, the moment the carter has said so (play test, 13 Dec).
		var bs = bridge.state()
		if bs != null and str(bs.get("status", "")) == "prologue" and str(bs.get("stage", "")) == "chase":
			_case_act("chase")
			return
		var here_acts: Array = bridge.actions_at(to_cell(player.position)).filter(func(x): return x[0] != "alarm")
		if here_acts.size() >= 2:
			_bridge_choice(here_acts)
	var who := str(r.get("speaker", ""))
	var node = null
	for id in case_figs:
		if is_instance_valid(case_figs[id]) and who.to_lower().contains(str(id)):
			node = case_figs[id]
	talk(who, _brief({"text": str(r.get("text", ""))}), node, after)


func _lad_running() -> bool:
	return runner != null and not runner_route.is_empty()


func _make_lookout(at: Vector2) -> void:
	## The lad in the flat cap, as a figure on the street that can run or stand.
	var lk: Dictionary = load("res://scripts/cast.gd").sheet("combat", "opening-lookout")
	var info := {"id": "opening-lookout", "cell": lk["cell"], "foot": lk["foot"], "visible": lk["visible"], "height": 56.0}
	var tex_path: String = lk["path"]
	var frames := SpriteFrames.new()
	var tex: Texture2D = load(tex_path)
	for anim in [["idle", 0, 5.0], ["walk", 1, 14.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var atl := AtlasTexture.new()
			atl.atlas = tex
			atl.region = Rect2(c * 320, anim[1] * 448, 320, 448)
			frames.add_frame(anim[0], atl)
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = frames
	spr.centered = false
	spr.offset = -(info["foot"] as Vector2)
	spr.scale = Vector2.ONE * (56.0 / float(info["visible"]))
	spr.play("walk")
	runner = Node2D.new()
	runner.add_child(spr)
	runner.position = at
	actors.add_child(runner)


func _restore_lookout() -> void:
	## Back on the streets after the chase began (a door, or a saved game): the lad is where he stopped,
	## or in the yard if he was still running, and that is where he can be collared.
	## Before the chase he is standing by the bridge rail, watching the carts, so the carter's "that lad by the
	## rail!" points at somebody. After the fight he stays where you caught him until you have asked him why.
	if runner != null or bridge == null or not bridge.in_progress():
		return
	var st = _game().state.get("bridge", {})
	var stage := str(st.get("stage", ""))
	var standing := stage in ["robbery", "chase"]
	if not (standing or stage in ["cornered", "collar"] or (stage == "fought" and st.get("lookout") != "escaped")):
		return
	var cell: Vector2i = bridge.STOPS["bridge"] + Vector2i(-2, -1) if standing else bridge.STOPS["alley"]
	var saved = st.get("lookout_at")
	if not standing and saved is Array and saved.size() == 2:
		cell = Vector2i(int(saved[0]), int(saved[1]))
	cell = _near_walkable(cell)
	# Never stood where a house hides him (play test, 13 Dec: behind the tea rooms, he looked gone).
	cell = _in_view_near(cell)
	_make_lookout(to_world(cell))
	runner_route = []
	bridge.chasing = false
	bridge.lookout_at = cell
	(runner.get_child(0) as AnimatedSprite2D).play("idle")


func _in_view_near(cell: Vector2i, reach := 5) -> Vector2i:
	## The nearest walkable square where a person can be seen: no house drawn over them.
	if walkable.has(cell) and not _spot_covered(to_world(cell)) and not _spot_covered(to_world(cell + Vector2i(-1, -1))):
		return cell
	var best := cell
	var best_d := 1e9
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var c2: Vector2i = cell + Vector2i(dx, dy)
			if walkable.has(c2) and not _spot_covered(to_world(c2)) and not _spot_covered(to_world(c2 + Vector2i(-1, -1))):
				var d2: float = Vector2(dx, dy).length()
				if d2 < best_d:
					best_d = d2
					best = c2
	return best


func _start_chase() -> void:
	## The lookout bolts from the bridge to a dead-end yard; follow him.
	if runner == null:
		_make_lookout(to_world(bridge.STOPS["bridge"] + Vector2i(-2, -1)))
	(runner.get_child(0) as AnimatedSprite2D).play("walk")
	_game().state["bridge"].erase("lookout_at")
	# He does not make straight for the yard (that was over in two seconds): he leads you round the houses.
	runner_route = []
	var at := to_cell(runner.position)
	for via in (bridge.CHASE_VIA as Array) + [bridge.STOPS["alley"]]:
		var leg: Array = pathfind(at, via)
		if leg.is_empty():
			continue        # no way to that corner from here: cut it out and carry on
		runner_route.append_array(leg)
		at = via
	bridge.chasing = not runner_route.is_empty()
	bridge.lookout_at = null
	runner_time = 0.0


func _move_runner(delta: float) -> void:
	if runner == null:
		return
	var spr: AnimatedSprite2D = runner.get_child(0)
	if runner_route.is_empty():
		if bridge.chasing:
			bridge.chasing = false
			bridge.lookout_at = to_cell(runner.position)    # cornered: in the yard, or wherever you headed him off
			_game().state["bridge"]["lookout_at"] = [bridge.lookout_at.x, bridge.lookout_at.y]
		spr.play("idle")
		spr.flip_h = (player.position.x > runner.position.x) != bool(spr.get_meta("faces_right", false))
		return
	# He is quicker than your walk and slower than your run, puts on a spurt if you get close, and
	# hangs about at the next corner if you fall right behind (it is your first day; he can't be lost).
	var gap := runner.position.distance_to(player.position)
	runner_time += delta
	if gap < 46.0 and runner_time > 1.5:
		runner_route.clear()    # you cut the corner and he ran straight into you
		return
	if gap > 420:
		spr.play("idle")
		return
	var target: Vector2 = runner_route[0]
	var to_go := target - runner.position
	var step := (RUNNER_SPURT * 1.2 if gap < 90.0 else (RUNNER_SPURT if gap < 170.0 else RUNNER_PACE)) * delta
	if to_go.length() <= step:
		runner.position = target
		runner_route.pop_front()
	else:
		runner.position += to_go.normalized() * step
		spr.flip_h = (to_go.x > 0) != bool(spr.get_meta("faces_right", false))
	spr.play("walk")


func _add_partner() -> void:
	## Your partner follows you about.
	var g = get_tree().root.get_node_or_null("Game")
	var id: String = g.partner() if g != null else "nobby"
	var info: Dictionary = load("res://scripts/partners.gd").LIST[id]
	var frames := SpriteFrames.new()
	var tex: Texture2D = load(info["sheet"])
	var cell: Vector2i = info["cell"]
	for anim in [["idle", 0, 5.0], ["walk", 1, 10.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(c * cell.x, anim[1] * cell.y, cell.x, cell.y)
			frames.add_frame(anim[0], at)
	partner_sprite = AnimatedSprite2D.new()
	partner_sprite.sprite_frames = frames
	partner_sprite.centered = false
	partner_sprite.offset = -(info["foot"] as Vector2)
	partner_sprite.scale = Vector2.ONE * (HUMAN * float(info["scale"]) / float(info["visible"]))
	partner_sprite.play("idle")
	partner = Node2D.new()
	partner.add_child(partner_sprite)
	partner.position = player.position + Vector2(-30, -10)
	actors.add_child(partner)


var _partner_rest := 0.0


func _move_partner(delta: float) -> void:
	## Your partner keeps step a pace behind: one steady walk while you walk, not a string of little dashes.
	var to_go := player.position + Vector2(-34, -12) - partner.position
	var far := to_go.length()
	if far > 320.0:
		partner.position = player.position + Vector2(-34, -12)     # left well behind (a door, a chase): catch up
		return
	# Close the gap at a pace that eases off as it closes, so the feet never stop and start.
	var pace := clampf((far - 6.0) * 5.0, 0.0, SPEED * RUN * 1.1)
	var moved := 0.0
	if far > 8.0 and pace > 1.0:
		var step := minf(far - 6.0, pace * delta)
		var next := partner.position + to_go.normalized() * step
		if not can_stand(next) and far <= 140.0:
			# A wall in the way of his usual place: fall in directly behind you instead.
			var back: Vector2 = player.position - partner.position
			next = partner.position + back.normalized() * minf(step, maxf(0.0, back.length() - 22.0))
		if can_stand(next) or far > 140.0:
			moved = partner.position.distance_to(next)
			partner.position = next
	var speed := moved / maxf(delta, 0.0001)
	if speed > 28.0:
		_partner_rest = 0.0
		if absf(to_go.x) > 2.0:
			partner_sprite.flip_h = to_go.x > 0
		if partner_sprite.animation != "walk":
			partner_sprite.play("walk")
		# Feet keep time with the ground covered.
		partner_sprite.speed_scale = clampf(speed / 150.0, 0.55, 1.9)
	else:
		_partner_rest += delta
		if _partner_rest > 0.4 and partner_sprite.animation != "idle":
			partner_sprite.speed_scale = 1.0
			partner_sprite.play("idle")


# ---------------------------------------------------------------- the people of the Bridge case

var case_figs := {}
var case_figs_timer := 0.0
const CASE_FIGS := {
	"carter": ["res://assets/people/opening-carter.webp", "bridge", Vector2i(1, -2), 103.0],
	"clerk": ["res://assets/people/opening-clerk.webp", "clerk", Vector2i(1, -1), 103.0],
	"collector": ["res://assets/fighters/opening-collector.webp", "bridge", Vector2i(-2, 1), 100.0],
	"hobb": ["res://assets/fighters/opening-hobb.webp", "bridge", Vector2i(-3, 0), 99.0],
}


func _case_people(delta: float) -> void:
	## The carter, the clerk, the collector and Hobb stand where the case puts them.
	case_figs_timer -= delta
	if case_figs_timer > 0.0 or bridge == null:
		return
	case_figs_timer = 0.5
	_restore_lookout()
	var want := {}
	if bridge.in_progress():
		var acts: Array = bridge.page()["actions"].map(func(a): return a[0])
		var stage := str(_game().state["bridge"].get("stage", ""))
		if stage != "alarm":
			want["clerk"] = true
		want["carter"] = true
		if acts.has("collector") or acts.has("order") or acts.has("confront") or acts.has("arrest"):
			want["collector"] = true
		if acts.has("confront") or acts.has("arrest") or acts.has("reopen") or acts.has("repay"):
			want["hobb"] = true
	for id in CASE_FIGS:
		if want.has(id) and not walkable.has(_near_walkable(bridge.STOPS[CASE_FIGS[id][1]] + CASE_FIGS[id][2])):
			want.erase(id)
		if want.has(id) and not case_figs.has(id):
			var f: Array = CASE_FIGS[id]
			var fig := _figure(f[0], Vector2i(128, 160), Vector2(64, 152), f[3], 57.0)
			# In plain view, not behind a house (play test, 13 Dec: the dispatch clerk was an empty ring).
			fig.position = to_world(_in_view_near(_near_walkable(bridge.STOPS[f[1]] + f[2]), 3))
			(fig.get_child(0) as AnimatedSprite2D).flip_h = true
			case_figs[id] = fig
		elif not want.has(id) and case_figs.has(id):
			if is_instance_valid(case_figs[id]):
				case_figs[id].queue_free()
			case_figs.erase(id)
	# The closure notice is pinned up on the bridge until it comes down, so there is something to look at
	# where the gold arrow points (play test, 10 December: the red line led to an empty spot).
	var bst = _game().state.get("bridge")
	# Up from the start, not only after the chase, and notice-board size, not a billboard (play test, 13 Dec).
	var notice_up: bool = bst != null and str(bst.get("status", "")) in ["prologue", "active"] and not bst.get("reopened", false)
	if notice_up and not case_figs.has("prop-notice"):
		var nb := _prop("evidence", 2, 0.22)
		nb.position = to_world(_near_walkable(bridge.STOPS["bridge"])) + Vector2(-6, 2)
		case_figs["prop-notice"] = nb
	elif not notice_up and case_figs.has("prop-notice"):
		if is_instance_valid(case_figs["prop-notice"]):
			case_figs["prop-notice"].queue_free()
		case_figs.erase("prop-notice")
	# The carter's cart stands by him for as long as he does (art-review/opening-props-v1).
	if case_figs.has("carter") and not case_figs.has("prop-wagon") and ResourceLoader.exists("res://assets/props/robbed-cart.webp"):
		var cart := Node2D.new()
		var pic := Sprite2D.new()
		pic.texture = load("res://assets/props/robbed-cart.webp")
		pic.centered = false
		pic.offset = -Vector2(256, 330)
		pic.scale = Vector2.ONE * (HUMAN / 150.0)
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		cart.add_child(pic)
		cart.position = (case_figs["carter"] as Node2D).position + Vector2(62, -4)
		actors.add_child(cart)
		case_figs["prop-wagon"] = cart
	elif not case_figs.has("carter") and case_figs.has("prop-wagon"):
		if is_instance_valid(case_figs["prop-wagon"]):
			case_figs["prop-wagon"].queue_free()
		case_figs.erase("prop-wagon")


# ---------------------------------------------------------------- city life: errands, greetings, the sound of the street

const MOODS := {"shades": "rough", "d06": "rough", "d16": "rough", "d04": "rough", "d10": "rough", "d03": "rough",
	"centre": "grand", "d01": "grand", "d09": "grand", "d08": "grand", "east": "grand", "d18": "grand"}
## Where folk go at each time of day (matched against door names).
const ERRANDS := {"morning": ["market", "provision", "baker", "butcher", "shop", "stationer", "cobbler", "post office"],
	"day": ["shop", "guild", "workshop", "smith", "bank", "post office", "pawn", "book", "university", "temple"],
	"evening": ["drum", "tavern", "inn", "curry", "opera"], "night": ["lodging"]}
const GREETINGS := {
	"plain": ["Morning, officer.", "Officer.", "All quiet, is it?", "Mind how you go.", "Keeping us safe, I see."],
	"rough": ["Wasn’t me.", "Never saw a thing.", "Bit far from the Yard, aren’t you?", "Watch your purse, copper. Oh. You are the Watch.", "…"],
	"grand": ["Good day, constable.", "About time we saw a uniform on this street.", "Carry on, officer.", "I pay my taxes, you know.", "Do something about the carts, would you?"],
	"night": ["Late for it, officer.", "Evening.", "Just going home. Honest.", "You gave me a turn, looming like that."],
	"ranked": ["Evening, Corporal.", "That’s the one who’s always in the paper.", "Morning, Constable. Nice to see a proper one."],
	"famous": ["Saw you in the Times. Brass Bridge, wasn’t it?", "You’re the one from the bridge!", "The Inquirer says you’re a menace. I say good."]}
var life_timer := 0.0
var step_in := 0.0
var greet_cool := 4.0
var _time_shown := ""


func mood() -> String:
	return MOODS.get(area, "plain")


func _time_of_day() -> String:
	var h := fmod(_clock() / 60.0, 24.0)
	if h >= 6.0 and h < 11.0:
		return "morning"
	if h >= 11.0 and h < 17.0:
		return "day"
	if h >= 17.0 and h < 22.0:
		return "evening"
	return "night"


func _errand_for(p: Dictionary):
	## Somewhere this person has a reason to go just now, or null to just wander.
	var tod := _time_of_day()
	if randf() > (0.5 if tod == "night" else 0.45):
		return null
	var here := to_cell((p["node"] as Node2D).position)
	var picks: Array = []
	for d in doors:
		if d.get("exit", false):
			continue
		var n := str(d["name"]).to_lower()
		for word in ERRANDS[tod]:
			if n.contains(word):
				var c := Vector2i(d["cell"][0], d["cell"][1])
				if Vector2(c - here).length() < 40.0 and _same_piece(_near_walkable(here), c):
					picks.append(c)
				break
	if picks.is_empty():
		return null
	p["home_for_night"] = tod == "night"
	return picks[randi() % picks.size()]


func _city_life(delta: float) -> void:
	# Your own boots on the cobbles.
	if player_sprite.animation == "walk":
		step_in -= delta * (RUN if Input.is_action_pressed("run") else 1.0)
		if step_in <= 0.0:
			step_in = 0.36
			var a = get_tree().root.get_node_or_null("Audio")
			if a != null:
				a.play("step", 0.22)
	_doorway_word()
	# People who notice the uniform.
	greet_cool -= delta
	if greet_cool <= 0.0 and (not _busy()):
		for p in people:
			var node: Node2D = p["node"]
			if not node.visible or p.get("talking", 0.0) > 0.0 or p.get("greeted", 0.0) > Time.get_ticks_msec() / 1000.0:
				continue
			if node.position.distance_to(player.position) < 64.0:
				p["greeted"] = Time.get_ticks_msec() / 1000.0 + 90.0
				greet_cool = randf_range(7.0, 14.0)
				if randf() < 0.6:
					_greet(p)
				break
	life_timer -= delta
	if life_timer > 0.0:
		return
	life_timer = 0.5
	# The sound of where you are: street, crowd, river; quieter after dark.
	var near := 0
	for p in people:
		if (p["node"] as Node2D).visible and (p["node"] as Node2D).position.distance_to(player.position) < 420.0:
			near += 1
	near += carts.size()
	var water := 0.0
	for d in doors:
		var n := str(d["name"]).to_lower()
		if n.contains("quay") or n.contains("dock") or n.contains("net") or n.contains("chandler") or n.contains("bridge"):
			var dist := to_world(Vector2i(d["cell"][0], d["cell"][1])).distance_to(player.position)
			water = maxf(water, clampf(1.0 - dist / 900.0, 0.0, 1.0))
	if bridge != null:
		water = maxf(water, clampf(1.0 - to_world(bridge.STOPS["bridge"]).distance_to(player.position) / 700.0, 0.0, 1.0))
	var quiet := 1.0 - 0.65 * night_amount()
	# The street you are on has its own sound: market streets hum, the waterside laps.
	if ["Sator Square", "Short Street", "The Cattle Market", "Street of Small Gods", "Cheapside", "Treacle Mine Road", "Gleam Street"].has(street):
		near += 4
	if ["The Docks", "Wharfinger Street", "Dimwell Street"].has(street):
		water = maxf(water, 0.75)
	var a2 = get_tree().root.get_node_or_null("Audio")
	if a2 != null and a2.has_method("ambience"):
		# ...and the rain, when it rains (15 Dec: the rain sound was never played).
		var wet: float = street_life.rain if is_instance_valid(street_life) else 0.0
		var hour := _clock() / 60.0
		var day := 1.0 - night_amount()
		var market := 0.0
		if ["Sator Square", "The Cattle Market", "Cheapside", "Short Street"].has(street) or _near_door(["market"], 700.0) > 0.0:
			market = maxf(0.6, _near_door(["market"], 700.0)) * day
		# The living city (#534): birds at first light, the market by day, the pub after dark, the smithy, the
		# clacks overhead, the thick Ankh, and the quiet of the small hours.
		a2.ambience({"city": 0.32 * quiet, "crowd": clampf(near / 9.0, 0.0, 1.0) * 0.3 * quiet * (1.0 - 0.6 * market),
			"water": water * 0.25, "river": water * 0.4, "rain": clampf(wet, 0.0, 1.0) * 0.5,
			"dawn": (0.45 if hour >= 5.0 and hour < 8.5 else 0.0) * (1.0 - clampf(wet, 0.0, 1.0)),
			"market": market * 0.4,
			"pub": _near_door(PUBS, 420.0) * (0.25 + 0.3 * night_amount()),
			"smithy": _near_door(["smithy", "forge", "ironwork", "burleigh"], 380.0) * 0.4 * day,
			"clacks": _near_door(["clacks"], 650.0) * 0.4,
			"night": 0.35 * clampf((night_amount() - 0.5) * 2.0, 0.0, 1.0)})
		_city_calls(a2, hour, day, market)


const PUBS := ["mended drum", "the bucket", "biers", "troll's head", "butcher's eagle", "singing hippos", "stab in the back", "coaching inn", "gin shop"]
var _calls := {"cry": 12.0, "dog": 30.0, "drunk": 60.0, "ravens": 20.0}
var _bell_hour := -1
var _carts_heard := {}


func _near_door(words: Array, reach: float) -> float:
	## How close the nearest door whose name has one of these words is: 1 on the step, 0 at reach or beyond.
	var best := 0.0
	for d in doors:
		var n := str(d["name"]).to_lower()
		for w in words:
			if n.contains(w):
				var dist := to_world(Vector2i(int(d["cell"][0]), int(d["cell"][1]))).distance_to(player.position)
				best = maxf(best, clampf(1.0 - dist / reach, 0.0, 1.0))
				break
	return best


func _city_calls(a2: Node, hour: float, day: float, market: float) -> void:
	## Now and then, never on a beat (#543: sparse and staggered): a hawker, a dog, the hour bell, a cart going
	## by, the ravens over the Tower of Art, a drunk on his way home. Called every half second.
	if _busy():
		return
	for k in _calls:
		_calls[k] = float(_calls[k]) - 0.5
	var h := int(hour)
	if _bell_hour >= 0 and h != _bell_hour and h >= 6 and h <= 22:
		a2.play("bell", 0.8)
	_bell_hour = h
	if float(_calls["cry"]) <= 0.0:
		_calls["cry"] = randf_range(14.0, 40.0) * (0.6 if market > 0.0 else 1.0)
		if day > 0.5 and (market > 0.0 or randf() < 0.4):
			a2.play("street-cry", randf_range(0.6, 1.0))
	if float(_calls["dog"]) <= 0.0:
		_calls["dog"] = randf_range(25.0, 80.0)
		if randf() < 0.3 + 0.5 * (1.0 - day):
			a2.play("dog", randf_range(0.4, 0.9))
	if float(_calls["drunk"]) <= 0.0:
		_calls["drunk"] = randf_range(60.0, 150.0)
		if day < 0.4 and _near_door(PUBS, 900.0) > 0.0:
			a2.play("drunk", 0.7)
	if float(_calls["ravens"]) <= 0.0:
		_calls["ravens"] = randf_range(25.0, 60.0)
		if day > 0.3 and _near_door(["unseen university", "tower of art", "great hall", "library"], 1200.0) > 0.0:
			a2.play("ravens", 0.7)
	for c in carts:
		var node = c.get("node") if c is Dictionary else null
		if node == null or not is_instance_valid(node):
			continue
		var id := (node as Node).get_instance_id()
		if not _carts_heard.has(id) and (node as Node2D).position.distance_to(player.position) < 380.0:
			_carts_heard[id] = true
			a2.play("cart", 0.7)


func _doorway_word() -> void:
	## Mr Ledgsay has a word at his door as you pass, once after each story case (data: city-cases.json "doorway").
	var g = _game()
	if g == null or _busy() or not job.is_empty() or Engine.get_process_frames() % 20 != 0:
		return
	var here := to_cell(player.position)
	var st: Dictionary = g.state.get("story", {})
	for w in g.cases_data.get("doorway", []):
		if st.get("said-" + str(w["id"]), false) or not g.state["completed"].has(str(w["after"])):
			continue
		var pl = g.cases_data["places"].get(str(w["place"]))
		if pl == null or Vector2(here - Vector2i(int(pl["at"][0]), int(pl["at"][1]))).length() > 7.0:
			continue
		var text := str(w.get("text", ""))
		if w.has("byPetition"):
			text = str(w["byPetition"].get(str(st.get("petition", "none")), w["byPetition"]["none"]))
		st["said-" + str(w["id"])] = true
		g.state["story"] = st
		g.save_game()
		talk(str(w["speaker"]), text, null)
		return


func _remembered() -> Array:
	## The city remembers (#330): near where a filed case happened, what people say about it.
	var g = _game()
	var out: Array = []
	if g == null:
		return out
	var here := to_cell(player.position)
	for id in g.state["completed"]:
		var c = g.case_by_id(str(id))
		if c == null or not c.has("remember"):
			continue
		var pl = g.cases_data["places"].get(str(c["remember"]["place"]))
		if pl == null:
			continue
		if Vector2(here - Vector2i(int(pl["at"][0]), int(pl["at"][1]))).length() < 26.0:
			out.append(str(c["remember"]["line"]))
	return out


func _greet(p: Dictionary) -> void:
	var g = _game()
	var pool: Array = GREETINGS["night"] if night_amount() > 0.6 else GREETINGS[mood()]
	pool = pool.duplicate()
	if g != null:
		if g.rank_level() >= 1 and mood() != "rough":
			pool.append(GREETINGS["ranked"][mini(g.rank_level(), 2) % 3])
		var b = g.state.get("bridge")
		if b != null and b.get("status", "") == "filed" and randf() < 0.3:
			pool = GREETINGS["famous"]
		var heard := _remembered()
		if not heard.is_empty() and randf() < 0.5:
			pool = heard
	var node: Node2D = p["node"]
	(p["sprite"] as AnimatedSprite2D).flip_h = (player.position.x > node.position.x) != bool(p["info"].get("walk_right", false))
	p["talking"] = 2.2
	p["route"] = []
	var l := Label.new()
	l.text = "“%s”" % pool[randi() % pool.size()]
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color("fff4d6"))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.position = Vector2(-60, -HUMAN - 26)
	l.custom_minimum_size = Vector2(120, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 300
	node.add_child(l)
	var tw: Tween = l.create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


# ---------------------------------------------------------------- street life: cats, pigeons, beggars, children, stallholders

var critters: Array = []     # [{"kind", "node", "sprite", ...}]


func _wall_cells(near: Vector2i, reach: int) -> Array:
	## Street squares right up against a wall, within reach of a spot.
	var out: Array = []
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var c := near + Vector2i(dx, dy)
			if walkable.has(c) and (not walkable.has(c + Vector2i(-1, 0)) or not walkable.has(c + Vector2i(0, -1))) and walkable.has(c + Vector2i(1, 0)) and walkable.has(c + Vector2i(0, 1)):
				out.append(c)
	return out


func _add_critter(kind: String, sheet: String, cell: Vector2i, foot: Vector2, visible_px: float, height: float, at: Vector2i) -> Dictionary:
	var node := _figure("res://assets/people/%s.webp" % sheet, cell, foot, visible_px, height)
	node.position = to_world(at) + Vector2(randf_range(-8, 8), randf_range(-4, 4))
	var spr: AnimatedSprite2D = node.get_child(0)
	spr.frame = randi() % 6
	spr.flip_h = randi() % 2 == 0
	var c := {"kind": kind, "node": node, "sprite": spr, "cell": at, "route": [], "rest": 0.0}
	critters.append(c)
	return c


var life_home := Vector2(INF, INF)


func _refresh_street_life() -> void:
	## Cats, pigeons, the beggar and the stallholders belong to the streets round you: as you
	## walk on, the ones left far behind go and new ones are found ahead, out of sight.
	if life_home.x == INF:
		life_home = player.position
		return
	if player.position.distance_to(life_home) < 1300.0:
		return
	life_home = player.position
	for c in critters.duplicate():
		var n = c["node"]
		if not is_instance_valid(n) or (n as Node2D).position.distance_to(player.position) > 1000.0:
			if is_instance_valid(n):
				n.queue_free()
			critters.erase(c)
	_add_street_life(true)
	for k in carts.duplicate():
		var kn = k["node"]
		if is_instance_valid(kn) and (kn as Node2D).position.distance_to(player.position) > 2400.0:
			kn.queue_free()
			carts.erase(k)


func _add_street_life(ahead := false) -> void:
	var here := to_cell(player.position)
	var walls := _wall_cells(here, 26)
	if ahead:
		walls = walls.filter(func(c): return not _on_screen(to_world(c), 60.0))
	walls.shuffle()
	var m := mood()
	# A beggar on his usual corner (not on the smart streets), a cat or two, pigeons in the open.
	if m != "grand" and not walls.is_empty():
		_add_critter("beggar", "street-beggar", Vector2i(128, 160), Vector2(64, 152), 78.0, 40.0, walls.pop_back())
	for i in (2 if m == "rough" else 1):
		if not walls.is_empty():
			_add_critter("cat", "street-cat", Vector2i(64, 96), Vector2(32, 88), 35.0, 15.0, walls.pop_back())
	var open: Array = cart_cells.keys().filter(func(c): return Vector2(c - here).length() < 26.0 and Vector2(c - here).length() > 5.0 and not (ahead and _on_screen(to_world(c), 60.0)))
	open.shuffle()
	for i in mini(3, open.size()):
		_add_critter("pigeons", "street-pigeons", Vector2i(96, 128), Vector2(48, 120), 28.0, 13.0, open[i])
	# Stallholders call their wares outside markets and food shops, by day.
	if night_amount() < 0.5:
		for d in doors:
			var n := str(d["name"]).to_lower()
			if n.contains("market") or n.contains("provision") or n.contains("butcher") or n.contains("bakery"):
				var spot := _near_walkable(Vector2i(d["cell"][0], d["cell"][1]) + Vector2i(2, 1), 3)
				# Only the ones on the streets round you, one to a door, and never appearing while you look.
				if Vector2(spot - here).length() > 34.0 or (ahead and _on_screen(to_world(spot), 60.0)):
					continue
				if critters.any(func(c): return c["kind"] == "stallholder" and Vector2(c["cell"] - spot).length() < 3.0):
					continue
				_add_critter("stallholder", "street-stallholder", Vector2i(128, 160), Vector2(64, 152), 104.0, 56.0, spot)
	# Children playing chase (not after dark, not in the Shades).
	if night_amount() < 0.5 and m != "rough" and open.size() > 4:
		var kids := _add_critter("children", "street-children", Vector2i(96, 128), Vector2(48, 120), 64.0, 38.0, open[4])
		kids["rest"] = 2.0


func _move_street_life(delta: float) -> void:
	for c in critters.duplicate():
		var node: Node2D = c["node"]
		var spr: AnimatedSprite2D = c["sprite"]
		var gap := node.position.distance_to(player.position)
		match c["kind"]:
			"pigeons":
				# Scatter when you (or a cart) come close; back down somewhere else later.
				var scared := gap < 62.0
				for k in carts:
					if (k["node"] as Node2D).position.distance_to(node.position) < 70.0:
						scared = true
				if c.get("away", 0.0) > 0.0:
					c["away"] -= delta
					if c["away"] <= 0.0 and not _on_screen(node.position, 40.0):
						node.modulate.a = 1.0
						node.visible = true
						spr.offset.y = -120.0
						spr.play("idle")
				elif scared and spr.animation != "walk":
					spr.play("walk")
					c["up"] = 0.0
				elif spr.animation == "walk":
					c["up"] += delta
					spr.offset.y -= 70.0 * delta
					node.modulate.a = maxf(0.0, 1.0 - c["up"] / 0.9)
					if c["up"] > 0.9:
						node.visible = false
						c["away"] = randf_range(25.0, 50.0)
			"cat":
				if not (c["route"] as Array).is_empty():
					var to_go: Vector2 = c["route"][0] - node.position
					if to_go.length() <= 150.0 * delta:
						node.position = c["route"].pop_front()
					else:
						node.position += to_go.normalized() * 150.0 * delta
						spr.flip_h = (to_go.x > 0) != bool(spr.get_meta("faces_right", false))
					if (c["route"] as Array).is_empty():
						spr.play("idle")
				elif gap < 52.0:
					# Not waiting to be stroked by the Watch.
					var away: Vector2 = (node.position - player.position).normalized()
					var goal := _near_walkable(to_cell(node.position + away * 230.0), 5)
					c["route"] = pathfind(to_cell(node.position), goal)
					if not (c["route"] as Array).is_empty():
						spr.play("walk")
			"children":
				if not (c["route"] as Array).is_empty():
					var to_go2: Vector2 = c["route"][0] - node.position
					if to_go2.length() <= 120.0 * delta:
						node.position = c["route"].pop_front()
					else:
						node.position += to_go2.normalized() * 120.0 * delta
						spr.flip_h = (to_go2.x > 0) != bool(spr.get_meta("faces_right", false))
					if (c["route"] as Array).is_empty():
						spr.play("idle")
						c["rest"] = randf_range(2.0, 6.0)
				else:
					c["rest"] -= delta
					if c["rest"] <= 0.0:
						var home: Vector2i = c["cell"]
						var goal2 := _near_walkable(home + Vector2i(randi_range(-9, 9), randi_range(-9, 9)), 4)
						c["route"] = pathfind(to_cell(node.position), goal2)
						c["rest"] = 1.0
						if not (c["route"] as Array).is_empty():
							spr.play("walk")
			"stallholder":
				node.visible = night_amount() < 0.6
			_:
				pass


# ---------------------------------------------------------------- carts with somewhere to go

## Carts come in off the roads from the next district, deliver to places that
## take deliveries (markets, warehouses, bakers, taverns, workshops…), wait while
## they unload, then go on to another call or back out of the district.
var cart_cells := {}          # squares with room for a cart (street three squares wide)
var cart_stops: Array = []    # [{"cell", "name", "kind"}] places that take deliveries
var cart_gates: Array = []    # squares where a cart road carries on into the next district
var carts: Array = []
var cart_in := 3.0
var cart_data = null
const CART_HEADINGS := {Vector2i(1, 0): "down-right", Vector2i(-1, 0): "up-left", Vector2i(0, 1): "down-left", Vector2i(0, -1): "up-right"}
const CART_SPEED := 62.0
const CART_TRADES := [["drum", "ale"], ["tavern", "ale"], ["inn", "ale"], ["brew", "ale"], ["market", "market"], ["provision", "market"],
	["baker", "market"], ["butcher", "market"], ["warehouse", "goods"], ["store", "goods"], ["dock", "goods"], ["quay", "goods"],
	["chandler", "goods"], ["post office", "goods"], ["cooper", "trade"], ["smith", "trade"], ["ironmonger", "trade"], ["timber", "trade"],
	["joinery", "trade"], ["workshop", "trade"], ["rope", "trade"], ["mill", "trade"], ["cobbler", "trade"], ["guild", "goods"],
	["watch house", "goods"], ["palace", "goods"], ["bank", "goods"], ["mint", "goods"], ["opera", "goods"], ["university", "goods"],
	["pawn", "goods"], ["stationer", "goods"], ["curry", "market"]]
## Who drives what: draymen carry ale, hawkers work the markets, the dwarf does trade goods.
const CART_DRIVERS := {"ale": ["drayman"], "market": ["hawker", "carter-woman"], "goods": ["carter-woman", "drayman"], "trade": ["dwarf-tradesperson", "carter-woman"]}


func _find_cart_runs() -> void:
	cart_cells.clear()
	cart_stops.clear()
	cart_gates.clear()
	for c in walkable:
		var room := true
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			if not walkable.has(c + d):
				room = false
				break
		if room:
			cart_cells[c] = true
	if cart_cells.is_empty():
		return
	# Where they deliver.
	for d in doors:
		var name := str(d["name"]).to_lower()
		for t in CART_TRADES:
			if name.contains(t[0]):
				var at = _near_cart_cell(Vector2i(d["cell"][0], d["cell"][1]), 6)
				if at != null:
					cart_stops.append({"cell": at, "name": str(d["name"]), "kind": t[1], "door": Vector2i(d["cell"][0], d["cell"][1])})
				break
	cart_list = cart_cells.keys()
	if _cart_grid == null:
		_cart_grid = AStarGrid2D.new()
		_cart_grid.region = Rect2i(-8, -8, 336, 400)
		_cart_grid.cell_size = Vector2(1, 1)
		_cart_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		_cart_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
		_cart_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
		_cart_grid.update()
	_cart_grid.fill_solid_region(_cart_grid.region, true)
	for c in cart_list:
		_cart_grid.set_point_solid(c, false)


func _on_screen(world: Vector2, margin := 90.0) -> bool:
	var view := get_viewport_rect().size / camera.zoom
	var mid := camera.get_screen_center_position()
	return absf(world.x - mid.x) < view.x / 2.0 + margin and absf(world.y - mid.y) < view.y / 2.0 + margin


func _near_cart_cell(c: Vector2i, reach: int):
	var best = null
	var bd := INF
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			if cart_cells.has(c + Vector2i(dx, dy)) and dx * dx + dy * dy < bd:
				bd = dx * dx + dy * dy
				best = c + Vector2i(dx, dy)
	return best


var _cart_grid: AStarGrid2D
var cart_list: Array = []


func _cart_path(from: Vector2i, to: Vector2i) -> Array:
	## The way for a cart, keeping to streets with room for it.
	if from == to or not cart_cells.has(from) or not cart_cells.has(to) or _cart_grid == null:
		return []
	var cells: Array = _cart_grid.get_id_path(from, to)
	var out: Array = []
	for i in range(1, cells.size()):
		out.append(cells[i])
	return out


func _cart_edge_cell():
	## A wide street a good way off and out of your sight: where carts come from and go to.
	if cart_list.is_empty():
		return null
	for tries in 40:
		var c: Vector2i = cart_list[randi() % cart_list.size()]
		var w := to_world(c)
		var far := w.distance_to(player.position)
		if far > 900.0 and far < 1700.0 and not _on_screen(w, 140.0):
			return c
	return null


func _cart_next_leg(c: Dictionary) -> bool:
	## Give a cart its next call: another delivery of its kind, or home out of the district.
	var here: Vector2i = c["cell"]
	var choices: Array = []
	if c["calls"] > 0:
		for st in cart_stops:
			if st["kind"] == c["kind"] and st["cell"] != here and not c["been"].has(st["name"]) and Vector2(st["cell"] - here).length() < 60.0:
				choices.append(st)
	choices.shuffle()
	for st in choices:
		var way := _cart_path(here, st["cell"])
		if not way.is_empty():
			c["route"] = way
			c["calls"] -= 1
			c["been"].append(st["name"])
			c["going"] = st["name"]
			c["leaving"] = false
			return true
	for tries in 5:
		# Leave by a road that's out of your sight, so nothing vanishes in front of you.
		var g = _cart_edge_cell()
		if g == null or Vector2(g - here).length() < 10.0:
			continue
		var way := _cart_path(here, g)
		if not way.is_empty():
			c["route"] = way
			c["going"] = "out of the district"
			c["leaving"] = true
			return true
	return false


func _spawn_cart() -> void:
	if cart_list.is_empty():
		return
	if cart_data == null:
		cart_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/carts.json"))
	# In by a road you can't see just now.
	var from = _cart_edge_cell()
	if from != null:
		for other in carts:
			if (other["node"] as Node2D).position.distance_to(to_world(from)) < 240.0:
				from = null
				break
	if from == null:
		return
	var kinds := {}
	for st in cart_stops:
		kinds[st["kind"]] = true
	var kind: String = kinds.keys()[randi() % kinds.size()] if not kinds.is_empty() else "goods"
	var drivers: Array = CART_DRIVERS[kind]
	var id: String = drivers[randi() % drivers.size()]
	var frames := SpriteFrames.new()
	var tex: Texture2D = load("res://assets/carts/%s.webp" % id)
	var offsets := {}
	for step in CART_HEADINGS:
		var heading: String = CART_HEADINGS[step]
		var row: Dictionary = cart_data[id][heading]
		frames.add_animation(heading)
		frames.set_animation_speed(heading, 7.0)
		frames.set_animation_loop(heading, true)
		for f in row["frames"]:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(f[0], f[1], f[2], f[3])
			frames.add_frame(heading, at)
		offsets[heading] = -Vector2(row["anchor"][0], row["anchor"][1])
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = frames
	spr.centered = false
	# The driver is drawn sitting, about 50 px from cap to seat: at this size he comes out a little
	# over half the height of somebody standing in the street, as a seated man should.
	var k: float = HUMAN / 92.0
	spr.scale = Vector2(k, k)
	var node := Node2D.new()
	node.add_child(_ring(23.0, Color(0, 0, 0, 0.22)))
	node.add_child(spr)
	node.position = to_world(from)
	var cart := {"node": node, "sprite": spr, "offsets": offsets, "cell": from, "route": [], "kind": kind, "driver": id,
		"calls": 1 + randi() % 2, "been": [], "going": "", "leaving": false, "waited": 0.0, "unloading": 0.0, "heading": ""}
	if not _cart_next_leg(cart):
		node.queue_free()
		return
	actors.add_child(node)
	carts.append(cart)


func _move_carts(delta: float) -> void:
	if cart_cells.is_empty():
		return
	cart_in -= delta
	if cart_in <= 0.0:
		cart_in = randf_range(5.0, 11.0)
		if carts.size() < (2 if night_amount() > 0.6 else 4):
			_spawn_cart()
	for c in carts.duplicate():
		var node: Node2D = c["node"]
		var spr: AnimatedSprite2D = c["sprite"]
		if node.modulate.a < 1.0 and not c.get("gone", false):
			node.modulate.a = minf(1.0, node.modulate.a + delta * 2.0)
		if c["unloading"] > 0.0:
			# Stood at the door while the goods go in.
			c["unloading"] -= delta
			spr.pause()
			if c["unloading"] <= 0.0 and not _cart_next_leg(c):
				c["route"] = []
				c["leaving"] = true
			continue
		if c["route"].is_empty():
			if c["leaving"] and _on_screen(node.position):
				# You can see it: it doesn't vanish. It waits a moment, then finds another road out.
				c["leaving"] = false
				c["calls"] = 0
				c["unloading"] = 2.5
			elif c["leaving"]:
				c["gone"] = true
				node.queue_free()
				carts.erase(c)
			else:
				c["unloading"] = randf_range(7.0, 12.0)
				if c["kind"] == "goods":
					for st in cart_stops:
						if st["name"] == c["going"] and st.has("door"):
							_start_unloader(c, st["door"])
			continue
		var next: Vector2i = c["route"][0]
		var step: Vector2i = next - c["cell"]
		var heading: String = CART_HEADINGS.get(step, c["heading"])
		if heading != c["heading"] and heading != "":
			c["heading"] = heading
			spr.offset = c["offsets"][heading]
			spr.play(heading)
		var target := to_world(next)
		var to_go: Vector2 = target - node.position
		var dir := to_go.normalized()
		# Carters pull up for anyone in the road ahead, and for the cart in front.
		var blocked := false
		var others: Array = [player, partner]
		for o in carts:
			if o != c:
				others.append(o["node"])
		for who in others:
			var rel: Vector2 = (who as Node2D).position - node.position
			var ahead := rel.dot(dir)
			if ahead > 10.0 and ahead < 100.0 and absf(rel.dot(Vector2(-dir.y, dir.x))) < 36.0:
				blocked = true
		if blocked and c["waited"] < 6.0:
			c["waited"] += delta
			spr.pause()
			continue
		if not blocked:
			c["waited"] = maxf(0.0, c["waited"] - delta * 0.5)
		if not spr.is_playing():
			spr.play(c["heading"])
		var move := CART_SPEED * delta
		if to_go.length() <= move:
			node.position = target
			c["cell"] = next
			c["route"].pop_front()
		else:
			node.position += dir * move


# ---------------------------------------------------------------- the ravens of the Tower of Art (art #528)

const RAVEN_PERCH := Vector2(-1946.0, 5072.0)       # on a merlon of the front battlement (world)
const RAVEN_RING := Vector2(-1990.0, 4955.0)        # the middle of the circle they fly, above the top
var ravens: Array = []      # [{"sprite", "holder", "kind", "a", "speed", "rx", "ry", "t"}]


func _add_ravens(holder: Node2D) -> void:
	## One on the battlement, two going round and round the top. The far side of the circle is behind the stone.
	if not ResourceLoader.exists("res://assets/city/fx/tower-raven-flight.webp"):
		return
	var fly: Texture2D = load("res://assets/city/fx/tower-raven-flight.webp")
	var sit: Texture2D = load("res://assets/city/fx/tower-raven-perch.webp")
	var perch := Sprite2D.new()
	perch.texture = AtlasTexture.new()
	(perch.texture as AtlasTexture).atlas = sit
	(perch.texture as AtlasTexture).region = Rect2(0, 0, 112, 112)
	perch.centered = false
	perch.offset = -Vector2(68, 99)
	perch.scale = Vector2.ONE * 0.34
	perch.position = RAVEN_PERCH - holder.position
	holder.add_child(perch)
	ravens.append({"sprite": perch, "holder": holder, "kind": "perch", "sheet": sit, "t": randf() * 4.0})
	for i in 2:
		var b := Sprite2D.new()
		var at := AtlasTexture.new()
		at.atlas = fly
		at.region = Rect2(0, 0, 160, 160)
		b.texture = at
		b.centered = true
		b.offset = Vector2(80 - 78, 80 - 78)
		b.scale = Vector2.ONE * 0.46
		holder.add_child(b)
		ravens.append({"sprite": b, "holder": holder, "kind": "fly", "a": i * PI + randf() * 0.6, "speed": 0.42 + i * 0.07,
			"rx": 150.0 + i * 40.0, "ry": 48.0 + i * 14.0, "lift": float(i) * 26.0, "t": randf()})


func _tick_ravens(delta: float) -> void:
	for r in ravens.duplicate():
		var spr: Sprite2D = r["sprite"]
		if not is_instance_valid(spr):
			ravens.erase(r)
			continue
		r["t"] = float(r["t"]) + delta
		var at: AtlasTexture = spr.texture
		if r["kind"] == "perch":
			# Mostly still; now and then a dip of the head.
			at.region = Rect2(112 if fmod(float(r["t"]), 5.0) > 4.3 else 0, 0, 112, 112)
			continue
		# They go to roost after dark.
		spr.visible = night_amount() < 0.6
		r["a"] = float(r["a"]) + float(r["speed"]) * delta
		var a := float(r["a"])
		var holder: Node2D = r["holder"]
		var world := RAVEN_RING + Vector2(cos(a) * float(r["rx"]), sin(a) * float(r["ry"]) - float(r["lift"]) + sin(a * 2.3) * 8.0)
		spr.position = world - holder.position
		spr.flip_h = -sin(a) < 0.0      # going round anticlockwise on screen: facing the way it flies
		# Flap three beats, then a long glide.
		var beat := fmod(float(r["t"]), 2.4)
		var f := int(beat / 0.12) if beat < 0.6 else 5
		at.region = Rect2((f % 3) * 160, (f / 3) * 160, 160, 160)
		# Behind the tower on the far side of the circle, in front on the near side.
		var behind := sin(a) < 0.0
		var want := 0 if behind else holder.get_child_count() - 1
		if spr.get_index() != want:
			holder.move_child(spr, want)


# ---------------------------------------------------------------- small touches by the shops (art #530)
## A tray of pies set out at Cheapside, the scale dipping at the fishmonger's, a cow that won't be led past the
## Butcher's Eagle: one small thing at each of fifty shops, by its door, playing its few keys now and then.

var _touch_data: Array = []
var touches := {}            # id@stand -> {"sprite", "info", "t", "next"}
var _touch_scan := 0.0


func _tick_touches(delta: float) -> void:
	if _touch_data.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/small-touches.json"))
		_touch_data = d["touches"] if d is Dictionary else [null]
	_touch_scan -= delta
	if _touch_scan <= 0.0:
		_touch_scan = 1.0
		for t in _touch_data:
			if t == null:
				continue
			var cell := Vector2i(int(t["stand"][0]), int(t["stand"][1]))
			var key := "%s@%d,%d" % [t["id"], cell.x, cell.y]
			if touches.has(key) or _touch_skip.has(key) or not walkable.has(cell) or not ResourceLoader.exists(str(t["sheet"])):
				continue
			if to_world(cell).distance_to(player.position) > 1400.0:
				continue
			_add_touch(key, t, cell)
	for key in touches.keys():
		var e: Dictionary = touches[key]
		var spr: Sprite2D = e["sprite"]
		if not is_instance_valid(spr):
			touches.erase(key)
			continue
		var info: Dictionary = e["info"]
		if int(info["cels"]) < 2:
			continue
		e["t"] = float(e["t"]) + delta
		var t := float(e["t"])
		var at: AtlasTexture = spr.texture
		var cw := float(info["cell"][0])
		var col := 0
		if t >= float(e["next"]):
			var k := int((t - float(e["next"])) / 0.42)
			if k < 3:
				col = k + 1
			else:
				e["t"] = 0.0
				e["next"] = randf_range(5.0, 10.0)
		at.region = Rect2(col * cw, float(info["row"]) * float(info["cell"][1]), cw, float(info["cell"][1]))


var _touch_skip := {}


func _touch_wall(stand: Vector2i) -> Vector2:
	## The nearest shop door to where the touch stands: its spot on the building front.
	var best := Vector2.INF
	var best_d := 4.5
	for d in doors:
		if d.get("exit", false):
			continue
		var c := Vector2i(int(d["cell"][0]), int(d["cell"][1]))
		var dist := Vector2(c - stand).length()
		if dist < best_d:
			best_d = dist
			best = to_world(c)
	return best


func _add_touch(key: String, info: Dictionary, cell: Vector2i) -> void:
	var at := AtlasTexture.new()
	at.atlas = load(str(info["sheet"]))
	at.region = Rect2(0, float(info["row"]) * float(info["cell"][1]), float(info["cell"][0]), float(info["cell"][1]))
	var spr := Sprite2D.new()
	spr.texture = at
	spr.centered = false
	spr.offset = -Vector2(float(info["anchor"][0]), float(info["anchor"][1]))
	spr.scale = Vector2.ONE * (float(info["width"]) / maxf(8.0, float(info["opaque_w"])))
	var holder := Node2D.new()
	holder.add_child(spr)
	# By the door, a little towards the shop; things that hang go up at about the height of a shop sign.
	var base := to_world(cell) + Vector2(-10.0, -6.0)
	holder.position = base
	if info.get("hang", false):
		# Hung on the shop's own wall by its door, at about the height of a shop sign; not in mid-air
		# over the street. With no door near, it is left out rather than floating.
		var wall := _touch_wall(cell)
		if wall == Vector2.INF:
			holder.free()
			_touch_skip[key] = true
			return
		spr.position = wall - base + Vector2(0, -60.0)
	actors.add_child(holder)
	touches[key] = {"sprite": spr, "info": info, "t": 0.0, "next": randf_range(1.0, 8.0)}


# ---------------------------------------------------------------- a docker unloads the goods cart (art #529)

var unloaders: Array = []    # [{"cart", "node", "sprite", "sack", "from", "to", "t"}]
const UNLOAD_FOOT := Vector2(170, 425)


func _start_unloader(c: Dictionary, door_cell: Vector2i) -> void:
	## A goods cart pulled up at a warehouse, a quay or a chandler's: a docker carries a sack in.
	if not ResourceLoader.exists("res://assets/city/fx/wharfinger-docker-unload.webp"):
		return
	var node: Node2D = c["node"]
	if not _on_screen(node.position, 200.0):
		return
	var tex: Texture2D = load("res://assets/city/fx/wharfinger-docker-unload.webp")
	var spr := Sprite2D.new()
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(0, 0, 400, 448)
	spr.texture = at
	spr.centered = false
	spr.offset = -UNLOAD_FOOT
	spr.scale = Vector2.ONE * (HUMAN / 347.0)
	var holder := Node2D.new()
	holder.add_child(spr)
	# He starts at the tail of the cart and walks a short way towards the door with the sack.
	var door := to_world(door_cell)
	var side := (door - node.position)
	if side.length() < 1.0:
		side = Vector2(1, 0.5)
	var from := node.position + side.normalized() * 26.0
	var to := from + side.normalized() * minf(70.0, maxf(30.0, side.length() - 20.0))
	if not walkable.has(to_cell(to)):
		to = from + side.normalized() * 30.0
	holder.position = from
	holder.modulate.a = 0.0
	spr.flip_h = (to - from).x < 0.0
	actors.add_child(holder)
	unloaders.append({"cart": c, "node": holder, "sprite": spr, "sack": null, "from": from, "to": to, "t": 0.0})


func _tick_unloaders(delta: float) -> void:
	for u in unloaders.duplicate():
		var holder: Node2D = u["node"]
		if not is_instance_valid(holder):
			unloaders.erase(u)
			continue
		u["t"] = float(u["t"]) + delta
		var t := float(u["t"])
		var spr: Sprite2D = u["sprite"]
		var at: AtlasTexture = spr.texture
		var c: Dictionary = u["cart"]
		var f := 0
		if t < 0.7: f = 0                                  # reaches up for it
		elif t < 1.4: f = 1                                # takes the weight
		elif t < 3.4:                                      # carries it over
			f = 2 + int((t - 1.4) / 0.25) % 2
			holder.position = (u["from"] as Vector2).lerp(u["to"], (t - 1.4) / 2.0)
		elif t < 4.0: f = 4                                # puts it down
		else:
			f = 5
			if u["sack"] == null:
				var sack := Sprite2D.new()
				sack.texture = load("res://assets/city/fx/wharfinger-sack-setdown.webp")
				sack.centered = false
				sack.offset = -Vector2(96, 133)
				sack.scale = Vector2.ONE * (HUMAN / 347.0) * 0.9
				var sh := Node2D.new()
				sh.add_child(sack)
				sh.position = holder.position + Vector2(10.0 if not spr.flip_h else -10.0, 2.0)
				actors.add_child(sh)
				u["sack"] = sh
		at.region = Rect2((f % 3) * 400, (f / 3) * 448, 400, 448)
		holder.modulate.a = minf(1.0, holder.modulate.a + delta * 3.0)
		# When the cart moves off, he goes in and the sack is taken in after him.
		var done: bool = not carts.has(c) or float(c["unloading"]) <= 0.0
		if done or t > 30.0:
			holder.modulate.a -= delta * 2.5
			if u["sack"] != null:
				(u["sack"] as Node2D).modulate.a = holder.modulate.a
			if holder.modulate.a <= 0.0:
				if u["sack"] != null:
					(u["sack"] as Node).queue_free()
				holder.queue_free()
				unloaders.erase(u)


# ---------------------------------------------------------------- your partner talks as you walk

var chatter_in := 22.0
var chatter_said := 0
var bubble: PanelContainer
var bubble_left := 0.0


func _partner_chatter(delta: float) -> void:
	if bubble != null and bubble.visible:
		bubble_left -= delta
		var at: Vector2 = get_viewport().get_canvas_transform() * (partner.position + Vector2(0, -66))
		bubble.position = at - Vector2(bubble.size.x / 2.0, bubble.size.y)
		if bubble_left <= 0.0 or _busy():
			bubble.visible = false
		return
	if _busy() or runner != null:
		return
	chatter_in -= delta
	if chatter_in > 0.0:
		return
	chatter_in = randf_range(45.0, 80.0)
	var g = _game()
	var who: String = g.partner() if g != null else "nobby"
	var lines: Dictionary = load("res://scripts/partners.gd").CHATTER.get(who, {})
	if lines.is_empty():
		return
	var pool: Array = lines["any"].duplicate()
	if night_amount() > 0.6:
		pool += lines["night"] + lines["night"]
	if g != null and (g.active_case() != null or (bridge != null and bridge.in_progress())):
		pool += lines["case"]
	say_partner(pool[(chatter_said * 7 + randi() % 2) % pool.size()])
	chatter_said += 1


func say_partner(text: String) -> void:
	if bubble == null:
		bubble = PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.96, 0.91, 0.78, 0.96)
		sb.border_color = Color("3a2a16")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(12)
		bubble.add_theme_stylebox_override("panel", sb)
		bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(380, 0)
		l.add_theme_font_size_override("font_size", 21)
		l.add_theme_color_override("font_color", Color("2e2112"))
		bubble.add_child(l)
		ui.get_child(0).add_child(bubble)
		ui.get_child(0).move_child(bubble, 0)
	(bubble.get_child(0) as Label).text = "“%s”" % text
	bubble.size = Vector2.ZERO
	bubble.visible = true
	bubble_left = 4.0 + text.length() * 0.055


# ---------------------------------------------------------------- the lost child and his mam

var incident_figs: Array = []
## Incident figures that aren't ordinary street people: [cell, foot, visible px, height in city px].
const INCIDENT_EXTRAS := {"sausage-dog": [Vector2i(96, 128), Vector2(48, 120), 41.0, 19.0],
	"market-goose": [Vector2i(96, 128), Vector2(48, 120), 63.0, 25.0], "drayman": [Vector2i(128, 160), Vector2(64, 152), 110.0, 61.0]}
var lost_child: Node2D = null
var lost_mum: Node2D = null
var mum_route: Array = []


static var _right_ids := {}


static func _faces_right(sheet: String) -> bool:
	if _right_ids.is_empty():
		for q in load("res://scripts/street_people.gd").PEOPLE:
			_right_ids[str(q["id"])] = bool(q.get("walk_right", false))
	return bool(_right_ids.get(sheet.get_file().get_basename(), false))


func _figure(sheet: String, cell: Vector2i, foot: Vector2, visible_px: float, height: float) -> Node2D:
	## A street figure from a sheet: idle (row 0) and walk (row 1). The new painted
	## sheet is used instead whenever there is one of the same name.
	var swap = load("res://scripts/cast.gd").for_path(sheet)
	if swap != null:
		sheet = swap["path"]
		cell = swap["cell"]
		foot = swap["foot"]
		visible_px = swap["visible"]
	var frames := SpriteFrames.new()
	var tex: Texture2D = load(sheet)
	for anim in [["idle", 0, 5.0], ["walk", 1, 10.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(c * cell.x, anim[1] * cell.y, cell.x, cell.y)
			frames.add_frame(anim[0], at)
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = frames
	spr.centered = false
	spr.offset = -foot
	spr.scale = Vector2.ONE * (height / visible_px)
	spr.play("idle")
	# Sheets painted facing right (the street folk marked walk_right): turning to face someone flips the other way.
	spr.set_meta("faces_right", _faces_right(sheet))
	var n := Node2D.new()
	n.set_meta("walks", swap == null or bool(swap.get("walks", true)))
	n.add_child(spr)
	actors.add_child(n)
	return n


func _mum_comes() -> void:
	## His mam comes bustling up the street to him.
	lost_mum = _figure("res://assets/people/worried-mother.webp", Vector2i(128, 160), Vector2(64, 152), 98.0, 56.0)
	var target := to_cell(lost_child.position)
	var start := target
	for r in [8, 7, 6, 5, 4]:
		for d in [Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r)]:
			if walkable.has(target + d) and not pathfind(target + d, target).is_empty():
				start = target + d
				break
		if start != target:
			break
	lost_mum.position = to_world(start)
	mum_route = pathfind(start, target + Vector2i(1, 0) if walkable.has(target + Vector2i(1, 0)) else target)


func _move_lost(delta: float) -> void:
	if lost_mum == null or mum_route.is_empty():
		return
	var spr: AnimatedSprite2D = lost_mum.get_child(0)
	var to_go: Vector2 = mum_route[0] - lost_mum.position
	var step := 150.0 * delta
	if to_go.length() <= step:
		lost_mum.position = mum_route.pop_front()
	else:
		lost_mum.position += to_go.normalized() * step
		spr.flip_h = (to_go.x > 0) != bool(spr.get_meta("faces_right", false))
	spr.play("walk")
	if mum_route.is_empty():
		spr.play("idle")
		spr.flip_h = lost_child.position.x > lost_mum.position.x
		(lost_child.get_child(0) as AnimatedSprite2D).flip_h = lost_mum.position.x > lost_child.position.x
		_clear_lost(10.0)


func _later(secs: float, f: Callable) -> void:
	## Do something in a moment, unless the street is gone by then (you went indoors).
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = maxf(0.01, secs)
	add_child(t)
	t.timeout.connect(func():
		t.queue_free()
		f.call())
	t.start()


func _clear_lost(after: float) -> void:
	var child := lost_child
	var mum := lost_mum
	_later(after, func():
		for n in [child, mum]:
			if n != null and is_instance_valid(n):
				var tw: Tween = n.create_tween()
				tw.tween_property(n, "modulate:a", 0.0, 1.0)
				tw.tween_callback(n.queue_free)
		if lost_child == child:
			lost_child = null
			lost_mum = null)


# ---------------------------------------------------------------- incidents on the beat

func _maybe_incident() -> void:
	walked = 0.0
	since_incident = 0.0
	var g = get_tree().root.get_node_or_null("Game")
	if g == null:
		return
	var b = g.state.get("bridge")
	if b != null and b["status"] != "filed":
		return
	if incidents == null:
		incidents = load("res://scripts/incidents.gd").new(g)
	var night := night_amount() > 0.6
	var r: Dictionary = incidents.walk(night, mood())
	if not r["found"]:
		incidents.walk(night, mood())
		r = incidents.walk(night, mood())
		if not r["found"]:
			return
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null:
		a.play("whistle", 0.5)
	show_incident()


const INCIDENT_PROPS := {"cart": 0, "barrel": 1, "ladder": 2, "neighbours": 3, "hawker": 4}
const INCIDENT_FIGS := {"pickpocket": ["young-citizen", "townswoman"], "brawl": ["tavern-worker", "dwarf"], "cart": ["farmer"]}
var incident_stage := ""          # "" none · "far" seen up the street · "near" you are there
var incident_spot := Vector2i.ZERO
var action_bar: HBoxContainer
var action_ids: Array = []
var _keys_down := {}


func show_incident() -> void:
	## Something is going on up the street. Nothing stops you: walk over, or walk on.
	var a = incidents.active()
	var t: Dictionary = incidents.TYPES[a["type"]]
	if incident_figs.is_empty() and lost_child == null:
		var here := _near_walkable(to_cell(player.position))
		# Round a corner or up the street, out of sight: nothing pops up in front of you.
		var path: Array = []
		var found := false
		for want in [26, 32, 38, 22, 44]:
			for seed_text in ["a", "b", "c"]:
				var tryp: Array = _far_cell(here, want, str(a["type"]) + str(incidents.data()["done"]) + str(want) + seed_text)
				if tryp.is_empty():
					continue
				# Somewhere with room: a wide street or a square, not a back alley behind a roof.
				var open_at := -1
				for back in range(tryp.size() - 1, maxi(tryp.size() - 10, 3), -1):
					if _in_the_open(tryp[back]) and not _on_screen(to_world(tryp[back]), 90.0) \
							and not _spot_covered(to_world(tryp[back])) and not _spot_covered(to_world(tryp[back] + Vector2i(-1, -1))):
						open_at = back
						break
				if open_at < 0:
					if path.is_empty():
						path = tryp
					continue
				tryp = tryp.slice(0, open_at + 1)
				var end_at: Vector2 = to_world(tryp[tryp.size() - 1])
				if not _on_screen(end_at, 90.0):
					path = tryp
					found = true
					break
				# Failing that, the furthest there is.
				if path.is_empty() or end_at.distance_to(player.position) > to_world(path[path.size() - 1]).distance_to(player.position):
					path = tryp
			if found:
				break
		# Last of all: never behind a house. Step back along the way to the first square where
		# the people and their stall can be seen.
		for back in range(path.size() - 1, 0, -1):
			var cl: Vector2i = path[back]
			if not _spot_covered(to_world(cl)) and not _spot_covered(to_world(cl + Vector2i(-1, -1))):
				path = path.slice(0, back + 1)
				break
		incident_spot = path[path.size() - 1] if not path.is_empty() else here
		incident_way = path
		var P = load("res://scripts/street_people.gd")
		var spots := [Vector2i(0, 0), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]
		var k := 0
		for id in t.get("figures", INCIDENT_FIGS.get(a["type"], [])):
			var fig: Node2D = null
			if INCIDENT_EXTRAS.has(id):
				var x: Array = INCIDENT_EXTRAS[id]
				fig = _figure("res://assets/people/%s.webp" % id, x[0], x[1], x[2], x[3])
			else:
				for info in P.PEOPLE:
					if info["id"] == id:
						fig = _figure("res://assets/people/%s.webp" % id, info["cell"], info["foot"], info["visible"], info["height"])
			if fig == null and load("res://scripts/cast.gd").has("street", id):
				# Anyone else with a painted street sheet (the pawnbroker, a beggar): ordinary human height.
				fig = _figure("res://assets/people/%s.webp" % id, Vector2i(320, 448), Vector2(150, 428), 340.0, 56.0)
			if fig == null:
				continue
			var spot: Vector2i = incident_spot + spots[k % spots.size()]
			fig.position = to_world(spot if walkable.has(spot) else incident_spot) + Vector2(k * 9, 0)
			(fig.get_child(0) as AnimatedSprite2D).flip_h = k % 2 == 0
			incident_figs.append(fig)
			k += 1
		if a["type"] == "lost":
			lost_child = _figure("res://assets/people/lost-child.webp", Vector2i(96, 128), Vector2(48, 120), 64.0, 40.0)
			lost_child.position = to_world(incident_spot)
		if INCIDENT_PROPS.has(a["type"]):
			var thing := _prop("street", int(INCIDENT_PROPS[a["type"]]), 0.34)
			var beside: Vector2i = incident_spot + Vector2i(-1, -1)
			thing.position = to_world(beside if walkable.has(beside) else incident_spot) + Vector2(-18, -6)
			thing.set_meta("prop", true)
			incident_figs.append(thing)
			if a["type"] == "barrel":
				# It starts well up the street and comes down it towards you.
				var run: Array = []
				for seed_text in ["top-a", "top-b", "top-c", "top-d"]:
					var tryrun: Array = _far_cell(incident_spot, 12, seed_text)
					if run.is_empty() or (not tryrun.is_empty() and Vector2(tryrun[tryrun.size() - 1] - here).length() > Vector2(run[run.size() - 1] - here).length()):
						run = tryrun
				if run.size() > 4:
					thing.position = to_world(run[run.size() - 1])
					var down: Array = []
					for i in range(run.size() - 2, -1, -1):
						down.append(to_world(run[i]))
					for i in range(incident_way.size() - 2, -1, -1):
						down.append(to_world(incident_way[i]))     # and on past you, if nobody stops it
					thing.set_meta("roll", down)
		if str(INCIDENT_MODE.get(a["type"], "targets")) == "targets":
			# Two spots in the open, a few paces apart, so both can be seen and walked to.
			var open_cells: Array = []
			for dy in range(-4, 5):
				for dx in range(-4, 5):
					var oc: Vector2i = incident_spot + Vector2i(dx, dy)
					if _in_the_open(oc) and Vector2(dx, dy).length() >= 2.0 and not _spot_covered(to_world(oc)):
						open_cells.append(oc)
			var lc: Vector2i = _near_walkable(incident_spot + Vector2i(-3, 1))
			var rc: Vector2i = _near_walkable(incident_spot + Vector2i(3, -1))
			if _spot_covered(to_world(lc)):
				lc = incident_spot
			if _spot_covered(to_world(rc)):
				rc = incident_spot
			var widest := 0.0
			for i in open_cells.size():
				for j in range(i + 1, open_cells.size()):
					var apart: float = Vector2(open_cells[i] - open_cells[j]).length()
					if apart > widest and apart <= 7.0:
						widest = apart
						lc = open_cells[i]
						rc = open_cells[j]
			var left: Vector2 = to_world(lc)
			var right: Vector2 = to_world(rc)
			var people: Array = incident_figs.filter(func(x): return not x.get_meta("prop", false))
			var stuff: Array = incident_figs.filter(func(x): return x.get_meta("prop", false))
			if a["type"] == "cart" and not stuff.is_empty() and not people.is_empty():
				stuff[0].position = left
				people[0].position = right
			elif a["type"] == "ladder" and not stuff.is_empty():
				stuff[0].position = left
			elif people.size() >= 2:
				people[0].position = left
				people[1].position = right
				if not stuff.is_empty():
					stuff[0].position = to_world(incident_spot)
		if a["type"] == "ladder" and not incident_figs.is_empty():
			# He is up the ladder, not standing next to it.
			var man: Node2D = incident_figs[0]
			var ladder: Node2D = incident_figs[incident_figs.size() - 1]
			man.position = ladder.position + Vector2(6, 2)
			(man.get_child(0) as Node2D).position.y = -58.0
		if a["type"] == "brawl" and incident_figs.size() >= 2:
			# Squaring up: in at each other and back again.
			for i in 2:
				var f: Node2D = incident_figs[i]
				(f.get_child(0) as AnimatedSprite2D).flip_h = i == 0
				var sc: Tween = f.create_tween().set_loops()
				sc.tween_property(f, "position:x", f.position.x + (9.0 if i == 0 else -9.0), 0.22).set_delay(0.1 * i)
				sc.tween_property(f, "position:x", f.position.x, 0.3)
				sc.tween_interval(0.35)
				f.set_meta("scuffle", sc)
	incident_stage = "far"
	# On a case, the whistle is your choice, and the red dashes stay on your case until you answer it.
	incident_answered = _game() == null or _game().active() == null
	_whistle_choice(str(t["alert"]))


var incident_answered := true
var whistle_box: Control = null


func _whistle_choice(alert: String) -> void:
	## Mark's play test, 13 December: a whistle took over his red dashes every time. Now it asks.
	_end_whistle_choice()
	var box := PanelContainer.new()
	box.name = "whistle-box"
	box.add_theme_stylebox_override("panel", load("res://scripts/ui.gd").bubble_style())
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	box.add_child(col)
	var head := Label.new()
	head.text = "A whistle up the street. " + alert
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.custom_minimum_size = Vector2(560, 0)
	head.add_theme_font_size_override("font_size", 20)
	head.add_theme_color_override("font_color", Color("6b5434"))
	col.add_child(head)
	var opts := [["answer", "Answer it"], ["walk", "Walk on" + (" (stay on your case)" if not incident_answered else "")]]
	for i in opts.size():
		var b := Button.new()
		b.text = "%d   %s" % [i + 1, opts[i][1]]
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size", 22)
		for key in ["font_color", "font_focus_color"]:
			b.add_theme_color_override(key, Color("3a2a16"))
		b.add_theme_color_override("font_hover_color", Color("8a3a12"))
		var id: String = opts[i][0]
		b.pressed.connect(func(): _whistle_pick(id))
		col.add_child(b)
	ui.get_child(0).add_child(box)
	box.reset_size()
	var view := get_viewport_rect().size
	box.position = Vector2((view.x - box.size.x) / 2.0, view.y - box.size.y - 150.0)
	whistle_box = box


func _whistle_pick(id: String) -> void:
	_end_whistle_choice()
	if id == "answer":
		incident_answered = true
		trail_timer = 0.0
	else:
		_incident_lapse()


func _end_whistle_choice() -> void:
	if whistle_box != null and is_instance_valid(whistle_box):
		whistle_box.queue_free()
	whistle_box = null


var incident_way: Array = []
var walkers: Array = []      # people and things leaving a scene: [{"node", "route", "speed", "spin"}]


func _send_off(n: Node2D, squares: int, speed: float, wait := 0.0) -> void:
	## Whoever it was goes on their way up the street, and is gone round the corner.
	if not is_instance_valid(n):
		return
	if n.has_meta("scuffle"):
		(n.get_meta("scuffle") as Tween).kill()
		n.remove_meta("scuffle")
	var from := _near_walkable(to_cell(n.position))
	var best: Array = []
	for seed_text in ["off-a", "off-b", "off-c"]:
		var path: Array = _far_cell(from, squares, seed_text + str(n.get_instance_id()))
		# Away from you, for choice.
		if best.is_empty() or (not path.is_empty() and to_world(path[path.size() - 1]).distance_to(player.position) > to_world(best[best.size() - 1]).distance_to(player.position)):
			best = path
	var route: Array = []
	for i in range(1, best.size()):
		route.append(to_world(best[i]))
	walkers.append({"node": n, "route": route, "speed": speed, "wait": wait})


func _move_walkers(delta: float) -> void:
	delta = minf(delta, 0.1)
	for w in walkers.duplicate():
		var n = w["node"]
		if not is_instance_valid(n):
			walkers.erase(w)
			continue
		if float(w.get("wait", 0.0)) > 0.0:
			w["wait"] = float(w["wait"]) - delta
			continue
		var spr = n.get_child(0) if n.get_child_count() > 0 else null
		var route: Array = w["route"]
		if route.is_empty():
			walkers.erase(w)
			if w.get("stay", false):
				continue
			var fade: Tween = n.create_tween()
			fade.tween_property(n, "modulate:a", 0.0, 0.7)
			fade.tween_callback(n.queue_free)
			continue
		var to_go: Vector2 = route[0] - n.position
		var step: float = float(w["speed"]) * delta
		if to_go.length() <= step:
			n.position = route[0]
			route.pop_front()
		else:
			n.position += to_go.normalized() * step
		if w.get("spin", false) and spr != null:
			(spr as Node2D).rotation += delta * 7.0 * signf(to_go.x if absf(to_go.x) > 0.1 else 1.0)
		elif spr is AnimatedSprite2D:
			spr.flip_h = (to_go.x > 0) != bool(spr.get_meta("faces_right", false))
			if spr.animation != "walk" and n.get_meta("walks", true):
				spr.play("walk")
		# Gone from view is as good as gone.
		if not w.get("stay", false) and not _on_screen(n.position, 60.0) and n.position.distance_to(player.position) > 700.0:
			walkers.erase(w)
			n.queue_free()


func _incident_after(id: String, figs: Array) -> void:
	## What you chose, shown on the street: people go, things move.
	var things: Array = figs.filter(func(x): return is_instance_valid(x) and x.get_meta("prop", false))
	var folk: Array = figs.filter(func(x): return is_instance_valid(x) and not x.get_meta("prop", false))
	var thing: Node2D = things[0] if not things.is_empty() else null
	var k := 0
	match id:
		"stopit":
			# The barrel stops dead where you are.
			for w in walkers.duplicate():
				if w["node"] == thing:
					walkers.erase(w)
			if thing != null:
				thing.position = player.position + Vector2(26, 4)
				var settle: Tween = thing.create_tween()
				settle.tween_property(thing.get_child(0), "rotation", 0.0, 0.3)
				settle.tween_interval(6.0)
				settle.tween_property(thing, "modulate:a", 0.0, 1.0)
				settle.tween_callback(thing.queue_free)
			for f in folk:
				_send_off(f, 12, 80.0, 4.0)
			return
		"clear":
			for f in folk:
				_send_off(f, 14, 150.0, 0.5)      # the drayman, still running after it
			if thing != null:
				var rest: Tween = thing.create_tween()
				rest.tween_interval(8.0)
				rest.tween_property(thing, "modulate:a", 0.0, 1.0)
				rest.tween_callback(thing.queue_free)
			return
		"push":
			if thing != null:
				# You put your shoulder to it, and it goes: you lean in behind it, it rocks, then rolls
				# well clear down the street with you a step behind (Mark's play test, 10 Dec).
				var away: Vector2 = (thing.position - player.position)
				away = away.normalized() if away.length() > 4.0 else Vector2(-1, -0.3).normalized()
				var body: Node2D = thing.get_child(0)
				var shove: Tween = thing.create_tween()
				shove.tween_property(body, "rotation", -0.06, 0.15)
				shove.tween_property(body, "rotation", 0.05, 0.15)
				shove.tween_property(body, "rotation", 0.0, 0.1)
				shove.tween_property(thing, "position", thing.position + away * 130.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				if walkable.has(to_cell(player.position + away * 40.0)):
					var me: Tween = player.create_tween()
					me.tween_interval(0.4)
					me.tween_property(player, "position", player.position + away * 40.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				shove.tween_interval(5.0)
				shove.tween_property(thing, "modulate:a", 0.0, 1.0)
				shove.tween_callback(thing.queue_free)
			for f in folk:
				_send_off(f, 10, 70.0, 3.0)
			return
		"askdown", "knock":
			# Down the ladder he comes: slowly if asked, a good deal quicker if the door opens.
			for f in folk:
				var body: Node2D = f.get_child(0)
				var climb: Tween = (f as Node2D).create_tween()
				climb.tween_property(body, "position:y", 0.0, 1.1 if id == "askdown" else 0.35)
				_send_off(f, 14, 70.0 if id == "askdown" else 190.0, 1.4 if id == "askdown" else 0.5)
		"moveon", "licence", "pie":
			for f in folk:
				_send_off(f, 8 if id == "moveon" else 12, 75.0, 0.6 if id == "moveon" else 3.5)
			if thing != null and id == "moveon":
				var gone: Tween = thing.create_tween()
				gone.tween_property(thing, "modulate:a", 0.0, 0.6)
				gone.tween_callback(thing.queue_free)
				return
		_:
			for f in folk:
				# Off they go, one one way and one the other where there are two.
				_send_off(f, 12 + 3 * k, 60.0 + 20.0 * k, 2.5 + 0.8 * k)
				k += 1
	for t in things:
		var fade: Tween = (t as Node2D).create_tween()
		fade.tween_interval(7.0)
		fade.tween_property(t, "modulate:a", 0.0, 1.0)
		fade.tween_callback((t as Node2D).queue_free)


func _in_the_open(c: Vector2i) -> bool:
	## Wide street with nothing standing between it and the eye: the squares
	## towards the bottom of the screen are street too, so no house hides it.
	if not cart_cells.has(c):
		return false
	for k in range(1, 5):
		if not walkable.has(c + Vector2i(k, k)):
			return false
	return true


func _incident_lapse() -> void:
	## You walked on. It sorts itself out without you, and nobody thinks the better of the Watch.
	_end_whistle_choice()
	incident_stage = ""
	incident_play = {}
	_clear_tags()
	_hide_actions()
	for n in incident_figs:
		if is_instance_valid(n):
			n.queue_free()
	incident_figs.clear()
	if lost_child != null:
		_clear_lost(0.1)
	if incidents != null:
		incidents.data()["active"] = null
	if job_pin != null:
		job_pin.visible = false
	_job_hud("", false)


func _tick_incident() -> void:
	if incident_stage != "far" and whistle_box != null:
		_end_whistle_choice()
	if incident_stage == "" or talking() or incidents == null:
		return
	var a = incidents.active()
	if a == null:
		incident_stage = ""
		return
	if not job.is_empty():
		if job.get("incident", false):
			return
		_incident_lapse()      # you have a job on: the street will have to manage
		return
	var t: Dictionary = incidents.TYPES[a["type"]]
	var at := to_world(incident_spot)
	var gap := at.distance_to(player.position)
	if incident_stage == "far" and whistle_box != null:
		for i in 2:
			if Input.is_key_pressed(KEY_1 + i) and not _busy():
				_whistle_pick("answer" if i == 0 else "walk")
				return
	if incident_stage == "far" and not incident_answered:
		# Not answered: your case keeps the red dashes. Walk up to it anyway and you're there.
		if job_pin != null:
			job_pin.visible = false
		if to_world(incident_spot).distance_to(player.position) < 150.0:
			incident_answered = true
			_end_whistle_choice()
		elif to_world(incident_spot).distance_to(player.position) > 1500.0:
			_incident_lapse()
		return
	if incident_stage == "far":
		if gap < 400.0:
			_end_whistle_choice()      # you're there: the question answers itself
		_job_hud(str(t["alert"]) + "\nFollow the red dashes.", false)
		# The pointer hangs over the spot. When the spot is out of sight it becomes a big red arrow at the
		# edge of your view, pointing the way, kept clear of the plates along the top and the map below
		# (it used to sit as a small triangle half under the district plate, pointing down at nothing).
		_pin_at(at + Vector2(0, -34), Color("ff8a5c"))
		var ct := get_viewport().get_canvas_transform()
		var view := get_viewport_rect().size
		var on_view: Vector2 = ct * at
		if not Rect2(Vector2(200, 260), view - Vector2(400, 500)).has_point(on_view):
			var centre := view / 2.0
			var dir := (on_view - centre).normalized()
			var edge := centre + dir * minf((view.x / 2.0 - 200.0) / maxf(0.001, absf(dir.x)), (view.y / 2.0 - 250.0) / maxf(0.001, absf(dir.y)))
			job_pin.position = ct.affine_inverse() * edge
			var tri: Sprite2D = job_pin.get_child(0)
			tri.position = dir * (10.0 + 6.0 * sin(Time.get_ticks_msec() / 160.0))
			tri.rotation = dir.angle() - PI / 2.0     # the pointer is drawn pointing down
			tri.scale = Vector2(0.8, 0.8)
		# The barrel sets off down the hill once you are near enough to see it coming.
		if gap < 560.0:
			for n in incident_figs:
				if is_instance_valid(n) and n.has_meta("roll"):
					walkers.append({"node": n, "route": n.get_meta("roll"), "speed": 150.0, "spin": true, "stay": true})
					n.remove_meta("roll")
		var mode := str(INCIDENT_MODE.get(a["type"], "targets"))
		var hint := str(INCIDENT_HINT.get(a["type"], ""))
		if hint != "" and gap < 620.0:
			_job_hud(hint, false)
		if mode == "roll" and gap < 560.0 and not incident_play.has("mode"):
			incident_play = {"mode": "roll"}
			incident_stage = "play"
			if job_pin != null:
				job_pin.visible = false
			return
		if gap > 1500.0:
			_incident_lapse()
		elif gap < (150.0 if mode in ["targets", "follow"] else 95.0):
			_job_hud("", false)
			job_pin.visible = false
			var who = incident_figs[0] if not incident_figs.is_empty() and is_instance_valid(incident_figs[0]) else lost_child
			var said := str(t["intro"])
			if a["stage"] == "fight":
				incident_stage = "near"
				talk(str(t["speaker"]), said, who, func(): fight_requested.emit("thief" if a["type"] == "pickpocket" else "brawl"))
			elif a["type"] in ["pickpocket", "dog"] and who != null and _incident_bolt(who, a["type"]):
				incident_stage = "near"
				talk(str(t["speaker"]), said, incident_figs[1] if incident_figs.size() > 1 else who)
			elif mode == "brawl":
				# How you arrive is the choice: at a walk you talk, at a run you wade in.
				incident_stage = "near"
				_incident_choose("break" if Input.is_action_pressed("run") else "talk")
			else:
				incident_stage = "near"
				var kind: String = a["type"]
				talk(str(t["speaker"]), said, who, func(): _incident_begin_play(kind))
		return
	if incident_stage == "play":
		_incident_play_tick(get_process_delta_time(), str(a["type"]), gap)


const INCIDENT_MODE := {"brawl": "brawl", "cart": "targets", "weights": "targets", "ladder": "targets", "neighbours": "targets",
	"lost": "follow", "singer": "follow", "hawker": "flee", "goose": "herd", "barrel": "roll"}
const INCIDENT_HINT := {"brawl": "Walk in to talk them down. Run in to break it up.",
	"barrel": "Stand in its way to stop it, or keep well clear."}
var incident_play := {}
var incident_tags: Array = []


func _world_tag(at: Vector2, text: String, size := 15) -> Node2D:
	## A few words hanging over something in the street: what walking up to it will do.
	var n := Node2D.new()
	n.position = at + Vector2(0, -78)
	n.z_index = 215
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load("res://scripts/ui.gd").serif())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("fff1c9"))
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.95))
	l.add_theme_constant_override("outline_size", 6)
	n.add_child(l)
	l.reset_size()
	l.position = Vector2(-l.size.x / 2.0, -l.size.y)
	var tip := Sprite2D.new()
	tip.texture = load("res://scripts/ui.gd").pointer(false)
	tip.scale = Vector2(0.3, 0.3)
	tip.position = Vector2(0, 14)
	n.add_child(tip)
	add_child(n)
	incident_tags.append(n)
	return n


var street_list: Array = []        # the named streets: {name, line: [Vector2i], reach, folk}
var street := ""                   # the street you are standing on, or ""
var _street_seen := ""
var _street_for := 0.0
var _street_check := 0.0
var street_caption: Label
var district_tint := Color.WHITE
## How the light sits in each kind of district: smoke in the rough ones, clean air in the grand.
const MOOD_TINTS := {"rough": Color(0.9, 0.88, 0.84), "plain": Color(0.97, 0.96, 0.94), "grand": Color(1.0, 1.0, 1.0)}


func _street_at(c: Vector2i, wider := 0.0) -> Dictionary:
	var best := {}
	var best_gap := 1e9
	for s in street_list:
		var line: Array = s["line"]
		for i in line.size() - 1:
			var a := Vector2(line[i])
			var b := Vector2(line[i + 1])
			var t := clampf((Vector2(c) - a).dot(b - a) / maxf(1.0, (b - a).length_squared()), 0.0, 1.0)
			var gap := (Vector2(c) - a.lerp(b, t)).length()
			if gap <= float(s["reach"]) + wider and gap < best_gap:
				best_gap = gap
				best = s
	return best


func _tick_street(delta: float) -> void:
	## Which named street you are on. Its name comes up as you turn into it, the folk about
	## are the folk who belong there, and the light changes with the kind of district.
	if street_list.is_empty() and _street_check >= 0.0:
		_street_check = -1.0
		var path := "res://data/streets.json"
		if FileAccess.file_exists(path):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				for s in parsed.get("streets", []):
					var line: Array = []
					for p in s["line"]:
						line.append(Vector2i(int(p[0]), int(p[1])))
					street_list.append({"name": str(s["name"]), "line": line, "reach": float(s.get("reach", 4)), "folk": s.get("folk", [])})
					for extra in s.get("more", []):
						var line2: Array = []
						for p in extra:
							line2.append(Vector2i(int(p[0]), int(p[1])))
						street_list.append({"name": str(s["name"]), "line": line2, "reach": float(s.get("reach", 4)), "folk": s.get("folk", [])})
	var want: Color = MOOD_TINTS.get(mood(), Color.WHITE)
	if not district_tint.is_equal_approx(want):
		district_tint = district_tint.lerp(want, minf(1.0, delta * 0.6))
		if absf(district_tint.r - want.r) < 0.004:
			district_tint = want
		_apply_light()
	if street_caption != null and street_caption.modulate.a > 0.0 and _street_for > 3.2:
		street_caption.modulate.a = maxf(0.0, street_caption.modulate.a - delta * 0.9)
	_street_for += delta
	_street_check += delta if _street_check >= 0.0 else 0.0
	if _street_check < 0.0:
		_street_check = 0.0
	if _street_check < 0.35:
		return
	_street_check = 0.0
	var found := _street_at(to_cell(player.position))
	var name: String = found.get("name", "")
	if name != _street_seen:
		_street_seen = name
		_street_for = 0.0
		return
	# Only once you have been on it a moment, so cutting a corner does not flash a name.
	if name == street or _street_for < 0.7:
		return
	street = name
	if name == "":
		return
	if street_caption == null:
		street_caption = Label.new()
		street_caption.add_theme_font_override("font", load("res://scripts/ui.gd").serif())
		street_caption.add_theme_font_size_override("font_size", 34)
		street_caption.add_theme_color_override("font_color", Color("fff1c9"))
		street_caption.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.9))
		street_caption.add_theme_constant_override("outline_size", 8)
		street_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		street_caption.set_anchors_preset(Control.PRESET_TOP_WIDE)
		street_caption.offset_top = 96
		street_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.get_child(0).add_child(street_caption)
	street_caption.text = name
	street_caption.modulate.a = 1.0
	_street_for = 0.8


func _street_folk_for(c: Vector2i) -> String:
	## Somebody who belongs on the street at this square, or "" for anyone.
	var s := _street_at(c, 9.0)
	var folk: Array = s.get("folk", [])
	return str(folk[randi() % folk.size()]) if not folk.is_empty() and randf() < 0.7 else ""


func _dress_person(p: Dictionary, id: String) -> void:
	## Turn a passer-by into one of the street's own (only ever done out of sight).
	if id == "" or str(p["info"]["id"]) == id or p["info"].get("one", false):
		return
	var P = load("res://scripts/street_people.gd")
	for info in P.PEOPLE:
		if str(info["id"]) == id and not info.get("one", false):
			var spr: AnimatedSprite2D = p["sprite"]
			spr.sprite_frames = P.frames_for(info)
			spr.offset = -(info["foot"] as Vector2)
			var k: float = info["height"] / info["visible"]
			spr.scale = Vector2(k, k)
			spr.play("idle")
			p["info"] = info
			return


var landmark_list: Array = []      # the named buildings: {label, pos, tag}
var _landmarks_read := false


func _tick_landmarks() -> void:
	## A named building's name hangs over its front corner while you are near it, and fades as you leave.
	if not _landmarks_read:
		_landmarks_read = true
		var path := "res://data/landmarks.json"
		if FileAccess.file_exists(path):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				for l in parsed.get("landmarks", []):
					landmark_list.append({"label": str(l["label"]), "pos": Vector2(l["pos"][0], l["pos"][1]), "lift": minf(float(l.get("lift", 0.0)), 230.0), "tag": null, "far": 620.0, "size": 16})
				# The street-name posts: the name is lettered small over the plank.
				for l in parsed.get("posts", []):
					landmark_list.append({"label": str(l["name"]), "pos": Vector2(l["pos"][0], l["pos"][1]), "lift": -2.0, "tag": null, "far": 430.0, "size": 12})
	for l in landmark_list:
		var gap: float = player.position.distance_to(l["pos"])
		var tag = l["tag"]
		var far: float = l["far"]
		if gap > far:
			if tag != null and is_instance_valid(tag):
				tag.queue_free()
			l["tag"] = null
			continue
		if tag == null or not is_instance_valid(tag):
			var n := Node2D.new()
			n.position = l["pos"]
			n.z_index = 214
			var text := Label.new()
			text.text = l["label"]
			text.add_theme_font_override("font", load("res://scripts/ui.gd").serif())
			text.add_theme_font_size_override("font_size", int(l["size"]))
			text.add_theme_color_override("font_color", Color("fff1c9"))
			text.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.95))
			text.add_theme_constant_override("outline_size", 6 if int(l["size"]) > 13 else 4)
			n.add_child(text)
			text.reset_size()
			text.position = Vector2(-text.size.x / 2.0, -text.size.y - float(l["lift"]))
			add_child(n)
			l["tag"] = n
			tag = n
		(tag as Node2D).modulate.a = clampf((far - 60.0 - gap) / 220.0, 0.0, 1.0)


func _clear_tags() -> void:
	for n in incident_tags:
		if is_instance_valid(n):
			n.queue_free()
	incident_tags.clear()


func _incident_begin_play(type: String) -> void:
	## After the first word, it is up to your feet: who you walk up to, where you lead them, whether you give chase.
	var mode := str(INCIDENT_MODE.get(type, "targets"))
	var spot := to_world(incident_spot)
	incident_stage = "play"
	incident_play = {"mode": mode}
	if mode == "targets":
		var folk: Array = incident_figs.filter(func(x): return is_instance_valid(x) and not x.get_meta("prop", false))
		var things: Array = incident_figs.filter(func(x): return is_instance_valid(x) and x.get_meta("prop", false))
		var list: Array = []
		if type == "cart" and not things.is_empty() and not folk.is_empty():
			list = [[things[0].position, "push", "Put your shoulder to it"], [folk[0].position, "ticket", "Book the carter"]]
		elif type == "weights" and folk.size() >= 2:
			list = [[folk[1].position, "testscale", "Weigh her bag yourself"], [folk[0].position, "warn", "A quiet word with him"]]
		elif type == "ladder" and not things.is_empty():
			list = [[things[0].position, "askdown", "Call him down"], [to_world(_near_walkable(incident_spot + Vector2i(3, -2))), "knock", "Knock at the door"]]
		elif type == "neighbours" and folk.size() >= 2:
			list = [[spot, "measure", "Pace out the alley"], [folk[0].position, "share", "Tell them to take turns"]]
		if list.is_empty():
			_incident_choose(str(incidents.TYPES[type]["options"][0][0]))
			return
		var targets: Array = []
		for x in list:
			_world_tag(x[0], x[2])
			targets.append({"pos": x[0], "id": x[1]})
		incident_play["targets"] = targets
	elif mode == "follow":
		var who: Node2D = lost_child if type == "lost" else (incident_figs[0] if not incident_figs.is_empty() else null)
		if who == null:
			_incident_choose(str(incidents.TYPES[type]["options"][0][0]))
			return
		var dests: Array = []
		var way: Array = []
		for seed_text in ["home-a", "home-b", "home-c"]:
			var tryway: Array = _far_cell(incident_spot, 15, type + seed_text)
			if way.is_empty() or (not tryway.is_empty() and to_world(tryway[tryway.size() - 1]).distance_to(player.position) > to_world(way[way.size() - 1]).distance_to(player.position)):
				way = tryway
		var end_at: Vector2 = to_world(way[way.size() - 1]) if not way.is_empty() else spot
		# Where somebody is waiting, they're in plain view (play test, 13 Dec: his mum was an empty ring).
		end_at = to_world(_in_view_near(to_cell(end_at), 4))
		if type == "lost":
			# His mam is a few streets off, looking the wrong way. Take him to her.
			lost_mum = _figure("res://assets/people/worried-mother.webp", Vector2i(128, 160), Vector2(64, 152), 98.0, 56.0)
			lost_mum.position = end_at
			mum_route = []
			_world_tag(end_at, "Brown shawl, loud voice")
			dests.append({"pos": end_at, "id": "shawl"})
		else:
			_world_tag(end_at, "His front door")
			dests.append({"pos": end_at, "id": "home"})
		for d in doors:
			if str(d["id"]) == "watch":
				var wh: Vector2 = to_world(Vector2i(d["cell"][0], d["cell"][1]))
				if wh.distance_to(player.position) < 1500.0:
					_world_tag(wh, "The Watch House")
					dests.append({"pos": wh, "id": "house" if type == "lost" else "cell"})
		incident_play["who"] = who
		incident_play["dests"] = dests
		_job_hud("He will follow you. Lead him where he ought to be.", false)
	elif mode == "flee":
		# He starts to edge away. Let him go, or step in front of him.
		var man: Node2D = incident_figs[0]
		var path: Array = []
		for seed_text in ["edge-a", "edge-b", "edge-c"]:
			var tryp: Array = _far_cell(_near_walkable(to_cell(man.position)), 16, seed_text)
			if path.is_empty() or (not tryp.is_empty() and to_world(tryp[tryp.size() - 1]).distance_to(player.position) > to_world(path[path.size() - 1]).distance_to(player.position)):
				path = tryp
		var route: Array = []
		for i in range(1, path.size()):
			route.append(to_world(path[i]))
		incident_play["who"] = man
		incident_play["t"] = 0.0
		walkers.append({"node": man, "route": route, "speed": 60.0, "stay": true, "wait": 0.8})
		for n in incident_figs:
			if is_instance_valid(n) and n.get_meta("prop", false):
				var fade: Tween = (n as Node2D).create_tween()
				fade.tween_property(n, "modulate:a", 0.0, 0.8)
		_job_hud("Let him move along, or catch him up and see that licence.", false)
	elif mode == "herd":
		var goose: Node2D = incident_figs[0]
		var path2: Array = []
		for seed_text in ["mkt-a", "mkt-b", "mkt-c"]:
			var tryp2: Array = _far_cell(_near_walkable(to_cell(goose.position)), 14, seed_text)
			if path2.is_empty() or (not tryp2.is_empty() and to_world(tryp2[tryp2.size() - 1]).distance_to(player.position) > to_world(path2[path2.size() - 1]).distance_to(player.position)):
				path2 = tryp2
		var route2: Array = []
		for i in range(1, path2.size()):
			route2.append(to_world(path2[i]))
		incident_play["who"] = goose
		incident_play["route"] = route2
		if not route2.is_empty():
			_world_tag(route2[route2.size() - 1], "Market")
		_job_hud("Walk behind her and she goes where you drive her. Or run in and grab her.", false)


func _incident_play_tick(delta: float, type: String, gap: float) -> void:
	delta = minf(delta, 0.1)
	var mode := str(incident_play.get("mode", ""))
	if mode == "targets":
		# Walk up to one and stop there: brushing past somebody on the way does not count.
		var moving: bool = player.position.distance_to(incident_play.get("last", player.position)) > 0.4
		incident_play["last"] = player.position
		for tg in incident_play["targets"]:
			if (tg["pos"] as Vector2).distance_to(player.position) < 40.0:
				tg["dwell"] = 0.0 if moving else float(tg.get("dwell", 0.0)) + delta
				if float(tg["dwell"]) > 0.3:
					_incident_choose(str(tg["id"]))
					return
			else:
				tg["dwell"] = 0.0
		if gap > 700.0:
			_incident_lapse()
	elif mode == "follow":
		var who = incident_play["who"]
		if not is_instance_valid(who):
			_incident_lapse()
			return
		var spr: AnimatedSprite2D = who.get_child(0)
		# He comes along the streets after you, round corners and all, and never gets left behind a wall.
		incident_play["think"] = float(incident_play.get("think", 0.0)) - delta
		var behind: float = who.position.distance_to(player.position)
		if float(incident_play["think"]) <= 0.0:
			incident_play["think"] = 0.35
			incident_play["route"] = pathfind(to_cell(who.position), _near_walkable(to_cell(player.position))) if behind > 44.0 else []
		var froute: Array = incident_play.get("route", [])
		if behind > 44.0 and not froute.is_empty():
			var to_go: Vector2 = froute[0] - who.position
			var fstep: float = (185.0 if behind > 160.0 else 150.0) * delta
			if to_go.length() <= fstep:
				who.position = froute[0]
				froute.pop_front()
			else:
				who.position += to_go.normalized() * fstep
				spr.flip_h = (to_go.x > 0) != bool(spr.get_meta("faces_right", false))
			if spr.animation != "walk":
				spr.play("walk")
		elif spr.animation != "idle":
			spr.play("idle")
		if behind > 900.0:
			who.position = player.position + Vector2(30, 12)      # lost him altogether: he turns up at your elbow
		# Bring him there and stop: walking past a door on the way is not handing him in.
		var on_the_move: bool = player.position.distance_to(incident_play.get("last", player.position)) > 0.4
		incident_play["last"] = player.position
		for d in incident_play["dests"]:
			if (d["pos"] as Vector2).distance_to(player.position) < 70.0 and (d["pos"] as Vector2).distance_to(who.position) < 150.0:
				d["dwell"] = 0.0 if on_the_move else float(d.get("dwell", 0.0)) + delta
				if float(d["dwell"]) > 0.3:
					_incident_choose(str(d["id"]))
					return
			else:
				d["dwell"] = 0.0
	elif mode == "flee":
		var man = incident_play["who"]
		if not is_instance_valid(man):
			_incident_choose("moveon")
			return
		incident_play["t"] = float(incident_play["t"]) + delta
		var far: float = man.position.distance_to(player.position)
		# Stopping him is something you do: he can shuffle past you standing still and you have let him go.
		var stepping: bool = player.position.distance_to(incident_play.get("last", player.position)) > 0.4
		incident_play["last"] = player.position
		if far < 40.0 and float(incident_play["t"]) > 1.2 and stepping:
			for w in walkers.duplicate():
				if w["node"] == man:
					walkers.erase(w)
			_incident_choose("licence")
		elif far > 270.0 or not walkers.any(func(w): return w["node"] == man):
			_incident_choose("moveon")
	elif mode == "herd":
		var goose = incident_play["who"]
		if not is_instance_valid(goose):
			_incident_lapse()
			return
		var gs: AnimatedSprite2D = goose.get_child(0)
		var route: Array = incident_play["route"]
		var near: float = goose.position.distance_to(player.position)
		if near < 36.0 and Input.is_action_pressed("run"):
			_incident_choose("coat")
			return
		if route.is_empty():
			_incident_choose("herd")
			return
		if near < 190.0:
			# She keeps ahead of you, at her own pace, down the street.
			var to_go2: Vector2 = route[0] - goose.position
			var step: float = 62.0 * delta
			if to_go2.length() <= step:
				goose.position = route[0]
				route.pop_front()
			else:
				goose.position += to_go2.normalized() * step
				gs.flip_h = (to_go2.x > 0) != bool(gs.get_meta("faces_right", false))
			if gs.animation != "walk":
				gs.play("walk")
		elif gs.animation != "idle":
			gs.play("idle")
		if near > 800.0:
			_incident_lapse()
	elif mode == "roll":
		var barrel = null
		for n in incident_figs:
			if is_instance_valid(n) and n.get_meta("prop", false):
				barrel = n
		if barrel == null:
			_incident_lapse()
			return
		if barrel.position.distance_to(player.position) < 46.0:
			_incident_choose("stopit")
		elif not walkers.any(func(w): return w["node"] == barrel):
			_incident_choose("clear")       # it ran out of hill on its own


func _incident_bolt(who: Node2D, type: String) -> bool:
	## The thief (or the dog) makes a run for it: catching him is up to your legs.
	var path := _far_cell(_near_walkable(to_cell(who.position)), 20, type + "bolt")
	if path.size() < 8:
		return false
	var route: Array = []
	for i in range(1, path.size()):
		route.append(to_world(path[i]))
	job = {"kind": "chase", "incident": true, "node": who, "route": route, "far": 0.0, "f": {}, "start": 1.5,
		"on_done": func(done: String, _fig):
			if type == "pickpocket":
				_incident_choose("grab" if done == "caught" else "shout")
			else:
				_incident_choose("corner" if done == "caught" else "paydog")}
	return true


func _hide_actions() -> void:
	if action_bar != null:
		action_bar.visible = false
	action_ids = []


func _incident_choose(id: String) -> void:
	_hide_actions()
	_clear_tags()
	_job_hud("", false)
	var led_to_mum: bool = id == "shawl" and lost_mum != null
	incident_play = {}
	var was_lost: bool = incidents.active() != null and incidents.active()["type"] == "lost"
	var r: Dictionary = incidents.choose(id)
	if not incident_figs.is_empty() and not r.has("fight"):
		var figs := incident_figs.duplicate()
		incident_figs.clear()
		_incident_after(id, figs)
	if was_lost and lost_child != null:
		if led_to_mum:
			_clear_lost(8.0)        # you brought him to her: there they both are
		elif id == "shawl":
			_mum_comes()
		else:
			_clear_lost(6.0)
	if r.has("fight"):
		if panel != null:
			panel.visible = false
		fight_requested.emit(r["fight"])
		return
	incident_result(r, 1.4 if id == "push" else 0.0)     # the cart: see it roll before the carter speaks


func incident_result(r: Dictionary, say_after := 0.0) -> void:
	## How it came out, said once on the street, with what it earned you. Only the words wait (say_after):
	## everything else is settled now, so a delayed line can never clear away the next thing that happens.
	incident_stage = ""
	_hide_actions()
	if panel != null:
		panel.visible = false
	if not incident_figs.is_empty():
		# After a scrap: whoever is left takes themselves off.
		var left := incident_figs.duplicate()
		incident_figs.clear()
		_incident_after("", left)
	var au = get_tree().root.get_node_or_null("Audio")
	var say := func():
		talk("", str(r["text"]), null, func():
			if str(r["pay"]) != "":
				if au != null:
					au.play("reward")
				_gain(str(r["pay"]), Color("ffd36b"), 0.1))
	if say_after > 0.0:
		_later(say_after, func():
			if incident_stage != "" or talking() or not job.is_empty():
				# Something new is already going on: don't talk over it, just pay what was earned.
				if str(r["pay"]) != "":
					_gain(str(r["pay"]), Color("ffd36b"), 0.1)
				return
			say.call())
	else:
		say.call()


func after_fight(kind: String, result: String) -> void:
	if case_fight != null:
		var cf: Dictionary = case_fight
		case_fight = null
		_finale_done("caught" if result == "won" else "lost", cf["fig"], cf["f"])
		return
	if kind in ["lookout", "hobb"]:
		var r: Dictionary = bridge.fight_over(kind, result)
		if kind == "lookout" and runner != null and result != "won":
			runner.queue_free()      # he got away; caught, he stays put until you have asked him about the bridge
			runner = null
		_case_result(r)
		return
	if incidents == null:
		incidents = load("res://scripts/incidents.gd").new(get_tree().root.get_node("Game"))
	incident_result(incidents.fight_over(result))


func _panel_clear(title: String) -> void:
	var UI = load("res://scripts/ui.gd")
	if panel == null:
		panel = PanelContainer.new()
		panel.add_theme_stylebox_override("panel", UI.parchment_style())
		panel.custom_minimum_size = Vector2(760, 0)
		# Off to the right, so you can still see yourself and who you're talking to.
		panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		panel.offset_right = -40
		panel.offset_left = -800
		panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		panel.grow_vertical = Control.GROW_DIRECTION_BOTH
		ui.get_child(0).add_child(panel)
		panel_box = VBoxContainer.new()
		panel_box.add_theme_constant_override("separation", 10)
		panel.add_child(panel_box)
	for c in panel_box.get_children():
		c.queue_free()
	info_open = false
	panel.visible = true
	_panel_text(title, 34, Color("3a2a16"))


func _panel_text(text: String, size: int, colour: Color) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(620, 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	panel_box.add_child(l)


func _panel_button(text: String, action: Callable) -> void:
	var b: Button = load("res://scripts/ui.gd").link_button(text, action, 24)
	b.custom_minimum_size = Vector2(620, 0)
	panel_box.add_child(b)
	if panel_box.get_child_count() <= 4:
		b.call_deferred("grab_focus")


# ---------------------------------------------------------------- townspeople

func _add_people() -> void:
	var P = load("res://scripts/street_people.gd")
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var pool: Array = P.available().duplicate()
	pool.shuffle()
	# Who you meet depends on the district: rougher folk in the Shades, clerks and scholars up town.
	var more: Array = {"rough": ["urchin", "tavern-worker", "goblin", "troll", "fish-vendor", "goblin-porter", "troll-hauler", "child-ball"],
		"grand": ["scholar", "opening-clerk", "townswoman", "igor", "p3_human_02", "gentlewoman", "clacks-runner"]}.get(mood(), [])
	var fewer: Array = {"rough": ["scholar", "opening-clerk"], "grand": ["urchin", "goblin", "troll"]}.get(mood(), [])
	pool = pool.filter(func(x): return not fewer.has(x["id"]))
	# Named folk keep to their own patches, and there is only ever one of each.
	pool = pool.filter(func(x): return (not x.has("only") or (x["only"] as Array).has(area)) and not (x.has("not") and (x["not"] as Array).has(mood())))
	for x in P.available():
		if more.has(x["id"]):
			pool.push_front(x)
	# One seller of each paper is always on the street, and near enough to find.
	var sellers: Array = pool.filter(func(y): return y.has("papers"))
	sellers.shuffle()
	var selling := {}
	for x in sellers:
		pool.erase(x)
		if not selling.has(x["papers"]):
			selling[x["papers"]] = true
			pool.push_front(x)
	var met_one := {}
	var here := to_cell(player.position)
	# Fewer folk about after dark.
	var count := PEOPLE_COUNT if night_amount() < 0.6 else PEOPLE_COUNT / 2
	var used: Array = []
	for i in count:
		var info: Dictionary = pool[i % pool.size()]
		if info.get("one", false):
			if met_one.has(info["id"]) or (rng.randf() < 0.45 and not info.has("papers")):
				continue   # one of a kind, and not on every street
			met_one[info["id"]] = true
		# Start somewhere near the player, but not on top of them.
		var cell: Vector2i = walk_cells[rng.randi() % walk_cells.size()]
		for tries in 40:
			var c: Vector2i = walk_cells[rng.randi() % walk_cells.size()]
			var d := Vector2(c - here).length()
			var crowded := false
			for u in used:
				if Vector2(c - u).length() < 4.0:
					crowded = true
					break
			if d > 4 and d < (14 if i < 6 else 34) and not crowded:
				cell = c
				break
		if used.has(cell):
			continue   # nowhere left that isn't on top of somebody
		used.append(cell)
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = P.frames_for(info)
		spr.centered = false
		spr.offset = -(info["foot"] as Vector2)
		var k: float = info["height"] / info["visible"]
		spr.scale = Vector2(k, k)
		spr.play("idle")
		spr.frame = rng.randi() % 6
		spr.set_meta("faces_right", bool(info.get("walk_right", false)))
		var node := Node2D.new()
		node.position = to_world(cell)
		var shadow: Sprite2D = load("res://scripts/ui.gd").shadow(11, 4, 0.5)
		node.add_child(shadow)
		node.add_child(spr)
		actors.add_child(node)
		people.append({"node": node, "sprite": spr, "info": info, "route": [], "wait": rng.randf_range(0.5, 4.0),
			"speed": rng.randf_range(55.0, 85.0), "home": cell, "line": 0})


func _move_people(delta: float) -> void:
	for p in people:
		var node: Node2D = p["node"]
		var spr: AnimatedSprite2D = p["sprite"]
		if p.get("talking", 0.0) > 0.0:
			p["talking"] -= delta
			spr.play("idle")
			continue
		if (p["route"] as Array).is_empty():
			p["wait"] -= delta
			if spr.animation != "idle":
				spr.play("idle")      # keeps the facing of the walk: the idle rows face the same way as the walk rows
			if p.get("inside", 0.0) > 0.0:
				# Gone in somewhere; back out in a while (not before morning, if it's home for the night).
				p["inside"] -= delta
				if p["inside"] <= 0.0 and not (p.get("abed", false) and night_amount() > 0.5):
					p["abed"] = false
					node.visible = true
				elif p["inside"] <= 0.0:
					p["inside"] = 5.0
				continue
			if p.has("errand") and p["wait"] > 0.0 and Vector2(to_cell(node.position) - p["errand"]).length() <= 2.5:
				# Arrived where they were going: in they go.
				p.erase("errand")
				node.visible = false
				p["inside"] = randf_range(8.0, 18.0)
				p["abed"] = p.get("home_for_night", false)
				continue
			if p.get("chat", 0.0) > 0.0:
				# Stopped for a word with somebody (or a place in a queue): stay put until it's said.
				p["chat"] -= delta
				_busy_or_idle(p, true)
				if p["chat"] <= 0.0:
					_end_chat(p)
				continue
			if p["wait"] > 1.5:
				_busy_or_idle(p, false)
			if p["wait"] <= 0.0 and _street_moment(p):
				continue
			if p["wait"] <= 0.0:
				var errand = _errand_for(p)
				if errand != null:
					p["errand"] = errand
					p["route"] = pathfind(to_cell(node.position), errand)
					p["wait"] = 0.6
					if not (p["route"] as Array).is_empty():
						continue
					p.erase("errand")
				# Otherwise somewhere worth walking to: usually a good way up the street (folk going about
				# their day), now and then just a few steps (Mark, 15 Dec: not "the same three steps").
				var home: Vector2i = p["home"]
				var goal: Vector2i = home
				var reach := 22 if randf() < 0.7 else 8
				for tries in 16:
					var c: Vector2i = home + Vector2i(randi_range(-reach, reach), randi_range(-reach, reach))
					if walkable.has(c) and Vector2(c - to_cell(node.position)).length() > 5.0:
						goal = c
						break
				if randf() < 0.25:
					p["home"] = goal      # moving on along the street, not tethered to one corner
				p["route"] = pathfind(to_cell(node.position), goal)
				p["wait"] = randf_range(3.0, 9.0)
			continue
		var target: Vector2 = p["route"][0]
		var to_go := target - node.position
		var step: float = p["speed"] * delta
		if to_go.length() <= step:
			node.position = target
			(p["route"] as Array).pop_front()
			if (p["route"] as Array).is_empty() and p.has("chat_after"):
				_chat_arrive(p)
		else:
			node.position += to_go.normalized() * step
			if absf(to_go.x) > 0.5:
				# Most sheets are drawn facing left; a few have their walking row drawn facing right.
				p["right"] = to_go.x > 0
				spr.flip_h = (to_go.x > 0) != bool(p["info"].get("walk_right", false))
		if spr.animation != "walk":
			spr.play("walk")


func _busy_or_idle(p: Dictionary, chatting: bool) -> void:
	## Standing still: their own thing to do (sweeping, haggling, lighting a lamp) when they have one.
	var spr: AnimatedSprite2D = p["sprite"]
	var want := "busy" if spr.sprite_frames.has_animation("busy") and (chatting or p.get("busy_ok", false)) else "idle"
	if spr.animation != want:
		spr.play(want)


func _street_moment(p: Dictionary) -> bool:
	## Something people do together: stop for a word with a neighbour, or queue at a seller's tray.
	## True when one has started (they walk over, then stand and chat or wait their turn).
	p["busy_ok"] = randf() < 0.6
	var node: Node2D = p["node"]
	var here := to_cell(node.position)
	var roll := randf()
	if roll < 0.18:
		for q in people:
			if q["node"] == node or not (q["node"] as Node2D).visible or q.get("chat", 0.0) > 0.0 or q.get("talking", 0.0) > 0.0:
				continue
			if not (q["route"] as Array).is_empty() or q.has("errand") or q["info"].get("papers", "") != "":
				continue
			var there := to_cell((q["node"] as Node2D).position)
			var d := Vector2(there - here).length()
			if d < 2.0 or d > 9.0:
				continue
			var side := there + (Vector2i(-1, 0) if here.x < there.x else Vector2i(1, 0))
			if not walkable.has(side):
				continue
			p["route"] = pathfind(here, side)
			if (p["route"] as Array).is_empty():
				continue
			var how_long := randf_range(7.0, 14.0)
			p["chat_with"] = q["node"]
			p["chat_after"] = how_long      # starts once they get there
			q["chat"] = how_long + float((p["route"] as Array).size()) * 0.8
			q["route"] = []
			return true
	elif roll < 0.26:
		for q in people:
			if q["info"].get("papers", "") == "" and str(q["info"]["id"]) not in ["dibbler", "opening-trader", "fish-vendor"]:
				continue
			if not (q["node"] as Node2D).visible:
				continue
			var stall := to_cell((q["node"] as Node2D).position)
			if Vector2(stall - here).length() > 26.0:
				continue
			# Join the back of the queue: one square further out for everyone already waiting.
			var stall_node: Node2D = q["node"]
			var waiting := people.filter(func(x): return x.get("queue_at", null) == stall_node).size()
			if waiting >= 3:
				continue
			var spot := stall + Vector2i(1 + waiting, 1)
			if not walkable.has(spot):
				spot = stall + Vector2i(-1 - waiting, 1)
			if not walkable.has(spot):
				continue
			p["route"] = pathfind(here, spot)
			if (p["route"] as Array).is_empty():
				continue
			p["queue_at"] = q["node"]
			p["chat_after"] = randf_range(9.0, 18.0)
			return true
	return false


func _end_chat(p: Dictionary) -> void:
	p["chat"] = 0.0
	p.erase("chat_with")
	p.erase("queue_at")
	p["wait"] = randf_range(0.5, 2.0)
	if p.has("bubble") and is_instance_valid(p["bubble"]):
		(p["bubble"] as Node).queue_free()
	p.erase("bubble")


func _chat_arrive(p: Dictionary) -> void:
	## Got there: face whoever they came to talk to (or the stall), and stand a while.
	p["chat"] = float(p["chat_after"])
	p.erase("chat_after")
	var them = p.get("chat_with", p.get("queue_at", null))
	if them == null or not is_instance_valid(them):
		return
	var me: Node2D = p["node"]
	var right: bool = (them as Node2D).position.x > me.position.x
	(p["sprite"] as AnimatedSprite2D).flip_h = right != bool(p["info"].get("walk_right", false))
	if p.has("chat_with"):
		for other in people:
			if other["node"] == them:
				(other["sprite"] as AnimatedSprite2D).flip_h = (not right) != bool(other["info"].get("walk_right", false))
		# A little "…" over one of them, so it reads as a conversation from across the street.
		var b := Label.new()
		b.text = "…"
		b.add_theme_font_size_override("font_size", 22)
		b.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
		b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		b.add_theme_constant_override("outline_size", 6)
		b.position = Vector2(-8, -float(p["info"]["height"]) - 30.0)
		me.add_child(b)
		p["bubble"] = b
		var tw := b.create_tween().set_loops()
		tw.tween_property(b, "modulate:a", 0.25, 0.9)
		tw.tween_property(b, "modulate:a", 1.0, 0.9)


func _talk(p: Dictionary) -> void:
	if p["info"].has("papers"):
		_buy_paper(p)
		return
	var lines: Array = p["info"]["lines"]
	var line: String = lines[int(p["line"]) % lines.size()]
	p["line"] = int(p["line"]) + 1
	p["talking"] = 6.0
	p["route"] = []
	p.erase("chat_after")      # whatever they were off to do, they stopped to talk to you instead
	# Turn to face you: sheets painted facing right (walk_right) are flipped the other way round (#544).
	(p["sprite"] as AnimatedSprite2D).flip_h = (player.position.x > (p["node"] as Node2D).position.x) != bool(p["info"].get("walk_right", false))
	player_sprite.flip_h = (p["node"] as Node2D).position.x > player.position.x
	load("res://scripts/footnotes.gd").show(ui.get_child(0), str(p["info"]["name"]) + ": " + line, null)


func _buy_paper(p: Dictionary) -> void:
	## The street sellers are where you get the papers. Each sells one: the beggars the Times, never the Inquirer.
	var who := str(p["info"]["name"])
	p["talking"] = 6.0
	p["route"] = []
	(p["sprite"] as AnimatedSprite2D).flip_h = (player.position.x > (p["node"] as Node2D).position.x) != bool(p["info"].get("walk_right", false))
	player_sprite.flip_h = (p["node"] as Node2D).position.x > player.position.x
	var Notes = load("res://scripts/footnotes.gd")
	if Game.coins() < PAPER_PRICE:
		Notes.show(ui.get_child(0), who + " holds the paper just out of reach. It is a coin, and you have not got one.", null)
		return
	Game.state["coins"] = Game.coins() - PAPER_PRICE
	Game.save_game()
	route.clear()
	Audio.play("page")
	var which := str(p["info"]["papers"])
	paper_sheet = load("res://scripts/newspaper.gd").new()
	paper_sheet.only = which
	ui.add_child(paper_sheet)
	var hand: String = {"foul-ole-ron": "slightly damp", "coffin-henry": "between coughs", "duck-man": "with a small bow", "inquirer-seller": "still shouting the headline"}.get(str(p["info"]["id"]), "folded")
	Notes.show(paper_sheet, who + " takes your coin and hands over the %s, %s." % ["Times" if which == "times" else "Inquirer", hand], null)
	paper_sheet.closed.connect(func():
		paper_sheet.queue_free()
		paper_sheet = null)


# ---------------------------------------------------------------- on screen

func _build_ui() -> void:
	var UI = load("res://scripts/ui.gd")
	ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	var root := Control.new()
	root.theme = UI.theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UI.leather_style())
	plate.position = Vector2(24, 20)
	root.add_child(plate)
	place_label = Label.new()
	place_label.text = _place_name()
	place_label.add_theme_font_size_override("font_size", 26)
	place_label.add_theme_color_override("font_color", UI.BRASS)
	plate.add_child(place_label)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bar.offset_left = -980
	bar.offset_right = -24
	bar.offset_top = 20
	bar.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(bar)
	# What you can do right here goes low in the middle of the screen, by your own feet and large,
	# with its key on it: not up in a corner (Mark's play test, 8 Dec 2026).
	enter_button = UI.leather_button("Enter", _enter, 30)
	enter_button.custom_minimum_size = Vector2(0, 76)
	enter_button.focus_mode = Control.FOCUS_NONE
	enter_button.visible = false
	enter_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	enter_button.grow_horizontal = Control.GROW_DIRECTION_BOTH
	enter_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	enter_button.offset_bottom = -150
	root.add_child(enter_button)
	var late := LateStep.new()
	late.step = _sync_prompt
	late.process_priority = 1000      # after everything else this frame, before it is drawn
	add_child(late)
	var open_map := func():
		if not _busy():
			show_map()
	var map_icon: Control = UI.icon_button("res://assets/ui/map.webp", "Map  [%s]" % _k("map"), open_map)
	map_icon.get_child(0).focus_mode = Control.FOCUS_NONE
	bar.add_child(map_icon)
	var to_menu := func():
		save_where()
		leave_city.emit()
	var menu: Button = UI.leather_button("Menu", to_menu, 22)
	menu.custom_minimum_size = Vector2(120, 54)
	menu.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	menu.focus_mode = Control.FOCUS_NONE
	bar.add_child(menu)

	# Bottom right: the notebook and the Dis-organiser, as in the browser game.
	var kit := HBoxContainer.new()
	kit.add_theme_constant_override("separation", 10)
	kit.alignment = BoxContainer.ALIGNMENT_END
	kit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	kit.offset_left = -420
	kit.offset_right = -20
	kit.offset_top = -210
	kit.offset_bottom = -16
	root.add_child(kit)
	var open_book := func():
		if not _busy():
			show_notebook()
	var nb: Control = UI.icon_button("res://assets/ui/notebook.webp", "Notebook  [%s]" % _k("notebook"), open_book)
	nb.get_child(0).focus_mode = Control.FOCUS_NONE
	nb.size_flags_vertical = Control.SIZE_SHRINK_END
	kit.add_child(nb)
	var imp_box := VBoxContainer.new()
	imp_box.add_theme_constant_override("separation", 0)
	imp_box.size_flags_vertical = Control.SIZE_SHRINK_END
	kit.add_child(imp_box)
	imp_button = TextureButton.new()
	imp_button.ignore_texture_size = true
	imp_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	imp_button.custom_minimum_size = Vector2(112, 112)
	imp_button.focus_mode = Control.FOCUS_NONE
	imp_button.tooltip_text = "Dis-organiser: the time and your orders"
	imp_button.pressed.connect(UI.click)
	imp_button.pressed.connect(show_organiser)
	imp_button.mouse_entered.connect(func(): imp_button.modulate = Color(1.15, 1.12, 1.0))
	imp_button.mouse_exited.connect(func(): imp_button.modulate = Color.WHITE)
	imp_box.add_child(imp_button)
	imp_note = PanelContainer.new()
	imp_note.add_theme_stylebox_override("panel", UI.parchment_style())
	imp_note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	imp_note.offset_left = -560
	imp_note.offset_right = -24
	imp_note.offset_bottom = -150
	imp_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	imp_note.visible = false
	imp_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(imp_note)
	imp_text = Label.new()
	imp_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	imp_text.custom_minimum_size = Vector2(480, 0)
	imp_text.add_theme_font_size_override("font_size", 22)
	imp_text.add_theme_color_override("font_color", Color("3a2a16"))
	imp_note.add_child(imp_text)
	_tick_imp(0.0)

	# Bottom left, beside the little map: the duty badge.
	var open_duty := func():
		if not _busy():
			show_duty()
	var duty_icon: Control = UI.icon_button("res://assets/ui/duty.webp", "Duty", open_duty)
	duty_icon.get_child(0).focus_mode = Control.FOCUS_NONE
	duty_icon.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	duty_icon.offset_left = 20 + MINI_SIZE.x + 28
	duty_icon.offset_right = duty_icon.offset_left + 110
	duty_icon.offset_top = -140
	duty_icon.offset_bottom = -20
	root.add_child(duty_icon)

	var task_plate := PanelContainer.new()
	task_plate.add_theme_stylebox_override("panel", load("res://scripts/ui.gd").board_style())
	task_plate.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	task_plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	task_plate.offset_top = 22
	root.add_child(task_plate)
	task_label = Label.new()
	task_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	task_label.add_theme_font_size_override("font_size", 32)
	task_label.add_theme_color_override("font_color", Color("ffe3a0"))
	task_plate.add_child(task_label)
	arrow = Node2D.new()
	var arrow_art := Sprite2D.new()
	arrow_art.texture = load("res://scripts/ui.gd").pointer(false)
	arrow_art.rotation = -PI / 2.0     # painted pointing down; the arrow points along +x
	arrow_art.scale = Vector2(0.7, 0.7)
	arrow.add_child(arrow_art)
	root.add_child(arrow)

	_add_minimap(root)

	hover_label = Label.new()
	hover_label.visible = false
	hover_label.add_theme_font_size_override("font_size", 24)
	hover_label.add_theme_color_override("font_color", Color("fff4d6"))
	hover_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	hover_label.add_theme_constant_override("outline_size", 8)
	root.add_child(hover_label)

	prompt = Label.new()
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt.offset_bottom = -24
	prompt.add_theme_font_size_override("font_size", 28)
	prompt.add_theme_color_override("font_color", Color("fff4d6"))
	prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	prompt.add_theme_constant_override("outline_size", 8)
	root.add_child(prompt)


const PROPER_NAMES := ["Dibbler", "Foul Ole Ron", "Coffin Henry", "The Duck Man", "The Postmaster"]


static func _talk_to(info: Dictionary) -> String:
	## "Talk to Foul Ole Ron", "Talk to the Duck Man", "Talk to the drover" (bug sweep, 13 Dec).
	var n := str(info.get("name", "them"))
	if n in PROPER_NAMES:
		return "Talk to " + (("the " + n.substr(4)) if n.begins_with("The ") else n)
	return "Talk to the " + n.to_lower()


func _keys_dir() -> Vector2:
	# Walking with the keys was taken out (Mark, 15 Dec 2026): you walk by clicking. Kept as one
	# place so the key-walking code paths stay quiet rather than half-removed.
	return Vector2.ZERO


var _task_fit_for := ""
func _fit_task_plate() -> void:
	# A long instruction ran into the place name at top left (15 Dec play-through). Smaller type first; if it still
	# doesn't clear, it drops below the place name.
	var key := "%s|%d" % [task_label.text, int(get_viewport().get_visible_rect().size.x)]
	if key == _task_fit_for or place_label == null:
		return
	_task_fit_for = key
	var plate: Control = task_label.get_parent()
	var view_w: float = get_viewport().get_visible_rect().size.x
	var clear_left: float = place_label.get_parent().position.x + place_label.get_parent().size.x + 16.0
	var right_room: float = 150.0   # the Menu button and map tab
	var font := task_label.get_theme_font("font")
	var fitted := false
	for size in [32, 28, 24, 22]:
		task_label.add_theme_font_size_override("font_size", size)
		var w: float = font.get_string_size(task_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 40.0
		if (view_w - w) / 2.0 >= clear_left and (view_w + w) / 2.0 <= view_w - right_room:
			fitted = true
			break
	plate.offset_top = 22.0 if fitted else place_label.get_parent().position.y + place_label.get_parent().size.y + 12.0
