extends SceneTree
## Rooms with a night painting use it after dusk (and no orange tint on top); by day the daylight one.
## SHOTS_DIR set: a picture of each, noon and night.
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
	var n := 0
	for r in main.rooms:
		if not r.has("night"):
			continue
		n += 1
		for clock in [720.0, 1350.0]:
			game.state["clock"] = clock
			main._open_room(r)
			for i in 8: await process_frame
			var rm = main.room
			var night: bool = clock > 1000.0
			_check(rm.painted_night == night and rm.painting.resource_path == (str(r["night"]["image"]) if night else str(r["image"])), "%s at %s: the %s painting" % [r["id"], "night" if night else "noon", "night" if night else "daylight"])
			if OS.get_environment("SHOTS_DIR") != "":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/dn-%s-%s.png" % [OS.get_environment("SHOTS_DIR"), r["id"], "night" if night else "noon"])
			rm.exited.emit()
			for i in 5: await process_frame
	_check(n == 9, "nine rooms have a night painting (%d)" % n)
	print("FAILS ", fails)
	quit(1 if fails else 0)
