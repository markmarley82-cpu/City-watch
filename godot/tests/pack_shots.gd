extends SceneTree
## Run against an exported pack to catch things that only break in the real build:
##   godot --main-pack build/windows/CityWatch.pck --script godot/tests/pack_shots.gd
var main
func _save(n: String) -> void:
	for i in 8: await process_frame
	root.get_texture().get_image().save_png("/home/claude/qa/pack-" + n + ".png")
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	await _save("1-title")
	main._open_duty()
	var duty = main.duty
	await _save("2-signup")
	duty._select_look("dwarf")
	duty.name_edit.text = "Lindsay"
	await _save("3-signup-dwarf")
	duty.signup_name = "Lindsay"
	duty.show_oath()
	await _save("4-oath")
	duty._sign()
	duty.show_partners()
	await _save("5-partners")
	duty.show_bridge()
	await _save("6-bridge")
	duty._bridge_act("alarm")
	for i in 30: await process_frame
	await _save("7-city")
	var c = main.city
	c.walk_to(c.to_world(c.bridge.STOPS["bridge"]))
	for i in 1500:
		await process_frame
		if c.route.is_empty(): break
	c.camera.zoom = Vector2(2.2, 2.2)
	print("people ", c.people.size(), " case figs ", c.case_figs.keys())
	await _save("8-city-close")
	c.fight_requested.emit("thief")
	for i in 60: await process_frame
	await _save("9-fight")
	game.reset()
	quit()
