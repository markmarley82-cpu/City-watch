extends SceneTree
## Mark, 13 Dec: outlines round things in rooms light up only while the mouse is over them (#454/#455).
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-outline.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var shapes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/hover-shapes.json"))
	var rooms: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
	for rid in ["lm-shop-cobbler", "lm-shop-smithy", "lm-goldsmith"]:
		for x in rooms["rooms"]:
			if x["id"] == rid: main._open_room(x)
		for i in 20: await process_frame
		var r = main.room
		var lit_any := 0
		var wrong := 0
		for s in r.hotspots:
			var id := str(s["id"])
			if not shapes.has(id): continue
			var pts: Array = shapes[id]
			var c := Vector2.ZERO
			for q in pts: c += Vector2(q[0], q[1])
			c /= pts.size()
			if r._on_keeper(c): continue
			root.warp_mouse(r.get_viewport().get_canvas_transform() * c)
			for i in 15: await process_frame
			var spr = r._outlines.get(id)
			if spr != null and spr.visible and spr.modulate.a > 0.5: lit_any += 1
			for other in r._outlines:
				if other != id and r._outlines[other] != null and r._outlines[other].visible and r._outlines[other].modulate.a > 0.5: wrong += 1
		_check(lit_any >= 2, rid + ": pointing at a thing lights its outline (%d)" % lit_any)
		_check(wrong == 0, rid + ": only that one is lit")
		root.warp_mouse(Vector2(5, 1075))
		for i in 20: await process_frame
		var any_lit := false
		for k in r._outlines:
			if r._outlines[k] != null and r._outlines[k].visible: any_lit = true
		_check(not any_lit, rid + ": move away and it goes out")
		main._close_room() if main.has_method("_close_room") else r.exited.emit()
		for i in 10: await process_frame
	print("FAILS ", fails)
	quit()
