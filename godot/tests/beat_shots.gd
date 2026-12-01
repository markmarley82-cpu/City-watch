extends SceneTree
## Screenshots: walking the beat, the brawl fight, a shopkeeper with a face. Needs a display.

var main

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay"}
	game.state["bridge"] = {"status": "filed", "confront": "arrested", "outcome": "organiser-proved", "filedAt": 1.0, "evidence": []}
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	var duty = main.duty
	duty.show_home()
	await _save("beat-home")
	duty._walk()
	await _save("beat-pickpocket")
	duty._incident_choose("shout")
	await _save("beat-result")
	duty._walk()
	duty._walk()
	await _save("beat-brawl")
	duty._incident_choose("break")
	for i in 40: await process_frame
	await _save("beat-brawl-fight")
	var fight = null
	for c in main.get_children():
		if c is CanvasLayer and c.visible:
			for d in c.get_children():
				if d.has_method("_pick_target"): fight = d
	fight.logic.result = "won"
	fight.finished.emit("won")
	for i in 10: await process_frame
	await _save("beat-brawl-won")
	game.reset()
	# A shop conversation with the shopkeeper's portrait.
	var rooms = main.rooms
	var room = load("res://scripts/room.gd").new()
	root.add_child(room)
	room.build(rooms[1])
	for h in rooms[1]["hotspots"]:
		if h["kind"] == "talk": room._use(h)
	await _save("shop-face")
	quit()

func _save(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
