extends SceneTree
## A room that comes with a painted floor plan: you can stand where it is white, not where it is black,
## and you can walk from the door to a spot across the room.
func _initialize() -> void:
	await process_frame
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var base: Dictionary = {}
	for r in main.rooms:
		if r["id"] == "street-cooper": base = r.duplicate(true)
	var plan: String = OS.get_environment("PLAN") if OS.get_environment("PLAN") != "" else "res://assets/rooms/zz-test-walk.webp"
	base.erase("floor"); base.erase("obstacles")
	base["walk"] = plan
	base["front"] = base["image"]
	main._open_room(base)
	for i in 10: await process_frame
	var rm = main.room
	print("door ", rm.can_stand(rm._px(base["entry"])), " wall ", rm.can_stand(Vector2(100, 100)), " squares ", rm.walkable.size())
	var spot = rm.hotspots[0]
	rm._walk_to(rm._px(spot["stand"]), spot)
	print("route ", rm.route.size() > 0)
	for i in 300: await process_frame
	print("ok ", rm.can_stand(rm._px(base["entry"])) and not rm.can_stand(Vector2(100, 100)) and rm.walkable.size() > 300)
	quit()
