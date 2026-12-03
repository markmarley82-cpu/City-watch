extends SceneTree
## Carts on the streets: wait for some, stand near each and take a picture.
func _initialize() -> void:
	await process_frame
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
	for area in ["watch-square", "centre"]:
		main.city_area = area
		main._open_city("cell:%d,%d" % [D.centre(area).x, D.centre(area).y])
		for i in 10: await process_frame
		var c = main.city
		c.since_incident = -1e9
		c.cross_cool = 1e9
		print(area, " runs ", c.cart_runs.size())
		var n := 0
		for i in 4000:
			c.cart_in = minf(c.cart_in, 0.3)
			await process_frame
			if c.carts.size() >= 2 and i % 200 == 199:
				var k = c.carts[n % c.carts.size()]
				c.player.position = c.to_world(c._near_walkable(c.to_cell(k["node"].position + Vector2(60, 40)), 8))
				for j in 20: await process_frame
				root.get_texture().get_image().save_png("/home/claude/qa/cart-%s-%d.png" % [area, n])
				n += 1
				if n >= 3: break
		print("  shots ", n, " carts ", c.carts.size())
	game.reset()
	quit()
