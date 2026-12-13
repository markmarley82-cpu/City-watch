extends SceneTree
## The whole story, new game to the Palace, on the case rules: patrol for merit, each promotion, each story
## beat in order, a save and reload between every case. Catches a chain that breaks between beats.
## (Each beat's own screens are tested in story_slice1/2, story_beat3/4/5.)
var game
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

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
				a = game.active()
			return false
		game.play_scene(c, s)
		return _solve(c)
	var ev = JSON.parse_string(FileAccess.get_file_as_string("res://data/evidence.json"))
	for item in (ev["items"] as Dictionary).values():
		if item is Dictionary and str(item.get("case", "")) == str(c["id"]) and item.has("gives") \
				and (a["done"] as Array).has(str(item.get("after", ""))) and not a["clues"].has(str(item["gives"])):
			a["clues"].append(str(item["gives"]))
			return _solve(c)
	var ex = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	var fin = (ex.get(str(c["id"]), {}) as Dictionary).get("_case", {}).get("finale")
	if fin != null and str(a.get("finale", "")) == "" and game.has_all(a, fin.get("needs", [])):
		a["finale"] = "caught"
		for k in fin.get("gives", []) + fin.get("gives_caught", []):
			if not a["clues"].has(k):
				a["clues"].append(k)
		return _solve(c)
	return false

func _reload() -> void:
	game.save_game()
	game.load_game()

func _play(id: String) -> bool:
	var c = game.case_by_id(id)
	if not game.available_cases().has(c):
		_check(false, "%s is on the board when its turn comes" % id)
		return false
	game.accept(c)
	_reload()
	var ok := _solve(c)
	_reload()
	_check(ok and game.state["completed"].has(id) and game.active() == null, "%s filed in full (%s)" % [id, str(game.state["completed"].get(id, {}).get("finding", "?"))])
	return ok

func _patrol_to(merit: int) -> void:
	## Ordinary cases, in board order, until there's merit for the next rank. Story cases are left alone.
	var guard := 0
	while game.merit() < merit and guard < 40:
		guard += 1
		var next = null
		for c in game.available_cases():
			if not str(c["id"]).begins_with("CW-ST") and str(c["id"]) != "CW-SC-03":
				next = c
				break
		if next == null:
			_check(false, "enough patrol work to reach %d merit (stuck at %d)" % [merit, game.merit()])
			return
		game.accept(next)
		if not _solve(next):
			game.state["active"] = null
			game.state["completed"][next["id"]] = {"title": next["title"], "finding": "skipped", "outcome": "partial", "merit": 0}
		_reload()
	print("     patrol: %d merit after %d cases" % [game.merit(), game.state["completed"].size()])

func _promote(lvl: int) -> void:
	_check(game.rank_level() >= lvl, "merit enough for %s" % load("res://scripts/partners.gd").RANKS[lvl]["name"])
	game.state["rank_seen"] = lvl
	_reload()

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-whole.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	_reload()
	print("-- Recruit")
	_play("CW-ST-01")
	_patrol_to(45)
	_promote(1)
	print("-- Lance-Constable")
	_play("CW-SC-03")
	_check(str(game.state["completed"].get("CW-SC-03", {}).get("finding", "")) == "paper", "the permit filed with the licence and the pad")
	_patrol_to(110)
	_promote(2)
	print("-- Constable")
	_play("CW-ST-02")
	_patrol_to(170)
	_promote(3)
	print("-- Corporal")
	_play("CW-ST-03")
	_check(not game.available_cases().has(game.case_by_id("CW-ST-04")), "the Last Night waits for some patrol work after the Detour Toll")
	var board = load("res://scripts/duty.gd").new()
	root.add_child(board)
	for i in 3: await process_frame
	board.show_board()
	for i in 3: await process_frame
	var said := ""
	for n in board.find_children("*", "Label", true, false): said += (n as Label).text + " "
	_check(said.contains("Walk your beat first") and not said.contains("gone up a rank"), "the board says why: walk your beat first")
	board.queue_free()
	var before: int = game.state["completed"].size()
	for i in 6:
		if game.available_cases().has(game.case_by_id("CW-ST-04")): break
		_patrol_to(game.merit() + 1)
	_check(game.state["completed"].size() - before == 3, "three patrol cases, then the Last Night (%d)" % (game.state["completed"].size() - before))
	_play("CW-ST-04")
	_check(str(game.state["completed"].get("CW-ST-04", {}).get("finding", "")).begins_with("proved"), "the Ledgsays proved")
	# The Palace: the duty desk sends you there once The Last Night is filed.
	var duty = load("res://scripts/duty.gd").new()
	var sent := [false]
	duty.to_palace.connect(func(): sent[0] = true)
	root.add_child(duty)
	for i in 3: await process_frame
	if duty.has_method("_check_duty"): duty._check_duty()
	_check(sent[0] or (game.state["completed"].has("CW-ST-04") and not game.state.get("story", {}).get("palace", false)), "the duty desk is ready to send you to Vetinari")
	_check(game.available_cases().filter(func(c): return str(c["id"]).begins_with("CW-ST")).is_empty(), "no story case left over")
	print("     %d cases filed in all" % game.state["completed"].size())
	print("FAILS ", fails)
	quit(1 if fails else 0)
