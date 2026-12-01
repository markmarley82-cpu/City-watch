extends Control
## The duty screen: take City cases from Colon or Carrot, follow leads to places,
## question people, make choices, keep the Notebook and file reports for merit.
## Until the streets are built, "Go to" takes you straight to a place.

signal closed

const UI := preload("res://scripts/ui.gd")
const INK := UI.INK
const INK_SOFT := UI.INK_SOFT
const CLUE := UI.CLUE
const TEXT_W := 900

var status: Label
var page: VBoxContainer
var scroll: ScrollContainer
var first_button: Button


func _ready() -> void:
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UI.cover("res://assets/ui/watch-desk.webp"))
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.25)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	# Left: rank, merit and coins on a leather plate.
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UI.leather_style())
	plate.position = Vector2(36, 32)
	add_child(plate)
	var plate_box := VBoxContainer.new()
	plate.add_child(plate_box)
	var who := Label.new()
	who.text = "Watch duty"
	who.add_theme_font_size_override("font_size", 34)
	who.add_theme_color_override("font_color", UI.BRASS)
	plate_box.add_child(who)
	status = Label.new()
	status.add_theme_font_size_override("font_size", 22)
	status.add_theme_color_override("font_color", Color("e2c98f"))
	plate_box.add_child(status)

	# Right: the kit, as in the browser game.
	var kit := VBoxContainer.new()
	kit.add_theme_constant_override("separation", 18)
	kit.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	kit.offset_left = -170
	kit.offset_right = -40
	kit.offset_top = 32
	add_child(kit)
	kit.add_child(UI.icon_button("res://assets/ui/duty.webp", "Current case", show_home))
	kit.add_child(UI.icon_button("res://assets/ui/notebook.webp", "Notebook", show_notebook))
	kit.add_child(UI.icon_button("res://assets/ui/map.webp", "City cases", show_board))
	kit.add_child(UI.leather_button("Leave", func(): closed.emit(), 22))

	# Middle: the parchment sheet on the desk.
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var sheet := PanelContainer.new()
	sheet.custom_minimum_size = Vector2(1060, 960)
	sheet.add_theme_stylebox_override("panel", UI.parchment_style())
	center.add_child(sheet)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sheet.add_child(scroll)
	page = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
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
	status.text = "%s  ·  %d merit  ·  %d coins" % [Game.rank_name(), Game.merit(), Game.coins()]


# ---------------------------------------------------------------- page building

func _clear() -> void:
	for child in page.get_children():
		child.queue_free()
	first_button = null
	scroll.scroll_vertical = 0


func _label(text: String, size: int, colour: Color, parent: Container = null, width := TEXT_W) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	(parent if parent != null else page).add_child(l)
	return l


func _heading(text: String) -> void:
	_label(text, 40, INK)
	var line := ColorRect.new()
	line.color = UI.RULE
	line.custom_minimum_size = Vector2(TEXT_W, 2)
	page.add_child(line)


func _speech(speaker: String, text: String) -> void:
	## Who's talking, with their portrait when we have one, then what they say.
	var face: Texture2D = UI.portrait_for(speaker) if speaker != "" else null
	if face == null:
		if speaker != "":
			_label(speaker, 22, INK_SOFT).add_theme_font_override("font", UI.serif())
		_say(text)
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	page.add_child(row)
	var frame := PanelContainer.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color("2b1d10")
	fs.border_color = Color("8a6b3f")
	fs.set_border_width_all(3)
	fs.set_corner_radius_all(4)
	fs.set_content_margin_all(3)
	frame.add_theme_stylebox_override("panel", fs)
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(frame)
	var pic := TextureRect.new()
	pic.texture = face
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.custom_minimum_size = Vector2(150, 150)
	frame.add_child(pic)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	row.add_child(col)
	_label(speaker, 22, INK_SOFT, col, TEXT_W - 180)
	_label(text, 27, INK, col, TEXT_W - 180)


func _say(text: String) -> void:
	_label(text, 27, INK)


func _info(text: String) -> void:
	_label(text, 23, INK_SOFT)


func _note(text: String) -> void:
	_label("✎  Noted: " + text, 24, CLUE)


func _gap() -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 8)
	page.add_child(c)


func _button(text: String, action: Callable) -> Button:
	var b := UI.link_button(text, action)
	b.custom_minimum_size = Vector2(TEXT_W, 0)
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
		_speech(str(s.get("speaker", "")), s["text"])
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
	_speech(str(r["speaker"]), r["text"])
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
	_speech(str(f["officer"]), f["prompt"])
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
	_speech(str(c["file"]["officer"]), r["reply"])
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
	var giver := str(c["giverLine"])
	var split := giver.find(":")
	if split > 0 and split < 40:
		_speech(giver.substr(0, split), giver.substr(split + 1).strip_edges())
	else:
		_say(giver)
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
