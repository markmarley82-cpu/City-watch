extends SceneTree
## How well does walking work? Click many spots and see that you always get somewhere near.
## (Walking with the keys was taken out, Mark 15 Dec 2026.)
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	for area in [OS.get_environment("AREA")]:
		main.city_area = area
		var mid: Vector2i = load("res://scripts/districts.gd").centre(area)
		main._open_city("cell:%d,%d" % [mid.x, mid.y])
		for i in 10: await process_frame
		var c = main.city
		c.since_incident = -1e9
		var cells: Array = c.walkable.keys()
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var arrived := 0
		var corners := 0
		var total := 0.0
		for trial in 40:
			c.cross_cool = 1e9
			c.player.position = c.to_world(cells[rng.randi() % cells.size()])
			var target: Vector2 = c.to_world(cells[rng.randi() % cells.size()]) + Vector2(rng.randf_range(-200, 200), rng.randf_range(-120, 120))
			c.walk_to(target)
			if c.route.is_empty(): continue
			var end: Vector2 = c.route[-1]
			corners += c.route.size()
			var ok := true
			var at: Vector2 = c.player.position
			for p in c.route:
				if not c._clear(at, p): ok = false
				at = p
			if ok and end.distance_to(target) < 260: arrived += 1
			total += end.distance_to(target)
		print(area, " clicks: ", arrived, "/40 good routes, avg ", int(total / 40), " px from the click, avg ", corners / 40.0, " turns")
	game.reset()
	quit()
