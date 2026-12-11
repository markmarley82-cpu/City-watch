extends SceneTree
## (Also run in the Watch House: DUTY=1.)
## Mark could not close the notebook with its Close strap on his PC. Click the strap the way a mouse does
## (through the input system, at the window's own scale) and see that the book shuts, and say what
## control is under the pointer.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	game.state["where"] = {"area": "watch-square", "cell": [121, 136]}
	game.save_game()
	main._continue()
	for i in 30: await process_frame
	var c = main.city
	c.skip_talk()
	if OS.get_environment("DUTY") == "1":
		main._on_city_door("watch", "Watch House")
		for i in 30: await process_frame
		c = main.duty
	var ev := InputEventAction.new()
	ev.action = "notebook"
	if OS.get_environment("DUTY") == "1":
		c.show_notebook()
	else:
		for down in [true, false]:
			ev = InputEventAction.new(); ev.action = "notebook"; ev.pressed = down
			Input.parse_input_event(ev)
			await process_frame
			await physics_frame
	for i in 20: await process_frame
	print("book open ", c.book != null and is_instance_valid(c.book))
	var strap: Control = null
	for n in c.book.find_children("*", "TextureButton", true, false):
		if (n as TextureButton).tooltip_text == "Close the notebook":
			strap = n
	var centre: Vector2 = strap.get_global_rect().get_center()
	var screen: Vector2 = root.get_final_transform() * centre
	print("strap rect ", strap.get_global_rect(), " screen ", screen, " window ", DisplayServer.window_get_size())
	var mv := InputEventMouseMotion.new()
	mv.position = screen; mv.global_position = screen
	Input.parse_input_event(mv)
	for i in 4: await process_frame
	print("under pointer ", root.gui_get_hovered_control(), " ", root.gui_get_hovered_control().get_path() if root.gui_get_hovered_control() else "")
	var hc = root.gui_get_hovered_control()
	if hc and false:
		var lay = hc.get_parent().get_parent()
		print("order ", c.book.get_parent().get_children().map(func(k): return k.get_class()), " book idx ", c.book.get_index())
		print("hovered layer ", lay.layer if lay is CanvasLayer else "-", " book layer ", c.book.get_parent().get_parent().layer, " same ", lay == c.book.get_parent().get_parent(), " kids ", hc.get_children().map(func(k): return k.get_class() + ":" + (k.text if k is Button else "")), " rect ", hc.get_global_rect())
	for down in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT; b.pressed = down
		b.position = screen; b.global_position = screen
		Input.parse_input_event(b)
		for i in 3: await process_frame
	for i in 20: await process_frame
	var shut: bool = c.book == null or not is_instance_valid(c.book) or not c.book.is_inside_tree()
	print(("ok   " if shut else "FAIL ") + "the Close strap shuts the notebook")
	quit(0 if shut else 1)
