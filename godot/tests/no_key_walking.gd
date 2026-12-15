extends SceneTree
## Walking with the keys was taken out (Mark, 15 Dec 2026): W A S D and the arrows must not move you,
## in the street or in a room, and right-click walking must still work.
var fails := 0
func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func hold(keys: Array, frames: int) -> void:
	for k in keys:
		var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = true
		Input.parse_input_event(e)
	for i in frames: await process_frame
	for k in keys:
		var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = false
		Input.parse_input_event(e)
	await process_frame

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://nokeys.json"
	game.reset()
	game.state["recruit"] = {"name": "K", "look": "human"}
	var audio = root.get_node("Audio")
	check(not audio.keys.has("move_up") and not audio.keys.has("move_left"), "no walk keys in the key settings")
	check(audio.KEY_LABELS.all(func(r): return not str(r[0]).begins_with("move_")), "settings list shows no walk keys")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	main.city_area = "watch-square"
	main._open_city("cell:136,158")
	for i in 20: await process_frame
	var c = main.city
	c.since_incident = -1e9
	for keys in [[KEY_W], [KEY_A], [KEY_S], [KEY_D], [KEY_UP], [KEY_LEFT], [KEY_DOWN], [KEY_RIGHT], [KEY_S, KEY_A]]:
		var before: Vector2 = c.player.position
		await hold(keys, 40)
		check(c.player.position.distance_to(before) < 1.0, "street: %s does not move you" % OS.get_keycode_string(keys[0]))
	var start: Vector2 = c.player.position
	c.walk_to(c.to_world(c.to_cell(start) + Vector2i(6, 0)))
	for i in 240: await process_frame
	check(c.player.position.distance_to(start) > 40.0, "street: clicking still walks you there")
	check(not ("W A S D" in str(c.prompt.text)) and not ("WASD" in str(c.prompt.text)), "street hint no longer mentions keys: " + str(c.prompt.text))
	var r0 = main.rooms.filter(func(x): return x["id"] == "lm-shop-stationer")[0]
	main._open_room(r0.duplicate(true))
	for i in 25: await process_frame
	var rm = main.room
	for keys in [[KEY_W], [KEY_D], [KEY_DOWN], [KEY_LEFT]]:
		var b: Vector2 = rm.player.position
		await hold(keys, 40)
		check(rm.player.position.distance_to(b) < 1.0, "room: %s does not move you" % OS.get_keycode_string(keys[0]))
	print("NO KEY WALKING FAILS ", fails)
	game.reset()
	quit(1 if fails else 0)
