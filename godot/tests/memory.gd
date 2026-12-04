extends SceneTree
## Walk the whole city twice over and watch the memory: it must level off, not climb.
func _mb() -> String:
	return "%d MB engine, %d MB pictures, %d nodes" % [OS.get_static_memory_usage() / 1048576, int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)) / 1048576, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))]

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
	var D = load("res://scripts/districts.gd")
	print("start: ", _mb(), "  parts ", c.parts.size())
	Input.action_press("run")
	for lap in 3:
		for stop in [Vector2i(115, 245), Vector2i(62, 250), Vector2i(72, 62), Vector2i(180, 150), Vector2i(136, 158)]:
			var goal: Vector2i = D.spot_anywhere(stop, 8)
			c.since_incident = -1e9
			c.walk_to(c.to_world(goal))
			var t0 := Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < 120000:
				await process_frame
				c.since_incident = -1e9
				if c.route.is_empty() and c.far_goal == null: break
		print("lap ", lap + 1, ": ", _mb(), "  parts ", c.parts.size(), "  kept ", c._kept.size(), "  asked ", c._asked.size(), "  people ", c.people.size(), " critters ", c.critters.size(), " carts ", c.carts.size(), " doors ", c.doors.size(), " tall ", c.tall.size(), " sprites ", c.sprite_nodes.size())
	Input.action_release("run")
	game.reset()
	quit()
