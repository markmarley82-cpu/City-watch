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
}
const SETTINGS := "user://settings.cfg"

var music_volume := 0.6
var effects_volume := 0.8
var music_on := true
var fullscreen := false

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
	_apply_window()


# ---------------------------------------------------------------- settings

func _load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(SETTINGS) != OK:
		return
	music_volume = c.get_value("audio", "music", music_volume)
	effects_volume = c.get_value("audio", "effects", effects_volume)
	music_on = c.get_value("audio", "music_on", music_on)
	fullscreen = c.get_value("display", "fullscreen", fullscreen)


func save_settings() -> void:
	var c := ConfigFile.new()
	c.set_value("audio", "music", music_volume)
	c.set_value("audio", "effects", effects_volume)
	c.set_value("audio", "music_on", music_on)
	c.set_value("display", "fullscreen", fullscreen)
	c.save(SETTINGS)


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0, 1)
	if _players[_active].playing:
		_players[_active].volume_db = _db(music_volume)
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
	fullscreen = on
	_apply_window()
	save_settings()


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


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
	tw.tween_property(new, "volume_db", _db(music_volume), 1.6)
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
	var files: Array = FX[id]
	var stream: AudioStream = load("res://assets/audio/" + files[randi() % files.size()])
	if stream == null:
		return
	var p: AudioStreamPlayer = _fx_pool[_fx_next]
	_fx_next = (_fx_next + 1) % _fx_pool.size()
	p.stream = stream
	p.volume_db = _db(effects_volume * gain)
	p.play()
