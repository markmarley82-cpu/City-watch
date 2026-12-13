extends SceneTree
## A closed door painted for a room by name is drawn over its black doorway and clicking it leaves (#473-#479).
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1
func _initialize() -> void:
	await process_frame
	var rooms: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
	var n := 0
	for d in rooms["rooms"]:
		if not d.has("closed_door"): continue
		n += 1
		var r = load("res://scripts/room.gd").new()
		root.add_child(r)
		r.build(d)
		await process_frame
		var c := Vector2.ZERO
		for q in d["closed_door"]["leaf"]: c += Vector2(q[0], q[1])
		c /= d["closed_door"]["leaf"].size()
		var drawn := false
		for k in r.get_children():
			if k is Sprite2D and (k as Sprite2D).texture != null and (k as Sprite2D).texture.resource_path.contains("-door-closed"): drawn = true
		_check(drawn, str(d["id"]) + ": the door is drawn")
		_check(r._on_exit_door(c), str(d["id"]) + ": clicking the door leaves")
		_check(not r._on_exit_door(Vector2(r.W * 0.5, r.H * 0.3)), str(d["id"]) + ": the middle of the room does not")
		r.queue_free()
		await process_frame
	print("rooms with doors: ", n)
	print("FAILS ", fails)
	quit()
