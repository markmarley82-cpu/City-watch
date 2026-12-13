extends SceneTree
## Every outlined thing in every room: point inside it and that thing lights, not its neighbour (13 Dec).
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-oaudit.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 3: await process_frame
	var rooms: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
	var tried := 0
	var wrong := []
	var none := []
	for d in rooms["rooms"]:
		var any := false
		for h in d.get("hotspots", []):
			if ResourceLoader.exists("res://assets/rooms/outlines/%s.webp" % h["id"]) or ResourceLoader.exists("res://assets/rooms/outlines/%s--%s.webp" % [d["id"], h["id"]]): any = true
		if not any: continue
		main._open_room(d)
		await process_frame
		var r = main.room
		r.set_process(false)
		for s in r.hotspots:
			if not r._flavour_only(s): continue
			var polys: Array = r._hover_polygons(str(s["id"]))
			if polys.is_empty(): continue
			var best: PackedVector2Array = polys[0]
			for p in polys:
				if p.size() > 2 and Geometry2D.triangulate_polygon(p).size() > 0 and _area(p) > _area(best): best = p
			var c := Vector2.ZERO
			for q in best: c += q
			c /= best.size()
			if r._on_keeper(c) or not Geometry2D.is_point_in_polygon(c, best): continue
			tried += 1
			r._tick_hover(0.016, c, Vector2.ZERO)
			var want = r._outlines.get(r._hover_key(str(s["id"])))
			if r._lit_outline == null: none.append("%s / %s" % [d["id"], s.get("title")])
			elif r._lit_outline != want: wrong.append("%s / %s" % [d["id"], s.get("title")])
		main._close_room() if main.has_method("_close_room") else null
		r.queue_free()
		main.room = null
		await process_frame
	for x in wrong: print("WRONG ", x)
	for x in none: print("DARK  ", x)
	print("pointed at ", tried, " things: wrong ", wrong.size(), " dark ", none.size())
	quit()
func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		a += p[i].x * p[(i + 1) % p.size()].y - p[(i + 1) % p.size()].x * p[i].y
	return absf(a) * 0.5
