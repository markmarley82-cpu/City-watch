extends SceneTree
## The painted loops in rooms: each room's loops appear (lamps only after dark), step through their frames,
## and sit where the painting has them. SHOTS_DIR set: a picture of each room by night.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/room-loops.json"))
	for id in d["rooms"]:
		var want_day := 0
		for l in d["rooms"][id]:
			if l["when"] == "always": want_day += 1
		for clock in [720.0, 1350.0]:
			game.state["clock"] = clock
			var fixture = null
			for r in main.rooms:
				if r["id"] == id: fixture = r
			if fixture == null:
				_check(false, id + " is a room in the game")
				break
			main._open_room(fixture)
			for i in 5: await process_frame
			var rm = main.room
			var n: int = rm.loops.size()
			_check(n == (want_day if clock < 1000.0 else d["rooms"][id].size()), "%s %s: %d loop(s)" % [id, "noon" if clock < 1000.0 else "night", n])
			if n > 0:
				var seen := {}
				for i in 90:
					await process_frame
					seen[(rm.loops[0]["sprite"] as Sprite2D).texture] = true
				_check(seen.size() >= 3, "%s: it moves (%d frames seen in 1.5 s)" % [id, seen.size()])
			if clock > 1000.0 and OS.get_environment("SHOTS_DIR") != "":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/loop-" + id + ".png")
			rm.exited.emit()
			for i in 5: await process_frame
	print("FAILS ", fails)
	quit(1 if fails else 0)
