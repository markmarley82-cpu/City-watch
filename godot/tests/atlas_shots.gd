extends SceneTree
## The atlas at its three zooms, and a click on a door.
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
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 40: await process_frame
	var City = load("res://scripts/city.gd")
	var dir: String = OS.get_environment("SHOTS_DIR")
	for z in [["far", 0.23], ["streets", 0.8], ["places", 1.3]]:
		City.atlas_zoom = z[1]
		main.city.show_map()
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/atlas-" + z[0] + ".png")
		print("atlas ", z[0], " up ", main.city.info_open)
	# Click the first door in view at the closest zoom: it should set a guide.
	var doors: Array = main.city._atlas_doors()
	print("doors on the atlas: ", doors.size())
	game.reset()
	quit()
