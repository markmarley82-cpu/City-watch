extends SceneTree
## The Brass Bridge chase: how far the lookout runs, and how long it takes to run him down.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "prologue", "stage": "chase", "evidence": [], "choice": null, "lookout": ""}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var B = load("res://scripts/bridge_case.gd")
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 15: await process_frame
	var c = main.city
	var ok := true
	for mode in ["run", "walk"]:
		c.player.position = c.to_world(B.STOPS["bridge"])
		if c.runner != null:
			c.runner.queue_free()
			c.runner = null
		game.state["bridge"]["stage"] = "chase"
		c._case_act("chase")
		var px := 0.0
		var prev: Vector2 = c.runner.position
		for p in c.runner_route:
			px += prev.distance_to(p)
			prev = p
		var early: Array = c.bridge.actions_at(B.STOPS["alley"], 4.2).filter(func(a): return a[0] == "collar")
		var frames := 0
		var area0: String = main.city_area
		var min_gap := 1e9
		var marker_on_him := true
		if mode == "run": Input.action_press("run")
		while frames < 60 * 90 and main.city == c and not c.runner_route.is_empty():
			# The player does what the screen says: follows the red dashes to the mark.
			if frames % 12 == 0:
				c.route = c.pathfind(c.to_cell(c.player.position), c.to_cell(c.marker.position))
			await physics_frame
			frames += 1
			if frames > 60: min_gap = minf(min_gap, c.runner.position.distance_to(c.player.position))
			if frames > 30 and c.marker.position.distance_to(c.runner.position) > 80.0: marker_on_him = false
		Input.action_release("run")
		var secs := frames / 60.0
		# Then up to him, wherever he has stopped: the yard, or where you cut him off.
		var headed_off: bool = c.to_cell(c.runner.position).distance_to(B.STOPS["alley"]) > 3.0
		for i in 60 * 20:
			if main.city != c: break
			if i % 12 == 0:
				c.route = c.pathfind(c.to_cell(c.player.position), c.to_cell(c.runner.position))
			await physics_frame
			if c.player.position.distance_to(c.runner.position) <= 60.0: break
		var late: Array = c.bridge.actions_at(c.to_cell(c.player.position), 4.2).filter(func(a): return a[0] == "collar") if main.city == c else []
		var good: bool = main.city == c and c.runner_route.is_empty() and early.is_empty() and late.size() == 1 and marker_on_him and secs >= 6.0
		ok = ok and good
		print("%s: he runs %d squares, %d px; run down in %.1f s; closest %d px; headed him off %s; mark stayed on him %s; collar before he is cornered %s; collar in the yard %s; same district %s  -> %s" % [
			mode, c.runner_route.size() if false else int(px / 31.3), int(px), secs, int(min_gap), headed_off, marker_on_him, not early.is_empty(), late.size() == 1, main.city == c and main.city_area == area0, "OK" if good else "WRONG"])
	print("CHASE ", "PASS" if ok else "FAIL")
	game.reset()
	quit()
