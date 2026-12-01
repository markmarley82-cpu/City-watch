extends SceneTree
## Plays every route through the Bridge case, checking each step is offered first.
## Run: godot --headless --script res://tests/bridge.gd

var game
var fails := 0

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	var opening := ["alarm", "carter", "chase", "collar"]
	_route("observe, Hobb arrested", opening, "won", ["paid", "notice", "tally", "observe", "collector", "order", "reopen", "confront", "arrest"], "won", ["file-proved"], 6, "organiser-proved")
	_route("observe, Hobb repays", opening, "won", ["paid", "tally", "notice", "observe", "collector", "order", "reopen", "confront", "repay", "file-proved"], "", [], 6, "organiser-proved")
	_route("lookout and Hobb both escape", opening, "lost", ["paid", "notice", "tally", "observe", "collector", "order", "reopen", "confront", "arrest"], "escaped", ["file-proved"], 5, "organiser-proved")
	_route("clear the notice straight away", opening, "won", ["paid", "notice", "clear", "file-relief"], "", [], 3, "passage-reopened")
	_route("watch the collector, then reopen", opening, "won", ["paid", "notice", "observe", "collector", "reopen", "file-relief"], "", [], 3, "collector-observed")
	# Standing down clears the case.
	game.reset()
	var b = load("res://scripts/bridge_case.gd").new(game)
	b.start()
	for id in ["alarm", "carter", "chase"]:
		_do(b, id)
	b.act("stand-down")
	if b.started():
		_fail("stand-down left the case running")
	game.reset()
	print("FAILS ", fails)
	quit(1 if fails else 0)


func _route(name: String, first: Array, lookout: String, middle: Array, hobb: String, last: Array, merit: int, outcome: String) -> void:
	game.reset()
	var b = load("res://scripts/bridge_case.gd").new(game)
	b.start()
	for id in first:
		if not _do(b, id): return
	b.fight_over("lookout", lookout)
	for id in middle:
		if not _do(b, id): return
	if hobb != "":
		b.fight_over("hobb", hobb)
	for id in last:
		if not _do(b, id): return
	var c = b.state()
	if c["status"] != "filed" or c["outcome"] != outcome or game.merit() != merit:
		_fail("%s: ended %s / %s with %d merit (wanted %s, %d)" % [name, c["status"], c.get("outcome"), game.merit(), outcome, merit])
	else:
		print("ok   ", name, ": ", b._filed_line(), "  +", merit, " merit")


func _do(b, id: String) -> bool:
	var offered: Array = b.page()["actions"].map(func(a): return a[0])
	if not offered.has(id):
		_fail("'%s' not offered; offered %s" % [id, offered])
		return false
	b.act(id)
	return true


func _fail(text: String) -> void:
	fails += 1
	print("FAIL ", text)
