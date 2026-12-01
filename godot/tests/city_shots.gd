extends SceneTree
## Watch Square: walk out of the Watch House, take screenshots, try a door.

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_city("watch")
	for i in 240: await process_frame
	_save("city-1")
	var cc = main.city
	var nearest = null
	var nd := 1e9
	for p in cc.people:
		var dd: float = p["node"].position.distance_to(cc.player.position)
		if dd < nd: nd = dd; nearest = p
	print("people ", cc.people.size(), " nearest ", nd)
	cc._talk(nearest)
	for i in 30: await process_frame
	_save("city-talk")
	var c = main.city
	print("walkable ", c.walkable.size(), " player cell ", c.to_cell(c.player.position), " can stand ", c.can_stand(c.player.position))
	# Walk towards the smithy.
	var smithy: Vector2i = c._door_cell("new-smithy")
	c.route = c.pathfind(c.to_cell(c.player.position), smithy)
	print("route to smithy ", c.route.size())
	for i in 200: await process_frame
	_save("city-2")
	for i in 400:
		await process_frame
		if c.route.is_empty(): break
	for i in 10: await process_frame
	_save("city-3")
	print("near door ", c.near_door)
	game.reset()
	quit()

func _save(name: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
