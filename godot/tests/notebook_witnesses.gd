extends SceneTree
## Run: godot --path godot --resolution 1280x720 --script res://tests/notebook_witnesses.gd

const Notebook = preload("res://scripts/notebook.gd")
const Bridge = preload("res://scripts/bridge_case.gd")

var game
var fails := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		printerr("FAIL: " + message)


func _visible_text(node: Node) -> String:
	var result := ""
	for child in node.get_children():
		if child is Label:
			result += child.text + "\n"
		result += _visible_text(child)
	return result


func _run() -> void:
	game = root.get_node("Game")
	game.save_path = "user://notebook-witness-test-%d.json" % OS.get_process_id()
	game.reset()
	var b := Bridge.new(game)
	var c: Dictionary = game.case_by_id("CW-SC-03")
	game.accept(c)
	game.play_scene(c, c["scenes"][0])
	_check(game.witness_statements(c, game.active()).is_empty(), "a seal inspection is not a witness")
	var scene: Dictionary = c["scenes"][1]
	var spoken: Dictionary = game.play_scene(c, scene)
	var records: Array = game.witness_statements(c, game.active())
	_check(records.size() == 1, "driver recorded once, not before the interview")
	if records.is_empty():
		quit(1)
		return
	var driver: Dictionary = records[0]
	_check(driver["speaker"] == spoken["speaker"] and driver["text"] == spoken["text"], "exact in-game statement retained")
	_check(driver["place"] == game.place_name(scene["place"]), "interview place retained")
	var legacy: Dictionary = game.active().duplicate(true)
	legacy.erase("witnesses")
	_check(game.witness_statements(c, legacy) == records, "older active save recovers heard statements")
	game.load_game()
	_check(game.witness_statements(c, game.active()) == records, "active statement survives reload")

	var owner := Control.new()
	root.add_child(owner)
	owner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var book: Control = Notebook.open(owner, game, b, "Witnesses")
	await process_frame
	_check(_visible_text(book.right).contains(driver["text"]), "right page shows the real statement")
	_check(_visible_text(book.right).contains(driver["place"]), "right page shows meeting location")
	# The permit files only in full since #398: the licence and the pad as well.
	for k in ["seal", "clerk", "number", "key", "pad"]:
		if not game.active()["clues"].has(k): game.active()["clues"].append(k)
	_check(game.submit(c, (c["file"]["findings"] as Array).filter(func(f): return f["id"] == "paper")[0])["ok"], "playable filing result")
	game.load_game()
	_check(game.active() == null and game.state["completed"][c["id"]]["witnesses"] == records, "filing and reload preserve the statement")

	b.start()
	b.act("alarm")
	_check(b.witness_statements().is_empty(), "opening case does not reveal witness before interview")
	b.act("carter")
	b.fight_over("lookout", "won")
	_check(b.witness_statements().size() == 1, "carter shows after the interview and fight")
	b.act("paid")
	b.act("tally")
	b.act("file-relief")
	game.load_game()
	_check(b.witness_statements().size() == 2, "both opening case statements survive filing and reload")

	book.show_tab("Witnesses")
	var picker: OptionButton = book.find_child("witness-case", true, false)
	_check(picker.get_item_text(0) == "No case in hand", "opens at current case")
	var found := false
	for idx in range(1, picker.item_count):
		if picker.get_item_text(idx) == "Filed: " + str(c["title"]):
			picker.select(idx)
			picker.item_selected.emit(idx)
			found = true
			break
	await process_frame
	_check(found and _visible_text(book.right).contains(driver["text"]), "filed permit statement can be reopened from Witnesses")
	for idx in range(1, picker.item_count):
		if picker.get_item_text(idx) == "Filed: " + Bridge.TITLE:
			picker.select(idx)
			picker.item_selected.emit(idx)
			break
	var people := book.find_child("witness-list", true, false)
	if people.get_child_count() == 2:
		(people.get_child(1) as Button).pressed.emit()
	_check(_visible_text(book.right).contains("Lower Broad Way"), "selecting another witness replaces the right page")
	for page in [book.left, book.right]:
		var bounds: Rect2 = page.get_parent().get_global_rect()
		for node in page.get_children():
			if node is Control:
				_check(node.get_global_rect().end.x <= bounds.end.x + 1.0, "page contents stay in their column")
	var raincoat: Dictionary = game.all_cases().filter(func(entry): return entry["title"] == "A Receipt for a Raincoat")[0]
	game.accept(raincoat)
	for item in raincoat["scenes"]:
		if item.has("choice"):
			var option: Dictionary = item["choice"]["options"][0]
			var result: Dictionary = game.choose(raincoat, item, option)
			var chosen: Dictionary = game.witness_statements(raincoat, game.active())[0]
			_check(chosen["text"] == item["text"] and chosen["follow_up"] == result["text"], "choice keeps the heard statement and only the chosen response")
			break
	book.show_tab("Witnesses")
	await process_frame
	picker = book.find_child("witness-case", true, false)
	_check(picker.get_item_text(0) == raincoat["title"], "active case takes priority over filed cases")
	var old_case := {"title": "Old report", "at": 0}
	game.state["completed"]["old"] = old_case
	book.show_tab("Witnesses")
	picker = book.find_child("witness-case", true, false)
	for idx in range(picker.item_count):
		if picker.get_item_text(idx) == "Filed: Old report":
			picker.select(idx)
			picker.item_selected.emit(idx)
			break
	_check(_visible_text(book.left).contains("No statements were saved"), "old filed reports do not invent testimony")
	book.show_tab("Evidence")
	_check(_visible_text(book.right).contains("On your belt"), "switching back to Evidence remains unchanged")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("WITNESSES: %d checks, %d failures" % [checks, fails])
	quit(0 if fails == 0 else 1)
