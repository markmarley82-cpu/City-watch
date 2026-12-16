extends Node2D
## One painted room from the browser game: walk with the keyboard or the mouse,
## look at things and talk to the shopkeeper. Coordinates are painting pixels
## (the paintings are 1536 x 1024); rooms.json stores most points as fractions.

signal exited
signal go_room(id: String)   # through an inside door to another room, such as the engraver's back room

var W := 1536.0
var H := 1024.0
const GRID_COLS := 144
const GRID_ROWS := 96
const MARGIN := 0.008
const EXIT_RADIUS := 0.05
const CELL := 192
const FOOT := Vector2(96, 184)
# Measurements on the original 1536×1024 playtest paintings. The closed leaf sits
# behind both people and the painted frame; the actor stops before the threshold.
const CLOSED_DOORS := {
	"street-cobbler": {"asset": "cobbler", "stand": Vector2(986, 785),
		"jamb": [[1097, 485], [1121, 499], [1121, 745], [1100, 762]]},
	"street-smithy": {"asset": "smithy", "stand": Vector2(1064, 690),
		"jamb": [[1116, 453], [1146, 463], [1146, 714], [1116, 730]]},
}
var _closed_door_data: Dictionary = {}
var _closed_door: Sprite2D

var data: Dictionary
var floor_poly := PackedVector2Array()
var obstacles: Array = []
var human_height := 240.0
var speed := 260.0

var painting: Texture2D
var actors: Node2D
var player: Node2D
var player_sprite: AnimatedSprite2D
var camera: Camera2D
var hotspots: Array = []
var foregrounds: Array = []
var walkable := {}

var route: Array = []
var pending_spot = null
var _click_at = null      # tests point the mouse here

var ui: CanvasLayer
var prompt: Label
var dialogue: PanelContainer
var dialogue_title: Label
var dialogue_text: Label
var dialogue_face: TextureRect
var talking := false
var shop_box: VBoxContainer
var compare: Control = null      # two documents open side by side (scripts/compare.gd)
var use_button: Button
var near_spot = null
const HOVER_DELAY := 1.0
var _hover_tip: Panel
var _hover_title: Label
var _hover_body: Label
var _hover_more_label: Label
var _hover_target = null
var _hover_wait := 0.0
var _hover_text_end := 0.0


# ---------------------------------------------------------------- setup

func build(room: Dictionary) -> void:
	data = room
	human_height = float(room.get("humanHeight", 240))
	speed = human_height * 1.1
	for v in room.get("floor", []):
		floor_poly.append(Vector2(float(v[0]), float(v[1])))
	for poly in room.get("obstacles", []):
		var o := PackedVector2Array()
		for v in poly:
			o.append(Vector2(float(v[0]), float(v[1])))
		obstacles.append(o)

	if room.has("walk"):
		# The room came with its own floor plan: a picture the same shape as the painting.
		var plan: Texture2D = load(room["walk"])
		walk_mask = plan.get_image()
		if walk_mask.is_compressed():
			walk_mask.decompress()
	# A room painted for the night as well (lit only by its own lamps) uses that painting after dusk,
	# with its foreground to match, and no extra tint over it (#351-#359, 11 Dec 2026).
	painted_night = room.has("night") and _night() > 0.5 and ResourceLoader.exists(str(room["night"]["image"]))
	if painted_night:
		room = room.duplicate()
		room["image"] = room["night"]["image"]
		if room.has("front") and ResourceLoader.exists(str(room["night"].get("front", ""))):
			room["front"] = room["night"]["front"]
		if room["night"].has("layers"):
			room["layers"] = room["night"]["layers"]
	painting = load(room["image"])
	W = float(painting.get_width())
	H = float(painting.get_height())
	var bg := Sprite2D.new()
	bg.texture = painting
	bg.centered = false
	add_child(bg)
	_add_closed_door()
	_add_room_door(room)
	_add_loops()

	actors = Node2D.new()
	actors.y_sort_enabled = true
	if painted_night:
		actors.modulate = Color(0.74, 0.72, 0.7)     # people in a lamplit room, not lit like noon
	add_child(actors)

	if room.get("npc") != null:
		_add_npc(room["npc"])
	_add_patrons(room.get("patrons", []))
	_add_floor_loops()
	_add_player(_px(room["entry"]))
	var foreground: Array = room.get("foreground", [])
	if not _closed_door_data.is_empty() and not foreground.is_empty():
		foreground = foreground.duplicate()
		var jamb: Array = _closed_door_data["jamb"]
		foreground[0] = {"mask": jamb, "base": [jamb[2], jamb[3]]}
	_add_foregrounds(foreground)
	for layer in room.get("layers", []):
		# A counter or bar on a sheet of its own: it sorts with the people, so whoever is behind it
		# stands behind it and whoever is in front stands in front.
		var piece := Sprite2D.new()
		piece.texture = load(layer["image"])
		piece.centered = false
		piece.position = Vector2(0, float(layer["y"]))
		piece.offset = Vector2(0, -float(layer["y"]))
		actors.add_child(piece)
	if room.has("front"):
		# Whatever stands between you and the floor (front walls, door frames, pillars), painted on its own sheet.
		var front := Sprite2D.new()
		front.texture = load(room["front"])
		front.centered = false
		front.z_index = 60
		if room.has("front_depth"):
			# ...and it knows how deep into the room each piece stands, so it only hides whoever is behind it.
			front_mat = ShaderMaterial.new()
			front_mat.shader = load("res://shaders/room_front.gdshader")
			front_mat.set_shader_parameter("depth_map", load(room["front_depth"]))
			front.material = front_mat
			if room.has("npc") and room["npc"].has("position") and (not room["npc"].get("optional", false) or ResourceLoader.exists(str(room["npc"]["image"]))):
				_front_body(1, _px(room["npc"]["position"]), float(room["npc"].get("relativeHeight", 1.0)))
		add_child(front)
	_add_hotspots(_cobbler_writeups(room["hotspots"]) + _loop_spots)
	_build_grid()

	camera = Camera2D.new()
	add_child(camera)
	camera.make_current()
	_fit_camera()
	get_viewport().size_changed.connect(_fit_camera)

	_build_ui(room["name"])


var loops: Array = []       # [{sprite, frames: [AtlasTexture], ms: [float], clock}]
var loop_clocks := {}       # clock name -> {"t": seconds into the cycle}


func _add_loops() -> void:
	## Small painted animations: the smith's bellows, a candle, a lantern's glass (data/room-loops.json).
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/room-loops.json"))
	if typeof(d) != TYPE_DICTIONARY:
		return
	var list: Array = d.get("rooms", {}).get(str(data.get("id", "")), [])
	var lit := _night() > 0.5
	var k := 0
	for l in list:
		if str(l.get("when", "always")) == "night" and not lit:
			continue
		# A loop painted twice (Ralph, #508/#509): its night sheet goes with the room's night painting.
		var sheet := str(l["sheet"])
		if painted_night and ResourceLoader.exists(str(l.get("night_sheet", ""))):
			sheet = str(l["night_sheet"])
		if not ResourceLoader.exists(sheet):
			continue
		var tex: Texture2D = load(sheet)
		var cell := Vector2(float(l["cell"][0]), float(l["cell"][1]))
		var row := float(l.get("row", 0))       # a sheet with more than one loop on it: which row plays
		var frames: Array = []
		for i in int(l["frames"]):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(Vector2(i * cell.x, row * cell.y), cell)
			frames.append(at)
		var ms: Array = []
		if l.has("ms"):
			for m in l["ms"]:
				ms.append(float(m) / 1000.0)
		else:
			for i in frames.size():
				ms.append(1.0 / float(l.get("fps", 6.0)))
		var spr := Sprite2D.new()
		spr.centered = false
		spr.texture = frames[0]
		spr.position = Vector2(float(l["at"][0]), float(l["at"][1]))
		if l.has("foot"):
			# Something on the floor (a dog in his bed): it sorts with the people, by where it meets the floor,
			# so you walk in front of it or behind it. Added to the people once they exist (_add_floor_loops).
			var foot := Vector2(float(l["foot"][0]), float(l["foot"][1]))
			spr.position += foot
			spr.offset = -foot
			_floor_loops.append(spr)
			if l.has("block"):
				# ...and you walk round it, not through it: an oval on the floor (painting pixels).
				_loop_blocks.append([Vector2(spr.position.x / W, spr.position.y / H),
					Vector2(float(l["block"][0]) / W, float(l["block"][1]) / H)])
			if l.get("spot") is Dictionary:
				var spot: Dictionary = (l["spot"] as Dictionary).duplicate()
				spot["_sprite"] = spr
				_loop_spots.append(spot)
		else:
			add_child(spr)
		var clock := str(l.get("clock", "loop%d" % k))
		if not loop_clocks.has(clock):
			loop_clocks[clock] = {"t": randf() * 0.5}
		loops.append({"sprite": spr, "frames": frames, "ms": ms, "clock": clock})
		k += 1


var _floor_loops: Array = []    # loop sprites that stand on the floor and sort with the people
var _loop_blocks: Array = []    # [centre, radii] as fractions of the painting: floor the loops take up
var _loop_spots: Array = []     # hotspots that belong to a loop (hover the dog himself)
var _side_hints := {}           # hotspot key -> a line saying a side quest wants this thing (before you take it on)


func _add_floor_loops() -> void:
	for spr in _floor_loops:
		if painted_night:
			# The people are dimmed for a lamplit room; this sheet is already painted for the night.
			spr.modulate = Color(1.0 / 0.74, 1.0 / 0.72, 1.0 / 0.7)
		actors.add_child(spr)


func _tick_loops(delta: float) -> void:
	for c in loop_clocks:
		loop_clocks[c]["t"] = float(loop_clocks[c]["t"]) + delta
	for l in loops:
		var ms: Array = l["ms"]
		var total := 0.0
		for m in ms:
			total += float(m)
		var t := fmod(float(loop_clocks[l["clock"]]["t"]), total)
		var i := 0
		while i < ms.size() - 1 and t >= float(ms[i]):
			t -= float(ms[i])
			i += 1
		(l["sprite"] as Sprite2D).texture = l["frames"][i]


func _add_room_door(room: Dictionary) -> void:
	## A closed door painted over a black doorway (#473-#479): night version after dark, or the day one dimmed.
	if not room.get("closed_door") is Dictionary:
		return
	var d: Dictionary = room["closed_door"]
	var night := _night() > 0.5
	var path := str(d.get("night", "")) if night and d.has("night") else str(d["image"])
	if not ResourceLoader.exists(path):
		return
	var leaf := Sprite2D.new()
	leaf.texture = load(path)
	leaf.centered = false
	if night and not d.has("night"):
		var t = d.get("tint")   # how much the room darkens at night round the doorway (tools/godot-closed-doors.py)
		leaf.modulate = Color(t[0], t[1], t[2]) if t is Array else Color(0.78, 0.66, 0.58)
	add_child(leaf)


func _add_closed_door() -> void:
	if not is_equal_approx(W, 1536.0) or not is_equal_approx(H, 1024.0):
		return
	_closed_door_data = CLOSED_DOORS.get(str(data.get("id", "")), {})
	if _closed_door_data.is_empty():
		return
	var stand: Vector2 = _closed_door_data["stand"]
	# This room's instance uses the corrected point for arrival, keyboard exit and click routing.
	if can_stand(stand):
		data["entry"] = [stand.x / W, stand.y / H]
	var asset := "res://assets/rooms/fx/%s-door-closed.webp" % _closed_door_data["asset"]
	if not ResourceLoader.exists(asset):
		return
	_closed_door = Sprite2D.new()
	_closed_door.texture = load(asset)
	_closed_door.centered = false
	add_child(_closed_door)


func _fit_camera() -> void:
	# Show the whole painting, centred.
	var view := get_viewport_rect().size
	if data.has("show"):
		# A big room: show this much of the painting's height and follow you round it.
		var zf := view.y / float(data["show"])
		camera.zoom = Vector2(zf, zf)
		_follow_camera()
		return
	var z := minf(view.x / W, view.y / H)
	camera.zoom = Vector2(z, z)
	camera.position = Vector2(W / 2.0, H / 2.0)
	if data.get("frame") is Array:
		# Painted small on a big canvas: frame the painting, with a margin, at most half as big again so the
		# paint stays sharp (13 Dec, the Scrivener's office).
		var f: Array = data["frame"]
		var box := Rect2(Vector2(f[0], f[1]), Vector2(f[2] - f[0], f[3] - f[1])).grow(60.0)
		var zf := minf(minf(view.x / box.size.x, view.y / box.size.y), z * 1.5)
		camera.zoom = Vector2(zf, zf)
		camera.position = box.get_center()


func _follow_camera() -> void:
	if camera == null or player == null or not data.has("show"):
		return
	var half := get_viewport_rect().size / camera.zoom / 2.0
	var want := player.position + Vector2(0, -human_height * 0.45)
	want.x = W / 2.0 if half.x * 2.0 >= W else clampf(want.x, half.x, W - half.x)
	want.y = H / 2.0 if half.y * 2.0 >= H else clampf(want.y, half.y, H - half.y)
	camera.position = want


func _add_patrons(list: Array) -> void:
	## Regulars standing about: street figures, idling. Scenery, not for talking to.
	var P = load("res://scripts/street_people.gd")
	for pt in list:
		var info = null
		for x in P.PEOPLE:
			if x["id"] == pt["who"]:
				info = x
		if info == null:
			continue
		var spr := AnimatedSprite2D.new()
		spr.sprite_frames = P.frames_for(info)
		spr.centered = false
		spr.offset = -(info["foot"] as Vector2)
		var k: float = human_height * 0.86 * (float(info["height"]) / 57.0) / float(info["visible"])
		spr.scale = Vector2(k, k)
		spr.flip_h = pt.get("flip", false)
		spr.play("idle")
		spr.frame = int(pt.get("frame", 0))
		var holder := Node2D.new()
		holder.position = _px(pt["position"])
		holder.add_child(_shadow())
		holder.add_child(spr)
		actors.add_child(holder)


var _keeper_sprite: Sprite2D


func _add_npc(npc: Dictionary) -> void:
	var s := Sprite2D.new()
	s.texture = load(npc["image"])
	if npc.has("region"):
		# One figure from a character sheet (the first standing frame).
		var at := AtlasTexture.new()
		at.atlas = s.texture
		at.region = Rect2(npc["region"][0], npc["region"][1], npc["region"][2], npc["region"][3])
		s.texture = at
	s.centered = false
	s.offset = -Vector2(float(npc["footX"]), float(npc["footY"]))
	var k := human_height * float(npc.get("relativeHeight", 1.0)) / float(npc["visibleHeight"])
	s.scale = Vector2(k, k)
	var holder := Node2D.new()
	holder.position = _px(npc["position"])
	holder.add_child(_shadow())
	holder.add_child(s)
	actors.add_child(holder)
	_keeper_sprite = s


var _player_armoured := false


func _add_player(at: Vector2) -> void:
	var frames := SpriteFrames.new()
	var g = get_tree().root.get_node_or_null("Game")
	var Looks = load("res://scripts/looks.gd")
	_player_armoured = Looks.has_breastplate(g)
	var tex: Texture2D = Looks.room_sheet(_look(), _player_armoured)
	# Row 0 is the idle loop (200 ms a frame), row 1 the walk (100 ms a frame).
	for anim in [["idle", 0, 5.0], ["walk", 1, 10.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = Rect2(c * Looks.CELL.x, anim[1] * Looks.CELL.y, Looks.CELL.x, Looks.CELL.y)
			frames.add_frame(anim[0], a)
	player_sprite = AnimatedSprite2D.new()
	player_sprite.sprite_frames = frames
	player_sprite.centered = false
	var look := _look()
	player_sprite.offset = -Looks.foot(look)
	var k: float = human_height * float(look["size"]) / float(look["visible"])
	player_sprite.scale = Vector2(k, k)
	player_sprite.play("idle")
	player = Node2D.new()
	player.position = at
	player.add_child(_shadow())
	player.add_child(player_sprite)
	actors.add_child(player)
	if g != null and not g.changed.is_connected(_refresh_player_armour):
		g.changed.connect(_refresh_player_armour)


func _refresh_player_armour() -> void:
	if not is_instance_valid(player_sprite):
		return
	var g = get_tree().root.get_node_or_null("Game")
	var Looks = load("res://scripts/looks.gd")
	var armoured: bool = Looks.has_breastplate(g)
	if armoured == _player_armoured:
		return
	_player_armoured = armoured
	Looks.set_room_atlas(player_sprite.sprite_frames, Looks.room_sheet(_look(), armoured))


func _look() -> Dictionary:
	var g = get_tree().root.get_node_or_null("Game")
	return load("res://scripts/looks.gd").current(g) if g != null else load("res://scripts/looks.gd").LIST["human"]


func _shadow() -> Node2D:
	return load("res://scripts/ui.gd").shadow(human_height * 0.12, human_height * 0.045, 0.55)


func _add_foregrounds(list: Array) -> void:
	# Bits of the painting (door jambs, counters) cut out and drawn again on top,
	# so you can walk behind them. Shown only while the player is behind.
	for f in list:
		var mask := PackedVector2Array()
		for v in f["mask"]:
			mask.append(Vector2(float(v[0]), float(v[1])))
		var base := PackedVector2Array()
		for v in f["base"]:
			base.append(Vector2(float(v[0]), float(v[1])))
		var p := Polygon2D.new()
		p.texture = painting
		p.polygon = mask
		p.uv = mask
		p.z_index = 5
		p.visible = false
		add_child(p)
		foregrounds.append({"poly": p, "base": base})


func _cobbler_writeups(list: Array) -> Array:
	if str(data.get("id")) not in ["street-cobbler", "lm-shop-cobbler"]:
		return list
	var copy := list.duplicate(true)
	for h in copy:
		if str(h["title"]) in ["The wall of boots", "Shelves of boots"]:
			h["text"] = "Thin soles beside thick stitched boots. The cheap pair is already curling at the heel."
		elif h["kind"] == "talk":
			h["text"] = "Thin soles cost less today, officer. Good stitched ones won’t have you paying twice by next winter."
	return copy


func _add_hotspots(list: Array) -> void:
	var game = get_tree().root.get_node_or_null("Game") if is_inside_tree() else null
	for h0 in list:
		var h: Dictionary = h0
		# A spot whose name the story gives later: Mark Ledgsay Senior's portrait is "a family portrait" till then (#394).
		# Only once the story has named him: the proved endings, not the one where you stopped it early (#411).
		var done_case: Dictionary = game.state.get("completed", {}).get(str(h.get("after", "")), {}) if game != null else {}
		if h.has("title_after") and not done_case.is_empty() and str(done_case.get("finding", "")).begins_with(str(h.get("after_finding", ""))):
			h = h.duplicate()
			h["title"] = h["title_after"]
		hotspots.append(h)
		var stand := _px(h["stand"])
		var m := Node2D.new()
		m.position = stand + Vector2(0, -human_height * 0.2)
		if h.get("kind", "") == "talk" and data.get("npc") != null:
			# The mark for somebody to talk to hangs over their own head, not over the spot you stand on.
			m.position = _keeper_top() + Vector2(0, -human_height * 0.1)
		m.z_index = 6
		var d := Sprite2D.new()
		d.texture = load("res://scripts/ui.gd").pointer(false)
		d.scale = Vector2(0.36, 0.36)
		m.add_child(d)
		add_child(m)
		markers[str(h.get("id", h["title"]))] = d
	_case_refresh()


func _keeper_top() -> Vector2:
	var npc: Dictionary = data["npc"]
	return _px(npc["position"]) + Vector2(0, -human_height * float(npc.get("relativeHeight", 1.0)))


func _on_keeper(at: Vector2) -> bool:
	## Is this point on the keeper's own figure (with a little to spare)?
	if data.get("npc") == null:
		return false
	var feet := _px(data["npc"]["position"])
	var tall: float = human_height * float(data["npc"].get("relativeHeight", 1.0))
	return absf(at.x - feet.x) < tall * 0.34 and at.y > feet.y - tall * 1.2 and at.y < feet.y + tall * 0.12


func _hover_on_keeper(at: Vector2) -> bool:
	# The forgiving talk-click box also includes clear space around the sprite.
	# Only drawn keeper pixels should take hover away from a painted prop.
	return is_instance_valid(_keeper_sprite) and _keeper_sprite.is_visible_in_tree() \
		and _keeper_sprite.is_pixel_opaque(_keeper_sprite.to_local(to_global(at)))


# ---------------------------------------------------------------- the case in hand, indoors
# A case place can be inside a building (its entry in city-cases.json names the door, and which
# thing in the room the lead belongs to). While that lead is open, that marker turns red and
# using it plays the case's scene instead of the usual look or chat.

var markers := {}
var case_spots := {}        # hotspot id -> the lead waiting there


func _case_refresh() -> void:
	case_spots = {}
	var game = get_tree().root.get_node_or_null("Game")
	var UI = load("res://scripts/ui.gd")
	if game != null and game.active_case() != null:
		for open_lead in game.open_leads(game.active_case(), game.active()):
			var lead: Dictionary = open_lead
			if lead.has("file"):
				continue
			var place = game.cases_data["places"].get(lead["place"])
			if place == null or not place.has("door") or str(place["door"]) != str(data.get("door", "")):
				continue
			# A place in a room further in (the engraver's back room): from the front room the keeper shows you through.
			if place.has("room") and str(place["room"]) != str(data.get("id", "")):
				lead = {"go": str(place["room"]), "place": lead["place"], "label": str(place.get("through", "Go through")),
					"scene": {"id": "go-" + str(place["room"]), "spot": "talk", "label": str(place.get("through", "Go through"))}}
			# "spot" says where in the room: "talk" is the keeper, a number is that thing to look at.
			var want = lead["scene"].get("spot", place.get("spot", "talk"))
			var found = null
			var looks: Array = hotspots.filter(func(h): return h["kind"] == "examine")
			if str(want) == "talk":
				for h in hotspots:
					if h["kind"] == "talk":
						found = h
			elif int(want) < looks.size():
				found = looks[int(want)]
			if found == null and not hotspots.is_empty():
				found = hotspots[0]
			if found != null and not case_spots.has(str(found.get("id", found["title"]))):
				case_spots[str(found.get("id", found["title"]))] = lead
	_side_hints = {}
	if game != null and game.active() == null:
		# A side quest waiting out in the street for its thing in here: the tip says so (Mark, 15 Dec: "some of the
		# tooltips should be useful"). Nothing on the thing itself changes until you take the quest on.
		var looks2: Array = hotspots.filter(func(h): return h["kind"] == "examine")
		for c in game.available_cases():
			if not c.get("side", false):
				continue
			for sc in c["scenes"]:
				var pl = game.cases_data["places"].get(sc["place"])
				if pl == null or str(pl.get("door", "")) != str(data.get("door", "")):
					continue
				var want2 = sc.get("spot", pl.get("spot", "talk"))
				if str(want2) == "talk" or int(want2) >= looks2.size():
					continue
				var h2: Dictionary = looks2[int(want2)]
				var where: String = game.place_name(str(c["starter"]["place"]))
				_side_hints[str(h2.get("id", h2["title"]))] = "Somebody has been asking for the Watch about this. Try %s." % where
	for h in hotspots:
		var key := str(h.get("id", h["title"]))
		(markers[key] as Sprite2D).visible = not _flavour_only(h)
		(markers[key] as Sprite2D).texture = UI.pointer(case_spots.has(key))
		(markers[key] as Sprite2D).scale = Vector2(0.5, 0.5) if case_spots.has(key) else Vector2(0.36, 0.36)


func _case_at(spot: Dictionary):
	return case_spots.get(str(spot.get("id", spot.get("title", ""))))


func _flavour_only(spot: Dictionary) -> bool:
	return spot.get("kind") == "examine" and _case_at(spot) == null


func _hotspot_gap(at: Vector2, spot: Dictionary, over_keeper = null) -> float:
	# over_keeper: true/false from the caller, or left out to use the keeper's talk box (#491).
	if over_keeper == null:
		over_keeper = _on_keeper(at)
	var stand := _px(spot["stand"])
	if spot.get("kind") == "talk" and data.get("npc") != null:
		return minf(at.distance_to(_keeper_top() + Vector2(0, -human_height * 0.1)), at.distance_to(stand) + 12.0)
	if spot.get("_sprite") is Sprite2D and not over_keeper:
		var spr: Sprite2D = spot["_sprite"]
		if is_instance_valid(spr) and spr.is_visible_in_tree() and spr.is_pixel_opaque(spr.to_local(to_global(at))):
			return 0.0      # on the drawn thing itself (Ralph): he lies in front of the shelves, so he wins
	var piece := _hover_piece(at, str(spot.get("id", ""))) if not over_keeper else PackedVector2Array()
	if not piece.is_empty():
		# On the painted thing itself (#454/#455 outlines). Where two overlap, the smaller one is the one in
		# front (the abacus on the counter, the dome on the deli case), so it wins by a hair.
		return sqrt(_poly_area(piece)) * 0.0001
	var gap := minf(at.distance_to(stand + Vector2(0, -human_height * 0.2)), at.distance_to(stand) + 12.0)
	# The thing itself, not just the floor in front of it (Mark's play test, 13 Dec: "I'm not seeing any
	# tooltips"). Things stand behind and above where you stand to look at them.
	var top := stand + Vector2(0, -human_height * 1.3)
	var on_line: Vector2 = Geometry2D.get_closest_point_to_segment(at, stand, top)
	gap = minf(gap, at.distance_to(on_line) + 8.0)
	if spot.has("look"):
		gap = minf(gap, at.distance_to(_px(spot["look"])) - 10.0)      # a spot with its own mark: the portrait's frame (#411)
	return gap


func _keeper_gap(at: Vector2) -> float:
	for spot in hotspots:
		if spot.get("kind") == "talk":
			return _hotspot_gap(at, spot, true)
	return 0.0


# ---- hover outlines (ChatGPT #454/#455; Mark, 13 Dec: "only when hovered over should light up") ----
static var _shapes: Dictionary = {}
var _shape_polygons := {}   # resolved key -> parsed polygons, local to this room
var _outlines := {}         # resolved key -> Sprite2D, made on first hover
var _outline_tweens := {}   # Sprite2D -> active fade
var _lit_outline: Sprite2D = null


static var _over_front_cache = null


static func _over_front() -> Dictionary:
	if _over_front_cache == null:
		_over_front_cache = {}
		if FileAccess.file_exists("res://data/hover-over-front.json"):
			var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/hover-over-front.json"))
			if d is Dictionary:
				_over_front_cache = d
	return _over_front_cache


func _hover_key(id: String) -> String:
	if _shapes.is_empty():
		if FileAccess.file_exists("res://data/hover-shapes.json"):
			var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://data/hover-shapes.json"))
			if manifest is Dictionary:
				_shapes = manifest
		_shapes["_loaded"] = true
	var scoped := "%s--%s" % [str(data.get("id", "")), id]
	return scoped if _shapes.has(scoped) else id


func _hover_polygons(id: String) -> Array[PackedVector2Array]:
	var key := _hover_key(id)
	if _shape_polygons.has(key):
		return _shape_polygons[key]
	var result: Array[PackedVector2Array] = []
	var raw = _shapes.get(key, [])
	if raw is Array and not raw.is_empty() and raw[0] is Array and not raw[0].is_empty():
		# Older manifests store one polygon directly; newer art may span disconnected pieces.
		var polys: Array = raw if raw[0][0] is Array else [raw]
		for poly in polys:
			var points := PackedVector2Array()
			for q in poly:
				points.append(Vector2(float(q[0]), float(q[1])))
			if points.size() >= 3:
				result.append(points)
	_shape_polygons[key] = result
	return result


func _hover_piece(at: Vector2, id: String) -> PackedVector2Array:
	for poly in _hover_polygons(id):
		if Geometry2D.is_point_in_polygon(at, poly):
			return poly
	return PackedVector2Array()


func _poly_area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		a += p[i].x * p[(i + 1) % p.size()].y - p[(i + 1) % p.size()].x * p[i].y
	return absf(a) * 0.5


func _hover_case_marker(at: Vector2) -> bool:
	if case_spots.is_empty():
		return false
	for spot in hotspots:
		if _case_at(spot) == null:
			continue
		var stand := _px(spot["stand"])
		var marker := stand + Vector2(0, -human_height * 0.2)
		if spot.get("kind") == "talk" and data.get("npc") != null:
			marker = _keeper_top() + Vector2(0, -human_height * 0.1)
		if minf(at.distance_to(marker), at.distance_to(stand) + 12.0) < 50.0:
			return true
	return false


func _outline_fade(sprite: Sprite2D, alpha: float) -> void:
	var old: Tween = _outline_tweens.get(sprite)
	if old != null:
		old.kill()
	var tween := sprite.create_tween()
	_outline_tweens[sprite] = tween
	tween.tween_property(sprite, "modulate:a", alpha, 0.12)
	tween.tween_callback(func():
		_outline_tweens.erase(sprite)
		if sprite != _lit_outline: sprite.hide())


func _show_outline(spot) -> void:
	var want: Sprite2D = null
	if spot != null:
		var key := _hover_key(str(spot.get("id", "")))
		if not _outlines.has(key):
			var path := "res://assets/rooms/outlines/%s.webp" % key
			var sprite: Sprite2D = null
			if ResourceLoader.exists(path):
				sprite = Sprite2D.new()
				sprite.texture = load(path)
				sprite.centered = false
				sprite.modulate.a = 0.0
				sprite.visible = false
				if _over_front().has(key):
					sprite.z_index = 61   # its own prop is in the front sheet: above it (#483)
					if front_mat != null:
						# ...and, like the front sheet, it lets whoever stands in front of the thing show
						# through (15 Dec: the Smithy counter's line crossed the recruit).
						sprite.material = front_mat
					add_child(sprite)
				else:
					# Drawn with the painting, just under the people (15 Dec): people are always drawn over the
					# painted furniture, so whoever stands at a thing covers its outline as they cover the thing.
					add_child(sprite)
					move_child(sprite, actors.get_index())
			_outlines[key] = sprite
		want = _outlines[key]
	if want == _lit_outline:
		return
	var off := _lit_outline
	_lit_outline = want
	if is_instance_valid(off):
		_outline_fade(off, 0.0)
	if want != null:
		want.show()
		_outline_fade(want, 1.0)


func _clear_hover() -> void:
	_hover_wait = 0.0
	_hover_target = null
	if _hover_tip != null:
		_hover_tip.hide()


func _hover_summary(body: String) -> String:
	# The whole tip, joke and all (Mark, 14 Dec: the first sentence alone hid every punchline).
	return body.strip_edges().replace("\n", " ")


func _hover_more_available() -> bool:
	return _hover_tip.visible and _hover_target != null and _flavour_only(_hover_target) \
		and _nearest_spot() == null \
		and _frac_dist(player.position, _px(_hover_target["stand"])) <= float(_hover_target["radius"])


func _tick_hover(delta: float, at: Vector2, screen: Vector2) -> void:
	if talking or is_instance_valid(compare) or get_viewport().gui_get_hovered_control() != null:
		_show_outline(null)
		_clear_hover()
		return
	var target = null
	var nearest := 50.0
	var over_keeper := _hover_on_keeper(at)
	for spot in hotspots:
		var gap := _hotspot_gap(at, spot, over_keeper)
		if gap < nearest:
			target = spot
			nearest = gap
	var keeper_first: bool = target != null and over_keeper and _keeper_gap(at) < nearest
	var piece := PackedVector2Array()
	if target != null and _flavour_only(target) and not over_keeper and not _hover_case_marker(at):
		piece = _hover_piece(at, str(target.get("id", "")))
	_show_outline(null if piece.is_empty() else target)
	# The keeper only hides the tip when he is nearer the pointer than the thing (Mark, 13 Dec: "Do tool tips work
	# now? I've not seen any": in most shops the shelves stand right behind him and the tip never showed).
	if target == null or not _flavour_only(target) or keeper_first:
		_clear_hover()
		return
	if target != _hover_target:
		_clear_hover()
		_hover_target = target
		return
	_hover_wait += delta
	if _hover_wait < HOVER_DELAY:
		return
	var view := get_viewport_rect().size
	if not _hover_tip.visible:
		_hover_title.text = str(target["title"])
		_hover_body.text = _hover_summary(str(target["text"]))
		var hint := str(_side_hints.get(str(target.get("id", target["title"])), ""))
		if hint != "":
			_hover_body.text += "\n\n" + hint
		var width := minf(330.0, view.x - 16.0)
		var title_size := _hover_title.get_theme_font_size("font_size")
		var body_size := _hover_body.get_theme_font_size("font_size")
		var title_height := _hover_title.get_theme_font("font").get_multiline_string_size(
			_hover_title.text, HORIZONTAL_ALIGNMENT_LEFT, width - 16.0, title_size).y
		var body_height := _hover_body.get_theme_font("font").get_multiline_string_size(
			_hover_body.text, HORIZONTAL_ALIGNMENT_LEFT, width - 16.0, body_size).y
		_hover_title.position = Vector2(8, 5)
		_hover_title.size = Vector2(width - 16.0, title_height)
		_hover_body.position = Vector2(8, 7 + title_height)
		_hover_body.size = Vector2(width - 16.0, body_height)
		# The label wraps a little differently from the font's own measure, so count its real lines too:
		# otherwise the last line of a long tip was cut off (14 Dec).
		var lines := _hover_body.get_line_count()
		body_height = maxf(body_height, lines * (_hover_body.get_line_height() + _hover_body.get_theme_constant("line_spacing")))
		_hover_body.size.y = body_height
		_hover_text_end = _hover_body.position.y + body_height
		_hover_tip.size = Vector2(width, 14 + title_height + body_height)
		_hover_tip.show()
	var more := false   # the whole tip shows on hover now, so no "E for more" (Mark, 14 Dec)
	_hover_more_label.visible = more
	var more_at := _hover_text_end + 2.0
	_hover_more_label.position = Vector2(8, more_at)
	_hover_more_label.text = _e().strip_edges() + " for more"
	_hover_tip.size.y = more_at + (23.0 if more else 4.0)
	var tip_at := screen + Vector2(18, 22)
	if not piece.is_empty():
		# Beside the lit thing, not on top of it, so the outline can be seen (13 Dec).
		var box := Rect2(piece[0], Vector2.ZERO)
		for q in piece:
			box = box.expand(q)
		var xf := get_viewport().get_canvas_transform()
		var right: Vector2 = xf * Vector2(box.end.x, box.position.y)
		var left: Vector2 = xf * box.position
		tip_at = right + Vector2(14, 0)
		if tip_at.x + _hover_tip.size.x > view.x - 8:
			tip_at = Vector2(left.x - 14 - _hover_tip.size.x, left.y)
	_hover_tip.position = tip_at.clamp(Vector2(8, 8), (view - _hover_tip.size - Vector2(8, 8)).max(Vector2(8, 8)))


func _case_scene(lead: Dictionary) -> void:
	if lead.has("go"):
		go_room.emit(str(lead["go"]))
		return
	var game = get_tree().root.get_node_or_null("Game")
	var Wares = load("res://scripts/wares.gd")
	var need := str(lead["scene"].get("needs", ""))
	if need != "":
		# A lead that takes a thing from the shops: a lantern for a dark place, a pint for a dry throat.
		if Wares.count(game, need) <= 0:
			_open_dialogue(str(lead["scene"]["title"]), str(lead["scene"].get("without", "You have not got what this needs.")) + "\n\nYou need: " + str(Wares.ITEMS[need]["name"]) + ".")
			_fill_shop(false)
			return
		if need == "pint" or Wares.FIGHT_FOOD.has(need) or Wares.PARTNER_DRINK.has(need) or lead["scene"].get("spend", false):
			Wares.use_up(game, need)
	if lead["scene"].has("choice"):
		_case_choice(lead["scene"])
		return
	var r: Dictionary = game.play_scene(game.active_case(), lead["scene"])
	if lead["scene"].get("ralph", false) and _ralph_fetch(func(): _case_told(r, lead["scene"])):
		return      # told once he has got up and found the biscuit (the clue is yours already)
	_case_told(r, lead["scene"])


# ---------------------------------------------------------------- Ralph fetches a treat (art #520 D)

var _ralph := {}      # while he is out of his bed: what he is doing, and where his bed is


func _ralph_fetch(then: Callable) -> bool:
	## Ralph's Nose: the biscuit goes down by the counter, and he gets up for it, trots over and eats it,
	## leaving the bed (and what is under the blanket) behind. False if this room has no Ralph to do it.
	var entry := {}
	for l in loops:
		if str(l["clock"]) == "ralph":
			entry = l
	if entry.is_empty() or not _ralph.is_empty():
		return false
	var night := painted_night and ResourceLoader.exists("res://assets/rooms/fx/ralph-fetch-night.webp")
	var sheet := "res://assets/rooms/fx/ralph-fetch%s.webp" % ("-night" if night else "")
	var bed_path := "res://assets/rooms/fx/ralph-bed-empty%s.webp" % ("-night" if night else "")
	if not ResourceLoader.exists(sheet) or not ResourceLoader.exists(bed_path):
		return false
	var spr: Sprite2D = entry["sprite"]
	var tex: Texture2D = load(sheet)
	var rows: Array = []
	for r in 3:
		var row: Array = []
		for i in 8:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * 176, r * 144, 176, 144)
			row.append(at)
		rows.append(row)
	var bed := Sprite2D.new()
	bed.centered = false
	bed.texture = load(bed_path)
	bed.position = spr.position
	bed.offset = spr.offset
	bed.modulate = spr.modulate
	spr.get_parent().add_child(bed)
	spr.get_parent().move_child(bed, spr.get_index())     # under him while he climbs out of it
	loops.erase(entry)
	var home := spr.position
	var goal := home + Vector2(-150.0, 120.0)
	var src := {}
	for l2 in JSON.parse_string(FileAccess.get_file_as_string("res://data/room-loops.json")).get("rooms", {}).get(str(data.get("id", "")), []):
		if str(l2.get("clock", "")) == "ralph":
			src = l2
	if src.get("fetch_to") is Array:
		goal = Vector2(float(src["fetch_to"][0]), float(src["fetch_to"][1]))     # where the biscuit lands: by the counter
	# The biscuit, on the floor where you dropped it, until his nose gets there.
	var biscuit := Sprite2D.new()
	biscuit.texture = load("res://scripts/wares.gd").picture("biscuit")
	biscuit.scale = Vector2.ONE * 0.24
	biscuit.offset = Vector2(0, -40)
	biscuit.position = goal + Vector2(-26.0, 2.0)
	biscuit.modulate = spr.modulate
	spr.get_parent().add_child(biscuit)
	_ralph = {"entry": entry, "sprite": spr, "bed": bed, "rows": rows, "home": home, "goal": goal,
		"phase": "up", "t": 0.0, "then": then, "biscuit": biscuit}
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null:
		a.play("ui", 0.5)
	return true


func _tick_ralph(delta: float) -> void:
	if _ralph.is_empty():
		return
	var spr: Sprite2D = _ralph["sprite"]
	if not is_instance_valid(spr):
		_ralph = {}
		return
	_ralph["t"] = float(_ralph["t"]) + delta
	var t := float(_ralph["t"])
	var rows: Array = _ralph["rows"]
	match str(_ralph["phase"]):
		"up":
			# up out of the bed, a stretch, ears up
			spr.texture = rows[0][mini(int(t / 0.13), 7)]
			if t >= 8 * 0.13 + 0.2:
				_ralph["phase"] = "trot"; _ralph["t"] = 0.0
		"trot", "back":
			var to: Vector2 = _ralph["goal"] if str(_ralph["phase"]) == "trot" else _ralph["home"]
			var step := to - spr.position
			spr.flip_h = step.x < 0.0          # painted trotting right
			spr.texture = rows[1][int(t / 0.09) % 8]
			if step.length() <= 120.0 * delta:
				spr.position = to
				if str(_ralph["phase"]) == "trot":
					_ralph["phase"] = "eat"; _ralph["t"] = 0.0
					if is_instance_valid(_ralph["biscuit"]):
						(_ralph["biscuit"] as Node).queue_free()     # his eating frames have it from here
				else:
					_ralph_home()
			else:
				spr.position += step.normalized() * 120.0 * delta
		"eat":
			# nose down, the biscuit, a wag; he stays at it while you lift his blanket and read
			spr.texture = rows[2][int(t / 0.14) % 8]
			var then: Callable = _ralph["then"]
			if then.is_valid() and t > 1.7:
				_ralph["then"] = Callable()      # you watch him at it a moment, then the words
				then.call()
			if t > 3.0 and not then.is_valid() and not talking and (compare == null or not is_instance_valid(compare)):
				_ralph["phase"] = "back"; _ralph["t"] = 0.0


func _ralph_home() -> void:
	## Back in his bed, and the usual sleepy loop again.
	var spr: Sprite2D = _ralph["sprite"]
	spr.flip_h = false
	spr.position = _ralph["home"]
	if is_instance_valid(_ralph["bed"]):
		(_ralph["bed"] as Node).queue_free()
	loops.append(_ralph["entry"])
	_ralph = {}


func _case_choice(scene: Dictionary) -> void:
	## A decision to make, indoors: what is before you, then a button for each thing you could do.
	var game = get_tree().root.get_node_or_null("Game")
	var UI = load("res://scripts/ui.gd")
	_open_dialogue(str(scene["title"]), str(scene.get("text", "")) + "\n\n" + str(scene["choice"]["prompt"]))
	_fill_shop(false)
	for o in scene["choice"]["options"]:
		var pick := func():
			var r: Dictionary = game.choose(game.active_case(), scene, o)
			_case_told(r, scene)
		var b: Button = UI.leather_button(str(o["label"]) + ((" — " + str(o["tradeoff"])) if o.has("tradeoff") else ""), pick, 20)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 52)
		shop_box.add_child(b)


func _case_told(r: Dictionary, scene: Dictionary) -> void:
	var game = get_tree().root.get_node_or_null("Game")
	var lead := {"scene": scene}
	var body := str(r["text"])
	for n in r["notes"]:
		body += "\n\n" + str(n)
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null and not (r["notes"] as Array).is_empty():
		a.play("clue")
	# The thing the case turns on, drawn beside the words when there is a picture of it.
	var shown = game.active_case().get("picture") if game.active_case() != null else null
	if shown == null:
		shown = lead["scene"].get("picture")
	var sheet := "res://assets/ui/case-evidence.webp"
	if shown != null and ResourceLoader.exists(sheet):
		var cut := AtlasTexture.new()
		cut.atlas = load(sheet)
		cut.region = Rect2(int(shown) * 128, 0, 128, 128)
		dialogue_face.texture = cut
		dialogue_face.visible = true
	elif str(scene.get("spot", "")) == "talk" and data.get("npc") != null:
		# Said by the keeper: their face beside the words, when there is a portrait (the Ledgsays, #378).
		var face := _keeper_face()
		if face != "":
			dialogue_face.texture = load(face)
			dialogue_face.visible = true
	_open_dialogue(str(r["title"]), body)
	_fill_shop(false)
	_case_refresh()
	if scene.has("show") and ResourceLoader.exists(str(scene["show"])):
		# The thing itself, to look at closely (art #520 E): the register page, the note, the tickets.
		var path := str(scene["show"])
		shop_box.add_child(load("res://scripts/ui.gd").leather_button("Look at it closely", func(): open_picture(path), 22))
	# Something here to set beside what you already hold? Then you can look at the two together.
	var Compare = load("res://scripts/compare.gd")
	var which: String = Compare.after_scene(str(game.active_case()["id"]), str(scene["id"])) if game.active_case() != null else ""
	if which != "":
		var it: Dictionary = Compare.items()[which]
		var look := func():
			if compare == null or not is_instance_valid(compare):
				compare = Compare.open(ui, game, which)
				compare.closed.connect(func(): compare = null)
		shop_box.add_child(load("res://scripts/ui.gd").leather_button(str(it["again"] if Compare.is_found(game, which) else it["offer"]), look, 22))


func open_picture(path: String) -> void:
	## One piece of evidence held up to look at, as on the street (city.gd). Click, E or Esc puts it away.
	if compare != null and is_instance_valid(compare):
		return
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(shade)
	var pic := TextureRect.new()
	pic.texture = load(path)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pic.offset_left = 160; pic.offset_right = -160; pic.offset_top = 90; pic.offset_bottom = -110
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(pic)
	var hint := Label.new()
	hint.text = "Click, %s or %s to put it away" % [_key("interact"), _key("leave")]
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_color", Color("e2c98f"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -80; hint.offset_bottom = -40
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(hint)
	ui.add_child(holder)
	compare = holder
	var close := func():
		if is_instance_valid(holder):
			compare = null
			holder.queue_free()
	holder.set_meta("close", close)
	shade.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: close.call_deferred())


# ---------------------------------------------------------------- walking rules
# Ported from the browser game's room-core.mjs so rooms behave the same.

func _e() -> String:
	var a = get_tree().root.get_node_or_null("Audio")
	return "[%s]  " % (a.key_name("interact") if a != null else "E")


func _px(v) -> Vector2:
	return Vector2(float(v[0]) * W, float(v[1]) * H)


var walk_mask: Image       # for rooms painted with a floor plan: white where you can stand
var front_mat: ShaderMaterial


func _front_body(slot: int, feet: Vector2, tall := 1.0) -> void:
	## Tell the front layer where somebody stands, so pieces behind them do not cover them.
	## `tall` is their height against a human: a troll needs a bigger space, a dwarf a smaller one.
	if front_mat == null:
		return
	var half := human_height * 0.36 * maxf(1.0, tall)
	var box := Vector4((feet.x - half) / W, (feet.y - human_height * 1.12 * tall) / H, (feet.x + half) / W, (feet.y + 8.0) / H)
	front_mat.set_shader_parameter("body%d" % slot, box)
	front_mat.set_shader_parameter("feet%d" % slot, feet.y / H)


func _inside(q: Vector2) -> bool:
	if not _closed_door_data.is_empty() and _on_exit_door(Vector2(q.x * W, q.y * H)):
		return false
	for b in _loop_blocks:
		var r: Vector2 = (q - (b[0] as Vector2)) / (b[1] as Vector2)
		if r.length_squared() < 1.0:
			return false
	if walk_mask != null:
		var x := int(q.x * walk_mask.get_width())
		var y := int(q.y * walk_mask.get_height())
		if x < 0 or y < 0 or x >= walk_mask.get_width() or y >= walk_mask.get_height():
			return false
		return walk_mask.get_pixel(x, y).r > 0.5
	if not Geometry2D.is_point_in_polygon(q, floor_poly):
		return false
	for o in obstacles:
		if Geometry2D.is_point_in_polygon(q, o):
			return false
	return true


func can_stand(p: Vector2) -> bool:
	var q := Vector2(p.x / W, p.y / H)
	for d in [Vector2.ZERO, Vector2(MARGIN, 0), Vector2(-MARGIN, 0), Vector2(0, MARGIN), Vector2(0, -MARGIN)]:
		if not _inside(q + d):
			return false
	return true


func _frac_dist(a: Vector2, b: Vector2) -> float:
	return Vector2((b.x - a.x) / W, (b.y - a.y) / H).length()


func segment_clear(a: Vector2, b: Vector2) -> bool:
	var steps := maxi(1, ceili(_frac_dist(a, b) / 0.003))
	for i in steps + 1:
		if not can_stand(a.lerp(b, float(i) / steps)):
			return false
	return true


func _build_grid() -> void:
	for y in GRID_ROWS:
		for x in GRID_COLS:
			var p := Vector2((x + 0.5) / GRID_COLS * W, (y + 0.5) / GRID_ROWS * H)
			if can_stand(p):
				walkable[y * GRID_COLS + x] = p


func _nearest_node(p: Vector2, limit: float, need_clear: bool) -> int:
	var best := -1
	var d := limit
	for id in walkable:
		var q: Vector2 = walkable[id]
		var n := _frac_dist(p, q)
		if n < d and (not need_clear or segment_clear(p, q)):
			d = n
			best = id
	return best


func pathfind(start: Vector2, goal: Vector2) -> Array:
	if not can_stand(goal):
		return []
	if segment_clear(start, goal):
		return [goal]
	var from := _nearest_node(start, 0.035, true)
	var to := _nearest_node(goal, 0.035, true)
	if from < 0 or to < 0:
		return []
	var previous := {from: -1}
	var queue: Array = [from]
	var i := 0
	while i < queue.size() and not previous.has(to):
		var a: int = queue[i]
		i += 1
		var x := a % GRID_COLS
		var y := a / GRID_COLS
		for dir in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			var nx: int = x + dir.x
			var ny: int = y + dir.y
			if nx < 0 or nx >= GRID_COLS or ny < 0 or ny >= GRID_ROWS:
				continue
			var b := ny * GRID_COLS + nx
			if not walkable.has(b) or previous.has(b):
				continue
			if dir.x != 0 and dir.y != 0 and (not walkable.has(y * GRID_COLS + nx) or not walkable.has(ny * GRID_COLS + x)):
				continue
			previous[b] = a
			queue.append(b)
	if not previous.has(to):
		return []
	var out: Array = []
	var id: int = to
	while id != -1:
		out.push_front(walkable[id])
		id = previous[id]
	out.append(goal)
	return _smooth(start, out)


func _smooth(start: Vector2, points: Array) -> Array:
	# Skip grid corners when a straight line is clear, so walking looks natural.
	var out: Array = []
	var from := start
	var i := 0
	while i < points.size():
		var j := points.size() - 1
		while j > i and not segment_clear(from, points[j]):
			j -= 1
		out.append(points[j])
		from = points[j]
		i = j + 1
	return out


# ---------------------------------------------------------------- play

var breath: AnimatedSprite2D
var breath_wait := 1.5


func _tick_breath(delta: float) -> void:
	## In a cold room you can see your breath: one small puff from the mouth every few seconds.
	if not data.has("breath"):
		return
	if breath == null:
		var sheet: Texture2D = load("res://assets/rooms/fx-breath.webp")
		if sheet == null:
			data.erase("breath")
			return
		var frames := SpriteFrames.new()
		frames.add_animation("puff")
		frames.set_animation_speed("puff", 12.0)
		frames.set_animation_loop("puff", false)
		for c in 8:
			var a := AtlasTexture.new()
			a.atlas = sheet
			a.region = Rect2(c * 128, 0, 128, 128)
			frames.add_frame("puff", a)
		breath = AnimatedSprite2D.new()
		breath.sprite_frames = frames
		breath.centered = false
		breath.visible = false
		breath.z_index = 1
		breath.animation_finished.connect(func(): breath.visible = false)
		player.add_child(breath)
	breath_wait -= delta
	if breath_wait > 0.0 or breath.visible:
		return
	breath_wait = randf_range(2.6, 3.8)
	if player.position.x > float(data["breath"]) * W:
		return
	# The sheet faces right with the mouth at (38, 80) in each cell; the watchman faces left unless flipped.
	var right: bool = player_sprite.flip_h
	var k := 0.8 * human_height / 228.0
	breath.scale = Vector2(k, k)
	breath.flip_h = not right
	# Where the mouth is, from the feet, as a share of a human's height: it differs by the body.
	var tall := float(_look().get("size", 1.0))
	var m := Vector2(0.053, 0.86)
	if tall < 0.85:
		m = Vector2(0.035, 0.579)
	elif tall > 1.15:
		m = Vector2(0.127, 1.105)
	var mouth := Vector2((m.x if right else -m.x) * human_height, -m.y * human_height)
	breath.position = mouth - Vector2((38.0 if right else 89.0) * k, 80.0 * k)
	breath.visible = true
	breath.frame = 0
	breath.play("puff")


func _process(delta: float) -> void:
	_tick_room_light(delta)
	_tick_loops(delta)
	_tick_ralph(delta)
	_tick_breath(delta)
	_follow_camera()
	_front_body(0, player.position, float(_look().get("size", 1.0)))
	_tick_hover(delta, get_global_mouse_position(), get_viewport().get_mouse_position())
	if compare != null and is_instance_valid(compare):
		if compare.has_meta("close") and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("leave")):
			(compare.get_meta("close") as Callable).call()
		return      # the notebook is open on the two documents: the room waits
	if talking:
		if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("leave"):
			_close_dialogue()
		return
	if Input.is_action_just_pressed("leave"):
		exited.emit()
		return

	var start := player.position
	var dir := _keys_dir()
	if dir != Vector2.ZERO:
		route.clear()
		pending_spot = null
		var dist: float = speed * delta * (1.5 if Input.is_action_pressed("run") else 1.0)
		var tries: Array = [dir.normalized()]
		# Against a wall or a counter, slide along the way the room runs.
		var slides: Array = []
		for axis in [Vector2(0.894, 0.447), Vector2(0.894, -0.447)]:
			var along: float = dir.normalized().dot(axis)
			if absf(along) > 0.15:
				slides.append([absf(along), axis * signf(along)])
		slides.sort_custom(func(a, b): return a[0] > b[0])
		for sl in slides:
			tries.append(sl[1])
		tries.append(Vector2(signf(dir.x), 0))
		tries.append(Vector2(0, signf(dir.y)))
		for s in tries:
			if s != Vector2.ZERO and segment_clear(player.position, player.position + s * dist):
				player.position += s * dist
				break
	elif not route.is_empty():
		var target: Vector2 = route[0]
		var to_go := target - player.position
		var move := speed * delta
		if to_go.length() <= move:
			player.position = target
			route.pop_front()
			if route.is_empty() and pending_spot != null:
				var spot = pending_spot
				pending_spot = null
				_use(spot)
		else:
			player.position += to_go.normalized() * move
	if talking:
		return

	var moved := player.position - start
	if moved.length() > 0.01:
		if absf(moved.x) > 0.01:
			player_sprite.flip_h = moved.x > 0
		if player_sprite.animation != "walk":
			player_sprite.play("walk")
		# Your boots on the floor (15 Dec: rooms were silent underfoot). Stone in the grand and the grim places,
		# boards everywhere else.
		_step_in -= delta
		if _step_in <= 0.0:
			_step_in = 0.4
			var a = get_tree().root.get_node_or_null("Audio")
			if a != null:
				a.play("step" if _stone_floor() else "step-wood", 0.18)
	elif player_sprite.animation != "idle":
		player_sprite.play("idle")

	_update_foregrounds()

	var near = _nearest_spot()
	if near == null:
		prompt.text = "Right-click to walk.   %s to leave." % _key("leave")
	elif near["kind"] == "exit":
		prompt.text = _e() + "Leave"
	elif _case_at(near) != null:
		prompt.text = _e() + str(_case_at(near)["label"])
	else:
		prompt.text = _e() + str(near["title"])
	near_spot = near
	if use_button != null:
		use_button.visible = near != null and near["kind"] != "exit"
		use_button.text = "Talk" if near != null and near["kind"] == "talk" else "Look"
	if Input.is_action_just_pressed("interact"):
		if near != null:
			_use(near)
		elif _hover_more_available():
			_use(_hover_target)


func _unhandled_input(event: InputEvent) -> void:
	# As in the streets: left-click uses things, right-click walks (Mark's play test, 10 Dec).
	if not (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]):
		return
	var walking: bool = event.button_index == MOUSE_BUTTON_RIGHT
	if compare != null and is_instance_valid(compare):
		return
	if talking:
		if not walking:
			_close_dialogue()
		return
	var at: Vector2 = _click_at if _click_at != null else get_canvas_transform().affine_inverse() * event.position
	if walking:
		var to := at
		if not can_stand(to):
			var wid := _nearest_node(to, 10.0, false)
			if wid < 0:
				return
			to = walkable[wid]
		_walk_to(to, null)
		return
	# Left-click: a marker or the keeper (a clue's marker wins over a keeper standing on it), or the doorway.
	# Bare floor does nothing.
	var picked = _click_spot(at)
	if picked != null:
		_walk_to(_px(picked["stand"]), picked)
		return
	if _on_exit_door(at):
		_walk_to(_px(data["entry"]), {"kind": "exit", "title": "Leave", "radius": EXIT_RADIUS})


const DOOR_LEAVES := {
	"lm-goldsmith": [[393,716],[408,704],[433,702],[458,710],[478,722],[496,741],[507,756],[550,738],[550,991],[507,1005],[393,951]],
	"lm-shop-bakery": [[1414,848],[1523,822],[1553,815],[1553,1067],[1523,1078],[1414,1086]],
	"lm-shop-office": [[822,892],[962,900],[995,908],[995,1191],[963,1186],[822,1148]],
	"lm-shop-smithy": [[1706,770],[1808,760],[1808,1046],[1706,1050]],     # #456: the relit Smithy's shut door
}


func _on_exit_door(at: Vector2) -> bool:
	if data.get("closed_door") is Dictionary:
		# A painted closed door (#473-#479): its own leaf is the way out.
		var leaf := PackedVector2Array()
		for q in data["closed_door"]["leaf"]:
			leaf.append(Vector2(float(q[0]), float(q[1])))
		if Geometry2D.is_point_in_polygon(at, leaf):
			return true
	# The two photographed thresholds have measured apertures on their paintings.
	match str(data.get("id", "")):
		"street-cobbler":
			return Geometry2D.is_point_in_polygon(at, PackedVector2Array([
				Vector2(1120, 501), Vector2(1194, 459), Vector2(1194, 702), Vector2(1120, 743)]))
		"street-smithy":
			return Geometry2D.is_point_in_polygon(at, PackedVector2Array([
				Vector2(1146, 464), Vector2(1216, 428), Vector2(1216, 675), Vector2(1146, 717)]))
		"lm-goldsmith", "lm-shop-bakery", "lm-shop-office", "lm-shop-smithy":
			# The painted shut doors (#406, #410): measured on the 2048x1280 paintings, door leaf and near jamb.
			var poly: Array = DOOR_LEAVES[str(data["id"])]
			var pts := PackedVector2Array()
			for q in poly:
				pts.append(Vector2(float(q[0]), float(q[1])))      # the painting's own pixels
			if Geometry2D.is_point_in_polygon(at, pts):
				return true
	# For other rooms, the authored entry is the threshold foot point.
	var sill := _px(data["entry"])
	var hit_box := Rect2(sill - Vector2(human_height * 0.24, human_height * 1.05),
		Vector2(human_height * 0.48, human_height * 1.12))
	return hit_box.has_point(at)


func _click_spot(at: Vector2):
	# Deliberate markers outrank a character sprite that overlaps them.
	var picked = null
	var nearest := 50.0
	for h in hotspots:
		if _flavour_only(h):
			continue
		var gap := _hotspot_gap(at, h, _on_keeper(at))
		if gap < nearest:
			nearest = gap
			picked = h
	if picked != null and _case_at(picked) != null:
		# The clue's marker wins where they overlap, but its tall hover column (13 Dec) mustn't swallow the
		# keeper's head and shoulders above it (bug sweep: the keeper could no longer be clicked).
		var stand := _px(picked["stand"])
		var near_marker := minf(at.distance_to(stand + Vector2(0, -human_height * 0.2)), at.distance_to(stand) + 12.0)
		if not (_on_keeper(at) and near_marker > 50.0):
			return picked
	if _on_keeper(at):
		for h in hotspots:
			if h.get("kind") == "talk":
				return h
	return picked


func _walk_to(goal: Vector2, spot) -> void:
	route = pathfind(player.position, goal)
	if route.is_empty() and spot == null:
		# Clicked a wall or the furniture: go as near as you can get.
		for k in [0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2]:
			route = pathfind(player.position, player.position.lerp(goal, k))
			if not route.is_empty():
				break
	if route.is_empty() and spot != null:
		if _frac_dist(player.position, goal) <= float(spot["radius"]) * 1.5:
			_use(spot)
			return
		# No clear way right up to it: go as near as you can, and do it from there.
		for k in [0.95, 0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2]:
			route = pathfind(player.position, player.position.lerp(goal, k))
			if not route.is_empty():
				break
	pending_spot = spot if not route.is_empty() else null


func _nearest_spot():
	var best = null
	var d := INF
	for h in hotspots:
		if _flavour_only(h):
			continue
		var n := _frac_dist(player.position, _px(h["stand"]))
		if h.get("kind", "") == "talk" and data.get("npc") != null:
			# Standing by the keeper counts as well as standing on the spot (and takes a wider reach).
			n = minf(n, _frac_dist(player.position, _px(data["npc"]["position"])) * 0.45)
		if n <= float(h["radius"]) and n < d:
			d = n
			best = h
	if best == null and _frac_dist(player.position, _px(data["entry"])) <= EXIT_RADIUS:
		best = {"kind": "exit", "title": "Leave"}
	return best


var talk_hook := Callable()       # set by main for a scripted scene with the keeper (Vimes's promotion)
var after_dialogue := Callable()  # run once when the dialogue box closes


func _use(spot: Dictionary) -> void:
	if spot["kind"] == "exit":
		exited.emit()
		return
	if spot["kind"] == "talk" and talk_hook.is_valid():
		talk_hook.call()
		return
	var npc_x := _px(data["npc"]["position"]).x if data.get("npc") != null else 0.0
	dialogue_face.texture = null
	var lead = _case_at(spot)
	if lead != null:
		if spot["kind"] == "talk":
			player_sprite.flip_h = npc_x > player.position.x
		dialogue_face.visible = false
		_case_scene(lead)
		return
	if spot["kind"] == "talk":
		player_sprite.flip_h = npc_x > player.position.x
		# The shopkeeper's face, when there's a portrait for them.
		var path := _keeper_face()
		if path != "":
			dialogue_face.texture = load(path)
	dialogue_face.visible = dialogue_face.texture != null
	_open_dialogue(str(spot["title"]), str(spot["text"]))
	_fill_shop(spot["kind"] == "talk")


const FACE_ALIAS := {"lord-vetinari": "vetinari", "commander-vimes": "vimes", "shop-smithy": "shop-smith"}


func _keeper_face() -> String:
	## The keeper's portrait. Rooms built from landmarks name their keeper "lm-<who>"; the portrait is "<who>"
	## (bug sweep, 13 Dec: 60 shopkeepers had a portrait that never showed).
	var id := str(data["npc"]["actorId"])
	for want in [id, id.trim_prefix("lm-")]:
		want = str(FACE_ALIAS.get(want, want))
		var path: String = "res://assets/portraits/" + str(want) + ".webp"
		if ResourceLoader.exists(path):
			return path
	return ""


func _update_foregrounds() -> void:
	for f in foregrounds:
		var base: PackedVector2Array = f["base"]
		var left := INF
		var right := -INF
		for v in base:
			left = minf(left, v.x)
			right = maxf(right, v.x)
		var x := clampf(player.position.x, left, right)
		var depth := -INF
		for i in base.size():
			var a := base[i]
			var b := base[(i + 1) % base.size()]
			if x < minf(a.x, b.x) or x > maxf(a.x, b.x):
				continue
			if is_equal_approx(a.x, b.x):
				depth = maxf(depth, maxf(a.y, b.y))
			else:
				depth = maxf(depth, a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x))
		f["poly"].visible = depth > -INF and player.position.y < depth - 1.0


# ---------------------------------------------------------------- on-screen text

static var fancy_light := true    # firelight indoors (Settings: lamp light)
const DAY_AMBIENT := Vector3(0.97, 0.96, 0.95)
const NIGHT_AMBIENT := Vector3(0.5, 0.42, 0.36)


func _night() -> float:
	## 0 by day, 1 at night, easing through dusk (18-21) and dawn (5-7), as on the streets.
	var g = get_tree().root.get_node_or_null("Game")
	var mins: float = float(g.state.get("clock", 720.0)) if g != null and g.state.get("clock") != null else 720.0
	var h := fmod(mins / 60.0, 24.0)
	if h >= 7.0 and h < 18.0:
		return 0.0
	if h >= 18.0 and h < 21.0:
		return smoothstep(18.0, 21.0, h)
	if h >= 5.0 and h < 7.0:
		return 1.0 - smoothstep(5.0, 7.0, h)
	return 1.0
var light_rect: ColorRect
var painted_night := false     # showing the room's own night painting
var light_time := 0.0


func _add_room_light() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	light_rect = ColorRect.new()
	light_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	light_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/room_light.gdshader")
	light_rect.material = m
	layer.add_child(light_rect)


func _tick_room_light(delta: float) -> void:
	if light_rect == null or player == null:
		return
	light_time += delta
	var m: ShaderMaterial = light_rect.material
	var t := get_viewport().get_canvas_transform()
	m.set_shader_parameter("view", get_viewport().get_visible_rect().size)
	m.set_shader_parameter("you", t * (player.global_position + Vector2(0, -40)))
	m.set_shader_parameter("reach", 320.0 * t.get_scale().x)
	m.set_shader_parameter("clock", light_time)
	# By day a room is lit by its windows: plain light, no warm half-dark. The lamplight comes up through
	# dusk and is full at night (the same hours as the streets). Before this every room was dimmed to an
	# orange half-light at noon, which made the daylight paintings look orange in the game.
	var n := _night()
	if painted_night:
		n = 0.0      # the night painting carries its own lamplight: no orange half-dark on top
	m.set_shader_parameter("ambient", DAY_AMBIENT.lerp(NIGHT_AMBIENT, n))
	m.set_shader_parameter("glow", n)


func _build_ui(title_text: String) -> void:
	if fancy_light:
		_add_room_light()
	ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)

	var title := Label.new()
	title.text = title_text
	title.position = Vector2(24, 16)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("f3e6c4"))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	ui.add_child(title)

	# Buttons for mouse and touch screens (the same as E and Esc).
	var UI = load("res://scripts/ui.gd")
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bar.offset_left = -420
	bar.offset_right = -24
	bar.offset_top = 16
	bar.alignment = BoxContainer.ALIGNMENT_END
	ui.add_child(bar)
	use_button = UI.leather_button("Talk", func():
		if not talking and near_spot != null:
			_use(near_spot), 26)
	use_button.custom_minimum_size = Vector2(170, 64)
	use_button.focus_mode = Control.FOCUS_NONE
	use_button.visible = false
	bar.add_child(use_button)
	var leave_button: Button = UI.leather_button("Leave", func(): exited.emit(), 26)
	leave_button.custom_minimum_size = Vector2(170, 64)
	leave_button.focus_mode = Control.FOCUS_NONE
	bar.add_child(leave_button)

	prompt = Label.new()
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt.offset_bottom = -24
	prompt.add_theme_font_size_override("font_size", 26)
	prompt.add_theme_color_override("font_color", Color("fff4d6"))
	prompt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	ui.add_child(prompt)

	dialogue = PanelContainer.new()
	dialogue.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	dialogue.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dialogue.grow_vertical = Control.GROW_DIRECTION_BEGIN
	dialogue.offset_bottom = -80
	dialogue.custom_minimum_size = Vector2(900, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("efe3c2")
	style.border_color = Color("6b4f2c")
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(24)
	dialogue.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	dialogue.add_child(row)
	dialogue_face = TextureRect.new()
	dialogue_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dialogue_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dialogue_face.custom_minimum_size = Vector2(170, 170)
	dialogue_face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(dialogue_face)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	row.add_child(box)
	dialogue_title = Label.new()
	dialogue_title.add_theme_font_size_override("font_size", 30)
	dialogue_title.add_theme_color_override("font_color", Color("3a2a16"))
	box.add_child(dialogue_title)
	dialogue_text = Label.new()
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.custom_minimum_size = Vector2(850, 0)
	dialogue_text.add_theme_font_size_override("font_size", 24)
	dialogue_text.add_theme_color_override("font_color", Color("3a2a16"))
	box.add_child(dialogue_text)
	shop_box = VBoxContainer.new()
	shop_box.add_theme_constant_override("separation", 6)
	box.add_child(shop_box)
	var hint := Label.new()
	hint.text = _e().strip_edges() + " or click to close"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color("7a6440"))
	box.add_child(hint)
	dialogue.visible = false
	ui.add_child(dialogue)
	_build_hover_tip()


func _build_hover_tip() -> void:
	_hover_tip = Panel.new()
	_hover_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("efe3c2")
	paper.border_color = Color("6b4f2c")
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(5)
	paper.set_content_margin_all(10)
	_hover_tip.add_theme_stylebox_override("panel", paper)
	_hover_title = Label.new()
	_hover_body = Label.new()
	for label in [_hover_title, _hover_body]:
		label.add_theme_color_override("font_color", Color("342613"))
		label.add_theme_font_size_override("font_size", 20 if label == _hover_title else 17)   # smaller body: the whole tip shows now (Mark, 14 Dec)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hover_tip.add_child(label)
	_hover_more_label = Label.new()
	_hover_more_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover_more_label.add_theme_color_override("font_color", Color("5c462d"))
	_hover_more_label.add_theme_font_size_override("font_size", 16)
	_hover_more_label.hide()
	_hover_tip.add_child(_hover_more_label)
	_hover_tip.hide()
	ui.add_child(_hover_tip)


func _open_dialogue(title_text: String, body: String) -> void:
	route.clear()
	pending_spot = null
	player_sprite.play("idle")
	dialogue_title.text = title_text
	dialogue_text.text = body
	dialogue.visible = true
	prompt.visible = false
	talking = true


func _fill_shop(selling: bool) -> void:
	## What this keeper sells, with your purse and a button for each thing.
	for c in shop_box.get_children():
		c.queue_free()
	var Wares = load("res://scripts/wares.gd")
	var game = get_tree().root.get_node_or_null("Game")
	var stock: Array = Wares.stock_for(data)
	if not selling or game == null or stock.is_empty():
		return
	var UI = load("res://scripts/ui.gd")
	var purse_row := HBoxContainer.new()
	purse_row.add_theme_constant_override("separation", 8)
	var purse_pic := TextureRect.new()
	purse_pic.texture = Wares.picture("purse")
	purse_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	purse_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	purse_pic.custom_minimum_size = Vector2(44, 44)
	purse_pic.visible = purse_pic.texture != null
	purse_row.add_child(purse_pic)
	var purse := Label.new()
	purse.text = "Your purse: %d coins" % game.coins()
	purse.add_theme_font_size_override("font_size", 20)
	purse.add_theme_color_override("font_color", Color("7a3b12"))
	purse_row.add_child(purse)
	shop_box.add_child(purse_row)
	for id in stock:
		var it: Dictionary = Wares.ITEMS[id]
		var why: String = Wares.can_buy(game, id)
		var buy_it := func():
			if Wares.buy(game, id):
				var a = get_tree().root.get_node_or_null("Audio")
				if a != null:
					a.play("reward", 0.6)
				_fill_shop(true)
		var b: Button = UI.leather_button("Buy: %s — %d coin%s" % [it["name"], it["price"], "" if int(it["price"]) == 1 else "s"], buy_it, 22)
		b.disabled = why != ""
		b.custom_minimum_size = Vector2(520, 50)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var pic := TextureRect.new()
		pic.texture = Wares.picture(id)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(64, 64)
		pic.visible = pic.texture != null
		line.add_child(pic)
		line.add_child(b)
		shop_box.add_child(line)
		var note := Label.new()
		note.text = Wares.does(game, id) + (("  " + why) if why != "" else "") + (("  You have %d." % Wares.count(game, id)) if Wares.count(game, id) > 0 and int(it["max"]) > 1 else "")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(850, 0)
		note.add_theme_font_size_override("font_size", 19)
		note.add_theme_color_override("font_color", Color("5a4426"))
		shop_box.add_child(note)


func _close_dialogue() -> void:
	dialogue.visible = false
	prompt.visible = true
	talking = false
	if after_dialogue.is_valid():
		var next := after_dialogue
		after_dialogue = Callable()
		next.call()


func _keys_dir() -> Vector2:
	# Walking with the keys was taken out (Mark, 15 Dec 2026): you walk by clicking. Kept as one
	# place so the key-walking code paths stay quiet rather than half-removed.
	return Vector2.ZERO


var _step_in := 0.0
const STONE_FLOORS := ["landmark-crypt", "lm-the-tanty", "landmark-temple", "lm-temple-of-blind-io", "lm-temple-of-offler",
	"landmark-palace", "landmark-bank", "landmark-mint", "lm-royal-art-museum", "lm-dwarf-bread-museum", "landmark-opera",
	"lm-university-great-hall", "landmark-archives", "lm-tower-of-art", "lm-gong-tower", "landmark-post-office",
	"lm-pork-futures-warehouse", "lm-dragon-sanctuary", "lm-shop-stationer", "lm-lady-sybil-hospital"]


func _stone_floor() -> bool:
	return STONE_FLOORS.has(str(data.get("id", ""))) or str(data.get("id", "")).begins_with("guild-")


func _key(action: String) -> String:
	## The key the player has set for this (Settings can change it).
	var a = get_tree().root.get_node_or_null("Audio")
	return a.key_name(action) if a != null else action
