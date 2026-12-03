extends SceneTree
## Lighting samples: the old night, lamp light, and each extra on top.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var City = load("res://scripts/city.gd")
	City.auto_weather = false
	var Room = load("res://scripts/room.gd")
	var base := {"shadows": false, "bloom": 0.0, "fog": 0.0, "rain": 0.0, "depth": 0.0, "ambient": Color(0.2, 0.24, 0.42)}
	var sets := [["0-old", null], ["1-lamps", {}], ["2-shadows", {"shadows": true}], ["3-bloom", {"bloom": 0.3}],
		["4-fog", {"fog": 0.7, "bloom": 0.5}], ["5-rain", {"rain": 1.0, "bloom": 0.6, "ambient": Color(0.16, 0.2, 0.34)}],
		["6-moon", {"ambient": Color(0.34, 0.42, 0.62)}], ["7-dark", {"ambient": Color(0.08, 0.1, 0.2), "bloom": 0.7}],
		["8-depth", {"depth": 1.0}], ["9-all", {"shadows": true, "bloom": 0.8, "fog": 0.35, "depth": 0.7}]]
	var only := OS.get_environment("ONLY")
	for st in sets:
		if only != "" and not only.contains(st[0].left(1)):
			continue
		City.fancy_light = st[1] != null
		City.fx = base.duplicate()
		if st[1] != null:
			for k in st[1]:
				City.fx[k] = st[1][k]
		game.state["clock"] = 23.0 * 60
		game.state["kit"] = {"lantern": 1}
		main.city_area = "watch-square"
		main._open_city("watch")
		for i in 12: await process_frame
		var c = main.city
		c.since_incident = -1e9
		c.walked = 0.0
		c.walk_to(c.to_world(Vector2i(124, 139)))
		for i in 150: await process_frame
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("fx-%s.png" % st[0]))
	if main.city != null:
		main.city.queue_free()
		main.city = null
	for i in 5: await process_frame
	for mode in ([false, true] if only == "" or only == "r" else []):
		Room.fancy_light = mode
		for id in ["landmark-drum", "street-smithy", "landmark-temple"]:
			for r in main.rooms:
				if r["id"] == id:
					main._open_room(r)
			for i in 40: await process_frame
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("room-%s-%s.png" % [id, "after" if mode else "before"]))
			main.room.exited.emit()
			for i in 5: await process_frame
	Room.fancy_light = false
	game.reset()
	quit()
