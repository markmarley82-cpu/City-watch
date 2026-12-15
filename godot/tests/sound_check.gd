extends SceneTree
## The sounds added on 15 Dec actually play: crowd and pub music in a pub, a murmur where you eat, boots on the
## boards indoors (stone in the grand places), rain in the street when it rains, and the louder clue chime.
var fails := 0
func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func played(audio, needle: String) -> bool:
	for p in audio._fx_pool:
		if p.stream != null and needle in p.stream.resource_path and p.playing: return true
	return false

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	var audio = root.get_node("Audio")
	audio.effects_volume = 1.0
	audio.music_on = true
	game.save_path = "user://sound.json"
	game.reset()
	game.state["recruit"] = {"name": "S", "look": "human"}
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	for spec in [["lm-bucket", "tavern", 0.35], ["lm-curry-gardens", "interior", 0.15], ["lm-shop-stationer", "interior", 0.0]]:
		var r0 = main.rooms.filter(func(x): return x["id"] == spec[0])[0]
		main._open_room(r0.duplicate(true))
		for i in 10: await process_frame
		check(audio._scene == spec[1], "%s plays %s music (got %s)" % [spec[0], spec[1], audio._scene])
		check(is_equal_approx(float(audio._amb_want.get("crowd", 0.0)), spec[2]), "%s crowd level %.2f" % [spec[0], spec[2]])
		var rm = main.room
		rm._walk_to(rm.player.position + Vector2(-220, -60), null)
		var heard := false
		var want := "step-stone" if rm._stone_floor() else "step-wood"
		for i in 90:
			await process_frame
			if played(audio, want): heard = true
		check(heard, "%s: footsteps (%s) while walking" % [spec[0], want])
		rm.exited.emit()
		for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("cell:136,158")
	for i in 30: await process_frame
	var c = main.city
	c.street_life.rain = 0.8
	for i in 30: await process_frame
	check(float(audio._amb_want.get("rain", 0.0)) > 0.3, "rain sound when it rains (level %.2f)" % float(audio._amb_want.get("rain", 0.0)))
	c.street_life.rain = 0.0
	for i in 10: await process_frame
	check(float(audio._amb_want.get("rain", 0.0)) < 0.01, "no rain sound when dry")
	audio.play("clue")
	var clue_db := -99.0
	for p in audio._fx_pool:
		if p.stream != null and "F10-01" in p.stream.resource_path: clue_db = p.volume_db
	audio.play("page")
	var page_db := -99.0
	for p in audio._fx_pool:
		if p.stream != null and "page-turn" in p.stream.resource_path: page_db = p.volume_db
	check(clue_db > page_db + 10.0, "clue chime played louder to make up for the quiet recording (%.1f vs %.1f dB)" % [clue_db, page_db])
	print("SOUND CHECK FAILS ", fails)
	game.reset()
	quit(1 if fails else 0)
