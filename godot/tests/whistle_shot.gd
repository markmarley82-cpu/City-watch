extends SceneTree
## The whistle: something has started up the street. What on the screen tells you where to go?
var fails := 0
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 600.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	var dir: String = OS.get_environment("SHOTS_DIR")
	if c.incidents == null:
		c.incidents = load("res://scripts/incidents.gd").new(game)
	for type in ["brawl", "cart", "lost"]:
		c.skip_talk()
		c._incident_lapse()
		c.since_incident = -1e9
		for i in 4: await process_frame
		if not game.state.has("incidents"): c.incidents.data()
		game.state["incidents"]["active"] = {"type": type, "stage": "open"}
		c.show_incident()
		for i in 40: await process_frame
		var at: Vector2 = c.to_world(c.incident_spot)
		var sp: Vector2 = c.get_viewport().get_canvas_transform() * at
		var pin: Vector2 = c.get_viewport().get_canvas_transform() * c.job_pin.position if c.job_pin != null else Vector2(-1, -1)
		print(type, ": spot ", int(at.distance_to(c.player.position)), " px away, on screen at ", Vector2i(sp), "; pin visible ", c.job_pin != null and c.job_pin.visible, " at ", Vector2i(pin),
			"; alert '", c.job_label.text if c.job_label != null else "", "' shown ", c.job_label != null and c.job_label.get_parent().visible,
			"; marker ", c.marker.visible, " arrow ", c.arrow.visible, " trail pts ", c.trail_pts.size(), "; stage ", c.incident_stage)
		var end_gap := 1e9
		if c.trail_pts.size() > 0:
			end_gap = (c.trail_pts[c.trail_pts.size() - 1] as Vector2).distance_to(at)
		var tri: Sprite2D = c.job_pin.get_child(0)
		var points_at: float = absf(angle_difference(tri.rotation + PI / 2.0, (sp - Vector2(c.get_viewport_rect().size) / 2.0).angle()))
		var clear: bool = Rect2(Vector2(190, 250), Vector2(c.get_viewport_rect().size) - Vector2(380, 480)).has_point(pin)
		var good: bool = c.job_pin.visible and clear and end_gap < 80.0 and (points_at < 0.2 or tri.rotation == 0.0)
		if not good: fails += 1
		print("   dashes end ", int(end_gap), " px from the trouble; arrow clear of the plates ", clear, "; arrow off its aim by ", snappedf(points_at, 0.01), " rad  -> ", "OK" if good else "WRONG")
		if dir != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/whistle-%s.png" % [dir, type])
	print("WHISTLE ", "PASS" if fails == 0 else "FAIL")
	game.reset()
	quit(fails)
