extends SceneTree
## Run from godot/: godot --headless --script res://tests/loading_screen.gd

class InputProbe extends Node:
	var received := 0

	func _input(_event: InputEvent) -> void:
		received += 1


var failures := 0
var game: Node
var main: Node
var probe: InputProbe


func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-loading-screen-%d.json" % OS.get_process_id()
	game.state = game.new_state()
	var audio = root.get_node("Audio")
	audio.music_on = false
	audio.effects_volume = 0.0
	probe = InputProbe.new()
	root.add_child(probe)
	_start_main()

	var start := _button(main.menu_layer, "New game")
	_check(start != null, "new game button exists")
	if start == null:
		_finish()
		return
	start.pressed.emit()
	var oath := _button(main.duty, "Take the oath")
	_check(oath != null, "recruit can take the oath")
	if oath == null:
		_finish()
		return
	oath.pressed.emit()
	await process_frame
	var signature: LineEdit = main.duty.name_edit
	var sign := _button(main.duty, "Sign the oath")
	_check(signature != null and sign != null, "signature and signing button exist")
	if signature == null or sign == null:
		_finish()
		return
	signature.text = "Loading test"
	signature.text_changed.emit(signature.text)
	sign.pressed.emit()
	await _verify_transition("oath", true)
	main.free()
	main = null
	await process_frame

	game.state["where"] = {"area": "watch-square", "cell": [93, 180]}
	_start_main()
	var resume := _button(main.menu_layer, "Continue")
	_check(resume != null, "saved recruit can Continue")
	if resume != null:
		resume.pressed.emit()
		await _verify_transition("Continue", false)
	_finish()


func _start_main() -> void:
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)


func _verify_transition(trigger: String, check_art: bool) -> void:
	var screen = main.loading_screen
	_check(screen != null and screen.visible, trigger + ": overlay immediately present")
	_check(main.city != null and not main.city.built, trigger + ": overlay precedes city build")
	if screen == null:
		return
	var started: int = screen.started_ms
	_check(not main.city.is_processing(), trigger + ": city does not poll input under the overlay")
	_check_input_blocked(trigger)
	if check_art:
		var seen := {}
		_check(screen.lines.size() == 32, "all 32 editable lines are loaded")
		for i in range(32):
			screen._refresh(i * 4.0)
			seen[screen.quote.text] = true
			_check(screen.quote_index == i, "one new quote per four seconds")
		_check(seen.size() == 32, "rotation does not repeat")
		screen._refresh(128.0)
		_check(screen.quote_index == 31, "last quote is held when the deck is exhausted")
		screen._refresh(0.0)
		var first: int = screen.frame_index
		screen._refresh(8.0)
		_check(first == 0 and screen.frame_index == 16, "indeterminate hourglass cycles")
		screen.set_progress(0.75)
		_check(screen.frame_index == 23, "measured progress selects the corresponding atlas cell")
		screen.set_progress(-1.0)
		screen._refresh(0.0)

	var deadline := started + 15000
	while main.loading_screen != null and Time.get_ticks_msec() < deadline:
		if main.city != null and main.city.built:
			_check(not main.city.is_processing(), trigger + ": built city still waits behind overlay")
		await process_frame
	_check(main.city != null and main.city.built, trigger + ": street is ready")
	_check(main.loading_screen == null, trigger + ": overlay disappears after the street is ready")
	_check(Time.get_ticks_msec() - started >= 1000, trigger + ": visible at least one second")
	_check(main.city != null and main.city.is_processing(), trigger + ": walk input resumes")


func _check_input_blocked(trigger: String) -> void:
	var before := probe.received
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.physical_keycode = KEY_ESCAPE
	key.pressed = true
	root.push_input(key, true)
	key.pressed = false
	root.push_input(key, true)
	var mouse := InputEventMouseButton.new()
	mouse.position = Vector2(30, 30)
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	root.push_input(mouse, true)
	mouse.pressed = false
	root.push_input(mouse, true)
	_check(probe.received == before, trigger + ": mouse and keyboard do not reach the game")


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


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _finish() -> void:
	if is_instance_valid(main):
		main.free()
	probe.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("FAILS ", failures)
	quit(1 if failures else 0)
