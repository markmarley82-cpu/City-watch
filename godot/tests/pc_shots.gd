extends SceneTree
## PC polish: title with Continue, slots, settings, controls, hover, notebook, map.
var main
func _save(n: String) -> void:
	for i in 4: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("pc-" + n + ".png"))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	var audio = root.get_node("Audio")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	await _save("title-new")
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	game.state["merit"] = 45
	game.state["where"] = {"area": "centre", "cell": [118, 210]}
	game.state["clock"] = 700.0
	game.save_game()
	main._show_title()
	await _save("title-continue")
	main._show_slots(false)
	await _save("slots")
	main._show_settings()
	await _save("settings")
	main._show_controls()
	await _save("controls")
	audio.rebind("interact", KEY_F)
	print("interact now ", audio.keys["interact"], " hint ", audio.hint())
	audio.rebind("move_up", KEY_F)
	print("after clash: up ", audio.keys["move_up"], " interact ", audio.keys["interact"])
	audio.reset_keys()
	main._continue()
	for i in 30: await process_frame
	var c = main.city
	print("continued in ", main.city_area, " at ", c.to_cell(c.player.position))
	game.accept(game.case_by_id("CW-SC-03"))
	# Point at the nearest door.
	var d: Dictionary = c.doors[0]
	var best := 1e9
	for x in c.doors:
		var dist: float = c.to_world(Vector2i(x["cell"][0], x["cell"][1])).distance_to(c.player.position)
		if dist < best:
			best = dist
			d = x
	var screen: Vector2 = c.get_viewport().get_canvas_transform() * c.to_world(Vector2i(d["cell"][0], d["cell"][1]))
	var want: Vector2 = c.to_world(Vector2i(d["cell"][0], d["cell"][1]))
	c.fake_mouse = want
	for i in 6: await process_frame
	print("mouse ", c.get_global_mouse_position(), " want ", c.to_world(Vector2i(d["cell"][0], d["cell"][1])), " ctrl ", c.get_viewport().gui_get_hovered_control())
	print("hover ", c.hover.get("kind", "none"), " ", c.hover_label.text, " door ", d["name"])
	await _save("hover")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = root.get_final_transform() * screen
	click.global_position = click.position
	c._unhandled_input(click)
	print("pending ", c.pending != null, " route ", c.route.size())
	c.pending = null
	c.route.clear()
	c.show_notebook()
	await _save("notebook")
	c._close_info()
	c.show_map()
	await _save("map")
	c.show_directory()
	await _save("directory")
	c.dest = {"area": "shades", "cell": Vector2i(62, 250), "name": "Market Hall"}
	c._close_info()
	for i in 40: await process_frame
	print("guide: ", c.task_label.text, " trail ", c.trail_pts.size())
	await _save("trail")
	c.show_map(true)
	await _save("citymap")
	c.dest = {}
	c._close_info()
	c.travel.emit("east")
	for i in 30: await process_frame
	c = main.city
	print("travelled to ", main.city_area, " standing ok ", c.walkable.has(c.to_cell(c.player.position)), " near exit ", c.near_door["id"] if c.near_door != null else "none")
	c._close_info()
	c.save_where()
	print("where ", game.state["where"])
	game.reset()
	quit()
