extends SceneTree
## Pork, the horse and the spoons end with a meeting in the street (Mark, 13 Dec): Harga, Hobson's lad, Willikins.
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
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	game.state["clock"] = 700.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var extras: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/case-extras.json"))
	var Cast = load("res://scripts/cast.gd")
	for pair in [["CW-IN-01", "harga"], ["CW-IN-02", "stable-hand"], ["CW-IN-09", "ramkin-butler"]]:
		var id: String = pair[0]
		var f: Dictionary = extras[id]["_case"]["finale"]
		_check(Cast.has("street", str(f["who"])), id + ": " + str(f["name"]) + " has a painted figure")
		var kase: Dictionary = game.case_by_id(id)
		if game.active() != null: game.abandon()
		game.accept(kase)
		game.active()["clues"] = f["needs"].duplicate()
		if main.city != null:
			main.city.queue_free()
			main.city = null
		main.city_area = "watch-square"
		main._open_city("watch")
		var c = null
		for i in 240:
			await process_frame
			c = main.city
			if c != null and not c.job.is_empty(): break
		_check(c != null and str(c.job.get("kind", "")) == "meet", id + ": " + str(f["name"]) + " turns up to meet you")
		if c == null or c.job.is_empty(): continue
		for i in 20: await process_frame
		root.get_texture().get_image().save_png("/tmp/shots/meet-%s.png" % id)
		while c.talking():
			c.skip_talk() if c.has_method("skip_talk") else null
			await process_frame
		c.player.position = c.job["node"].position + Vector2(-40, 10)
		for i in 400:
			await process_frame
			if c.talking() and c.has_method("skip_talk"): c.skip_talk()
			if str(game.active().get("finale", "")) != "": break
		_check(str(game.active().get("finale", "")) == "caught", id + ": walk up and it's settled")
	print("FAILS ", fails)
	game.reset()
	quit()
