extends SceneTree
## Story beat 2, The Forged Permit with Cheery: the wax comparison, the driver, Mr Boggis's true licence set
## beside the purse-snatcher's (the key printed backwards), the long-coat man bolting from the clerk's counter,
## and the report that ties the permit and the licence to one forger.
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
	game.state["completed"]["CW-ST-01"] = {"title": "The Licensed Purse", "finding": "nicked", "outcome": "full", "merit": 6, "coins": 1}
	game.state["merit"] = 45
	game.state["rank_seen"] = 1
	game.state["partner"] = "cheery"
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var kase = game.case_by_id("CW-SC-03")
	game.accept(kase)
	game.active()["partner"] = "cheery"
	for sid in ["seal", "clerk"]:
		for s in kase["scenes"]:
			if s["id"] == sid: game.play_scene(kase, s)
	var Compare = load("res://scripts/compare.gd")
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var permit = Compare.open(main.city.ui.get_child(0), game, "permit-147")
	permit.pick("delivery")
	permit.close()
	_check(game.active()["clues"].has("number"), "the wax and number checked against Cheery's permit")
	# Mr Boggis and the true licence.
	var place: Dictionary = game.cases_data["places"]["thieves"]
	main._on_city_door(str(place["door"]), str(place["name"]))
	for i in 12: await process_frame
	var room = main.room
	_check(room != null, "inside the Thieves' Guild registry")
	if room == null:
		quit(1); return
	var talk = null
	for h in room.hotspots:
		if room._case_at(h) != null: talk = h
	_check(talk != null, "Mr Boggis has something for the case")
	room.player.position = room._px(talk["stand"])
	for i in 4: await process_frame
	room._use(talk)
	for i in 4: await process_frame
	_check(game.active()["done"].has("guild") and str(room.dialogue_text.text).contains("printing my members"), "Boggis lays out a true licence")
	var offered := false
	for b in room.shop_box.get_children():
		if b is Button and str(b.text).contains("purse-snatcher"): offered = true
	_check(offered, "you are offered: lay the purse-snatcher's licence beside it")
	var lic = Compare.open(room.ui, game, "licence-thieves")
	lic.pick("number")
	_check(not lic.found, "a wrong pick gives nothing away")
	lic.pick("key")
	_check(lic.found and game.active()["clues"].has("key"), "the key printed backwards: a forgery")
	lic.close()
	room._close_dialogue()
	room.exited.emit()
	for i in 30: await process_frame
	# The long-coat man bolts from the clerk's counter.
	var c = main.city
	c.skip_talk()
	c._case_finale(kase)
	for i in 5: await process_frame
	_check(c.job.get("kind", "") == "chase", "the man in the long coat bolts")
	c.skip_talk()
	(c.job["node"] as Node2D).position = c.player.position + Vector2(900, 0)
	c.job["route"] = [c.player.position + Vector2(1400, 0)]
	c.job["far"] = 3.0
	for i in 10: await physics_frame
	c.skip_talk()
	_check(game.active()["clues"].has("pad"), "lost him, but he left the pad of sealed forms")
	var r: Dictionary = game.submit(kase, kase["file"]["findings"][0])
	_check(r.get("ok", false) and str(kase["file"]["findings"][0]["id"]) == "paper", "Colon: same paper, same feel; Vimes will want these")
	print("FAILS ", fails)
	quit(1 if fails else 0)
