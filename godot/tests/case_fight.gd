extends SceneTree
## The fight that ends "Lights on the River" is with the rig's owner, by name and in his own body;
## and a fight started from the duty desk (no street loaded) still opens.
func _fight(main):
	for n in main.get_children():
		if n is CanvasLayer:
			for d in n.get_children():
				if d.has_method("_pick_target"): return d
	return null

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var fails := 0
	# From the duty desk, with no street behind it.
	main._open_duty()
	for i in 5: await process_frame
	main.duty.fight_requested.emit("thief")
	for i in 20: await process_frame
	var f = _fight(main)
	print("desk fight opens: ", f != null)
	if f == null: fails += 1
	else:
		f.finished.emit("won")
		for i in 10: await process_frame
	# On the street, at the end of the case.
	main.city_area = "centre"
	main._open_city("cell:115,245")
	for i in 30: await process_frame
	var c = main.city
	var extras: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	var fin: Dictionary = extras["CW-SC-04"]["_case"]["finale"]
	game.accept(game.case_by_id("CW-SC-04"))
	c.case_fight = {"f": fin, "fig": c._figure("res://assets/people/rig-owner.webp", Vector2i(320, 448), Vector2(160, 428), 340.0, 56.0)}
	c.fight_requested.emit("thief")
	for i in 20: await process_frame
	f = _fight(main)
	var foe_name := ""
	var sheet := ""
	if f != null:
		for a in f.logic.actors:
			if a["team"] == "foe": foe_name = a["name"]
		sheet = str(f.logic.scene["foes"][0]["sheet"])
	print("street fight: foe '", foe_name, "' sheet ", sheet.get_file())
	if foe_name != "The rig’s owner" or not sheet.contains("rig-owner"): fails += 1
	print("FAILS ", fails)
	game.reset()
	quit()
