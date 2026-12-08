extends SceneTree
## A street as the player sees it, with the squares you cannot stand on marked red. For checking
## that what looks open is open. AREAS=shades,d06 SHOTS_DIR=...
class Marks extends Node2D:
	var city
	func _draw() -> void:
		var here: Vector2i = city.to_cell(city.player.position)
		for dx in range(-45, 46):
			for dy in range(-45, 46):
				var c := here + Vector2i(dx, dy)
				if city.walkable.has(c):
					continue
				var p: Vector2 = city.to_world(c)
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -12), p + Vector2(24, 0), p + Vector2(0, 12), p + Vector2(-24, 0)]), Color(1, 0.1, 0.1, 0.38))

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
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-index.json"))["areas"]
	for area in OS.get_environment("AREAS").split(","):
		var c: Array = index[area]["centre"]
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = 720.0
		main.city_area = area
		main._open_city("cell:%d,%d" % [int(c[0]), int(c[1])])
		for i in 90: await process_frame
		main.city.since_incident = -1e9
		for with in [false, true]:
			if with:
				var m := Marks.new()
				m.city = main.city
				m.z_index = 4000
				main.city.add_child(m)
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/%s-%s.png" % [area, "marks" if with else "plain"])
	game.reset()
	quit()
