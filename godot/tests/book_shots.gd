extends SceneTree
## The Dis-organiser and the leather notebook on the streets.
var main
func _save(n: String) -> void:
	for i in 5: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("book-" + n + ".png"))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	game.state["merit"] = 45
	game.state["where"] = {"area": "watch-square", "cell": [121, 136]}
	game.state["clock"] = 700.0
	game.save_game()
	main._continue()
	for i in 30: await process_frame
	var c = main.city
	var kase = game.case_by_id("CW-NC-43")
	game.accept(kase)
	var a = game.active()
	for s in kase["scenes"].slice(0, 2):
		game.play_scene(kase, s)
	for i in 10: await process_frame
	await _save("hud")
	c.show_organiser()
	await _save("imp")
	c.show_organiser()
	c.show_duty()
	await _save("duty")
	c._close_info()
	for t in ["Cases", "Evidence", "Suspects", "Witnesses", "Timeline", "My Notes", "Clippings"]:
		if c.book == null:
			c.show_notebook()
		c.book.show_tab(t)
		await _save(t.to_lower().replace(" ", ""))
	c.book.notes = null
	c.book.show_tab("My Notes")
	c.book.notes.text = "Red cap. Ask the carter."
	c.book.close()
	for i in 4: await process_frame
	print("notes saved: ", game.state.get("notes"), " book ", c.book, " busy ", c._busy())
	game.state["clock"] = 200.0
	c.clock_shown = -1
	for i in 10: await process_frame
	print("mood ", c._imp_mood(), " ", c._clock_words())
	c.show_organiser()
	await _save("night-imp")
	quit()
