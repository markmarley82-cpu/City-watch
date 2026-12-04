extends SceneTree
## V in the street swaps the player to the high-angle test figure and back.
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
	for i in 40: await process_frame
	var c = main.city
	var dir := OS.get_environment("SHOTS_DIR")
	var fails := 0
	for k in 2:
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_V
		ev.pressed = true
		Input.parse_input_event(ev)
		for i in 4: await process_frame
		var up := InputEventKey.new()
		up.physical_keycode = KEY_V
		up.pressed = false
		Input.parse_input_event(up)
		for i in 40: await process_frame
		var path: String = (c.player_sprite.sprite_frames.get_frame_texture("idle", 0) as AtlasTexture).atlas.resource_path
		print("press ", k + 1, ": test figure ", c._angle_test, "  sheet ", path.get_file())
		if c._angle_test != (k == 0) or path.contains("pilot") != (k == 0): fails += 1
		if dir != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dir + "/angle-%d.png" % k)
	print("FAILS ", fails)
	game.reset()
	quit()
