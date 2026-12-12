extends SceneTree
## Plays every City case to its fullest finding through the Game autoload.
## Run: godot --headless --script res://tests/cases.gd

var game

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	var fails := 0
	for c in game.all_cases():
		game.reset()
		game.accept(c)
		if _solve(c):
			var rec = game.state["completed"][c["id"]]
			print("ok   ", c["id"], "  ", rec["outcome"], "  +", rec["merit"], " merit")
		else:
			print("FAIL ", c["id"], ": no full finding reachable")
			fails += 1
	# The duty screen opens and builds every page without errors.
	game.reset()
	var duty = load("res://scripts/duty.gd").new()
	root.add_child(duty)
	await process_frame
	duty.show_board()
	var c0 = game.all_cases()[0]
	duty.show_briefing(c0)
	duty._accept(c0)
	for lead in game.open_leads(c0, game.active()):
		duty.show_place(lead["place"])
		break
	duty.show_notebook()
	await process_frame
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)


func _solve(c) -> bool:
	var a = game.active()
	for f in c["file"]["findings"]:
		if f.get("outcome") == "full" and game.has_all(a, f.get("requires")):
			return game.submit(c, f)["ok"]
	for lead in game.open_leads(c, a):
		if lead.has("file"):
			continue
		var s = lead["scene"]
		if s.has("choice"):
			for o in s["choice"]["options"]:
				var snapshot = game.state.duplicate(true)
				game.choose(c, s, o)
				if _solve(c):
					return true
				game.state = snapshot
			return false
		game.play_scene(c, s)
		return _solve(c)
	# The notebook comparisons a player can make once their first clue is in (the permit against the true seal).
	var ev = JSON.parse_string(FileAccess.get_file_as_string("res://data/evidence.json"))
	for item in (ev["items"] as Dictionary).values():
		if item is Dictionary and str(item.get("case", "")) == str(c["id"]) and item.has("gives") \
				and (a["done"] as Array).has(str(item.get("after", ""))) and not a["clues"].has(str(item["gives"])):
			a["clues"].append(str(item["gives"]))
			return _solve(c)
	# No leads left: a street ending can still hand over clues (the purse-snatcher's licence), as if caught.
	var ex = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	var fin = (ex.get(str(c["id"]), {}) as Dictionary).get("_case", {}).get("finale")
	if fin != null and str(a.get("finale", "")) == "" and game.has_all(a, fin.get("needs", [])):
		a["finale"] = "caught"
		for k in fin.get("gives", []) + fin.get("gives_caught", []):
			if not a["clues"].has(k):
				a["clues"].append(k)
		return _solve(c)
	return false
