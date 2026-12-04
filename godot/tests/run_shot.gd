extends SceneTree
## A look at the recruit running and picking something up, and the animals on the street.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 40: await process_frame
	var c = main.city
	var dir := OS.get_environment("SHOTS_DIR")
	Input.action_press("run")
	c.walk_to(c.player.position + Vector2(-300, 150))
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir + "/run.png")
	print("running: ", c.player_sprite.animation)
	Input.action_release("run")
	for i in 200:
		await process_frame
		if c.route.is_empty(): break
	c.play_pickup()
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir + "/pickup.png")
	print("pickup: ", c.player_sprite.animation, "  critters ", c.critters.size())
	game.reset()
	quit()
