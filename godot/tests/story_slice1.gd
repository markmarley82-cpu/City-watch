extends SceneTree
## Story beat 1, The Licensed Purse (docs/STORY-PLAN.md): first in Colon's list; Mr Ledgsay gives you a pencil at
## his counter; the stallholder's word starts the chase; run down, the lad fights; collared, his Guild licence
## is in your notebook; Colon takes the report. Also: lost, you still pick up the licence.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var kase = game.all_cases()[0]
	_check(str(kase["id"]) == "CW-ST-01", "the story case is first in Colon's list")
	for run in ["caught", "lost"]:
		game.state["kit"] = {}
		if game.active() != null: game.abandon()
		game.state["completed"].erase(str(kase["id"]))
		game.accept(kase)
		main.city_area = "watch-square"
		if main.city == null: main._open_city("watch")
		for i in 30: await process_frame
		# The pencil, at Mr Ledgsay's counter.
		var place: Dictionary = game.cases_data["places"]["in-stationer"]
		main._on_city_door(str(place["door"]), str(place["name"]))
		for i in 12: await process_frame
		var room = main.room
		_check(room != null and room.data.get("npc", {}).get("name", "") == "Mr Ledgsay", "inside, Mr Ledgsay at his counter (%s)" % (str(room.data.get("npc", {}).get("name", "")) if room != null else "no room"))
		if room == null: break
		for h in room.hotspots:
			if h.get("kind") == "talk":
				room.player.position = room._px(h["stand"])
				for i in 4: await process_frame
				room._use(h)
		for i in 4: await process_frame
		_check(game.active()["done"].has("pencil") and int(game.state.get("kit", {}).get("pencil", 0)) == 1, "Mr Ledgsay gave you a pencil, on your belt")
		_check(str(room.dialogue_text.text).contains("sharp pencil"), "he says so: “A copper wants a sharp pencil.”")
		if OS.get_environment("SHOTS_DIR") != "" and run == "caught":
			for i in 20: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/ledgsay.png")
		room._close_dialogue()
		room.exited.emit()
		for i in 30: await process_frame
		# The stallholder.
		place = game.cases_data["places"]["market"]
		main._on_city_door(str(place["door"]), str(place["name"]))
		for i in 12: await process_frame
		room = main.room
		for h in room.hotspots:
			if room._case_at(h) != null:
				room.player.position = room._px(h["stand"])
				for i in 4: await process_frame
				room._use(h)
				break
		for i in 4: await process_frame
		_check(game.active()["clues"].has("seen"), "the stallholder describes the lad in the red cap")
		room._close_dialogue()
		room.exited.emit()
		for i in 30: await process_frame
		var c = main.city
		c.skip_talk()
		c._case_finale(kase)
		for i in 5: await process_frame
		_check(c.job.get("kind", "") in ["chase", "meet"], "the lad shows up and bolts (%s)" % c.job.get("kind", ""))
		c.skip_talk()
		if run == "caught":
			(c.job["node"] as Node2D).position = c.player.position + Vector2(20, 0)
			c.job["head"] = 99.0
			for i in 10: await physics_frame
			_check(c.case_fight != null, "run down, he puts his fists up: a fight")
			for x in main.get_children():
				if x is CanvasLayer:
					for d in x.get_children():
						if d.has_method("_pick_target"): d.queue_free()
			c.after_fight("thief", "won")
			for i in 5: await process_frame
			_check(game.active()["clues"].has("licence") and game.active()["clues"].has("collared"), "collared, and his Guild licence is in your notebook")
			var nicked = kase["file"]["findings"][0]
			var r: Dictionary = game.submit(kase, nicked)
			_check(r.get("ok", false) and r.get("outcome", "") == "full", "Colon takes the report: collared, licence kept")
		else:
			(c.job["node"] as Node2D).position = c.player.position + Vector2(900, 0)
			c.job["route"] = [c.player.position + Vector2(1400, 0)]
			c.job["far"] = 3.0      # out of sight long enough
			for i in 10: await physics_frame
			c.skip_talk()
			_check(game.active()["clues"].has("licence") and not game.active()["clues"].has("collared"), "lost him, but picked up the licence he dropped")
			var r: Dictionary = game.submit(kase, kase["file"]["findings"][1])
			_check(r.get("ok", false) and r.get("outcome", "") == "partial", "Colon takes the report: got away, licence kept")
		c.skip_talk()
		for i in 5: await process_frame
	print("FAILS ", fails)
	quit(1 if fails else 0)
