extends SceneTree
## What the screen shows from squares near the ragged edge of the painted ground. CELLS="d06:10,204;d06:6,200"
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	if OS.get_environment("BRIDGE") == "":
		game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-index.json"))["areas"]
	var n := 0
	for spec in OS.get_environment("CELLS").split(";"):
		var area: String = spec.split(":")[0]
		var xy: PackedStringArray = spec.split(":")[1].split(",")
		var c: Array = index[area]["centre"]
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = 720.0
		main.city_area = area
		main._open_city("cell:%d,%d" % [int(c[0]), int(c[1])])
		for i in 90: await process_frame
		main.city.since_incident = -1e9
		if OS.get_environment("BRIDGE") != "":
			main.city.bridge.start()
			game.state["bridge"]["stage"] = "carter"
			for i in 60: await process_frame
			print("bridge stage ", game.state["bridge"].get("stage"), " figures ", main.city.case_figs.keys())
		main.city.player.position = main.city.to_world(Vector2i(int(xy[0]), int(xy[1])))
		main.city.camera.reset_smoothing()
		for i in 120: await process_frame
		print(spec, " walkable ", main.city.walkable.has(Vector2i(int(xy[0]), int(xy[1]))), " view held back by ", main.city.camera.offset.round())
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/edge-%d.png" % n)
		n += 1
	game.reset()
	quit()
