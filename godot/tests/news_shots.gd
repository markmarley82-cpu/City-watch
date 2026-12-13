extends SceneTree
## Screenshots of both papers, scrolled through, as a recruit and as a corporal.
## Needs a display; set SHOTS_DIR.

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay"}
	game.state["completed"]["CW-NC-08"] = {"title": "A Receipt for a Raincoat", "finding": "mixup", "outcome": "full", "merit": 10, "coins": 2, "summary": "Honest mix-up explained; coat returned, nobody to blame.", "at": 1000.0}
	game.state["merit"] = 0
	var paper = load("res://scripts/newspaper.gd").new()
	root.add_child(paper)
	for which in ["times", "inquirer"]:
		paper.show_paper(which)
		for i in 8: await process_frame
		for k in 3:
			paper.scroll.scroll_vertical = k * 760
			for i in 4: await process_frame
			_save("news-recruit-%s-%d" % [which, k])
	game.state["bridge"] = {"status": "filed", "confront": "arrested", "outcome": "organiser-proved", "filedAt": 2000.0, "evidence": []}
	game.state["merit"] = 170
	paper.show_paper("inquirer")
	for i in 8: await process_frame
	_save("news-corporal-inquirer-0")
	game.reset()
	quit()

func _save(name: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
