extends SceneTree
## Ralph (#508/#509): asleep in his bed in Ledgsay's shop, day and night. He plays the sleeping row of the
## night or day sheet, sorts with the people, is walked round, and his tooltip shows when you hover him.
## SHOTS_DIR set: pictures of the shop with the recruit in front of him and his tooltip up.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var fixture = null
	for r in main.rooms:
		if r["id"] == "lm-shop-stationer": fixture = r
	_check(fixture != null, "Ledgsay's shop is a room in the game")
	if fixture == null:
		quit(1)
		return
	for clock in [720.0, 1350.0]:
		var when := "noon" if clock < 1000.0 else "night"
		game.state["clock"] = clock
		main._open_room(fixture)
		for i in 5: await process_frame
		var rm = main.room
		var ralph: Sprite2D = null
		for l in rm.loops:
			if l["clock"] == "ralph": ralph = l["sprite"]
		_check(ralph != null, when + ": Ralph is in the room")
		if ralph == null:
			continue
		var at: AtlasTexture = ralph.texture
		var want := "loop-ralph-night.webp" if clock > 1000.0 else "loop-ralph.webp"
		_check(at.atlas.resource_path.ends_with("/" + want), when + ": sheet " + at.atlas.resource_path.get_file())
		_check(at.region.position.y == 144.0, when + ": the sleeping row (y %d)" % at.region.position.y)
		_check(ralph.get_parent() == rm.actors, when + ": sorts with the people")
		_check(ralph.position == Vector2(1157, 580), when + ": bed meets the floor at %s" % str(ralph.position))
		var seen := {}
		for i in 200:
			await process_frame
			seen[ralph.texture] = true
		_check(seen.size() >= 5, when + ": he breathes (%d of 8 frames seen in ~3 s)" % seen.size())
		# Walked round, and nothing else in the shop is cut off by his bed.
		_check(not rm.can_stand(Vector2(1157, 580)), when + ": you can't stand in his bed")
		var entry: Vector2 = rm._px(fixture["entry"])
		for h in rm.hotspots:
			var stand: Vector2 = rm._px(h["stand"])
			_check(rm.can_stand(stand) and not rm.pathfind(entry, stand).is_empty(),
				when + ": can still walk from the door to " + str(h["title"]))
		# Hover him.
		var target = null
		var nearest := 50.0
		var on := Vector2(1150, 540)
		for spot in rm.hotspots:
			var gap: float = rm._hotspot_gap(on, spot, rm._hover_on_keeper(on))
			if gap < nearest:
				target = spot
				nearest = gap
		_check(target != null and target["title"] == "Ralph", when + ": hovering him picks %s" % (str(target["title"]) if target else "nothing"))
		# The recruit stands in front of his bed: the recruit is drawn over him.
		rm.player.position = rm._px([0.54688, 0.5])
		await process_frame
		_check(rm.player.get_index() > ralph.get_index() or rm.player.position.y > ralph.position.y,
			when + ": recruit in front (feet y %d, Ralph %d)" % [rm.player.position.y, ralph.position.y])
		# Point the mouse at him, as a player would, and wait out the tooltip delay.
		var screen: Vector2 = rm.get_viewport().get_canvas_transform() * on
		rm.get_viewport().warp_mouse(screen)
		for i in 120:
			await process_frame
			if rm._hover_tip.visible: break
		_check(rm.get_global_mouse_position().distance_to(on) < 3.0, when + ": mouse is on him (%s)" % str(rm.get_global_mouse_position().round()))
		_check(rm._hover_tip.visible and rm._hover_title.text == "Ralph", when + ": tooltip shows: " + rm._hover_title.text)
		if OS.get_environment("SHOTS_DIR") != "":
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/ralph-" + when + ".png")
			# ...and one with nobody in front of him and no tooltip.
			rm.player.position = rm._px(fixture["entry"])
			rm.get_viewport().warp_mouse(Vector2(40, 1000))
			for i in 10: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/ralph-" + when + "-clear.png")
		rm.exited.emit()
		for i in 5: await process_frame
	print("FAILS ", fails)
	quit(1 if fails else 0)
