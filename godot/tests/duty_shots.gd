extends SceneTree
## Screenshots of the duty screen (needs a display). Uses its own save file.

var game
var duty

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	await _save("title")
	main._open_duty()
	duty = main.duty
	var c = game.case_by_id("CW-NC-08")
	duty.show_briefing(c)
	await _save("briefing")
	duty._accept(c)
	await _save("case")
	var s = c["scenes"][0]
	duty.run_scene(c, s, s["place"])
	await _save("scene")
	game.play_scene(c, c["scenes"][1])
	duty.run_scene(c, c["scenes"][2], "market")
	await _save("choice")
	duty._choose(c, c["scenes"][2], c["scenes"][2]["choice"]["options"][1], "market")
	duty.run_scene(c, c["scenes"][3], "drum")
	duty.show_file(c)
	await _save("file")
	duty._submit(c, c["file"]["findings"][2])
	await _save("filed")
	duty.show_notebook()
	await _save("notebook")
	game.reset()
	quit()

func _save(name: String) -> void:
	for i in 4: await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_environment("SHOTS_DIR").path_join("duty-" + name + ".png"))
