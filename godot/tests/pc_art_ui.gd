extends SceneTree
## Run with --headless for assertions; set SHOTS_DIR with a display for captures.
const Looks = preload("res://scripts/looks.gd")
const UI = preload("res://scripts/ui.gd")
var checks := 0

func check(ok: bool, message: String) -> void:
	assert(ok, message)
	checks += 1

func settle() -> void:
	for i in 5: await process_frame

func capture(name: String) -> void:
	await settle()
	var dir := OS.get_environment("SHOTS_DIR")
	if dir != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir.path_join(name + ".png"))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	var before: Dictionary = game.state.duplicate(true)
	game.state = game.new_state()
	root.get_node("Audio").music_on = false
	root.get_node("Audio").effects_volume = 0.0
	root.size = Vector2i(1920, 1080)
	for folder in ["idle", "walk", "truncheon", "guard", "hit", "restrain", "down", "room"]:
		for id in Looks.ORDER:
			var look: Dictionary = Looks.LIST[id]
			var path: String = "res://assets/recruit/" if folder == "room" else "res://assets/recruit-hd/" + folder + "/"
			path += str(look["file"]) + "-body.webp"
			var source: Image = (load(path) as Texture2D).get_image()
			var texture: Texture2D = Looks.room_sheet(look) if folder == "room" else Looks.fight_sheet(look, folder)
			var composed: Image = texture.get_image()
			check(source.get_size() == composed.get_size(), "Sheet dimensions changed: " + path)
			var original := source.get_data()
			var pixels := composed.get_data()
			for a in range(3, pixels.size(), 4):
				assert(pixels[a] == original[a], "Armour changed silhouette: " + path)
			check(texture == (Looks.room_sheet(look) if folder == "room" else Looks.fight_sheet(look, folder)), "Composite cache missed")
	for i in 4:
		var mood: String = ["closed", "alert", "tired", "exhausted"][i]
		check(UI.organiser_texture(mood).region == Rect2(i * 128, 0, 128, 128), "Wrong imp atlas cell")
	var city = load("res://scripts/city.gd").new()
	root.add_child(city)
	city.set_process(false)
	city.imp_button = TextureButton.new()
	city.imp_clock = Label.new()
	city.imp_note = PanelContainer.new()
	city.imp_text = Label.new()
	city.add_child(city.imp_button)
	city.add_child(city.imp_clock)
	city.add_child(city.imp_note)
	city.imp_note.add_child(city.imp_text)
	city.imp_note.visible = false
	for sample in [[60.0, "tired"], [240.0, "exhausted"], [720.0, "alert"]]:
		game.state["clock"] = sample[0]
		city._tick_imp(0.0)
		check(city.imp_mood_shown == "closed", "Imp should be closed between reminders")
		city.show_organiser()
		city._tick_imp(0.0)
		check(city.imp_mood_shown == sample[1], "Imp ignores game time")
		check(city.imp_text.text.begins_with(city._clock_words()), "Reminder ignores game time")
		city._tick_imp(10.0)
		check(not city.imp_note.visible, "Reminder did not disappear")
	city.queue_free()
	await settle()
	var duty = load("res://scripts/duty.gd").new()
	root.add_child(duty)
	await capture("pc-recruitment")
	for id in Looks.ORDER:
		duty._select_look(id)
		check(duty.signup_look == id, "Recruit selection failed")
	duty.signup_name = "Mark"
	duty.show_oath()
	await capture("pc-oath")
	check(is_instance_valid(duty.oath_overlay), "Missing oath folio")
	var labels: Array = duty.oath_overlay.find_children("*", "Label", true, false)
	check(labels.any(func(l): return l.text == duty._browser_oath()), "Oath wording changed")
	duty.show_signup()
	await settle()
	check(duty.oath_overlay == null, "Oath overlay not cleared")
	check(duty.name_edit.text == "Mark", "Name lost when going back")
	duty.queue_free()
	await settle()
	game.state["recruit"] = {"name": "Mark", "look": "human"}
	var host := Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(host)
	var book = load("res://scripts/notebook.gd").open(host, game, null)
	await capture("pc-notebook")
	var left_rect: Rect2 = book.left.get_parent().get_global_rect()
	var right_rect: Rect2 = book.right.get_parent().get_global_rect()
	check(left_rect.end.x < right_rect.position.x, "Notebook text crosses the binding")
	for tab in book.TABS:
		book.show_tab(tab)
		await settle()
		check(book.tab == tab, "Tab did not open")
	book.notes = null # Do not save notes from a test.
	host.queue_free()
	await settle()
	var main = load("res://scripts/main.gd").new()
	# _screen can be exercised without opening the city or loading its paintings.
	root.add_child(main)
	await capture("pc-menu")
	var quit_buttons: Array = main.find_children("*", "Button", true, false).filter(func(b): return b.text == "Quit")
	check(quit_buttons.size() == 1, "Missing Quit action")
	var quit_button: Button = quit_buttons[0]
	var viewport_area: Rect2 = quit_button.get_parent().get_parent().get_global_rect()
	check(viewport_area.encloses(quit_button.get_global_rect()), "Title menu clips Quit")
	main.queue_free()
	game.state = before
	print("PC art UI: ", checks, " checks passed; 40 body/armour pairs checked")
	quit()
