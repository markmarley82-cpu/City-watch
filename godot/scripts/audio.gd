extends Node
## "Audio" autoload: scene music with crossfades, sound effects, and the
## player's settings (volumes, fullscreen), saved to user://settings.cfg.
## Music and sounds are the browser game's own (all CC0; credits beside them).
## Scene playlists follow dist/cw-team-v05.js.

const MUSIC_DIR := "res://assets/audio/music/"
const TRACKS := {
	"N01": "N01-medieval-exploration.mp3", "N02": "N02-medieval-harvest-season.mp3", "N03": "N03-medieval-king-s-feast.mp3",
	"N04": "N04-evening-fall-harp.mp3", "N05": "N05-folk-round.mp3", "N06": "N06-fairytale-waltz.mp3",
	"P01": "P01-village-consort.mp3", "P02": "P02-medieval-rejoicing.mp3", "P03": "P03-celtic-impulse.mp3",
	"P04": "P04-fantasy-lament-for-a-warrior-s-soul.mp3", "U01": "U01-town-theme-rpg.mp3",
}
const SCENES := {
	"title": ["U01"], "patrol": ["N01", "U01", "P01", "N05"], "market": ["N02", "P02", "N05", "U01"],
	"night": ["N04", "N06", "P04"], "interior": ["N06", "N04"], "tavern": ["N03", "N05", "P02"], "pursuit": ["P03"],
}
const FX := {
	"ui": ["fx/B03_paper-01.mp3"], "page": ["fx/page-turn-1.mp3", "fx/page-turn-2.mp3"], "book": ["fx/book-open.mp3"],
	"clue": ["fx/F10-01.mp3"], "reward": ["fx/F11-08.mp3"], "case-closed": ["fx/F11-10.mp3"], "whistle": ["fx/F11-20.mp3"],
	"arrest": ["fx/F10-07.mp3", "fx/F10-08.mp3"], "door-open": ["fx/B03_door-02.mp3"], "door-close": ["fx/B03_door-01.mp3"],
	"punch": ["fight/punch-1.mp3", "fight/punch-2.mp3", "fight/punch-3.mp3", "fight/punch-4.mp3"],
	"club": ["fight/club-1.mp3", "fight/club-2.mp3", "fight/club-3.mp3"], "heavy": ["fight/heavy-1.mp3", "fight/heavy-2.mp3"],
	"swish": ["fight/swish-1.mp3", "fight/swish-2.mp3", "fight/swish-3.mp3"], "block": ["fight/block-1.mp3", "fight/block-2.mp3"],
	"guard": ["fight/guard-1.mp3"], "fall": ["fight/fall-1.mp3", "fight/fall-2.mp3"], "bandage": ["fight/bandage-1.mp3"],
	"shove": ["fight/shove-1.mp3", "fight/shove-2.mp3"], "grit": ["fight/grit-1.mp3"],
	"step": ["fx/step-stone-1.mp3", "fx/step-stone-2.mp3", "fx/step-stone-3.mp3", "fx/step-stone-4.mp3"],
	"step-wood": ["fx/step-wood-1.mp3", "fx/step-wood-2.mp3", "fx/step-wood-3.mp3", "fx/step-wood-4.mp3"],
	# The living city (#534/#542): one-shots heard now and then in the street.
	"street-cry": ["ambience/street-cry-1.ogg", "ambience/street-cry-2.ogg", "ambience/street-cry-3.ogg", "ambience/street-cry-4.ogg",
		"ambience/street-cry-5.ogg", "ambience/street-cry-6.ogg", "ambience/street-cry-7.ogg", "ambience/street-cry-8.ogg"],
	"dog": ["ambience/dog-1.ogg", "ambience/dog-2.ogg", "ambience/dog-3.ogg", "ambience/dog-4.ogg"],
	"cart": ["ambience/cart-cobbles.ogg"], "bell": ["ambience/bell-hour.ogg"], "ravens": ["ambience/ravens.ogg"],
	"drunk": ["ambience/drunk-singing.ogg"],
}
const SETTINGS := "user://settings.cfg"

## Everything sits well back: music and sound are there for atmosphere, not to be noticed (Mark, 8 Dec 2026).
## The sliders in Settings still run from nothing to full; "full" is now this much of the old loudness.
const MUSIC_TRIM := 0.3
const EFFECTS_TRIM := 0.4
## Evens out the recordings (measured 15 Dec, mean loudness): most sit near -24 dB; the clue chime was near -39
## and barely heard, the reward and doors a little quiet, the whistle the loudest thing in the game.
const FX_LEVEL := {"street-cry": 0.5, "dog": 0.45, "cart": 0.6, "bell": 0.7, "ravens": 0.5, "drunk": 0.5, "clue": 4.0, "reward": 2.0, "door-open": 1.8, "door-close": 1.5, "ui": 1.5, "arrest": 1.4, "whistle": 0.6}
const AMBIENCE_TRIM := 0.3
var music_volume := 0.6
var effects_volume := 0.8
var music_on := true
var fullscreen := false
var display_mode := "windowed"   # "fullscreen" (borderless), "exclusive", "windowed"
var window_size := Vector2i(1600, 900)
var vsync := true
var lamp_light := true    # real lamp light at night and firelight indoors
var first_run := false
const WINDOW_SIZES := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]
const DISPLAY_MODES := [["fullscreen", "Fullscreen"], ["exclusive", "Exclusive fullscreen"], ["windowed", "Window"]]

## Keys: the first in each list is the one shown in prompts and the one you rebind.
const DEFAULT_KEYS := {
	# No walking keys: you walk by clicking (Mark, 15 Dec 2026).
	"interact": [KEY_E, KEY_SPACE, KEY_ENTER], "leave": [KEY_ESCAPE], "notebook": [KEY_N], "map": [KEY_M], "run": [KEY_SHIFT],
}
const KEY_LABELS := [["run", "Run (hold)"], ["interact", "Talk, look, go in"], ["leave", "Menu, back"], ["notebook", "Notebook"], ["map", "City map"]]
var keys := {}

var _players: Array = []
var _active := 0
var _scene := ""
var _track := ""
var _fx_pool: Array = []
var _fx_next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80
		p.finished.connect(_next_track)
		add_child(p)
		_players.append(p)
	for i in 6:
		var f := AudioStreamPlayer.new()
		add_child(f)
		_fx_pool.append(f)
	_load_settings()
	apply_keys()
	_apply_window()


# ---------------------------------------------------------------- settings

func _load_settings() -> void:
	keys = DEFAULT_KEYS.duplicate(true)
	var c := ConfigFile.new()
	if c.load(SETTINGS) != OK:
		# First run on a PC: start fullscreen.
		first_run = true
		if not OS.has_feature("web"):
			display_mode = "fullscreen"
			fullscreen = true
		return
	music_volume = c.get_value("audio", "music", music_volume)
	effects_volume = c.get_value("audio", "effects", effects_volume)
	music_on = c.get_value("audio", "music_on", music_on)
	fullscreen = c.get_value("display", "fullscreen", fullscreen)
	display_mode = c.get_value("display", "mode", "fullscreen" if fullscreen else "windowed")
	fullscreen = display_mode != "windowed"
	window_size = c.get_value("display", "window_size", window_size)
	vsync = c.get_value("display", "vsync", vsync)
	lamp_light = c.get_value("display", "lamp_light", lamp_light)
	for action in DEFAULT_KEYS:
		var saved = c.get_value("keys", action) if c.has_section_key("keys", action) else null
		if typeof(saved) == TYPE_ARRAY and not saved.is_empty():
			keys[action] = saved


func save_settings() -> void:
	var c := ConfigFile.new()
	c.load(SETTINGS)   # keep anything else stored there
	c.set_value("audio", "music", music_volume)
	c.set_value("audio", "effects", effects_volume)
	c.set_value("audio", "music_on", music_on)
	c.set_value("display", "fullscreen", fullscreen)
	c.set_value("display", "mode", display_mode)
	c.set_value("display", "window_size", window_size)
	c.set_value("display", "vsync", vsync)
	c.set_value("display", "lamp_light", lamp_light)
	for action in keys:
		c.set_value("keys", action, keys[action])
	c.save(SETTINGS)


# ---------------------------------------------------------------- keys

func apply_keys() -> void:
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		for code in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = code
			InputMap.action_add_event(action, ev)


func key_name(action: String) -> String:
	var list: Array = keys.get(action, [])
	if list.is_empty():
		return "?"
	return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(list[0]) if DisplayServer.get_name() != "headless" else list[0])


func hint(action := "interact") -> String:
	return "[%s]  " % key_name(action)


func rebind(action: String, code: int) -> void:
	## Make this the main key for an action; take it off any other action.
	for other in keys:
		if other != action and keys[other].has(code):
			keys[other].erase(code)
			if keys[other].is_empty():
				keys[other] = [keys[action][0]]   # swap, so nothing is left without a key
	var list: Array = keys[action]
	list.erase(code)
	if list.is_empty():
		list.append(code)
	else:
		list[0] = code
	keys[action] = list
	apply_keys()
	save_settings()


func reset_keys() -> void:
	keys = DEFAULT_KEYS.duplicate(true)
	apply_keys()
	save_settings()


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0, 1)
	if _players[_active].playing:
		_players[_active].volume_db = _db(music_volume * MUSIC_TRIM)
	save_settings()


func set_effects_volume(v: float) -> void:
	effects_volume = clampf(v, 0, 1)
	save_settings()


func set_music_on(on: bool) -> void:
	music_on = on
	if not on:
		for p in _players:
			p.stop()
		_track = ""
	else:
		var s := _scene
		_scene = ""
		scene(s if s != "" else "title")
	save_settings()


func set_fullscreen(on: bool) -> void:
	set_display_mode("fullscreen" if on else "windowed")


func set_display_mode(mode: String) -> void:
	display_mode = mode
	fullscreen = mode != "windowed"
	_apply_window()
	save_settings()


func set_window_size(size: Vector2i) -> void:
	window_size = size
	_apply_window()
	save_settings()


func set_lamp_light(on: bool) -> void:
	lamp_light = on
	load("res://scripts/city.gd").fancy_light = on
	load("res://scripts/room.gd").fancy_light = on
	save_settings()


func set_vsync(on: bool) -> void:
	vsync = on
	_apply_window()
	save_settings()


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("web"):
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	match display_mode:
		"exclusive":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		"fullscreen":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var screen := DisplayServer.window_get_current_screen()
			var area := DisplayServer.screen_get_usable_rect(screen)
			var size := Vector2i(mini(window_size.x, area.size.x), mini(window_size.y, area.size.y))
			DisplayServer.window_set_size(size)
			DisplayServer.window_set_position(area.position + (area.size - size) / 2)


func _db(v: float) -> float:
	return linear_to_db(maxf(v, 0.0001))


# ---------------------------------------------------------------- music

func scene(name: String) -> void:
	## Change the music to suit where you are; same scene keeps the track going.
	if name == _scene or not SCENES.has(name):
		return
	_scene = name
	if not music_on:
		return
	var list: Array = SCENES[name]
	if list.has(_track) and _players[_active].playing:
		return
	_play(list[randi() % list.size()])


func _play(id: String) -> void:
	var stream: AudioStream = load(MUSIC_DIR + TRACKS[id])
	if stream == null:
		return
	_track = id
	var old: AudioStreamPlayer = _players[_active]
	_active = 1 - _active
	var new: AudioStreamPlayer = _players[_active]
	new.stream = stream
	new.volume_db = -40
	new.play()
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(new, "volume_db", _db(music_volume * MUSIC_TRIM), 1.6)
	if old.playing:
		tw.tween_property(old, "volume_db", -60.0, 1.6)
		tw.chain().tween_callback(old.stop)


func _next_track() -> void:
	if not music_on or _scene == "":
		return
	var list: Array = SCENES[_scene]
	var choices := list.filter(func(t): return t != _track)
	_play((choices if not choices.is_empty() else list)[randi() % maxi(1, (choices if not choices.is_empty() else list).size())])


# ---------------------------------------------------------------- effects

func play(id: String, gain := 1.0) -> void:
	if effects_volume <= 0.001 or not FX.has(id):
		return
	var stream: AudioStream = load("res://assets/audio/" + _next_take(id))
	if stream == null:
		return
	var p: AudioStreamPlayer = _fx_pool[_fx_next]
	_fx_next = (_fx_next + 1) % _fx_pool.size()
	p.stream = stream
	p.volume_db = _db(effects_volume * gain * EFFECTS_TRIM * float(FX_LEVEL.get(id, 1.0)))
	p.play()


var _bags := {}     # id -> the takes not played yet this round
var _last_take := {}


func _next_take(id: String) -> String:
	## Every take in turn, shuffled, before any comes round again, and never the same one twice running
	## across rounds either (#543: the same footstep twice in a row).
	var files: Array = FX[id]
	if files.size() == 1:
		return files[0]
	var bag: Array = _bags.get(id, [])
	if bag.is_empty():
		bag = files.duplicate()
		bag.shuffle()
		if bag[0] == _last_take.get(id, ""):
			bag.push_back(bag.pop_front())
	var take: String = bag.pop_front()
	_bags[id] = bag
	_last_take[id] = take
	return take


# ---------------------------------------------------------------- the sound of the place

## Looping background layers (street, crowd, river, hearth, rain). Call ambience()
## with how loud each should be (0-1); anything left out fades away.
const AMBIENCE := {"city": "ambience/city-a.mp3", "crowd": "ambience/crowd-loop.mp3", "water": "ambience/water-a.mp3",
	"hearth": "ambience/hearth-a.mp3", "rain": "ambience/rain-a.mp3",
	# The living city (#534/#542): beds that come and go with the hour and the place.
	"dawn": "ambience/dawn-birds.ogg", "market": "ambience/market-day.ogg", "pub": "ambience/pub-night.ogg",
	"smithy": "ambience/smithy.ogg", "clacks": "ambience/clacks.ogg", "river": "ambience/river-ankh.ogg",
	"night": "ambience/night-quiet.ogg"}
var _amb := {}        # layer -> AudioStreamPlayer
var _amb_want := {}   # layer -> level


func ambience(levels: Dictionary) -> void:
	_amb_want = levels
	for layer in levels:
		if not _amb.has(layer) and AMBIENCE.has(layer) and float(levels[layer]) > 0.01:
			var stream: AudioStream = load("res://assets/audio/" + AMBIENCE[layer])
			if stream == null:
				continue
			if stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = true
			elif stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			var p := AudioStreamPlayer.new()
			p.stream = stream
			p.volume_db = -60.0
			add_child(p)
			p.play(randf() * 3.0)
			_amb[layer] = p


func _process(delta: float) -> void:
	for layer in _amb.keys():
		var p: AudioStreamPlayer = _amb[layer]
		var want: float = float(_amb_want.get(layer, 0.0)) * effects_volume * AMBIENCE_TRIM
		var now := db_to_linear(p.volume_db)
		now = move_toward(now, want, delta * 0.5)
		p.volume_db = _db(now)
		if want <= 0.001 and now <= 0.002:
			p.queue_free()
			_amb.erase(layer)
