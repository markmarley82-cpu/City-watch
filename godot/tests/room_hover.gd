extends SceneTree
## Mark's play test, 13 Dec: no tips when he hovered things in Ledgsay's shop. The thing itself counts now,
## not just the floor in front of it; the portrait's tip is on its frame (#411).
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
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_room(main._story_room("lm-shop-stationer"))
	for i in 10: await process_frame
	var r = main.room
	var portrait = null
	for h in r.hotspots:
		if str(h["title"]) == "A family portrait": portrait = h
	var frame: Vector2 = r._px([1270.0 / 2048.0, 399.0 / 1280.0])
	_check(portrait != null and r._hotspot_gap(frame, portrait) < 50.0, "over the frame itself: the portrait's tip")
	var found := 0
	for h in r.hotspots:
		if h.get("kind") != "examine" or h == portrait: continue
		var above: Vector2 = r._px(h["stand"]) + Vector2(0, -r.human_height * 0.8)
		if r._hotspot_gap(above, h) < 50.0: found += 1
	_check(found >= 4, "over each thing in the shop, above where you'd stand (%d)" % found)
	print("FAILS ", fails)
	quit(1 if fails else 0)
