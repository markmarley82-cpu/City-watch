extends SceneTree
## Mark's play test, 10 December: right-click walks, left-click only uses things.
## A left-click on bare paving does nothing; on a door or person it still walks over and acts.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _click(c, button: int, at: Vector2) -> void:
	c.fake_mouse = at
	c._update_hover()
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = true
	c._unhandled_input(e)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_city("")
	for i in 40: await process_frame
	var c = main.city
	c.skip_talk()
	for i in 5: await process_frame
	# Find a bare paving spot a little way off, with nothing to point at.
	var here: Vector2i = c.to_cell(c.player.position)
	var spot = null
	for r in range(4, 12):
		for dx in [-r, r]:
			var cell := Vector2i(here.x + dx, here.y)
			if c._near_walkable(cell) == cell:
				c.fake_mouse = c.to_world(cell)
				c._update_hover()
				if c.hover.is_empty():
					spot = c.to_world(cell)
					break
		if spot != null: break
	_check(spot != null, "found bare paving near the start")
	if spot != null:
		c.route.clear()
		_click(c, MOUSE_BUTTON_LEFT, spot)
		_check(c.route.is_empty() and c.pending == null, "left-click on paving does nothing")
		_click(c, MOUSE_BUTTON_RIGHT, spot)
		_check(not c.route.is_empty(), "right-click on paving walks there")
		c.route.clear()
	var d = null
	for dd in c.doors:
		if not dd.get("exit", false):
			d = dd
			break
	if d != null:
		var at: Vector2 = c.to_world(Vector2i(d["cell"][0], d["cell"][1]))
		_click(c, MOUSE_BUTTON_LEFT, at)
		_check(c.pending != null and c.pending["kind"] == "door", "left-click on a door walks over to use it")
	print("FAILS ", fails)
	quit(1 if fails else 0)
