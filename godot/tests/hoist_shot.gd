extends SceneTree
## Detritus unslings the Piecemaker and levels it; nothing is fired.
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["partner"] = "detritus"
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_battle()
	for i in 30: await process_frame
	var fight = null
	for x in main.get_children():
		if x is CanvasLayer:
			for d in x.get_children():
				if d.has_method("_pick_target"): fight = d
	var dir := OS.get_environment("SHOTS_DIR")
	await RenderingServer.frame_post_draw
	if dir != "": root.get_texture().get_image().save_png(dir + "/hoist-0.png")
	fight._hoist()
	var bows := 0
	for k in 3:
		await create_timer(0.55).timeout
		bows = fight.holders["partner"].get_child_count()
		await RenderingServer.frame_post_draw
		if dir != "": root.get_texture().get_image().save_png(dir + "/hoist-%d.png" % (k + 1))
	var has_art := ResourceLoader.exists("res://assets/cast/combat/partner-detritus-piecemaker.webp")
	print("art in ", has_art, "  bow out ", bows >= 3, " body hidden ", not fight.sprites["partner"].visible)
	await create_timer(1.6).timeout
	print("put away ", fight.sprites["partner"].visible)
	print("FAILS ", 0 if fight.sprites["partner"].visible else 1)
	game.reset()
	quit()
