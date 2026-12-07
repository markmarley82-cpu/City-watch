extends SceneTree
## The street endings of the indoor cases: who turns up, and that it is their own painted figure.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var dir: String = OS.get_environment("SHOTS_DIR")
	var extras: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	for id in ["CW-IN-04", "CW-IN-07", "CW-IN-08", "CW-IN-05"]:
		var kase: Dictionary = game.case_by_id(id)
		if game.active() != null: game.abandon()
		game.accept(kase)
		game.active()["clues"] = extras[id]["_case"]["finale"]["needs"].duplicate()
		if main.city != null:
			main.city.queue_free()
			main.city = null
		main.city_area = "watch-square"
		main._open_city("watch")
		var seen := false
		for i in 240:
			await process_frame
			if not main.city.job.is_empty():
				seen = true
				break
		for i in 20: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/end-" + id + ".png")
		print(id, " someone turned up: ", seen, " as ", main.city.job.get("kind", "-"))
	game.reset()
	quit()
