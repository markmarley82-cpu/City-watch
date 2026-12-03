extends SceneTree
## Carts on the streets: wait for some, stand near each and take a picture.
func _initialize() -> void:
	await process_frame
	Engine.time_scale = 4.0
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 600.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	for area in ["centre"]:
		main.city_area = area
		main._open_city("cell:%d,%d" % [D.centre(area).x, D.centre(area).y])
		for i in 10: await process_frame
		var c = main.city
		c.since_incident = -1e9
		c.cross_cool = 1e9
		print(area, " cart squares ", c.cart_cells.size(), " gates ", c.cart_gates.size(), " stops ", c.cart_stops.map(func(s): return s["name"] + ":" + s["kind"]))
		var n := 0
		for i in 1500:
			c.cart_in = minf(c.cart_in, 0.3)
			await process_frame
			if c.carts.size() >= 2 and i % 200 == 199:
				var k = c.carts[n % c.carts.size()]
				c.player.position = c.to_world(c._near_walkable(c.to_cell(k["node"].position + Vector2(60, 40)), 8))
				for j in 20: await process_frame
				root.get_texture().get_image().save_png("/home/claude/qa/cart-%s-%d.png" % [area, n])
				n += 1
				if n >= 3: break
		print("  shots ", n, " carts ", c.carts.map(func(k): return k["driver"] + " -> " + k["going"]))
		# Watch them work for a while: do they arrive, unload and leave?
		var arrived := 0
		var left := 0
		var had := {}
		for i in 2600:
			c.cart_in = minf(c.cart_in, 0.3)
			await process_frame
			for k in c.carts:
				had[k["node"]] = true
				if k["unloading"] > 0.0 and not k.has("counted"):
					k["counted"] = true
					arrived += 1
		print("  carts seen ", had.size(), " deliveries made ", arrived, " still out ", c.carts.size())
	game.reset()
	quit()
