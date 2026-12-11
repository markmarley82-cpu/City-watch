extends SceneTree
## Godot 4.3: --resolution 1280x720 --script res://tests/room_keeper_priority.gd
var fails := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", message)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://room-keeper-test.json"
	game.reset()
	game.state["recruit"] = {"name": "Room test", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var fixture: Dictionary = main.rooms.filter(func(r): return r["id"] == "lm-shop-cobbler")[0].duplicate(true)
	main._open_room(fixture)
	await process_frame
	var rm = main.room
	var clue: Dictionary = rm.hotspots[0]
	var talk: Dictionary = rm.hotspots[-1]
	check(not rm.markers[clue["id"]].visible, "flavour marker starts hidden")
	# Move just the synthetic test target to overlap this real sprite, while leaving game data untouched.
	var feet: Vector2 = rm._px(fixture["npc"]["position"])
	var at := feet - Vector2(0, rm.human_height * 0.56)
	clue["stand"] = [(at.x) / rm.W, (at.y + rm.human_height * 0.2) / rm.H]
	rm.markers[clue["id"]].get_parent().position = at
	check(rm._on_keeper(at), "fixture overlaps keeper")
	check(rm._click_spot(at) == talk, "without a live case, clicking keeper talks")
	rm.case_spots[clue["id"]] = {"label": "Test clue"}
	rm.markers[clue["id"]].texture = load("res://scripts/ui.gd").pointer(true)
	rm.markers[clue["id"]].show()
	check(rm._click_spot(at) == clue, "case marker over keeper wins")
	check(rm._click_spot(rm._keeper_top()) == talk, "keeper can still be clicked above case")
	var dir := OS.get_environment("SHOTS_DIR")
	if not dir.is_empty():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir.path_join("keeper-clue-overlap-720.png"))
	game.reset()
	print("ROOM KEEPER PRIORITY FAILS ", fails)
	quit(fails)
