extends SceneTree
## Screenshots of the front page as a recruit (small cases "In Brief") and as a
## corporal (your doings lead), in both papers. Needs a display; set SHOTS_DIR.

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
	for i in 8: await process_frame
	_save("news-recruit-times")
	print("RECRUIT lead=", paper.news.edition("times")["lead"]["headline"], " brief=", paper.news.edition("times")["brief"].size())
	game.state["bridge"] = {"status": "filed", "confront": "arrested", "outcome": "organiser-proved", "filedAt": 2000.0, "evidence": []}
	game.state["merit"] = 45
	paper.show_paper("inquirer")
	for i in 8: await process_frame
	_save("news-corporal-inquirer")
	paper.show_paper("times")
	for i in 8: await process_frame
	_save("news-corporal-times")
	paper.show_paper("inquirer")
	for i in 8: await process_frame
	paper.scroll.scroll_vertical = 900
	for i in 8: await process_frame
	_save("news-corporal-inquirer-lower")
	print("CORPORAL lead=", paper.news.edition("times")["lead"]["headline"], " second=", paper.news.edition("times")["second"]["headline"])
	game.reset()
	quit()

func _save(name: String) -> void:
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
