extends SceneTree
## Godot 4.3: --resolution 1280x720 --script res://tests/room_closed_door.gd
var fails := 0
func check(ok: bool, name: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", name)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://room-closed-door-test.json"
	game.reset()
	game.state["recruit"] = {"name": "Room test", "look": "human"}
	game.state["clock"] = 720.0
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	for id in ["street-cobbler", "street-smithy"]:
		var fixture: Dictionary = main.rooms.filter(func(r): return r["id"] == id)[0].duplicate(true)
		var old_entry := Vector2(fixture["entry"][0] * 1536, fixture["entry"][1] * 1024)
		main._open_room(fixture)
		await process_frame
		var rm = main.room
		var stop: Vector2 = rm.player.position
		check(stop.distance_to(old_entry) > 18.0, id + " entrance feet inside the closed leaf")
		check(rm.can_stand(stop) and not rm._on_exit_door(stop), id + " stands on interior flooring")
		check(rm._nearest_spot().get("kind") == "exit", id + " E still offers leave")
		check(rm._closed_door != null and rm._closed_door.get_index() < rm.actors.get_index(), id + " art layer is behind people")
		check(not rm.can_stand(Vector2(1162, 685)), id + " no walking onto the closed leaf")
		var spot: Vector2 = rm._px(rm.hotspots[0]["stand"])
		check(not rm.pathfind(spot, stop).is_empty(), id + " can walk up to the threshold from interior")
		var dir := OS.get_environment("SHOTS_DIR")
		if not dir.is_empty():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(dir.path_join(id + "-closed-entry-720.png"))
		rm.exited.emit()
		await process_frame
	game.reset()
	print("ROOM CLOSED DOOR FAILS ", fails)
	quit(fails)
