extends SceneTree
## #513: a lamp behind a house must not shine on the roof in front of it. The three lamps reported
## (Lantern Row, Watch Square, Treacle Mine Road) are hidden or have their light moved off the roof;
## lamps out in the open still light the street; moths keep away from hidden lamps.

var fails := 0


func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://lb.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 1380.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var C = load("res://scripts/city.gd")
	var D = load("res://scripts/districts.gd")
	# [the lamp, where to stand well away from it so no see-through window opens round it]
	var probes := [[Vector2(1055.9, 1785.2), Vector2(1316, 2100), "Lantern Row"], [Vector2(-196, 3180), Vector2(-196, 3600), "Watch Square"],
		[Vector2(-4600.1, 3353.2), Vector2(-4300, 3700), "Treacle Mine Road"]]
	for pr in probes:
		var spot = D.spot_anywhere(C.to_cell(pr[1]), 10)
		main.city_area = D.best_for(spot, "")
		if main.city != null:
			main.city.queue_free(); main.city = null
		main._open_city("cell:%d,%d" % [spot.x, spot.y])
		for i in 90: await process_frame
		var city = main.city
		var lights: Array = city.data["lights"]
		var k: int = -1
		for i in lights.size():
			if Vector2(lights[i][0], lights[i][1]).distance_to(pr[0]) < 1.0:
				k = i
		check(k >= 0, "%s: the reported lamp is loaded" % pr[2])
		if k < 0:
			continue
		var at = city.lamp_light_at(k)
		check(at == null or not city._lamp_occluder(at, (at as Vector2).y - C.LAMP_FRONT) is Array,
			"%s: its light is not on a roof (%s)" % [pr[2], str(at)])
		check(city.lamp_ground_hidden(k), "%s: the ground under it is found to be behind a building" % pr[2])
		var open := 0
		var lit := 0
		for i in lights.size():
			if not city.lamp_hidden(i):
				open += 1
			if city.lamp_light_at(i) != null:
				lit += 1
		check(open > lights.size() / 2 and lit > lights.size() / 2,
			"%s: most lamps still show (%d of %d) and light (%d)" % [pr[2], open, lights.size(), lit])
		for i in 60: await process_frame
		var bad := 0
		for i in city.street_life.moths:
			if city.lamp_hidden(int(i)):
				bad += 1
		check(bad == 0, "%s: no moths round a hidden lamp" % pr[2])
	print("FAILS ", fails)
	quit(fails)
