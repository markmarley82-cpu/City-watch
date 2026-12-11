extends SceneTree
## Brass Bridge: inspect the notice and it opens beside a genuine Watch notice. A wrong pick gives nothing away;
## any one of the three differences (officer, time, stamp) marks them all. Kept in the notebook's Evidence page.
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
	game.state["bridge"] = {"status": "active", "evidence": ["lookout"], "choice": null, "reopened": false, "confront": null, "lookout": "caught"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var B = load("res://scripts/bridge_case.gd")
	main._open_city("cell:%d,%d" % [B.STOPS["bridge"].x, B.STOPS["bridge"].y])
	for i in 40: await process_frame
	var c = main.city
	c.skip_talk()
	c._case_act("notice")
	for i in 10: await process_frame
	c.skip_talk()
	for i in 10: await process_frame
	_check(c.compare_box != null and is_instance_valid(c.compare_box), "after the notice line, the two notices open side by side")
	_check(c._busy(), "the street waits while you compare")
	var cmp = c.compare_box
	if cmp != null:
		cmp.pick("bridge")
		_check(not cmp.found, "a wrong pick gives nothing away")
		cmp.pick("stamp")
		_check(cmp.found, "the upside-down stamp is the forgery")
		if OS.get_environment("SHOTS_DIR") != "":
			for i in 30: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/notice-compare.png")
		_check(game.state.get("findings", {}).has("notice-bridge"), "noted in the book")
		cmp.close()
		for i in 5: await process_frame
	_check(c.compare_box == null and not c._busy(), "closed, and you can walk again")
	c.show_notebook("Evidence")
	for i in 10: await process_frame
	var btn = c.book.find_child("compare-notice-bridge", true, false)
	_check(btn != null, "the notebook keeps it under Evidence")
	print("FAILS ", fails)
	quit(1 if fails else 0)
