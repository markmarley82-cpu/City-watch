extends SceneTree
## Every thing a shop sells: it is on some counter, and buying it does what it says.
class FakeFight:
	var who := {"you": {"hp": 30, "max_hp": 30, "hit": Vector2i(3, 5)}, "partner": {"hp": 18, "max_hp": 18, "hit": Vector2i(2, 4)}}
	func get_actor(id: String) -> Dictionary:
		return who[id]

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var W = load("res://scripts/wares.gd")
	var fails := 0
	# Where each thing is sold.
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var sold := {}
	for id in W.SHOPS:
		for it in W.SHOPS[id]:
			sold[it] = int(sold.get(it, 0)) + 1
	var marks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/landmarks.json"))
	for l in marks["landmarks"]:
		if not l.has("door"):
			continue
		var data = main._room_for(str(l["door"]))
		if data == null:
			continue
		var d: Dictionary = (data as Dictionary).duplicate()
		d["door"] = str(l["door"])
		d["name"] = str(l["label"])
		var keeper := false
		for h in d["hotspots"]:
			if h["kind"] == "talk":
				keeper = true
		if keeper:
			for it in W.stock_for(d):
				sold[it] = int(sold.get(it, 0)) + 1
	var city_src := FileAccess.get_file_as_string("res://scripts/city.gd")
	for id in W.ITEMS:
		game.state["kit"] = {}
		game.state["coins"] = 50
		var ok: bool = W.buy(game, id)
		var f := FakeFight.new()
		var what := ""
		W.apply_to_fight(game, f)
		var you: Dictionary = f.who["you"]
		var mate: Dictionary = f.who["partner"]
		if W.FIGHT_FOOD.has(id):
			# The same meal for a human, a dwarf and a troll.
			var got: Array = []
			for look in ["human", "dwarf", "troll"]:
				game.state["recruit"] = {"name": "L", "look": look}
				game.state["kit"] = {id: 1}
				var ff := FakeFight.new()
				W.apply_to_fight(game, ff)
				got.append(int(ff.who["you"]["hp"]) - 30)
				ok = ok and got[-1] == int(W.FIGHT_FOOD[id][got.size() - 1]) and W.count(game, id) == (0 if got[-1] > 0 else 1)
			game.state["recruit"] = {"name": "L", "look": "human"}
			what = "health for human %d, dwarf %d, troll %d" % got
		elif W.ARMOUR.has(id):
			what = "you +%d health every fight, kept" % (int(you["hp"]) - 30)
			ok = ok and int(you["hp"]) == 30 + int(W.ARMOUR[id]) and W.count(game, id) == 1
		elif W.PARTNER_DRINK.has(id):
			what = "partner +%d health, then used up" % (int(mate["hp"]) - 18)
			ok = ok and int(mate["hp"]) == 18 + int(W.PARTNER_DRINK[id]) and W.count(game, id) == 0
		elif id == "truncheon":
			what = "your blows %s, kept" % str(you["hit"])
			ok = ok and you["hit"] == Vector2i(4, 6)
		elif id == "whistle":
			what = "partner +%d health every fight, kept" % (int(mate["hp"]) - 18)
			ok = ok and int(mate["hp"]) == 22
		elif W.REPORT_MERIT.has(id) or id == "charm":
			# File a report with and without it.
			var kase: Dictionary = game.case_by_id("CW-IN-03")
			var paid: Array = []
			for with in [false, true]:
				game.state["completed"] = {}
				game.state["kit"] = {id: 1} if with else {}
				game.accept(kase)
				game.active()["clues"] = ["ring", "copy", "ticket"]
				game.active()["minutes"] = 100.0
				var full = null
				for x in kase["file"]["findings"]:
					if x["id"] == "full":
						full = x
				var r: Dictionary = game.submit(kase, full)
				paid.append([int(r["merit"]), int(r["coins"])])
			what = "report pays merit %d → %d, coins %d → %d" % [paid[0][0], paid[1][0], paid[0][1], paid[1][1]]
			ok = ok and ((paid[1][1] == paid[0][1] + 1) if id == "charm" else (paid[1][0] == paid[0][0] + 1 and W.count(game, id) == 0))
		elif id == "boots" or id == "lantern":
			what = "used by the street code (%s)" % ("faster walking" if id == "boots" else "light at night")
			ok = ok and city_src.contains("_has(\"%s\")" % id)
		else:
			what = "NOTHING"
			ok = false
		if int(sold.get(id, 0)) == 0:
			what += "; NOT SOLD ANYWHERE"
			ok = false
		print(("ok   " if ok else "FAIL ") + str(W.ITEMS[id]["name"]) + ": " + what + "; sold at " + str(sold.get(id, 0)) + " counters")
		if not ok:
			fails += 1
	print("FAILS ", fails)
	game.reset()
	quit()
