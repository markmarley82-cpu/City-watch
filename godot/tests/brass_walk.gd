extends SceneTree
## From Watch Square on to Brass Bridge and over, holding the keys, then by clicks.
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
	for mode in ["keys", "click"]:
		main.city_area = "watch-square"
		main._open_city("cell:136,158")
		for i in 15: await process_frame
		var hops: Array = [main.city_area]
		var far := 0
		for step in 40:
			var c = main.city
			c.since_incident = -1e9
			if mode == "keys":
				Input.action_press("move_down")
				Input.action_press("move_left")
				for i in 60:
					await process_frame
					if main.city != c: break
				Input.action_release("move_down")
				Input.action_release("move_left")
			else:
				var here: Vector2i = c.to_cell(c.player.position)
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_RIGHT
				click.pressed = true
				c.fake_mouse = c.to_world(Vector2i(136, mini(here.y + 9, 200)))
				click.position = c.get_viewport().get_canvas_transform() * c.fake_mouse
				c._unhandled_input(click)
				for i in 300:
					await process_frame
					if main.city != c or (c.route.is_empty() and i > 20): break
			for i in 8: await process_frame
			if hops[-1] != main.city_area: hops.append(main.city_area)
			far = maxi(far, main.city.to_cell(main.city.player.position).y)
			if far >= 197: break
		print("Brass Bridge by %s: %s (got to row %d; over is 197)  via %s" % [mode, "CROSSED" if far >= 197 else "STUCK", far, " > ".join(hops)])
	game.reset()
	quit()
