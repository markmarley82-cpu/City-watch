extends SceneTree
## Screenshots of the Times and the Inquirer after a filed Bridge case and a City case.

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay"}
	game.state["bridge"] = {"status": "filed", "confront": "arrested", "outcome": "organiser-proved", "filedAt": 2000.0, "evidence": []}
	game.state["completed"]["CW-NC-08"] = {"title": "A Receipt for a Raincoat", "finding": "mixup", "outcome": "full", "merit": 10, "coins": 2, "summary": "Honest mix-up explained; coat returned, nobody to blame.", "at": 1000.0}
	var paper = load("res://scripts/newspaper.gd").new()
	root.add_child(paper)
	for i in 8: await process_frame
	_save("news-times")
	paper.show_paper("inquirer")
	for i in 8: await process_frame
	_save("news-inquirer")
	var e = paper.news.edition("times")
	print("WATCH ", e["watch"].map(func(s): return s["headline"]))
	game.reset()
	quit()

func _save(name: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
