extends Node2D
## Walk the city streets. The scenery is the browser game's own, recorded from
## its renderer (tools/godot-city-convert.py): ground tiles, buildings, lamps
## and bridges at the same world pixels, with the same walkable squares and doors.
## World pixels: x = 28*(cx-cy), y = 14*(cx+cy) for cell (cx, cy).

signal enter_door(id: String, name: String)
signal leave_city

const CELL_W := 28.0
const CELL_H := 14.0
const HUMAN := 58.0        # a person's height in city pixels
const SPEED := 150.0       # city pixels per second

var data: Dictionary
var walkable := {}
var doors: Array = []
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


func build(city_name: String, start_door := "watch") -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-" + city_name + ".json"))
	for c in data["walk"]:
		walkable[Vector2i(c[0], c[1])] = true
	doors = data["doors"]

	for t in data["ground"]:
		var s := Sprite2D.new()
		s.texture = load(t["file"])
		s.centered = false
		s.position = Vector2(t["x"], t["y"])
		s.z_index = -100
		add_child(s)

	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	var cache := {}
	for sp in data["sprites"]:
		var tex: Texture2D = cache.get(sp["tex"])
		if tex == null:
			tex = load(sp["tex"])
			cache[sp["tex"]] = tex
		if tex == null:
			continue
		var src: Array = sp["src"]
		var dst: Array = sp["dst"]
		var region := AtlasTexture.new()
		region.atlas = tex
		region.region = Rect2(src[0], src[1], src[2], src[3])
		var s := Sprite2D.new()
		s.texture = region
		s.centered = false
		s.scale = Vector2(dst[2] / maxf(1.0, src[2]), dst[3] / maxf(1.0, src[3]))
		if sp["flat"]:
			s.position = Vector2(dst[0], dst[1])
			s.z_index = -50
			add_child(s)
		else:
			# Sort by the middle of its ground footprint: in this 2:1 view a
			# building's footprint diamond is as tall as a quarter of its width,
			# so its centre sits a quarter of the width above the bottom edge.
			var holder := Node2D.new()
			var sort_y: float = dst[1] + dst[3] - dst[2] / 4.0
			holder.position = Vector2(dst[0], sort_y)
			s.position = Vector2(0, dst[1] - sort_y)
			holder.add_child(s)
			actors.add_child(holder)
			if dst[3] > 70:
				tall.append([s, holder, Rect2(dst[0], dst[1], dst[2], dst[3])])

	_add_player(_door_cell(start_door))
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
	_build_ui()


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
	for d in doors:
		if d["id"] == id:
			return Vector2i(d["cell"][0], d["cell"][1])
	return Vector2i(data["walk"][0][0], data["walk"][0][1])


func pathfind(from: Vector2i, to: Vector2i) -> Array:
	if not walkable.has(to):
		return []
	var prev := {from: from}
	var queue: Array = [from]
	var i := 0
	while i < queue.size() and i < 20000:
		var c: Vector2i = queue[i]
		i += 1
		if c == to:
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			var n: Vector2i = c + d
			if walkable.has(n) and not prev.has(n):
				if d.x != 0 and d.y != 0 and not (walkable.has(c + Vector2i(d.x, 0)) and walkable.has(c + Vector2i(0, d.y))):
					continue
				prev[n] = c
				queue.append(n)
	if not prev.has(to):
		return []
	var out: Array = []
	var c2: Vector2i = to
	while c2 != from:
		out.push_front(to_world(c2))
		c2 = prev[c2]
	return out


# ---------------------------------------------------------------- the player

func _add_player(cell: Vector2i) -> void:
	var Looks = load("res://scripts/looks.gd")
	var g = get_tree().root.get_node_or_null("Game")
	var look: Dictionary = Looks.current(g) if g != null else Looks.LIST["human"]
	var tex: Texture2D = Looks.room_sheet(look)
	var frames := SpriteFrames.new()
	for anim in [["idle", 0, 5.0], ["walk", 1, 10.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = Rect2(c * 192, anim[1] * 192, 192, 192)
			frames.add_frame(anim[0], a)
	player_sprite = AnimatedSprite2D.new()
	player_sprite.sprite_frames = frames
	player_sprite.centered = false
	player_sprite.offset = -Vector2(96, 184)
	var k: float = HUMAN * float(look["size"]) / float(look["visible"])
	player_sprite.scale = Vector2(k, k)
	player_sprite.play("idle")
	player = Node2D.new()
	player.position = to_world(cell)
	var shadow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 20:
		var t := TAU * i / 20.0
		pts.append(Vector2(cos(t) * 13, sin(t) * 5))
	shadow.polygon = pts
	shadow.color = Color(0, 0, 0, 0.3)
	player.add_child(shadow)
	player.add_child(player_sprite)
	actors.add_child(player)


func _process(delta: float) -> void:
	var start := player.position
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir != Vector2.ZERO:
		route.clear()
		var step := dir * SPEED * delta
		for s in [step, Vector2(step.x, 0), Vector2(0, step.y)]:
			if s != Vector2.ZERO and can_stand(player.position + s):
				player.position += s
				break
	elif not route.is_empty():
		var target: Vector2 = route[0]
		var to_go := target - player.position
		if to_go.length() <= SPEED * delta:
			player.position = target
			route.pop_front()
		else:
			player.position += to_go.normalized() * SPEED * delta
	var moved := player.position - start
	if moved.length() > 0.01:
		if absf(moved.x) > 0.01:
			player_sprite.flip_h = moved.x > 0
		if player_sprite.animation != "walk":
			player_sprite.play("walk")
	elif player_sprite.animation != "idle":
		player_sprite.play("idle")

	# Fade any building standing in front of the player, as the browser game does.
	var body := Rect2(player.position + Vector2(-14, -HUMAN), Vector2(28, HUMAN))
	for t in tall:
		var spr: Sprite2D = t[0]
		var in_front: bool = (t[1] as Node2D).position.y > player.position.y and (t[2] as Rect2).intersects(body)
		var want := 0.35 if in_front else 1.0
		spr.modulate.a = move_toward(spr.modulate.a, want, delta * 4.0)

	# The nearest door within reach.
	near_door = null
	var here := to_cell(player.position)
	var best := 3.5
	for d in doors:
		var dist := Vector2(here - Vector2i(d["cell"][0], d["cell"][1])).length()
		if dist < best:
			best = dist
			near_door = d
	if near_door != null:
		prompt.text = "[E]  Enter " + str(near_door["name"])
		enter_button.text = "Enter " + str(near_door["name"])
	else:
		prompt.text = "WASD or click to walk.   Esc for the menu."
	enter_button.visible = near_door != null
	if Input.is_action_just_pressed("interact") and near_door != null:
		_enter()
	if Input.is_action_just_pressed("leave"):
		leave_city.emit()


func _enter() -> void:
	if near_door != null:
		route.clear()
		enter_door.emit(str(near_door["id"]), str(near_door["name"]))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var goal := to_cell(get_global_mouse_position())
		if not walkable.has(goal):
			# The nearest walkable square to where you clicked.
			var best := INF
			for d in range(-3, 4):
				for e in range(-3, 4):
					var c := goal + Vector2i(d, e)
					if walkable.has(c) and Vector2(d, e).length() < best:
						best = Vector2(d, e).length()
						goal = c
		route = pathfind(to_cell(player.position), goal)


# ---------------------------------------------------------------- on screen

func _build_ui() -> void:
	var UI = load("res://scripts/ui.gd")
	ui = CanvasLayer.new()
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
	place_label.text = "Pseudopolis Yard · Watch Square"
	place_label.add_theme_font_size_override("font_size", 26)
	place_label.add_theme_color_override("font_color", UI.BRASS)
	plate.add_child(place_label)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bar.offset_left = -640
	bar.offset_right = -24
	bar.offset_top = 20
	bar.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(bar)
	enter_button = UI.leather_button("Enter", _enter, 24)
	enter_button.custom_minimum_size = Vector2(0, 60)
	enter_button.focus_mode = Control.FOCUS_NONE
	enter_button.visible = false
	bar.add_child(enter_button)
	var menu: Button = UI.leather_button("Menu", func(): leave_city.emit(), 24)
	menu.custom_minimum_size = Vector2(140, 60)
	menu.focus_mode = Control.FOCUS_NONE
	bar.add_child(menu)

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
