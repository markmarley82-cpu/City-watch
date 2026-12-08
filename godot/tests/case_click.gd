extends SceneTree
## Pointing at the case's own people or its mark means the case, not the door behind them; and
## clicking walks you there and gets on with it.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 60: await process_frame
	var city = main.city
	city.since_incident = -1e9
	city.bridge.start()
	game.state["bridge"]["stage"] = "robbery"
	var fails := 0
	city.player.position = city.to_world(city._near_walkable(city.bridge.STOPS["bridge"] + Vector2i(-9, 2)))
	city.camera.reset_smoothing()
	for i in 60: await process_frame
	if not city.case_figs.has("carter"):
		print("FAIL no carter"); quit(1); return
	var carter: Node2D = city.case_figs["carter"]
	var on_screen: Vector2 = city.get_viewport().get_canvas_transform() * (carter.position + Vector2(0, -30))
	Input.warp_mouse(on_screen)
	var mv := InputEventMouseMotion.new()
	mv.position = on_screen
	mv.global_position = on_screen
	Input.parse_input_event(mv)
	for i in 10: await process_frame
	print("pointing at the carter: ", city.hover.get("kind", "nothing"), " | ", city.hover_label.text if city.hover_label.visible else "")
	if city.hover.get("kind", "") != "case": fails += 1; print("FAIL the carter is not what the pointer picks")
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = on_screen
	ev.global_position = on_screen
	city._unhandled_input(ev)
	var stage_before: String = str(game.state["bridge"].get("stage"))
	for i in 900:
		await process_frame
		if str(game.state["bridge"].get("stage")) != stage_before or city.talking() or (city.panel != null and city.panel.visible): break
	print("after the click: stage ", game.state["bridge"].get("stage"), ", talking ", city.talking(), ", panel ", city.panel != null and city.panel.visible)
	if str(game.state["bridge"].get("stage")) == stage_before and not city.talking() and not (city.panel != null and city.panel.visible): fails += 1; print("FAIL clicking the carter did nothing")
	print("FAILS ", fails)
	game.reset()
	quit(fails)
