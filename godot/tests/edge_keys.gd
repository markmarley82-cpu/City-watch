extends SceneTree
## Hold a key at the edge of a district: you should walk on into the next one.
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
	var D = load("res://scripts/districts.gd")
	var tries := 0
	var crossed := 0
	var walls := 0
	for area in ["watch-square", "centre", "d18", "shades"]:
		var w: Dictionary = D.walk_of(area)
		# Edge squares of this district whose neighbour is street in another district.
		var edges: Array = []
		for c in w:
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not w.has(c + d) and D.anywhere(c + d): edges.append([c, d])
		for k in 6:
			var e: Array = edges[(k * 7919) % edges.size()]
			main.city_area = area
			main._open_city("cell:%d,%d" % [e[0].x, e[0].y])
			for i in 8: await process_frame
			var c = main.city
			c.since_incident = -1e9
			var dirv: Vector2 = c.to_world(e[0] + e[1]) - c.to_world(e[0])
			var keys: Array = []
			if dirv.x > 0: keys.append("move_right")
			else: keys.append("move_left")
			if dirv.y > 0: keys.append("move_down")
			else: keys.append("move_up")
			for key in keys: Input.action_press(key)
			var before: String = main.city_area
			for i in 150:
				await process_frame
				if main.city_area != before: break
			for key in keys: Input.action_release(key)
			tries += 1
			if main.city_area != before: crossed += 1
			else:
				walls += 1
				print("  wall: ", area, " at ", e[0], " going ", e[1], " ended ", main.city.to_cell(main.city.player.position))
			for i in 4: await process_frame
	print("edge walks ", tries, " crossed ", crossed, " walls ", walls)
	game.reset()
	quit()
