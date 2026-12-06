extends SceneTree
## The cases that take you into the named buildings: every lead is followed through its door and
## taken up in the room, then the case is filed. Also: every counter with a keeper sells something.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var fails := 0
	var dir: String = OS.get_environment("SHOTS_DIR")
	for kase in game.all_cases():
		if not str(kase["id"]).begins_with("CW-IN-"):
			continue
		if game.active() != null: game.abandon()
		game.accept(kase)
		main.city_area = "watch-square"
		if main.city == null:
			main._open_city("watch")
		for i in 30: await process_frame
		main.city._case_assignment()
		var first := str(main.city.task_label.text)
		var steps := 0
		for turn in 12:
			var lead = null
			for l in game.open_leads(kase, game.active()):
				if not l.has("file"):
					lead = l
					break
			if lead == null:
				break
			var place: Dictionary = game.cases_data["places"][lead["place"]]
			main._on_city_door(str(place["door"]), str(place["name"]))
			for i in 12: await process_frame
			var room = main.room
			if room == null:
				print("  FAIL no room behind ", place["door"])
				fails += 1
				break
			var spot = null
			for h in room.hotspots:
				var waiting = room._case_at(h)
				if waiting != null and waiting["scene"]["id"] == lead["scene"]["id"]:
					spot = h
			if spot == null:
				print("  FAIL ", kase["id"], " ", lead["scene"]["id"], ": no marker for it in ", room.data["id"])
				fails += 1
				room.exited.emit()
				for i in 20: await process_frame
				break
			room.player.position = room._px(spot["stand"])
			for i in 4: await process_frame
			var prompt := str(room.prompt.text)
			var need := str(lead["scene"].get("needs", ""))
			if need != "":
				# Empty-handed first: the lead must stay open and say what it wants.
				game.state["kit"] = {}
				room._use(spot)
				for i in 3: await process_frame
				var stuck: bool = not game.active()["done"].has(lead["scene"]["id"]) and str(room.dialogue_text.text).contains("You need")
				print("  ", kase["id"], " ", lead["scene"]["id"], " needs ", need, ": without it ", "held back ok" if stuck else "FAIL")
				if not stuck:
					fails += 1
				room._close_dialogue()
				game.state["kit"] = {need: 1}
			room._use(spot)
			for i in 3: await process_frame
			if dir != "" and steps == 0:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(dir + "/inside-" + str(kase["id"]) + ".png")
			var done: bool = game.active()["done"].has(lead["scene"]["id"])
			if not done or not prompt.contains(str(lead["label"])):
				print("  FAIL ", kase["id"], " ", lead["scene"]["id"], ": done ", done, " prompt '", prompt, "'")
				fails += 1
			steps += 1
			room._close_dialogue()
			room.exited.emit()
			for i in 30: await process_frame
		var full = null
		for f in kase["file"]["findings"]:
			if f["id"] == "full":
				full = f
		var r: Dictionary = game.submit(kase, full)
		print(kase["id"], " ", kase["title"], ": ", steps, " leads indoors, street says '", first.right(60), "', filed ", r.get("outcome", "REJECTED"))
		if not r.get("ok", false) or not first.contains("go inside"):
			fails += 1
	# A counter with its wares and their pictures; buying one takes the coins.
	if main.city == null:
		main._open_city("watch")
	for i in 30: await process_frame
	game.state["coins"] = 20
	main._on_city_door("landmark:burleigh-and-stronginthearm", "Burleigh & Stronginthearm")
	for i in 12: await process_frame
	for h in main.room.hotspots:
		if h["kind"] == "talk":
			main.room.player.position = main.room._px(h["stand"])
			for i in 4: await process_frame
			main.room._use(h)
	for i in 4: await process_frame
	if dir != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/shop.png")
	var W = load("res://scripts/wares.gd")
	var bought: bool = W.buy(game, "helmet")
	print("shop: stock ", W.stock_for(main.room.data), ", bought a helmet ", bought, ", coins left ", game.coins(), " ", "ok" if bought and game.coins() == 12 else "FAIL")
	if not bought:
		fails += 1
	main.room._close_dialogue()
	main.room.exited.emit()
	for i in 30: await process_frame
	# Every keeper behind a named door has something on the counter.
	var Wares = load("res://scripts/wares.gd")
	var marks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/landmarks.json"))
	var selling := 0
	var bare: Array = []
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
		if not keeper:
			continue
		if Wares.stock_for(d).is_empty():
			bare.append(l["label"])
		else:
			selling += 1
	print("counters with stock: ", selling, "; keepers with nothing to sell: ", bare)
	print("FAILS ", fails)
	game.reset()
	quit()
