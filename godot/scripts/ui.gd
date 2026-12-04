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


static func atlas(path: String, x: int, y: int, w: int, h: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = load(path)
	t.region = Rect2(x, y, w, h)
	return t


static func _stretch(tex: Texture2D, mx: int, my: int, pad_x: int, pad_top: int, pad_bottom: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = mx
	s.texture_margin_right = mx
	s.texture_margin_top = my
	s.texture_margin_bottom = my
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_top
	s.content_margin_bottom = pad_bottom
	return s


static func plate_style(state := 0) -> StyleBoxTexture:
	## The painted sign-plate buttons: 0 normal, 1 hover, 2 pressed.
	return _stretch(atlas("res://assets/ui/button-plates.webp", 0, state * 110, 340, 110), 40, 30, 34, 14, 16)


static func keycap() -> AtlasTexture:
	return atlas("res://assets/ui/button-plates.webp", 0, 337, 96, 96)


static func bubble_style() -> StyleBoxTexture:
	return _stretch(atlas("res://assets/ui/hud-sheet.webp", 0, 0, 300, 200), 40, 40, 24, 20, 22)


static func board_style() -> StyleBoxTexture:
	## The painted street-name board the case line sits on.
	return _stretch(atlas("res://assets/ui/hud-sheet.webp", 0, 220, 340, 80), 30, 30, 22, 10, 12)


static func frame_style() -> StyleBoxTexture:
	var s := _stretch(atlas("res://assets/ui/hud-sheet.webp", 400, 0, 256, 256), 52, 52, 0, 0, 0)
	s.draw_center = false
	return s


static func stamp_style(colour: Color) -> StyleBoxTexture:
	var s := _stretch(atlas("res://assets/ui/hud-sheet.webp", 0, 320, 512, 192), 60, 60, 54, 30, 34)
	s.draw_center = false
	s.modulate_color = colour
	return s


static func pointer(red := false) -> AtlasTexture:
	return atlas("res://assets/ui/hud-sheet.webp", 780 if red else 700, 0, 64, 80)


static func ground_ring() -> AtlasTexture:
	return atlas("res://assets/ui/hud-sheet.webp", 700, 100, 128, 64)


static var _shadow_tex: GradientTexture2D


static func shadow(rx: float, ry: float, strength := 0.42) -> Sprite2D:
	## A soft contact shadow under somebody's feet: dark in the middle, fading out, no hard edge.
	if _shadow_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 1))
		g.set_color(1, Color(0, 0, 0, 0))
		g.add_point(0.55, Color(0, 0, 0, 0.55))
		_shadow_tex = GradientTexture2D.new()
		_shadow_tex.gradient = g
		_shadow_tex.fill = GradientTexture2D.FILL_RADIAL
		_shadow_tex.fill_from = Vector2(0.5, 0.5)
		_shadow_tex.fill_to = Vector2(1.0, 0.5)
		_shadow_tex.width = 96
		_shadow_tex.height = 96
	var sp := Sprite2D.new()
	sp.texture = _shadow_tex
	sp.scale = Vector2(rx * 2.6 / 96.0, ry * 2.6 / 96.0)
	sp.modulate = Color(1, 1, 1, strength)
	return sp


static func leather_button(text: String, action: Callable, size := 28) -> Button:
	## Every button in the game: a painted sign plate with ink lettering.
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_stylebox_override("normal", plate_style(0))
	b.add_theme_stylebox_override("hover", plate_style(1))
	b.add_theme_stylebox_override("focus", plate_style(1))
	b.add_theme_stylebox_override("pressed", plate_style(2))
	b.add_theme_stylebox_override("disabled", plate_style(2))
	for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(key, INK)
	b.add_theme_color_override("font_disabled_color", INK_SOFT)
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
	# The people a case ends with have their own faces, once painted.
	for key in ENDING_PORTRAITS:
		if s.contains(key) and ResourceLoader.exists("res://assets/portraits/" + ENDING_PORTRAITS[key] + ".webp"):
			return load("res://assets/portraits/" + ENDING_PORTRAITS[key] + ".webp")
	for key in PORTRAITS:
		if s.contains(key):
			return load("res://assets/portraits/" + PORTRAITS[key] + ".webp")
	return null


const ENDING_PORTRAITS := {"red cap": "lad-red-cap", "phantom watchman": "phantom-watchman", "tight coat": "tight-coat-man",
	"man with the barrow": "barrow-man", "took the fish": "fish-debtor", "work order": "drawings-man"}
const MAP_SHEET := "res://assets/ui/map-sheet.webp"


static func has_map_art() -> bool:
	return ResourceLoader.exists(MAP_SHEET)


static func map_piece(name: String) -> AtlasTexture:
	## Pieces of the painted map and fight furniture sheet.
	var r: Array = {"compass": [400, 0, 160, 160], "you": [576, 0, 64, 64], "door": [648, 0, 64, 64], "case": [720, 0, 64, 64],
		"trouble": [792, 0, 64, 64], "green": [0, 320, 64, 24], "amber": [72, 320, 64, 24]}[name]
	return atlas(MAP_SHEET, r[0], r[1], r[2], r[3])


static func map_paper_style() -> StyleBoxTexture:
	return _stretch(atlas(MAP_SHEET, 0, 0, 384, 256), 48, 48, 24, 24, 24)


static func bar_frame_style() -> StyleBoxTexture:
	return _stretch(atlas(MAP_SHEET, 0, 272, 320, 40), 20, 12, 0, 0, 0)


static func bar_fill_style(amber := false) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = map_piece("amber" if amber else "green")
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return st


static func turn_banner_style() -> StyleBoxTexture:
	return _stretch(atlas(MAP_SHEET, 0, 360, 420, 72), 60, 20, 64, 14, 18)
