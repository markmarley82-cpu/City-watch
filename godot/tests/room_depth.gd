extends SceneTree
## Stand the player at chosen spots in a room and take a picture of each, to see that the front layer
## hides them only when they are behind a thing. SPOTS="room:x,y;x,y|room:x,y" (x,y in painting pixels).
func _initialize() -> void:
	await process_frame
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var dir: String = OS.get_environment("SHOTS_DIR")
	for part in OS.get_environment("SPOTS").split("|"):
		var id: String = part.split(":")[0]
		for r in main.rooms:
			if r["id"] == id:
				main._open_room(r)
		for i in 12: await process_frame
		var rm = main.room
		var n := 0
		for xy in part.split(":")[1].split(";"):
			var p := Vector2(float(xy.split(",")[0]), float(xy.split(",")[1]))
			rm.player.position = p
			rm.route = []
			for i in 4: await process_frame
			print(id, " ", p, " floor ", rm.can_stand(p))
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s-%d.png" % [dir, id, n])
			n += 1
		rm.exited.emit()
		for i in 4: await process_frame
	quit()
