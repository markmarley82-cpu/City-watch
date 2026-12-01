extends Control
## The morning papers, each laid out like the real British paper it sends up.
##
## The Times: an old London broadsheet, the paper of record. Six narrow columns
## of close type, small ads filling the left-hand columns as the real Times front
## page did, plain capital column-heads, one small engraving, and your doings in
## "Police Intelligence". No big headlines.
##
## The Inquirer: a red-top tabloid after the approved concept art. A huge splash
## headline over one big picture, a boxed side story, and a red strip of teasers.
##
## Both scroll with the mouse wheel. Keys: T and I to switch, Esc to put it down.

signal closed

const UI := preload("res://scripts/ui.gd")
const News := preload("res://scripts/news.gd")
const INK := Color("1d1914")
const INK_SOFT := Color("2f2820")
const RED := Color("b3211c")

var news
var paper := "times"
var holder: PanelContainer
var scroll: ScrollContainer
var page: VBoxContainer
var anton: Font
var caps: FontVariation


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	news = News.new(Game)
	anton = load("res://assets/news/anton-latin-400-normal.woff2")
	caps = FontVariation.new()
	caps.base_font = UI.serif()
	caps.spacing_glyph = 1
	add_child(UI.cover("res://assets/ui/watch-desk.webp"))
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.5)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	holder = PanelContainer.new()
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/news/newsprint-sheet.webp")
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		s.set_texture_margin(side, 30)
		s.set_content_margin(side, 34)
	holder.add_theme_stylebox_override("panel", s)
	add_child(holder)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(scroll)

	var tabs := VBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	tabs.position = Vector2(24, 40)
	add_child(tabs)
	tabs.add_child(UI.leather_button("The Times  (T)", func(): show_paper("times"), 22))
	tabs.add_child(UI.leather_button("The Inquirer  (I)", func(): show_paper("inquirer"), 22))
	tabs.add_child(UI.leather_button("Put it down  (Esc)", func(): closed.emit(), 22))
	var help := Label.new()
	help.text = "Scroll to read on"
	help.add_theme_color_override("font_color", UI.BRASS)
	help.add_theme_font_size_override("font_size", 18)
	tabs.add_child(help)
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


func show_paper(which: String) -> void:
	paper = which
	if page != null:
		scroll.remove_child(page)
		page.queue_free()
	page = VBoxContainer.new()
	page.add_theme_constant_override("separation", 0)
	scroll.add_child(page)
	scroll.scroll_vertical = 0
	var view := get_viewport_rect().size
	# A broadsheet is wider than a tabloid; both are taller than the screen and scroll.
	var w := 1180.0 if paper == "times" else 1000.0
	holder.custom_minimum_size = Vector2(w, view.y - 40)
	holder.size = holder.custom_minimum_size
	holder.position = Vector2(maxf(280.0, (view.x - w) / 2.0 + 110.0), 20)
	var e: Dictionary = news.edition(paper)
	if paper == "times":
		_times(e, w - 68)
	else:
		_inquirer(e, w - 68)


# ---------------------------------------------------------------- shared typesetting

func _label(parent: Control, text: String, size: int, width: float, colour := INK, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_constant_override("line_spacing", -2)
	if font != null:
		l.add_theme_font_override("font", font)
	parent.add_child(l)
	return l


func _hline(parent: Control, width: float, thick := 1, colour := INK) -> void:
	var r := ColorRect.new()
	r.color = colour
	r.custom_minimum_size = Vector2(width, thick)
	parent.add_child(r)


func _space(parent: Control, h: float) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	parent.add_child(c)


func _picture(parent: Control, file: String, width: float, height: float, tint := Color(0.93, 0.89, 0.82)) -> void:
	var t := TextureRect.new()
	t.texture = load("res://assets/news/" + file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.custom_minimum_size = Vector2(width, height)
	t.clip_contents = true
	t.modulate = tint
	parent.add_child(t)


func _picture_of(story: Dictionary) -> String:
	var file: String = story.get("picture", "")
	if file == "" and story.has("illustration"):
		file = story["illustration"]["file"]
	return file


func _nameplate(parent: Control, width: float, height: float) -> void:
	var t := TextureRect.new()
	t.texture = load("res://assets/news/masthead-" + paper + (".png" if paper == "times" else ".webp"))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(width, height)
	parent.add_child(t)


func _thousands(n: int) -> String:
	var s := str(n)
	return s if s.length() <= 3 else s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)


# ---------------------------------------------------------------- The Times

func _times(e: Dictionary, w: float) -> void:
	# Nameplate with "ears" either side, then the date line between rules.
	var top := HBoxContainer.new()
	page.add_child(top)
	var ear := 200.0
	_label(top, "No. " + _thousands(e["number"]) + "\n\nANKH-MORPORK", 14, ear, INK, caps, HORIZONTAL_ALIGNMENT_CENTER).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_nameplate(top, w - 2 * ear, 150)
	_label(top, "PRICE\nONE PENNY\n\nMORNING EDITION", 14, ear, INK, caps, HORIZONTAL_ALIGNMENT_CENTER).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_label(page, "“" + News.PAPERS["times"]["motto"] + "”", 13, w, INK, caps, HORIZONTAL_ALIGNMENT_CENTER)
	_space(page, 4)
	_hline(page, w, 3)
	_space(page, 2)
	_hline(page, w, 1)

	# Six columns.
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 0)
	page.add_child(cols)
	var gap := 16.0
	var cw := (w - 5 * gap) / 6.0
	var col: Array = []
	for i in 6:
		if i > 0:
			_rule_gap(cols, gap)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		v.custom_minimum_size = Vector2(cw, 0)
		cols.add_child(v)
		col.append(v)

	# Columns 1 and 2: small ads and notices, as on the real Times front page.
	var ads: Array = e["classifieds"]
	for i in ads.size():
		var c: VBoxContainer = col[0] if i < ads.size() / 2 else col[1]
		_ad(c, cw, ads[i]["headline"], ads[i]["body"])
	_column_head(col[1], cw, "PUBLIC NOTICES.")
	for n in e["notices"]:
		_ad(col[1], cw, n["headline"], n["body"])

	# Columns 3 to 6: the news, small heads, close type.
	_times_story(col[2], cw, e["lead"], true)
	_times_story(col[3], cw, e["second"], false)
	_police(col[3], cw, e["brief"])
	_times_story(col[4], cw, e["side"], false)
	var extra: Array = e["more"].slice(0, 2)
	if extra.size() > 0:
		_times_story(col[2], cw, extra[0], false)
	if extra.size() > 1:
		_times_story(col[4], cw, extra[1], false)
	_column_head(col[5], cw, "TO THE EDITOR OF THE TIMES.")
	for l in e["letters"]:
		var body := str(l["body"])
		if body.begins_with("Sir, "):
			body = body.substr(5)
		_label(col[5], "Sir,—" + body, 14, cw, INK_SOFT)
		_space(col[5], 4)
	if e["vegetable"] != null:
		_column_head(col[5], cw, "A SPECIMEN.")
		_picture(col[5], e["vegetable"]["image"], cw, cw * 0.8, Color(1, 1, 1))
		_label(col[5], e["vegetable"]["body"], 13, cw, INK_SOFT)


func _rule_gap(parent: HBoxContainer, gap: float) -> void:
	var a := Control.new()
	a.custom_minimum_size = Vector2(gap / 2.0, 0)
	parent.add_child(a)
	var r := ColorRect.new()
	r.color = INK
	r.custom_minimum_size = Vector2(1, 0)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(r)
	var b := Control.new()
	b.custom_minimum_size = Vector2(gap / 2.0 - 1, 0)
	parent.add_child(b)


func _column_head(c: VBoxContainer, cw: float, text: String) -> void:
	_space(c, 6)
	_label(c, text.to_upper(), 14, cw, INK, caps, HORIZONTAL_ALIGNMENT_CENTER)
	var short := HBoxContainer.new()
	short.alignment = BoxContainer.ALIGNMENT_CENTER
	short.custom_minimum_size = Vector2(cw, 0)
	c.add_child(short)
	_hline(short, cw * 0.3)


func _ad(c: VBoxContainer, cw: float, head: String, body: String) -> void:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(cw, 0)
	l.text = head.to_upper() + ".—" + body
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", INK_SOFT)
	l.add_theme_constant_override("line_spacing", -3)
	c.add_child(l)
	_space(c, 3)


func _times_story(c: VBoxContainer, cw: float, story: Dictionary, lead: bool) -> void:
	var head: String = str(story["headline"]).trim_suffix(".").to_upper() + "."
	_column_head(c, cw, head)
	if lead:
		var pic := _picture_of(story)
		if pic != "":
			_picture(c, pic, cw, cw * 0.7)
			_space(c, 4)
	_label(c, story["body"], 14, cw, INK_SOFT)


func _police(c: VBoxContainer, cw: float, items: Array) -> void:
	if items.is_empty():
		return
	_column_head(c, cw, "POLICE INTELLIGENCE.")
	for b in items:
		_label(c, b["brief"], 14, cw, INK_SOFT)
		_space(c, 3)


# ---------------------------------------------------------------- The Inquirer

func _inquirer(e: Dictionary, w: float) -> void:
	_nameplate(page, w, w * 222.0 / 932.0)
	_space(page, 6)
	_hline(page, w, 2)
	var strip := HBoxContainer.new()
	page.add_child(strip)
	for t in ["No. " + _thousands(e["number"]), "THE PEOPLE’S PAPER", "ANKH-MORPORK", "HALF A PENNY"]:
		_label(strip, t, 16, w / 4.0, INK, caps, HORIZONTAL_ALIGNMENT_CENTER)
	_hline(page, w, 2)
	_space(page, 8)

	# The splash: one enormous headline, a deck, and one big picture.
	var lead: Dictionary = e["lead"]
	_label(page, str(lead["headline"]).to_upper(), 104, w, INK, anton, HORIZONTAL_ALIGNMENT_CENTER).add_theme_constant_override("line_spacing", -26)
	var deck := str(lead["body"]).get_slice(".", 0).strip_edges()
	_label(page, deck.to_upper(), 34, w, RED, anton, HORIZONTAL_ALIGNMENT_CENTER)
	_space(page, 8)
	var pic := _picture_of(lead)
	_picture(page, pic if pic != "" else "story-street.webp", w, w * 0.42)
	_space(page, 10)

	# Under the picture: the story in two columns, and a boxed side story.
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	page.add_child(row)
	var main_w := w * 0.62
	var side_w := w - main_w - 22
	var story := VBoxContainer.new()
	story.custom_minimum_size = Vector2(main_w, 0)
	row.add_child(story)
	var words: PackedStringArray = str(lead["body"]).split(" ", false)
	var half := ceili(words.size() / 2.0)
	var two := HBoxContainer.new()
	two.add_theme_constant_override("separation", 18)
	story.add_child(two)
	_label(two, " ".join(words.slice(0, half)), 19, (main_w - 18) / 2.0, INK_SOFT).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_label(two, " ".join(words.slice(half)), 19, (main_w - 18) / 2.0, INK_SOFT).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_space(story, 12)
	var second: Dictionary = e["second"]
	_label(story, str(second["headline"]).to_upper(), 40, main_w, INK, anton)
	_label(story, second["body"], 18, main_w, INK_SOFT)
	# Tabloids are crammed: one more short item under a thick rule.
	if e["more"].size() > 3:
		var extra: Dictionary = e["more"][3]
		_space(story, 12)
		_hline(story, main_w, 4)
		_space(story, 6)
		_label(story, str(extra["headline"]).to_upper(), 30, main_w, INK, anton)
		_label(story, str(extra["body"]).get_slice(".", 0) + ". " + str(extra["body"]).get_slice(".", 1).strip_edges() + ".", 17, main_w, INK_SOFT)

	var box := PanelContainer.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(1, 1, 1, 0.18)
	bs.border_color = INK
	bs.set_border_width_all(3)
	bs.set_content_margin_all(12)
	box.add_theme_stylebox_override("panel", bs)
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(box)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 6)
	box.add_child(side)
	var s3: Dictionary = e["side"]
	var iw := side_w - 24
	_label(side, str(s3["headline"]).to_upper(), 34, iw, INK, anton)
	var p3 := _picture_of(s3)
	if p3 != "":
		_picture(side, p3, iw, iw * 0.66)
	_label(side, s3["body"], 16, iw, INK_SOFT)
	_space(page, 14)

	# The red strip: what's inside (the "puff"), and the Watch's small doings.
	var band := PanelContainer.new()
	var rb := StyleBoxFlat.new()
	rb.bg_color = RED
	rb.set_content_margin_all(12)
	band.add_theme_stylebox_override("panel", rb)
	page.add_child(band)
	var inside := VBoxContainer.new()
	band.add_child(inside)
	var teasers: Array = []
	for m in e["more"].slice(0, 3):  # the first three; the fourth is used above
		teasers.append(str(m["headline"]).to_upper())
	_label(inside, "INSIDE:  " + "   ★   ".join(teasers), 22, w - 24, Color("fff3e0"), anton)
	if not e["brief"].is_empty():
		var lines: Array = []
		for b in e["brief"]:
			lines.append(b["brief"])
		_label(inside, "COPPER CORNER:  " + "   ★   ".join(lines), 18, w - 24, Color("fff3e0"))
