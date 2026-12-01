extends Control
## The duty screen: take City cases from Colon or Carrot, follow leads to places,
## question people, make choices, keep the Notebook and file reports for merit.
## Until the streets are built, "Go to" takes you straight to a place.

signal closed

const INK := Color("3a2a16")
const INK_SOFT := Color("6b5434")
const CLUE := Color("7a3b12")
const BRASS := Color("f3e6c4")

var status: Label
var page: VBoxContainer
var scroll: ScrollContainer
var first_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("1a140d")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 40)
	outer.offset_left = 40
	outer.offset_right = -40
	outer.offset_top = 24
	outer.offset_bottom = -24
	outer.add_theme_constant_override("separation", 16)
	add_child(outer)

	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	outer.add_child(bar)
	var title := Label.new()
	title.text = "Watch duty"
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", BRASS)
	bar.add_child(title)
	status = Label.new()
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 24)
	status.add_theme_color_override("font_color", Color("c9b58a"))
	bar.add_child(status)
	for b in [["Current case", show_home], ["City cases", show_board], ["Notebook", show_notebook], ["Main menu", func(): closed.emit()]]:
		var btn := Button.new()
		btn.text = b[0]
		btn.add_theme_font_size_override("font_size", 22)
		btn.custom_minimum_size = Vector2(0, 48)
		btn.pressed.connect(b[1])
		bar.add_child(btn)

	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(center)
	var sheet := PanelContainer.new()
	sheet.custom_minimum_size = Vector2(1100, 820)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("efe3c2")
	style.border_color = Color("6b4f2c")
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(36)
	sheet.add_theme_stylebox_override("panel", style)
	center.add_child(sheet)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sheet.add_child(scroll)
	page = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 14)
	scroll.add_child(page)

	Game.changed.connect(_update_status)
	_update_status()
	show_home()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("leave"):
		closed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_N, KEY_TAB:
				show_notebook()
				get_viewport().set_input_as_handled()
			KEY_C:
				show_board()
				get_viewport().set_input_as_handled()


func _update_status() -> void:
	status.text = "%s   ·   %d merit   ·   %d coins" % [Game.rank_name(), Game.merit(), Game.coins()]


# ---------------------------------------------------------------- page building

func _clear() -> void:
	for child in page.get_children():
		child.queue_free()
	first_button = null
	scroll.scroll_vertical = 0


func _label(text: String, size: int, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(1000, 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	page.add_child(l)
	return l


func _heading(text: String) -> void:
	_label(text, 36, INK)
	var line := ColorRect.new()
	line.color = Color("a88a5c")
	line.custom_minimum_size = Vector2(1000, 2)
	page.add_child(line)


func _speaker(text: String) -> void:
	if text != "":
		_label(text, 22, INK_SOFT)


func _say(text: String) -> void:
	_label(text, 26, INK)


func _info(text: String) -> void:
	_label(text, 22, INK_SOFT)


func _note(text: String) -> void:
	_label("✎  Noted: " + text, 23, CLUE)


func _gap() -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 6)
	page.add_child(c)


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = "›  " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(1000, 52)
	b.add_theme_font_size_override("font_size", 24)
	for state in [["normal", "5a4128"], ["hover", "7a5833"], ["pressed", "3e2c1a"], ["focus", "7a5833"]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(state[1])
		sb.set_corner_radius_all(4)
		sb.set_content_margin_all(10)
		if state[0] == "focus":
			sb.draw_center = false
			sb.border_color = Color("e8c77a")
			sb.set_border_width_all(2)
		b.add_theme_stylebox_override(state[0], sb)
	b.add_theme_color_override("font_color", Color("f3e6c4"))
	b.add_theme_color_override("font_hover_color", Color("fff6dc"))
	b.add_theme_color_override("font_focus_color", Color("fff6dc"))
	b.pressed.connect(action)
	page.add_child(b)
	if first_button == null:
		first_button = b
		b.call_deferred("grab_focus")
	return b


# ---------------------------------------------------------------- pages

func show_home() -> void:
	_clear()
	var c = Game.active_case()
	if c == null:
		_heading("No case on")
		_say("Sergeant Colon and Captain Carrot both have work going. Take a case from City cases.")
		_info("%d cases waiting, %d filed." % [Game.available_cases().size(), Game.state["completed"].size()])
		_gap()
		_button("City cases", show_board)
		_button("Notebook", show_notebook)
		return
	var a: Dictionary = Game.active()
	_heading(c["title"])
	_info("Where: " + str(c["where"]))
	_say(c["brief"])
	_gap()
	_label("Leads", 28, INK)
	var places: Array = []
	for lead in Game.open_leads(c, a):
		_info("•  " + lead["label"] + " — " + Game.place_name(lead["place"]) + ("" if lead["hint"] == "" else ". " + lead["hint"]))
		if not places.has(lead["place"]):
			places.append(lead["place"])
	_gap()
	for p in places:
		_button("Go to " + Game.place_name(p), show_place.bind(p))
	_button("Notebook", show_notebook)


func show_place(place: String) -> void:
	_clear()
	var c = Game.active_case()
	if c == null:
		show_home()
		return
	var name := Game.place_name(place)
	_heading(name.substr(0, 1).to_upper() + name.substr(1))
	var here := _leads_at(c, place)
	if here.is_empty():
		_say("Nothing more for you here just now.")
	for lead in here:
		if lead.has("file"):
			_button(lead["label"], show_file.bind(c))
		else:
			_button(lead["label"], run_scene.bind(c, lead["scene"], place))
	_button("Back to the case", show_home)


func _leads_at(c: Dictionary, place: String) -> Array:
	var out: Array = []
	var a = Game.active()
	if a == null or a["id"] != c["id"]:
		return out
	for lead in Game.open_leads(c, a):
		if lead["place"] == place:
			out.append(lead)
	return out


func run_scene(c: Dictionary, s: Dictionary, place: String) -> void:
	_clear()
	if s.has("choice"):
		_heading(s["title"])
		_speaker(str(s.get("speaker", "")))
		_say(s["text"])
		_gap()
		_info(s["choice"]["prompt"])
		for o in s["choice"]["options"]:
			if o.has("tradeoff"):
				_info("•  " + o["label"] + ": " + o["tradeoff"])
		for o in s["choice"]["options"]:
			_button(o["label"], _choose.bind(c, s, o, place))
		_button("Decide later", show_place.bind(place))
		return
	var r: Dictionary = Game.play_scene(c, s)
	_heading(r["title"])
	_speaker(r["speaker"])
	_say(r["text"])
	for n in r["notes"]:
		_note(n)
	_after_step(c, place)


func _choose(c: Dictionary, s: Dictionary, o: Dictionary, place: String) -> void:
	var r: Dictionary = Game.choose(c, s, o)
	_clear()
	_heading(r["title"])
	_say(r["text"])
	for n in r["notes"]:
		_note(n)
	_after_step(c, place)


func _after_step(c: Dictionary, place: String) -> void:
	_gap()
	for lead in _leads_at(c, place):
		if lead.has("file"):
			_button(lead["label"], show_file.bind(c))
		else:
			_button(lead["label"], run_scene.bind(c, lead["scene"], place))
	var a = Game.active()
	if a != null and a["id"] == c["id"]:
		var shown: Array = [place]
		for lead in Game.open_leads(c, a):
			if not shown.has(lead["place"]):
				shown.append(lead["place"])
				_button("Go to " + Game.place_name(lead["place"]) + " (" + lead["label"] + ")", show_place.bind(lead["place"]))
	_button("Back to the case", show_home)


func show_file(c: Dictionary, message := "") -> void:
	_clear()
	var f: Dictionary = c["file"]
	_heading(f["title"])
	_speaker(f["officer"])
	_say(f["prompt"])
	if message != "":
		_label(message, 24, CLUE)
	_gap()
	_info("What did you establish?")
	for finding in f["findings"]:
		_button(finding["label"], _submit.bind(c, finding))
	_button("Not yet — keep investigating", show_home)


func _submit(c: Dictionary, finding: Dictionary) -> void:
	var r: Dictionary = Game.submit(c, finding)
	if not r["ok"]:
		show_file(c, r["reject"])
		return
	_clear()
	_heading("Report filed · " + c["title"])
	_speaker(c["file"]["officer"])
	_say(r["reply"])
	_gap()
	var pay: Array = []
	if r["merit"] > 0:
		pay.append("+%d merit" % r["merit"])
	if r["coins"] > 0:
		pay.append("+%d coins" % r["coins"])
	var lead_in := "Case closed. " if r["outcome"] == "full" else "Report filed: an honest account of what you established. "
	_label(lead_in + ", ".join(pay) + ("." if not pay.is_empty() else ""), 24, CLUE)
	_button("City cases", show_board)


func show_board() -> void:
	_clear()
	_heading("City cases")
	var a = Game.active()
	if a != null:
		_say("You're already on " + str(a["title"]) + ". Finish it, or hand it back.")
		_button("Back to " + str(a["title"]), show_home)
		_button("Hand the case back (you lose the clues)", _abandon)
		return
	var list: Array = Game.available_cases()
	if list.is_empty():
		_say("Every case is filed. The city is, briefly, in order.")
		return
	for c in list:
		_button(c["title"] + "   —   " + c["where"], show_briefing.bind(c))


func _abandon() -> void:
	Game.abandon()
	show_board()


func show_briefing(c: Dictionary) -> void:
	_clear()
	_heading(c["title"])
	_say(c["giverLine"])
	_gap()
	_info(c["brief"])
	_gap()
	_button("Take the case", _accept.bind(c))
	_button("Not this one", show_board)


func _accept(c: Dictionary) -> void:
	Game.accept(c)
	show_home()


func show_notebook() -> void:
	_clear()
	_heading("Notebook")
	var c = Game.active_case()
	if c != null:
		var a: Dictionary = Game.active()
		_label(c["title"], 28, INK)
		_info(c["brief"])
		if a["clues"].is_empty():
			_info("No evidence yet.")
		for clue in a["clues"]:
			var t: String = Game.clue_text(c, clue)
			if t != "":
				_note(t)
		_gap()
	var done: Dictionary = Game.state["completed"]
	if not done.is_empty():
		_label("Filed", 28, INK)
		for id in done:
			var rec: Dictionary = done[id]
			var verdict := "case closed" if rec["outcome"] == "full" else "partial report"
			_info("✓  %s — %s, %d merit. %s" % [rec["title"], verdict, int(rec["merit"]), rec.get("summary", "")])
	if c == null and done.is_empty():
		_say("Nothing written yet. Take a case.")
	_gap()
	_button("Back", show_home)
