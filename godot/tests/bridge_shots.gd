extends SceneTree
## Screenshots of the opening and the Bridge case on screen (needs a display; set SHOTS_DIR).

var main

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	var duty = main.duty
	for i in 5: await process_frame
	duty.name_edit.text = "Lindsay"
	await _save("b1-signup")
	duty._sign()
	await _save("b2-badge")
	duty.show_bridge()
	await _save("b3-alarm")
	for id in ["alarm", "carter"]:
		duty._bridge_act(id)
	await _save("b4-carter")
	duty._bridge_act("chase")
	duty._bridge_act("collar")
	for i in 30: await process_frame
	await _save("b5-lookout-fight")
	var fight = _fight()
	fight.logic.result = "won"
	fight._show_result()
	for i in 10: await process_frame
	fight.finished.emit("won")
	for i in 10: await process_frame
	await _save("b6-after-lookout")
	for id in ["paid", "notice", "tally", "observe", "collector", "order", "reopen", "confront"]:
		duty._bridge_act(id)
	await _save("b7-confront")
	duty._bridge_act("arrest")
	for i in 30: await process_frame
	fight = _fight()
	fight._on_attack()
	for i in 5: await process_frame
	await _save("b8-hobb-target")
	print("FIGHT ", fight != null, " submenu=", fight.submenu)
	game.reset()
	quit()

func _fight():
	for c in main.get_children():
		if c is CanvasLayer and c.visible:
			for d in c.get_children():
				if d.has_method("_pick_target"):
					return d
	return null

func _save(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
