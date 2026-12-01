extends SceneTree
## The opening played in the streets: alarm, bridge, chase, fight in the yard.

var main

func _walk_to(c, cell: Vector2i) -> void:
	c.route = c.pathfind(c.to_cell(c.player.position), cell)
	for i in 900:
		await process_frame
		if c.route.is_empty(): break

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	main.duty.name_edit.text = "Lindsay"
	main.duty._sign()
	main.duty.show_bridge()
	main.duty._bridge_act("alarm")
	for i in 30: await process_frame
	var c = main.city
	print("in city ", c != null, " stage ", game.state["bridge"]["stage"], " next ", c.bridge.next_stop())
	_save("op-1-street")
	await _walk_to(c, c.bridge.STOPS["bridge"])
	for i in 10: await process_frame
	print("at bridge actions ", c.bridge.actions_at(c.to_cell(c.player.position)))
	c.show_case_here()
	for i in 5: await process_frame
	_save("op-2-bridge")
	c._case_act("carter")
	c._case_act("chase")
	for i in 60: await process_frame
	_save("op-3-chase")
	await _walk_to(c, c.bridge.STOPS["alley"])
	for i in 200: await process_frame
	print("at yard actions ", c.bridge.actions_at(c.to_cell(c.player.position)))
	c.show_case_here()
	for i in 5: await process_frame
	_save("op-4-yard")
	c._case_act("collar")
	for i in 30: await process_frame
	var fight = null
	for n in main.get_children():
		if n is CanvasLayer:
			for d in n.get_children():
				if d.has_method("_pick_target"): fight = d
	print("fight ", fight != null)
	fight.finished.emit("won")
	for i in 10: await process_frame
	_save("op-5-after")
	print("stage ", game.state["bridge"].get("stage"), " status ", game.state["bridge"]["status"])
	game.reset()
	quit()

func _save(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(n + ".png"))
