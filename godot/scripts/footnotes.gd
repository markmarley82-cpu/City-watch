extends RefCounted
## The narrator: dry footnotes that slide in at the bottom with an asterisk.
## Lines come from the browser game (data/footnotes.json, from dist/cw-footnotes.js).
## No repeats: place lines on first and second visits only; event lines are
## shuffled and each used once before any repeats; a cooldown between ordinary
## footnotes (the first of each kind skips it). What's been seen is saved.

const COOLDOWN_S := 60.0
const SHOW_S := 7.0
const UI := preload("res://scripts/ui.gd")

static var _data: Dictionary
static var _last_shown := -1000.0


static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/footnotes.json"))
	return _data


static func _memory(game) -> Dictionary:
	if not game.state.has("footnotes"):
		game.state["footnotes"] = {"places": {}, "events": {}, "kinds": []}
	return game.state["footnotes"]


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


static func for_place(game, place_text: String) -> String:
	## A place line, on the first and second visit only.
	var mem := _memory(game)
	for id in data()["places"]:
		var p: Dictionary = data()["places"][id]
		var re := RegEx.new()
		if re.compile("(?i)" + str(p["match"])) != OK or re.search(place_text) == null:
			continue
		var n: int = int(mem["places"].get(id, 0))
		if n >= p["lines"].size():
			return ""
		mem["places"][id] = n + 1
		return p["lines"][n]
	return ""


static func for_event(game, kind: String, ignore_cooldown := false) -> String:
	var lines: Array = data()["events"].get(kind, [])
	if lines.is_empty():
		return ""
	var mem := _memory(game)
	var first: bool = not mem["kinds"].has(kind)
	if not first and not ignore_cooldown and _now() - _last_shown < COOLDOWN_S:
		return ""
	var used: Array = mem["events"].get(kind, [])
	if used.size() >= lines.size():
		used = []
	var left: Array = []
	for i in lines.size():
		if not used.has(i):
			left.append(i)
	var pick: int = left[randi() % left.size()]
	used.append(pick)
	mem["events"][kind] = used
	if first:
		mem["kinds"].append(kind)
	return lines[pick]


static func show(parent: Control, text: String, game = null, top := false) -> void:
	## Slide a footnote in at the bottom of `parent`, then away again.
	if text == "" or parent == null or not parent.is_inside_tree():
		return
	_last_shown = _now()
	if game != null:
		game.save_game()
	var panel := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.94, 0.89, 0.76, 0.97)
	s.border_color = Color("6b4f2c")
	s.border_width_top = 0 if top else 2
	s.border_width_bottom = 2 if top else 0
	s.set_content_margin_all(14)
	s.content_margin_left = 22
	s.content_margin_right = 22
	panel.add_theme_stylebox_override("panel", s)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 100
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var star := Label.new()
	star.text = "*"
	star.add_theme_font_override("font", UI.serif())
	star.add_theme_font_size_override("font_size", 34)
	star.add_theme_color_override("font_color", Color("7a3b12"))
	star.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(star)
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(900, 0)
	l.add_theme_font_override("font", UI.serif())
	l.add_theme_font_size_override("font_size", 23)
	l.add_theme_color_override("font_color", Color("3a2a16"))
	row.add_child(l)
	parent.add_child(panel)
	var view := parent.get_viewport_rect().size
	panel.reset_size()
	var w := minf(980.0, view.x - 80)
	if top:
		# Fit between the health boxes in a fight.
		w = view.x * 0.30
		l.custom_minimum_size.x = w - 80
		l.add_theme_font_size_override("font_size", 20)
	panel.size.x = w
	var h := panel.get_combined_minimum_size().y
	# The label hasn't wrapped yet when we measure, so a two-line note came out one line tall and slid in with its
	# second line below the screen (15 Dec play-through). Measure the wrapped text itself.
	var fsize: int = l.get_theme_font_size("font_size")
	var wrapped: float = UI.serif().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, l.custom_minimum_size.x, fsize).y
	h = maxf(h, wrapped + 14.0 * 2.0 + 4.0)
	panel.size.y = h
	var hidden_y := -h - 4.0 if top else view.y + 4
	var shown_y := 96.0 if top else view.y - h - 18
	var x := view.x * 0.285 if top else (view.x - w) / 2.0
	panel.position = Vector2(x, hidden_y)
	var tw := panel.create_tween()
	tw.tween_property(panel, "position:y", shown_y, 0.45).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_interval(SHOW_S)
	tw.tween_property(panel, "position:y", hidden_y, 0.45).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_callback(panel.queue_free)
