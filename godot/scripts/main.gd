extends Node2D
## City Watch (Godot) - first slice: walk around the street shops from the browser game.
## Picks a room from a list, then hands over to room.gd.

const RoomScene := preload("res://scripts/room.gd")

var rooms: Array = []
var menu_layer: CanvasLayer
var room  # room.gd instance


func _ready() -> void:
	_setup_input()
	var text := FileAccess.get_file_as_string("res://data/rooms.json")
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Could not read data/rooms.json")
		return
	rooms = parsed["rooms"]
	_show_menu()


func _setup_input() -> void:
	# Keyboard controls, added in code so they don't need setting up in the editor.
	var keys := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E, KEY_SPACE, KEY_ENTER],
		"leave": [KEY_ESCAPE],
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = code
			InputMap.action_add_event(action, ev)


func _show_menu() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)

	var bg := ColorRect.new()
	bg.color = Color("1a140d")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	center.add_child(box)

	var title := Label.new()
	title.text = "City Watch: The Lantern Files"
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("f3e6c4"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var sub := Label.new()
	sub.text = "Godot test build: pick a shop to walk around in"
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color("c9b58a"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)

	var first: Button = null
	for r in rooms:
		var b := Button.new()
		b.text = r["name"]
		b.custom_minimum_size = Vector2(320, 56)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_open_room.bind(r))
		grid.add_child(b)
		if first == null:
			first = b

	var help := Label.new()
	help.text = "WASD or arrows to walk, or click where to go.   E to look / talk.   Esc to leave."
	help.add_theme_font_size_override("font_size", 18)
	help.add_theme_color_override("font_color", Color("a8987a"))
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(help)

	if first:
		first.grab_focus()


func _open_room(data: Dictionary) -> void:
	menu_layer.queue_free()
	menu_layer = null
	room = RoomScene.new()
	add_child(room)
	room.build(data)
	room.exited.connect(_on_room_exited)


func _on_room_exited() -> void:
	room.queue_free()
	room = null
	_show_menu()
