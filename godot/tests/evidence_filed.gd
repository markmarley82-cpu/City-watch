extends SceneTree
## #404: filing a case keeps what you found. Evidence shows it under "Earlier cases", opened with a click; the
## current case still comes first; old saves that never stored clues show nothing made up.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _text(n: Node) -> String:
	var out := ""
	for c in n.find_children("*", "", true, false):
		if c is Label: out += c.text + "\n"
		elif c is Button: out += c.text + "\n"
	return out

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	var kase = null
	for c in game.all_cases():
		if str(c["title"]).contains("Bell"): kase = c
	game.accept(kase)
	var first: String = kase["clues"].keys()[0]
	game.active()["clues"].append(first)
	var f = null
	for x in kase["file"]["findings"]:
		if x.get("outcome") == "full" or f == null: f = x
	for k in f.get("requires", []):
		if not game.active()["clues"].has(k): game.active()["clues"].append(k)
	game.submit(kase, f)
	game.save_game(); game.load_game()
	_check(game.state["completed"][kase["id"]].get("clues", []).has(first), "the filed case keeps its clues through a reload")
	game.state["completed"]["CW-OLD"] = {"title": "An old one", "finding": "x", "outcome": "full", "merit": 1}
	var holder := Control.new()
	root.add_child(holder)
	var nb = load("res://scripts/notebook.gd").open(holder, game, null, "Evidence")
	for i in 3: await process_frame
	var t := _text(nb.left)
	var want: String = game.clue_text(kase, first)
	_check(t.contains("Earlier cases") and t.contains(str(kase["title"])) and not t.contains(want), "Earlier cases lists it, closed")
	var b = nb.left.find_child("filed-" + str(kase["id"]), true, false)
	b.pressed.emit()
	for i in 3: await process_frame
	_check(_text(nb.left).contains(want), "click it: the clue is there to read")
	_check(not _text(nb.left).contains("An old one"), "an old save with nothing stored shows nothing made up")
	print("FAILS ", fails)
	quit(1 if fails else 0)
