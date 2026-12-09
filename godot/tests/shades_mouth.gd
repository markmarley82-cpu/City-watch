extends SceneTree
## The mouth of the Shades, twice from the same spot: as the player sees it, and with the ground you can
## walk on tinted green. CELLS="95,256;..." SHOTS_DIR=...
class Marks extends Node2D:
	var city
	func _draw() -> void:
		var here: Vector2i = city.to_cell(city.player.position)
		for dx in range(-40, 41):
			for dy in range(-40, 41):
				var c := here + Vector2i(dx, dy)
				if not city.walkable.has(c):
					continue
				var p: Vector2 = city.to_world(c)
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -13), p + Vector2(27, 0), p + Vector2(0, 13), p + Vector2(-27, 0)]), Color(0.1, 1.0, 0.2, 0.42))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var n := 0
	for spec in OS.get_environment("CELLS").split(";"):
		var xy := spec.split(",")
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = 720.0
		var Districts = load("res://scripts/districts.gd")
		main._open_city("cell:%d,%d" % [int(xy[0]), int(xy[1])])
		for i in 90: await process_frame
		var c = main.city
		c.since_incident = -1e9
		# Something to walk to, so the red dashes are drawn: the far side of whatever is in the way.
		if OS.get_environment("GOTO") != "":
			var here: Vector2i = c.to_cell(c.player.position)
			var best: Array = []
			for off in [Vector2i(-18, 6), Vector2i(-14, 12), Vector2i(-20, 0), Vector2i(-10, 16), Vector2i(-16, -6), Vector2i(12, 14), Vector2i(-24, 8)]:
				var p: Array = c.pathfind(here, c._near_walkable(here + off))
				if p.size() > best.size(): best = p
			c.trail_pts = PackedVector2Array(best)
			c.trail_timer = 1e9
			c.trail.queue_redraw(); c.trail_over.queue_redraw()
			for i in 10: await process_frame
		var open_n := 0
		for t in c.tall:
			if (t[0] as Sprite2D).material != null: open_n += 1
		print("     windows open in ", open_n, " buildings; dashes ", c.trail_pts.size())
		print("spot ", n, ": asked ", spec, " standing at ", c.to_cell(c.player.position), " in ", main.city_area, "; can stand ", c.walkable.has(Vector2i(int(xy[0]), int(xy[1]))))
		for with in [false, true]:
			var m: Node2D = null
			if with:
				m = Marks.new()
				m.city = c
				m.z_index = 4000
				c.add_child(m)
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/mouth-%d-%s.png" % [n, "walk" if with else "plain"])
		n += 1
	game.reset()
	quit()
