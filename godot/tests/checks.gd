extends SceneTree
## Pictures of the things changed lately that nobody has looked at: a blow landing, breath in the
## cold store for each kind of recruit, the lit Lantern Row terrace, the purse in a shop.
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/" + name + ".png")

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["coins"] = 20
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	# A blow landing.
	main._open_battle()
	for i in 30: await process_frame
	var fight = null
	for c in main.get_children():
		if c is CanvasLayer:
			for d in c.get_children():
				if d.has_method("_show_commands"):
					fight = d
	fight.logic.rng.seed = 7
	fight._on_attack()
	for n in [7, 4, 4, 4]:
		for i in n: await process_frame
		await _shot("blow-%d" % n if n == 7 else "blow-later-%d" % Time.get_ticks_msec())
	var wait := 0
	while fight.busy and wait < 600:
		wait += 1
		await process_frame
	# the other side's turn: catch their blow too
	for c in main.get_children():
		if c is CanvasLayer and c.get_child_count() > 0 and c.get_child(0) == fight:
			c.queue_free()
	for i in 10: await process_frame
	# Breath for each kind of recruit, and the purse.
	game.state["clock"] = 1320.0
	for look in ["human", "dwarf", "troll"]:
		game.state["recruit"] = {"name": "L", "look": look}
		if main.city == null:
			main.city_area = "watch-square"
			main._open_city("watch")
			for i in 30: await process_frame
		main._on_city_door("landmark:pork-futures-warehouse", "Pork Futures Warehouse")
		for i in 20: await process_frame
		var rm = main.room
		var looks: Array = rm.hotspots.filter(func(h): return h["kind"] == "examine")
		rm.player.position = rm._px(looks[1]["stand"])
		for side in [false, true]:
			rm.player_sprite.flip_h = side
			rm.breath_wait = 0.0
			if rm.breath != null:
				rm.breath.visible = false
			for i in 3: await process_frame
			await _shot("breath-%s-%s" % [look, "right" if side else "left"])
			print("breath ", look, " shown ", rm.breath != null and rm.breath.visible, " at ", rm.breath.position.round() if rm.breath != null else "-")
		rm.exited.emit()
		for i in 30: await process_frame
	main._on_city_door("landmark:burleigh-and-stronginthearm", "Burleigh & Stronginthearm")
	for i in 20: await process_frame
	for h in main.room.hotspots:
		if h["kind"] == "talk":
			main.room.player.position = main.room._px(h["stand"])
			for i in 4: await process_frame
			main.room._use(h)
	for i in 6: await process_frame
	await _shot("purse")
	main.room._close_dialogue()
	main.room.exited.emit()
	for i in 30: await process_frame
	# Lantern Row at night.
	var D = load("res://scripts/districts.gd")
	var cell := Vector2i(int(OS.get_environment("ROW").split(",")[0]), int(OS.get_environment("ROW").split(",")[1]))
	main.city.queue_free()
	main.city = null
	game.state["clock"] = 1350.0
	main.city_area = D.best_for(cell, "")
	main._open_city("cell:%d,%d" % [cell.x, cell.y])
	for i in 90: await process_frame
	main.city.ui.visible = false
	for i in 6: await process_frame
	await _shot("lantern-row-night")
	game.reset()
	quit()
