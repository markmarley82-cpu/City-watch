extends SceneTree
## Saves screenshots of the menu and a room to user://shots (needs a display).

func _initialize() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	_save("menu")
	var r: Dictionary = main.rooms[0]
	for x in main.rooms:
		if x["id"] == OS.get_environment("ROOM"): r = x
	main._open_room(r)
	for i in 20: await process_frame
	_save("room")
	var room = main.room
	var h = r["hotspots"][r["hotspots"].size() - 1]
	room._walk_to(room._px(h["stand"]), h)
	for i in 400:
		await process_frame
		if room.talking: break
	for i in 5: await process_frame
	_save("talk")
	quit()

func _save(name: String) -> void:
	var img := root.get_texture().get_image()
	var dir := OS.get_environment("SHOTS_DIR") if OS.has_environment("SHOTS_DIR") else OS.get_user_data_dir()
	img.save_png(dir.path_join("godot-" + name + ".png"))
	print("saved ", name, " ", img.get_size())
