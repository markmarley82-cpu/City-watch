extends SceneTree
## A dwarf recruit sends a fifth of each pay packet home to the mine; nobody else does.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	var fails := 0
	for look in ["dwarf-recruit", "human", "troll-recruit"]:
		game.reset()
		game.state["recruit"] = {"name": "T", "look": look}
		var cases: Array = game.all_cases()
		var before: int = game.coins()
		var paid := 0
		var home := 0
		for c in cases:
			if paid > 0: break
			for f in c["file"]["findings"]:
				if int(f.get("coins", 0)) >= 3 and f.get("outcome") == "full":
					game.state["active"] = {"id": c["id"], "clues": (f.get("requires", []) as Array).duplicate(), "choices": {}, "notes": [], "minutes": 60}
					var r: Dictionary = game.submit(c, f)
					if r.get("ok", false):
						paid = int(f["coins"]); home = int(r.get("home", 0))
						print(look, ": case pays ", paid, ", purse +", game.coins() - before, ", sent home ", home, ", total home ", game.state.get("sent_home", 0))
						var want := int(round(paid * 0.2)) if look.begins_with("dwarf") else 0
						if home != want or game.coins() - before != paid - want: fails += 1; print("FAIL")
					break
		if paid == 0: fails += 1; print("FAIL could not file a case as ", look)
	game.reset()
	print("FAILS ", fails)
	quit(fails)
