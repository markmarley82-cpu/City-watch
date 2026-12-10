extends SceneTree
## Watch Square at dusk (Mark's play test, 10 Dec): an incident's stall stood behind a house and only showed
## when the house went see-through. Every incident spot and its prop must be out in the open.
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
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var c = null
	var covered_any := 0
	var tried := 0
	for start in ["watch-square:121,136", "watch-square:132,150", "watch-square:110,128"]:
		var bits: PackedStringArray = start.split(":")[1].split(",")
		game.state["where"] = {"area": "watch-square", "cell": [int(bits[0]), int(bits[1])]}
		main._continue()
		for i in 40: await process_frame
		c = main.city
		c.skip_talk()
		c.incidents = load("res://scripts/incidents.gd").new(game)
		for type in ["pickpocket", "cart", "hawker", "weights", "neighbours", "singer"]:
			game.state["incidents"] = {"done": tried, "merit": 0, "active": {"type": type, "stage": "open"}, "log": [], "walks": 7}
			c.show_incident()
			tried += 1
			var bad: bool = c._spot_covered(c.to_world(c.incident_spot))
			for n in c.incident_figs:
				if n.has_meta("prop") and c._spot_covered(n.position):
					bad = true
			if bad:
				covered_any += 1
				print("  covered: ", type, " at ", c.incident_spot, " spot ", c._spot_covered(c.to_world(c.incident_spot)), " way ", c.incident_way.size())
			for n in c.incident_figs: n.queue_free()
			c.incident_figs.clear()
	# The check itself must see buildings: somewhere in the square a spot is hidden.
	var seen_hidden := false
	var here: Vector2i = c.to_cell(c.player.position)
	for dx in range(-30, 31, 2):
		for dy in range(-30, 31, 2):
			var cell := here + Vector2i(dx, dy)
			if c.walkable.has(cell) and c._spot_covered(c.to_world(cell)):
				seen_hidden = true
	_check(seen_hidden, "the cover test finds hidden squares behind houses")
	_check(covered_any == 0, "no incident (of %d) is set up behind a house" % tried)
	print("FAILS ", fails)
	quit(1 if fails else 0)
