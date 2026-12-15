extends SceneTree
## Walks the beat through every street incident and choice, and checks the papers pick them up.

var fails := 0

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var Inc = load("res://scripts/incidents.gd")
	var inc = Inc.new(game)
	var News = load("res://scripts/news.gd")
	var news = News.new(game)
	var picks := {"pickpocket": ["shout", "fight-won", "fight-lost"], "brawl": ["talk", "fight-won"], "cart": ["push", "ticket"], "lost": ["shawl", "house"]}
	var expected_merit := 0
	var seen := {}
	var prev := ""
	var leads := 0
	for round in 6:
		var night := round % 2 == 1
		for n in Inc.ORDER.size():
			var r: Dictionary = inc.walk(night)
			while not r["found"]:
				r = inc.walk(night)
			var type: String = inc.active()["type"]
			seen[type] = true
			if type == prev:
				_fail("the same kind twice running: " + type)
			prev = type
			if Inc.TYPES[type].get("lead", false):
				leads += 1
			if (night and Inc.DAY_ONLY.has(type)) or (not night and Inc.NIGHT_ONLY.has(type)):
				_fail(type + " at the wrong time of day")
			var list: Array = picks.get(type, Inc.TYPES[type]["options"].map(func(o): return o[0]))
			var choice: String = list[round % list.size()]
			if choice.begins_with("fight"):
				var res: Dictionary = inc.choose("grab" if type == "pickpocket" else "break")
				if not res.has("fight"): _fail(type + " fight not started")
				res = inc.fight_over("won" if choice == "fight-won" else "lost")
				expected_merit += 3 if choice == "fight-won" else 0
			else:
				var res2: Dictionary = inc.choose(choice)
				if res2.get("text", "") == "": _fail("no result text for " + choice)
				expected_merit += Inc.OUTCOMES[choice][0]
			if choice == "pie":
				continue
			for paper in ["times", "inquirer"]:
				var e: Dictionary = news.edition(paper)
				var on_page: bool = not e["brief"].is_empty() or [e["lead"], e["second"], e["side"]].any(func(x): return x.get("watch", false))
				if not on_page: _fail("not in the %s after %s/%s" % [paper, type, choice])
	for type in Inc.ORDER:
		if not seen.has(type): _fail("never met " + type)
	for type in Inc.TYPES:
		for o in Inc.TYPES[type]["options"]:
			if not Inc.OUTCOMES.has(o[0]) and not o[0] in ["grab", "break"]: _fail("no outcome for " + o[0])
	if leads == 0: _fail("no second step ever came up")
	print("second steps met: ", leads, "  kinds met: ", seen.size(), " of ", Inc.TYPES.size())
	if game.merit() != expected_merit:
		_fail("merit %d, expected %d" % [game.merit(), expected_merit])
	print("merit ", game.merit(), "  brief: ", news.edition("inquirer")["brief"].map(func(x): return x["brief"]))
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)

func _fail(t: String) -> void:
	fails += 1
	print("FAIL ", t)
