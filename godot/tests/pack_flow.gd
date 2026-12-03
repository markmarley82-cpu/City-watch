extends SceneTree
## Run against an exported pack: the menus by pressing the real buttons, saving and
## continuing, every street incident, and night.
var main
var game
func _shot(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/home/claude/qa/sweep/flow-" + name + ".png")

func _buttons(n: Node, out: Array) -> void:
	if n is BaseButton and n.is_visible_in_tree() and not n.disabled: out.append(n)
	for c in n.get_children(): _buttons(c, out)

func _press(text: String) -> bool:
	var all: Array = []
	_buttons(root, all)
	for b in all:
		if b is Button and str(b.text).contains(text):
			b.pressed.emit()
			for i in 8: await process_frame
			return true
	print("  NO BUTTON '", text, "'. Have: ", all.filter(func(b): return b is Button).map(func(b): return b.text))
	return false

func _fight():
	for x in main.get_children():
		if x is CanvasLayer:
			for d in x.get_children():
				if d.has_method("_pick_target"): return d
	return null

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	for n in [1, 2, 3]:
		if FileAccess.file_exists(game.slot_path(n)): DirAccess.remove_absolute(ProjectSettings.globalize_path(game.slot_path(n)))
	game.use_slot(1, true)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	await _shot("01-title")
	await _press("New game")
	main.duty.name_edit.text = "Lindsay"
	await _press("Take the oath")
	await _shot("02-oath")
	await _press("Sign the oath")
	for i in 30: await process_frame
	await _shot("03-alarm")
	if main.city != null: main.city.skip_talk()
	print("in city: ", main.city != null, " task: ", main.city.task_label.text if main.city != null else "")
	var c = main.city
	c.walk_to(c.to_world(Vector2i(128, 140)))
	for i in 600:
		await process_frame
		if c.route.is_empty(): break
	var stood: Vector2i = c.to_cell(c.player.position)
	await _press("Menu")
	await _shot("04-title-continue")
	await _press("Continue")
	for i in 20: await process_frame
	print("continue: city ", main.city != null, " same square ", main.city != null and main.city.to_cell(main.city.player.position) == stood, " bridge still on ", game.state["bridge"]["status"])
	await _press("Menu")
	await _press("New game")
	await _shot("05-slots")
	await _press("Slot 2")
	print("slot now ", game.slot, " recruit ", game.has_recruit(), " signup showing ", main.duty != null)
	main.duty.name_edit.text = "Second"
	await _press("Take the oath")
	await _press("Sign the oath")
	for i in 30: await process_frame
	if main.city != null: main.city.skip_talk()
	await _press("Menu")
	await _shot("06-title-second")
	await _press("Load game")
	await _shot("07-load")
	await _press("Slot 1")
	print("back on slot ", game.slot, " name ", game.state["recruit"]["name"])
	await _press("Settings")
	await _shot("08-settings")
	await _press("Controls")
	await _shot("09-controls")
	await _press("Back")
	await _press("Back")
	await _press("Extras")
	await _shot("10-extras")
	await _press("Back")
	await _press("Read the morning papers")
	await _shot("11-papers")
	await _press("Inquirer")
	await _shot("12-inquirer")
	await _press("Close")
	# Incidents on the street
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "organiser-proved", "confront": "arrested"}
	var Inc = load("res://scripts/incidents.gd")
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 20: await process_frame
	for type in Inc.ORDER:
		for o in Inc.TYPES[type]["options"]:
			c = main.city
			c.since_incident = -1e9
			if c.incidents == null: c.incidents = Inc.new(game)
			game.state["incidents"] = {"done": 3, "merit": 0, "active": {"type": type, "stage": "open"}, "log": [], "walks": 7}
			c.show_incident()
			for i in 6: await process_frame
			if o == Inc.TYPES[type]["options"][0]: await _shot("inc-" + type)
			c._incident_choose(o[0])
			for i in 30: await process_frame
			var f = _fight()
			if f != null:
				f.finished.emit("won")
				for i in 20: await process_frame
			c = main.city
			var texts: Array = []
			for l in c.panel_box.get_children():
				if l is Label: texts.append(l.text)
			var ok: bool = c.panel.visible and texts.size() >= 2 and game.state["incidents"]["active"] == null
			print("incident ", type, "/", o[0], " ", "ok" if ok else "PROBLEM", " figs ", c.incident_figs.size(), "" if ok else "  " + str(texts))
			if o == Inc.TYPES[type]["options"][0]: await _shot("incres-" + type)
			c.panel.visible = false
			for n in c.incident_figs: if is_instance_valid(n): n.queue_free()
			c.incident_figs.clear()
	# Night
	main.city.queue_free()
	main.city = null
	game.state["clock"] = 23.0 * 60
	main._open_city("watch")
	for i in 30: await process_frame
	print("night ", main.city.night_amount(), " people ", main.city.people.size())
	await _shot("13-night")
	for n in [1, 2]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.slot_path(n)))
	quit()
