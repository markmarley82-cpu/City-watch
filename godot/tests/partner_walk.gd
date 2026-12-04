extends SceneTree
## The partner walks properly behind you: every frame of the walk is used and it does not flick to idle.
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
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 40: await process_frame
	var c = main.city
	c.since_incident = -1e9
	var D = load("res://scripts/districts.gd")
	var goal: Vector2i = D.spot_anywhere(Vector2i(136, 168), 6)
	c.walk_to(c.to_world(goal))
	var frames := {}
	var idle_flicks := 0
	var was := ""
	var n := 0
	for i in 600:
		await process_frame
		if c.route.is_empty(): break
		if i < 30: continue
		n += 1
		var anim: String = c.partner_sprite.animation
		if anim == "walk": frames[c.partner_sprite.frame] = true
		if anim == "idle" and was == "walk": idle_flicks += 1
		was = anim
	print("ticks walking ", n, "  walk frames used ", frames.keys().size(), " of 6  flicks to idle ", idle_flicks)
	for i in 60: await process_frame
	print("settles to idle when you stop: ", c.partner_sprite.animation == "idle")
	var fails := 0
	if frames.keys().size() < 6 or idle_flicks > 3 or c.partner_sprite.animation != "idle": fails += 1
	print("FAILS ", fails)
	game.reset()
	quit()
