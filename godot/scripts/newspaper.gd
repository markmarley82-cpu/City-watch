extends Control
## The morning papers, matching the browser game's newspaper reader
## (dist/newspapers/newspaper-reader.mjs and .css) and its art: one tall sheet of
## newsprint with the paper's own nameplate across the top, the lead story with
## a small engraving, then ruled sections that pair a main story (captioned
## picture) with a column of boxed small items: classifieds, notices, letters.
## The Inquirer is the same sheet set in capitals, with its red-top nameplate.
## Scroll with the mouse wheel. Keys: T and I to switch, Esc to put it down.

signal closed

const UI := preload("res://scripts/ui.gd")
const News := preload("res://scripts/news.gd")
const SHEET_W := 940.0
const INNER := SHEET_W - 2 * 42.0
const SIDE := 236.0
const GUTTER := 24.0
const INK := Color("201a14")
const INK_SOFT := Color("3a3128")
const RULE := Color("3b3024")

var news
var paper := "times"
## Set before adding to the tree to show one paper alone ("times" or "inquirer"): what a street seller hands over.
var only := ""
var holder: PanelContainer
var scroll: ScrollContainer
var page: VBoxContainer
var anton: Font
var serif: Font
var bold: Font
var italic: Font
var spaced: FontVariation
var ad_kind := 0


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	news = News.new(Game)
	anton = load("res://assets/news/anton-latin-400-normal.woff2")
	serif = UI.serif()
	bold = UI.serif_bold()
	italic = UI.serif_italic()
	spaced = FontVariation.new()
	spaced.base_font = serif
	spaced.spacing_glyph = 2

	add_child(UI.cover("res://assets/ui/watch-desk.webp"))
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.05, 0.75)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	holder = PanelContainer.new()
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/news/newsprint-sheet.webp")
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		s.set_texture_margin(side, 34)
	s.content_margin_left = 42
	s.content_margin_right = 42
	s.content_margin_top = 30
	s.content_margin_bottom = 36
	holder.add_theme_stylebox_override("panel", s)
	var view := get_viewport_rect().size
	holder.custom_minimum_size = Vector2(SHEET_W, view.y - 36)
	holder.size = holder.custom_minimum_size
	holder.position = Vector2(maxf(260.0, (view.x - SHEET_W) / 2.0), 18)
	add_child(holder)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.add_child(scroll)

	var tabs := VBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	tabs.position = Vector2(24, 40)
	add_child(tabs)
	if only == "":
		tabs.add_child(UI.leather_button("Times  (T)", func(): show_paper("times"), 22))
		tabs.add_child(UI.leather_button("Inquirer  (I)", func(): show_paper("inquirer"), 22))
	tabs.add_child(UI.leather_button("Close  (Esc)", func(): closed.emit(), 22))
	show_paper("times" if only == "" else only)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_T:
			if only == "" or only == "times":
				show_paper("times")
		KEY_I:
			if only == "" or only == "inquirer":
				show_paper("inquirer")
		KEY_ESCAPE:
			closed.emit()
		_:
			return
	get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- type

func _label(parent: Control, text: String, size: int, width: float, colour := INK, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_font_override("font", font if font != null else serif)
	parent.add_child(l)
	return l


func _eyebrow(parent: Control, text: String, width: float, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_label(parent, text.to_upper(), 11, width, INK, spaced, align)


func _headline(parent: Control, text: String, size: int, width: float, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	# The Times in title case; the Inquirer shouts.
	_label(parent, text.to_upper() if paper == "inquirer" else text, size, width, INK, bold, align)


func _body(parent: Control, text: String, width: float, size := 16, colour := INK_SOFT) -> Label:
	var l := _label(parent, text, size, width, colour)
	l.add_theme_constant_override("line_spacing", 3)
	return l


func _rule(parent: Control, width: float, thick := 1, double := false) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	parent.add_child(box)
	for i in (2 if double else 1):
		var r := ColorRect.new()
		r.color = RULE
		r.custom_minimum_size = Vector2(width, thick if i == 0 else 1)
		box.add_child(r)


func _vrule(parent: Control) -> void:
	var r := ColorRect.new()
	r.color = Color(RULE, 0.55)
	r.custom_minimum_size = Vector2(1, 0)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(r)


func _space(parent: Control, h: float) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	parent.add_child(c)


func _engraving(parent: Control, story: Dictionary, width: float, height: float) -> void:
	var file: String = story.get("picture", "")
	var caption := ""
	if story.has("illustration"):
		file = story["illustration"]["file"]
		caption = story["illustration"].get("caption", "")
	if file == "":
		return
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	parent.add_child(box)
	var t := TextureRect.new()
	t.texture = load("res://assets/news/" + file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.custom_minimum_size = Vector2(width, height)
	t.clip_contents = true
	t.modulate = Color(0.96, 0.9, 0.8)
	box.add_child(t)
	if caption != "":
		_label(box, caption, 11, width, INK_SOFT, italic)
		_rule(box, width)


func _nameplate(width: float) -> void:
	var t := TextureRect.new()
	t.texture = load("res://assets/news/masthead-" + paper + (".png" if paper == "times" else ".webp"))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var aspect := 198.0 / 637.0 if paper == "times" else 222.0 / 932.0
	t.custom_minimum_size = Vector2(width, width * aspect)
	page.add_child(t)


# ---------------------------------------------------------------- the paper

func show_paper(which: String) -> void:
	paper = which
	ad_kind = 0
	if page != null:
		scroll.remove_child(page)
		page.queue_free()
	page = VBoxContainer.new()
	page.add_theme_constant_override("separation", 8)
	scroll.add_child(page)
	scroll.scroll_vertical = 0
	var e: Dictionary = news.edition(paper)
	var w := INNER

	# Nameplate, motto, the edition line between rules.
	_nameplate(w)
	if paper == "times":
		_eyebrow(page, "“" + News.PAPERS["times"]["motto"] + "” · Extra!", w, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(page, w)
	var line := HBoxContainer.new()
	page.add_child(line)
	var left := "City news · Current reports" if paper == "times" else "The people’s paper"
	_eyebrow(line, left + "   ·   No. " + _thousands(e["number"]), w / 2.0)
	_eyebrow(line, "Morning edition", w / 2.0, HORIZONTAL_ALIGNMENT_RIGHT)
	_rule(page, w, 3, true)

	# The lead: centred headline, a spaced kicker, then picture and story.
	var lead: Dictionary = e["lead"]
	_space(page, 4)
	_headline(page, lead["headline"], 40 if paper == "times" else 52, w, HORIZONTAL_ALIGNMENT_CENTER)
	if paper == "inquirer":
		_label(page, ("From the Watch House" if lead.get("watch", false) else "Reports from the city").to_upper(), 26, w, INK, anton, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_eyebrow(page, "From the Watch House" if lead.get("watch", false) else "Reports from the city", w, HORIZONTAL_ALIGNMENT_CENTER)
	_rule(page, w)
	if paper == "times":
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 40)
		page.add_child(row)
		var pad := Control.new()
		pad.custom_minimum_size = Vector2(10, 0)
		row.add_child(pad)
		_engraving(row, lead, 200, 135)
		_body(row, lead["body"], w - 290, 17, INK)
	else:
		var c := CenterContainer.new()
		c.custom_minimum_size = Vector2(w, 0)
		page.add_child(c)
		_engraving(c, lead, 280, 180)
		_two_columns(page, lead["body"], w)
	_space(page, 6)
	_rule(page, w, 3, true)

	# Ruled sections: a main story with its picture beside a column of small items.
	var ads: Array = e["classifieds"]
	var smalls: Array = []
	for b in e["brief"]:
		smalls.append({"eyebrow": "Police intelligence" if paper == "times" else "Copper corner", "title": "", "text": b["brief"]})
	for i in ads.size():
		smalls.append({"eyebrow": "", "title": ads[i]["headline"], "text": ads[i]["body"]})
	var notices: Array = e["notices"]
	var letters: Array = e["letters"]
	var main_stories: Array = [e["second"], e["side"]] + e["more"].slice(0, 3)
	for i in main_stories.size():
		var side_items: Array = []
		if i == 0:
			side_items = smalls.slice(0, 1 + e["brief"].size())
			if not notices.is_empty():
				side_items.append({"eyebrow": "City notice", "title": notices[0]["headline"], "text": notices[0]["body"]})
		elif i == 1 and not letters.is_empty():
			side_items = [{"eyebrow": "Letter to the editor" if paper == "times" else "Readers have their say", "title": letters[0]["headline"], "text": letters[0]["body"], "letter": true}]
			side_items += smalls.slice(1 + e["brief"].size(), 2 + e["brief"].size())
		else:
			var start: int = 2 + e["brief"].size() + (i - 2) * 2
			side_items = smalls.slice(start, start + 2)
			if i == 3 and notices.size() > 1:
				side_items.append({"eyebrow": "Noticeboard", "title": notices[1]["headline"], "text": notices[1]["body"]})
			if i == 4 and letters.size() > 1:
				side_items.append({"eyebrow": "Letter to the editor" if paper == "times" else "Readers have their say", "title": letters[1]["headline"], "text": letters[1]["body"], "letter": true})
		_section(main_stories[i], side_items, w, i % 2 == 1)
		_rule(page, w, 3, true)


func _two_columns(parent: Control, text: String, w: float) -> void:
	var words := text.split(" ", false)
	var half := ceili(words.size() / 2.0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var cw := (w - 29) / 2.0
	_body(row, " ".join(words.slice(0, half)), cw, 17, INK).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_vrule(row)
	_body(row, " ".join(words.slice(half)), cw, 17, INK).size_flags_vertical = Control.SIZE_SHRINK_BEGIN


func _section(story: Dictionary, side_items: Array, w: float, side_first: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GUTTER / 2.0)
	page.add_child(row)
	var main_w := w - SIDE - GUTTER - 1
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 6)
	main.custom_minimum_size = Vector2(main_w, 0)
	main.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 10)
	side.custom_minimum_size = Vector2(SIDE, 0)
	side.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	if side_first:
		row.add_child(side)
		_vrule(row)
		row.add_child(main)
	else:
		row.add_child(main)
		_vrule(row)
		row.add_child(side)

	var eyebrow := "From the Watch House" if story.get("watch", false) else ("From around the city" if paper == "times" else "More from the people’s paper")
	_eyebrow(main, eyebrow, main_w)
	_headline(main, story["headline"], 26, main_w)
	var has_pic: bool = story.has("illustration") or str(story.get("picture", "")) != ""
	if has_pic:
		var pr := HBoxContainer.new()
		pr.add_theme_constant_override("separation", 18)
		main.add_child(pr)
		if side_first:
			_body(pr, story["body"], main_w - 240, 16).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			_engraving(pr, story, 222, 148)
		else:
			_engraving(pr, story, 222, 148)
			_body(pr, story["body"], main_w - 240, 16).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	else:
		_body(main, story["body"], main_w, 16)

	for item in side_items:
		_small_item(side, item)


func _small_item(parent: Control, item: Dictionary) -> void:
	# Classifieds sit in a ruled box; letters and notices are set plain.
	var boxed: bool = item["eyebrow"] == "" or item["eyebrow"] in ["Police intelligence", "Copper corner"]
	var target: Control = parent
	var iw := SIDE
	if boxed:
		var p := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.08)
		sb.border_color = Color(RULE, 0.6)
		sb.set_border_width_all(1)
		sb.set_content_margin_all(8)
		p.add_theme_stylebox_override("panel", sb)
		parent.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 3)
		p.add_child(v)
		target = v
		iw = SIDE - 18
	else:
		var v2 := VBoxContainer.new()
		v2.add_theme_constant_override("separation", 3)
		parent.add_child(v2)
		target = v2
	var eyebrow: String = item["eyebrow"]
	if eyebrow == "":
		eyebrow = ["Classified", "Lost, found & for sale", "Small advertisement"][ad_kind % 3]
		ad_kind += 1
	_eyebrow(target, eyebrow, iw)
	if item["title"] != "":
		_label(target, str(item["title"]).to_upper() if paper == "inquirer" else str(item["title"]), 15, iw, INK, bold)
	var t := _label(target, item["text"], 13, iw, INK_SOFT, italic if item.get("letter", false) else serif)
	t.add_theme_constant_override("line_spacing", 2)
	if not boxed:
		_rule(target, iw)


func _thousands(n: int) -> String:
	var s := str(n)
	return s if s.length() <= 3 else s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)
