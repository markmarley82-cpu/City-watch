extends SceneTree
## The new case flow on the street: witness figure, talk, search, notebook card, proof and stamp.
func _save(n: String) -> void:
	for i in 5: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("show-" + n + ".png"))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var kase = game.case_by_id("CW-NC-43")
	game.accept(kase)
	var D = load("res://scripts/districts.gd")
	var quay = game.cases_data["places"]["quay"]["at"]
	var cell := Vector2i(quay[0], quay[1])
	main.city_area = D.best_for(D.spot_anywhere(cell, 6), "")
	main._open_city("cell:%d,%d" % [D.spot_anywhere(cell, 6).x, D.spot_anywhere(cell, 6).y])
	for i in 60: await process_frame
	var c = main.city
	c.since_incident = -1e9
	print("at quay: place here '", c._case_place_here(), "' witnesses ", c.witness_figs.keys())
	await _save("1-arrive")
	c.case_interact("quay")
	for i in 30: await process_frame
	print("talking ", c.talking(), " line: ", c.talk_text.text.left(60))
	await _save("2-talk")
	c.skip_talk()
	for i in 6: await process_frame
	await _save("3-search")
	# Look at the two things that matter.
	var buttons: Array = c.panel_box.get_children().filter(func(x): return x is Button)
	print("search buttons: ", buttons.map(func(b): return b.text))
	buttons[0].pressed.emit()
	for i in 6: await process_frame
	await _save("4-search-one")
	buttons = c.panel_box.get_children().filter(func(x): return x is Button)
	buttons[1].pressed.emit()
	for i in 6: await process_frame
	c.skip_talk()
	for i in 40: await process_frame
	print("clues now ", game.active()["clues"])
	await _save("5-card")
	for i in 400: await process_frame
	# Jump to the end: learn everything, then report.
	for s in kase["scenes"]:
		if not s.has("choice") and not game.active()["done"].has(s["id"]): game.play_scene(kase, s)
	for s in kase["scenes"]:
		if s.has("choice"): game.choose(kase, s, s["choice"]["options"][1])
	c._show_file("")
	await _save("6-file")
	var full = kase["file"]["findings"][2]
	c._pick_proof(full, ["tags"])
	await _save("7-proof")
	c._judge_proof(full, ["tags", "held"])
	for i in 20: await process_frame
	await _save("8-reply")
	c.skip_talk()
	for i in 25: await process_frame
	await _save("9-stamp")
	print("filed: ", game.state["completed"].keys())
	game.reset()
	quit()
