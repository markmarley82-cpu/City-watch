extends Control
## The morning paper as an open spread: front page on the left, inside page on
## the right. Switch between the Times (dry) and the Inquirer (not).
## Keys: T and I to switch papers, Esc to put it down.

signal closed

const UI := preload("res://scripts/ui.gd")
const News := preload("res://scripts/news.gd")
const PAGE := Vector2(700, 1000)
const COL := 604.0
const INK := Color("1f1a14")
const RED := Color("a8231f")

var news
var paper := "times"
var front: VBoxContainer
var inside: VBoxContainer
var anton: Font


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	news = News.new(Game)
	anton = load("res://assets/news/anton-latin-400-normal.woff2")
	add_child(UI.cover("res://assets/ui/watch-desk.webp"))
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	row.offset_left = 110
	row.offset_right = 110
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(row)
	front = _page(row)
	inside = _page(row)

	var tabs := VBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	tabs.position = Vector2(24, 40)
	add_child(tabs)
	tabs.add_child(UI.leather_button("Times  (T)", func(): show_paper("times"), 22))
	tabs.add_child(UI.leather_button("Inquirer  (I)", func(): show_paper("inquirer"), 22))
	tabs.add_child(UI.leather_button("Put it down  (Esc)", func(): closed.emit(), 22))
	show_paper("times")


func _page(parent: Control) -> VBoxContainer:
	var p := PanelContainer.new()
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/news/newsprint-sheet.webp")
	s.texture_margin_left = 30
	s.texture_margin_right = 30
	s.texture_margin_top = 30
	s.texture_margin_bottom = 30
	s.content_margin_left = 48
	s.content_margin_right = 48
	s.content_margin_top = 40
	s.content_margin_bottom = 40
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size = PAGE
	parent.add_child(p)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	return box


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_T:
			show_paper("times")
		KEY_I:
			show_paper("inquirer")
		KEY_ESCAPE:
			closed.emit()
		_:
			return
	get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- typesetting

func _text(box: VBoxContainer, text: String, size: int, colour := INK, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(COL, 0)
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	if font != null:
		l.add_theme_font_override("font", font)
	box.add_child(l)
	return l


func _rule(box: VBoxContainer, thick := 1) -> void:
	var r := ColorRect.new()
	r.color = INK
	r.custom_minimum_size = Vector2(COL, thick)
	box.add_child(r)


func _picture(box: VBoxContainer, file: String, height: float) -> void:
	if file == "":
		return
	var t := TextureRect.new()
	t.texture = load("res://assets/news/" + file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.custom_minimum_size = Vector2(COL, height)
	t.clip_contents = true
	t.modulate = Color(0.92, 0.88, 0.8)
	box.add_child(t)


func _headline(box: VBoxContainer, text: String, big: bool) -> void:
	if paper == "inquirer":
		_text(box, text.to_upper(), 48 if big else 32, INK, anton)
	else:
		_text(box, text, 36 if big else 27, INK)


func _story(box: VBoxContainer, story: Dictionary, big: bool, with_picture := true) -> void:
	if story.get("watch", false):
		_text(box, "FROM THE WATCH HOUSE" if paper == "times" else "★ COPPER WATCH ★", 15, RED, anton if paper == "inquirer" else null)
	_headline(box, story["headline"], big)
	if with_picture:
		var file: String = story.get("picture", "")
		if file == "" and story.has("illustration"):
			file = story["illustration"]["file"]
		_picture(box, file, 300.0 if big else 190.0)
	_text(box, story["body"], 21 if big else 19)


func show_paper(which: String) -> void:
	paper = which
	for box in [front, inside]:
		for c in box.get_children():
			c.queue_free()
	var e: Dictionary = news.edition(paper)
	var p: Dictionary = News.PAPERS[paper]

	# Masthead.
	if paper == "inquirer":
		var band := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = RED
		sb.content_margin_top = 6
		sb.content_margin_bottom = 4
		band.add_theme_stylebox_override("panel", sb)
		front.add_child(band)
		var masthead := Label.new()
		masthead.text = p["name"].to_upper()
		masthead.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		masthead.custom_minimum_size = Vector2(COL, 0)
		masthead.add_theme_font_override("font", anton)
		masthead.add_theme_font_size_override("font_size", 50)
		masthead.add_theme_color_override("font_color", Color("fff6e6"))
		band.add_child(masthead)
	else:
		_text(front, p["name"], 54, INK, null, HORIZONTAL_ALIGNMENT_CENTER)
		_text(front, p["motto"], 15, INK, null, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(front, 2)
	_text(front, "No. %s   ·   Morning edition   ·   %s" % [_thousands(e["number"]), p["price"]], 16, INK, null, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(front, 1)

	# Your doings lead, then the city.
	var stories: Array = e["watch"] + e["news"]
	_story(front, stories[0], true)
	_rule(front)
	_story(front, stories[1], false, stories[0].get("picture", "") == "" and not stories[0].has("illustration"))

	# Inside page.
	_text(inside, p["name"].to_upper() if paper == "inquirer" else p["name"], 16, INK, anton if paper == "inquirer" else null, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(inside, 2)
	_story(inside, stories[2], false, true)
	_rule(inside)
	_story(inside, stories[3], false, false)
	_rule(inside)
	_text(inside, "Letters to the Editor" if paper == "times" else "YOU WRITE, WE PRINT", 22, INK, anton if paper == "inquirer" else null)
	for l in e["letters"]:
		_text(inside, l["headline"], 19, INK)
		_text(inside, l["body"], 18, Color("3b3127"))
	_rule(inside)
	_text(inside, "Public Notices", 22, INK)
	for n in e["notices"]:
		_text(inside, n["headline"] + ". " + n["body"], 17, Color("3b3127"))
	_rule(inside)
	_text(inside, "Classified", 22, INK)
	for c in e["classifieds"]:
		_text(inside, c["headline"] + " — " + c["body"], 16, Color("3b3127"))
	if e["vegetable"] != null:
		_rule(inside)
		var v: Dictionary = e["vegetable"]
		_text(inside, v["headline"], 22, INK)
		var pic := TextureRect.new()
		pic.texture = load("res://assets/news/" + v["image"])
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(COL, 220)
		inside.add_child(pic)
		_text(inside, v["body"], 17, Color("3b3127"))


func _thousands(n: int) -> String:
	var s := str(n)
	return s if s.length() <= 3 else s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)
