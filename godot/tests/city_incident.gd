extends SceneTree
## A street incident pops up while walking the square; the brawl goes to a fight and back.

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "QA"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_city("watch")
	for i in 10: await process_frame
	var c = main.city
	c.walked = 1000.0
	c.since_incident = 50.0
	for i in 5: await process_frame
	print("panel ", c.panel != null and c.panel.visible, " active ", game.state["incidents"]["active"])
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("city-incident.png"))
	c._incident_choose("shout")
	for i in 5: await process_frame
	print("after shout merit ", game.merit(), " active ", game.state["incidents"]["active"])
	c.show_incident() if game.state["incidents"]["active"] != null else null
	# Force the next incident (the brawl) and fight it.
	c.panel.visible = false
	c.walked = 1000.0
	c.since_incident = 50.0
	for i in 5: await process_frame
	print("next ", game.state["incidents"]["active"])
	c._incident_choose("break")
	for i in 30: await process_frame
	var fight = null
	for n in main.get_children():
		if n is CanvasLayer:
			for d in n.get_children():
				if d.has_method("_pick_target"): fight = d
	print("fight open ", fight != null)
	fight.finished.emit("won")
	for i in 10: await process_frame
	print("back in city ", main.city.visible, " merit ", game.merit(), " panel ", c.panel.visible)
	game.reset()
	quit()
