extends SceneTree
## Run with the desktop renderer and --resolution 1280x720, 1920x1080 or
## 3840x2160: godot --path godot --script res://tests/title_menu.gd
## Optional -- screenshot prefix directory via SHOTS_DIR.

var failures := 0


func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	var audio = root.get_node("Audio")
	audio.music_on = false
	audio.effects_volume = 0.0
	game.state = game.new_state()
	var scene := load("res://scenes/main.tscn") as PackedScene
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	_check_menu(main, "New game")
	var shots := OS.get_environment("SHOTS_DIR")
	if shots != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		print("Captured %dx%d" % [shot.get_width(), shot.get_height()])
		_check(shot.save_png(shots.path_join("menu-%dx%d.png" % [shot.get_width(), shot.get_height()])) == OK,
			"menu screenshot saved")

	game.state["recruit"] = {"name": "Title test", "look": "human"}
	main._show_title()
	await process_frame
	await process_frame
	_check_menu(main, "Continue")
	print("TITLE MENU FAILS %d" % failures)
	quit(failures)


func _check_menu(main: Node, first: String) -> void:
	var title := _label(main.menu_layer, "City Watch")
	var subtitle := _label(main.menu_layer, "The Lantern Files")
	var button := _button(main.menu_layer, first)
	var logo := false      # the lantern badge (#428) carries both lines now
	for n in main.menu_layer.find_children("*", "TextureRect", true, false):
		if (n as TextureRect).texture != null and (n as TextureRect).texture.resource_path.ends_with("title-logo.webp"): logo = true
	_check((logo or (title != null and subtitle != null)) and button != null, first + ": title and menu present")
	if title == null or subtitle == null or button == null:
		return
	_check(root.gui_get_focus_owner() == button, first + ": initial keyboard focus is still on the button")
	var t := _text_rect(title)
	var s := _text_rect(subtitle)
	var b := button.get_global_rect()
	var view := root.get_visible_rect()
	_check(t.has_area() and s.has_area() and t.end.y <= s.position.y and s.end.y < b.position.y,
		first + ": both title lines fit above the menu")
	_check(view.encloses(t) and view.encloses(s), first + ": text fits inside the viewport")
	# In the 16:9 title painting, these safe bounds keep clear of the figure and moon.
	var safe := Rect2(view.size * Vector2(0.23, 0.035), view.size * Vector2(0.54, 0.26))
	_check(safe.encloses(t) and safe.encloses(s), first + ": title is within the empty sky")


func _text_rect(label: Label) -> Rect2:
	var box := label.get_global_rect()
	var font := label.get_theme_font("font")
	var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
	return Rect2(Vector2(box.get_center().x - width / 2.0, box.position.y), Vector2(width, box.size.y))


func _label(node: Node, words: String) -> Label:
	for n in node.find_children("*", "Label", true, false):
		if n.text == words:
			return n as Label
	return null


func _button(node: Node, words: String) -> Button:
	for n in node.find_children("*", "Button", true, false):
		if n.text == words:
			return n as Button
	return null


func _check(ok: bool, message: String) -> void:
	print(("ok   " if ok else "FAIL ") + message)
	if not ok:
		failures += 1
