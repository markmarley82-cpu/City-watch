extends SceneTree
func _initialize() -> void:
	await process_frame
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_room(main._room_for("drum"))
	for i in 20: await process_frame
	var rm = main.room
	rm._walk_to(rm._px(rm.hotspots[1]["stand"]), null)
	for i in 200: await process_frame
	print("drum patrons ok, player at ", rm.player.position, " can stand ", rm.can_stand(rm.player.position))
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("drum.png"))
	quit()
