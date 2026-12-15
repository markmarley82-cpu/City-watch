extends Control
## The duty screen: take City cases from Colon or Carrot, follow leads to places,
## question people, make choices, keep the Notebook and file reports for merit.
## Leads away from the desk are walked to in the street; the desk only says where they are.

signal closed
signal fight_requested(kind: String)
signal go_outside
signal to_vimes      # promoted to Lance-Constable: Vimes sees you in his office (story beat 2)
signal to_palace     # the last night filed: the Patrician will see you (the end of the story)

const UI := preload("res://scripts/ui.gd")
const BridgeCase := preload("res://scripts/bridge_case.gd")
const Incidents := preload("res://scripts/incidents.gd")
const Partners := preload("res://scripts/partners.gd")
const Footnotes := preload("res://scripts/footnotes.gd")
const Looks := preload("res://scripts/looks.gd")
const INK := UI.INK
const INK_SOFT := UI.INK_SOFT
const CLUE := UI.CLUE
const TEXT_W := 900

var status: Label
var page: VBoxContainer
var scroll: ScrollContainer
var first_button: Button
var bridge
var incidents
var name_edit: LineEdit


func _ready() -> void:
	theme = UI.theme()
	bridge = BridgeCase.new(Game)
	incidents = Incidents.new(Game)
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
	kit.add_child(UI.leather_button("Papers", show_papers, 22))
	kit.add_child(UI.leather_button("Go outside", func(): go_outside.emit(), 22))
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


func show_papers() -> void:
	Audio.play("page")
	var paper = load("res://scripts/newspaper.gd").new()
	add_child(paper)
	Footnotes.show(paper, Footnotes.for_event(Game, "newspaper"), Game)
	paper.closed.connect(paper.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or get_children().any(func(c): return c.has_signal("closed") and c.get_script() != null and c.get_script().resource_path.ends_with("newspaper.gd")):
		return
	if event.is_action_pressed("leave"):
		closed.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if book != null and is_instance_valid(book) and event.physical_keycode != KEY_N:
			return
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
	if folio != null and is_instance_valid(folio):
		folio.queue_free()
	folio = null
	scroll.get_parent().visible = true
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
	Audio.play("clue", 0.8)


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

func _promotion_due() -> bool:
	if not Game.state.has("recruit") or bridge.in_progress() and bridge.state()["status"] == "prologue":
		return false
	if Game.state["completed"].has("CW-ST-04") and not Game.state.get("story", {}).get("palace", false) and to_palace.get_connections().size() > 0:
		to_palace.emit()
		return true
	if int(Game.state.get("rank_seen", 0)) < Game.rank_level():
		if int(Game.state.get("rank_seen", 0)) in [0, 1, 2] and to_vimes.get_connections().size() > 0:
			to_vimes.emit()      # Lance-Constable is given upstairs, by Vimes himself, with a case to go with it
			return true
		show_promotion()
		return true
	return false


func show_home() -> void:
	Audio.scene("interior")
	if not Game.state.has("recruit"):
		show_signup()
		return
	if _promotion_due():
		return
	if bridge.in_progress():
		show_bridge()
		return
	_clear()
	var c = Game.active_case()
	if c == null:
		_heading("No case on")
		_say("Sergeant Colon and Captain Carrot both have work going. Take a case from City cases.")
		_info("%d cases waiting, %d filed." % [Game.available_cases().filter(func(x): return not x.get("side", false)).size(), Game.state["completed"].size()])
		_gap()
		_button("Walk your beat", show_beat)
		_button("City cases", show_board)
		if Game.rank_level() >= 2:      # Constable: you've earned the choosing (story beat 3)
			_button("Choose your partner (now: %s)" % Partners.LIST[Game.partner()]["name"], show_partners)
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
	# The desk is here in the Watch House. Everywhere else you walk to: the street marks the way.
	if places.has("desk"):
		_button("At the desk: " + Game.place_name("desk"), show_place.bind("desk"))
	if places.any(func(p): return p != "desk"):
		_button("Go outside and follow the red dashes", func(): go_outside.emit())
	_button("Notebook", show_notebook)


func show_place(place: String) -> void:
	_clear()
	var c = Game.active_case()
	if c == null:
		show_home()
		return
	var name := Game.place_name(place)
	_heading(name.substr(0, 1).to_upper() + name.substr(1))
	Footnotes.show(self, Footnotes.for_place(Game, name), Game)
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
		var elsewhere := false
		for lead in Game.open_leads(c, a):
			if not shown.has(lead["place"]):
				shown.append(lead["place"])
				elsewhere = true
				_info("•  Next: " + lead["label"] + " — " + Game.place_name(lead["place"]))
		if elsewhere:
			_button("Go outside and follow the red dashes", func(): go_outside.emit())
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
	if int(r.get("home", 0)) > 0:
		pay.append("%d sent home to the mine" % r["home"])
	Footnotes.show(self, Footnotes.for_event(Game, "merit"), Game)
	Audio.play("case-closed" if r["outcome"] == "full" else "reward")
	var lead_in := "Case closed. " if r["outcome"] == "full" else "Report filed: an honest account of what you established. "
	_label(lead_in + ", ".join(pay) + ("." if not pay.is_empty() else ""), 24, CLUE)
	_button("City cases", show_board)


func show_board() -> void:
	if _promotion_due():
		return
	_clear()
	_heading("City cases")
	if not bridge.started():
		_button("Thief on Brass Bridge!   —   your first case", func():
			bridge.start()
			show_bridge())
	elif bridge.in_progress():
		_button("Back to: " + BridgeCase.TITLE, show_bridge)
	var a = Game.active()
	if a != null:
		_say("You're already on " + str(a["title"]) + ". Finish it, or hand it back.")
		_button("Back to " + str(a["title"]), show_home)
		_button("Hand the case back (you lose the clues)", _abandon)
		return
	var list: Array = Game.available_cases().filter(func(x): return not x.get("side", false))
	var later := 0      # cases held for a higher rank (docs/STORY-PLAN.md)
	var story_wait := ""     # the next story beat, held for patrol work (bug sweep, 13 Dec: it said "a rank")
	for c in Game.all_cases():
		if not Game.is_completed(c) and not list.has(c) and not c.get("side", false):
			var gap: Dictionary = c.get("patrolSince", {})
			var after_done := true
			for b in c.get("after", []):
				if not Game.state["completed"].has(str(b)): after_done = false
			if not gap.is_empty() and after_done and int(c.get("rank", 0)) <= Game.rank_level():
				var left: int = int(gap.get("count", 0)) - Game.patrol_since(str(gap.get("case", "")))
				story_wait = "Mister Vimes's next job will keep. Walk your beat first: %d more %s." % [left, "case" if left == 1 else "cases"]
			elif int(c.get("rank", 0)) > Game.rank_level():
				later += 1
	if list.is_empty() and story_wait != "":
		_say(story_wait)
		return
	if list.is_empty():
		_say("Nothing on the board for your rank just now. Walk your beat; the city will think of something." if later > 0 else "Every case is filed. The city is, briefly, in order.")
		return
	for c in list:
		_button(c["title"] + "   —   " + c["where"], show_briefing.bind(c))
	if story_wait != "":
		_info(story_wait)
	if later > 0:
		_info("%d more %s for when you've gone up a rank." % [later, "case waits" if later == 1 else "cases wait"])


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


var book: Control


func show_notebook() -> void:
	## The same leather notebook as on the streets.
	if book != null and is_instance_valid(book):
		if not book.typing():
			book.close()
		return
	book = load("res://scripts/notebook.gd").open(self, Game, bridge)
	book.closed.connect(func(): book = null)


# ---------------------------------------------------------------- sign-up and the Bridge case

# One crop and foot line for every recruit. It includes the troll’s full outline
# and keeps the dwarf shorter at the same preview scale.
const RECRUIT_PREVIEW := Rect2(0, 0, 320, 448)

var signup_look := "human"
var look_cards := {}
var signature_letter := RegEx.new()


func show_signup() -> void:
	_clear()
	_set_signing_lock(true)
	name_edit = null
	_heading("Ankh-Morpork City Watch · Recruitment")
	_speech("The desk sergeant", "“Right. Stand where I can see you. Name? Speak up. And sign here. No, here. That's the bit that says you won't nick anything. Much.”")
	_gap()
	_info("Who's signing up? Click a look, or use the arrow keys and Enter.")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	page.add_child(row)
	look_cards.clear()
	for id in Looks.ORDER:
		row.add_child(_look_card(id))
	for i in Looks.ORDER.size():
		var card: Button = look_cards[Looks.ORDER[i]]
		if i > 0:
			card.focus_neighbor_left = card.get_path_to(look_cards[Looks.ORDER[i - 1]])
		if i + 1 < Looks.ORDER.size():
			card.focus_neighbor_right = card.get_path_to(look_cards[Looks.ORDER[i + 1]])
	_gap()
	look_cards[signup_look].call_deferred("grab_focus")
	look_blurb = _label("", 23, INK_SOFT)
	_select_look(signup_look)
	_gap()
	var next := UI.link_button("Take the oath", show_oath)
	next.custom_minimum_size = Vector2(TEXT_W, 0)
	page.add_child(next)


func _set_signing_lock(locked: bool) -> void:
	# The top-right duty kit is the only direct VBoxContainer anchored there.
	for child in get_children():
		if child is VBoxContainer and child.anchor_left == 1.0 and child.anchor_right == 1.0:
			child.visible = not locked
			break
	# Leave and the duty shortcuts are handled by this screen's unhandled input.
	# Disable those shortcuts, not GUI input: Tab can still move between controls.
	set_process_unhandled_input(not locked)


var signup_name := ""
var look_blurb: Label


var folio: Control


func show_oath() -> void:
	## The oath gets its own signing folio. The words come from data/oath.txt, which
	## the build copies from the browser game's own file (Mark: it must stay the same).
	_clear()
	_set_signing_lock(true)
	signature_letter.compile("\\p{L}")
	scroll.get_parent().visible = false
	folio = Control.new()
	folio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	folio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(folio)
	var size := Vector2(1120, 1400) * 0.72
	var sheet := TextureRect.new()
	sheet.texture = load("res://assets/ui/watch-oath-signing-folio.webp")
	sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sheet.stretch_mode = TextureRect.STRETCH_SCALE
	sheet.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	sheet.offset_left = -size.x / 2 - 230
	sheet.offset_right = size.x / 2 - 230
	sheet.offset_top = -size.y / 2
	sheet.offset_bottom = size.y / 2
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folio.add_child(sheet)
	var title := Label.new()
	title.text = "The Watchman’s Oath"
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = Vector2(0.145, 0.2) * size
	title.size = Vector2(0.71, 0.1) * size
	sheet.add_child(title)
	var t := _browser_oath()
	var oath_label := Label.new()
	oath_label.text = ("“" + t + "”") if t != "" else "…"
	oath_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	oath_label.add_theme_font_size_override("font_size", 26)
	oath_label.add_theme_color_override("font_color", INK)
	oath_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	oath_label.position = Vector2(0.145, 0.315) * size
	oath_label.size = Vector2(0.71, 0.44) * size
	oath_label.clip_text = false
	sheet.add_child(oath_label)
	if t == "" and OS.has_feature("web"):
		_fetch_web_oath(oath_label)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Sign your name"
	name_edit.max_length = 24
	name_edit.position = Vector2(0.145, 0.805) * size
	name_edit.size = Vector2(0.575, 0.076) * size
	name_edit.add_theme_font_override("font", UI.serif_italic())
	name_edit.add_theme_color_override("font_color", INK)
	name_edit.add_theme_color_override("font_placeholder_color", INK_SOFT)
	name_edit.add_theme_color_override("caret_color", INK)
	name_edit.add_theme_color_override("font_selected_color", INK)
	name_edit.add_theme_color_override("selection_color", Color("d8bc89"))
	var line := StyleBoxFlat.new()
	line.draw_center = false
	line.border_color = UI.RULE
	line.border_width_bottom = 1
	line.content_margin_left = 4
	line.content_margin_right = 4
	name_edit.add_theme_stylebox_override("normal", line)
	var focus := line.duplicate() as StyleBoxFlat
	focus.border_color = INK_SOFT
	focus.border_width_bottom = 2
	name_edit.add_theme_stylebox_override("focus", focus)
	sheet.add_child(name_edit)
	name_edit.text = signup_name

	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 16)
	side.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	side.offset_left = size.x / 2 - 190
	side.offset_right = size.x / 2 + 250
	side.offset_top = -170
	side.offset_bottom = 170
	folio.add_child(side)
	var note := PanelContainer.new()
	note.add_theme_stylebox_override("panel", UI.parchment_style())
	side.add_child(note)
	var said := Label.new()
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	said.custom_minimum_size = Vector2(380, 0)
	said.add_theme_font_size_override("font_size", 23)
	said.add_theme_color_override("font_color", INK)
	note.add_child(said)
	var b := UI.leather_button("Sign the oath", _sign, 26)
	b.custom_minimum_size = Vector2(0, 64)
	side.add_child(b)
	var back := UI.leather_button("Back", show_signup, 24)
	back.custom_minimum_size = Vector2(0, 56)
	side.add_child(back)
	name_edit.text_changed.connect(_update_signature.bind(b, said))
	name_edit.text_submitted.connect(func(_name): _sign())
	_update_signature(name_edit.text, b, said)
	name_edit.call_deferred("grab_focus")


func _update_signature(value: String, sign_button: Button, note: Label) -> void:
	signup_name = value
	var display_name := value.strip_edges()
	note.text = "The desk sergeant: “Right hand up. No, your other right. Read it out, %s, and mean most of it.”" % (display_name if display_name != "" else "recruit")
	sign_button.disabled = signature_letter.search(value) == null
	var font := name_edit.get_theme_font("font")
	var font_size := 36
	# Preserve the old 24-character limit and fit wide names on the folio.
	while font_size > 12 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > name_edit.size.x - 14:
		font_size -= 1
	name_edit.add_theme_font_size_override("font_size", font_size)


func _browser_oath() -> String:
	## The oath from data/oath.txt, or else straight from the browser game's own
	## file in the same repository (dist/watch-oath/watch-oath.js), read at runtime
	## so both versions always show the same words.
	if FileAccess.file_exists("res://data/oath.txt"):
		var t := FileAccess.get_file_as_string("res://data/oath.txt").strip_edges()
		if t != "":
			return t
	var path := ProjectSettings.globalize_path("res://").path_join("../dist/watch-oath/watch-oath.js").simplify_path()
	if not FileAccess.file_exists(path):
		return ""
	var re := RegEx.new()
	re.compile("const oath = \"((?:[^\"\\\\]|\\\\.)*)\";")
	var m := re.search(FileAccess.get_file_as_string(path))
	return m.get_string(1).replace("\\'", "'") if m != null else ""


func _fetch_web_oath(target: Label) -> void:
	## On the web build, read the oath from the browser game's file on the same site.
	var here := str(JavaScriptBridge.eval("location.href", true))
	var url := here.get_base_dir().get_base_dir() + "/watch-oath/watch-oath.js"
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(result, code, _headers, body):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200 or not is_instance_valid(target):
			return
		var re := RegEx.new()
		re.compile("const oath = \"((?:[^\"\\\\]|\\\\.)*)\";")
		var m := re.search(body.get_string_from_utf8())
		if m != null:
			target.text = "“" + m.get_string(1).replace("\\'", "'") + "”")
	http.request(url)


func _look_card(id: String) -> Control:
	var look: Dictionary = Looks.LIST[id]
	var card := Button.new()
	card.custom_minimum_size = Vector2(170, 262)
	card.focus_mode = Control.FOCUS_ALL
	card.pressed.connect(_select_look.bind(id))
	card.tooltip_text = look["blurb"]
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("503117")
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(6)
	focus.set_expand_margin_all(3)
	card.add_theme_stylebox_override("focus", focus)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	var a := AtlasTexture.new()
	a.atlas = Looks.room_sheet(look, false)
	# Just the figure, feet at the bottom: humans fill the card, the dwarf stands
	# shorter beside them and the troll fills it his own way.
	a.region = RECRUIT_PREVIEW.grow(0)
	a.filter_clip = true
	var pic := TextureRect.new()
	pic.texture = a
	pic.flip_h = true
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(160, 212)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pic)
	var l := Label.new()
	l.text = look.get("card", look["name"])
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(l)
	look_cards[id] = card
	return card


func _select_look(id: String) -> void:
	signup_look = id
	for k in look_cards:
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(6)
		sb.bg_color = Color(0.55, 0.38, 0.18, 0.28) if k == id else Color(1, 1, 1, 0.12)
		sb.border_color = Color("8a5a22") if k == id else Color(UI.RULE, 0.6)
		sb.set_border_width_all(3 if k == id else 1)
		for state in ["normal", "hover", "pressed"]:
			look_cards[k].add_theme_stylebox_override(state, sb)
	if look_blurb != null and is_instance_valid(look_blurb):
		look_blurb.text = "%s. %s" % [Looks.LIST[id]["name"], Looks.LIST[id]["blurb"]]
	Audio.play("ui", 0.5)


func _sign() -> void:
	if Game.has_recruit() or name_edit == null or not is_instance_valid(name_edit):
		return
	var n := name_edit.text.strip_edges()
	if signature_letter.search(n) == null:
		return
	Game.state["recruit"] = {"name": n, "look": signup_look}
	Game.save_game()
	# Straight out on to the street: the alarm comes at the Watch House door, out loud.
	bridge.start()
	bridge.act("alarm")
	Game.state["alarm_said"] = false
	Game.save_game()
	_set_signing_lock(false)
	go_outside.emit()


func show_bridge(result: Dictionary = {}) -> void:
	_clear()
	if not bridge.started():
		show_home()
		return
	var p: Dictionary = bridge.page()
	if result.is_empty():
		_heading(p["title"])
		_speech(p["speaker"], p["text"])
	else:
		_heading(result.get("title", p["title"]))
		_speech(result.get("speaker", ""), result["text"])
		if bridge.in_progress() and p["text"] != result["text"]:
			_gap()
			_info(p["text"])
	_gap()
	for a in p["actions"]:
		_button(a[1], _bridge_act.bind(a[0]))
	if not bridge.in_progress():
		_button("City cases", show_board)
	if not p["evidence"].is_empty():
		_gap()
		_label("Evidence so far", 24, INK_SOFT)
	for e in p["evidence"]:
		_note(e)


func _bridge_act(id: String) -> void:
	var r: Dictionary = bridge.act(id)
	if id == "alarm":
		# Out into the streets: the arrow shows the way to Brass Bridge.
		go_outside.emit()
		return
	var note := ""
	match id:
		"alarm", "carter", "notice", "observe":
			note = Footnotes.for_place(Game, "Brass Bridge")
		"chase":
			note = Footnotes.for_event(Game, "chase", true)
		"collar":
			note = ""
	if note != "":
		call_deferred("_footnote", note)
	if r.has("fight"):
		fight_requested.emit(r["fight"])
		return
	if r.get("stood_down", false):
		_clear()
		_heading(BridgeCase.TITLE)
		_say(r["text"])
		_button("City cases", show_board)
		return
	show_bridge(r)


func _footnote(text: String) -> void:
	Footnotes.show(self, text, Game)


func after_fight(kind: String, result: String) -> void:
	if result == "won":
		call_deferred("_footnote", Footnotes.for_event(Game, "arrest"))
	if kind in ["thief", "brawl"]:
		_incident_result(incidents.fight_over(result))
		return
	show_bridge(bridge.fight_over(kind, result))


# ---------------------------------------------------------------- walking the beat

func show_beat() -> void:
	if _promotion_due():
		return
	Audio.scene("patrol")
	_clear()
	var a = incidents.active()
	if a != null:
		_show_incident(Incidents.TYPES[a["type"]], a)
		return
	_heading("Walking your beat")
	_say("Between cases, a Watchman walks. Things happen to Watchmen who walk.")
	_info("Street incidents handled: %d." % int(incidents.data()["done"]))
	_gap()
	_button("Walk on", _walk)
	_button("Back to the Watch House", show_home)


func _walk() -> void:
	var r: Dictionary = incidents.walk()
	_clear()
	if not r["found"]:
		_heading("Walking your beat")
		_say(r["text"])
		_gap()
		_button("Walk on", _walk)
		_button("Back to the Watch House", show_home)
		return
	_show_incident(Incidents.TYPES[incidents.active()["type"]], incidents.active())


func _show_incident(t: Dictionary, a: Dictionary) -> void:
	_clear()
	_heading(t["title"])
	_label(t["alert"], 26, CLUE)
	_speech(t["speaker"], t["intro"])
	_gap()
	if a["stage"] == "fight":
		var kind := "thief" if a["type"] == "pickpocket" else "brawl"
		_button("Get stuck in (fight)", func(): fight_requested.emit(kind))
		return
	for o in t["options"]:
		_button(o[1], _incident_choose.bind(o[0]))


func _incident_choose(id: String) -> void:
	var r: Dictionary = incidents.choose(id)
	if r.has("fight"):
		fight_requested.emit(r["fight"])
		return
	_incident_result(r)


func _incident_result(r: Dictionary) -> void:
	_clear()
	_heading(r["title"])
	_say(r["text"])
	if r["pay"] != "":
		_label(r["pay"] + ".", 24, CLUE)
		Footnotes.show(self, Footnotes.for_event(Game, "merit"), Game)
		Audio.play("reward")
	_gap()
	_button("Walk on", _walk)
	_button("Back to the Watch House", show_home)


# ---------------------------------------------------------------- promotion and partners

func show_promotion() -> void:
	var lvl: int = int(Game.state.get("rank_seen", 0)) + 1
	Audio.play("case-closed")
	var r: Dictionary = Partners.RANKS[lvl]
	Game.state["rank_seen"] = lvl
	Game.save_game()
	_clear()
	_heading("Promoted: " + r["name"])
	var lines := {
		1: "“Lance-Constable. Don't let it go to your head, there isn't room in the helmet.” He hands you a breastplate that has clearly been someone else's first.",
		2: "“Constable, then. You've been noticed. That's usually bad news in this city, but today it isn't.” He slides an iron-bound truncheon across the desk.",
		3: "“Corporal. You'll be training the new ones soon. Show them what you've learned, and none of the bits you've learned not to do.”",
	}
	_speech("Commander Vimes", lines[lvl])
	_gap()
	_label("✦  " + r["gift"], 24, CLUE)
	_gap()
	if lvl >= 2:
		_button("Choose your partner", show_partners)
	_button("Carry on", show_home)


func show_partners() -> void:
	_clear()
	_heading("Choose your partner")
	_info("Your partner fights beside you and has their own way of doing things.")
	for id in Partners.LIST:
		var p: Dictionary = Partners.LIST[id]
		_gap()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		page.add_child(row)
		var frame := PanelContainer.new()
		var fs := StyleBoxFlat.new()
		fs.bg_color = Color("2b1d10")
		fs.border_color = Color("8a6b3f")
		fs.set_border_width_all(3)
		fs.set_content_margin_all(3)
		frame.add_theme_stylebox_override("panel", fs)
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(frame)
		var pic := TextureRect.new()
		pic.texture = load(p["portrait"])
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.custom_minimum_size = Vector2(110, 128)
		frame.add_child(pic)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		row.add_child(col)
		var tag := "   (your partner)" if id == Game.partner() else ""
		_label(p["full"] + tag, 28, INK, col, TEXT_W - 140)
		_label(p["pitch"], 22, INK_SOFT, col, TEXT_W - 140)
		_label("In a fight: " + p["ability"], 21, CLUE, col, TEXT_W - 140)
		var b := UI.link_button("Take " + p["name"], _pick_partner.bind(id), 22)
		b.custom_minimum_size = Vector2(TEXT_W - 140, 0)
		col.add_child(b)
	_gap()
	_button("Back", show_home)


func _pick_partner(id: String) -> void:
	Game.state["partner"] = id
	Game.save_game()
	_clear()
	var p: Dictionary = Partners.LIST[id]
	_heading("New partner: " + p["full"])
	_speech(p["full"], p["pitch"])
	_gap()
	_button("Walk your beat", show_beat)
	_button("Back to the Watch House", show_home)
