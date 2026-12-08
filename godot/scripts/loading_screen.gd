extends CanvasLayer
## Opaque, modal first-street loading screen. All artwork uses one 16:9 canvas.

const UI := preload("res://scripts/ui.gd")
const BACKDROP := preload("res://assets/ui/loading/loading-screen.webp")
const HOURGLASS_SHEET := preload("res://assets/ui/loading/loading-hourglass.png")
const DESIGN := Vector2(3840, 2160)
const CELL := Vector2(168, 208)
const QUOTE_INTERVAL := 4.0
const MIN_MS := 1000
const CYCLE_SECONDS := 16.0
const LINE_FILE := "res://data/loading-lines.json"

var started_ms: int
var _visible_since_ms: int
var progress := -1.0
var frame_index := -1
var quote_index := -1
var lines: Array[String] = []
var quote: Label
var _canvas: Control
var _hourglass: AtlasTexture


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var matte := ColorRect.new()
	matte.color = Color.BLACK
	matte.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(matte)
	matte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas = Control.new()
	_canvas.size = DESIGN
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	matte.add_child(_canvas)
	_add_picture(BACKDROP, Vector2.ZERO, DESIGN)
	_hourglass = AtlasTexture.new()
	_hourglass.atlas = HOURGLASS_SHEET
	_hourglass.filter_clip = true
	_add_picture(_hourglass, Vector2(1836, 1756), CELL)

	quote = Label.new()
	quote.position = Vector2(170, 1958)
	quote.size = Vector2(3500, 140)
	quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quote.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quote.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quote.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	quote.add_theme_font_override("font", UI.serif())
	quote.add_theme_font_size_override("font_size", 76)
	quote.add_theme_color_override("font_color", Color("f6e8cc"))
	_canvas.add_child(quote)

	var parsed = JSON.parse_string(FileAccess.get_file_as_string(LINE_FILE))
	if parsed is Array:
		for line in parsed:
			if line is String and not line.is_empty() and not lines.has(line):
				lines.append(line)
	lines.shuffle()
	matte.resized.connect(_layout)
	_layout()
	started_ms = Time.get_ticks_msec()
	_visible_since_ms = started_ms
	_refresh(0.0)


func _add_picture(texture: Texture2D, at: Vector2, dimensions: Vector2) -> void:
	var picture := TextureRect.new()
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.texture = texture
	picture.position = at
	picture.size = dimensions
	_canvas.add_child(picture)


func _layout() -> void:
	var viewport := get_viewport().get_visible_rect().size
	var factor := minf(viewport.x / DESIGN.x, viewport.y / DESIGN.y)
	_canvas.scale = Vector2.ONE * factor
	_canvas.position = (viewport - DESIGN * factor) * 0.5


func _process(_delta: float) -> void:
	_refresh((Time.get_ticks_msec() - started_ms) / 1000.0)


func _input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()


func set_progress(value: float) -> void:
	## Negative means unknown; use the cycling sand rather than invented progress.
	progress = -1.0 if value < 0.0 else clampf(value, 0.0, 1.0)
	_refresh((Time.get_ticks_msec() - started_ms) / 1000.0)


func mark_displayed() -> void:
	# First street build may start before the new layer has ever drawn.
	_visible_since_ms = Time.get_ticks_msec() if Time.get_ticks_msec() - started_ms < MIN_MS else started_ms


func remaining_ms() -> int:
	return maxi(0, MIN_MS - (Time.get_ticks_msec() - _visible_since_ms))


func _refresh(elapsed: float) -> void:
	var next_frame := mini(31, int(fposmod(elapsed, CYCLE_SECONDS) * 32.0 / CYCLE_SECONDS))
	if progress >= 0.0:
		next_frame = roundi(progress * 31.0)
	if next_frame != frame_index:
		frame_index = next_frame
		@warning_ignore("integer_division")
		var row := frame_index / 8
		_hourglass.region = Rect2(Vector2(frame_index % 8, row) * CELL, CELL)
	if not lines.is_empty():
		var next_quote := mini(int(elapsed / QUOTE_INTERVAL), lines.size() - 1)
		if next_quote != quote_index:
			quote_index = next_quote
			quote.text = lines[quote_index]
