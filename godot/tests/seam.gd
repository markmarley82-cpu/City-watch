extends SceneTree
## Walking right across the city: the street is never rebuilt, you never jump, the view never leaves you.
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
	main._open_city("cell:136,158")
	for i in 30: await process_frame
	var first = main.city
	print("start parts ", first.parts)
	var D = load("res://scripts/districts.gd")
	var fails := 0
	var changes := 0
	var worst_jump := 0.0
	var worst_cam := 0.0
	var worst_ms := 0
	var seen_parts := {}
	for stop in [Vector2i(115, 245), Vector2i(62, 250), Vector2i(72, 62), Vector2i(136, 158)]:
		var goal: Vector2i = D.spot_anywhere(stop, 8)
		var way: Array = D.path(first.to_cell(first.player.position), goal)
		var k := 0
		Input.action_press("run")
		while k < way.size() - 1:
			k = mini(k + 5, way.size() - 1)
			var c = main.city
			if c != first:
				print("FAIL the street was rebuilt"); fails += 1; first = c
			c.since_incident = -1e9
			c.skip_talk()
			if not c.walkable.has(way[k]):
				# not on the ground yet: wait for it to arrive
				var t0 := Time.get_ticks_msec()
				while Time.get_ticks_msec() - t0 < 20000:
					await process_frame
					if c.walkable.has(way[k]): break
				if not c.walkable.has(way[k]):
					print("FAIL the street ahead never arrived at ", way[k], " parts ", c.parts); fails += 1; break
			c.walk_to(c.to_world(way[k]))
			if c.route.is_empty() and c.to_cell(c.player.position) != way[k]:
				print("FAIL no way from ", c.to_cell(c.player.position), " to ", way[k], "  both on the ground ", c.walkable.has(c.to_cell(c.player.position)), c.walkable.has(way[k]), "  same piece ", c._same_piece(c.to_cell(c.player.position), way[k])); fails += 1
				break
			var last: Vector2 = c.player.position
			var parts_before: int = c.parts.hash()
			for i in 900:
				var t := Time.get_ticks_msec()
				await process_frame
				var ms := Time.get_ticks_msec() - t
				worst_ms = maxi(worst_ms, ms)
				var step: float = c.player.position.distance_to(last)
				worst_jump = maxf(worst_jump, step)
				last = c.player.position
				worst_cam = maxf(worst_cam, c.camera.get_screen_center_position().distance_to(c.player.position))
				if c.parts.hash() != parts_before:
					parts_before = c.parts.hash()
					changes += 1
					for id in c.parts: seen_parts[id] = true
				if c.route.is_empty(): break
		Input.action_release("run")
		var end: Vector2i = main.city.to_cell(main.city.player.position)
		print("reached ", end, " (wanted ", goal, ")  area ", main.city_area, "  parts down ", main.city.parts.size(), "  people ", main.city.people.size())
		if Vector2(end - goal).length() > 8: fails += 1
	print("districts added or dropped ", changes, " times; ", seen_parts.size(), " different districts seen")
	print("biggest step in one frame ", snappedf(worst_jump, 0.1), " px;  view furthest from you ", snappedf(worst_cam, 0.1), " px;  slowest frame ", worst_ms, " ms")
	if worst_jump > 40.0 or worst_cam > 140.0 or changes < 4: fails += 1
	if OS.get_environment("PROFILE") != "": print("slowest single calls (ms): ", main.city._prof_max)
	print("FAILS ", fails)
	game.reset()
	quit()
