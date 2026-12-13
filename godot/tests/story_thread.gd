extends SceneTree
## The story woven through the patrol cases: cases open by rank, the "better than the job deserves" paper in the
## forgeries, and the city remembering filed cases near where they happened.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _ids(game) -> Array:
	return game.available_cases().map(func(c): return str(c["id"]))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var counts := {}
	for c in game.all_cases():
		counts[int(c.get("rank", 0))] = counts.get(int(c.get("rank", 0)), 0) + 1
	_check(counts.get(0, 0) >= 7 and counts.get(1, 0) >= 7 and counts.get(2, 0) >= 5 and counts.get(3, 0) >= 4, "the cases spread across four ranks: %s" % str(counts))
	var a: Array = _ids(game)
	_check(a[0] == "CW-ST-01" and a.has("CW-SC-01") and not a.has("CW-NC-12") and not a.has("CW-MY-01"), "a recruit sees the street jobs, not the long cases")
	game.state["merit"] = 45
	a = _ids(game)
	_check(a.has("CW-NC-12") and a.has("CW-SC-03") and not a.has("CW-NC-05"), "Lance-Constable: The Fine on the Nail and The Forged Permit open")
	game.state["merit"] = 170
	game.state["completed"]["CW-SC-03"] = {"title": "x"}
	a = _ids(game)
	_check(a.has("CW-MY-01") and a.has("CW-ST-02") and a.has("CW-IN-08"), "Corporal: everything, and The Back Room after The Forged Permit")
	var nail = game.case_by_id("CW-NC-12")
	var lamp = game.case_by_id("CW-SC-14")
	var said: String = nail["scenes"][0]["text"] + lamp["scenes"][1]["text"]
	_check(said.count("better than the job deserves") == 2, "the fine and the lamp chit are on paper better than the job deserves")
	_check(load("res://scripts/bridge_case.gd").LEADS["notice"].contains("better than the job deserves"), "and so is the Brass Bridge notice")
	# The city remembers.
	game.state["completed"]["CW-ST-01"] = {"title": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var at = game.cases_data["places"]["market"]["at"]
	main.city_area = "watch-square"
	main._open_city("cell:%d,%d" % [int(at[0]), int(at[1])])
	for i in 30: await process_frame
	var heard: Array = main.city._remembered()
	print("  at ", main.city.to_cell(main.city.player.position), " want ", at)
	_check(heard.has("Got my purse back, officer. Receipt and all."), "by the Market, someone remembers the purse")
	var bp = game.cases_data["places"]["lantern"]["at"]
	main.city.player.position = main.city.to_world(Vector2i(int(bp[0]), int(bp[1])))
	_check(not main.city._remembered().has("Got my purse back, officer. Receipt and all."), "far from the Market, nobody mentions it")
	print("FAILS ", fails)
	quit(1 if fails else 0)
