extends SceneTree
## Sign-up with the look picker, then a troll and a dwarf in a fight and a shop.

var main

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	var duty = main.duty
	duty._select_look("troll")
	duty.name_edit.text = "Lindsay"
	await _save("signup")
	duty._sign()
	print("look saved: ", game.state["recruit"])
	main.duty.get_parent().queue_free()
	main._open_battle()
	for i in 40: await process_frame
	await _save("signup-troll-fight")
	for c in main.get_children():
		if c is CanvasLayer: c.queue_free()
	game.state["recruit"]["look"] = "dwarf"
	var room = load("res://scripts/room.gd").new()
	root.add_child(room)
	room.build(main.rooms[0])
	await _save("signup-dwarf-shop")
	game.reset()
	quit()

func _save(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
