extends SceneTree
## ChatGPT's bug reports of 12 Dec: #397 promotions out of order, #398 a thin permit report, #399 practice
## fights spending real kit, #400 My Notes lost on quit.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame

	print("-- #400 My Notes")
	game.state["notes"] = "Old note."
	game.save_game()
	var holder := Control.new()
	root.add_child(holder)
	var nb = load("res://scripts/notebook.gd").open(holder, game, null, "My Notes")
	for i in 3: await process_frame
	nb.notes.text = "Old note. The long coat again."
	nb.notes.text_changed.emit()
	_check(str(game.state["notes"]).ends_with("again."), "typing goes into the save at once")
	nb.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	game.load_game()
	_check(str(game.state.get("notes", "")) == "Old note. The long coat again.", "quit with My Notes open: the edit survives a reload")
	nb.queue_free()
	holder.queue_free()
	for i in 3: await process_frame

	print("-- #399 practice fight")
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["kit"] = {"pie": 1}
	game.save_game()
	main._open_battle()
	for i in 5: await process_frame
	var fight = null
	for n in main.find_children("*", "", true, false):
		if n.get_script() != null and str(n.get_script().resource_path).ends_with("battle.gd"): fight = n
	_check(fight != null and fight.practice and fight.logic.wares.has("pie"), "practice fight with your pie in your pocket")
	if fight != null:
		fight._on_item("pie")
		game.load_game()
		_check(int(game.state.get("kit", {}).get("pie", 0)) == 1, "after practice, the campaign still has its pie")
		fight.get_parent().queue_free()
	var real = load("res://scripts/battle.gd").new()
	real.logic = load("res://scripts/battle_logic.gd").bridge_lookout() if ResourceLoader.exists("res://scripts/battle_logic.gd") else fight.logic
	load("res://scripts/wares.gd").apply_to_fight(game, real.logic)
	root.add_child(real)
	for i in 3: await process_frame
	real._on_item("pie")
	game.load_game()
	_check(int(game.state.get("kit", {}).get("pie", 0)) == 1, "#402: quit half way through a real fight: the pie is still in the save")
	real.spent_any = false
	real._on_item("pie")
	real.finished.emit("won")
	game.load_game()
	_check(int(game.state.get("kit", {}).get("pie", 0)) == 0, "finish the fight: it is spent")
	real.queue_free()
	for i in 3: await process_frame
	main._show_title()
	for i in 5: await process_frame

	print("-- #398 thin permit report")
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 170
	game.state["rank_seen"] = 1
	game.state["clock"] = 700.0
	var permit = game.case_by_id("CW-SC-03")
	game.accept(permit)
	for g in ["seal", "clerk", "number"]: game.active()["clues"].append(g)
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	c._auto_file()
	for i in 3: await process_frame
	_check(game.active() != null and str(game.active()["id"]) == "CW-SC-03", "seal, clerk and 18/81 only: Colon won't take it yet, the case stays open")
	var names: Array = permit["file"]["findings"].map(func(f): return f["id"])
	_check(names == ["paper", "overreach"] and str(permit["file"].get("not_yet", "")).contains("Mister Vimes wants the lot"), "only the whole report files; Colon says what's missing")
	c.skip_talk()
	for g in ["key", "pad"]: game.active()["clues"].append(g)
	c._auto_file()
	for i in 10: await process_frame
	_check(game.state["completed"].get("CW-SC-03", {}).get("finding", "") == "paper", "with the licence and the pad: filed in full")

	print("-- #397 promotion before the story is ready")
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 170
	game.state["rank_seen"] = 1
	game.state["clock"] = 700.0
	var st2 = game.case_by_id("CW-ST-02")
	_check(not game.available_cases().has(st2), "The Back Room is not on the board before the permit is filed")
	if main.city != null: main.city.skip_talk()
	main._on_city_door("watch", "Watch House")
	for i in 20: await process_frame
	var r = main.room
	_check(r != null and str(r.data["id"]) == "lm-vimes-office", "up to Vimes for Constable")
	if r != null:
		var talk = null
		for h in r.hotspots:
			if h.get("kind") == "talk": talk = h
		r._use(talk)
		var said := ""
		for n in 5:
			for i in 2: await process_frame
			said += str(r.dialogue_text.text) + " "
			if r.dialogue_text.text.contains("Promoted"): break
			r._close_dialogue()
		_check(said.contains("Promoted: Constable") and not said.contains("Find the press") and not said.contains("Your case"), "promoted, kit and all, but no story case started")
		_check(game.active() == null and int(game.state["rank_seen"]) == 2, "no case active; rank seen")
	game.state["completed"]["CW-SC-03"] = {"title": "x", "finding": "paper", "outcome": "full"}
	_check(game.available_cases().has(st2), "file the permit, and The Back Room comes up on the board")
	print("-- #401 a save that can't be written")
	var keep: String = game.save_path
	game.save_path = "user://blocked-save"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://blocked-save"))
	var told := [false]
	game.save_failed.connect(func(): told[0] = true)
	_check(not game.save_game() and told[0], "the game says it couldn't save, instead of pretending")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://blocked-save.tmp"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://blocked-save"))
	game.save_path = keep
	_check(game.save_game(), "and an ordinary save still works")
	print("FAILS ", fails)
	quit(1 if fails else 0)
