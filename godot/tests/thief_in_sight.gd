extends SceneTree
## Mark's play test, 10 Dec: the purse thief vanished while still in sight. When his run ends and you can
## still see him, he must keep going (or stand cornered); "lost" only once he is well out of sight.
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
	game.state["where"] = {"area": "watch-square", "cell": [121, 136]}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._continue()
	for i in 40: await process_frame
	var c = main.city
	c.skip_talk()
	var thief = c._figure("res://assets/people/street-stallholder.webp", Vector2i(128, 160), Vector2(64, 152), 104.0, 56.0)
	thief.position = c.player.position + Vector2(300, 0)
	var outcome := []
	var start: Vector2i = c._near_walkable(c.to_cell(thief.position))
	thief.position = c.to_world(start)
	c.job = {"kind": "chase", "incident": true, "node": thief, "route": [c.to_world(start)], "far": 0.0, "f": {}, "start": 1.5,
		"on_done": func(done: String, _fig): outcome.append(done)}
	for i in 120: await physics_frame
	_check(outcome.is_empty(), "two seconds after his run ran out, still in sight, he is not 'gone'")
	_check(c.job.get("kind", "") == "chase", "the chase is still on")
	# Now stand still while he gets well away: he should be lost in the end.
	for i in 900:
		await physics_frame
		if not outcome.is_empty(): break
	print("  after standing still: ", outcome, " gap ", thief.position.distance_to(c.player.position) if is_instance_valid(thief) else -1.0)
	_check(outcome.is_empty() or outcome[0] == "lost", "if he does get away, it is only once out of sight")
	print("FAILS ", fails)
	quit(1 if fails else 0)
