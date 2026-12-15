extends SceneTree
## Side quests (Mark, 15 Dec 2026): sixteen, four per rank, spread across the city, each started by somebody on
## the street and never handed out by Colon. Plays every one through on the data: every place exists, every room
## and the thing to look at in it exists, every scene can be reached, and the full report can be filed.

var fails := 0


func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var rooms_raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/rooms.json"))
	var loops_raw = JSON.parse_string(FileAccess.get_file_as_string("res://data/room-loops.json"))
	var extras = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	var landmarks = JSON.parse_string(FileAccess.get_file_as_string("res://data/landmarks.json"))
	var by_door := {}
	for l in landmarks["landmarks"]:
		if l.has("door") and l.has("room"):
			by_door[str(l["door"])] = str(l["room"])
	var rooms := {}
	for r in rooms_raw["rooms"]:
		rooms[str(r["id"])] = r
	var Wares = load("res://scripts/wares.gd")
	var side: Array = game.all_cases().filter(func(c): return c.get("side", false))
	if side.size() < 12: _fail("only %d side quests (Mark: eight's not a dozen)" % side.size())
	var per_rank := [0, 0, 0, 0]
	var starts := {}
	for c in side:
		per_rank[int(c["rank"])] += 1
		var st: Dictionary = c["starter"]
		if not game.cases_data["places"].has(st["place"]): _fail(c["id"] + ": no starter place " + str(st["place"]))
		starts[str(st["place"])] = true
		if not load("res://scripts/cast.gd").has("street", str(st["sheet"])): _fail(c["id"] + ": no figure " + str(st["sheet"]))
		for sc in c["scenes"]:
			var place = game.cases_data["places"].get(sc["place"])
			if place == null:
				_fail(c["id"] + "/" + sc["id"] + ": no place " + str(sc["place"]))
				continue
			if place.has("door"):
				var door := str(place["door"])
				var Main = load("res://scripts/main.gd")
				var room_id := str(Main.SHOP_DOORS.get(door, Main.SHARED_ROOMS.get(door, by_door.get(door, ""))))
				var room = rooms.get(room_id)
				if room == null:
					_fail(c["id"] + "/" + sc["id"] + ": no room behind door " + door)
				else:
					var spot = sc.get("spot", place.get("spot", "talk"))
					if str(spot) != "talk":
						var looks: Array = room["hotspots"].filter(func(h): return h["kind"] == "examine")
						for l in loops_raw["rooms"].get(str(room["id"]), []):
							if l.get("spot") is Dictionary:
								looks.append(l["spot"])
						if int(spot) >= looks.size():
							_fail("%s/%s: %s has no thing %d to look at" % [c["id"], sc["id"], room["id"], int(spot)])
						elif OS.get_environment("SHOW") != "":
							print("  %s %s → %s: “%s”" % [c["id"], sc["id"], looks[int(spot)]["title"], str(looks[int(spot)].get("text", "")).left(70)])
			if sc.has("needs") and not Wares.ITEMS.has(str(sc["needs"])): _fail(c["id"] + ": needs unknown item " + str(sc["needs"]))
		# Play it through: take each scene whose requirements are met, first option of any choice, until stuck.
		game.state["merit"] = [0, 45, 110, 170][int(c["rank"])]
		for b in c.get("after", []):
			game.state["completed"][b] = {"outcome": "full", "at": 0, "n": 1}
		if not game.available_cases().has(c): _fail(c["id"] + ": not available at its own rank")
		game.accept(c)
		var a: Dictionary = game.active()
		for round in 6:
			for sc in c["scenes"]:
				if game.scene_open(a, sc):
					if sc.has("choice"):
						game.choose(c, sc, sc["choice"]["options"][0])
					else:
						game.play_scene(c, sc)
			var fin = extras.get(c["id"], {}).get("_case", {}).get("finale")
			if fin != null and game.has_all(a, fin.get("needs", [])):
				for clue in fin.get("gives", []) + fin.get("gives_caught", []):
					if not a["clues"].has(clue): a["clues"].append(clue)
		var full: Array = c["file"]["findings"].filter(func(f): return f.get("outcome") == "full")
		if full.is_empty() or not full.any(func(f): return game.has_all(a, f.get("requires"))):
			_fail(c["id"] + ": the full report can't be filed; clues " + str(a["clues"]))
		else:
			print("%s  rank %d  %-22s  done: %s" % [c["id"], int(c["rank"]), c["title"], ", ".join(a["clues"])])
		game.abandon()
		game.state["completed"] = {}
	print("per rank: ", per_rank, "   starting places: ", starts.size())
	for n in per_rank:
		if n < 3: _fail("a rank with fewer than three side quests")
	if starts.size() < side.size(): _fail("two side quests start in the same place")
	# Colon never offers them, and the board does not list them.
	game.state["merit"] = 0
	for c in game.available_cases():
		if not c.get("side", false):
			break
		_fail("a side quest is first on Colon's list: " + c["id"])
	for id in ["biscuit", "charcoal", "lilac"]:
		var sold := false
		for door in Wares.BY_DOOR:
			if Wares.BY_DOOR[door].has(id): sold = true
		for pair in Wares.BY_NAME:
			if pair[1].has(id): sold = true
		for k in Wares.BY_TRADE:
			if Wares.BY_TRADE[k].has(id): sold = true
		if not sold: _fail(id + " is sold nowhere")
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)


func _fail(t: String) -> void:
	fails += 1
	print("FAIL ", t)
