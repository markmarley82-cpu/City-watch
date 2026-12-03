extends SceneTree
func _initialize() -> void:
	await process_frame
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var ids := ["guild-assassins", "guild-thieves", "guild-fools", "guild-beggars", "guild-musicians", "guild-alchemists", "guild-butchers", "guild-bakers", "guild-lawyers"]
	if OS.get_environment("ROOMS") != "":
		ids = Array(OS.get_environment("ROOMS").split(","))
	var doors := {}
	for k in main.SHOP_DOORS:
		doors[main.SHOP_DOORS[k]] = k
	for id in ids:
		if doors.has(id) and main._room_for(doors[id]) != null:
			main._open_room(main._room_for(doors[id]))
		else:
			for r in main.rooms:
				if r["id"] == id:
					main._open_room(r)
		for i in 20: await process_frame
		var rm = main.room
		var spot = rm.hotspots[-1]
		rm._walk_to(rm._px(spot["stand"]), spot)
		for i in 260: await process_frame
		print(id, " hotspots reachable: ", rm.hotspots.map(func(h): return rm.can_stand(rm._px(h["stand"]))))
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join(id + ".png"))
		rm.exited.emit()
		for i in 5: await process_frame
	quit()
