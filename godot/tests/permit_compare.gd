extends SceneTree
## Cheery's permit comparison: offered in the room after the seal, every row can be picked, a wrong
## pick shows nothing, the right one is ringed and kept with the case through reload and filing.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _shot(n: String) -> void:
	var dir: String = OS.get_environment("SHOTS_DIR")
	if dir == "": return
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir + "/permit-" + n + ".png")

func _picks(cmp: Control, side: String) -> Dictionary:
	var out := {}
	for b in cmp.find_children("pick-*", "Button", true, false):
		if b.get_parent().name == "doc-" + side: out[str(b.name).trim_prefix("pick-")] = b
	return out

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10: await process_frame
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var kase: Dictionary = game.case_by_id("CW-SC-03")
	game.accept(kase)
	var Compare = load("res://scripts/compare.gd")
	_check(not Compare.is_found(game, "permit-147"), "nothing noted at the start")
	# Since #398 the permit files only in full ("paper"): the 18/81, the clerk, the licence and the pad.
	var copied0: Dictionary = (kase["file"]["findings"] as Array).filter(func(f): return f["id"] == "paper")[0]
	_check(not game.submit(kase, copied0).get("ok", false), "before the comparison Colon will not take the report")

	# In the Guild Archives: record the seal, and the offer to compare appears.
	var data: Dictionary = main._room_for("archives").duplicate(true)
	data["door"] = "archives"
	var room = load("res://scripts/room.gd").new()
	root.add_child(room)
	room.build(data)
	for i in 30: await process_frame
	var lead = null
	for k in room.case_spots:
		if str(room.case_spots[k]["scene"]["id"]) == "seal": lead = room.case_spots[k]
	_check(lead != null, "the seal is on offer in the Guild Archives")
	if lead == null:
		quit(1); return
	room._case_scene(lead)
	for i in 6: await process_frame
	var offers: Array = room.shop_box.get_children().filter(func(b): return b is Button and (b as Button).text.contains("Cheery"))
	_check(offers.size() == 1, "after the seal the room offers: " + (offers[0].text if offers.size() == 1 else "nothing"))
	if offers.is_empty():
		quit(1); return
	offers[0].pressed.emit()
	for i in 6: await process_frame
	var cmp: Control = room.compare
	_check(cmp != null and is_instance_valid(cmp), "the two permits open side by side, indoors")
	var L := _picks(cmp, "left")
	var R := _picks(cmp, "right")
	_check(L.size() == 7 and R.size() == 7, "every row and the seal can be picked on both (%d and %d)" % [L.size(), R.size()])
	_check(cmp.marks.all(func(m): return not m.visible) and not cmp.note_line.visible, "before you pick: no rings, no note, no line at the bottom")
	# Same size, same height: the eye goes straight across.
	var dl: Control = cmp.find_child("doc-left", true, false)
	var dr: Control = cmp.find_child("doc-right", true, false)
	_check(dl.size.is_equal_approx(dr.size) and absf(dl.global_position.y - dr.global_position.y) < 0.5, "both permits the same size and level (%s at y %.1f, %s at y %.1f)" % [dl.size, dl.global_position.y, dr.size, dr.global_position.y])
	var win: Vector2 = Vector2(DisplayServer.window_get_size())
	var shown_w: float = dl.get_global_rect().size.x * win.x / cmp.get_viewport_rect().size.x
	print("     each permit is drawn %d px wide on a %dx%d screen" % [int(shown_w), int(win.x), int(win.y)])
	await _shot("before")
	# Wrong picks: on either document, nothing shows and nothing is saved.
	for w in ["holder", "street", "seal", "number"]:
		L[w].pressed.emit()
		R[w].pressed.emit()
	for i in 4: await process_frame
	_check(cmp.marks.all(func(m): return not m.visible) and not cmp.note_line.visible and not Compare.is_found(game, "permit-147"), "wrong picks show nothing and note nothing")
	# The right one, picked on the copy.
	R["delivery"].pressed.emit()
	for i in 30: await process_frame
	_check(cmp.marks.size() == 2 and cmp.marks.all(func(m): return m.visible), "the right pick rings the number on both permits")
	_check(cmp.note_line.visible and cmp.note_line.text == "Noted in book: permit 147, wrong number on the copy.", "one line at the bottom: " + cmp.note_line.text)
	_check(Compare.is_found(game, "permit-147"), "the finding is saved with the case")
	_check((game.active()["clues"] as Array).has("number"), "and it counts towards the report")
	await _shot("after")
	cmp.close()
	for i in 4: await process_frame
	_check(room.compare == null, "closing it puts you back in the room")
	room.queue_free()
	for i in 4: await process_frame

	# Save and reload.
	game.load_game()
	_check(Compare.is_found(game, "permit-147"), "still there after save and reload")
	# The notebook's Evidence page lists it, and opens it again already marked.
	var layer := CanvasLayer.new()
	layer.layer = 60
	root.add_child(layer)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(holder)
	var book: Control = load("res://scripts/notebook.gd").open(holder, game, null, "Evidence")
	for i in 6: await process_frame
	var entry: Button = book.find_child("compare-permit-147", true, false)
	_check(entry != null and entry.text.contains("No. 81"), "the Evidence page lists it: " + (entry.text if entry != null else "missing"))
	await _shot("evidence")
	if entry != null:
		entry.pressed.emit()
		for i in 6: await process_frame
		var again: Control = holder.get_child(holder.get_child_count() - 1)
		_check(again != book and again.marks.all(func(m): return m.visible) and again.note_line.visible, "opened again from the notebook, it is already ringed")
		again.close()
		for i in 4: await process_frame
	book.close()
	for i in 4: await process_frame
	# File the case: the finding stays.
	var copied: Dictionary = (kase["file"]["findings"] as Array).filter(func(f): return f["id"] == "paper")[0]
	_check(not game.submit(kase, copied).get("ok", false), "the wrong number alone is not enough: Colon wants the whole of it")
	for sc in kase["scenes"]:
		if sc["id"] == "clerk": game.play_scene(kase, sc)
	for k in ["key", "pad"]:
		if not game.active()["clues"].has(k): game.active()["clues"].append(k)
	var done: Dictionary = game.submit(kase, copied)
	_check(done.get("ok", false), "Colon accepts the report that uses it: " + str(done.get("reply", done.get("reject", ""))).left(60))
	for i in 4: await process_frame
	print("     filed: ", done.get("ok", "?"), " active now ", game.active() != null)
	book = load("res://scripts/notebook.gd").open(holder, game, null, "Evidence")
	for i in 6: await process_frame
	entry = book.find_child("compare-permit-147", true, false)
	_check(game.active() == null and entry != null, "after the case is filed the finding is still in the notebook")
	await _shot("evidence-filed")
	# A new game starts clean.
	game.reset()
	_check(not Compare.is_found(game, "permit-147"), "a new game starts with nothing noted")
	print("FAILS ", fails)
	quit(fails)
