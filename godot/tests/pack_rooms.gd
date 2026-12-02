extends SceneTree
## Run against an exported pack: every district, and every door you can go through.
var main
func _shot(name: String) -> void:
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/home/claude/qa/sweep/" + name + ".png")

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "Lindsay", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed"}
	game.state["clock"] = 600.0
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var seen := {}
	for area in ["watch-square", "centre", "hidepark", "shades", "south", "northwest", "east"]:
		main.city_area = area
		main._open_city("watch" if area == "watch-square" else "exit:" + load("res://scripts/districts.gd").LINKS[area][0])
		for i in 20: await process_frame
		var c = main.city
		c.since_incident = -1e9
		print("AREA ", area, " sprites ok, people ", c.people.size(), " doors ", c.doors.size(), " standing ", c.walkable.has(c.to_cell(c.player.position)))
		await _shot("area-" + area)
		var doors: Array = c.doors.duplicate()
		for d in doors:
			var id := str(d["id"])
			if id == "watch" or id.begins_with("exit:") or main._room_for(id) == null: continue
			c = main.city
			# Can you actually get to the door?
			var cell := Vector2i(d["cell"][0], d["cell"][1])
			c.player.position = c.to_world(c._door_cell("watch") if area == "watch-square" else c.to_cell(c.player.position))
			c.walk_to(c.to_world(cell))
			var end: Vector2 = c.route[-1] if not c.route.is_empty() else c.player.position
			var reach := Vector2(c.to_cell(end) - cell).length()
			main._on_city_door(id, str(d["name"]))
			for i in 12: await process_frame
			var rm = main.room
			if rm == null:
				print("  FAIL no room for ", id); continue
			var bad: Array = []
			for h in rm.hotspots:
				if not rm.can_stand(rm._px(h["stand"])): bad.append(h["title"])
			var key: String = main.SHOP_DOORS.get(id, main.SHARED_ROOMS.get(id, ""))
			print("  ", d["name"], " -> ", key, "  door reach ", snappedf(reach, 0.1), "  hotspots ", rm.hotspots.size(), "  unreachable ", bad)
			if not seen.has(key):
				seen[key] = true
				var talk: Array = rm.hotspots.filter(func(h): return h["kind"] == "talk")
				if not talk.is_empty():
					rm._walk_to(rm._px(talk[0]["stand"]), talk[0])
					for i in 240: await process_frame
				await _shot("room-" + key)
			rm.exited.emit()
			for i in 12: await process_frame
			if main.city == null:
				print("  FAIL did not return to the street from ", id)
				main._open_city("watch")
				for i in 12: await process_frame
	game.reset()
	quit()
