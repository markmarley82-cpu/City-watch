extends SceneTree
## The notebook as the player meets it: how big its button is, what each page holds for a case in hand,
## whether the instruction plate covers its tabs, and how you get in and out.
func _shot(n: String) -> void:
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("nb-" + n + ".png"))

func _key(action: String) -> void:
	## Press a key the way the player does: through the input system, one frame down, then up.
	for down in [true, false]:
		var ev := InputEventAction.new()
		ev.action = action
		ev.pressed = down
		Input.parse_input_event(ev)
		await process_frame
		await physics_frame
	for i in 8: await process_frame

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	game.state["merit"] = 45
	game.state["where"] = {"area": "watch-square", "cell": [121, 136]}
	game.state["clock"] = 700.0
	game.save_game()
	main._continue()
	for i in 30: await process_frame
	var c = main.city
	var view: Vector2 = c.get_viewport_rect().size
	var win: Vector2i = DisplayServer.window_get_size()
	print("window ", win, " game view ", view)
	var kase = game.case_by_id("CW-SC-03")
	game.accept(kase)
	for s in kase["scenes"]:
		game.play_scene(kase, s)
	for i in 10: await process_frame
	for k in 6:
		c.skip_talk()
		for i in 6: await process_frame
	print("busy before opening: ", c._busy(), " talking ", c.talking())
	# The button on the street.
	var nb_btn: Control = null
	for n in c.ui.get_child(0).find_children("*", "Button", true, false) + c.ui.get_child(0).find_children("*", "TextureButton", true, false):
		if n.tooltip_text.contains("Notebook") or (n is Button and (n as Button).text.contains("Notebook")):
			nb_btn = n
	var labels: Array = c.ui.get_child(0).find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.contains("Notebook"))
	var lab: Label = labels[0] if not labels.is_empty() else null
	if lab != null:
		var r: Rect2 = lab.get_parent_control().get_global_rect()
		print("notebook button: ", Vector2i(r.size), " at ", Vector2i(r.position), " of a ", Vector2i(view), " view = ", snappedf(100.0 * r.size.x * r.size.y / (view.x * view.y), 0.1), "% of the screen; label '", lab.text, "' font ", lab.get_theme_font_size("font_size"))
	var plate: Control = c.task_label.get_parent()
	print("instruction plate: '", c.task_label.text, "' rect ", Rect2i(plate.get_global_rect()))
	await _shot("street")
	# Open with the key, as a player would.
	for k in 20:
		if not c.talking(): break
		c.skip_talk()
		for i in 10: await process_frame
	await _key("notebook")
	print("N opens it: ", c.book != null and is_instance_valid(c.book))
	if c.book != null:
		var eb: Control = c.enter_button
		print("street prompt showing over the open book: ", eb != null and eb.is_visible_in_tree(), " '", (eb as Button).text if eb is Button else "", "'")
	if c.book == null: c.show_notebook()
	for i in 6: await process_frame
	var covered := 0
	for t in c.book.tab_buttons:
		var b: Control = c.book.tab_buttons[t]
		if plate.visible and plate.modulate.a > 0.05 and plate.get_global_rect().intersects(b.get_global_rect()):
			covered += 1
	print("plate showing with the book open: ", plate.visible and plate.modulate.a > 0.05, "; tabs under it: ", covered, " of ", c.book.tab_buttons.size())
	var first: Control = c.book.tab_buttons["Cases"]
	print("tab 'Cases' rect ", Rect2i(first.get_global_rect()), " font ", first.get_theme_font_size("font_size"))
	for t in ["Cases", "Evidence", "Suspects", "Witnesses", "Timeline"]:
		c.book.show_tab(t)
		await _shot(t.to_lower())
		var words := 0
		for l in c.book.left.find_children("*", "Label", true, false) + c.book.right.find_children("*", "Label", true, false):
			words += (l as Label).text.split(" ").size()
		print("page ", t, ": ", words, " words")
	for k in 20:
		if not c.talking(): break
		c.skip_talk()
		for i in 10: await process_frame
	await _key("notebook")
	print("     after N: book ", c.book != null and is_instance_valid(c.book), "; panel ", c.panel != null and c.panel.visible, "; paper ", c.paper_sheet != null, "; talking ", c.talking())
	print("N closes it and you can walk: ", (c.book == null or not is_instance_valid(c.book)) and not c._busy())
	game.reset()
	quit()
