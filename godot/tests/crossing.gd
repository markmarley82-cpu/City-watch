extends SceneTree
## One city: follow the guide from the Watch House to far places and count the hand-overs.
func _initialize() -> void:
	await process_frame
	Engine.time_scale = 6.0
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	var targets: Array = []
	for a in D.all():
		if a != "watch-square" and D.anywhere(D.centre(a)) and not D.path(Vector2i(126, 132), D.centre(a)).is_empty(): targets.append(a)
	print("districts ", D.all().size(), " reachable on foot ", targets.size())
	for a in targets:
		if OS.get_environment("ONLY") != "" and not OS.get_environment("ONLY").split(",").has(a): continue
		main.city_area = "watch-square"
		main._open_city("watch")
		for i in 10: await process_frame
		var goal: Vector2i = D.centre(a)
		main.city.dest = {"area": a, "cell": goal, "name": a}
		var hops: Array = ["watch-square"]
		var t0 := Time.get_ticks_msec()
		var ok := false
		for step in 400:
			var c = main.city
			c.since_incident = -1e9
			for i in 3: await process_frame
			if c.dest.is_empty() or Vector2(c.to_cell(c.player.position) - goal).length() <= 3.0:
				ok = true
				break
			if hops[-1] != main.city_area: hops.append(main.city_area)
			c.walk_to(c.marker.position)
			for i in 4000:
				await process_frame
				if main.city != c or c.route.is_empty(): break
			for i in 12: await process_frame
		if hops[-1] != main.city_area: hops.append(main.city_area)
		print(a, ": ", "ARRIVED" if ok else "STUCK at %s in %s (marker %s) next %s best %s cool %s" % [main.city.to_cell(main.city.player.position), main.city_area, main.city.to_cell(main.city.marker.position), main.city._edge_next, D.best_for(main.city._edge_next, main.city_area) if main.city._edge_next != null else "-", main.city.cross_cool], "  via ", " > ".join(hops))
	# How long does a hand-over take?
	var t := Time.get_ticks_msec()
	main.city.cross.emit("hidepark", D.centre("hidepark"), null)
	await process_frame
	print("hand-over took ", Time.get_ticks_msec() - t, " ms")
	game.reset()
	quit()
