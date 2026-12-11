extends SceneTree
## Godot 4.3: --resolution 1280x720 --script res://tests/room_door_click.gd
var fails := 0
var exits := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", message)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://room-door-test.json"
	game.reset()
	game.state["recruit"] = {"name": "Room test", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	for id in ["street-cobbler", "street-smithy"]:
		var fixture: Dictionary = main.rooms.filter(func(r): return r["id"] == id)[0]
		main._open_room(fixture)
		await process_frame
		var rm = main.room
		rm.exited.connect(func(): exits += 1)
		var at := Vector2(1156, 580) if id == "street-cobbler" else Vector2(1180, 580)
		var far: Vector2 = rm._px(rm.hotspots[0]["stand"])
		rm.player.position = far
		check(rm._on_exit_door(at), id + " door painted position")
		check(not rm._on_exit_door(far), id + " unrelated floor does not exit")
		var dest: Vector2 = rm.get_global_transform_with_canvas() * at
		var motion := InputEventMouseMotion.new()
		motion.position = dest
		root.push_input(motion, true)
		await process_frame
		var before := exits
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = dest
		click.pressed = true
		root.push_input(click, true)
		await process_frame
		check(exits == before and rm.pending_spot != null and rm.pending_spot.get("kind") == "exit", id + " click queues walking, not instant exit")
		var dir := OS.get_environment("SHOTS_DIR")
		if not dir.is_empty():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dir.path_join(id + "-click-walk-720.png"))
		var deadline := Time.get_ticks_msec() + 8500
		while exits == before and Time.get_ticks_msec() < deadline:
			await process_frame
		check(exits == before + 1, id + " walking to sill exits")
		if is_instance_valid(main.room):
			main.room.exited.emit()
		await process_frame
	game.reset()
	print("ROOM DOOR CLICK FAILS ", fails)
	quit(fails)
