extends SceneTree
## Footnotes: no repeats, and a screenshot of one sliding in. Needs a display.

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var F = load("res://scripts/footnotes.gd")
	var fails := 0
	# Places: first and second visit only.
	var a: String = F.for_place(game, "Brass Bridge")
	var b: String = F.for_place(game, "Brass Bridge")
	var c: String = F.for_place(game, "Brass Bridge")
	if a == "" or b == "" or a == b or c != "": fails += 1; print("FAIL place lines ", [a, b, c])
	# Events: every line once before any repeats.
	var n: int = F.data()["events"]["fight_start"].size()
	var seen := {}
	for i in n: seen[F.for_event(game, "fight_start", true)] = true
	if seen.size() != n: fails += 1; print("FAIL event repeats ", seen.size(), "/", n)
	# Screenshot: a fight opening with its footnote.
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_battle()
	for i in 70: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("footnote-fight.png"))
	game.reset()
	print("FAILS ", fails)
	quit()
