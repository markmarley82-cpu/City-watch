extends SceneTree
## Run against an exported pack: desk screens, papers, every fight, promotion, a city case on the streets.
var main
var game
func _shot(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/tmp/shots/misc-" + name + ".png")

func _fight():
	for x in main.get_children():
		if x is CanvasLayer:
			for d in x.get_children():
				if d.has_method("_pick_target"): return d
	return null

func _clear_layers() -> void:
	for x in main.get_children():
		if x is CanvasLayer: x.queue_free()
	for i in 4: await process_frame

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay", "look": "human-female"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "filedAt": 1, "evidence": [], "confront": "arrested", "outcome": "organiser-proved"}
	game.state["clock"] = 600.0
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	# Desk screens
	main._open_duty()
	var d = main.duty
	for pair in [["home", d.show_home], ["board", d.show_board], ["notebook", d.show_notebook], ["partners", d.show_partners], ["beat", d.show_beat]]:
		(pair[1] as Callable).call()
		await _shot("desk-" + pair[0])
	d._walk()
	await _shot("desk-walk")
	game.state["merit"] = 110
	# Asking whether a promotion is due sends you upstairs to Vimes, which closes this desk (13 Dec: calling the
	# closed desk afterwards crashed Godot). Look at the numbers instead, and reopen the desk if it has gone.
	print("promotion due ", int(game.state.get("rank_seen", 0)) < game.rank_level(), " rank ", game.rank_name())
	if not is_instance_valid(d):
		main._open_duty()
		d = main.duty
	d.show_promotion()
	await _shot("desk-promotion")
	var c0 = game.all_cases()[0]
	if not is_instance_valid(d):
		main._open_duty()
		d = main.duty
	d.show_briefing(c0)
	await _shot("desk-briefing")
	await _clear_layers()
	# Papers
	main._open_papers()
	await _shot("papers-times")
	await _clear_layers()
	# Fights: every kind, every look, every partner
	var looks := ["human", "human-female", "human-dark", "dwarf", "troll"]
	var partners := ["nobby", "carrot", "angua", "detritus", "cheery"]
	var kinds := ["lookout", "hobb", "thief", "brawl"]
	for i in 5:
		game.state["recruit"]["look"] = looks[i]
		game.state["partner"] = partners[i]
		var kind: String = kinds[i % 4]
		main._open_city("watch")
		for k in 10: await process_frame
		main.city.fight_requested.emit(kind)
		for k in 50: await process_frame
		var f = _fight()
		print("fight ", kind, " look ", looks[i], " partner ", partners[i], " open=", f != null)
		await _shot("fight-%s-%s-%s" % [kind, looks[i], partners[i]])
		if f != null:
			# Play it through with the first move each turn.
			for turn in 60:
				if not is_instance_valid(f) or f.logic.result != "": break
				var ev := InputEventKey.new()
				ev.pressed = true
				ev.keycode = KEY_1
				ev.physical_keycode = KEY_1
				Input.parse_input_event(ev)
				for k in 25: await process_frame
			await _shot("fightend-%s" % kind)
		await _clear_layers()
		if main.city != null:
			main.city.queue_free()
			main.city = null
		# The same recruit in the street and in a shop
		main.city_area = "watch-square"
		main._open_city("watch")
		for k in 15: await process_frame
		main.city.camera.zoom = Vector2(3, 3)
		await _shot("street-%s-%s" % [looks[i], partners[i]])
		main._on_city_door("new-smithy", "Smithy")
		for k in 15: await process_frame
		print("  room ", main.room != null)
		await _shot("room-%s" % looks[i])
		if main.room != null: main.room.exited.emit()
		for k in 10: await process_frame
		if main.city != null:
			main.city.queue_free()
			main.city = null
	game.reset()
	quit()
