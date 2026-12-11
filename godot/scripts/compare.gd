extends Control
## Two documents side by side in the Watch Notebook, to compare by eye.
## Nothing is marked until you pick the detail that differs: no rings, no arrows, no glow, and a
## wrong pick shows nothing. Once found, the two are ringed in red ink and it is noted with the case.

const UI := preload("res://scripts/ui.gd")
const BOOK := Vector2(1536, 1024) * 0.95   # a little larger than the reading notebook, so the documents read at 720p
const TOP := 62.0
const INK := Color("3a2a16")
const DOC_H := 630.0
const HEAD_Y := 0.122     # where the page headings sit, as a share of the book's height

signal closed
signal noted(id: String)

var game
var id := ""
var item := {}
var marks: Array = []
var note_line: Label
var found := false


static func items() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/evidence.json"))
	return d["items"] if typeof(d) == TYPE_DICTIONARY else {}


static func after_scene(case_id: String, scene_id: String) -> String:
	## The comparison a scene sets up, if it has one ("" if not).
	var all := items()
	for k in all:
		if str(all[k]["case"]) == case_id and str(all[k]["after"]) == scene_id:
			return k
	return ""


static func for_case(case_id: String) -> Array:
	var out: Array = []
	var all := items()
	for k in all:
		if str(all[k]["case"]) == case_id:
			out.append(k)
	return out


static func is_found(g, which: String) -> bool:
	return g != null and (g.state.get("findings", {}) as Dictionary).has(which)


static func open(parent: Node, g, which: String) -> Control:
	var n: Control = load("res://scripts/compare.gd").new()
	n.game = g
	n.id = which
	parent.add_child(n)
	return n


func _ready() -> void:
	item = items()[id]
	found = is_found(game, id)
	if found:
		_count_it()      # found before, and the case taken up again: it still counts
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.02, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var whole := Control.new()
	whole.custom_minimum_size = BOOK + Vector2(0, TOP)
	centre.add_child(whole)
	var title := Label.new()
	title.text = str(item["title"])
	title.position = Vector2(0, 6)
	title.size = Vector2(BOOK.x, TOP - 10)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UI.BRASS)
	whole.add_child(title)
	var book := Control.new()
	book.position = Vector2(0, TOP)
	book.size = BOOK
	whole.add_child(book)
	var art := TextureRect.new()
	art.texture = load("res://assets/ui/watch-notebook-open.webp")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(art)
	load("res://scripts/notebook.gd").add_wear(book, game)     # the same book, as worn as your rank has made it
	var strap := TextureButton.new()
	strap.texture_normal = load("res://assets/ui/book/strap.webp")
	strap.texture_pressed = load("res://assets/ui/book/strap-down.webp")
	strap.ignore_texture_size = true
	strap.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	strap.position = Vector2(BOOK.x - 215, -6)
	strap.size = Vector2(190, 76)
	strap.tooltip_text = "Close"
	strap.focus_mode = Control.FOCUS_NONE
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

	# One document to a page, the same size and the same height on both, so the eye can go straight across.
	var native := Vector2(float(item["size"][0]), float(item["size"][1]))
	var scale_by := DOC_H / native.y
	var doc_size := native * scale_by
	for side in [["left", 0.085, 0.465], ["right", 0.535, 0.915]]:
		var page_x: float = float(side[1]) * BOOK.x
		var page_w: float = (float(side[2]) - float(side[1])) * BOOK.x
		var head := Label.new()
		head.text = str(item[side[0]]["head"])
		head.position = Vector2(page_x, HEAD_Y * BOOK.y)
		head.size = Vector2(page_w, 50)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.add_theme_font_size_override("font_size", 36)
		head.add_theme_color_override("font_color", INK)
		book.add_child(head)
		var doc := Control.new()
		doc.name = "doc-" + str(side[0])
		doc.position = Vector2(page_x + (page_w - doc_size.x) / 2.0, HEAD_Y * BOOK.y + 56)
		doc.size = doc_size
		book.add_child(doc)
		for layer in ["art", "marks"]:
			var t := TextureRect.new()
			t.texture = load(str(item[side[0]][layer]))
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_SCALE
			t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			doc.add_child(t)
			if layer == "marks":
				t.visible = found
				marks.append(t)
		# Every row and the seal can be picked, on both documents. They all behave the same until the right one.
		for tg in item["targets"]:
			var b := Button.new()
			b.name = "pick-" + str(tg["id"])
			b.flat = true
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var empty := StyleBoxEmpty.new()
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				b.add_theme_stylebox_override(st, empty)
			var box: Array = tg["box"]
			b.position = Vector2(float(box[0]) - 8.0, float(box[1]) - 8.0) * scale_by
			b.size = Vector2(float(box[2]) + 16.0, float(box[3]) + 16.0) * scale_by
			b.pressed.connect(pick.bind(str(tg["id"])))
			doc.add_child(b)
	note_line = Label.new()
	note_line.text = str(item["noted"])
	note_line.position = Vector2(0.535 * BOOK.x, HEAD_Y * BOOK.y + 56 + DOC_H + 8)
	note_line.size = Vector2(0.38 * BOOK.x, 34)
	note_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note_line.add_theme_font_size_override("font_size", 22)
	note_line.add_theme_color_override("font_color", Color("6b5434"))
	note_line.visible = found
	book.add_child(note_line)


func pick(target: String) -> void:
	## A wrong pick gives nothing away: no mark, no word. The right one is ringed and written down.
	if found:
		return
	var answers: Array = item["answer"] if item["answer"] is Array else [item["answer"]]
	if not answers.has(target):
		UI.click()
		return
	found = true
	for m in marks:
		m.visible = true
		m.modulate.a = 0.0
		create_tween().tween_property(m, "modulate:a", 1.0, 0.35)
	note_line.visible = true
	if game != null:
		if not game.state.has("findings"):
			game.state["findings"] = {}
		game.state["findings"][id] = {"case": str(item["case"])}
		_count_it()
		game.save_game()
	var a = get_tree().root.get_node_or_null("Audio")
	if a != null:
		a.play("clue", 0.7)
	noted.emit(id)


func _count_it() -> void:
	## With the case in hand, what you found counts when you report it.
	if game == null or not item.has("gives"):
		return
	var a = game.active()
	if a != null and str(a.get("id", "")) == str(item["case"]) and not (a["clues"] as Array).has(item["gives"]):
		(a["clues"] as Array).append(item["gives"])


func close() -> void:
	closed.emit()
	queue_free()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("leave") or event.is_action_pressed("notebook"):
		close()
		get_viewport().set_input_as_handled()
