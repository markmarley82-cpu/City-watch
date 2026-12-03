extends SceneTree
## Walking a long way across the city: the ground is re-laid around you with no cut and no jump.
func _grab() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	var t0 := Time.get_ticks_msec()
	main._open_city("cell:136,158")
	print("first build ms ", Time.get_ticks_msec() - t0, " parts ", main.city.parts)
	for i in 15: await process_frame
	var dir := OS.get_environment("SHOTS_DIR")
	for round in 3:
		var c = main.city
		c.since_incident = -1e9
		for p in c.people: p["node"].visible = false
		for i in 30: await process_frame
		var before: Image = await _grab()
		var pos: Vector2 = c.player.position
		c.home_pos = pos - Vector2(1600, 0)
		c.cross_cool = 0.0
		var t1 := Time.get_ticks_msec()
		for i in 5:
			await process_frame
			if main.city != c: break
		var ms := Time.get_ticks_msec() - t1
		var n = main.city
		for p in n.people: p["node"].visible = false
		var after: Image = await _grab()
		var a := before.duplicate(); a.resize(192, 108); var b := after.duplicate(); b.resize(192, 108)
		var sum := 0.0
		for y in 108:
			for x in 192:
				var p: Color = a.get_pixel(x, y); var q: Color = b.get_pixel(x, y)
				sum += absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)
		before.save_png("%s/seam-%d-a.png" % [dir, round]); after.save_png("%s/seam-%d-b.png" % [dir, round])
		print("re-laid ", n != c, " ", ms, " ms  parts ", n.parts, "  player moved ", snappedf(n.player.position.distance_to(pos), 0.1), " px  picture change ", snappedf(sum / (192.0 * 108.0 * 3.0), 0.0001))
		# and a real walk on, well past the next hand-over
		var D = load("res://scripts/districts.gd")
		var goal: Vector2i = D.spot_anywhere([Vector2i(115, 245), Vector2i(62, 250), Vector2i(126, 204)][round], 8)
		main.city_area = D.best_for(goal, "")
		main._open_city("cell:%d,%d" % [goal.x, goal.y])
	game.reset()
	quit()
