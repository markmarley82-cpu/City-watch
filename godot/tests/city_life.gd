extends SceneTree
## City life: errands by time of day, greetings, shops shut at night, background sound.
func _initialize() -> void:
	await process_frame
	Engine.time_scale = 4.0
	var game = root.get_node("Game")
	var audio = root.get_node("Audio")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var D = load("res://scripts/districts.gd")
	for setup in [["centre", 9 * 60], ["shades", 19 * 60], ["hidepark", 23 * 60 + 30]]:
		game.state["clock"] = float(setup[1])
		main.city_area = setup[0]
		main._open_city("cell:%d,%d" % [D.centre(setup[0]).x, D.centre(setup[0]).y])
		for i in 10: await process_frame
		var c = main.city
		c.since_incident = -1e9
		c.cross_cool = 1e9
		var errands := 0
		var went_in := 0
		var greeted := 0
		var shot := false
		for i in 1500:
			await process_frame
			if i % 100 == 0:
				# Walk up to somebody.
				for p in c.people:
					if p["node"].visible and p.get("greeted", 0.0) == 0.0:
						c.player.position = p["node"].position + Vector2(30, 10)
						c.greet_cool = 0.0
						break
			for p in c.people:
				if p.has("errand") and not p.has("e_seen"):
					p["e_seen"] = true
					errands += 1
				if p.get("inside", 0.0) > 0.0 and not p.has("i_seen"):
					p["i_seen"] = true
					went_in += 1
				for ch in p["node"].get_children():
					if ch is Label and not ch.has_meta("seen"):
						ch.set_meta("seen", true)
						greeted += 1
						if not shot:
							shot = true
							for j in 3: await process_frame
							root.get_texture().get_image().save_png("/home/claude/qa/life-%s.png" % setup[0])
		var shut: Array = c.doors.filter(func(d): return c._shut_for_night(d)).map(func(d): return d["name"])
		print(setup[0], " ", c._time_of_day(), " mood ", c.mood(), ": errands ", errands, ", went indoors ", went_in, ", greetings ", greeted, ", out of sight ", c.people.filter(func(p): return not p["node"].visible).size(), "/", c.people.size(), ", shut for night ", shut.size(), ", sound ", audio._amb.keys())
	game.reset()
	quit()
