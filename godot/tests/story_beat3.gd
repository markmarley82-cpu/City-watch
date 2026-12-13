extends SceneTree
## Story beat 3 (docs/STORY-PLAN.md): at Constable Vimes lays out the papers, gives you The Back Room and your
## own choice of partner; the clerk confesses the Tuesday pads; the engraver lets his back room; Mr Ledgsay calls
## the permit a forgery and asks you to sign his petition; the young printer (Mark) is arrested with the plates.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _talk_in(main, game, place_key: String) -> String:
	var place: Dictionary = game.cases_data["places"][place_key]
	main._on_city_door(str(place["door"]), str(place["name"]))
	for i in 12: await process_frame
	var room = main.room
	if room == null: return "no room"
	var said := ""
	for h in room.hotspots:
		if room._case_at(h) != null:
			room.player.position = room._px(h["stand"])
			for i in 4: await process_frame
			room._use(h)
			for i in 3: await process_frame
			said = str(room.dialogue_text.text)
			var sign = null      # a choice: sign Mr Ledgsay's petition
			for b in room.shop_box.get_children():
				if b is Button and str(b.text).begins_with("Sign"):
					sign = b
			if sign != null:
				sign.pressed.emit()
				for i in 3: await process_frame
				said += " " + str(room.dialogue_text.text)
			break
	room._close_dialogue()
	room.exited.emit()
	for i in 30: await process_frame
	return said

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	for id in ["CW-ST-01", "CW-SC-03"]:
		game.state["completed"][id] = {"title": id, "finding": "paper" if id == "CW-SC-03" else "x", "outcome": "full", "merit": 6, "coins": 1}
	game.state["merit"] = 110
	game.state["rank_seen"] = 1
	game.state["partner"] = "cheery"
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	_check(game.available_cases().any(func(c): return c["id"] == "CW-ST-02"), "The Back Room is on the board after The Forged Permit, at Constable")
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	main._on_city_door("watch", "Watch House")
	for i in 20: await process_frame
	var r = main.room
	_check(r != null and str(r.data["id"]) == "lm-vimes-office", "promoted to Constable: up to Vimes's office")
	if r == null:
		quit(1); return
	var talk = null
	for h in r.hotspots:
		if h.get("kind") == "talk": talk = h
	r._use(talk)
	for i in 3: await process_frame
	_check(str(r.dialogue_text.text).contains("Same paper, same hand"), "he has your papers laid out in a row")
	r._close_dialogue()
	_check(str(r.dialogue_text.text).contains("Find the press") and str(r.dialogue_text.text).contains("take who you like"), "find the press; choose your own partner")
	r._close_dialogue()
	_check(int(game.state["rank_seen"]) == 2 and game.active() != null and str(game.active()["id"]) == "CW-ST-02", "Constable, and The Back Room is your case")
	r._close_dialogue()
	for i in 20: await process_frame
	_check(main.duty != null and main.room == null, "downstairs at the duty desk to choose your partner")
	if main.duty != null:
		main.duty.closed.emit()
	for i in 30: await process_frame
	if main.city == null:
		main._open_city("watch")
		for i in 30: await process_frame
	var kase = game.case_by_id("CW-ST-02")
	var said: String = await _talk_in(main, game, "archives")
	_check(game.active()["clues"].has("tuesday") and said.contains("Every Tuesday"), "the clerk owns up to the Tuesday pads")
	said = await _talk_in(main, game, "in-stationer")
	_check(game.active()["clues"].has("petition") and said.contains("seal office"), "Mr Ledgsay calls it a forgery and wants your name on his petition")
	_check(str(game.state.get("story", {}).get("petition", "")) == "signed" and said.contains("understands paper"), "you sign; he beams: a copper who understands paper")
	said = await _talk_in(main, game, "in-engraver")
	_check(game.active()["clues"].has("backroom") and said.contains("back room"), "the engraver lets his back room")
	# Into the engraver's again: he shows you through to the back room, where Mark is at the press (#390).
	main.city.skip_talk()
	main._on_city_door("landmark:holofernes-engraver", "Engraver")
	for i in 20: await process_frame
	var front = main.room
	var talk2 = null
	if front != null:
		for h in front.hotspots:
			if h.get("kind") == "talk": talk2 = h
	var go = front._case_at(talk2) if front != null and talk2 != null else null
	_check(go != null and go.has("go") and str(go["scene"]["label"]).contains("back room"), "the engraver's talk mark says: go through to the back room")
	if front != null and talk2 != null:
		front._use(talk2)
	for i in 20: await process_frame
	var back = main.room
	_check(back != null and str(back.data["id"]) == "lm-engraver-back" and str(back.data["npc"]["actorId"]).contains("mark-ledgsay"), "through to the back room: the young printer at his press")
	if back == null:
		quit(1); return
	var talk3 = null
	for h in back.hotspots:
		if h.get("kind") == "talk": talk3 = h
	back._use(talk3)
	for i in 3: await process_frame
	_check(str(back.dialogue_text.text).contains("It won’t stop with me") and back.dialogue_face.visible, "he gives his name as Mark, and nothing else")
	_check(game.active()["clues"].has("forger") and game.active()["clues"].has("plates"), "arrested, with the plates")
	back._close_dialogue()
	back.exited.emit()
	for i in 40: await process_frame
	_check(main.room == null and main.city != null, "and out on Holofernes Street again")
	var c = main.city
	var res: Dictionary = game.submit(kase, kase["file"]["findings"][0])
	_check(res.get("ok", false) and str(kase["file"]["findings"][0]["reply"]).contains("not finished"), "Colon: the press is stopped, but it's not finished")
	# Passing Mr Ledgsay's shop afterwards: a word at his door, as an old friend (you signed), once.
	c.skip_talk()
	game.state["completed"]["CW-SC-03"] = {"title": "x", "finding": "paper"}
	var pl = game.cases_data["places"]["in-stationer"]["at"]
	c.player.position = c.to_world(Vector2i(int(pl[0]), int(pl[1]) + 2))
	var words := []
	for n in 2:
		for i in 25: await process_frame
		words.append(str(c.talk_text()) if c.has_method("talk_text") else str(c.talking()))
		c.skip_talk()
	var st: Dictionary = game.state.get("story", {})
	_check(st.get("said-ledgsay-permits", false) and st.get("said-ledgsay-printer", false), "Mr Ledgsay has a word at his door, both times")
	for i in 60: await process_frame
	_check(not c.talking(), "and only once each")
	print("FAILS ", fails)
	quit(1 if fails else 0)
