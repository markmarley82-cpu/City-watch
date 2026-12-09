extends SceneTree
## Pictures along the Brass Bridge chase, following at a walk: is the lad in sight, on a street, the right size?
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "prologue", "stage": "chase", "evidence": [], "choice": null, "lookout": ""}
	game.state["clock"] = 600.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var B = load("res://scripts/bridge_case.gd")
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 30: await process_frame
	var c = main.city
	var dir: String = OS.get_environment("SHOTS_DIR")
	c._case_act("chase")
	var n := 0
	for f in 60 * 40:
		if c.runner_route.is_empty(): break
		if f % 12 == 0:
			c.route = c.pathfind(c.to_cell(c.player.position), c.to_cell(c.marker.position))
		await physics_frame
		if f % 110 == 60:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/chase-%02d.png" % [dir, n])
			print("shot ", n, " lad at ", c.to_cell(c.runner.position), " you at ", c.to_cell(c.player.position))
			n += 1
	for i in 30: await physics_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/chase-end.png" % dir)
	print("end: lad at ", c.to_cell(c.runner.position), " task: ", c.task_label.text)
	game.reset()
	quit()
