extends Node
## Keeps the Windows game up to date with the latest build on GitHub (Mark, 11 December 2026).
##
## Every build is stamped with the commit it was built from (res://data/build.json, written by
## tools/build-godot-windows.sh). The release "godot-pc-latest" carries version.json beside the game files.
## check() reads version.json; if it names a different build, update() downloads CityWatch.pck (and
## CityWatch.exe if that changed) next to the game as *.new, then hands over to a little batch file that
## waits for the game to close, swaps the files in and starts the game again. Saves live in the user's
## AppData folder, so an update never touches them.

signal checked(state: String, detail: String)   # "latest", "newer", "offline", "dev"
signal progress(fraction: float, text: String)
signal failed(text: String)

const BASE := "https://github.com/markmarley82-cpu/City-watch/releases/download/godot-pc-latest/"
const FILES := ["CityWatch.pck", "CityWatch.exe"]

var here := "dev"          # the build this game was made from
var latest: Dictionary = {}
var _queue: Array = []
var _http: HTTPRequest
var _busy := false
var force := false          # tests: behave like a stamped Windows build


func _ready() -> void:
	var b = JSON.parse_string(FileAccess.get_file_as_string("res://data/build.json")) if FileAccess.file_exists("res://data/build.json") else null
	if b is Dictionary:
		here = str(b.get("sha", "dev"))


func can_update() -> bool:
	## Only a stamped Windows build updates itself; running from the editor or on Linux never does.
	return force or (OS.has_feature("windows") and OS.has_feature("template") and here != "dev")


func game_dir() -> String:
	return OS.get_executable_path().get_base_dir()


func check() -> void:
	if not can_update():
		checked.emit("dev", "")
		return
	if _busy:
		return
	if not latest.is_empty():      # already asked this session: answer at once
		checked.emit("latest" if str(latest["sha"]) == here else "newer", here if str(latest["sha"]) == here else str(latest["sha"]))
		return
	_busy = true
	_http = HTTPRequest.new()
	_http.timeout = 15.0
	add_child(_http)
	_http.request_completed.connect(_on_version, CONNECT_ONE_SHOT)
	if _http.request(BASE + "version.json?t=%d" % Time.get_unix_time_from_system()) != OK:
		_done_http()
		checked.emit("offline", "")


func _on_version(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_done_http()
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		checked.emit("offline", "")
		return
	var v = JSON.parse_string(body.get_string_from_utf8())
	if not (v is Dictionary) or str(v.get("sha", "")) == "":
		checked.emit("offline", "")
		return
	latest = v
	if str(v["sha"]) == here:
		checked.emit("latest", here)
	else:
		checked.emit("newer", str(v["sha"]))


func update() -> void:
	## Download what changed, next to the game, then restart into it.
	if latest.is_empty() or _busy:
		return
	_queue = ["CityWatch.pck"]
	var exe_hash := FileAccess.get_sha256(OS.get_executable_path())
	if str(latest.get("exe_sha256", "")) != "" and exe_hash != str(latest["exe_sha256"]):
		_queue.append("CityWatch.exe")
	_busy = true
	_next_file()


func _next_file() -> void:
	if _queue.is_empty():
		_busy = false
		_restart_into_update()
		return
	var name: String = _queue[0]
	_http = HTTPRequest.new()
	_http.download_file = game_dir().path_join(name + ".part")
	_http.use_threads = true
	_http.download_chunk_size = 1 << 20
	add_child(_http)
	_http.request_completed.connect(_on_file.bind(name), CONNECT_ONE_SHOT)
	if _http.request(BASE + name) != OK:
		_fail("Couldn’t start the download.")


func _process(_delta: float) -> void:
	if _http != null and is_instance_valid(_http) and _http.download_file != "" and not _queue.is_empty():
		var got := _http.get_downloaded_bytes()
		var size := int(latest.get(_queue[0].get_extension(), 0))
		if size <= 0:
			size = _http.get_body_size()
		if size > 0:
			progress.emit(clampf(float(got) / float(size), 0.0, 1.0), "Downloading %s: %d of %d MB" % [
				"the game" if _queue[0].ends_with(".pck") else "the program", got >> 20, size >> 20])


func _on_file(result: int, code: int, _h: PackedStringArray, _b: PackedByteArray, name: String) -> void:
	var part := game_dir().path_join(name + ".part")
	_done_http()
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		DirAccess.remove_absolute(part)
		_fail("The download didn’t finish. Your game is unchanged; try again later.")
		return
	var want := int(latest.get(name.get_extension(), 0))
	var f := FileAccess.open(part, FileAccess.READ)
	var have := f.get_length() if f != null else 0
	f = null
	if want > 0 and have != want:
		DirAccess.remove_absolute(part)
		_fail("The download came out the wrong size. Your game is unchanged; try again later.")
		return
	DirAccess.rename_absolute(part, game_dir().path_join(name + ".new"))
	_queue.pop_front()
	_next_file()


func _restart_into_update() -> void:
	## A batch file waits for this game to close, swaps the new files in and starts it again.
	progress.emit(1.0, "Installing the update…")
	var dir := game_dir()
	var bat := dir.path_join("city-watch-update.bat")
	var f := FileAccess.open(bat, FileAccess.WRITE)
	if f == null:
		_fail("Couldn’t write the update helper next to the game.")
		return
	f.store_string(batch_text(dir, OS.get_process_id()))
	f = null
	OS.create_process("cmd.exe", ["/c", bat.replace("/", "\\")])
	get_tree().quit()


func batch_text(dir: String, pid: int) -> String:
	var lines := [
		"@echo off",
		"cd /d \"%s\"" % dir.replace("/", "\\"),
		":wait",
		"tasklist /FI \"PID eq %d\" 2>nul | find \"%d\" >nul && (ping -n 2 127.0.0.1 >nul & goto wait)" % [pid, pid],
	]
	for n in FILES:
		lines.append("if exist \"%s.new\" move /Y \"%s.new\" \"%s\" >nul" % [n, n, n])
	lines.append("start \"\" \"CityWatch.exe\"")
	lines.append("del \"%~f0\"")
	return "\r\n".join(lines) + "\r\n"


func _fail(text: String) -> void:
	_busy = false
	_queue.clear()
	for n in FILES:
		DirAccess.remove_absolute(game_dir().path_join(n + ".part"))
	failed.emit(text)


func _done_http() -> void:
	_busy = false
	if _http != null and is_instance_valid(_http):
		_http.queue_free()
	_http = null
