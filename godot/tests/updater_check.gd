extends SceneTree
## The updater (scripts/updater.gd): reads the build stamp, tells a newer build from the same one, and writes a
## batch file that waits for the game to close, swaps both files in and restarts. (No network here: the
## version note is fed in directly; the real download runs only on Windows.)
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _initialize() -> void:
	await process_frame
	var U = load("res://scripts/updater.gd")
	var u = U.new()
	root.add_child(u)
	await process_frame
	_check(u.here == "dev" and not u.can_update(), "a development copy is stamped dev and never updates itself")
	u.here = "abc1234"
	var seen := []
	u.checked.connect(func(st, d): seen.append([st, d]))
	u._on_version(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), '{"sha": "abc1234", "pck": 10, "exe": 5}'.to_utf8_buffer())
	_check(seen[-1][0] == "latest", "same build: up to date")
	u.latest = {}
	u._on_version(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), '{"sha": "def5678", "pck": 10, "exe": 5}'.to_utf8_buffer())
	_check(seen[-1] == ["newer", "def5678"], "a different build: newer one ready")
	u._on_version(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray())
	_check(seen[-1][0] == "offline", "no connection: says it couldn't check")
	var bat: String = u.batch_text("C:/Games/City Watch", 4242)
	_check(bat.contains("cd /d \"C:\\Games\\City Watch\"") and bat.contains("PID eq 4242"), "the helper waits for this game to close")
	_check(bat.contains("move /Y \"CityWatch.pck.new\" \"CityWatch.pck\"") and bat.contains("move /Y \"CityWatch.exe.new\" \"CityWatch.exe\""), "then swaps both files in")
	_check(bat.contains("start \"\" \"CityWatch.exe\"") and bat.contains("\r\n"), "and starts the game again (Windows line endings)")
	print(bat)
	print("FAILS ", fails)
	quit(1 if fails else 0)
