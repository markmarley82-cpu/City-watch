extends SceneTree
## The game picks up the next art jobs by itself when the files appear (run with stand-in files in place).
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
	var UI = load("res://scripts/ui.gd")
	var Cast = load("res://scripts/cast.gd")
	print("actions sheet found ", Cast.has("street", "recruit-human-actions"), "  run ", c.player_sprite.sprite_frames.has_animation("run"), "  pickup ", c.player_sprite.sprite_frames.has_animation("pickup"))
	Input.action_press("run")
	c.walk_to(c.player.position + Vector2(-260, 130))
	for i in 20: await process_frame
	print("gait while running: ", c.player_sprite.animation)
	Input.action_release("run")
	for i in 120:
		await process_frame
		if c.route.is_empty(): break
	c.play_pickup()
	await process_frame
	print("picking up: ", c.player_sprite.animation)
	for i in 90: await process_frame
	print("then: ", c.player_sprite.animation)
	print("map art ", UI.has_map_art(), "  ending face ", UI.portrait_for("The lad in the red cap") != null, "  ending figure ", Cast.has("street", "lad-red-cap"))
	c.show_map()
	for i in 10: await process_frame
	print("map opened without error: ", c.info_open)
	game.reset()
	quit()
