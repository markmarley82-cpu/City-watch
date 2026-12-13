extends SceneTree
## Screenshots: promotion to Corporal, choosing a partner, a fight with Detritus.

var main

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay"}
	game.state["bridge"] = {"status": "filed", "confront": "arrested", "outcome": "organiser-proved", "filedAt": 1.0, "evidence": []}
	game.state["merit"] = 170
	game.state["rank_seen"] = 2
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	var duty = main.duty
	await _save("rank-promotion")
	duty.show_partners()
	await _save("rank-partners")
	duty._pick_partner("detritus")
	duty._walk()
	duty._walk()
	duty._walk()
	print("active ", game.state["incidents"]["active"])
	duty._incident_choose("break")
	for i in 40: await process_frame
	await _save("rank-detritus-fight")
	game.reset()
	quit()

func _save(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
