extends SceneTree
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
	main.duty.signup_name = "Lindsay"
	main.duty.show_oath()
	for i in 8: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("oath.png"))
	main.duty._sign()
	for i in 8: await process_frame
	print("signed ", game.state["recruit"], " on the street ", main.city != null, " talking ", main.city != null and main.city.talking())
	quit()
