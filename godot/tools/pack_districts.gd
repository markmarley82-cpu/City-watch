extends SceneTree
## Packs each district's pictures into its own .pck for the web build, so the
## phone downloads a district only when you walk into it.
##   godot --headless --script res://tools/pack_districts.gd -- <out dir> <name> [name...]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0]
	for name in args.slice(1):
		var dir := "res://assets/city/%s" % name
		var pk := PCKPacker.new()
		pk.pck_start(out_dir.path_join("city-%s.pck" % name))
		var n := 0
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".import"):
				continue
			var imp := ConfigFile.new()
			imp.load(dir.path_join(f))
			var ctex: String = imp.get_value("remap", "path", "")
			if ctex == "":
				continue
			pk.add_file(dir.path_join(f), ProjectSettings.globalize_path(dir.path_join(f)))
			pk.add_file(ctex, ProjectSettings.globalize_path(ctex))
			n += 1
		pk.flush()
		print(name, ": ", n, " pictures")
	quit()
