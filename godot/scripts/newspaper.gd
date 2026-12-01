extends Control
## The morning paper laid out like a real broadsheet front page: the nameplate
## right across the top, an edition line, a big lead story with a wide picture
## and its text set in columns, then more news, letters and small ads down the
## side. Switch between the Times (dry) and the Inquirer (not).
## Keys: T and I to switch papers, Esc to put it down.

signal closed

const UI := preload("res://scripts/ui.gd")
const News := preload("res://scripts/news.gd")
const SHEET := Vector2(1500, 1040)
const MARGIN := 40.0
const GAP := 22.0
const MAIN_W := 930.0                       # the lead block (three text columns)
const SIDE_W := SHEET.x - 2 * MARGIN - MAIN_W - 2 * GAP - 1
const INK := Color("1f1a14")
const INK_SOFT := Color("3b3127")

var news
var paper := "times"
var sheet_box: VBoxContainer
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

	var sheet := PanelContainer.new()
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/news/newsprint-sheet.webp")
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		s.set_texture_margin(side, 30)
		s.set_content_margin(side, MARGIN)
	s.content_margin_top = 28
	sheet.add_theme_stylebox_override("panel", s)
	sheet.custom_minimum_size = SHEET
	sheet.size = SHEET
	sheet.clip_contents = true
	sheet.position = Vector2(get_viewport_rect().size.x - SHEET.x - 30, maxf(10.0, (get_viewport_rect().size.y - SHEET.y) / 2.0))
	add_child(sheet)
	# The page never grows past the sheet; scroll with the wheel if a story runs long.
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sheet.add_child(scroll)
	sheet_box = VBoxContainer.new()
	sheet_box.add_theme_constant_override("separation", 6)
	scroll.add_child(sheet_box)

	var tabs := VBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	tabs.position = Vector2(24, 40)
	add_child(tabs)
	tabs.add_child(UI.leather_button("Times  (T)", func(): show_paper("times"), 22))
	tabs.add_child(UI.leather_button("Inquirer  (I)", func(): show_paper("inquirer"), 22))
	tabs.add_child(UI.leather_button("Put it down  (Esc)", func(): closed.emit(), 22))
	show_paper("times")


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

func _text(box: Container, text: String, size: int, width: float, colour := INK, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_constant_override("line_spacing", -1)
	if font != null:
		l.add_theme_font_override("font", font)
	box.add_child(l)
	return l


func _hrule(box: Container, width: float, thick := 1) -> void:
	var r := ColorRect.new()
	r.color = INK
	r.custom_minimum_size = Vector2(width, thick)
	box.add_child(r)


func _vrule(box: Container) -> void:
	var r := ColorRect.new()
	r.color = INK
	r.custom_minimum_size = Vector2(1, 0)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(r)


func _headline(box: Container, text: String, size: int, width: float) -> void:
	if paper == "inquirer":
		_text(box, text.to_upper(), size, width, INK, anton)
	else:
		_text(box, text, int(size * 0.82), width, INK)


func _columns(box: Container, text: String, count: int, width: float, size := 17) -> void:
	## Set a story in newspaper columns, splitting it between words.
	var words := text.split(" ", false)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	box.add_child(row)
	var col_w := (width - GAP * (count - 1)) / count
	var per := ceili(float(words.size()) / count)
	for i in count:
		if i > 0:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(GAP / 2.0, 0)
			row.add_child(gap)
			_vrule(row)
			var gap2 := Control.new()
			gap2.custom_minimum_size = Vector2(GAP / 2.0 - 1, 0)
			row.add_child(gap2)
		var part := " ".join(words.slice(i * per, (i + 1) * per))
		var l := _text(row, part, size, col_w, INK_SOFT)
		l.size_flags_vertical = Control.SIZE_SHRINK_BEGIN


func _picture(box: Container, file: String, width: float, height: float) -> void:
	if file == "":
		return
	var t := TextureRect.new()
	t.texture = load("res://assets/news/" + file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.custom_minimum_size = Vector2(width, height)
	t.clip_contents = true
	t.modulate = Color(0.93, 0.89, 0.82)
	box.add_child(t)


func _picture_of(story: Dictionary) -> String:
	var file: String = story.get("picture", "")
	if file == "" and story.has("illustration"):
		file = story["illustration"]["file"]
	return file


func _masthead(box: Container, width: float) -> void:
	var t := TextureRect.new()
	t.texture = load("res://assets/news/masthead-" + paper + (".png" if paper == "times" else ".webp"))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(width, 150 if paper == "times" else 140)
	box.add_child(t)


# ---------------------------------------------------------------- the front page

func show_paper(which: String) -> void:
	paper = which
	for c in sheet_box.get_children():
		c.queue_free()
	var e: Dictionary = news.edition(paper)
	var p: Dictionary = News.PAPERS[paper]
	var full_w := SHEET.x - 2 * MARGIN

	# Nameplate across the top, then the edition line between rules.
	_masthead(sheet_box, full_w)
	_hrule(sheet_box, full_w, 3)
	var bar := HBoxContainer.new()
	sheet_box.add_child(bar)
	var left := "No. %s" % _thousands(e["number"])
	var middle: String = ("“" + p["motto"] + "”") if paper == "times" else "THE PEOPLE’S PAPER"
	_text(bar, left, 16, full_w / 3.0)
	_text(bar, middle, 16, full_w / 3.0, INK, null, HORIZONTAL_ALIGNMENT_CENTER)
	_text(bar, "Morning edition  ·  " + p["price"], 16, full_w / 3.0, INK, null, HORIZONTAL_ALIGNMENT_RIGHT)
	_hrule(sheet_box, full_w, 1)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 0)
	sheet_box.add_child(body)

	# Main block: the lead story, then the second story under a rule.
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 8)
	main.custom_minimum_size = Vector2(MAIN_W, 0)
	body.add_child(main)
	var lead: Dictionary = e["lead"]
	_headline(main, lead["headline"], 64, MAIN_W)
	var lead_pic := _picture_of(lead)
	if lead_pic == "":
		lead_pic = "story-street.webp"
	_picture(main, lead_pic, MAIN_W, 270)
	_columns(main, lead["body"], 3, MAIN_W, 18)
	_hrule(main, MAIN_W, 2)
	var second: Dictionary = e["second"]
	_headline(main, second["headline"], 38, MAIN_W)
	_columns(main, second["body"], 3, MAIN_W, 17)

	var g1 := Control.new()
	g1.custom_minimum_size = Vector2(GAP, 0)
	body.add_child(g1)
	_vrule(body)
	var g2 := Control.new()
	g2.custom_minimum_size = Vector2(GAP, 0)
	body.add_child(g2)

	# Side column: another story with its picture, letters, notices, small ads.
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 6)
	side.custom_minimum_size = Vector2(SIDE_W, 0)
	body.add_child(side)
	var third: Dictionary = e["side"]
	_headline(side, third["headline"], 34, SIDE_W)
	_picture(side, _picture_of(third), SIDE_W, 170)
	_text(side, third["body"], 16, SIDE_W, INK_SOFT)
	_hrule(side, SIDE_W, 2)
	# Small doings of the Watch, a line each.
	if not e["brief"].is_empty():
		_text(side, "In Brief" if paper == "times" else "COPPER CORNER", 20, SIDE_W, INK, anton if paper == "inquirer" else null)
		for b in e["brief"]:
			_text(side, "■ " + b["brief"], 15, SIDE_W, INK_SOFT)
		_hrule(side, SIDE_W, 2)
	for l in e["letters"]:
		_text(side, "Letters to the Editor" if paper == "times" else "YOU WRITE, WE PRINT", 20, SIDE_W, INK, anton if paper == "inquirer" else null)
		_text(side, l["body"], 15, SIDE_W, INK_SOFT)
	_hrule(side, SIDE_W, 2)

	# Small ads in a ruled box, as papers do.
	var ads := PanelContainer.new()
	var box_style := StyleBoxFlat.new()
	box_style.draw_center = false
	box_style.border_color = INK
	box_style.set_border_width_all(2)
	box_style.set_content_margin_all(10)
	ads.add_theme_stylebox_override("panel", box_style)
	side.add_child(ads)
	var ad_list := VBoxContainer.new()
	ad_list.add_theme_constant_override("separation", 4)
	ads.add_child(ad_list)
	_text(ad_list, "CLASSIFIED", 18, SIDE_W - 24, INK, anton, HORIZONTAL_ALIGNMENT_CENTER)
	for c in e["classifieds"].slice(0, 3):
		_text(ad_list, c["headline"].to_upper() + ". " + c["body"], 14, SIDE_W - 24, INK_SOFT)


func _thousands(n: int) -> String:
	var s := str(n)
	return s if s.length() <= 3 else s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)
