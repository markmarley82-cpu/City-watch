extends SceneTree
## The new painted cast everywhere it shows: street, a room, the Drum, sign-up and a fight.
func _save(n: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("cast-" + n + ".png"))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	for i in 5: await process_frame
	main.duty.show_signup()
	await _save("signup")
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 720.0
	game.state["merit"] = 45
	main.duty.closed.emit()
	for i in 6: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 60: await process_frame
	main.city.since_incident = -1e9
	await _save("street")
	main.city.queue_free()
	main.city = null
	for i in 4: await process_frame
	for id in ["drum", "new-smithy", "guild-thieves"]:
		main._open_room(main._room_for(id))
		for i in 30: await process_frame
		await _save("room-" + id)
		main.room.exited.emit()
		for i in 6: await process_frame
	main._open_battle()
	for i in 40: await process_frame
	await _save("fight")
	print("cast shots done")
	game.reset()
	quit()
