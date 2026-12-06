extends SceneTree
## The atlas at its three zooms; then the wheel, a drag, and a click on a place's name.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 40: await process_frame
	var City = load("res://scripts/city.gd")
	var dir: String = OS.get_environment("SHOTS_DIR")
	var city = main.city
	for z in [["far", 0.23], ["streets", 0.8], ["places", 1.3]]:
		City.atlas_zoom = z[1]
		city.show_map()
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/atlas-" + z[0] + ".png")
		print("atlas ", z[0], " up ", city.info_open)
	var streets := 0
	var named := 0
	for n in city._atlas_lettering():
		if int(n["tier"]) == 0:
			streets += 1
		else:
			named += 1
	print("places ", City._atlas_spots.size(), ", named on the paper ", named, ", street names ", streets)
	var sheet: Control = city.atlas_sheet
	var v: Dictionary = city.atlas_view
	var mid: Vector2 = sheet.size / 2.0
	# The wheel.
	var k0: float = v["k"]
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = mid
	sheet.gui_input.emit(wheel)
	var k1: float = v["k"]
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	sheet.gui_input.emit(wheel)
	print("wheel: ", snappedf(k0, 0.01), " out to ", snappedf(k1, 0.01), " and back to ", snappedf(v["k"], 0.01), " ", "ok" if k1 < k0 and absf(float(v["k"]) - k0) < 0.01 else "FAIL")
	# A drag moves the paper and is not taken for a click.
	var c0: Vector2 = v["c"]
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = mid
	sheet.gui_input.emit(press)
	var move := InputEventMouseMotion.new()
	move.position = mid + Vector2(-120, 40)
	move.relative = Vector2(-120, 40)
	sheet.gui_input.emit(move)
	var lift := InputEventMouseButton.new()
	lift.button_index = MOUSE_BUTTON_LEFT
	lift.pressed = false
	lift.position = mid + Vector2(-120, 40)
	sheet.gui_input.emit(lift)
	var slid: Vector2 = (v["c"] as Vector2) - c0
	print("drag: paper moved ", slid.round(), ", map still open ", city.info_open, " ", "ok" if slid.length() > 50.0 and city.info_open else "FAIL")
	# A click on a place's name leads you there.
	City.dest = {}
	var want = null
	for p in City._atlas_spots:
		if p.has("letter") and p["door"] != null and city._is_open(p["door"]):
			var at: Vector2 = mid + (((p["letter"]["box"] as Rect2).get_center()) - (v["c"] as Vector2)) * float(v["k"])
			if Rect2(Vector2(20, 20), sheet.size - Vector2(40, 40)).has_point(at) and (p["pos"] as Vector2).distance_to(city.player.position) > 300.0:
				want = [p, at]
				break
	if want == null:
		print("click: no named open place in view FAIL")
	else:
		move.position = want[1]
		move.relative = Vector2.ZERO
		sheet.gui_input.emit(move)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/atlas-point.png")
		press.position = want[1]
		sheet.gui_input.emit(press)
		lift.position = want[1]
		sheet.gui_input.emit(lift)
		print("click on ‘", want[0]["name"], "’: guiding to ‘", City.dest.get("name", "nothing"), "’, map open ", city.info_open, " ",
			"ok" if str(City.dest.get("name", "")) == str(want[0]["name"]) and not city.info_open else "FAIL")
	City.dest = {}
	game.reset()
	quit()
