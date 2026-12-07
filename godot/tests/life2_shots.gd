extends SceneTree
## Gulls and rats in the rough streets, and somebody sweeping a shop step of a morning.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var D = load("res://scripts/districts.gd")
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-index.json"))["areas"]
	var fails := 0
	for area in ["shades", "watch-square"]:
		var c: Array = index[area]["centre"]
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = 480.0
		main.city_area = area
		main._open_city("cell:%d,%d" % [int(c[0]), int(c[1])])
		for i in 60: await process_frame
		main.city.since_incident = -1e9
		var life = main.city.street_life
		var rats := 0
		var gulls := 0
		var sweeps := 0
		var got := {}
		for i in 300:
			await process_frame
			rats = maxi(rats, life.rats.size())
			gulls = maxi(gulls, life.gulls.size())
			sweeps = maxi(sweeps, life.sweepers.size())
			if i % 8 == 0:
				var seen := {"rat": life.rats.map(func(x): return x["node"]), "gull": life.gulls.map(func(x): return x["node"]), "sweeper": life.sweepers.values()}
				for kind in seen:
					for n in seen[kind]:
						if got.has(kind + area) or not is_instance_valid(n): continue
						var at: Vector2 = (n as Node2D).get_global_transform_with_canvas().origin + (Vector2(40, 60) if kind != "sweeper" else Vector2.ZERO)
						if at.x > 220 and at.x < 1700 and at.y > 220 and at.y < 860:
							await RenderingServer.frame_post_draw
							root.get_texture().get_image().get_region(Rect2i(int(at.x) - 200, int(at.y) - 200, 400, 400)).save_png(OS.get_environment("SHOTS_DIR") + "/%s-%s.png" % [kind, area])
							got[kind + area] = true
		for kind in ["gull", "sweeper"]:
			var list: Array = life.gulls.map(func(x): return x["node"]) if kind == "gull" else life.sweepers.values()
			if list.is_empty() or not is_instance_valid(list[0]): continue
			var n: Node2D = list[0]
			main.city.player.position = n.position + Vector2(150, 40)
			main.city.camera.reset_smoothing()
			for k in 6: await process_frame
			var at: Vector2 = n.get_global_transform_with_canvas().origin + (Vector2(40, 60) if kind != "sweeper" else Vector2.ZERO)
			await RenderingServer.frame_post_draw
			if at.x > 200 and at.x < 1720 and at.y > 200 and at.y < 880:
				root.get_texture().get_image().get_region(Rect2i(int(at.x) - 200, int(at.y) - 200, 400, 400)).save_png(OS.get_environment("SHOTS_DIR") + "/%s-%s.png" % [kind, area])
				got[kind + area] = true
		print(area, " (", main.city.mood(), "): rats ", rats, ", gulls ", gulls, ", sweepers ", sweeps, ", pictured ", got.keys())
		if area == "shades" and gulls == 0: fails += 1
		if area == "watch-square" and sweeps == 0: fails += 1
	print("FAILS ", fails)
	game.reset()
	quit(fails)
