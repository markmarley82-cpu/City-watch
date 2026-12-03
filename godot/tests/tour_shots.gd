extends SceneTree
## A look round every district: two screenshots each, for checking by eye.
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
	var D = load("res://scripts/districts.gd")
	var only := OS.get_environment("ONLY")
	for area in D.all():
		if only != "" and not only.split(",").has(area): continue
		var cells: Array = D.walk_of(area).keys()
		for k in 2:
			var c: Vector2i = D.centre(area) if k == 0 else cells[(cells.size() * 2) / 3]
			main.city_area = area
			main._open_city("cell:%d,%d" % [c.x, c.y])
			for i in 25: await process_frame
			main.city.minimap.get_parent().visible = false
			for i in 3: await process_frame
			root.get_texture().get_image().save_png("/home/claude/qa/tour/%s-%d.png" % [area, k])
	game.reset()
	quit()
