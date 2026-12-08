extends SceneTree
## Run from godot/: godot --headless --script res://tests/signup_flow.gd

var failures := 0
var closed_count := 0
var outside_count := 0


func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-signup-flow-%d.json" % OS.get_process_id()
	game.state = game.new_state()
	var audio = root.get_node("Audio")
	audio.music_on = false
	audio.effects_volume = 0.0
	audio.keys = audio.DEFAULT_KEYS.duplicate(true)
	audio.apply_keys()

	var duty = load("res://scripts/duty.gd").new()
	duty.closed.connect(func(): closed_count += 1)
	duty.go_outside.connect(func(): outside_count += 1)
	root.add_child(duty)
	await process_frame
	var sidebar := _sidebar(duty)
	var next := _button(duty.page, "Take the oath")
	_check(sidebar != null and sidebar.get_child_count() == 6, "all six side controls exist")
	_check(sidebar != null and not sidebar.is_visible_in_tree(), "side controls hidden at signup")
	_check(duty.name_edit == null and duty.page.find_children("*", "LineEdit", true, false).is_empty(), "no name box at signup")
	_key(KEY_ESCAPE)
	_check(closed_count == 0 and duty.folio == null, "Escape cannot leave signup")
	_check(next != null, "signup can advance to the oath")
	if next == null:
		_finish(game, duty)
		return
	duty.look_cards["dwarf"].pressed.emit()
	next.pressed.emit()
	await process_frame

	var signature: LineEdit = duty.name_edit
	var sign := _button(duty.folio, "Sign the oath")
	var back := _button(duty.folio, "Back")
	_check(signature != null and sign != null and back != null, "oath has a signature field and controls")
	if signature == null or sign == null or back == null:
		_finish(game, duty)
		return
	_check(sidebar != null and not sidebar.is_visible_in_tree(), "side controls hidden on oath")
	_check(signature.get_theme_color("font_color") == duty.INK, "signature is dark ink")
	var words := FileAccess.get_file_as_string("res://data/oath.txt").strip_edges()
	var oath_visible := false
	for label in duty.folio.find_children("*", "Label", true, false):
		if label.text == "“" + words + "”":
			oath_visible = true
	_check(not words.is_empty() and oath_visible, "folio displays the supplied oath verbatim")
	_key(KEY_ESCAPE)
	_check(closed_count == 0 and is_instance_valid(duty.folio), "Escape cannot leave the oath")
	back.grab_focus()
	_key(KEY_TAB)
	_check(root.gui_get_focus_owner() == signature, "Tab reaches the signature")
	back.grab_focus()
	_mouse_click(signature.get_global_rect().get_center())
	_check(root.gui_get_focus_owner() == signature, "mouse reaches the signature")

	for invalid in ["", "   ", "73-!"]:
		signature.text = invalid
		signature.text_changed.emit(invalid)
		_check(sign.disabled, "blank or non-letter input disables signing")
		_key(KEY_ENTER)
		_check(not game.has_recruit() and outside_count == 0, "Enter cannot sign without a letter")

	var name := "  É  "
	signature.text = name
	signature.text_changed.emit(name)
	_check(not sign.disabled, "one Unicode letter enables signing")
	_key(KEY_ENTER)
	_check(outside_count == 1, "Enter signs and continues outside once")
	_check(sidebar != null and sidebar.is_visible_in_tree(), "all six side controls return when sworn")
	game.load_game()
	_check(game.state.get("recruit", {}) == {"name": "É", "look": "dwarf"}, "trimmed name and selected look persist across reload")
	_finish(game, duty)


func _sidebar(duty: Node) -> Control:
	# Only the duty sidebar has a direct Leave button.
	for child in duty.get_children():
		if child is VBoxContainer and _button(child, "Leave") != null:
			return child
	return null


func _button(node: Node, caption: String) -> Button:
	if node == null:
		return null
	for child in node.get_children():
		if child is Button and (child.text == caption or child.text == "›  " + caption):
			return child
		var found := _button(child, caption)
		if found != null:
			return found
	return null


func _key(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = true
	root.push_input(event, true)
	var up := event.duplicate() as InputEventKey
	up.pressed = false
	root.push_input(up, true)


func _mouse_click(position: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = position
	event.global_position = position
	event.pressed = true
	root.push_input(event, true)
	var up := event.duplicate() as InputEventMouseButton
	up.pressed = false
	root.push_input(up, true)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _finish(game: Node, duty: Control) -> void:
	duty.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("FAILS ", failures)
	quit(1 if failures else 0)
