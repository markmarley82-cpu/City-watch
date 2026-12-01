extends SceneTree
## Walk from Watch Square to the city centre and Hide Park and back.
func _walk_to(c, cell: Vector2i) -> void:
	c.route = c.pathfind(c.to_cell(c.player.position), cell)
	for i in 1500:
		await process_frame
		if c.route.is_empty(): break

func _exit(main, to: String) -> void:
	var c = main.city
	var d = c.doors.filter(func(x): return x["id"] == "exit:" + to)[0]
	await _walk_to(c, Vector2i(d["cell"][0], d["cell"][1]))
	for i in 5: await process_frame
	print(main.city_area, " near ", c.near_door["id"] if c.near_door != null else "none")
	c._enter()
	for i in 30: await process_frame

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 20: await process_frame
	await _exit(main, "centre")
	print("now ", main.city_area, " at ", main.city.to_cell(main.city.player.position))
	_save("area-centre")
	await _exit(main, "watch-square")
	print("now ", main.city_area)
	await _exit(main, "hidepark")
	print("now ", main.city_area, " doors ", main.city.doors.size())
	_save("area-hidepark")
	var d = main.city.doors.filter(func(x): return x["id"] == "service:shop:hide-park-north-0004")[0]
	await _walk_to(main.city, Vector2i(d["cell"][0], d["cell"][1]))
	for i in 5: await process_frame
	main.city._enter()
	for i in 20: await process_frame
	print("room ", main.room != null)
	_save("area-stationer")
	main.room.exited.emit()
	for i in 20: await process_frame
	print("back in ", main.city_area, " ", main.city != null)
	game.reset()
	quit()

func _save(n: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(n + ".png"))
