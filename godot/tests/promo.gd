extends SceneTree
## Pictures for showing the game off: streets at different hours, rooms, the map. No HUD.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 400
	seed(7)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	var dir: String = OS.get_environment("SHOTS_DIR")
	var marks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/landmarks.json"))
	var stand := {}
	for l in marks["landmarks"]:
		stand[l["name"]] = Vector2i(l["stand"][0], l["stand"][1])
	stand["watch"] = Vector2i(126, 134)
	for shot in [["watch", 1140.0, "dusk"], ["the-bucket", 1320.0, "night"], ["tower-of-art", 600.0, "day"], ["temple-of-blind-io", 1320.0, "night"],
			["ramkin-house", 660.0, "day"], ["clacks-tower", 1170.0, "dusk"], ["hide-park-bandstand", 720.0, "day"], ["pork-futures-warehouse", 1350.0, "night"],
			["university-gates", 1140.0, "dusk"], ["hobsons-livery-stable", 600.0, "day"]]:
		var cell: Vector2i = stand[shot[0]]
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = shot[1]
		main.city_area = D.best_for(cell, "")
		main._open_city("cell:%d,%d" % [cell.x, cell.y])
		for i in 90: await process_frame
		main.city.since_incident = -1e9
		main.city.ui.visible = false
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/street-%s-%s.png" % [dir, shot[0], shot[2]])
		print("street ", shot[0], " night ", snappedf(main.city.night_amount(), 0.01))
	main.city.ui.visible = true
	for door in ["landmark:gimlets-delicatessen", "landmark:the-bucket", "landmark:university-gates", "landmark:ramkin-house", "landmark:pork-futures-warehouse",
			"landmark:temple-of-blind-io", "landmark:bearhuggers-distillery", "landmark:hobsons-livery-stable", "landmark:trolls-head", "landmark:times-office"]:
		if main.city == null:
			main._open_city("watch")
			for i in 30: await process_frame
		main._on_city_door(door, "")
		for i in 30: await process_frame
		var rm = main.room
		if rm == null:
			print("no room ", door)
			continue
		# stand somewhere in the middle of things: by the second thing to look at
		var looks: Array = rm.hotspots.filter(func(h): return h["kind"] == "examine")
		rm.player.position = rm._px(looks[1]["stand"])
		rm.ui.visible = false
		for i in 40: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/room-%s.png" % [dir, door.substr(9)])
		print("room ", door)
		rm.exited.emit()
		for i in 30: await process_frame
	game.reset()
	quit()
