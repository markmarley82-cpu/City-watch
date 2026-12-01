extends SceneTree
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	for t in [[12 * 60, "noon"], [19 * 60 + 15, "dusk"], [23 * 60, "night"]]:
		game.state["clock"] = float(t[0])
		main.city_area = "watch-square"
		main._open_city("watch")
		for i in 30: await process_frame
		print(t[1], " night=", main.city.night_amount(), " lights=", main.city.data["lights"].size(), " people=", main.city.people.size(), " label=", main.city.place_label.text)
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("time-" + t[1] + ".png"))
	game.reset()
	quit()
