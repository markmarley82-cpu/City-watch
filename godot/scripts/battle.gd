extends Control
## Side-on, turn-based fight screen (in the spirit of FF7 and Pokémon).
## Your recruit and your partner on the left, the opponent on the right. Menu: Attack,
## Skill, Item, Talk / Arrest, Run. Mouse, or keys 1–5 / arrows / Enter / Esc.
## Rules live in battle_logic.gd; this file only shows them.

signal finished(result: String)

const Logic := preload("res://scripts/battle_logic.gd")
const UI := preload("res://scripts/ui.gd")
const Footnotes := preload("res://scripts/footnotes.gd")
const Looks := preload("res://scripts/looks.gd")

const ROWS := ["idle", "walk", "attack", "guard", "hit", "shove", "restrain", "surrender", "down"]
const FPS := {"idle": 5.0, "walk": 10.0, "attack": 12.0, "guard": 11.0, "hit": 13.0, "shove": 11.0, "restrain": 10.0, "surrender": 9.0, "down": 8.0}
const RECRUIT_FOLDERS := {"idle": "idle", "walk": "walk", "attack": "truncheon", "guard": "guard", "hit": "hit", "down": "down", "restrain": "restrain"}

var spent_any := false   # kit used in a real fight, to be saved when it ends (#402)
var practice := false   # Extras > Practice fight: items work, but nothing leaves the real save

var logic                       # set before adding to the tree; defaults to the lookout
var story := false              # part of a case: "Carry on" instead of "Fight again"
var view := Vector2(1920, 1080)
var stage: Node2D
var holders := {}
var sprites := {}
var heights := {}
var home := {}
var hp_bars := {}
var sta_bar: ProgressBar
var banner: Label
var message: Label
var hint_label: Label
var menu: VBoxContainer
var menu_panel: PanelContainer
var death: TextureRect
var death_seen := false
var busy := false
var submenu := ""


func _ready() -> void:
	finished.connect(func(_r):
		var g = get_tree().root.get_node_or_null("Game") if is_inside_tree() else null
		if spent_any and g != null:
			g.save_game())
	theme = UI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view = get_viewport_rect().size
	if logic == null:
		logic = Logic.bridge_lookout()

	var bg := UI.cover(logic.scene.get("backdrop", "res://assets/battle/bridge.webp"))
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.04, 0.03, 0.25)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	death = TextureRect.new()
	death.texture = load("res://assets/battle/death.png")
	death.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	death.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	death.size = Vector2(view.y * 0.24, view.y * 0.34)
	death.position = Vector2(view.x - death.size.x - view.x * 0.02, view.y * 0.30)
	death.modulate = Color(1, 1, 1, 0)
	death.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(death)

	stage = Node2D.new()
	stage.y_sort_enabled = true
	add_child(stage)
	var human := view.y * 0.28
	var pi: Dictionary = logic.partner_info
	_add_fighter("partner", _atlas_frames(pi["sheet"], pi["cell"], pi["foot"]), pi["visible"], human * pi["scale"], Vector2(view.x * 0.17, view.y * 0.64), true)
	var look: Dictionary = Looks.current(Game)
	_add_fighter("you", _recruit_frames(), look["visible"], human * look["size"], Vector2(view.x * 0.32, view.y * 0.70), true)
	for f in logic.scene["foes"]:
		var cell: Vector2i = f.get("cell", Vector2i(128, 160))
		var foot: Vector2 = f.get("foot", Vector2(64, 152))
		var path: String = f["sheet"]
		var tall: float = f.get("visible", 102.0)
		var swap = load("res://scripts/cast.gd").for_path(path, "combat")
		if swap != null:
			path = swap["path"]
			cell = swap["cell"]
			foot = swap["foot"]
			tall = swap["visible"]
		_add_fighter(f["id"], _atlas_frames(path, cell, foot), tall, human * f.get("scale", 1.0), Vector2(view.x * f["x"], view.y * f["y"]), false)

	_build_hud()
	message.text = logic.scene["intro"]
	_refresh()
	_start_player_turn()
	Footnotes.show(self, Footnotes.for_event(Game, "fight_start", true), Game, true)


# ---------------------------------------------------------------- fighters

func _recruit_frames() -> SpriteFrames:
	var look: Dictionary = Looks.current(Game)
	return _atlas_frames(Looks.fight_path(look, Looks.has_breastplate(Game)), Looks.CELL, Looks.foot(look))


func _atlas_frames(path: String, cell: Vector2i, foot: Vector2) -> SpriteFrames:
	var frames := SpriteFrames.new()
	var tex: Texture2D = load(path)
	for row in ROWS.size():
		_add_anim(frames, ROWS[row], tex, row, cell)
	frames.set_meta("foot", foot)
	return frames


func _add_anim(frames: SpriteFrames, anim: String, tex: Texture2D, row: int, cell: Vector2i) -> void:
	if not frames.has_animation(anim):
		frames.add_animation(anim)
	frames.set_animation_speed(anim, FPS.get(anim, 10.0))
	frames.set_animation_loop(anim, anim == "idle" or anim == "walk")
	for c in 6:
		var a := AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(c * cell.x, row * cell.y, cell.x, cell.y)
		frames.add_frame(anim, a)


func _add_fighter(id: String, frames: SpriteFrames, visible_height: float, height: float, at: Vector2, faces_right: bool) -> void:
	var holder := Node2D.new()
	holder.position = at
	var shadow: Sprite2D = UI.shadow(height * 0.22, height * 0.06, 0.6)
	holder.add_child(shadow)
	var s := AnimatedSprite2D.new()
	s.sprite_frames = frames
	s.centered = false
	s.offset = -(frames.get_meta("foot") as Vector2)
	var k := height / visible_height
	s.scale = Vector2(k, k)
	s.flip_h = faces_right   # the sheets are painted facing left
	s.play("idle")
	s.animation_finished.connect(func():
		if s.animation in ["attack", "hit", "shove"]:
			s.play("idle"))
	holder.add_child(s)
	stage.add_child(holder)
	holders[id] = holder
	sprites[id] = s
	heights[id] = height
	home[id] = at


func _play_anim(id: String, anim: String) -> void:
	var s: AnimatedSprite2D = sprites[id]
	if s.sprite_frames.has_animation(anim):
		s.play(anim)
	elif anim == "surrender" and s.sprite_frames.has_animation("down"):
		s.play("down")


# ---------------------------------------------------------------- HUD

func _panel(style: StyleBox) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style)
	return p


func _dark_style() -> StyleBox:
	## The painted board the fight's names and bars sit on.
	var st: StyleBoxTexture = UI.board_style()
	st.content_margin_left = 20
	st.content_margin_right = 20
	st.content_margin_top = 14
	st.content_margin_bottom = 16
	return st


func _bar(colour: Color, width: float) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(width, 18)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.55)
	back.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = colour
	fill.set_corner_radius_all(4)
	b.add_theme_stylebox_override("background", back)
	b.add_theme_stylebox_override("fill", fill)
	if UI.has_map_art():
		# Painted enamel in a brass frame, once that sheet has been delivered.
		b.custom_minimum_size = Vector2(width, 24)
		b.add_theme_stylebox_override("background", UI.bar_frame_style())
		b.add_theme_stylebox_override("fill", UI.bar_fill_style(colour.r > colour.g))
	return b


func _status_box(id: String, with_stamina: bool) -> PanelContainer:
	var a: Dictionary = logic.get_actor(id)
	var p := _panel(_dark_style())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	p.add_child(box)
	var who := Label.new()
	who.text = ("You (" + Game.rank_name() + ")") if id == "you" else a["name"]
	who.add_theme_font_size_override("font_size", 24)
	who.add_theme_color_override("font_color", UI.BRASS)
	box.add_child(who)
	var row := HBoxContainer.new()
	box.add_child(row)
	var tag := Label.new()
	tag.text = "Health"
	tag.custom_minimum_size = Vector2(90, 0)
	tag.add_theme_font_size_override("font_size", 18)
	tag.add_theme_color_override("font_color", Color("c9b58a"))
	row.add_child(tag)
	var hp := _bar(Color("5fa043"), 240)
	hp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(hp)
	var num := Label.new()
	num.custom_minimum_size = Vector2(80, 0)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	num.add_theme_font_size_override("font_size", 18)
	num.add_theme_color_override("font_color", UI.BRASS)
	row.add_child(num)
	hp_bars[id] = {"bar": hp, "label": num}
	if with_stamina:
		var row2 := HBoxContainer.new()
		box.add_child(row2)
		var tag2: Label = tag.duplicate()
		tag2.text = "Stamina"
		row2.add_child(tag2)
		sta_bar = _bar(Color("d1a23c"), 240)
		sta_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row2.add_child(sta_bar)
		var num2: Label = num.duplicate()
		row2.add_child(num2)
		sta_bar.set_meta("label", num2)
	return p


func _build_hud() -> void:
	# Whose turn it is, top centre.
	var top := _panel(UI.turn_banner_style() if UI.has_map_art() else UI.leather_style())
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top.offset_top = 24
	add_child(top)
	banner = Label.new()
	banner.add_theme_font_size_override("font_size", 32)
	banner.add_theme_color_override("font_color", UI.BRASS)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.custom_minimum_size = Vector2(420, 0)
	top.add_child(banner)

	# The opponents' health, over on their side.
	var theirs := VBoxContainer.new()
	theirs.add_theme_constant_override("separation", 10)
	theirs.position = Vector2(view.x * 0.60, view.y * 0.12)
	add_child(theirs)
	for f in logic.scene["foes"]:
		theirs.add_child(_status_box(f["id"], false))

	# Your side's health, above the menu on the left.
	var ours := VBoxContainer.new()
	ours.add_theme_constant_override("separation", 10)
	ours.position = Vector2(view.x * 0.03, view.y * 0.10)
	add_child(ours)
	ours.add_child(_status_box("you", true))
	ours.add_child(_status_box("partner", false))

	# Bottom: what's happening on the left, the commands on the right.
	var bottom := HBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 30
	bottom.offset_right = -30
	bottom.offset_bottom = -24
	bottom.offset_top = -250
	bottom.add_theme_constant_override("separation", 20)
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN   # a long move list grows upwards, not off the screen
	add_child(bottom)

	var msg_panel := _panel(UI.parchment_style())
	msg_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	msg_panel.custom_minimum_size = Vector2(0, 226)
	var parch: StyleBoxTexture = msg_panel.get_theme_stylebox("panel")
	parch.content_margin_top = 30
	parch.content_margin_bottom = 30
	parch.content_margin_left = 48
	parch.content_margin_right = 48
	bottom.add_child(msg_panel)
	var msg_box := VBoxContainer.new()
	msg_box.add_theme_constant_override("separation", 10)
	msg_panel.add_child(msg_box)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	message.add_theme_font_size_override("font_size", 28)
	message.add_theme_color_override("font_color", UI.INK)
	msg_box.add_child(message)
	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_label.add_theme_font_size_override("font_size", 22)
	hint_label.add_theme_color_override("font_color", UI.CLUE)
	msg_box.add_child(hint_label)

	menu_panel = _panel(_dark_style())
	menu_panel.custom_minimum_size = Vector2(420, 0)
	menu_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	bottom.add_child(menu_panel)
	menu = VBoxContainer.new()
	menu.add_theme_constant_override("separation", 4)
	menu_panel.add_child(menu)


func _cmd_button(text: String, action: Callable, help := "", enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not enabled
	b.add_theme_font_size_override("font_size", 26)
	for state in [["normal", Color(0, 0, 0, 0)], ["hover", Color(0.55, 0.4, 0.2, 0.45)], ["focus", Color(0.55, 0.4, 0.2, 0.45)], ["pressed", Color(0.35, 0.25, 0.12, 0.6)], ["disabled", Color(0, 0, 0, 0)]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = state[1]
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 14
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		b.add_theme_stylebox_override(state[0], sb)
	b.add_theme_color_override("font_color", UI.BRASS)
	b.add_theme_color_override("font_hover_color", Color("fff3cf"))
	b.add_theme_color_override("font_focus_color", Color("fff3cf"))
	b.add_theme_color_override("font_disabled_color", Color(0.6, 0.55, 0.45, 0.5))
	b.pressed.connect(action)
	if help != "":
		b.mouse_entered.connect(func(): hint_label.text = help)
		b.focus_entered.connect(func(): hint_label.text = help)
	menu.add_child(b)
	return b


func _clear_menu() -> void:
	for c in menu.get_children():
		c.queue_free()


func _show_commands() -> void:
	submenu = ""
	_clear_menu()
	var talk := "Talk / Arrest"
	for t in logic.foes():
		if logic.arrest_ready(t):
			talk = "Arrest"
	var first := _cmd_button("1   Attack", _on_attack, "Swing your truncheon. 3–5 damage.")
	_cmd_button("2   Skill  ›", _open_skills, "Special moves that cost stamina.")
	_cmd_button("3   Item  ›", _open_items, "Dibbler's sausages and bandages.")
	_cmd_button("4   " + talk, _on_talk, "Talk them into giving up, or cuff them once they're beaten.")
	_cmd_button("5   Run", _on_run, "Back off and let them go.")
	if Logic.SPECIALS.has(logic.partner_id):
		var sp: Dictionary = Logic.SPECIALS[logic.partner_id]
		var used: String = "" if logic.can_use_special() else "   (used)"
		# Say what it does on the button itself: Mark never hovered to find out (play test, 10 December).
		var short := ("  ·  " + str(sp["short"])) if sp.has("short") and used == "" else ""
		_cmd_button("6   %s: %s%s%s" % [logic.partner_info["name"], sp["name"], short, used], _on_special, str(sp["text"]) + " Once a fight.", logic.can_use_special())
	first.call_deferred("grab_focus")
	# Keep the teaching hint showing until the player moves off the first command.
	hint_label.set_deferred("text", logic.hint())


func _open_skills() -> void:
	submenu = "skill"
	_clear_menu()
	var first: Button = null
	for id in logic.skills():
		var s: Dictionary = Logic.SKILLS[id]
		var cost := "" if s["stamina"] == 0 else "   (%d stamina)" % s["stamina"]
		var b := _cmd_button(s["name"] + cost, _on_skill.bind(id), s["text"], logic.can_use_skill(id))
		if first == null and not b.disabled:
			first = b
	var back := _cmd_button("‹  Back", _show_commands, "Back to the main commands. (Esc)")
	(first if first != null else back).call_deferred("grab_focus")


func _open_items(page := 0) -> void:
	submenu = "item"
	_clear_menu()
	var first: Button = null
	for id in Logic.ITEMS:
		var it: Dictionary = Logic.ITEMS[id]
		var why: String = logic.can_use_item(id)
		var b := _cmd_button("%s  ×%d" % [it["name"], int(logic.items.get(id, 0))], _on_item.bind(id), it["text"] if why == "" else why, why == "")
		if first == null and not b.disabled:
			first = b
	# What you bought in the shops and brought with you.
	# Keep usable supplies first, but let the player inspect everything they brought.
	const PAGE_SIZE := 4
	var carried: Array = logic.wares.keys().filter(func(k): return int(logic.wares[k]["count"]) > 0)
	carried.sort_custom(func(x, y):
		var x_usable: bool = logic.can_use_item(x) == ""
		var y_usable: bool = logic.can_use_item(y) == ""
		if x_usable != y_usable:
			return x_usable
		return int(logic.wares[x]["heal"]) > int(logic.wares[y]["heal"]))
	var pages := maxi(1, ceili(float(carried.size()) / PAGE_SIZE))
	var start: int = clampi(page, 0, pages - 1) * PAGE_SIZE
	for id in carried.slice(start, start + PAGE_SIZE):
		var w: Dictionary = logic.wares[id]
		var why2: String = logic.can_use_item(id)
		var wb := _cmd_button("%s  ×%d" % [w["name"], int(w["count"])], _on_item.bind(id), str(w["text"]) if why2 == "" else why2, why2 == "")
		if first == null and not wb.disabled:
			first = wb
	var more: Button = null
	if pages > 1:
		var next := (page + 1) % pages
		more = _cmd_button("More supplies  (%d/%d) ›" % [page + 1, pages], _open_items.bind(next), "See the next page of supplies.")
	var back := _cmd_button("‹  Back", _show_commands, "Back to the main commands. (Esc)")
	var focus := more if page > 0 and more != null else first
	(focus if focus != null else (more if more != null else back)).call_deferred("grab_focus")


func _unhandled_input(event: InputEvent) -> void:
	if busy or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_ESCAPE and submenu != "":
		_show_commands()
		get_viewport().set_input_as_handled()
		return
	if submenu != "":
		return
	match event.physical_keycode:
		KEY_1: _on_attack()
		KEY_2: _open_skills()
		KEY_3: _open_items()
		KEY_4: _on_talk()
		KEY_5: _on_run()
		KEY_6:
			if not logic.can_use_special():
				return
			_on_special()
		_: return
	get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- turns

func _pick_target(what: String, run: Callable) -> void:
	## With one opponent, go straight ahead; with more, ask who.
	var list: Array = logic.foes()
	if list.size() <= 1:
		run.call("")
		return
	submenu = "target"
	_clear_menu()
	var first: Button = null
	for t in list:
		var tag := "   (beaten: arrest him!)" if logic.arrest_ready(t) else "   %d/%d" % [t["hp"], t["max_hp"]]
		var b := _cmd_button(t["name"] + tag, run.bind(t["id"]), what + " " + t["name"] + ".")
		if first == null:
			first = b
	_cmd_button("‹  Back", _show_commands, "Back to the main commands. (Esc)")
	first.call_deferred("grab_focus")


func _on_attack() -> void:
	_pick_target("Swing at", func(id: String): _act(logic.player_attack(id)))


func _on_skill(id: String) -> void:
	if id == "guard" or id == "whistle":
		_act(logic.player_skill(id))
	else:
		_pick_target(Logic.SKILLS[id]["name"] + " on", func(t: String): _act(logic.player_skill(id, t)))


func _on_item(id: String) -> void:
	var bought: bool = logic.wares.has(id)
	_act(logic.player_item(id))
	if bought and not practice:
		# It is gone from your pockets for good. (Not in a practice fight: that only tries your kit, #399.)
		var g = get_tree().root.get_node_or_null("Game")
		if g != null:
			# Spent now, but written to the save only when the fight is over (#402): quit half way and the
			# fight starts again with your pie still in your pocket. A fight that ends saves as before.
			load("res://scripts/wares.gd").use_up(g, id)
			spent_any = true


func _on_talk() -> void:
	_pick_target("Talk to, or arrest,", func(id: String): _act(logic.player_talk(id)))


func _on_special() -> void:
	if Logic.SPECIALS[logic.partner_id]["target"]:
		_pick_target(str(Logic.SPECIALS[logic.partner_id]["name"]) + " on", func(id: String): _act(logic.partner_special(id)))
		hint_label.set_deferred("text", str(Logic.SPECIALS[logic.partner_id]["text"]))
	else:
		_act(logic.partner_special())


func _on_run() -> void:
	_act(logic.player_run())


func _start_player_turn() -> void:
	busy = false
	banner.text = "Your turn"
	if logic.get_actor("you")["status"] == "ok":
		_play_anim("you", "idle")
	hint_label.text = logic.hint()
	menu_panel.modulate = Color.WHITE
	_show_commands()


func _act(events: Array) -> void:
	if busy:
		return
	busy = true
	_clear_menu()
	menu_panel.modulate = Color(1, 1, 1, 0.4)
	hint_label.text = ""
	await _play(events)
	while logic.result == "" and not logic.is_players_turn():
		var who: Dictionary = logic.current()
		banner.text = "%s's turn" % who["name"]
		await get_tree().create_timer(0.45).timeout
		await _play(logic.ai_turn())
	if logic.result != "":
		await get_tree().create_timer(0.6).timeout
		_show_result()
	else:
		_start_player_turn()


func _sound(e: Dictionary) -> void:
	match e["type"]:
		"hit":
			var by: String = e.get("by", "")
			if e.get("down", false):
				Audio.play("fall")
			if by == "you":
				Audio.play("club")
			elif by == "partner" and logic.partner_id == "detritus":
				Audio.play("heavy")
			else:
				Audio.play("punch")
		"miss":
			Audio.play("swish")
		"guard":
			Audio.play("guard")
		"heal", "item":
			Audio.play("bandage")
		"stun", "floor":
			Audio.play("shove")
		"counter":
			Audio.play("guard")
		"whistle":
			Audio.play("whistle")
		"arrest":
			Audio.play("arrest")
		"lost":
			Audio.play("fall")
		"escape", "run":
			Audio.play("whistle", 0.6)


func _play(events: Array) -> void:
	for e in events:
		message.text = e["text"]
		_sound(e)
		var by: String = e.get("by", "")
		var target: String = e.get("target", "")
		match e["type"]:
			"hit", "miss":
				await _lunge(by, target)
				if e["type"] == "hit":
					var amount := int(e["amount"])
					var down: bool = e.get("down", false)
					_play_anim(target, "down" if down else "hit")
					_flash(target)
					_impact(by, target, amount, down)
					_pop(target, "−%d" % amount, Color("ff6b5a"), 46 + mini(amount, 12) * 3 + (14 if down else 0))
					# A beat of stillness on the blow, longer for a finisher.
					await get_tree().create_timer(0.16 if down else 0.07).timeout
				else:
					_dodge(by, target)
					_pop(target, "Miss", Color("e8e0c8"))
			"intent":
				_pop(by, str(Logic.INTENTS[e["intent"]]["tag"]) + "!", Color("ffb04a"), 34)
				_play_anim(by, "guard" if e["intent"] == "winded" else "shove")
			"counter":
				_pop(target, "Counter!", Color("8fe07a"), 60)
				_shake(8.0)
				_spark(target, Color("b9f29a"), 1.1)
				if target != "you":
					_play_anim(target, "hit")
			"floor":
				_play_anim(target, "down")
				_pop(target, "Floored!", Color("ffd36b"))
				_shake(7.0)
			"warning":
				_hoist()
				_pop("partner", "Piecemaker!", Color("ffb04a"), 60)
				await get_tree().create_timer(0.75).timeout
				_shake(10.0)
			"floor_mark":
				_pop(target, "Opening!", Color("ffd36b"))
				_spark(target, Color("ffd36b"), 0.9)
			"whistle":
				_pop("you", "Phweeeep!", Color("9fd0ff"), 54)
				_play_anim("partner", "walk")
			"stun":
				_play_anim(target, "hit")
				_shake(10.0)
				_fx("hit-stun", holders[target].position - Vector2(0, heights[target] * 0.92), heights[target] / 170.0, 41)
				_pop(target, "Stunned!", Color("ffd36b"))
			"guard":
				_play_anim("you", "guard")
				_fx("block", holders["you"].position + Vector2(heights["you"] * 0.25, -heights["you"] * 0.6), heights["you"] / 170.0, 41, true)
				_pop("you", "Guard", Color("9fd0ff"))
			"item":
				_pop("you", "+%d stamina" % e["amount"], Color("ffd36b"))
				_flash("you")
			"heal":
				_pop("you", "+%d health" % e["amount"], Color("8fe07a"))
			"arrest":
				if by != "":
					await _lunge(by, target, "restrain")
				_play_anim(target, "surrender")
				_pop(target, "Arrested!", Color("ffd36b"))
			"escape":
				var tw := create_tween()
				tw.tween_property(holders[by], "position:x", view.x + 300, 0.8)
				await tw.finished
			"run":
				var tw2 := create_tween()
				tw2.tween_property(holders["you"], "position:x", -300.0, 0.8)
				tw2.parallel().tween_property(holders["partner"], "position:x", -300.0, 0.8)
				await tw2.finished
			"lost":
				_play_anim("you", "down")
		_refresh()
		await get_tree().create_timer(0.85).timeout


# ---------------------------------------------------------------- weight: shake, knock-back, sparks, dust

func _shake(amount: float) -> void:
	## Jolts the whole fight for a moment.
	if stage == null:
		return
	var tw := create_tween()
	for i in 5:
		var fade := 1.0 - i / 5.0
		tw.tween_property(stage, "position", Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * amount * fade, 0.035)
	tw.tween_property(stage, "position", Vector2.ZERO, 0.05)


func _impact(by: String, target: String, amount: int, down: bool) -> void:
	if not holders.has(target):
		return
	_shake(6.0 + minf(amount, 14.0) * 1.6 + (10.0 if down else 0.0))
	_spark(target, Color("fff1c4"), 0.8 + minf(amount, 14.0) * 0.07 + (0.5 if down else 0.0))
	if down:
		_fx("floor-thud", holders[target].position - Vector2(0, 72.0 * heights[target] / 150.0), heights[target] / 150.0, -1)
	# Knocked back a step, then finds their feet (unless they've gone down).
	var dir := 1.0
	if holders.has(by):
		dir = signf(holders[target].position.x - holders[by].position.x)
	var from: Vector2 = home[target]
	var push := view.x * (0.018 + minf(amount, 14.0) * 0.0022)
	var tw := create_tween()
	tw.tween_property(holders[target], "position", from + Vector2(dir * push, 0), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if down:
		tw.tween_property(holders[target], "position", from + Vector2(dir * push * 1.6, 0), 0.25)
		_white_flash()
	else:
		tw.tween_property(holders[target], "position", from, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func _dodge(by: String, target: String) -> void:
	## A miss: the target leans out of the way.
	if not holders.has(target) or not holders.has(by):
		return
	var dir := signf(holders[target].position.x - holders[by].position.x)
	var from: Vector2 = home[target]
	var tw := create_tween()
	tw.tween_property(holders[target], "position", from + Vector2(dir * view.x * 0.03, -view.y * 0.01), 0.1).set_ease(Tween.EASE_OUT)
	tw.tween_property(holders[target], "position", from, 0.25)


static var _fx_frames := {}


func _fx(strip: String, at: Vector2, size: float, z := 40, mirror := false) -> void:
	## One of the painted effect strips (six frames, played once).
	if not _fx_frames.has(strip):
		var path := "res://assets/fx/%s.webp" % strip
		if not ResourceLoader.exists(path):
			return
		var frames := SpriteFrames.new()
		frames.add_animation("go")
		frames.set_animation_loop("go", false)
		frames.set_animation_speed("go", 18.0)
		var tex: Texture2D = load(path)
		for i in 6:
			var t := AtlasTexture.new()
			t.atlas = tex
			t.region = Rect2(i * 256, 0, 256, 256)
			frames.add_frame("go", t)
		_fx_frames[strip] = frames
	var s := AnimatedSprite2D.new()
	s.sprite_frames = _fx_frames[strip]
	s.position = at
	s.scale = Vector2(size, size)
	s.flip_h = mirror
	s.z_index = z
	stage.add_child(s)
	s.play("go")
	s.animation_finished.connect(s.queue_free)


func _spark(id: String, colour: Color, size: float) -> void:
	## Where the blow lands: green for a counter, otherwise by weight.
	var at: Vector2 = holders[id].position - Vector2(0, heights[id] * 0.6)
	var k: float = heights[id] / 170.0
	var faces_left: bool = holders[id].position.x > view.x * 0.5
	if colour.g > colour.r:
		_fx("hit-counter", at, 1.8 * k * size, 40, faces_left)
	else:
		_fx("hit-heavy" if size >= 1.3 else "hit-light", at, 1.7 * k * size, 40, faces_left)


func _dust(id: String) -> void:
	## Kicked-up dust at the feet as someone charges in.
	var k: float = heights[id] / 170.0
	_fx("dust-step", holders[id].position - Vector2(0, 72.0 * 0.9 * k), 0.9 * k, -1, holders[id].position.x > view.x * 0.5)


func _hoist() -> void:
	## Detritus unslings the Piecemaker and levels it. Nobody fires anything.
	var path := "res://assets/cast/combat/partner-detritus-piecemaker.webp"
	if not holders.has("partner") or not ResourceLoader.exists(path):
		_play_anim("partner", "guard")
		return
	var body: AnimatedSprite2D = sprites["partner"]
	var frames := SpriteFrames.new()
	frames.add_animation("up")
	frames.set_animation_loop("up", false)
	frames.set_animation_speed("up", 7.0)
	frames.add_animation("hold")
	frames.set_animation_loop("hold", true)
	frames.set_animation_speed("hold", 3.0)
	var tex: Texture2D = load(path)
	var cw: int = tex.get_width() / 6      # six frames, however wide the bow needs them
	for i in 6:
		var t := AtlasTexture.new()
		t.atlas = tex
		t.region = Rect2(i * cw, 0, cw, 448)
		if i < 5:
			frames.add_frame("up", t)
		if i >= 4:
			frames.add_frame("hold", t)
	var bow := AnimatedSprite2D.new()
	bow.sprite_frames = frames
	bow.centered = false
	bow.offset = -Vector2(cw / 2.0, 432)
	bow.scale = body.scale
	bow.flip_h = body.flip_h
	if body.flip_h:
		# Mirrored sheets turn about the middle of their cell; keep his boots where they were.
		bow.position.x = (320.0 + 2.0 * body.offset.x) * body.scale.x
	holders["partner"].add_child(bow)
	body.visible = false
	bow.play("up")
	bow.animation_finished.connect(func():
		if bow.animation == "up":
			bow.play("hold")
			_fx("warning-flare", holders["partner"].position + Vector2(heights["partner"] * 0.55, -heights["partner"] * 0.5), heights["partner"] / 150.0, 45))
	var tm := Timer.new()
	tm.one_shot = true
	tm.wait_time = 2.6
	add_child(tm)
	tm.start()
	tm.timeout.connect(func():
		tm.queue_free()
		if is_instance_valid(bow):
			bow.queue_free()
		if is_instance_valid(body):
			body.visible = true)


func _white_flash() -> void:
	var f := ColorRect.new()
	f.color = Color(1, 0.97, 0.88, 0.55)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.z_index = 60
	add_child(f)
	var tw := create_tween()
	tw.tween_property(f, "color:a", 0.0, 0.35)
	tw.finished.connect(f.queue_free)


func _lunge(by: String, target: String, anim := "attack") -> void:
	if not holders.has(by) or not holders.has(target):
		return
	var from: Vector2 = home[by]
	var dir := signf(holders[target].position.x - from.x)
	_dust(by)
	# A short wind-up back, then in fast.
	var tw := create_tween()
	tw.tween_property(holders[by], "position", from - Vector2(dir * view.x * 0.015, 0), 0.09).set_ease(Tween.EASE_OUT)
	# In as far as it takes for the blow to land: up to arm's reach of the target, never past them.
	var apart := absf(holders[target].position.x - from.x)
	# A blow carries about a third of the striker's height, and the target has some width of their own.
	var reach := float(heights.get(by, view.y * 0.3)) * 0.4 + float(heights.get(target, view.y * 0.3)) * 0.16
	var go := clampf(apart - reach, view.x * 0.04, maxf(view.x * 0.04, apart - view.x * 0.03))
	tw.tween_property(holders[by], "position", from + Vector2(dir * go, 0), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_play_anim(by, anim)
	await get_tree().create_timer(0.22).timeout
	# Stay in on the blow for the instant it lands, then step back out.
	var back := create_tween()
	back.tween_interval(0.16)
	back.tween_property(holders[by], "position", from, 0.22)


func _flash(id: String) -> void:
	var s: AnimatedSprite2D = sprites[id]
	var tw := create_tween()
	tw.tween_property(s, "modulate", Color(1.6, 0.6, 0.6), 0.08)
	tw.tween_property(s, "modulate", Color.WHITE, 0.25)


func _pop(id: String, text: String, colour: Color, size := 46) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 10)
	l.z_index = 50
	add_child(l)
	# Clear of the plate that says what a foe is about to do, when he is wearing one.
	var lift := 30.0
	if tags.has(id) and (tags[id] as Control).visible:
		lift = 78.0 + (tags[id] as Control).size.y + size * 0.6
	var at: Vector2 = holders[id].position - Vector2(0, heights[id] + lift)
	l.position = at - Vector2(l.get_minimum_size().x / 2.0, 0)
	l.pivot_offset = l.get_minimum_size() / 2.0
	l.scale = Vector2(1.6, 1.6)
	var punch := create_tween()
	punch.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw := create_tween()
	tw.tween_property(l, "position:y", at.y - 70, 1.0)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.0).set_delay(0.4)
	tw.finished.connect(l.queue_free)


var tags := {}


func _refresh_tags() -> void:
	## A plate over each foe saying what he is about to do.
	for id in holders:
		var text: String = logic.intent_tag(id)
		if not tags.has(id):
			var plate := PanelContainer.new()
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.1, 0.07, 0.04, 0.88)
			sb.border_color = Color("ffb04a")
			sb.set_border_width_all(2)
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 14
			sb.content_margin_right = 14
			sb.content_margin_top = 6
			sb.content_margin_bottom = 6
			plate.add_theme_stylebox_override("panel", sb)
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			plate.z_index = 30
			var l := Label.new()
			l.add_theme_font_size_override("font_size", 24)
			l.add_theme_color_override("font_color", Color("ffe3a0"))
			plate.add_child(l)
			add_child(plate)
			tags[id] = plate
		var p: PanelContainer = tags[id]
		p.visible = text != "" and logic.result == ""
		if p.visible:
			(p.get_child(0) as Label).text = text
			p.reset_size()
			p.position = home[id] - Vector2(p.get_combined_minimum_size().x / 2.0, heights[id] + 78)


func _refresh() -> void:
	for id in hp_bars:
		var a: Dictionary = logic.get_actor(id)
		var b: ProgressBar = hp_bars[id]["bar"]
		b.max_value = a["max_hp"]
		var tw := create_tween()
		tw.tween_property(b, "value", float(a["hp"]), 0.3)
		var share: float = float(a["hp"]) / a["max_hp"]
		var fill: StyleBox = b.get_theme_stylebox("fill")
		if fill is StyleBoxFlat:
			fill.bg_color = Color("5fa043") if share > 0.5 else (Color("d1a23c") if share > 0.25 else Color("c8452f"))
		elif fill is StyleBoxTexture:
			fill.texture = UI.map_piece("green" if share > 0.5 else "amber")
			fill.modulate_color = Color.WHITE if share > 0.25 else Color(1.0, 0.55, 0.45)
		hp_bars[id]["label"].text = "%d/%d" % [a["hp"], a["max_hp"]]
	_refresh_tags()
	var you: Dictionary = logic.get_actor("you")
	sta_bar.max_value = you["max_sta"]
	sta_bar.value = you["sta"]
	sta_bar.get_meta("label").text = "%d/%d" % [you["sta"], you["max_sta"]]
	# Death drops by to watch when you're nearly done for, as in the browser game.
	var near_death: bool = you["hp"] > 0 and you["hp"] <= ceili(you["max_hp"] * 0.25) and logic.result == ""
	var tw2 := create_tween()
	tw2.tween_property(death, "modulate:a", 0.5 if near_death else 0.0, 0.8)
	if near_death and not death_seen:
		death_seen = true
		Footnotes.show(self, Footnotes.for_event(Game, "near_death", true), Game, true)
		message.text += "\nAt the end of the bridge, a tall figure in black checks an hourglass."


# ---------------------------------------------------------------- the end

func _show_result() -> void:
	if logic.result in ["won", "lost"]:
		Footnotes.show(self, Footnotes.for_event(Game, "fight_won" if logic.result == "won" else "fight_lost", true), Game, true)
	banner.text = {"won": "Arrested!", "lost": "Knocked down", "escaped": "He got away", "fled": "You let him go"}.get(logic.result, "")
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var sheet := _panel(UI.parchment_style())
	sheet.custom_minimum_size = Vector2(980, 0)
	center.add_child(sheet)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	sheet.add_child(box)
	var lines: Array = logic.scene["results"].get(logic.result, ["", ""])
	for i in lines.size():
		var l := Label.new()
		l.text = lines[i]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(840, 0)
		l.add_theme_font_size_override("font_size", 42 if i == 0 else 26)
		l.add_theme_color_override("font_color", UI.CLUE if lines[i].begins_with("✎") else UI.INK)
		box.add_child(l)
	var first: Button
	if story and logic.result != "lost":
		first = UI.link_button("Carry on", func(): finished.emit(logic.result))
		box.add_child(first)
	elif story:
		first = UI.link_button("Try again", func(): finished.emit("again"))
		box.add_child(first)
		box.add_child(UI.link_button("Leave it for now", func(): finished.emit("lost")))
	else:
		first = UI.link_button("Fight again", func(): finished.emit("again"))
		box.add_child(first)
		box.add_child(UI.link_button("Back to the title screen", func(): finished.emit(logic.result)))
	first.call_deferred("grab_focus")
