extends SceneTree
## Edge cases for the 9 December work: leaving or reloading in the middle of the chase, and the
## permit comparison opened from the duty desk's notebook.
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
	game.state["bridge"] = {"status": "prologue", "stage": "chase", "evidence": [], "choice": null, "lookout": ""}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var B = load("res://scripts/bridge_case.gd")
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 15: await process_frame
	var c = main.city
	c._case_act("chase")
	var door_seen := false
	for i in 60 * 6:
		if i % 12 == 0: c.route = c.pathfind(c.to_cell(c.player.position), c.to_cell(c.runner.position))
		await physics_frame
		if c.near_door != null or (c.enter_button.visible and c.enter_button.text.contains("Enter")): door_seen = true
		if c.runner_route.is_empty(): break
	_check(not door_seen, "no door prompt while you are after the lad")
	print("A. mid-chase: stage ", game.state["bridge"]["stage"], ", runner ", c.runner != null, ", saved ", JSON.stringify(game.state["bridge"]).left(90))
	# Reopen the streets, as after going indoors and out, or quitting and loading.
	game.save_game()
	main.city.queue_free(); main.city = null
	for i in 3: await process_frame
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 20: await process_frame
	c = main.city
	var at_yard: Array = c.bridge.actions_at(B.STOPS["alley"], 4.2).filter(func(a): return a[0] == "collar")
	var lad := false
	for k in c.case_figs:
		if is_instance_valid(c.case_figs[k]) and str(k).contains("lookout"): lad = true
	for i in 40: await process_frame
	c = main.city
	at_yard = c.bridge.actions_at(B.STOPS["alley"], 4.2).filter(func(a): return a[0] == "collar")
	_check(c.runner != null and c.to_cell(c.runner.position).distance_to(B.STOPS["alley"]) < 2.0 and not at_yard.is_empty(), "reopened mid-chase: the lad is standing in the yard and can be collared there")
	_check(c.to_cell(c.marker.position).distance_to(c.to_cell(c.runner.position)) < 2.5 if c.runner != null else false, "the mark is on him")
	print("B. after reopening: runner ", c.runner != null, "; any lookout figure ", lad, "; collar offered in the yard ", not at_yard.is_empty(), "; marker at ", c.to_cell(c.marker.position), " (yard is ", B.STOPS["alley"], "); task '", c.task_label.text, "'")
	# Head him off, then reopen.
	game.state["bridge"]["stage"] = "chase"
	c.player.position = c.to_world(B.STOPS["bridge"])
	c._case_act("chase")
	for i in 90: await physics_frame
	c.runner_route = c.runner_route.slice(0, 1)
	for i in 30: await physics_frame
	var stop = c.bridge.lookout_at
	print("C. stopped early at ", stop, " (yard ", B.STOPS["alley"], ")")
	game.save_game()
	main.city.queue_free(); main.city = null
	for i in 3: await process_frame
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 20: await process_frame
	c = main.city
	var at_stop: Array = c.bridge.actions_at(stop, 4.2).filter(func(a): return a[0] == "collar") if stop != null else []
	at_yard = c.bridge.actions_at(B.STOPS["alley"], 4.2).filter(func(a): return a[0] == "collar")
	for i in 40: await process_frame
	c = main.city
	at_stop = c.bridge.actions_at(stop, 4.2).filter(func(a): return a[0] == "collar") if stop != null else []
	_check(stop != null and c.runner != null and c.to_cell(c.runner.position).distance_to(stop) < 2.0 and not at_stop.is_empty(), "headed off, then reopened: he is where you stopped him and can be collared there")
	print("D. after reopening: collar where he stopped ", not at_stop.is_empty(), "; collar in the yard ", not at_yard.is_empty(), "; runner ", c.runner != null)
	# The duty desk's notebook, and the comparison from its Evidence page.
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 170
	game.state["findings"] = {"permit-147": {"case": "CW-SC-03"}}
	var duty = load("res://scripts/duty.gd").new() if ResourceLoader.exists("res://scripts/duty.gd") else null
	var ok_duty := "not tried"
	if duty != null:
		root.add_child(duty)
		for i in 10: await process_frame
		if duty.has_method("show_notebook"):
			duty.show_notebook()
			for i in 8: await process_frame
			var bk = duty.book
			bk.show_tab("Evidence")
			for i in 4: await process_frame
			var entry: Button = bk.find_child("compare-permit-147", true, false)
			if entry != null:
				entry.pressed.emit()
				for i in 6: await process_frame
				var top: Node = bk.get_parent().get_child(bk.get_parent().get_child_count() - 1)
				ok_duty = "opened %s, wear %s" % [top.get_script().resource_path.get_file(), top.find_child("wear", true, false) != null]
			else:
				ok_duty = "no entry on the Evidence page"
	print("E. duty desk notebook -> comparison: ", ok_duty)
	_check(ok_duty.begins_with("opened compare.gd"), "the duty desk's notebook opens the comparison")
	print("FAILS ", fails)
	game.reset()
	quit(fails)
