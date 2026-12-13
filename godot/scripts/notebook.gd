extends Control
## The Watch Notebook: the leather book from the browser game, with its tabs.
## Opens over the streets or the duty desk. Reading only, apart from My Notes.

const UI := preload("res://scripts/ui.gd")
const BridgeCase := preload("res://scripts/bridge_case.gd")
const News := preload("res://scripts/news.gd")
const Wares := preload("res://scripts/wares.gd")
const Partners := preload("res://scripts/partners.gd")
const TABS := ["Cases", "Evidence", "Suspects", "Witnesses", "Timeline", "My Notes", "Clippings"]
const BOOK := Vector2(1536, 1024) * 0.86   # the open ledger, drawn to fit a 1920x1080 screen
const TAB_H := 62.0
const SCALE := 0.86
# The bookmarks, in the book art's own pixels times SCALE. The paper's top edge is at about y 106 in the art.
const MARK_W := 122.0
const MARK_GAP := 6.0
const MARK_LEFT_X := 131.0       # first of the four in the left-hand pages
const MARK_RIGHT_X := 694.0      # first of the three in the right-hand pages
const MARK_TOP := 70.0           # top of a bookmark at rest, measured from the top of the whole notebook
const MARK_PROUD := 12.0         # how much further the one in use stands up
const MARK_FOOT := 172.0         # where every bookmark ends, out of sight behind the paper
const EDGE_BOX := Rect2(140, 96, 1260, 44)    # the strip of book art holding the paper's top edge
const WEAR := "res://assets/ui/book/wear-%s.webp"    # the book's wear at each rank above Recruit (optional art)
const INK := Color("3a2a16")
const SOFT := Color("6b5434")
const CLUE := Color("7a3b12")

signal closed

var game
var bridge
var tab := "Cases"
var tab_buttons := {}
var left: VBoxContainer
var right: VBoxContainer
var right_scroll: ScrollContainer
var notes: TextEdit
var open_filed := ""     # the filed case whose evidence is open on the Evidence page


static func open(parent: Control, g, b, start := "Cases") -> Control:
	var n: Control = load("res://scripts/notebook.gd").new()
	n.game = g
	n.bridge = b
	n.tab = start
	parent.add_child(n)
	return n


func typing() -> bool:
	return notes != null and is_instance_valid(notes) and notes.has_focus()


func _ready() -> void:
	_notes_timer.one_shot = true
	_notes_timer.wait_time = 1.5
	_notes_timer.timeout.connect(_keep_notes)
	add_child(_notes_timer)
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.02, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var whole := Control.new()
	whole.custom_minimum_size = BOOK + Vector2(0, TAB_H)
	centre.add_child(whole)
	var book := Control.new()
	book.position = Vector2(0, TAB_H)
	book.size = BOOK
	whole.add_child(book)
	var art := TextureRect.new()
	art.texture = load("res://assets/ui/watch-notebook-open.webp")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(art)
	add_wear(book, game)

	# The seven bookmarks are tucked into the top of the page block: four in the left-hand pages, three in
	# the right, clear of the crest on the spine. They lie over the leather and their lower ends go in
	# behind the paper, so nothing shows between a bookmark and the book. The one in use stands a little
	# prouder; nothing else moves when it does.
	var marks_row := Control.new()
	marks_row.name = "bookmarks"
	marks_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	whole.add_child(marks_row)
	var k := 0
	for t in TABS:
		var b := Button.new()
		b.text = t
		b.name = "bookmark-" + str(t).to_lower().replace(" ", "-")
		b.add_theme_font_size_override("font_size", 22)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = false
		b.pressed.connect(UI.click)
		b.pressed.connect(show_tab.bind(t))
		b.set_meta("x", (MARK_LEFT_X + k * (MARK_W + MARK_GAP)) if k < 4 else (MARK_RIGHT_X + (k - 4) * (MARK_W + MARK_GAP)))
		marks_row.add_child(b)
		tab_buttons[t] = b
		k += 1
	# The paper's own top edge, drawn again over the bookmarks' lower ends.
	var edge := TextureRect.new()
	edge.name = "page-edge"
	edge.texture = _page_edge()
	edge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	edge.stretch_mode = TextureRect.STRETCH_SCALE
	edge.position = Vector2(EDGE_BOX.position.x, EDGE_BOX.position.y) * SCALE + Vector2(0, TAB_H)
	edge.size = EDGE_BOX.size * SCALE
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	whole.add_child(edge)
	var strap := TextureButton.new()
	strap.texture_normal = load("res://assets/ui/book/strap.webp")
	strap.texture_pressed = load("res://assets/ui/book/strap-down.webp")
	strap.ignore_texture_size = true
	strap.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	strap.position = Vector2(BOOK.x - 215, 0)
	strap.size = Vector2(190, 76)
	strap.tooltip_text = "Close the notebook"
	strap.pressed.connect(close)
	whole.add_child(strap)
	var strap_text := Label.new()
	strap_text.text = "Close"
	strap_text.add_theme_font_size_override("font_size", 23)
	strap_text.add_theme_color_override("font_color", UI.BRASS)
	strap_text.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 0.9))
	strap_text.add_theme_constant_override("outline_size", 6)
	strap_text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strap_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	strap_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	strap_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strap.add_child(strap_text)

	# The two pages. Text boxes as given with the art (left, top, right, bottom).
	left = _column(book, Rect2(0.095, 0.15, 0.37, 0.71))
	right = _column(book, Rect2(0.55, 0.15, 0.36, 0.71))
	right_scroll = right.get_parent()
	show_tab(tab)


static var _edge_tex: Texture2D = null


static func _page_edge() -> Texture2D:
	## The strip of the book art that holds the top of the paper, with everything above the paper
	## made clear, so it can be laid over the bookmarks and hide their lower ends.
	if _edge_tex != null:
		return _edge_tex
	var img: Image = (load("res://assets/ui/watch-notebook-open.webp") as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var strip: Image = img.get_region(Rect2i(EDGE_BOX))
	for x in strip.get_width():
		var paper := strip.get_height()
		for y in strip.get_height():
			var c: Color = strip.get_pixel(x, y)
			if c.r > 0.8 and c.g > 0.66 and c.b > 0.43:
				paper = y
				break
		for y in paper:
			strip.set_pixel(x, y, Color(0, 0, 0, 0))
	_edge_tex = ImageTexture.create_from_image(strip)
	return _edge_tex


static func wear_path(rank_name: String) -> String:
	## The picture of the book's wear for a rank ("" for a Recruit, whose book is new).
	var slug := rank_name.to_lower().replace(" ", "-")
	return "" if slug == "" or slug == "recruit" else WEAR % slug


static func add_wear(book: Control, g) -> TextureRect:
	## Lays the wear for your rank over the book art: under the writing, and never in the way of a click.
	## With no picture for the rank (the art is optional) the book is shown as it is.
	var path := wear_path(str(g.rank_name())) if g != null else ""
	if path == "" or not ResourceLoader.exists(path):
		return null
	var w := TextureRect.new()
	w.name = "wear"
	w.texture = load(path)
	w.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	w.stretch_mode = TextureRect.STRETCH_SCALE
	w.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(w)
	return w


func _column(book: Control, box: Rect2) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.position = box.position * BOOK
	sc.size = box.size * BOOK
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	book.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	sc.add_child(v)
	return v


var _notes_timer := Timer.new()
var _notes_saved := ""


func _notification(what: int) -> void:
	# Quitting with My Notes open: write what is there before the window goes (#400).
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		_keep_notes()


func close() -> void:
	_keep_notes()
	closed.emit()
	queue_free()


func _keep_notes() -> void:
	_notes_timer.stop()
	if game == null:
		return
	if notes != null and is_instance_valid(notes):
		game.state["notes"] = notes.text
	var now := str(game.state.get("notes", ""))
	if _notes_saved != now:
		_notes_saved = now
		game.save_game()


func _unhandled_key_input(event: InputEvent) -> void:
	if get_parent() != null and get_parent().get_child(get_parent().get_child_count() - 1) != self:
		return      # something is open on top of the notebook (two documents being compared): that takes the key
	if event.is_action_pressed("leave"):
		close()
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- pages

func show_tab(t: String) -> void:
	_keep_notes()
	notes = null
	tab = t
	for name in tab_buttons:
		var b: Button = tab_buttons[name]
		var on: bool = name == t
		# Same foot for all, so only the top of the one in use moves.
		var top := MARK_TOP - (MARK_PROUD if on else 0.0)
		b.position = Vector2(float(b.get_meta("x")), top)
		b.size = Vector2(MARK_W, MARK_FOOT - top)
		var sb := StyleBoxTexture.new()
		sb.texture = load("res://assets/ui/book/tab-on.webp" if on else "res://assets/ui/book/tab.webp")
		# The picture has clear space round the tab: use the tab itself, and keep the words in the part you can see.
		sb.region_rect = Rect2(5, 5, 234, 120)
		sb.set_content_margin(SIDE_BOTTOM, MARK_FOOT - (TAB_H + 106.0 * SCALE) + 4.0)
		sb.set_content_margin(SIDE_TOP, 6.0)
		var hov: StyleBoxTexture = sb.duplicate()
		hov.modulate_color = Color(1.12, 1.1, 1.0)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_stylebox_override("hover", hov)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(key, Color("f3e6c4") if on else INK)
	for col in [left, right]:
		for c in col.get_children():
			col.remove_child(c)
			c.queue_free()
	right_scroll.visible = true
	match t:
		"Cases": _cases()
		"Evidence": _evidence()
		"Suspects": _suspects()
		"Witnesses": _witnesses()
		"Timeline": _timeline()
		"My Notes": _notes()
		"Clippings": _clippings()


func _head(col: VBoxContainer, text: String) -> void:
	_line(col, text, 30, INK)
	var rule := ColorRect.new()
	rule.color = Color(0.45, 0.33, 0.18, 0.55)
	rule.custom_minimum_size = Vector2(0, 2)
	col.add_child(rule)


func _line(col: VBoxContainer, text: String, size := 25, colour := INK) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	col.add_child(l)


func _bridge_live() -> bool:
	return bridge != null and bridge.in_progress()


func _cases() -> void:
	_head(left, "Current Watch assignment")
	if _bridge_live():
		var p: Dictionary = bridge.page()
		_line(left, str(p["title"]), 26)
		_line(left, str(p["text"]))
		for a in p["actions"]:
			_line(left, "•  " + str(a[1]), 24, CLUE)
	elif game.active_case() != null:
		var c: Dictionary = game.active_case()
		var a: Dictionary = game.active()
		_line(left, str(c["title"]), 26)
		_line(left, "Where: " + str(c["where"]), 23, SOFT)
		_line(left, str(c["brief"]))
		_line(left, "Leads", 26, SOFT)
		for lead in game.open_leads(c, a):
			_line(left, "•  %s — %s" % [lead["label"], game.place_name(lead["place"])], 24, CLUE)
		if game.file_ready(c, a):
			_line(left, "•  You have enough to file a report.", 24, CLUE)
	else:
		_line(left, "No case in hand. The duty desk in the Watch House has the list; Sergeant Colon would like some of it to go away.")
	_head(right, "Filed")
	var any := false
	if bridge != null and bridge.started() and not bridge.in_progress():
		_line(right, "✓  " + BridgeCase.TITLE, 24)
		_line(right, bridge._filed_line(), 23, SOFT)
		any = true
	var done: Dictionary = game.state["completed"]
	for id in done:
		var rec: Dictionary = done[id]
		var verdict := "case closed" if rec["outcome"] == "full" else "partial report"
		_line(right, "✓  " + str(rec["title"]), 24)
		_line(right, "%s, %d merit. %s" % [verdict.capitalize(), int(rec["merit"]), rec.get("summary", "")], 23, SOFT)
		any = true
	if not any:
		_line(right, "Nothing filed yet.", 24, SOFT)


func _evidence() -> void:
	_head(left, "Evidence")
	var any := false
	if bridge != null and bridge.started() and bridge.in_progress():
		for e in bridge.page()["evidence"]:
			_line(left, "•  " + str(e))
			any = true
	if game.active_case() != null:
		var c: Dictionary = game.active_case()
		for clue in game.active()["clues"]:
			var t: String = game.clue_text(c, clue)
			if t != "":
				_line(left, "•  " + t)
				any = true
	# Things you set side by side: kept with their case, in hand or filed, and yours to look at again.
	var Compare = load("res://scripts/compare.gd")
	var all: Dictionary = Compare.items()
	for which in all:
		var it: Dictionary = all[which]
		var case_id := str(it["case"])
		var in_hand: bool = game.active_case() != null and str(game.active_case()["id"]) == case_id and (game.active()["done"] as Array).has(it["after"])
		if case_id == "bridge":      # the opening case keeps its own record
			var bs = game.state.get("bridge")
			in_hand = bs is Dictionary and str(bs.get("status", "")) != "filed" and (bs.get("evidence", []) as Array).has(it["after"])
		var was_found: bool = Compare.is_found(game, which)
		if not (in_hand or was_found):
			continue
		if not in_hand:
			var filed: Dictionary = game.state["completed"].get(case_id, {})
			_line(left, BridgeCase.TITLE if case_id == "bridge" else str(filed.get("title", "An earlier case")), 23, SOFT)
		var b := Button.new()
		b.name = "compare-" + str(which)
		b.text = "•  " + str(it["found"] if was_found else it["waiting"]) + "  ▸"
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size", 25)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(key, CLUE)
		b.pressed.connect(func():
			var c: Control = Compare.open(get_parent(), game, str(which))
			c.closed.connect(func(): if is_inside_tree(): show_tab("Evidence")))
		left.add_child(b)
		any = true
	# Filed cases keep what you found (#404): one line each, opened with a click, newest first.
	var filed: Array = []
	for id in game.state["completed"]:
		var rec: Dictionary = game.state["completed"][id]
		if not (rec.get("clues", []) as Array).is_empty() and game.case_by_id(str(id)) != null:
			filed.append(str(id))
	filed.sort_custom(func(x, y): return int(game.state["completed"][x].get("n", 0)) > int(game.state["completed"][y].get("n", 0)))
	if not filed.is_empty():
		_line(left, "Earlier cases", 23, SOFT)
	for id in filed:
		var rec2: Dictionary = game.state["completed"][id]
		var open: bool = open_filed == id
		var fb := Button.new()
		fb.name = "filed-" + id
		fb.text = ("▾  " if open else "▸  ") + str(rec2.get("title", id))
		fb.flat = true
		fb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		fb.focus_mode = Control.FOCUS_NONE
		fb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		fb.add_theme_font_size_override("font_size", 24)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			fb.add_theme_color_override(key, INK)
		fb.pressed.connect(func():
			open_filed = "" if open_filed == id else id
			show_tab("Evidence"))
		left.add_child(fb)
		if open:
			var fc = game.case_by_id(id)
			for clue in rec2["clues"]:
				var t2: String = game.clue_text(fc, clue)
				if t2 != "":
					_line(left, "     •  " + t2, 22, SOFT)
		any = true
	if not any:
		_line(left, "No evidence yet. What you find and what people tell you is written down here.", 24, SOFT)
	_head(right, "On your belt")
	_line(right, "Watch badge")
	var kit: String = Wares.summary(game)
	if kit != "":
		_line(right, kit)
	_line(right, "%d coins" % game.coins(), 24, SOFT)
	if int(game.state.get("sent_home", 0)) > 0:
		_line(right, "%d sent home to the mine so far" % int(game.state["sent_home"]), 20, SOFT)
	_head(right, "Service record")
	var record := "%s · %d merit · %d cases filed" % [game.rank_name(), game.merit(), game.state["completed"].size()]
	var nxt = Partners.next_rank(game.merit())
	if nxt != null:
		record += "\nNext: %s at %d merit" % [nxt["name"], nxt["merit"]]
	_line(right, record, 24, SOFT)
	_line(right, "Partner: " + str(Partners.LIST[game.partner()]["full"]), 24, SOFT)


func _suspects() -> void:
	_head(left, "Suspects")
	var any := false
	if bridge != null and bridge.started():
		var b = bridge.state()
		var ev: Array = b.get("evidence", [])
		if ev.has("lookout") or str(b.get("lookout", "")) != "":
			_line(left, "The lad in the flat cap", 25)
			_line(left, "Lookout on Brass Bridge. Paid to watch which carts crossed.", 23, SOFT)
			any = true
		if ev.has("collector"):
			_line(left, "The collector", 25)
			_line(left, "Takes money on the bridge for “directions”.", 23, SOFT)
			any = true
		if ev.has("order"):
			_line(left, BridgeCase.TRADER, 25)
			_line(left, "His mark is on the signed route order, and matches the clerk’s tally.", 23, SOFT)
			any = true
	if not any:
		_line(left, "Nobody yet. A name goes in here when the evidence points at someone, and not before.", 24, SOFT)
	right_scroll.visible = false


func _witnesses() -> void:
	_head(left, "Witnesses")
	var cases: Array[Dictionary] = []
	if _bridge_live():
		cases.append({"title": BridgeCase.TITLE, "entries": bridge.witness_statements(), "filed": false})
	if game.active_case() != null:
		var c: Dictionary = game.active_case()
		cases.append({"title": c["title"], "entries": game.witness_statements(c, game.active()), "filed": false})
	if cases.is_empty():
		cases.append({"title": "No case in hand", "entries": [], "filed": false})
	var filed: Array[Dictionary] = []
	if bridge != null and bridge.started() and not bridge.in_progress():
		filed.append({"title": BridgeCase.TITLE, "entries": bridge.witness_statements(), "filed": true,
			"at": bridge.state().get("filedAt", 0)})
	for record in game.state["completed"].values():
		filed.append({"title": record["title"], "entries": record.get("witnesses", []), "filed": true,
			"at": record.get("at", 0)})
	filed.sort_custom(func(a, b): return float(a["at"]) > float(b["at"]))
	cases.append_array(filed)

	var picker := OptionButton.new()
	picker.name = "witness-case"
	picker.fit_to_longest_item = false
	picker.clip_text = true
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for record in cases:
		var label := ("Filed: " if record["filed"] else "") + str(record["title"])
		picker.add_item(label)
		picker.get_popup().set_item_tooltip(picker.item_count - 1, label)
	picker.tooltip_text = picker.get_item_text(0)
	left.add_child(picker)
	var people := VBoxContainer.new()
	people.name = "witness-list"
	people.add_theme_constant_override("separation", 8)
	left.add_child(people)
	picker.item_selected.connect(func(i):
		picker.tooltip_text = picker.get_item_text(i)
		_show_witnesses(people, cases[i]))
	_show_witnesses(people, cases[0])


func _show_witnesses(people: VBoxContainer, record: Dictionary) -> void:
	for child in people.get_children():
		people.remove_child(child)
		child.queue_free()
	var groups := {}
	for entry in record["entries"]:
		var who: String = entry["speaker"]
		if not groups.has(who):
			groups[who] = []
		groups[who].append(entry)
	if groups.is_empty():
		_line(people, "No statements were saved for this case." if record["filed"] else "Nobody questioned yet.", 24, SOFT)
		_show_witness_statement("Witness statements", [])
		return
	for who in groups:
		var button := Button.new()
		button.text = who
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 25)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(key, CLUE)
		button.pressed.connect(_show_witness_statement.bind(who, groups[who]))
		people.add_child(button)
	var first: String = groups.keys()[0]
	_show_witness_statement(first, groups[first])


func _show_witness_statement(who: String, entries: Array) -> void:
	for child in right.get_children():
		right.remove_child(child)
		child.queue_free()
	right_scroll.scroll_vertical = 0
	_head(right, who)
	if entries.is_empty():
		_line(right, "Choose a case and a witness to read their statement here.", 24, SOFT)
	for entry in entries:
		_line(right, str(entry["place"]), 23, SOFT)
		_line(right, str(entry["text"]))
		if not str(entry.get("follow_up", "")).is_empty():
			_line(right, "After your decision", 23, SOFT)
			_line(right, str(entry["follow_up"]))


func _timeline() -> void:
	_head(left, "Timeline")
	var items: Array = []
	var b = game.state.get("bridge")
	if b != null:
		if str(b.get("status", "")) == "filed":
			items.append([float(b.get("filedAt", 0)), "Filed: " + BridgeCase.TITLE])
		else:
			items.append([0.0, "Answered the alarm on Brass Bridge"])
	for id in game.state["completed"]:
		var rec: Dictionary = game.state["completed"][id]
		items.append([float(rec.get("at", 0)), "Filed: " + str(rec["title"])])
	var inc = game.state.get("incidents")
	if inc != null:
		for e in inc["log"]:
			items.append([float(e.get("at", 0)), "On the beat: " + str(e["type"]).replace("-", " ")])
	var a = game.active()
	if a != null:
		items.append([float(a.get("startedAt", 0)), "Took on: " + str(a["title"])])
	items.sort_custom(func(x, y): return x[0] < y[0])
	if items.is_empty():
		_line(left, "Nothing yet. Your service is written up here as it happens.", 24, SOFT)
	var n := 1
	for it in items:
		_line(left, "%d.  %s" % [n, it[1]])
		n += 1
	right_scroll.visible = false


func _notes() -> void:
	_head(left, "My Notes")
	notes = TextEdit.new()
	notes.text = str(game.state.get("notes", ""))
	_notes_saved = notes.text
	notes.placeholder_text = "Write anything you want to remember. It is saved with your game."
	notes.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	notes.custom_minimum_size = Vector2(0, 500)
	notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes.add_theme_font_size_override("font_size", 24)
	notes.add_theme_color_override("font_color", INK)
	notes.add_theme_color_override("font_placeholder_color", Color(0.42, 0.33, 0.2, 0.7))
	notes.add_theme_color_override("caret_color", INK)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 0.97, 0.86, 0.35)
	sb.border_color = Color(0.45, 0.33, 0.18, 0.5)
	sb.set_border_width_all(1)
	sb.set_content_margin_all(10)
	notes.add_theme_stylebox_override("normal", sb)
	notes.add_theme_stylebox_override("focus", sb)
	left.add_child(notes)
	# #400: keep every edit. The words go into the save at once; the disk write waits for a pause in the typing.
	notes.text_changed.connect(func():
		if game != null and notes != null:
			game.state["notes"] = notes.text
			_notes_timer.start())
	right_scroll.visible = false


func _clippings() -> void:
	_head(left, "Clippings")
	var stories: Array = News.new(game).watch_stories("times")
	if stories.is_empty():
		_line(left, "Nothing cut out yet. When the papers write about your work, it is kept here.", 24, SOFT)
		right_scroll.visible = false
		return
	var i := 0
	for s in stories:
		var col: VBoxContainer = left if i % 2 == 0 else right
		_line(col, str(s["headline"]), 25)
		_line(col, str(s["body"]), 23, SOFT)
		i += 1
	if stories.size() == 1:
		right_scroll.visible = false
