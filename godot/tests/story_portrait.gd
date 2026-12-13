extends SceneTree
## #391/#394: Mark Ledgsay Senior's portrait in James's own shop. "A family portrait" until the story names him.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _titles(main) -> Array:
	main._open_room(main._story_room("lm-shop-stationer"))
	for i in 10: await process_frame
	var t := []
	for h in main.room.hotspots: t.append(str(h["title"]))
	main.room.queue_free()
	main.room = null
	for i in 3: await process_frame
	return t

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var before: Array = await _titles(main)
	_check(before.has("A family portrait") and not before.has("Mark Ledgsay Senior"), "before the end: a family portrait")
	game.state["completed"]["CW-ST-04"] = {"title": "x", "finding": "stopped-early"}
	var stopped: Array = await _titles(main)
	_check(stopped.has("A family portrait") and not stopped.has("Mark Ledgsay Senior"), "stopped early: the story never named him, so neither does the label (#411)")
	game.state["completed"]["CW-ST-04"] = {"title": "x", "finding": "proved"}
	var after: Array = await _titles(main)
	_check(after.has("Mark Ledgsay Senior"), "after the story names him: Mark Ledgsay Senior")
	print("FAILS ", fails)
	quit(1 if fails else 0)
