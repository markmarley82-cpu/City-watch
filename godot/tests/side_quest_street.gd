extends SceneTree
## Side quests in the streets: for every quest, walk to its starter's spot in the right district, check the starter
## is standing there, that the offer is theirs (not Colon's), and that hearing them out starts the quest. With
## SHOTS_DIR set, saves a picture of each starter waiting.

var fails := 0


func _shot(name: String) -> void:
	if OS.get_environment("SHOTS_DIR") == "":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(OS.get_environment("SHOTS_DIR"))
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/" + name + ".png")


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
	var only := OS.get_environment("ONLY")
	var checked := 0
	for c in game.all_cases().filter(func(x): return x.get("side", false)):
		if only != "" and not str(c["id"]).ends_with(only):
			continue
		game.state["merit"] = [0, 45, 110, 170][int(c["rank"])]
		game.state["completed"] = {}
		for b in c.get("after", []):
			game.state["completed"][b] = {"outcome": "full", "at": 0, "n": 1}
		game.state["active"] = null
		game.state["clock"] = 11.0 * 60
		var at: Array = game.cases_data["places"][c["starter"]["place"]]["at"]
		var cell := Vector2i(int(at[0]), int(at[1]))
		var snap = D.spot_anywhere(cell)
		if snap == null:
			_fail(c["id"] + ": the starter spot is nowhere near a street")
			continue
		cell = snap
		if main.city != null:
			main.city.queue_free()
			main.city = null
		main.city_area = D.best_for(cell, "")
		main._open_city("cell:%d,%d" % [cell.x, cell.y])
		for i in 30: await process_frame
		var city = main.city
		city.since_incident = -1e9
		var sc = city._case_cell(str(c["starter"]["place"]))
		if sc == null:
			_fail(c["id"] + ": starter spot not in district " + str(main.city_area))
			continue
		city.player.position = city.to_world(sc + Vector2i(2, 1)) if city.walkable.has(sc + Vector2i(2, 1)) else city.to_world(sc)
		for i in 40: await process_frame
		var fig = city.witness_figs.get("__side:" + str(c["id"]))
		if fig == null or not is_instance_valid(fig):
			_fail(c["id"] + ": nobody waiting at the starter spot")
		var off: Dictionary = city._offer()
		if off.get("case", {}).get("id", "") != c["id"]:
			_fail(c["id"] + ": the offer here is " + str(off.get("case", {}).get("id", "nothing")))
		await _shot("side-" + str(c["id"]))
		city.take_offer()
		for i in 5: await process_frame
		for k in 30:      # click through what they have to say: the quest starts when they have said it
			if not city.talking():
				break
			city._next_talk()
			for i in 3: await process_frame
		if game.active() == null or game.active()["id"] != c["id"]:
			_fail(c["id"] + ": hearing them out did not start it")
		else:
			print("%s  %-22s  %s: started" % [c["id"], c["title"], main.city_area])
			checked += 1
	print("started %d side quests from the street" % checked)
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)


func _fail(t: String) -> void:
	fails += 1
	print("FAIL ", t)
