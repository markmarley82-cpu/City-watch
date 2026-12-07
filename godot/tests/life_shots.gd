extends SceneTree
## The title painting, a street of ordinary houses lit at night with moths at the lamps, pigeons by
## day, and a shower of rain.
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/" + name + ".png")

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	await _shot("title")
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var D = load("res://scripts/districts.gd")
	for shot in [[Vector2i(120, 250), 1350.0, "night"], [Vector2i(126, 134), 700.0, "day"]]:
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = shot[1]
		main.city_area = D.best_for(shot[0], "")
		main._open_city("cell:%d,%d" % [shot[0].x, shot[0].y])
		for i in 120: await process_frame
		main.city.since_incident = -1e9
		main.city.ui.get_child(0).visible = true
		await _shot("street-" + shot[2])
		var life = main.city.street_life
		print(shot[2], ": moths ", life.moths.size(), ", pigeons ", life.birds.size(), ", lit house sheets in view ", main.city.window_glows.size())
	main.city.street_life.start_rain(60.0)
	for i in 200: await process_frame
	await _shot("street-rain")
	print("rain ", snappedf(main.city.street_life.rain, 0.01), ", puddle rings ", main.city.street_life.rings.size())
	game.reset()
	quit()
