extends SceneTree
## With no case in hand an officer in Watch Square offers the next one out loud.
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
	for i in 60: await process_frame
	var c = main.city
	var fails := 0
	print("task: ", c.task_label.text, "  giver fig ", c.witness_figs.has("__giver"), " marker ", c.marker.visible)
	if not c.task_label.text.contains("has a job for you"): fails += 1
	var off: Dictionary = c._offer()
	c.walk_to(c.to_world(c._case_cell(off["place"])))
	for i in 1500:
		await process_frame
		if c.route.is_empty(): break
	for i in 10: await process_frame
	print("prompt: ", c.prompt.text)
	if not c.prompt.text.contains("Hear"): fails += 1
	Input.action_press("interact")
	for i in 3: await process_frame
	Input.action_release("interact")
	print("talking ", c.talking())
	if not c.talking(): fails += 1
	c.skip_talk()
	for i in 10: await process_frame
	print("case in hand: ", game.active_case()["title"] if game.active_case() != null else "none", " | task: ", c.task_label.text)
	if game.active_case() == null: fails += 1
	var dir := OS.get_environment("SHOTS_DIR")
	if dir != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/offer.png")
	print("FAILS ", fails)
	game.reset()
	quit()
