extends SceneTree
## The title screen's update line: checking, then "Up to date" or "A newer build is ready" with Update now.
## SHOTS_DIR set: a picture of the title with the button.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _find(n: Node, want: String):
	for k in n.find_children("*", "", true, false):
		if (k is Label or k is Button) and str(k.text).contains(want): return k
	return null

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	main.updater = load("res://scripts/updater.gd").new()
	main.updater.force = true
	main.updater.latest = {"sha": "def5678", "pck": 10, "exe": 5}
	main.add_child(main.updater)
	root.add_child(main)
	for i in 10: await process_frame
	main.updater.here = "abc1234"      # after it has read its own stamp
	main._show_title()
	for i in 10: await process_frame
	var note = _find(main.menu_layer, "newer build is ready")
	var btn = _find(main.menu_layer, "Update now")
	_check(note != null and str(note.text).contains("def5678") and str(note.text).contains("abc1234"), "says a newer build is ready, and which")
	_check(btn != null, "with an Update now button")
	if OS.get_environment("SHOTS_DIR") != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/update-title.png")
	main.updater.latest = {"sha": "abc1234"}
	main._show_title()
	for i in 10: await process_frame
	_check(_find(main.menu_layer, "Up to date (build abc1234)") != null and _find(main.menu_layer, "Update now") == null, "same build: Up to date, no button")
	print("FAILS ", fails)
	quit(1 if fails else 0)
