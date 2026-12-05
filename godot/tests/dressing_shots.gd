extends SceneTree
## Pictures of the street clutter and stalls: AT="x,y;x,y" lists the squares to stand on.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 400
	game.state["clock"] = float(OS.get_environment("CLOCK")) if OS.get_environment("CLOCK") != "" else 600.0
	seed(7)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	var dir: String = OS.get_environment("SHOTS_DIR")
	var n := 0
	for part in OS.get_environment("AT").split(";"):
		var xy := part.split(",")
		var cell := Vector2i(int(xy[0]), int(xy[1]))
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = float(OS.get_environment("CLOCK")) if OS.get_environment("CLOCK") != "" else 600.0
		main.city_area = D.best_for(cell, "")
		main._open_city("cell:%d,%d" % [cell.x, cell.y])
		for i in 40: await process_frame
		main.city.since_incident = -1e9
		# somebody standing beside you, so a passer-by is always in the picture
		if not main.city.people.is_empty():
			var p = main.city.people[0]
			p["node"].position = main.city.player.position + Vector2(70, 10)
			p["node"].visible = true
			p["route"] = []
			p["wait"] = 99.0
			for i in 6: await process_frame
		print("place ", main.city.place_label.text, " night ", snappedf(main.city.night_amount(), 0.01))
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%sd%02d.png" % [dir, OS.get_environment("TAG"), n])
		n += 1
	game.reset()
	quit()
