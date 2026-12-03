extends SceneTree
## The newest art in place: landmark rooms with keepers, the shop buttons, street life, incident animals.
func _shot(n: String) -> void:
	for i in 5: await process_frame
	root.get_texture().get_image().save_png("/home/claude/qa/na-" + n + ".png")

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 600.0
	game.state["coins"] = 12
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	for id in ["drum", "bakery", "books", "net", "post-office", "market", "warehouse", "opera"]:
		var found := ""
		for a in D.all():
			for d in D.doors_of(a):
				if d["id"] == id: found = a
		if found == "" or main._room_for(id) == null:
			print(id, " NOT OPEN (door in '", found, "')")
			continue
		main.city_area = found
		main._open_city(id)
		for i in 8: await process_frame
		main._on_city_door(id, id)
		for i in 12: await process_frame
		var rm = main.room
		var bad: Array = rm.hotspots.filter(func(h): return not rm.can_stand(rm._px(h["stand"]))).map(func(h): return h["title"])
		var talk: Array = rm.hotspots.filter(func(h): return h["kind"] == "talk")
		print(id, " in ", found, ": hotspots ", rm.hotspots.size(), " keeper ", not talk.is_empty(), " unreachable ", bad)
		if not talk.is_empty():
			rm._walk_to(rm._px(talk[0]["stand"]), talk[0])
			for i in 220: await process_frame
		await _shot("room-" + id)
		rm.exited.emit()
		for i in 8: await process_frame
	# Street life in three moods.
	for area in ["watch-square", "shades", "centre"]:
		main.city_area = area
		main._open_city("cell:%d,%d" % [D.centre(area).x, D.centre(area).y])
		for i in 20: await process_frame
		var c = main.city
		c.since_incident = -1e9
		c.cross_cool = 1e9
		print(area, " street life: ", c.critters.map(func(k): return k["kind"]))
		for k in c.critters:
			if k["kind"] in ["beggar", "pigeons", "stallholder", "children"] and not k.has("shot"):
				c.player.position = c.to_world(c._near_walkable(c.to_cell(k["node"].position + Vector2(110, 40)), 6))
				c.camera.zoom = Vector2(3, 3)
				for i in 10: await process_frame
				await _shot("life-%s-%s" % [area, k["kind"]])
				break
	var c2 = main.city
	c2.camera.zoom = Vector2(3, 3)
	c2.incidents = load("res://scripts/incidents.gd").new(game)
	for type in ["dog", "goose", "barrel"]:
		game.state["incidents"] = {"done": 3, "merit": 0, "active": {"type": type, "stage": "open"}, "log": [], "walks": 7}
		c2.show_incident()
		c2.panel.visible = false
		await _shot("inc-" + type)
		for n in c2.incident_figs: n.queue_free()
		c2.incident_figs.clear()
	game.reset()
	quit()
