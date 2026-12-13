extends SceneTree
## Bug sweep, 13 Dec: whoever you are to see next stands at the spot; the Short Street carter has his own figure.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1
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
	game.accept(game.case_by_id("CW-ST-03"))
	var D = load("res://scripts/districts.gd")
	var at = game.cases_data["places"]["short-street"]["at"]
	var spot = D.spot_anywhere(Vector2i(at[0], at[1]), 6)
	main.city_area = D.best_for(spot, "")
	main._open_city("cell:%d,%d" % [spot.x, spot.y])
	for i in 60: await process_frame
	var c = main.city
	c.since_incident = -1e9
	for i in 60: await process_frame
	var f = c.witness_figs.get("short-street")
	_check(f != null and is_instance_valid(f) and str(f.get_meta("who", "")) == "A carter", "the carter waits on Short Street")
	var a: Dictionary = game.active()
	a["done"].append("carter")
	a["clues"].append_array(["toll", "collectors"])
	a["done"].append("watch")
	for i in 90: await process_frame
	f = c.witness_figs.get("short-street")
	_check(f != null and is_instance_valid(f) and str(f.get_meta("who", "")) == "Mr Ledgsay", "then Mr Ledgsay (James, from his shop) stands there instead")
	print("FAILS ", fails)
	quit()
