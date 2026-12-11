extends SceneTree
## Godot 4.3: --resolution 1280x720 --script res://tests/room_cobbler_boots.gd
var fails := 0
func check(ok: bool, name: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", name)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://room-boots-test.json"
	game.reset()
	game.state["recruit"] = {"name": "Room test", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	for id in ["street-cobbler", "lm-shop-cobbler"]:
		var fixture: Dictionary = main.rooms.filter(func(r): return r["id"] == id)[0]
		main._open_room(fixture)
		await process_frame
		var rm = main.room
		var pairs: Array = rm.hotspots.filter(func(h): return "thick stitched boots" in str(h["text"]))
		check(pairs.size() == 1, id + " the write-up points at two different pairs")
		var talk: Dictionary = rm.hotspots.filter(func(h): return h["kind"] == "talk")[0]
		rm._use(talk)
		check("less today" in rm.dialogue_text.text and "next winter" in rm.dialogue_text.text, id + " cobbler contrasts up-front and replacement costs")
		var dir := OS.get_environment("SHOTS_DIR")
		if not dir.is_empty():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dir.path_join(id + "-boots-720.png"))
		rm.exited.emit()
		await process_frame
	game.reset()
	print("ROOM COBBLER BOOTS FAILS ", fails)
	quit(fails)
