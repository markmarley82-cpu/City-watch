extends SceneTree
## Story beat 2 opens (docs/STORY-PLAN.md): reaching Lance-Constable, the Watch House sends you up to Vimes's
## office; he shows you the permit (and you lay the thief's licence beside it), promotes you, and gives you
## The Forged Permit with Sergeant Littlebottom. SHOTS_DIR set: pictures of the office and the scene.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _shot(n: String) -> void:
	if OS.get_environment("SHOTS_DIR") == "": return
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/vimes-" + n + ".png")

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["merit"] = 45
	game.state["completed"]["CW-ST-01"] = {"title": "The Licensed Purse", "finding": "nicked", "outcome": "full", "merit": 6, "coins": 1}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	main._on_city_door("watch", "Watch House")
	for i in 20: await process_frame
	var r = main.room
	_check(r != null and str(r.data["id"]) == "lm-vimes-office", "the Watch House sends you up to Vimes's office")
	if r == null:
		quit(1); return
	await _shot("office")
	var talk = null
	for h in r.hotspots:
		if h.get("kind") == "talk": talk = h
	r.player.position = r._px(talk["stand"])
	for i in 4: await process_frame
	r._use(talk)
	for i in 4: await process_frame
	_check(str(r.dialogue_text.text).contains("What do you make of it"), "Vimes shows you the permit")
	await _shot("permit")
	r._close_dialogue()
	_check(str(r.dialogue_text.text).contains("Same paper"), "you lay the thief's licence beside it")
	r._close_dialogue()
	_check(str(r.dialogue_text.text).contains("Lance-Constable") and str(r.dialogue_text.text).contains("Littlebottom"), "he makes you Lance-Constable and gives you Cheery")
	await _shot("promoted")
	r._close_dialogue()
	_check(int(game.state["rank_seen"]) == 1 and game.partner() == "cheery", "rank seen, partner Cheery")
	_check(game.active() != null and str(game.active()["id"]) == "CW-SC-03", "The Forged Permit is your case")
	r._close_dialogue()
	r._use(talk)
	for i in 4: await process_frame
	_check(int(game.state["rank_seen"]) == 1 and not str(r.dialogue_text.text).contains("What do you make of it"), "talk again: no second promotion")
	r._close_dialogue()
	print("FAILS ", fails)
	quit(1 if fails else 0)
