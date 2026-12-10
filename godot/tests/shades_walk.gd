extends SceneTree
## Walk from the mouth of the Shades by Biers towards the middle of the Shades, by clicks, and see
## whether you get there.
func _initialize() -> void:
	await process_frame
	Engine.time_scale = 4.0
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 720.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var idx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-index.json"))["areas"]
	var goal := Vector2i(int(idx["shades"]["centre"][0]), int(idx["shades"]["centre"][1]))
	main._open_city("cell:95,256")
	for i in 20: await process_frame
	var hops: Array = [main.city_area]
	var best := 1e9
	for step in 30:
		var c = main.city
		c.since_incident = -1e9
		var here: Vector2i = c.to_cell(c.player.position)
		best = minf(best, Vector2(goal - here).length())
		if main.city_area == "shades" and Vector2(goal - here).length() < 6.0: break
		var way: Vector2 = Vector2(goal - here)
		var hop: Vector2i = here + Vector2i(way.normalized() * minf(10.0, way.length()))
		c.walk_to(c.to_world(c._near_walkable(hop, 6)))
		for i in 240:
			await process_frame
			if main.city != c or c.route.is_empty(): break
		for i in 6: await process_frame
		if hops[-1] != main.city_area: hops.append(main.city_area)
	print("SHADES WALK: reached the Shades ", main.city_area == "shades", "; closest ", int(best), " squares from its middle ", goal, "; via ", " > ".join(hops))
	print("SHADES ", "PASS" if main.city_area == "shades" and best < 6.0 else "FAIL")
	game.reset()
	quit(0 if main.city_area == "shades" and best < 6.0 else 1)
