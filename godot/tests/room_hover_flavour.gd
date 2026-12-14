extends SceneTree
## Run in the game: godot --resolution 1280x720 --script res://tests/room_hover_flavour.gd
var fails := 0

func check(value: bool, label: String) -> void:
	if not value:
		fails += 1
		print("FAIL: ", label)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://room-hover-test.json"
	game.reset()
	game.state["recruit"] = {"name": "Room test", "look": "human"}
	game.state["clock"] = 720.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var room_data: Dictionary = main.rooms.filter(func(r): return r["id"] == "lm-shop-cobbler")[0]
	main._open_room(room_data)
	await process_frame
	var rm = main.room
	rm.set_process(false)
	var spot: Dictionary = rm.hotspots.filter(func(h): return h["kind"] == "examine")[0]
	var talk: Dictionary = rm.hotspots.filter(func(h): return h["kind"] == "talk")[0]
	check(not rm.markers[spot["id"]].visible, "ordinary triangle hidden")
	check(rm.markers[talk["id"]].visible, "keeper's marker stays")
	var at: Vector2 = rm._px(spot["stand"]) - Vector2(0, rm.human_height * 0.2)
	rm._tick_hover(0.01, at, Vector2(200, 250))
	rm._tick_hover(0.99, at, Vector2(200, 250))
	check(not rm._hover_tip.visible, "no tip before delay")
	rm._tick_hover(0.02, at, Vector2(200, 250))
	check(rm._hover_tip.visible and rm._hover_title.text == spot["title"], "title and flavour appear on hover")
	await process_frame
	rm._tick_hover(0.01, at, root.get_visible_rect().size - Vector2.ONE)
	check(root.get_visible_rect().encloses(rm._hover_tip.get_global_rect()), "tip clamps to viewport")
	check(rm._hover_body.text == str(spot["text"]).strip_edges() and rm._hover_tip.size.x <= 340.0 and rm._hover_tip.size.y < 200.0,
		"tip shows the whole text, punchline and all, in a box that still fits (Mark, 14 Dec)")
	check(rm._hover_tip.mouse_filter == Control.MOUSE_FILTER_IGNORE, "tooltip never takes clicks")
	check(not rm._hover_more_label.visible, "no more hint while another action wins")
	rm.player.position = rm._px(spot["stand"])
	rm._tick_hover(0.02, at, rm.get_global_transform_with_canvas() * at)
	check(not rm._hover_more_label.visible, "no 'for more' hint now the whole tip is shown")
	var aim: Vector2 = rm.get_global_transform_with_canvas() * at
	root.warp_mouse(aim)
	await process_frame
	rm._process(0.0)
	var dir := OS.get_environment("SHOTS_DIR")
	if not dir.is_empty():
		rm._tick_hover(0.01, at, rm.get_global_transform_with_canvas() * at)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir.path_join("cobbler-hover-720.png"))
	rm.set_process(true)
	var key := InputEventAction.new()
	key.action = "interact"
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	await physics_frame
	key.pressed = false
	Input.parse_input_event(key)
	check(rm.talking and rm.dialogue_text.text == spot["text"], "interact opens the full flavour text")
	rm._close_dialogue()
	rm.set_process(false)
	rm._tick_hover(0.01, Vector2(-900, -900), Vector2.ZERO)
	check(not rm._hover_tip.visible, "moving off hides tip immediately")
	game.reset()
	print("ROOM HOVER FAILS ", fails)
	quit(fails)
