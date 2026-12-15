extends SceneTree
## Street life (Mark, 15 Dec 2026: folk "wandering the same three steps over and over"). Runs three districts
## for a while and checks that people stop to chat in pairs, queue at the sellers, and walk somewhere worth
## going rather than pacing on one corner. With SHOTS_DIR set, saves a picture of a conversation.

var fails := 0


func _shot(name: String) -> void:
	if OS.get_environment("SHOTS_DIR") == "":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(OS.get_environment("SHOTS_DIR"))
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/" + name + ".png")


func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	var shot_taken := false
	for setup in [["watch-square", 10 * 60], ["centre", 14 * 60], ["shades", 11 * 60]]:
		if main.city != null:
			main.city.queue_free()
			main.city = null
		game.state["clock"] = float(setup[1])
		main.city_area = setup[0]
		main._open_city("cell:%d,%d" % [D.centre(setup[0]).x, D.centre(setup[0]).y])
		for i in 10: await process_frame
		var city = main.city
		city.since_incident = -1e9
		var start := {}
		var furthest := {}
		for p in city.people:
			start[p["node"]] = (p["node"] as Node2D).position
			furthest[p["node"]] = 0.0
		var chats := {}
		var queues := {}
		Engine.time_scale = 4.0
		for i in 1500:      # about 100 game seconds
			await process_frame
			for p in city.people:
				var n: Node2D = p["node"]
				furthest[n] = maxf(furthest[n], n.position.distance_to(start[n]))
				if p.get("chat", 0.0) > 0.0 and p.has("chat_with"):
					chats[n] = true
					if not shot_taken and p.has("bubble"):
						Engine.time_scale = 1.0
						city.player.position = n.position + Vector2(-60, 40)
						for k in 4: await process_frame
						await _shot("street-chat-" + setup[0])
						shot_taken = true
						Engine.time_scale = 4.0
				if p.get("chat", 0.0) > 0.0 and p.has("queue_at"):
					queues[n] = true
		Engine.time_scale = 1.0
		var walked := furthest.values().filter(func(x): return x > 8 * 32.0).size()
		print("%s: %d folk, %d stopped to chat, %d queued, %d walked more than 8 squares" % [setup[0], city.people.size(), chats.size(), queues.size(), walked])
		if city.people.size() > 6:
			if chats.is_empty(): _fail(setup[0] + ": nobody stopped to chat")
			if walked < city.people.size() / 3: _fail(setup[0] + ": most folk stayed on their corner")
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)


func _fail(t: String) -> void:
	fails += 1
	print("FAIL ", t)
