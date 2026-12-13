extends SceneTree
## Mark's play test, 13 Dec: on a case, a whistle asks (answer it, or walk on) and your red dashes stay on
## your case until you answer. Far fewer whistles on a case. On patrol, the dashes go to the whistle as before.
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
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	c.skip_talk()
	c.incidents = load("res://scripts/incidents.gd").new(game)
	game.state["incidents"] = {"done": 4, "merit": 0, "active": null, "log": [], "walks": 9}
	print("-- on a case")
	game.accept(game.case_by_id("CW-ST-01"))
	c.refresh_case() if c.has_method("refresh_case") else null
	for i in 10: await process_frame
	game.state["incidents"]["active"] = {"type": "hawker", "stage": "open"}
	c.show_incident()
	for i in 4: await process_frame
	c.trail_timer = 0.0
	for i in 3: await process_frame
	var spot: Vector2 = c.to_world(c.incident_spot)
	var ends_at_whistle: bool = not c.trail_pts.is_empty() and c.trail_pts[c.trail_pts.size() - 1].distance_to(spot) < 60.0
	_check(c.whistle_box != null and not c.incident_answered, "a whistle asks: answer it, or walk on")
	_check(not ends_at_whistle, "the red dashes stay on your case")
	c._whistle_pick("answer")
	c.trail_timer = 0.0
	for i in 3: await process_frame
	ends_at_whistle = not c.trail_pts.is_empty() and c.trail_pts[c.trail_pts.size() - 1].distance_to(spot) < 60.0
	_check(c.whistle_box == null and ends_at_whistle, "answer it: now the dashes lead to the trouble")
	c._incident_lapse()
	game.state["incidents"]["active"] = {"type": "hawker", "stage": "open"}
	c.show_incident()
	for i in 3: await process_frame
	c._whistle_pick("walk")
	_check(c.incident_stage == "" and game.state["incidents"]["active"] == null and c.whistle_box == null, "walk on: it sorts itself out, nothing to clear up")
	print("-- on patrol")
	game.state["active"] = null
	game.state["incidents"]["active"] = {"type": "hawker", "stage": "open"}
	c.show_incident()
	for i in 3: await process_frame
	_check(c.incident_answered, "no case on: the dashes go straight to the whistle")
	c._incident_lapse()
	print("-- the Market Hall at night, on a case that needs it")
	game.state["clock"] = 23.0 * 60.0
	var hall := {"id": "market", "name": "Market Hall"}
	_check(c._shut_for_night(hall), "no case: shut for the night")
	game.accept(game.case_by_id("CW-NC-08"))
	_check(not c._shut_for_night(hall), "A Receipt for a Raincoat sends you inside: they open up for the Watch")
	_check(c._shut_for_night({"id": "landmark:broad-way-outfitter", "name": "Outfitter"}), "other shops stay shut")
	print("FAILS ", fails)
	quit(1 if fails else 0)
