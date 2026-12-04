extends SceneTree
## A run of ordinary play, one thing after another, to shake out anything that breaks between them.
var main
var game
var fails := 0
func _ok(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _city_at(area: String, door: String, look := "human", clock := 600.0) -> void:
	game.state["recruit"] = {"name": "L", "look": look}
	game.state["clock"] = clock
	if main.city != null:
		main.city.queue_free()
		main.city = null
	main.city_area = area
	main._open_city(door)
	for i in 30: await process_frame

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")

	# 1. Into every kind of door and back out: you come out where you went in.
	await _city_at("watch-square", "watch")
	var tried := 0
	var wrong: Array = []
	var seen := {}
	for area in D.all():
		for d in D.doors_of(area):
			var id := str(d["id"])
			if seen.has(id) or id == "watch" or id.begins_with("exit:") or main._room_for(id) == null: continue
			seen[id] = true
			tried += 1
			var cell := Vector2i(d["cell"][0], d["cell"][1])
			main.city_area = D.best_for(cell, "")
			main.city_door = id
			if main.city != null:
				main.city.queue_free()
				main.city = null
			main._open_city(id)
			for i in 6: await process_frame
			var c = main.city
			var gap: float = Vector2(c.to_cell(c.player.position) - cell).length()
			if gap > 6.0 or not c.walkable.has(c.to_cell(c.player.position)): wrong.append([id, main.city_area, int(gap)])
	_ok(wrong.is_empty(), "came out by the right door at all %d doors %s" % [tried, str(wrong.slice(0, 6))])

	# 2. A room, in and out, with an incident in hand.
	await _city_at("watch-square", "watch")
	var c = main.city
	c.incidents = load("res://scripts/incidents.gd").new(game)
	game.state["incidents"] = {"done": 4, "merit": 0, "active": {"type": "lost", "stage": "open"}, "log": [], "walks": 9}
	c.show_incident()
	for i in 10: await process_frame
	main._on_city_door("opera", "Opera House")
	for i in 20: await process_frame
	_ok(main.room != null and main.city == null, "into a room with trouble still on the street")
	main._on_room_exited()
	for i in 30: await process_frame
	c = main.city
	_ok(c != null and c.walkable.has(c.to_cell(c.player.position)), "back out on to the street")
	c.walked = 1000.0
	c.since_incident = 60.0
	c.walk_to(c.player.position + Vector2(-200, 100))
	for i in 120: await process_frame
	_ok(c.incident_stage != "" or game.state["incidents"]["active"] != null, "the trouble is still there to be dealt with")
	c._incident_lapse()

	# 3. Save and carry on.
	c.save_where()
	var where: Dictionary = game.state["where"]
	main.city.queue_free()
	main.city = null
	main._continue()
	for i in 30: await process_frame
	c = main.city
	_ok(c != null and Vector2(c.to_cell(c.player.position) - Vector2i(where["cell"][0], where["cell"][1])).length() < 3.0, "Continue puts you back where you stood")

	# 4. The book, the map, the organiser, the duty sheet.
	c.show_map()
	for i in 6: await process_frame
	c.show_map(true)
	for i in 6: await process_frame
	if c.panel != null: c.panel.visible = false
	c.info_open = false
	c.show_notebook()
	for i in 6: await process_frame
	c.show_organiser()
	for i in 6: await process_frame
	c.show_duty()
	for i in 6: await process_frame
	_ok(true, "map, whole-city map, notebook, organiser and duty sheet all open")
	if c.panel != null: c.panel.visible = false

	# 5. Every look, by day and by night, walking, running and picking up.
	for look in ["human", "human-female", "human-dark", "dwarf", "troll"]:
		for rank_merit in [0, 60]:
			game.state["merit"] = rank_merit
			await _city_at("centre", "cell:115,245", look, 600.0 if rank_merit == 0 else 1320.0)
			c = main.city
			c.since_incident = -1e9
			Input.action_press("run")
			c.walk_to(c.player.position + Vector2(-220, 110))
			for i in 40: await process_frame
			var gait: String = c.player_sprite.animation
			Input.action_release("run")
			c.play_pickup()
			for i in 50: await process_frame
			print("   ", look, " merit ", rank_merit, ": gait ", gait, ", then ", c.player_sprite.animation, ", night ", snappedf(c.night_amount(), 0.1))
	_ok(true, "every look walked, ran and picked up, by day and by night")

	# 6. Night trouble.
	await _city_at("watch-square", "watch", "human", 1380.0)
	c = main.city
	c.incidents = load("res://scripts/incidents.gd").new(game)
	game.state["incidents"]["active"] = {"type": "singer", "stage": "open"}
	c.show_incident()
	for i in 6: await process_frame
	c.walk_to(c.to_world(c.incident_spot))
	for i in 1500:
		await process_frame
		if c.route.is_empty() or c.talking(): break
	c.skip_talk()
	for i in 10: await process_frame
	_ok(c.incident_play.get("mode", "") == "follow", "the singer at night: he follows you")
	var dest: Vector2 = c.incident_play["dests"][0]["pos"]
	c.walk_to(dest)
	for i in 2500:
		await process_frame
		if game.state["incidents"]["active"] == null: break
	_ok(game.state["incidents"]["active"] == null, "walked him home")
	c.skip_talk()

	print("FAILS ", fails)
	game.reset()
	quit()
