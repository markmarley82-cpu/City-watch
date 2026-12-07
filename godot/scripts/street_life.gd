extends Node2D
## Small moving things about the streets: moths round the lamps at night, pigeons that go up when
## you walk at them, and now and then a shower of rain with rings in the puddles.
## The pictures are six-frame strips, 256 x 256 a frame (art-review/street-life-v1).

const DIR := "res://assets/fx/street/"
var city                      # the city this belongs to
var moths := {}               # lamp index -> its moths
var birds: Array = []
var rings: Array = []
var think := 0.0
var rain := 0.0               # how hard it is raining, 0 to 1
var rain_left := 0.0          # seconds of this shower still to come
var dry_left := randf_range(150.0, 420.0)
var rain_view: Control
var rain_frame := 0.0
static var _frames := {}


static func strip(file: String, speed: float, loops: bool) -> SpriteFrames:
	if not _frames.has(file):
		var path := DIR + file + ".webp"
		if not ResourceLoader.exists(path):
			_frames[file] = null
		else:
			var tex: Texture2D = load(path)
			var f := SpriteFrames.new()
			f.add_animation("go")
			f.set_animation_speed("go", speed)
			f.set_animation_loop("go", loops)
			for i in 6:
				var a := AtlasTexture.new()
				a.atlas = tex
				a.region = Rect2(i * 256, 0, 256, 256)
				f.add_frame("go", a)
			_frames[file] = f
	return _frames[file]


func _thing(file: String, speed: float, loops: bool, size: float) -> AnimatedSprite2D:
	var f := strip(file, speed, loops)
	if f == null:
		return null
	var s := AnimatedSprite2D.new()
	s.sprite_frames = f
	s.centered = false
	s.scale = Vector2(size, size)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return s


func _ready() -> void:
	# The rain falls in front of the street and behind the buttons and panels.
	rain_view = Control.new()
	rain_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rain_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rain_view.draw.connect(_draw_rain)
	city.ui.add_child(rain_view)
	city.ui.move_child(rain_view, 0)


func _draw_rain() -> void:
	if rain <= 0.01:
		return
	var f := strip("rain-streaks", 12.0, true)
	if f == null:
		return
	var tex: Texture2D = f.get_frame_texture("go", int(rain_frame) % 6)
	var size := 384.0
	var across := int(rain_view.size.x / size) + 1
	var down := int(rain_view.size.y / size) + 1
	rain_view.draw_rect(Rect2(Vector2.ZERO, rain_view.size), Color(0.1, 0.13, 0.2, 0.16 * rain))
	for x in across:
		for y in down:
			rain_view.draw_texture_rect(tex, Rect2(x * size, y * size, size, size), false, Color(1, 1, 1, 0.55 * rain))


func raining() -> bool:
	return rain > 0.3


func start_rain(seconds: float) -> void:
	rain_left = seconds
	dry_left = randf_range(300.0, 720.0)


func _process(delta: float) -> void:
	if city == null or city.player == null or not city.visible:
		return
	# The weather.
	if rain_left > 0.0:
		rain_left -= delta
		rain = minf(1.0, rain + delta / 6.0)
	else:
		rain = maxf(0.0, rain - delta / 8.0)
		dry_left -= delta
		if dry_left <= 0.0:
			start_rain(randf_range(70.0, 150.0))
	if rain > 0.01:
		rain_frame += delta * 12.0
		rain_view.queue_redraw()
	elif rain_view.visible and rain_frame != 0.0:
		rain_frame = 0.0
		rain_view.queue_redraw()
	# Pigeons go up when you come close.
	for b in birds.duplicate():
		if not is_instance_valid(b["node"]):
			birds.erase(b)      # the street it stood on has been put away
			continue
		var s: AnimatedSprite2D = b["node"]
		var gap: float = (s.position + Vector2(128, 224) * s.scale.x).distance_to(city.player.position)
		if not b["up"] and gap < 95.0:
			b["up"] = true
			s.play("go")
			s.animation_finished.connect(s.queue_free)
		elif gap > 1500.0:
			s.queue_free()
			birds.erase(b)
	think -= delta
	if think > 0.0:
		return
	think = 0.8
	var here: Vector2 = city.player.position
	var night: float = city.night_amount()
	# Moths at every third lamp near you, after dark.
	var lamps: Array = city.data.get("lights", [])
	for i in range(0, lamps.size(), 3):
		var at := Vector2(lamps[i][0], lamps[i][1])
		var near := at.distance_to(here) < 900.0 and night > 0.55 and rain < 0.3
		if near and not moths.has(i):
			var m := _thing("lamp-moths", 9.0, true, 0.3)
			if m != null:
				m.position = at - Vector2(128, 128) * 0.3
				m.frame = randi() % 6
				m.play("go")
				city.glow_layer.add_child(m)
				moths[i] = m
		elif moths.has(i) and not is_instance_valid(moths[i]):
			moths.erase(i)
		elif not near and moths.has(i):
			if is_instance_valid(moths[i]):
				moths[i].queue_free()
			moths.erase(i)
	# A few pigeons on the cobbles by day, in the dry.
	if birds.size() < 3 and night < 0.4 and rain < 0.2:
		var way := Vector2.from_angle(randf() * TAU) * randf_range(420.0, 760.0)
		var cell: Vector2i = city.to_cell(here + way)
		if city.walkable.has(cell):
			var p := _thing("pigeons-rise", 11.0, false, 0.22)
			if p != null:
				p.position = city.to_world(cell) - Vector2(128, 224) * 0.22
				p.frame = 0
				city.actors.add_child(p)
				birds.append({"node": p, "up": false})
	# Rings in the puddles while it rains.
	for r in rings.duplicate():
		if not is_instance_valid(r) or rain < 0.25 or r.position.distance_to(here) > 1100.0:
			if is_instance_valid(r):
				r.queue_free()
			rings.erase(r)
	if rain > 0.4 and rings.size() < 10:
		var off := Vector2(randf_range(-700.0, 700.0), randf_range(-380.0, 380.0))
		var c2: Vector2i = city.to_cell(here + off)
		if city.walkable.has(c2):
			var ring := _thing("puddle-rings", 8.0, true, 0.2)
			if ring != null:
				ring.position = city.to_world(c2) - Vector2(128, 200) * 0.2
				ring.modulate.a = 0.7
				ring.frame = randi() % 6
				ring.play("go")
				ring.z_index = -1
				city.actors.add_child(ring)
				rings.append(ring)
