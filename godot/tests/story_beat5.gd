extends SceneTree
## Story beat 5, The Last Night, and the end (docs/STORY-PLAN.md). Run twice: signed the petition and waited
## (proved), refused and stopped it early (not proved). Ledgsay lets slip, or his shop is shut; the long coat's
## lantern into the Shades; the takings book held up to look at; then the Oblong Office and Short Street.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _scene(kase, id) -> Dictionary:
	for s in kase["scenes"]:
		if s["id"] == id: return s
	return {}

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	for run in [["signed", "wait"], ["refused", "stop"], ["refused", "away"], ["signed", "stop"]]:
		print("-- petition ", run[0], ", ", run[1])
		game.reset()
		game.state["recruit"] = {"name": "L", "look": "human"}
		game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
		for id in ["CW-ST-01", "CW-SC-03", "CW-ST-02", "CW-ST-03"]:
			game.state["completed"][id] = {"title": id, "finding": "x", "outcome": "full"}
		game.state["merit"] = 200
		game.state["rank_seen"] = 3
		game.state["story"] = {"petition": run[0]}
		game.state["clock"] = 700.0
		var kase = game.case_by_id("CW-ST-04")
		_check(game.available_cases().has(kase), "The Last Night is on the board after The Detour Toll")
		game.accept(kase)
		var a = game.active()
		game.play_scene(kase, _scene(kase, "spindle"))
		_check(game.scene_open(a, _scene(kase, "slip")) == (run[0] == "signed") and game.scene_open(a, _scene(kase, "shut")) == (run[0] != "signed"),
			"signed: Ledgsay lets it slip; refused: his shop is shut early")
		game.play_scene(kase, _scene(kase, "slip" if run[0] == "signed" else "shut"))
		_check(a["clues"].has("hand"), "an ordinary sample of Mr Ledgsay's hand, signed or refused")
		game.play_scene(kase, _scene(kase, "follow"))
		_check(str(kase["clues"]["followed"]).contains("Lamp money, by order of the Watch") and str(kase["clues"]["book"]).contains("lamp money, by order of the Watch"), "the order in the note is what you watched him do")
		_check(a["clues"].has("followed") and float(game.state["clock"]) >= 1300.0, "you follow the lantern after dark")
		var dec = _scene(kase, "decide-night")
		for o in dec["choice"]["options"]:
			if o["id"] == ("wait" if run[1] == "away" else run[1]): game.choose(kase, dec, o)
		_check(str(game.state["story"].get("ending", "")) == ("stopped" if run[1] == "stop" else "proved"), "your choice is remembered")
		if main.city == null:
			main.city_area = "watch-square"
			main._open_city("watch")
			for i in 30: await process_frame
		var c = main.city
		if run[1] == "wait":
			c.skip_talk()
			c._case_finale(kase)
			for i in 5: await process_frame
			_check(c.job.get("kind", "") == "meet", "he turns for home: step out")
			c.skip_talk()
			(c.job["node"] as Node2D).position = c.player.position + Vector2(30, 0)
			for i in 20: await physics_frame
			_check(a["clues"].has("book") and a["clues"].has("collared3"), "Matthew Ledgsay hands you the book")
			c.skip_talk()
			for i in 100: await process_frame
			_check(c.compare_box != null and is_instance_valid(c.compare_box), "the takings book is held up to look at")
			if OS.get_environment("SHOTS_DIR") != "":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/takings.png")
			if c.compare_box != null and c.compare_box.has_meta("close"):
				(c.compare_box.get_meta("close") as Callable).call()
			for i in 3: await process_frame
			_check(c.compare_box == null and not c._busy(), "and put away again")
		if run[1] == "away":
			a["clues"].append("book")      # he dropped the book and ran: the finale gives it, caught or not
		var want: String = {"wait": "proved", "stop": "stopped-early", "away": "proved-away"}[run[1]]
		var f = kase["file"]["findings"].filter(func(x): return x["id"] == want)[0]
		if run[1] == "wait":
			_check(str(kase["clues"]["book"]).contains("Twopence a door") and str(kase["clues"]["book"]).contains("you saw Mr Ledgsay write tonight"), "the book has James's note, in the hand you already know")
			var away = kase["file"]["findings"].filter(func(x): return x["id"] == "proved-away")
			_check(away.size() == 1 and not away[0]["requires"].has("collared3") and str(away[0]["reply"]).contains("by Tuesday"), "if Matthew gets away, the book still proves it")
		elif run[1] == "stop":
			_check(str(kase["clues"]["stopped"]).contains("last three") and str(f["reply"]).contains("took their names off"), "the last three doors keep their pennies; the Bakers drop the petition")
		var r: Dictionary = game.submit(kase, f)
		_check(r.get("ok", false), "Colon takes the report: %s" % f["id"])
		main._on_city_door("watch", "Watch House")
		for i in 20: await process_frame
		var room = main.room
		_check(room != null and str(room.data["id"]) == "lm-oblong-office", "to the Palace: the Oblong Office")
		if room == null: break
		var talk = null
		for h in room.hotspots:
			if h.get("kind") == "talk": talk = h
		room._use(talk)
		var said := ""
		if OS.get_environment("SHOTS_DIR") != "" and run[1] == "wait":
			for i in 3: await process_frame
			said += str(room.dialogue_text.text) + " "
			room._close_dialogue()
			for i in 15: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/vetinari.png")
		for n in 6:
			for i in 2: await process_frame
			said += str(room.dialogue_text.text) + " "
			room._close_dialogue()
		_check(said.contains("Do sit down") and said.contains("You may go"), "Vetinari: short, dry")
		if run[1] == "away":
			_check(said.contains("somewhere in the Shades") and not said.contains("arrested with"), "got away: not in custody, and Vetinari says so")
		if run[1] != "stop":
			_check(said.contains("He taught us all") and said.contains("father"), "James's one true line, about their father")
		else:
			_check(said.contains("Not proved is not the same as innocent"), "not proved: the city waits")
		_check(said.contains("pennies") and said.contains("no medal"), "Short Street: a trader gets her pennies back, no medal")
		_check(game.state["story"].get("palace", false), "the story is over")
		room.exited.emit()
		for i in 30: await process_frame
	print("-- #403: a save from before the handwriting sample, already past Ledgsay's")
	game.reset()
	game.state["active"] = {"id": "CW-ST-04", "title": "x", "clues": ["spindle", "tonight"], "done": ["spindle", "shut"], "choices": {}}
	game.save_game(); game.load_game()
	_check(game.active()["clues"].has("hand"), "it gets the sample of his hand on loading, so the proof can still be made")
	print("FAILS ", fails)
	quit(1 if fails else 0)
