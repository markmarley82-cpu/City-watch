extends SceneTree
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	game.state["clock"] = 600.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 20: await process_frame
	var c = main.city
	c.incidents = load("res://scripts/incidents.gd").new(game)
	game.state["incidents"] = {"done": 3, "merit": 0, "active": {"type": "lost", "stage": "open"}, "log": [], "walks": 7}
	print("type ", c.incidents.active())
	c.show_incident()
	c.camera.zoom = Vector2(4, 4)
	for i in 10: await process_frame
	c.panel.visible = false
	for i in 3: await process_frame
	_save("lost-1")
	c.panel.visible = true
	c._incident_choose("shawl")
	c.panel.visible = false
	for i in 400:
		await process_frame
		if c.mum_route.is_empty(): break
	for i in 10: await process_frame
	print("mum arrived ", c.mum_route.is_empty(), " ", c.lost_mum != null)
	_save("lost-2")
	# Another incident with its people, and the partner talking.
	c._clear_lost(0.01)
	for i in 90: await process_frame
	game.state["incidents"]["active"] = {"type": "neighbours", "stage": "open"}
	c.show_incident()
	c.panel.visible = false
	c.say_partner(load("res://scripts/partners.gd").CHATTER["nobby"]["any"][0])
	for i in 10: await process_frame
	print("figures ", c.incident_figs.size(), " bubble ", c.bubble.visible)
	_save("lost-3")
	game.reset()
	quit()
func _save(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(n + ".png"))
