extends SceneTree
## Catches the moment a blow lands: shake, sparks, knock-back, number.
func _initialize() -> void:
	await process_frame
	root.get_node("Game").save_path = "user://test-save.json"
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
	fight.logic.rng.seed = 7
	var n := 0
	for turn in 3:
		fight._on_attack()
		for i in 400:
			await process_frame
			if fight.stage.get_children().any(func(c): return c is Node2D and c.z_index == 40) and n < 2:
				await process_frame
				root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("impact-%d.png" % n))
				n += 1
			if not fight.busy and i > 30: break
	print("impacts caught ", n, " result ", fight.logic.result)
	quit()
