extends SceneTree
## Music starts on the title screen, changes for a fight, settings screen screenshot.

func _initialize() -> void:
	await process_frame
	root.get_node("Game").save_path = "user://test-save.json"
	var audio = root.get_node("Audio")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	print("title track ", audio._track, " playing ", audio._players[audio._active].playing)
	audio.scene("pursuit")
	for i in 5: await process_frame
	print("fight track ", audio._track)
	audio.play("club")
	main._show_settings()
	for i in 8: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("settings.png"))
	quit()
