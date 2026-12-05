extends SceneTree
## The street figures' shader must keep a node's own tint and fade: a figure tinted red and half
## faded reads red and lets the street show through; a fully faded one cannot be seen at all.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 720.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	c.since_incident = -1e9
	var p = c.people[0]
	p["wait"] = 99.0
	p["route"] = []
	p["node"].position = c.player.position + Vector2(80, 0)
	var out := []
	for tint in [Color(1, 1, 1, 1), Color(1, 0.2, 0.2, 1), Color(1, 1, 1, 0.0)]:
		c.player.modulate = tint
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		var img: Image = root.get_texture().get_image()
		var at: Vector2 = c.get_viewport().get_canvas_transform() * (c.player.global_position + Vector2(0, -26))
		var sum := Color(0, 0, 0)
		for dx in range(-6, 7):
			for dy in range(-10, 11):
				var px := img.get_pixel(int(at.x) + dx, int(at.y) + dy)
				sum += px
		out.append(sum / 273.0)
	print("plain ", out[0], "  red ", out[1], "  gone ", out[2])
	print("ok ", out[1].r > out[1].g * 1.6 and out[1].g < out[0].g * 0.6 and (out[2] - out[0]).r != 0.0)
	game.reset()
	quit()
