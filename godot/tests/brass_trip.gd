extends SceneTree
## The Brass Bridge trip after Mark's play test of 10 December: the lad is there before the chase and after
## the fight, the notice is on the bridge, a choice is one small box, Colon is under his arrow, the clerk is
## off the outpost door, and the report reads as a win.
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
	game.state["bridge"] = {"status": "prologue", "stage": "robbery", "evidence": [], "choice": null, "lookout": null, "reopened": false, "confront": null}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var B = load("res://scripts/bridge_case.gd")
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 40: await process_frame
	var c = main.city
	_check(c.runner != null and c.runner_route.is_empty(), "before the chase the lad is standing by the rail")
	c._case_act("carter")
	for i in 40: await process_frame
	c.skip_talk()
	_check(c.runner != null, "while the carter speaks the lad is still there")
	c._case_act("chase")
	for i in 20: await physics_frame
	_check(c.runner != null and not c.runner_route.is_empty(), "he runs when you go after him (the same lad, not a new one)")
	var lad = c.runner
	c.runner_route = c.runner_route.slice(0, 1)
	for i in 30: await physics_frame
	_check(c.runner == lad, "it was the lad you saw, not a second one")
	game.state["bridge"]["stage"] = "collar"
	c.after_fight("lookout", "won")
	for i in 30: await process_frame
	c.skip_talk()
	for i in 30: await process_frame
	_check(c.runner != null and is_instance_valid(c.runner), "after the fight he is still there to be questioned")
	_check(c.bridge.page()["text"].find("no way out") < 0 and c.bridge.page()["text"].find("yard with") < 0, "no claim of a dead-end yard")
	c._case_act("paid")
	for i in 30: await process_frame
	c.skip_talk()
	_check(c.runner == null, "questioned, he goes on his way")
	for i in 40: await process_frame
	_check(c.case_figs.has("prop-notice") and is_instance_valid(c.case_figs["prop-notice"]), "the notice is pinned up on the bridge")
	var t: String = c.bridge.act("notice")["text"]
	c.skip_talk()
	_check(t.find("upside") < 0 and t.find("no officer") < 0, "the notice does not spell out its own faults")
	# The decision: one box, numbered, nothing floating in the street.
	c.player.position = c.to_world(B.STOPS["bridge"])
	for i in 10: await process_frame
	c.show_case_here()
	for i in 10: await process_frame
	var box = c.spot_choice.get("box")
	var btns: Array = box.find_children("*", "Button", true, false) if box != null else []
	_check(box != null and btns.size() >= 2, "a real choice is one small box with %d numbered lines" % btns.size())
	_check(c.task_label.text.contains("Decide"), "the top line does not pick one for you: " + c.task_label.text)
	var pick: Button = null
	for b in btns:
		if str(b.text).contains("Take the notice down"): pick = b
	if pick != null: pick.pressed.emit()
	for i in 20: await process_frame
	c.skip_talk()
	_check(game.state["bridge"].get("reopened", false), "clicking a line in the box does it")
	for i in 40: await process_frame
	_check(not c.case_figs.has("prop-notice"), "the notice comes down")
	var acts: Array = c.bridge.page()["actions"]
	var labels: Array = acts.map(func(a): return str(a[1]))
	_check(labels.has("Report to Colon: the bridge is open") and not labels.any(func(l): return l.contains("NOT proved") or l.contains("Give up")), "the way on reads as a win: " + ", ".join(labels))
	c.bridge.act("tally")        # the clerk's lead done: all that is left is the report
	# Colon is right under his arrow in Watch Square.
	main.city.queue_free(); main.city = null
	for i in 3: await process_frame
	main._open_city("cell:%d,%d" % [B.STOPS["watch"].x, B.STOPS["watch"].y])
	for i in 60: await process_frame
	c = main.city
	var col = c.witness_figs.get("__giver")
	print("     colon fig ", col != null and is_instance_valid(col), " at ", c.to_cell(col.position) if col != null else null, " marker at ", c.to_cell(c.marker.position), " visible ", c.marker.visible, " task '", c.task_label.text, "'")
	_check(col != null and is_instance_valid(col) and (col as Node2D).position.distance_to(c.marker.position) < 40.0, "Colon is standing under his gold arrow")
	var r: Dictionary = c.bridge.act("file-relief")
	_check(str(r["text"]).contains("bridge is open") or str(r["text"]).contains("Bridge is open"), "Colon calls it a result: " + str(r["text"]).left(80))
	# The clerk is not on the outpost door.
	_check(B.STOPS["clerk"].distance_to(Vector2i(125, 164)) >= 3.5, "the dispatch clerk is off the Watch Outpost's door")
	print("FAILS ", fails)
	game.reset()
	quit(fails)
