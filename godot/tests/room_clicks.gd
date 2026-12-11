extends SceneTree
## Rooms click the same way as the streets: right-click walks, left-click uses things,
## a left-click on bare floor does nothing, and a left-click on the doorway walks you out.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _click(r, button: int, at: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = true
	r._click_at = at
	r._unhandled_input(e)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_room(main.rooms[0])
	for i in 20: await process_frame
	var r = main.room
	var left_out := [false]
	r.exited.connect(func(): left_out[0] = true)
	# Bare floor: a walkable point well away from every spot and the door.
	var floor_pt = null
	for p in r.walkable.values():
		var clear := (p as Vector2).distance_to(r._px(r.data["entry"])) > 160.0
		for h in r.hotspots:
			if (p as Vector2).distance_to(r._px(h["stand"])) < 90.0: clear = false
		if clear and (p as Vector2).distance_to(r.player.position) > 80.0:
			floor_pt = p
			break
	_check(floor_pt != null, "found bare floor")
	if floor_pt != null:
		r.route.clear()
		_click(r, MOUSE_BUTTON_LEFT, floor_pt)
		_check(r.route.is_empty(), "left-click on bare floor does nothing")
		_click(r, MOUSE_BUTTON_RIGHT, floor_pt)
		_check(not r.route.is_empty(), "right-click on the floor walks there")
		for i in 240:
			await physics_frame
			if r.route.is_empty(): break
	_click(r, MOUSE_BUTTON_LEFT, r._px(r.data["entry"]))
	for i in 400:
		await physics_frame
		if left_out[0]: break
	_check(left_out[0], "left-click on the doorway walks you out")
	print("FAILS ", fails)
	quit(1 if fails else 0)
