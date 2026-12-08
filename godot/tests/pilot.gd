extends SceneTree
## The Sack With Two Tags, played the new way: no lists. Walk, pick up, hear a line, chase, report.
func _save(n: String) -> void:
	if OS.get_environment("SHOTS_DIR") == "":
		return
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var mc = root.get_child(root.get_child_count() - 1).city
	if mc != null:
		print("  shot ", n, ": player on screen at ", (mc.get_viewport().get_canvas_transform() * mc.player.position).round(), " camera gap ", snappedf(mc.camera.get_screen_center_position().distance_to(mc.player.position), 1), " cameras current ", mc.get_viewport().get_camera_2d() == mc.camera)
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("pilot-" + n + ".png"))

func _initialize() -> void:
	await process_frame
	Engine.time_scale = 3.0
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 600.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var only := OS.get_environment("ONLY")
	for kase in game.all_cases():
		if only != "" and not only.split(",").has(kase["id"]): continue
		if game.active() != null: game.abandon()
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = 600.0
		game.accept(kase)
		var D = load("res://scripts/districts.gd")
		var menus := 0
		var ending := "-"
		var shots := 0
		main.city_area = "watch-square"
		main._open_city("watch")
		for i in 20: await process_frame
		for step in 60:
			if game.active() == null: break
			var c = main.city
			if OS.get_environment("INCIDENTS") == "":
				c.since_incident = -1e9
			elif c.incident_stage == "" and c.job.is_empty():
				# Trouble on the beat as often as the game allows, to shake out anything that breaks.
				c.walked = 1000.0
				c.since_incident = 60.0
				if c.fight_requested.is_connected(main._city_fight):
					c.fight_requested.disconnect(main._city_fight)
					c.fight_requested.connect(func(k): c.after_fight(k, "won"))
			for i in 3: await process_frame
			c = main.city
			for i in 50: await process_frame      # long enough for an ending to turn up
			c = main.city
			if c.job.is_empty() and c.talking():
				await _save("end-" + kase["id"])
				c.skip_talk()
				for i in 20: await process_frame
				c = main.city
			if str(game.active().get("finale", "")) != "" and ending == "-":
				ending = "done:" + str(game.active().get("finale"))
			if c.job.get("kind", "") == "meet":
				c.skip_talk()
				var f: Dictionary = c.job["f"]
				if f.has("fight") and c.fight_requested.is_connected(main._city_fight):
					c.fight_requested.disconnect(main._city_fight)
					c.fight_requested.connect(func(k): c.after_fight(k, "won"))
				await _save("meet-" + kase["id"])
				for i in 900:
					await process_frame
					if main.city != c or c.job.is_empty(): break
					if i % 6 == 0: c.walk_to(c.job["node"].position)
				for i in 5: await process_frame
				if main.city == c:
					c.skip_talk()
					for i in 5: await process_frame
					await _save("met-" + kase["id"])
					c.skip_talk()
				ending = ("fight:" if f.has("fight") else "meet:") + str(game.active().get("finale"))
				continue
			# A chase in hand? Run him down.
			if c.job.get("kind", "") == "chase":
				c.skip_talk()
				if shots < 6:
					shots += 1
					await _save("chase-" + kase["id"])
				Input.action_press("run")
				for i in 900:
					await process_frame
					if main.city != c or c.job.is_empty(): break
					if i % 6 == 0: c.walk_to(c.job["node"].position)
				Input.action_release("run")
				ending = str(game.active().get("finale"))
				if shots < 6: await _save("caught-" + kase["id"])
				c.skip_talk()
				continue
			if c.job.get("kind", "") == "trail":
				if only != "": print("  trail ", c.job["path"].size())
				c.skip_talk()
				var path: Array = c.job["path"]
				for k in range(1, path.size()):
					c.walk_to(c.to_world(path[k]))
					for i in 400:
						await process_frame
						if c.route.is_empty(): break
				for i in 10: await process_frame
				c.skip_talk()
				continue
			if c.job.get("kind", "") == "watch":
				if only != "": print("  watch")
				c.skip_talk()
				for i in 3000:
					await process_frame
					if c.job.is_empty(): break
				c.skip_talk()
				continue
			if not c.marker.visible:
				print("no marker: ", c.task_label.text)
				break
			c.walk_to(c.marker.position)
			for i in 4000:
				await process_frame
				if main.city != c or c.route.is_empty(): break
			for i in 12: await process_frame
			c = main.city
			var place: String = c._case_place_here()
			if place == "" and game.active() != null:
				# A lead inside a building: the room is tried on its own (inside_cases.gd); here the scene is just played.
				var indoors := false
				for lead in game.open_leads(game.active_case(), game.active()):
					if not lead.has("file") and game.cases_data["places"].get(lead["place"], {}).has("door"):
						var sc: Dictionary = lead["scene"]
						if sc.has("choice"):
							# A decision: take the one the rest of the case (or the full finding) is waiting on.
							var want := ""
							for s2 in kase["scenes"]:
								if (s2.get("requiresChoice", {}) as Dictionary).has(sc["id"]): want = str(s2["requiresChoice"][sc["id"]])
							for f in kase["file"]["findings"]:
								if f.get("outcome") == "full" and (f.get("requiresChoice", {}) as Dictionary).has(sc["id"]): want = str(f["requiresChoice"][sc["id"]])
							var opts: Array = sc["choice"]["options"]
							var hit: Array = opts.filter(func(o): return str(o["id"]) == want)
							game.choose(game.active_case(), sc, hit[0] if not hit.is_empty() else opts[0])
						else:
							game.play_scene(game.active_case(), sc)
						indoors = true
						break
				if indoors:
					continue
			if place == "":
				if only != "": print("  nothing here: task '", c.task_label.text, "' at ", c.to_cell(c.player.position), " marker ", c.to_cell(c.marker.position), " job ", c.job.get("kind", "-"), " area ", main.city_area)
				continue
			var before: Array = game.active()["clues"].duplicate()
			if false: await _save("arrive-%d" % step)
			c.case_interact(place)
			for i in 6: await process_frame
			if c.panel != null and c.panel.visible:
				menus += 1
				print("  MENU at ", place, ": ", c.panel_box.get_children().filter(func(x): return x is Button).map(func(b): return b.text))
				c.panel.visible = false
			if false: await _save("say-%d" % step)
			if only != "": print("at ", place, ": said '", c.talk_text.text.left(70), "'  clues ", (game.active()["clues"] if game.active() != null else []).filter(func(x): return not before.has(x)) if game.active() != null else "filed")
			c.skip_talk()
			for i in 8: await process_frame
		print("RESULT ", kase["id"], " ", kase["title"], ": ", game.state["completed"].get(kase["id"], {}).get("outcome", "NOT FILED"), "  menus ", menus, "  ending ", ending)
	game.reset()
	quit()
