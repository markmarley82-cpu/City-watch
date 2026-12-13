extends SceneTree
## #410: clicking the painted shut door of the Goldsmith or the Bakery leaves the shop.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1
func _initialize() -> void:
	await process_frame
	var rooms: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
	for pair in [["lm-goldsmith", Vector2(450, 840)], ["lm-shop-bakery", Vector2(1470, 930)]]:
		var id: String = pair[0]
		var r = load("res://scripts/room.gd").new()
		var d: Dictionary = rooms[id] if rooms.has(id) else {}
		if d.is_empty():
			for v in rooms.get("rooms", []):
				if v.get("id") == id: d = v
		root.add_child(r)
		r.build(d)
		for i in 4: await process_frame
		var at: Vector2 = Vector2(pair[1].x / 2048.0 * r.W, pair[1].y / 1280.0 * r.H)
		_check(r._on_exit_door(at), id + ": the painted door counts as the way out")
		_check(not r._on_exit_door(Vector2(r.W * 0.5, r.H * 0.3)), id + ": the middle of the room does not")
		r.queue_free()
	print("FAILS ", fails)
	quit()
