extends SceneTree
## Hover outline regression (#457). Enter rooms through Main, then drive its hover tick
## in painting coordinates so the same checks are deterministic under --headless.
const BASELINE := ["lm-shop-stationer", "lm-shop-cobbler", "lm-shop-smithy",
	"lm-shop-bakery", "lm-goldsmith", "lm-law-stationer"]
const DUPLICATE_ROOMS := {"guild-thieves": ["counter"], "guild-beggars": ["counter"],   # records: switched off until redrawn (#483)
	"guild-butchers": ["records"], "guild-lawyers": ["records"]}
var failures := 0
var all_hits := 0
var all_bare_floor := 0
var keeper_checks := 0


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		failures += 1


func _find_point(room, spot: Dictionary, poly: PackedVector2Array):
	var box := Rect2(poly[0], Vector2.ZERO)
	for point in poly:
		box = box.expand(point)
	var key: String = room._hover_key(str(spot["id"]))
	for y in range(floori(box.position.y) + 1, ceili(box.end.y), 3):
		for x in range(floori(box.position.x) + 1, ceili(box.end.x), 3):
			var at := Vector2(x, y)
			if not room._on_keeper(at) and Geometry2D.is_point_in_polygon(at, poly):
				room._tick_hover(0.0, at, Vector2(350, 300))
				if room._lit_outline != null and room._outlines.get(key) == room._lit_outline:
					return at
	return null


func _covered(room, at: Vector2) -> bool:
	for spot in room.hotspots:
		if spot["kind"] == "examine" and not room._hover_piece(at, str(spot["id"])).is_empty():
			return true
	return false


func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-outline.json"
	game.reset()
	game.state["recruit"] = {"name": "QA", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
	var rooms := {}
	for row in data["rooms"]:
		rooms[row["id"]] = row
	var room_ids := BASELINE.duplicate()
	room_ids.append_array(DUPLICATE_ROOMS.keys())
	room_ids.append("lm-shop-pawnbroker")
	for rid in room_ids:
		_check(rooms.has(rid), "room exists: " + rid)
		if not rooms.has(rid):
			continue
		main._open_room(rooms[rid])
		for i in 12: await process_frame
		var room = main.room
		room.set_process(false)
		var room_hits := 0
		for spot in room.hotspots:
			if spot["kind"] != "examine" or spot.has("_sprite"):
				continue   # a loop's own spot (Ralph) is hovered by its drawn pixels, not a painted outline: tests/ralph.gd
			var id := str(spot["id"])
			# Keep the original 24-fixture baseline: this excludes the later shoeing-bay rail.
			if id == "lm-shop-smithy-0":
				continue
			if DUPLICATE_ROOMS.has(rid) and id not in DUPLICATE_ROOMS[rid]:
				continue
			if rid == "lm-shop-pawnbroker" and id != "lm-shop-pawnbroker-0":
				continue
			var key: String = room._hover_key(id)
			_check(key == rid + "--" + id if DUPLICATE_ROOMS.has(rid) else key == id, rid + ": resolves " + id)
			var polys: Array[PackedVector2Array] = room._hover_polygons(id)
			_check(not polys.is_empty(), rid + ": shape exists for " + id)
			if polys.is_empty():
				continue
			if rid == "lm-shop-pawnbroker":
				_check(polys.size() > 1, rid + ": three brass balls have disconnected outlines")
			var last = null
			for poly in polys:
				var lit = _find_point(room, spot, poly)
				if lit != null:
					last = lit
			_check(last != null, rid + ": prop lights for " + id)
			if last != null:
				room_hits += 1
				room.case_spots[id] = {"test": true}
				room._tick_hover(0.0, last, Vector2(350, 300))
				_check(room._lit_outline == null, rid + ": active case takes precedence for " + id)
				room.case_spots.erase(id)
				room._tick_hover(0.0, last, Vector2(350, 300))
				room._tick_hover(0.0, Vector2(-500, -500), Vector2.ZERO)
				_check(room._lit_outline == null, rid + ": moving out clears " + id)
			var stand: Vector2 = room._px(spot["stand"])
			if not _covered(room, stand) and not room._on_keeper(stand):
				all_bare_floor += 1
				room._tick_hover(0.0, stand, Vector2(350, 300))
				_check(room._lit_outline == null, rid + ": stand point does not glow for " + id)
			if polys.size() > 1:
				var box := Rect2(polys[0][0], Vector2.ZERO)
				for poly in polys:
					for point in poly:
						box = box.expand(point)
				var sampled := false
				for y in range(floori(box.position.y) + 1, ceili(box.end.y), 2):
					for x in range(floori(box.position.x) + 1, ceili(box.end.x), 2):
						var gap := Vector2(x, y)
						if not _covered(room, gap) and not room._on_keeper(gap):
							room._tick_hover(0.0, gap, Vector2(350, 300))
							_check(room._lit_outline == null, rid + ": gap between outline pieces stays dark")
							sampled = true
							break
					if sampled: break
				_check(sampled, rid + ": sampled an actual gap for " + id)
		if rid in BASELINE:
			all_hits += room_hits
		if room.data.get("npc") != null:
			var keeper: Vector2 = room._px(room.data["npc"]["position"]).lerp(room._keeper_top(), 0.55)
			_check(room._on_keeper(keeper), rid + ": sampled keeper body")
			room._tick_hover(0.0, keeper, Vector2(350, 300))
			_check(room._lit_outline == null, rid + ": keeper never glows")
			keeper_checks += 1
		room._tick_hover(0.0, Vector2(-500, -500), Vector2.ZERO)
		await create_timer(0.18).timeout
		for spr in room._outlines.values():
			_check(spr == null or not spr.visible, rid + ": outline fades out")
		if main.has_method("_close_room"):
			main._close_room()
		else:
			room.exited.emit()
		for i in 5: await process_frame
	_check(all_hits == 24, "all 24 baseline outlines")
	_check(all_bare_floor > 0 and keeper_checks > 0, "tested floor and keeper")
	print("FAILS ", failures)
	quit(0 if failures == 0 else 1)
