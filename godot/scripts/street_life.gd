extends Node2D
## Small moving things about the streets: moths round the lamps at night, pigeons that go up when
## you walk at them, gulls and rats in the rough streets, somebody sweeping a shop step of a
## morning, and now and then a shower of rain with rings in the puddles.
## The pictures are six-frame strips, 256 x 256 a frame (art-review/street-life-v1).

const DIR := "res://assets/fx/street/"
var city                      # the city this belongs to
var moths := {}               # lamp index -> its moths
var birds: Array = []
var gulls: Array = []
var rats: Array = []
var sweepers := {}             # door id -> the sweeper outside it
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
	# Rats keep going until they are out of sight; gulls hop out of your way and settle again.
	for r in rats.duplicate():
		if not is_instance_valid(r["node"]):
			rats.erase(r)
			continue
		var n: AnimatedSprite2D = r["node"]
		n.position += (r["way"] as Vector2) * delta
		r["left"] -= delta
		if r["left"] < 0.6:
			n.modulate.a = maxf(0.0, r["left"] / 0.6)
		if r["left"] <= 0.0:
			n.queue_free()
			rats.erase(r)
	for g in gulls.duplicate():
		if not is_instance_valid(g["node"]):
			gulls.erase(g)
			continue
		var gs: AnimatedSprite2D = g["node"]
		var away: float = (gs.position + Vector2(128, 224) * gs.scale.x).distance_to(city.player.position)
		g["cool"] -= delta
		if away < 80.0 and g["cool"] <= 0.0:
			g["cool"] = 3.0
			gs.frame = 0
			gs.play("go")
		elif away > 1500.0:
			gs.queue_free()
			gulls.erase(g)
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
	var rough: bool = city.mood() == "rough"
	# Down by the river and in the Shades the birds are gulls.
	if rough and gulls.size() < 2 and night < 0.4:
		var gw := Vector2.from_angle(randf() * TAU) * randf_range(420.0, 760.0)
		var gc: Vector2i = city.to_cell(here + gw)
		if city.walkable.has(gc):
			var gull := _thing("quay-gull-hop", 9.0, false, 0.2)
			if gull != null:
				gull.position = city.to_world(gc) - Vector2(128, 224) * 0.2
				gull.flip_h = randf() < 0.5
				city.actors.add_child(gull)
				gulls.append({"node": gull, "cool": 0.0})
	# A rat along the cobbles: often in the rough streets, now and then anywhere after dark.
	if rats.is_empty() and ((rough and randf() < 0.25) or (night > 0.6 and city.mood() != "grand" and randf() < 0.08)):
		var rw := Vector2.from_angle(randf() * TAU) * randf_range(260.0, 520.0)
		var rc: Vector2i = city.to_cell(here + rw)
		var step := Vector2i(1, 0) if randf() < 0.5 else Vector2i(0, 1)
		if randf() < 0.5:
			step = -step
		var clear := true
		for k in 7:
			if not city.walkable.has(rc + step * k):
				clear = false
				break
		if clear:
			var rat := _thing("rat-scurry", 14.0, true, 0.15)
			if rat != null:
				var from: Vector2 = city.to_world(rc)
				var to: Vector2 = city.to_world(rc + step * 6)
				rat.position = from - Vector2(128, 224) * 0.15
				rat.flip_h = to.x > from.x      # drawn running left
				rat.play("go")
				city.actors.add_child(rat)
				rats.append({"node": rat, "way": (to - from) / 2.2, "left": 2.2})
	# Somebody sweeping the step outside the nearest shops of a morning, in the dry.
	var sweeping: bool = city._time_of_day() == "morning" and rain < 0.2
	for id in sweepers.keys():
		var sw = sweepers[id]
		if not is_instance_valid(sw) or not sweeping or (sw as Node2D).position.distance_to(here) > 1400.0:
			if is_instance_valid(sw):
				sw.queue_free()
			sweepers.erase(id)
	if sweeping and sweepers.size() < 2:
		for d in city.doors:
			var name := str(d.get("name", "")).to_lower()
			var id := str(d.get("id", ""))
			if sweepers.has(id) or not (name.contains("shop") or name.contains("baker") or name.contains("cobbler") or name.contains("stationer") or name.contains("milliner") or name.contains("florist")):
				continue
			var dc := Vector2i(int(d["cell"][0]), int(d["cell"][1]))
			var gap: float = city.to_world(dc).distance_to(here)
			if gap < 300.0 or gap > 1000.0:
				continue
			# Beside the door, never on it.
			for side in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var sc: Vector2i = dc + side
				if city.walkable.has(sc):
					var body := _thing("doorstep-sweeper", 5.0, true, 0.32)
					if body == null:
						break
					var stand := Node2D.new()
					stand.position = city.to_world(sc)
					body.position = -Vector2(128, 224) * 0.32
					body.frame = randi() % 6
					body.play("go")
					stand.add_child(body)
					city.actors.add_child(stand)
					sweepers[id] = stand
					break
			if sweepers.size() >= 2:
				break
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
