extends SceneTree
## Incidents happen up the street, not in a panel: walk over, do something, or walk on.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _walk(c, to: Vector2, frames := 1500) -> void:
	c.walk_to(to)
	for i in frames:
		await process_frame
		if c.route.is_empty(): break
	for i in 8: await process_frame
	print("   walked: stage ", c.incident_stage, " gap ", snappedf(c.to_world(c.incident_spot).distance_to(c.player.position), 1), " talking ", c.talking(), " figs ", c.incident_figs.size(), " job ", c.job.get("kind", "-"), " active ", root.get_node("Game").state["incidents"]["active"])

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["active"] = {"id": "none", "title": "x", "clues": [], "done": [], "choices": {}, "partner": null, "startedAt": 0}
	game.state["active"] = null
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	var Inc = load("res://scripts/incidents.gd")
	c.incidents = Inc.new(game)
	var dir := OS.get_environment("SHOTS_DIR")

	# 1. A hawker: seen up the street, choices on keys when you get there.
	game.state["incidents"] = {"done": 4, "merit": 0, "active": {"type": "hawker", "stage": "open"}, "log": [], "walks": 9}
	c.since_incident = -1e9
	c.show_incident()
	for i in 10: await process_frame
	_check(c.incident_stage == "far" and (c.panel == null or not c.panel.visible), "hawker: up the street, no panel")
	_check(c.job_label.text.contains("tray"), "hawker: the alert is on the street: " + c.job_label.text.left(50))
	_check(c.to_world(c.incident_spot).distance_to(c.player.position) > 120.0, "hawker: it is somewhere to walk to")
	_check(not c._on_screen(c.to_world(c.incident_spot), 0.0), "hawker: it does not pop up in view")
	await _walk(c, c.to_world(c.incident_spot))
	_check(c.talking(), "hawker: he speaks when you arrive")
	c.skip_talk()
	for i in 6: await process_frame
	_check(c.action_bar != null and c.action_bar.visible and c.action_ids.size() == 3, "hawker: three things to do")
	if dir != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/incident-actions.png")
	var merit0: int = game.merit()
	c._incident_choose("licence")
	for i in 6: await process_frame
	_check(c.talking() and not c.action_bar.visible, "hawker: the outcome is spoken")
	c.skip_talk()
	for i in 6: await process_frame
	_check(game.state["incidents"]["active"] == null and c.incident_stage == "", "hawker: done")
	_check(not c.walkers.is_empty(), "hawker: he walks off afterwards")

	# 2. A pickpocket: he runs, you chase.
	for n in c.incident_figs: if is_instance_valid(n): n.queue_free()
	c.incident_figs.clear()
	game.state["incidents"]["active"] = {"type": "pickpocket", "stage": "open"}
	var fought := []
	c.fight_requested.disconnect(main._city_fight)
	c.fight_requested.connect(func(k): fought.append(k))
	c.show_incident()
	for i in 6: await process_frame
	await _walk(c, c.to_world(c.incident_spot))
	c.skip_talk()
	for i in 3: await process_frame
	_check(c.job.get("kind", "") == "chase", "pickpocket: he bolts and it is a chase")
	Input.action_press("run")
	for i in 1500:
		await process_frame
		if c.job.is_empty(): break
		if i % 6 == 0: c.walk_to(c.job["node"].position)
	Input.action_release("run")
	for i in 6: await process_frame
	_check(fought == ["thief"], "pickpocket: caught, and it comes to a scrap " + str(fought))
	c.after_fight("thief", "won")
	for i in 6: await process_frame
	_check(c.talking(), "pickpocket: the result is spoken")
	c.skip_talk()

	# 2b. The lost child: his mam really does come up the street.
	for n in c.incident_figs: if is_instance_valid(n): n.queue_free()
	c.incident_figs.clear()
	c.skip_talk()
	game.state["incidents"]["active"] = {"type": "lost", "stage": "open"}
	c.show_incident()
	for i in 6: await process_frame
	_check(c.lost_child != null, "lost child: he is standing up the street")
	await _walk(c, c.to_world(c.incident_spot))
	c.skip_talk()
	for i in 6: await process_frame
	_check(c.action_ids.size() == 2, "lost child: two things to do")
	c._incident_choose("shawl")
	for i in 6: await process_frame
	_check(c.lost_mum != null, "lost child: his mam is on her way")
	c.skip_talk()
	c._clear_lost(0.01)
	for i in 120: await process_frame

	# 2c. The barrel really rolls down the street at you.
	for n in c.incident_figs: if is_instance_valid(n): n.queue_free()
	c.incident_figs.clear()
	c.skip_talk()
	game.state["incidents"]["active"] = {"type": "barrel", "stage": "open"}
	c.show_incident()
	for i in 6: await process_frame
	var barrel = c.incident_figs[c.incident_figs.size() - 1]
	var b0: Vector2 = barrel.position
	await _walk(c, c.to_world(c.incident_spot))
	_check(barrel.position.distance_to(b0) > 60.0, "barrel: it has rolled " + str(int(barrel.position.distance_to(b0))) + " px towards you")
	c.skip_talk()
	for i in 6: await process_frame
	c._incident_choose("stopit")
	for i in 6: await process_frame
	_check(barrel.position.distance_to(c.player.position) < 60.0, "barrel: stopped at your feet")
	c.skip_talk()
	for i in 6: await process_frame

	# 3. Walk on, and it lapses.
	for n in c.incident_figs: if is_instance_valid(n): n.queue_free()
	c.incident_figs.clear()
	game.state["incidents"]["active"] = {"type": "goose", "stage": "open"}
	c.show_incident()
	for i in 6: await process_frame
	c.player.position = c.to_world(c.incident_spot) + Vector2(1700, 0)
	for i in 6: await process_frame
	c = main.city      # the ground may have been re-laid around the new spot
	_check(c.incident_stage == "" and game.state["incidents"]["active"] == null and c.incident_figs.is_empty(), "goose: walk away and it is gone")
	print("FAILS ", fails)
	game.reset()
	quit()
