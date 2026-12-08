extends SceneTree
## A decision in an older case, taken indoors: the room shows the choices and taking one moves the case on.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var kase: Dictionary = {}
	for c in game.all_cases():
		if c["id"] == "CW-NC-08": kase = c
	game.state["active"] = {"id": "CW-NC-08", "clues": ["seam", "receipt"], "choices": {}, "notes": [], "minutes": 60, "done": ["examine-coat", "read-receipt"]}
	var fails := 0
	var data: Dictionary = main._room_for("market").duplicate(true)
	data["door"] = "market"
	var room = load("res://scripts/room.gd").new()
	root.add_child(room)
	room.build(data)
	for i in 30: await process_frame
	print("case marks in the Market Hall: ", room.case_spots.keys())
	var lead = null
	for k in room.case_spots:
		if room.case_spots[k]["scene"].has("choice"): lead = room.case_spots[k]
	if lead == null:
		print("FAIL the decision is not on offer in the room"); quit(1); return
	room._case_scene(lead)
	for i in 5: await process_frame
	var buttons: Array = room.shop_box.get_children().filter(func(b): return b is Button)
	print("choices shown: ", buttons.map(func(b): return b.text.left(40)))
	if buttons.size() < 2: fails += 1; print("FAIL no choices")
	else:
		buttons[buttons.size() - 1].pressed.emit()
		for i in 5: await process_frame
		print("chosen: ", game.state["active"]["choices"])
		if not game.state["active"]["choices"].has("decide-coat"): fails += 1; print("FAIL the choice was not taken")
	if OS.get_environment("SHOTS_DIR") != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/indoor-choice.png")
	print("FAILS ", fails)
	game.reset()
	quit(fails)
