extends SceneTree
## Run: godot --headless --path godot --script res://tests/recruit_options.gd
## Set SHOTS_DIR to capture the signup and oath screens with a display.

const Looks := preload("res://scripts/looks.gd")
var failures := 0

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-recruit-options.json"
	for id in Looks.ORDER:
		game.state = game.new_state()
		var main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		main._open_duty()
		var duty = main.duty
		await process_frame
		_check(root.gui_get_focus_owner() == duty.look_cards["human"], "keyboard starts on a look")
		_check(duty.look_cards["human"].find_valid_focus_neighbor(SIDE_RIGHT) == duty.look_cards["human-female"], "right arrow reaches second look")
		for look_id in Looks.ORDER:
			var card: Button = duty.look_cards[look_id]
			var pic: TextureRect = card.get_child(0).get_child(0)
			var preview: AtlasTexture = pic.texture
			var image := preview.atlas.get_image().get_region(Rect2i(0, 0, 256, 192))
			_check(Rect2i(preview.region).encloses(image.get_used_rect()), look_id + " unclipped preview")
		duty.look_cards[id].pressed.emit()
		var recruit_name := "W".repeat(24) if id == "human-dark" else "Recruit " + str(id)
		duty.name_edit.text = recruit_name
		if id == "troll":
			await _shot("signup")
		_press(duty.page, "Take the oath")
		await process_frame
		_check(duty._browser_oath() == FileAccess.get_file_as_string("res://data/oath.txt").strip_edges(), "approved oath text")
		var signature: Label = duty.folio.get_child(0).get_child(2)
		var signature_width := signature.get_theme_font("font").get_string_size(signature.text, HORIZONTAL_ALIGNMENT_LEFT, -1, signature.get_theme_font_size("font_size")).x
		_check(signature.text.ends_with(recruit_name) and signature_width <= signature.size.x, id + " full name fits the oath")
		_press(duty.folio, "Back")
		await process_frame
		_check(duty.signup_look == id and duty.name_edit.text == recruit_name, id + " kept when returning from oath")
		duty.name_edit.text_submitted.emit(recruit_name)
		await process_frame
		if id == "troll":
			await _shot("oath")
		_press(duty.folio, "Sign the oath")
		game.load_game()
		_check(game.state.get("recruit", {}).get("look") == id and game.state.get("recruit", {}).get("name") == recruit_name, id + " saved and reloaded")
		duty._bridge_act("alarm")
		await process_frame
		var city = main.city
		var look: Dictionary = Looks.LIST[id]
		var street_sheet := Looks.room_sheet(look)
		for anim in [&"idle", &"walk"]:
			_check_frames(city.player_sprite.sprite_frames, anim, street_sheet, id + " street")
		var start: Vector2 = city.player.position
		var from: Vector2i = city.to_cell(start)
		for off in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
			city.walk_to(city.to_world(from + off))
			if not city.route.is_empty():
				break
		await create_timer(0.20).timeout
		_check(city.player.position.distance_to(start) > 1.0, id + " can walk")
		main._open_room(main.rooms[0])
		for anim in [&"idle", &"walk"]:
			_check_frames(main.room.player_sprite.sprite_frames, anim, street_sheet, id + " room")
		main.room.queue_free()
		main.room = null
		main._city_fight("lookout")
		await process_frame
		var fight = _find_fight(main)
		_check(fight != null, id + " entered combat")
		if fight != null:
			for anim in fight.RECRUIT_FOLDERS:
				var sheet := Looks.fight_sheet(look, fight.RECRUIT_FOLDERS[anim])
				_check_frames(fight.sprites["you"].sprite_frames, anim, sheet, id + " combat")
		main.queue_free()
		await process_frame
		print("Checked recruit option ", id)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("Recruit option checks: ", failures, " failures")
	quit(1 if failures else 0)


func _press(page: Node, text: String) -> void:
	var button := _find_button(page, text)
	_check(button != null, "Missing button: " + text)
	if button != null:
		button.pressed.emit()


func _find_button(page: Node, text: String) -> Button:
	for child in page.get_children():
		if child is Button and (child.text == text or child.text == "›  " + text):
			return child
		var found := _find_button(child, text)
		if found != null:
			return found
	return null


func _find_fight(main: Node) -> Control:
	for layer in main.get_children():
		if layer is CanvasLayer:
			for child in layer.get_children():
				if child.has_method("_recruit_frames"):
					return child
	return null


func _check_frames(frames: SpriteFrames, anim: StringName, expected: Texture2D, label: String) -> void:
	_check(frames.get_frame_count(anim) == 6, label + " " + anim + " has all frames")
	var atlas := (frames.get_frame_texture(anim, 0) as AtlasTexture).atlas
	_check(atlas.get_image().get_data() == expected.get_image().get_data(), label + " " + anim + " displays saved look")
	for i in frames.get_frame_count(anim):
		var frame := frames.get_frame_texture(anim, i) as AtlasTexture
		_check(frame.atlas == atlas and int(frame.region.position.x) == i * int(frame.region.size.x), label + " frame registration")


func _shot(name: String) -> void:
	var dir := OS.get_environment("SHOTS_DIR")
	if not dir.is_empty():
		for i in 3:
			await process_frame
		root.get_texture().get_image().save_png(dir.path_join(name + ".png"))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)
