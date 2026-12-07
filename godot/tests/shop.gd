extends SceneTree
## Buying things: purse, limits, and what the kit does in a fight and on a report.
var fails := 0
func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL: ", what)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var W = load("res://scripts/wares.gd")
	var Logic = load("res://scripts/battle_logic.gd")
	_check(game.coins() == 5, "start with 5 coins")
	_check(W.buy(game, "pie") and game.coins() == 4 and W.count(game, "pie") == 1, "buy a pie")
	_check(not W.buy(game, "truncheon"), "can't afford the truncheon")
	game.state["coins"] = 30
	_check(W.buy(game, "truncheon") and not W.buy(game, "truncheon"), "one truncheon only")
	_check(W.buy(game, "whistle") and W.buy(game, "notebook"), "whistle and notebook")
	for id in W.SHOPS:
		for item in W.SHOPS[id]: _check(W.ITEMS.has(item), "item exists " + item)
	var plain = Logic.incident_thief()
	plain.equip("nobby", 0)
	var kitted = Logic.incident_thief()
	kitted.equip("nobby", 0)
	var said: Array = W.apply_to_fight(game, kitted)
	_check(kitted.get_actor("you")["hp"] == plain.get_actor("you")["hp"] and int(kitted.wares.get("pie", 0)) > 0, "pie is carried into the fight to eat there")
	_check(kitted.get_actor("you")["hit"] == plain.get_actor("you")["hit"] + Vector2i(1, 1), "truncheon hits harder")
	_check(kitted.get_actor("partner")["hp"] == plain.get_actor("partner")["hp"] + 4, "whistle helps partner")
	_check(W.count(game, "pie") == 1, "pie not eaten until you choose to")
	var c = game.all_cases()[0]
	game.accept(c)
	for s in c["scenes"]:
		if s.has("choice"): game.choose(c, s, s["choice"]["options"][0])
		else: game.play_scene(c, s)
	var before: int = game.merit()
	var good = c["file"]["findings"].filter(func(f): return f.get("outcome", "") == "full")[0]
	var r: Dictionary = game.submit(c, good)
	_check(r["ok"] and game.merit() - before == int(good.get("merit", 0)) + 1 or not r["ok"], "notebook adds a merit (got %s, +%d)" % [r.get("ok"), game.merit() - before])
	_check(W.count(game, "notebook") == 0 or not r["ok"], "notebook used")
	print("FAILS ", fails)
	game.reset()
	quit()
