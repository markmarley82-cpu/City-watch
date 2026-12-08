extends SceneTree
## The first case as the player sees it: the instruction, the thing to press, and a choice of things to do.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 60: await process_frame
	var city = main.city
	city.since_incident = -1e9
	city.bridge.start()
	game.state["bridge"]["stage"] = "robbery"
	var out := OS.get_environment("SHOTS_DIR")
	var fails := 0
	# 1: just outside the Watch House, the instruction and the trail
	for i in 90: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/first-1-instruction.png")
	print("instruction: ", city.task_label.text, " | trail squares ", city.trail_pts.size())
	if not city.task_label.text.begins_with("Next:") or city.trail_pts.size() < 5: fails += 1; print("FAIL no instruction or trail")
	# 2: four squares short of the carter, the thing to press
	city.player.position = city.to_world(city._near_walkable(city.bridge.STOPS["bridge"] + Vector2i(-3, 1)))
	city.camera.reset_smoothing()
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/first-2-press.png")
	print("button: ", city.enter_button.visible, " '", city.enter_button.text.strip_edges(), "'")
	if not city.enter_button.visible or not city.enter_button.text.contains("carter"): fails += 1; print("FAIL nothing to press by the carter")
	# 3: later, several things to do at the bridge
	game.state["bridge"]["stage"] = "fought"
	game.state["bridge"]["lookout"] = "caught"
	city.bridge.act("paid")
	city.player.position = city.to_world(city._near_walkable(city.bridge.STOPS["bridge"] + Vector2i(-1, 1)))
	city.camera.reset_smoothing()
	for i in 60: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/first-3-choice.png")
	print("choices: ", city.spot_choice.get("targets", []).map(func(t): return t["id"]), " | line: ", city.prompt.text)
	print("FAILS ", fails)
	game.reset()
	quit(fails)
