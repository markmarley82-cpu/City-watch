extends SceneTree
## Walk along Treacle Mine Road: its name comes up, the light is the district's, and the folk who
## turn up ahead are the street's own.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 400
	game.state["clock"] = 600.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	var cell := Vector2i(30, 197)
	main.city_area = D.best_for(cell, "")
	main._open_city("cell:%d,%d" % [cell.x, cell.y])
	for i in 30: await process_frame
	var c = main.city
	c.since_incident = -1e9
	var names := {}
	c.walk_to(c.to_world(c._near_walkable(Vector2i(56, 230), 6)), true)
	for i in 3000:
		await process_frame
		if c.street != "": names[c.street] = true
		if c.route.is_empty() and i > 60: break
	print("streets named on the way: ", names.keys())
	print("tint ", c.district_tint, " mood ", c.mood())
	# send everyone far away so they come back as the street's own
	for p in c.people: p["node"].position += Vector2(5000, 0)
	c._move_far_people()
	var who := {}
	for p in c.people: who[p["info"]["id"]] = who.get(p["info"]["id"], 0) + 1
	print("folk: ", who)
	var dir: String = OS.get_environment("SHOTS_DIR")
	if dir != "":
		c.street = ""
		for i in 80: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/street.png")
	print("ok ", names.has("Treacle Mine Road"))
	game.reset()
	quit()
