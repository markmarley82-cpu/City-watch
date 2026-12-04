extends SceneTree
## Click the map a long way off (past what is laid out) and you walk all the way there.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	c.since_incident = -1e9
	var D = load("res://scripts/districts.gd")
	var goal: Vector2i = D.spot_anywhere(Vector2i(62, 250), 8)
	print("goal on the ground at the start: ", c.walkable.has(goal))
	Input.action_press("run")
	c.walk_to(c.to_world(goal))
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 240000:
		await process_frame
		c.since_incident = -1e9
		if c.route.is_empty() and c.far_goal == null: break
	Input.action_release("run")
	var end: Vector2i = c.to_cell(c.player.position)
	print("ended at ", end, " wanted ", goal, "  ", "OK" if Vector2(end - goal).length() < 6 else "SHORT")
	print("FAILS ", 0 if Vector2(end - goal).length() < 6 else 1)
	game.reset()
	quit()
