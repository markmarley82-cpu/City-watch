extends SceneTree
## #396: the long coat from The Fine on the Nail. Seen him: you know him at the clerk's counter. Only the
## neighbour's word: a maybe. Skipped: nothing. Filed the other way round: you know him at the Market side.
## Later, his old round is a way into The Detour Toll; the doorway still works without it.
var fails := 0
var game
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _ids(c) -> Array:
	return game.open_leads(c, game.active()).filter(func(l): return l.has("scene")).map(func(l): return str(l["scene"]["id"]))

func _start(id: String, clues: Array, filed: Dictionary):
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["merit"] = 170
	game.state["rank_seen"] = 3
	for k in filed: game.state["completed"][k] = {"title": k, "finding": filed[k], "outcome": "full"}
	var c = game.case_by_id(id)
	game.accept(c)
	for g in clues: game.active()["clues"].append(g)
	for s in c["scenes"]:
		if s["id"] in ["seal", "clerk", "guild"] and id == "CW-SC-03": game.active()["done"].append(s["id"])
	return c

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	var permit_clues := ["seal", "clerk", "number", "key", "pad"]
	print("-- watched him on the Market side")
	var c = _start("CW-SC-03", permit_clues, {"CW-NC-12": "collector"})
	_check(_ids(c).has("samecoat") and not _ids(c).has("likecoat"), "you know him: the recognition lead is there")
	_check(game.open_leads(c, game.active()).any(func(l): return l.has("file")), "and it's optional: Colon will still take the report")
	for s in c["scenes"]:
		if s["id"] == "samecoat": game.play_scene(c, s)
	game.save_game(); game.load_game()
	_check(game.active()["clues"].has("samecoat") and not str(c["clues"]["samecoat"]).contains("Ledgsay"), "it's in the notebook after a reload, and he isn't named")
	print("-- only the neighbour's word")
	c = _start("CW-SC-03", permit_clues, {"CW-NC-12": "fraud"})
	_check(_ids(c).has("likecoat") and not _ids(c).has("samecoat") and str(c["clues"]["likecoat"]).contains("possible match"), "a maybe, not a recognition")
	print("-- side case skipped")
	c = _start("CW-SC-03", permit_clues, {})
	_check(not _ids(c).has("likecoat") and not _ids(c).has("samecoat"), "no coat lead at all")
	print("-- side case filed after the permit")
	c = _start("CW-NC-12", ["notice", "norecord", "paid", "collector"], {"CW-SC-03": "paper"})
	_check(_ids(c).has("samecoat-back"), "watching him on the Market side, you know him from the clerk's counter")
	c = _start("CW-NC-12", ["notice", "norecord", "paid", "collector"], {})
	_check(not _ids(c).has("samecoat-back"), "but not if the permit case isn't filed")
	print("-- The Detour Toll")
	var done := {"CW-SC-03": "paper", "CW-ST-02": "full"}
	c = _start("CW-ST-03", ["toll"], done.merged({"CW-NC-12": "collector"}))
	_check(_ids(c).has("round") and _ids(c).has("watch"), "his old round is a way in; the doorway still is too")
	for s in c["scenes"]:
		if s["id"] == "round": game.play_scene(c, s)
	_check(game.active()["clues"].has("collectors") and not _ids(c).has("watch") and not _ids(c).has("round"), "the round gets you the collectors; no need for the doorway")
	_check(str(c["clues"]["round"]).contains("not proof"), "and a familiar face proves nothing about who sends him")
	c = _start("CW-ST-03", ["toll"], done)
	_check(not _ids(c).has("round") and _ids(c).has("watch"), "without the side case: the doorway, as before")
	print("FAILS ", fails)
	quit(1 if fails else 0)
