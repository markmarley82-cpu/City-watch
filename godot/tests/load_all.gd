extends SceneTree
## Every script and data file loads: no compile errors, no broken JSON.
func _initialize() -> void:
	await process_frame
	var bad := 0
	for dir in ["res://scripts", "res://data"]:
		for f in DirAccess.get_files_at(dir):
			var p: String = str(dir) + "/" + str(f)
			if f.ends_with(".gd"):
				var s = load(p)
				if s == null or not (s as GDScript).can_instantiate():
					print("FAIL script ", p); bad += 1
			elif f.ends_with(".json"):
				var j = JSON.new()
				if j.parse(FileAccess.get_file_as_string(p)) != OK:
					print("FAIL json ", p, " line ", j.get_error_line(), ": ", j.get_error_message()); bad += 1
	print("FAILS ", bad)
	quit(1 if bad else 0)
