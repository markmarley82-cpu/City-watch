extends SceneTree
## Plays every side quest through in the game itself: each lead indoors is taken up at its marker in the room
## (empty-handed first where it needs something from a shop: it must hold back and say what it wants), each lead
## on the street is taken up at its spot, the ending (a scrap or a chase) is counted as won, and the full report is
## filed. With SHOTS_DIR set, saves a picture of each indoor marker the first time it is used.

var fails := 0
var main
var game


func _fail(t: String) -> void:
	fails += 1
	print("  FAIL ", t)


func _click_through(city) -> void:
	for k in 40:
		if not city.talking():
			return
		city._next_talk()
		for i in 2: await process_frame


func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var dir: String = OS.get_environment("SHOTS_DIR")
	var only := OS.get_environment("ONLY")
	var D = load("res://scripts/districts.gd")
	var extras = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	var filed := 0
	for kase in game.all_cases():
		if not kase.get("side", false) or (only != "" and not str(kase["id"]).ends_with(only)):
			continue
		if game.active() != null: game.abandon()
		game.state["merit"] = [0, 45, 110, 170][int(kase["rank"])]
		game.state["completed"] = {}
		for b in kase.get("after", []):
			game.state["completed"][b] = {"outcome": "full", "at": 0, "n": 1}
		game.accept(kase)
		var a: Dictionary = game.active()
		var steps := 0
		for turn in 14:
			var lead = null
			for l in game.open_leads(kase, a):
				if not l.has("file"):
					lead = l
					break
			if lead == null:
				# The ending, if any: a scrap or a chase on the street. Counted as won here (the fights have tests of their own).
				var fin = extras.get(kase["id"], {}).get("_case", {}).get("finale")
				if fin != null and game.has_all(a, fin.get("needs", [])) and not game.has_all(a, fin.get("gives_caught", [])):
					for clue in fin.get("gives", []) + fin.get("gives_caught", []):
						if not a["clues"].has(clue): a["clues"].append(clue)
					continue
				break
			var sc: Dictionary = lead["scene"]
			var place: Dictionary = game.cases_data["places"][lead["place"]]
			var need := str(sc.get("needs", ""))
			if place.has("door"):
				if main.city == null:
					main.city_area = "watch-square"
					main._open_city("watch")
					for i in 20: await process_frame
				main._on_city_door(str(place["door"]), str(place["name"]))
				for i in 12: await process_frame
				var room = main.room
				if room == null:
					_fail("%s %s: no room behind %s" % [kase["id"], sc["id"], place["door"]])
					break
				var spot = null
				for h in room.hotspots:
					var waiting = room._case_at(h)
					if waiting != null and waiting["scene"]["id"] == sc["id"]:
						spot = h
				if spot == null:
					_fail("%s %s: no marker for it in %s" % [kase["id"], sc["id"], room.data["id"]])
					room.exited.emit()
					for i in 20: await process_frame
					break
				room.player.position = room._px(spot["stand"])
				for i in 4: await process_frame
				if need != "":
					game.state["kit"] = {}
					room._use(spot)
					for i in 3: await process_frame
					if game.active()["done"].has(sc["id"]) or not str(room.dialogue_text.text).contains("You need"):
						_fail("%s %s: went ahead without the %s" % [kase["id"], sc["id"], need])
					room._close_dialogue()
					game.state["kit"] = {need: 1}
				room._use(spot)
				for i in 3: await process_frame
				if sc.get("ralph", false):
					# Ralph gets up and trots over for the biscuit first; the words come when he has it.
					var waited := 0
					while not room.dialogue.visible and waited < 900:
						await process_frame
						waited += 1
					if not room.dialogue.visible:
						_fail("%s %s: Ralph never got to the biscuit" % [kase["id"], sc["id"]])
					elif room._ralph.is_empty() or str(room._ralph["phase"]) != "eat":
						_fail("%s %s: Ralph is not eating when the words come" % [kase["id"], sc["id"]])
				if sc.has("choice"):
					var first_button = null
					for b in room.shop_box.get_children():
						if b is Button and first_button == null:
							first_button = b
					if first_button == null:
						_fail("%s %s: no choice buttons" % [kase["id"], sc["id"]])
					else:
						first_button.pressed.emit()
						for i in 3: await process_frame
				if dir != "":
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("%s/sq-%s-%s.png" % [dir, kase["id"], sc["id"]])
				if need != "" and sc.get("spend", false) and int(game.state.get("kit", {}).get(need, 0)) != 0:
					_fail("%s %s: the %s was not used up" % [kase["id"], sc["id"], need])
				room._close_dialogue()
				room.exited.emit()
				for i in 25: await process_frame
			else:
				var cell := Vector2i(int(place["at"][0]), int(place["at"][1]))
				var snap = D.spot_anywhere(cell)
				if snap == null:
					_fail("%s %s: street spot nowhere near a street" % [kase["id"], sc["id"]])
					break
				if main.room != null:
					main.room.exited.emit()
					for i in 20: await process_frame
				if main.city != null:
					main.city.queue_free()
					main.city = null
				main.city_area = D.best_for(snap, "")
				main._open_city("cell:%d,%d" % [snap.x, snap.y])
				for i in 20: await process_frame
				var city = main.city
				city.since_incident = -1e9
				var at = city._case_cell(lead["place"])
				if at == null:
					_fail("%s %s: spot not in %s" % [kase["id"], sc["id"], main.city_area])
					break
				city.player.position = city.to_world(at)
				for i in 4: await process_frame
				if city._case_place_here() != lead["place"]:
					_fail("%s %s: standing on the spot, the game offers '%s'" % [kase["id"], sc["id"], city._case_place_here()])
				if need != "":
					game.state["kit"] = {}
					city.case_interact(lead["place"])
					for i in 3: await process_frame
					if game.active()["done"].has(sc["id"]):
						_fail("%s %s: went ahead without the %s" % [kase["id"], sc["id"], need])
					await _click_through(city)
					game.state["kit"] = {need: 1}
				city.case_interact(lead["place"])
				for i in 3: await process_frame
				await _click_through(city)
				if city.panel != null and city.panel.visible:
					city.panel.visible = false
			if not game.active()["done"].has(sc["id"]):
				_fail("%s %s: not done after taking it up" % [kase["id"], sc["id"]])
				break
			steps += 1
		var full = null
		for f in kase["file"]["findings"]:
			if f.get("outcome") == "full" and game.has_all(game.active(), f.get("requires")):
				full = f
		if full == null:
			_fail("%s: nothing to file in full; clues %s" % [kase["id"], game.active()["clues"]])
			continue
		var merit0: int = game.merit()
		var r: Dictionary = game.submit(kase, full)
		if r.get("ok", false):
			filed += 1
		print("%s %-22s %d steps, filed %s, +%d merit" % [kase["id"], kase["title"], steps, r.get("outcome", "REJECTED"), game.merit() - merit0])
	print("filed %d side quests in full" % filed)
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)
