extends SceneTree
## Run against an exported pack: every city case played on the streets by following the marker.
##   FROM=0 TO=6 godot --main-pack build/windows/CityWatch.pck --script godot/tests/pack_cases.gd
var main
func _initialize() -> void:
	await process_frame
	Engine.time_scale = 6.0
	var game = root.get_node("Game")
	game.save_path = "user://test-save-%s.json" % OS.get_environment("FROM")
	game.reset()
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "organiser-proved", "confront": "arrested"}
	game.state["merit"] = 200
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var all: Array = game.all_cases()
	for idx in range(int(OS.get_environment("FROM")), mini(all.size(), int(OS.get_environment("TO")))):
		var c: Dictionary = all[idx]
		var id: String = c["id"]
		if not game.accept(c):
			print("CASE ", id, " ", c["title"], ": COULD NOT ACCEPT")
			continue
		game.state["clock"] = 600.0
		main.city_area = "watch-square"
		main._open_city("watch")
		for i in 20: await process_frame
		var trail: Array = []
		var problem := ""
		var steps := 0
		var idle := 0
		for step in 140:
			steps = step
			var city = main.city
			if game.active() == null: break
			city.since_incident = -1e9
			for i in 3: await process_frame
			city = main.city
			if not city.marker.visible:
				problem = "no marker: " + city.task_label.text
				break
			var cell: Vector2i = city.to_cell(city.marker.position)
			city.walk_to(city.marker.position)
			for i in 6000:
				await process_frame
				if main.city != city or city.route.is_empty(): break
			for i in 14: await process_frame
			city = main.city
			city.since_incident = -1e9
			var place: String = city._case_place_here()
			if place == "":
				# Reached the edge of this district: the game hands over by itself.
				for i in 4: await process_frame
				if trail.is_empty() or trail[-1] != main.city_area + ">": trail.append(main.city_area + ">")
				idle += 1
				if idle > 25:
					problem = "walking but not arriving. area=%s player=%s marker=%s panel=%s route=%s piece=%s/%s edge_next=%s label=%s" % [main.city_area, main.city.to_cell(main.city.player.position), cell, main.city.panel != null and main.city.panel.visible, main.city.route.size(), main.city._piece.get(main.city.to_cell(main.city.player.position)), main.city._piece.get(cell), main.city._edge_next, main.city.task_label.text]
					break
				continue
			idle = 0
			var lead: Dictionary = city._case_leads_at(place)[0]
			trail.append(place)
			city.show_case_lead(place)
			for i in 2: await process_frame
			if lead.has("file"):
				var good = c["file"]["findings"].filter(func(f): return f.get("outcome", "") == "full")
				if good.is_empty(): good = c["file"]["findings"]
				var before: int = game.state["completed"].size()
				for f in good + c["file"]["findings"]:
					city._submit(f)
					if game.state["completed"].size() > before: break
			else:
				var s: Dictionary = lead["scene"]
				if s.has("choice"):
					city._run_scene(s, place)
					for i in 2: await process_frame
					city.skip_talk()
					city._choose(s, s["choice"]["options"][0], place)
				else:
					city._run_scene(s, place)
			for i in 3: await process_frame
			city.skip_talk()
			if city.panel != null: city.panel.visible = false
		var done: bool = game.state["completed"].has(id)
		print("CASE ", id, " ", c["title"], ": ", "OK" if done else "FAILED", " steps ", steps, " ", " ".join(trail), ("  !! " + problem) if problem != "" else "")
		if game.active() != null: game.abandon()
		if main.city != null:
			main.city.queue_free()
			main.city = null
	game.reset()
	quit()
