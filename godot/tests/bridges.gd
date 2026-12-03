extends SceneTree
## Walk every bridge end to end, by clicking and by holding a key.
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
	var spans := [[34, 150, 198], [83, 126, 150], [83, 162, 198], [104, 162, 198], [115, 84, 116], [136, 160, 198], [140, 84, 116], [156, 162, 198]]
	if OS.get_environment("X") != "":
		spans = spans.filter(func(q): return str(q[0]) == OS.get_environment("X"))
	for sp in spans:
		for mode in ["keys", "click"]:
			var from := Vector2i(sp[0], sp[1])
			var to := Vector2i(sp[0], sp[2])
			if not D.anywhere(from) or not D.anywhere(to):
				print("bridge x=%d: end not on a street (%s %s)" % [sp[0], D.anywhere(from), D.anywhere(to)])
				break
			main.city_area = D.best_for(from, "")
			main._open_city("cell:%d,%d" % [from.x, from.y])
			for i in 15: await process_frame
			var best := 1e9
			var hops: Array = [main.city_area]
			for step in 10:
				var c = main.city
				c.since_incident = -1e9
				var here: Vector2i = c.to_cell(c.player.position)
				best = minf(best, Vector2(here - to).length())
				if best <= 3.0: break
				if mode == "click":
					c.walk_to(c.to_world(to))
					for i in 600:
						await process_frame
						if main.city != c or c.route.is_empty(): break
				else:
					Input.action_press("move_down")
					Input.action_press("move_left")
					for i in 240:
						await process_frame
						if main.city != c: break
					Input.action_release("move_down")
					Input.action_release("move_left")
				for i in 10: await process_frame
				if false: print("   step ", step, " at ", main.city.to_cell(main.city.player.position), " in ", main.city_area)
				if hops[-1] != main.city_area: hops.append(main.city_area)
			var c2 = main.city
			print("bridge x=%d %s: %s  ended %s  via %s" % [sp[0], mode, "CROSSED" if best <= 3.0 else "STUCK %.0f squares short" % best, c2.to_cell(c2.player.position), " > ".join(hops)])
	game.reset()
	quit()
