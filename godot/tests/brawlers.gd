extends SceneTree
## The other street brawlers: every pairing turns up, has its sheets, and is pictured.
func _initialize() -> void:
	await process_frame
	var Logic = load("res://scripts/battle_logic.gd")
	var seen := {}
	var fails := 0
	for i in 60:
		var b = Logic.incident_brawl()
		var names: Array = b.actors.filter(func(a): return a["team"] == "foe").map(func(a): return a["name"])
		seen[", ".join(names)] = b
		for f in b.scene["foes"]:
			if not ResourceLoader.exists(f["sheet"]): fails += 1; print("FAIL missing ", f["sheet"])
	print("pairings: ", seen.keys())
	if seen.size() != 3: fails += 1; print("FAIL expected three pairings")
	if OS.get_environment("SHOTS_DIR") != "":
		var n := 0
		for k in seen:
			var fight = load("res://scripts/battle.gd").new()
			fight.logic = seen[k]
			fight.logic.equip("nobby", 0)
			root.add_child(fight)
			for j in 40: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/brawl-%d.png" % n)
			n += 1
			fight.queue_free()
			for j in 3: await process_frame
	print("FAILS ", fails)
	quit(fails)
