extends SceneTree
## Headless check: every room opens, the entry is standable, every hotspot is reachable.
## Run: godot --headless --script res://tests/smoke.gd

func _initialize() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var fails := 0
	for r in main.rooms:
		var room = load("res://scripts/room.gd").new()
		root.add_child(room)
		room.build(r)
		var entry: Vector2 = room._px(r["entry"])
		if not room.can_stand(entry):
			print("FAIL ", r["id"], ": entry blocked"); fails += 1
		for h in r["hotspots"]:
			var path: Array = room.pathfind(entry, room._px(h["stand"]))
			if path.is_empty():
				print("FAIL ", r["id"], ": can't reach ", h["id"]); fails += 1
		print("ok ", r["id"], " walkable=", room.walkable.size())
		room.free()
	print("FAILS ", fails)
	quit(1 if fails else 0)
