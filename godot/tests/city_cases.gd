extends SceneTree
## Play a city case entirely on the streets: follow the marker through districts.
var main

func _walk_to(c, cell: Vector2i) -> void:
	c.route = c.pathfind(c.to_cell(c.player.position), cell)
	for i in 8000:
		await process_frame
		if c.route.is_empty(): break

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	for id in ["CW-SC-14", "CW-SC-07", "CW-SC-01"]:
		var c = game.case_by_id(id)
		print("accept ", id, " ", game.accept(c))
		main.city_area = "watch-square"
		main._open_city("watch")
		for i in 20: await process_frame
		var shot := false
		for step in 30:
			var city = main.city
			if game.active() == null: break
			for i in 3: await process_frame
			print("  [", main.city_area, "] ", city.task_label.text)
			if not shot:
				_save("case-" + id + "-label")
				shot = true
			if not city.marker.visible: break
			var cell: Vector2i = city.to_cell(city.marker.position)
			city.since_incident = -1e9
			await _walk_to(city, cell)
			for i in 5: await process_frame
			if city.near_door != null and str(city.near_door["id"]).begins_with("exit:") and city._case_place_here() == "":
				city._enter()
				for i in 30: await process_frame
				continue
			var place: String = city._case_place_here()
			if place == "": print("  path ", city.pathfind(city.to_cell(city.player.position), cell).size(), " walk ", city.walkable.has(city.to_cell(city.player.position)), " marker-on-cell ", city._case_cell(c["scenes"][0]["place"]), " nothing here at ", city.to_cell(city.player.position), " target ", cell, " near ", city.near_door, " panel ", city.panel != null and city.panel.visible); _save("stuck"); break
			city.show_case_lead(place)
			for i in 3: await process_frame
			_save("case-" + id + "-" + str(step))
			var lead: Dictionary = city._case_leads_at(place)[0]
			if lead.has("file"):
				var good = c["file"]["findings"].filter(func(f): return f.get("correct", false) or f.get("outcome", "") == "full")
				city._submit(good[0] if not good.is_empty() else c["file"]["findings"][0])
			else:
				var s: Dictionary = lead["scene"]
				if s.has("choice"):
					city._choose(s, s["choice"]["options"][0], place)
				else:
					city._run_scene(s, place)
			for i in 3: await process_frame
			city.panel.visible = false
		print("done ", id, " completed=", game.state["completed"].has(id), " active=", game.active())
		if game.active() != null: game.abandon()
	game.reset()
	quit()

func _save(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(n + ".png"))
