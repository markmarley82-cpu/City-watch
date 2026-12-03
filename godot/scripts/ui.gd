extends RefCounted
## The game's shared look, built from the browser game's own UI art:
## serif type, ink on parchment, link-style choices and leather plates.

const INK := Color("3a2a16")
const INK_SOFT := Color("6b5434")
const CLUE := Color("7a3b12")
const RULE := Color("b39a6c")
const BRASS := Color("f3e6c4")

const PORTRAITS := {
	"lost little lad": "lost-child", "colon": "colon", "carrot": "carrot", "nobby": "nobby", "nobbs": "nobby", "vimes": "vimes",
	"dibbler": "dibbler", "palm": "mrs-palm", "stallholder": "stallholder", "porter": "porter",
	"baker": "baker", "net-mender": "net-mender", "netmender": "net-mender", "dock clerk": "dock-clerk",
	"the dispatch clerk": "opening-clerk", "the carter": "opening-carter", "flat cap": "opening-lookout",
	"clerk": "dock-clerk", "carter": "carter",
	"commander vimes": "vimes", "angua": "angua", "detritus": "detritus", "littlebottom": "cheery", "cheery": "cheery",
	"desk officer": "desk-officer", "desk sergeant": "desk-officer", "bell-ringer": "bell-ringer",
	"apprentice": "apprentice", "regular": "regular", "resident": "resident", "neighbour": "neighbour",
	"dealer": "dealer", "driver": "driver", "river worker": "river-worker", "doorman": "doorman",
	"boat hand": "boat-hand", "pigment": "pigment-seller", "collector": "collector",
}

static var _serif: Font
static var _theme: Theme


static func serif() -> Font:
	## Crimson Text (SIL Open Font Licence, assets/fonts/OFL.txt), bundled so the
	## game looks the same on every PC and in the browser.
	if _serif == null:
		_serif = load("res://assets/fonts/CrimsonText-Regular.ttf")
	return _serif


static func serif_bold() -> Font:
	return load("res://assets/fonts/CrimsonText-Bold.ttf")


static func serif_italic() -> Font:
	return load("res://assets/fonts/CrimsonText-Italic.ttf")


static func theme() -> Theme:
	if _theme == null:
		_theme = Theme.new()
		_theme.default_font = serif()
		_theme.default_font_size = 24
	return _theme


static func cover(path: String) -> TextureRect:
	## A full-screen picture that fills the screen without stretching.
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func parchment_style() -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/parchment.webp")
	s.texture_margin_left = 60
	s.texture_margin_right = 60
	s.texture_margin_top = 60
	s.texture_margin_bottom = 70
	s.content_margin_left = 72
	s.content_margin_right = 72
	s.content_margin_top = 56
	s.content_margin_bottom = 64
	return s


static func leather_style() -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/leather-plate.webp")
	s.texture_margin_left = 40
	s.texture_margin_right = 40
	s.texture_margin_top = 30
	s.texture_margin_bottom = 30
	s.content_margin_left = 36
	s.content_margin_right = 36
	s.content_margin_top = 14
	s.content_margin_bottom = 16
	return s


static func click() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var a = tree.root.get_node_or_null("Audio") if tree != null else null
	if a != null:
		a.play("ui", 0.6)


static func link_button(text: String, action: Callable, size := 26) -> Button:
	## A choice written on the page, like the browser game's "›" lines.
	var b := Button.new()
	b.text = "›  " + text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", size)
	var normal := StyleBoxFlat.new()
	normal.draw_center = false
	normal.border_color = RULE
	normal.border_width_bottom = 1
	normal.content_margin_left = 8
	normal.content_margin_right = 8
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	var hover := normal.duplicate()
	hover.draw_center = true
	hover.bg_color = Color(0.55, 0.38, 0.18, 0.16)
	var focus := hover.duplicate()
	focus.draw_center = false
	focus.border_color = Color("8a5a22")
	focus.border_width_left = 3
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", focus)
	for key in ["font_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(key, INK)
	b.add_theme_color_override("font_hover_color", Color("1d1208"))
	b.pressed.connect(click)
	b.pressed.connect(action)
	return b


static func leather_button(text: String, action: Callable, size := 28) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	var normal := leather_style()
	var hover := leather_style()
	hover.modulate_color = Color(1.25, 1.18, 1.05)
	var pressed := leather_style()
	pressed.modulate_color = Color(0.85, 0.8, 0.75)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("focus", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(key, BRASS)
	b.pressed.connect(click)
	b.pressed.connect(action)
	return b


static func icon_button(icon_path: String, text: String, action: Callable) -> Control:
	## A leather/brass icon with its name underneath (Duty, Notebook, Cases).
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var t := TextureButton.new()
	t.texture_normal = load(icon_path)
	t.ignore_texture_size = true
	t.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(96, 84)
	t.pressed.connect(action)
	t.mouse_entered.connect(func(): t.modulate = Color(1.2, 1.15, 1.0))
	t.mouse_exited.connect(func(): t.modulate = Color.WHITE)
	box.add_child(t)
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", BRASS)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(l)
	return box


static func portrait_for(speaker: String) -> Texture2D:
	var s := speaker.to_lower()
	for key in PORTRAITS:
		if s.contains(key):
			return load("res://assets/portraits/" + PORTRAITS[key] + ".webp")
	return null



static func organiser_texture(mood: String) -> AtlasTexture:
	var index: int = {"closed": 0, "alert": 1, "tired": 2, "exhausted": 3}.get(mood, 0)
	var atlas := AtlasTexture.new()
	atlas.atlas = load("res://assets/ui/watch-disorganiser-pocket.webp")
	atlas.region = Rect2(index * 128, 0, 128, 128)
	return atlas
