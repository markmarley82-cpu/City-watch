extends SceneTree
## Legwork on the street: follow a trail to the end, and sit out a stake-out.
func _save(n: String) -> void:
	for i in 4: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("leg-" + n + ".png"))

func _go(main, game, case_id: String, scene_id: String):
	var D = load("res://scripts/districts.gd")
	var kase = game.case_by_id(case_id)
	if game.active() != null: game.abandon()
	game.accept(kase)
	var sc = null
	for s in kase["scenes"]:
		if s["id"] == scene_id: sc = s
	# Learn whatever this scene needs first.
	for round in 6:
		for s in kase["scenes"]:
			if s["id"] != scene_id and not s.has("choice") and game.scene_open(game.active(), s) and not game.scene_open(game.active(), sc) and not game.active()["done"].has(s["id"]):
				game.play_scene(kase, s)
	# And make whatever choice it depends on.
	for key in sc.get("requiresChoice", {}):
		for s in kase["scenes"]:
			if s["id"] == key:
				for o in s["choice"]["options"]:
					if o["id"] == sc["requiresChoice"][key]: game.choose(kase, s, o)
	var at = game.cases_data["places"][sc["place"]]["at"]
	var cell: Vector2i = D.spot_anywhere(Vector2i(at[0], at[1]), 6)
	main.city_area = D.best_for(cell, "")
	main._open_city("cell:%d,%d" % [cell.x, cell.y])
	for i in 40: await process_frame
	main.city.since_incident = -1e9
	return sc

func _initialize() -> void:
	await process_frame
	Engine.time_scale = 3.0
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var sc = await _go(main, game, "CW-SC-01", "dealer")
	var c = main.city
	c._begin_scene(sc, sc["place"])
	for i in 4: await process_frame
	c.skip_talk()
	for i in 6: await process_frame
	await _save("1-trail-start")
	var path: Array = c.job["path"]
	for k in range(1, path.size()):
		c.walk_to(c.to_world(path[k]))
		for i in 300:
			await process_frame
			if c.route.is_empty(): break
		if k == 5: await _save("2-trail-mid")
	for i in 10: await process_frame
	print("trail done: job ", c.job.is_empty(), " scene done ", game.active()["done"].has("dealer"))
	c.skip_talk()
	# --- a stake-out
	sc = await _go(main, game, "CW-NC-12", "watch-collector")
	c = main.city
	print("watch: scene open ", game.scene_open(game.active(), sc))
	Engine.time_scale = 0.15
	print("extra ", c._case_extra(sc).keys())
	c._begin_scene(sc, sc["place"])
	print("after begin: job ", c.job.keys(), " talking ", c.talking())
	for i in 3: await process_frame
	c.skip_talk()
	for i in 6: await process_frame
	print("watch: area ", main.city_area, " cell ", c._case_cell(sc["place"]), " job ", c.job.keys(), " done ", game.active()["done"])
	if not c.job.has("node"):
		quit()
		return
	print("watch job ", c.job.get("kind"), " gap ", Vector2(c.to_cell(c.player.position) - c.to_cell(c.job["node"].position)).length())
	await _save("4-watch")
	for i in 900:
		await process_frame
		if c.job.is_empty(): break
		if i == 12: await _save("5-watch-mid")
		if i == 14: Engine.time_scale = 3.0
		if i % 60 == 0: print("  i ", i, " meter ", snapped(c.job.get("meter", -1.0), 0.01), " gap ", Vector2(c.to_cell(c.player.position) - c.to_cell(c.job["node"].position)).length(), " warn ", c.job.get("warn"), " hud ", c.job_label.text.left(40), " moved ", c.player.position.distance_to(c._last_pos))
	print("watch done: job ", c.job.is_empty(), " talking ", c.talking(), " scene done ", game.active()["done"].has("watch-collector"), " minutes ", int(game.active().get("minutes", 0)))
	await _save("6-watch-end")
	game.reset()
	quit()
