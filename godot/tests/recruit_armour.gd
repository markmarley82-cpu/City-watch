extends SceneTree
## Run with Godot 4.3: godot --headless --path godot --script res://tests/recruit_armour.gd
## Optional SHOTS_DIR captures the actual signup and battle screens with a display.

const Looks := preload("res://scripts/looks.gd")
const Logic := preload("res://scripts/battle_logic.gd")
var failures := 0
var Battle

func _initialize() -> void:
	await process_frame
	Battle = load("res://scripts/battle.gd")
	var game = root.get_node("Game")
	game.save_path = "user://test-recruit-armour.json"
	game.state = game.new_state()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main._open_duty()
	var duty = main.duty
	for id in Looks.ORDER:
		var card: Control = duty.look_cards[id]
		var preview: AtlasTexture = card.get_child(0).get_child(0).texture
		_check(preview.atlas.resource_path == _fight_body(id, "idle"), id + " signup")
	duty._select_look("troll")
	duty.name_edit.text = "Armour Test"
	await _shot("recruit-signup")
	duty._sign()
	_check(game.state["recruit"]["look"] == "troll", "new recruit signed oath")
	duty.get_parent().queue_free()
	await process_frame

	for id in Looks.ORDER:
		var hp_before := 0
		for merit in [7, 8]:
			game.state["recruit"]["look"] = id
			game.state["merit"] = merit
			var layer := CanvasLayer.new()
			root.add_child(layer)
			var fight = Battle.new()
			fight.logic = Logic.bridge_lookout()
			fight.logic.equip(game.partner(), game.rank_level())
			layer.add_child(fight)
			var sprites: SpriteFrames = fight.sprites["you"].sprite_frames
			var hp: int = fight.logic.get_actor("you")["max_hp"]
			for anim in Battle.RECRUIT_FOLDERS:
				var body: String = _fight_body(id, Battle.RECRUIT_FOLDERS[anim])
				_check_frames(sprites, anim, body, merit == 8, id + " fight " + anim)
			if merit == 7:
				hp_before = hp
			else:
				_check(hp == hp_before + 5, id + " still gains 5 HP")
			if id in ["dwarf", "troll"]:
				await _shot("%s-battle-%d" % [id, merit])
			layer.queue_free()
			await process_frame

	for id in ["dwarf", "troll"]:
		game.state["recruit"]["look"] = id
		game.state["merit"] = 7
		main._open_city("watch")
		var street = main.city
		var pos: Vector2 = street.player.position
		main._open_room(main.rooms[0])
		var room = main.room
		var body := "res://assets/recruit/" + str(Looks.LIST[id]["file"]) + "-body.webp"
		for merit in [7, 8, 7]:
			game.state["merit"] = merit
			game.save_game()
			for actor in [street.player_sprite, room.player_sprite]:
				for anim in [&"idle", &"walk"]:
					_check_frames(actor.sprite_frames, anim, body, merit == 8, id + " street or room " + anim)
		_check(street.player.position == pos, id + " keeps street position")
		room.queue_free()
		street.queue_free()
		main.room = null
		main.city = null
		await process_frame

	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	print("Recruit armour checks: ", failures, " failures")
	quit(1 if failures else 0)


func _fight_body(id: String, pose: String) -> String:
	return "res://assets/recruit-hd/" + pose + "/" + str(Looks.LIST[id]["file"]) + "-body.webp"


func _check_frames(frames: SpriteFrames, anim: StringName, body: String, armoured: bool, label: String) -> void:
	var tex := (frames.get_frame_texture(anim, 0) as AtlasTexture).atlas
	var bare := load(body) as Texture2D
	_check(tex.get_size() == bare.get_size(), label + " retains atlas dimensions")
	_check((tex == bare) != armoured, label + " rank texture")
	if armoured:
		_check(tex.get_image().get_data() != bare.get_image().get_data(), label + " visibly changes atlas pixels")
	for i in frames.get_frame_count(anim):
		_check((frames.get_frame_texture(anim, i) as AtlasTexture).atlas == tex, label + " consistent across frames")


func _check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)


func _shot(name: String) -> void:
	var dir := OS.get_environment("SHOTS_DIR")
	if dir.is_empty():
		return
	for i in 3:
		await process_frame
	root.get_texture().get_image().save_png(dir.path_join(name + ".png"))
