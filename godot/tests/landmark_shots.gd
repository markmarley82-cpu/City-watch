extends SceneTree
## Stands by each named building and takes a picture, by day; one more by night.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 400
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	var marks: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/landmarks.json"))["landmarks"]
	var dir: String = OS.get_environment("SHOTS_DIR")
	var n := 0
	var only: String = OS.get_environment("ONLY")
	for l in marks:
		if only != "" and not only.split(",").has(str(l["name"])):
			n += 1
			continue
		var cell := Vector2i(l["stand"][0], l["stand"][1])
		game.state["clock"] = 600.0 if n != 1 else 1350.0
		if main.city != null:
			main.city.queue_free()
			main.city = null
		main.city_area = D.best_for(cell, "")
		main._open_city("cell:%d,%d" % [cell.x, cell.y])
		for i in 40: await process_frame
		var c = main.city
		c.since_incident = -1e9
		print(l["name"], " standing ", c.walkable.has(c.to_cell(c.player.position)), " at ", c.to_cell(c.player.position), " tag ", c.landmark_list[n]["tag"] != null)
		if dir != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%02d-%s.png" % [dir, n, l["name"]])
		n += 1
	game.reset()
	quit()
