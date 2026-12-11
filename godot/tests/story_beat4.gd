extends SceneTree
## Story beat 4, The Detour Toll (docs/STORY-PLAN.md): at Corporal Vimes sends you after anyone charging for his
## free detour; the carter's sharp-sealed ticket; watching the toll from a doorway (the long coat takes the bag);
## Mr Ledgsay comes to "help"; the collector fights and is collared; Colon: follow the long coat next time.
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
	for id in ["CW-ST-01", "CW-SC-03", "CW-ST-02"]:
		game.state["completed"][id] = {"title": id, "finding": "x", "outcome": "full", "merit": 6, "coins": 1}
	game.state["merit"] = 41
	game.state["rank_seen"] = 2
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
	_check(r != null and str(r.data["id"]) == "lm-vimes-office", "promoted to Corporal: up to Vimes's office")
	if r == null:
		quit(1); return
	var talk = null
	for h in r.hotspots:
		if h.get("kind") == "talk": talk = h
	r._use(talk)
	for i in 3: await process_frame
	_check(str(r.dialogue_text.text).contains("Two stripes"), "“Corporal. Two stripes.”")
	r._close_dialogue()
	_check(str(r.dialogue_text.text).contains("old Ledgsay’s style") and str(r.dialogue_text.text).contains("Before your time"), "Vimes remembers old Ledgsay, the seal-cutter")
	r._close_dialogue()
	_check(str(r.dialogue_text.text).contains("Short Street") and str(r.dialogue_text.text).contains("I want to know who"), "the free detour, and who charges for it")
	r._close_dialogue()
	_check(int(game.state["rank_seen"]) == 3 and game.active() != null and str(game.active()["id"]) == "CW-ST-03", "Corporal, and The Detour Toll is your case")
	r._close_dialogue()
	r.exited.emit()
	for i in 30: await process_frame
	var kase = game.case_by_id("CW-ST-03")
	for s in kase["scenes"]:
		game.play_scene(kase, s)
	_check(game.active()["clues"].has("toll") and game.active()["clues"].has("collectors") and game.active()["clues"].has("sharp"), "the ticket, the doorway watch, and Ledgsay's help")
	var c = main.city
	c.skip_talk()
	c._case_finale(kase)
	for i in 5: await process_frame
	_check(c.job.get("kind", "") == "meet", "you walk up to the trestle")
	c.skip_talk()
	(c.job["node"] as Node2D).position = c.player.position + Vector2(30, 0)
	for i in 20: await physics_frame
	_check(c.case_fight != null, "the collector rolls up his sleeves: a fight")
	c.after_fight("thief", "won")
	for i in 5: await process_frame
	_check(game.active()["clues"].has("tickets") and game.active()["clues"].has("collared2"), "collared, with the satchel of sharp-sealed tickets")
	var res: Dictionary = game.submit(kase, kase["file"]["findings"][0])
	_check(res.get("ok", false) and str(kase["file"]["findings"][0]["reply"]).contains("followed"), "Colon: next time the long coat goes collecting, follow him")
	print("FAILS ", fails)
	quit(1 if fails else 0)
