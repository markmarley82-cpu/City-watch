extends SceneTree
func _initialize() -> void:
	await process_frame
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 3: await process_frame
	var open := 0
	var shut: Array = []
	for area in ["watch-square", "centre", "hidepark", "shades", "south", "northwest", "east"]:
		for d in JSON.parse_string(FileAccess.get_file_as_string("res://data/city-%s.json" % area))["doors"]:
			if d["id"] == "watch" or main._room_for(d["id"]) != null: open += 1
			elif not shut.has(d["name"]): shut.append(d["name"])
	print("open ", open, " shut ", shut.size(), " waiting on art: ", main.SHOP_DOORS.keys().filter(func(k): return main._room_for(k) == null))
	quit()
