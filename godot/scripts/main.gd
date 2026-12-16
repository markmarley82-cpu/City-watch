extends Node2D
## City Watch (Godot) - first slice: walk around the street shops from the browser game.
## Picks a room from a list, then hands over to room.gd.

const RoomScene := preload("res://scripts/room.gd")
const DutyScreen := preload("res://scripts/duty.gd")
const UI := preload("res://scripts/ui.gd")
const BattleScreen := preload("res://scripts/battle.gd")
const Logic := preload("res://scripts/battle_logic.gd")
const LoadingScreen := preload("res://scripts/loading_screen.gd")

var loading_screen: LoadingScreen

var rooms: Array = []
var menu_layer: CanvasLayer
var room  # room.gd instance
var duty  # duty.gd instance
var city  # city.gd instance
var city_area := "watch-square"
var city_door := ""  # where to come back out when leaving a building
const SHOP_DOORS := {"new-apothecary": "street-apothecary", "new-smithy": "street-smithy", "new-curry-house": "street-curry-house",
	"new-butcher": "street-butcher", "new-cooper-workshop": "street-cooper-workshop", "new-pawnbroker": "street-pawnbroker",
	"new-lodging": "street-lodging", "new-quay-lodging": "street-quay-lodging", "new-cobbler": "street-cobbler",
	"new-ship-chandler": "street-ship-chandler", "new-bonded-warehouse": "street-bonded-warehouse",
	"new-rope-maker": "street-rope-maker", "new-cooper": "street-cooper",
	"outpost": "street-watch-outpost", "service:shop:hide-park-north-0003": "street-timber-workshop",
	"service:shop:hide-park-north-0004": "street-stationer", "service:shop:hide-park-north-0005": "street-provision-shop",
	"guild-assassins": "guild-assassins", "guild-thieves": "guild-thieves", "guild-fools": "guild-fools", "guild-beggars": "guild-beggars",
	"guild-musicians": "guild-musicians", "guild-alchemists": "guild-alchemists", "guild-butchers": "guild-butchers",
	"guild-bakers": "guild-bakers", "guild-lawyers": "guild-lawyers",
	"drum": "landmark-drum", "bakery": "landmark-bakery", "books": "landmark-bookshop", "net": "landmark-netshack",
	"post-office": "landmark-post-office", "market": "landmark-market", "warehouse": "landmark-warehouse", "opera": "landmark-opera",
	"palace": "landmark-palace", "royal-bank": "landmark-bank", "royal-mint": "landmark-mint", "temple": "landmark-temple",
	"archives": "landmark-archives", "crypt": "landmark-crypt", "service:shop:hide-park-cloth": "street-cloth", "treacle:dyer": "street-dyer",
	"service:lodging:2": "street-parlour", "service:shop:tailor": "street-seamstress", "shades": "street-tenement"}

## Plain lodgings, small shops and workshops share the rooms the game already has,
## until they get paintings of their own. The door's own name goes over the room.
const SHARED_ROOMS := {"service:lodging:hide-park-north-0001": "street-lodging", "service:lodging:hide-park-north-0002": "street-quay-lodging",
	"service:lodging:hide-park-north-0006": "street-lodging", "service:lodging:hide-park-north-0007": "street-quay-lodging",
	"service:lodging:1": "street-lodging", "service:lodging:3": "street-quay-lodging", "service:lodging:4": "street-lodging",
	"service:shop:cobbler": "street-cobbler", "service:shop:provisions": "street-provision-shop",
	"service:shop:hide-park-provisions": "street-provision-shop", "service:shop:stationer": "street-stationer",
	"service:shop:ironmonger": "street-smithy", "service:shop:hide-park-north-0008": "street-smithy",
	"service:shop:lamp-supplier": "street-ship-chandler", "service:shop:used-goods": "street-pawnbroker",
	"treacle:joinery": "street-timber-workshop", "original:e046-p03-workshop": "street-timber-workshop",
	"scenic:e046-p06-dock-workshop": "street-rope-maker", "store": "street-bonded-warehouse",
	"alley": "street-tenement", "original:s569-house": "street-tenement", "original:n568-house": "street-parlour"}
var landmark_rooms := {}      # the named landmarks' doors -> rooms, read from data/landmarks.json


func _room_for(door_id: String):
	## The room behind a street door, if its painting has arrived. A keeper whose
	## art isn't in yet is left out, along with the "speak with" spot.
	if landmark_rooms.is_empty() and FileAccess.file_exists("res://data/landmarks.json"):
		var marks = JSON.parse_string(FileAccess.get_file_as_string("res://data/landmarks.json"))
		if marks is Dictionary:
			for l in marks.get("landmarks", []):
				if l.has("door"):
					landmark_rooms[str(l["door"])] = str(l["room"])
		landmark_rooms["-"] = ""
	var room_id: String = SHOP_DOORS.get(door_id, SHARED_ROOMS.get(door_id, landmark_rooms.get(door_id, "")))
	if room_id == "":
		return null
	for r in rooms:
		if r["id"] != room_id:
			continue
		if not ResourceLoader.exists(r["image"]):
			return null
		var room_data: Dictionary = r.duplicate(true)
		var npc = room_data.get("npc")
		if npc != null and npc.get("optional", false):
			if ResourceLoader.exists(npc["image"]):
				if not npc.has("region"):
					var tex: Texture2D = load(npc["image"])
					npc["footX"] = tex.get_width() / 2.0
			else:
				room_data["npc"] = null
				room_data["hotspots"] = room_data["hotspots"].filter(func(h): return not h.get("needs_npc", false))
		return room_data
	return null


func _ready() -> void:
	_setup_input()
	Game.save_failed.connect(_save_failed)
	load("res://scripts/city.gd").fancy_light = Audio.lamp_light
	RoomScene.fancy_light = Audio.lamp_light
	var text := FileAccess.get_file_as_string("res://data/rooms.json")
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Could not read data/rooms.json")
		return
	rooms = parsed["rooms"]
	_show_title()
	# Web address shortcut for testing a district: index.html?area=centre
	if OS.has_feature("web"):
		var want = JavaScriptBridge.eval("new URLSearchParams(location.search).get('area') || ''")
		if str(want) != "" and FileAccess.file_exists("res://data/city-%s.json" % want):
			city_area = str(want)
			var mid: Vector2i = load("res://scripts/districts.gd").centre(str(want))
			_open_city("cell:%d,%d" % [mid.x, mid.y])


func _setup_input() -> void:
	Audio.apply_keys()   # keys are settings: see audio.gd


func _screen(poster := false) -> VBoxContainer:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var root_ui := Control.new()
	root_ui.theme = UI.theme()
	root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(root_ui)
	# The title screen uses the wordless skyline; the other screens sit on the duty desk.
	var wide := poster and ResourceLoader.exists("res://assets/ui/title-wide.webp")
	root_ui.add_child(UI.cover("res://assets/ui/title-wide.webp" if wide else "res://assets/ui/watch-desk.webp"))
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.0 if wide else 0.35)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ui.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ui.add_child(center)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 80)
	center.add_child(row)
	if wide:
		center.offset_top = 330.0
		# The empty sky is between the Watchman at left and the moon at right.
		var heading := VBoxContainer.new()
		heading.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		heading.offset_top = 82.0
		heading.add_theme_constant_override("separation", 4)
		heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root_ui.add_child(heading)
		# ChatGPT's lantern badge (#420/#428), 690 wide at the heading's place; the words if it is missing.
		var logo_tex = load("res://assets/ui/title-logo.webp") if ResourceLoader.exists("res://assets/ui/title-logo.webp") else null
		if logo_tex != null:
			var logo := TextureRect.new()
			logo.texture = logo_tex
			logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			logo.custom_minimum_size = Vector2(690, 241.5)
			logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			heading.add_child(logo)
		else:
			_title_label(heading, "City Watch", 104, Color("f3e6c4"))
			_title_label(heading, "The Lantern Files", 50, Color("e2c98f"))
	elif poster:
		var pic := TextureRect.new()
		pic.texture = load("res://assets/ui/title-poster.webp")
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		pic.custom_minimum_size = Vector2(520, 920)
		row.add_child(pic)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(box)
	return box


func _title_label(box: VBoxContainer, text: String, size: int, colour: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(l)


func _menu_button(box: VBoxContainer, text: String, action: Callable) -> Button:
	var b := UI.leather_button(text, action, 28)
	b.custom_minimum_size = Vector2(480, 76)
	box.add_child(b)
	return b


func _close_menu() -> void:
	if menu_layer:
		menu_layer.queue_free()
		menu_layer = null


func _show_title() -> void:
	_close_menu()
	Audio.ambience({})
	Audio.scene("title")
	var box := _screen(true)
	var first: Button
	if Game.has_recruit():
		_title_label(box, "%s %s  ·  %d merit  ·  %d coins" % [Game.rank_name(), Game.state["recruit"]["name"], Game.merit(), Game.coins()], 26, Color("e2c98f"))
		first = _menu_button(box, "Continue", _continue)
		_menu_button(box, "New game", _show_slots.bind(true))
	else:
		_title_label(box, "A new recruit is wanted at Pseudopolis Yard.", 26, Color("e2c98f"))
		first = _menu_button(box, "New game", _open_duty)
	_menu_button(box, "Load game", _show_slots.bind(false))
	_menu_button(box, "Settings", _show_settings)
	_menu_button(box, "Extras", _show_extras)
	if not OS.has_feature("web"):
		_menu_button(box, "Quit", func(): get_tree().quit())
	_update_row(box)
	first.grab_focus()


var updater: Node = null


func _update_row(box: VBoxContainer) -> void:
	## Under the menu: is this the latest build? If not, one button fetches it (scripts/updater.gd).
	if updater == null:
		updater = load("res://scripts/updater.gd").new()
		add_child(updater)
	if not updater.can_update():
		return
	var note := Label.new()
	note.add_theme_font_size_override("font_size", 22)
	note.add_theme_color_override("font_color", Color("e2c98f"))
	note.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	note.add_theme_constant_override("shadow_offset_y", 2)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(480, 0)
	note.text = "Checking for a newer build…"
	box.add_child(note)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(480, 18)
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.visible = false
	box.add_child(bar)
	var btn: Button = null
	var on_checked := func(state: String, detail: String):
		if not is_instance_valid(note):
			return
		match state:
			"latest":
				note.text = "Up to date (build %s)." % detail
			"newer":
				note.text = "A newer build is ready (%s). Yours is %s." % [detail, updater.here]
				btn = _menu_button(box, "Update now", func():
					for b in box.get_children():      # no wandering off mid-download: it restarts the game
						if b is Button: b.disabled = true
					bar.visible = true
					note.text = "Starting the download…"
					updater.update())
				box.move_child(btn, note.get_index())
			_:
				note.text = "Couldn’t check for a newer build (build %s)." % updater.here
	var on_progress := func(f: float, t: String):
		if is_instance_valid(note):
			bar.value = f
			note.text = t
	var on_failed := func(t: String):
		if is_instance_valid(note):
			note.text = t
			bar.visible = false
			for b in box.get_children():
				if b is Button: b.disabled = false
	updater.checked.connect(on_checked)
	updater.progress.connect(on_progress)
	updater.failed.connect(on_failed)
	note.tree_exiting.connect(func():      # leaving the title: stop listening
		updater.checked.disconnect(on_checked)
		updater.progress.disconnect(on_progress)
		updater.failed.disconnect(on_failed))
	updater.check()


func _continue() -> void:
	## Back to where you were: the street you left, or the duty desk.
	var where = Game.state.get("where")
	if typeof(where) == TYPE_DICTIONARY and FileAccess.file_exists("res://data/city-%s.json" % where.get("area", "")):
		city_area = str(where["area"])
		_open_city("cell:%d,%d" % [int(where["cell"][0]), int(where["cell"][1])], true)
	else:
		_open_duty()


func _show_extras() -> void:
	_close_menu()
	var box := _screen()
	_title_label(box, "Extras", 48, Color("f3e6c4"))
	var first := _menu_button(box, "Go to the duty desk", _open_duty)
	_menu_button(box, "Walk Watch Square", func():
		city_area = "watch-square"
		_open_city("watch"))
	_menu_button(box, "Visit a shop", _show_menu)
	_menu_button(box, "Practice fight", _open_battle)
	_menu_button(box, "Back", _show_title)
	first.grab_focus()


func _show_slots(new_game: bool) -> void:
	_close_menu()
	var box := _screen()
	_title_label(box, "New game: choose a slot" if new_game else "Load game", 48, Color("f3e6c4"))
	var first: Button = null
	for n in range(1, Game.SLOTS + 1):
		var info = Game.slot_summary(n)
		var text := "Slot %d  ·  empty" % n
		if info != null:
			var when := Time.get_datetime_dict_from_unix_time(int(info["saved"]) + Time.get_time_zone_from_system()["bias"] * 60)
			text = "Slot %d  ·  %s %s  ·  %d merit, %d cases  ·  %02d/%02d %02d:%02d" % [n, info["rank"], info["name"], info["merit"], info["cases"], when["day"], when["month"], when["hour"], when["minute"]]
		if n == Game.slot and info != null:
			text += "  (current)"
		var b: Button
		if new_game:
			b = _menu_button(box, text, _new_game.bind(n, info != null))
		else:
			b = _menu_button(box, text, func():
				Game.use_slot(n)
				_show_title())
			b.disabled = info == null
		b.custom_minimum_size = Vector2(900, 76)
		if first == null and not b.disabled:
			first = b
	var back := _menu_button(box, "Back", _show_title)
	(first if first != null else back).grab_focus()


func _new_game(n: int, used: bool) -> void:
	if not used:
		Game.use_slot(n, true)
		_open_duty()
		return
	_close_menu()
	var box := _screen()
	_title_label(box, "Start again in slot %d?" % n, 48, Color("f3e6c4"))
	_title_label(box, "The recruit saved there will be wiped: merit, coins and filed cases.", 24, Color("c9b58a"))
	var no := _menu_button(box, "No, keep that save", _show_slots.bind(true))
	_menu_button(box, "Yes, start again", func():
		Game.use_slot(n, true)
		_open_duty())
	no.grab_focus()


func _confirm_reset() -> void:
	_show_slots(true)


func _open_duty() -> void:
	Audio.ambience({"hearth": 0.3})
	_close_menu()
	Audio.scene("interior")
	var layer := CanvasLayer.new()
	add_child(layer)
	var first_start := not Game.has_recruit()
	duty = DutyScreen.new()
	if _vimes_office() != null:
		# Connected before the screen opens: it decides about a promotion as soon as it is shown.
		duty.to_vimes.connect(func():
			layer.queue_free()
			duty = null
			city_door = "watch"
			_open_room(_vimes_office())
			room.talk_hook = _vimes_promotion, CONNECT_DEFERRED)
	if _story_room("lm-oblong-office") != null:
		duty.to_palace.connect(func():
			layer.queue_free()
			duty = null
			city_door = "watch"
			_open_room(_story_room("lm-oblong-office"))
			room.talk_hook = _vetinari_scene, CONNECT_DEFERRED)
	layer.add_child(duty)
	duty.fight_requested.connect(_open_story_fight.bind(layer))
	duty.go_outside.connect(func():
		layer.queue_free()
		duty = null
		Audio.play("door-close")
		city_area = "watch-square"
		_open_city("watch", first_start))
	duty.closed.connect(func():
		layer.queue_free()
		duty = null
		if city_door != "":
			_open_city(city_door)
		else:
			_show_title())


func _story_room(id: String):
	for r in rooms:
		if r["id"] == id and ResourceLoader.exists(str(r["image"])):
			return r.duplicate(true)
	return null


func _vetinari_scene() -> void:
	## The end of the story (docs/STORY-PLAN.md): one short exchange in the Oblong Office, then a trader on Short
	## Street gets her pennies back. No speech, no medal. The words depend on whether the Ledgsays were proved.
	var r = room
	r.talk_hook = Callable()
	var proved: bool = str(Game.state["completed"].get("CW-ST-04", {}).get("finding", "")) .begins_with("proved")
	var lines: Array = [["Lord Vetinari", "“Corporal.” He does not look up. “Do sit down.” You look at the chair. “Or stand. Most people end up standing.”"]]
	if proved:
		lines.append(["Lord Vetinari", "“A seal office. One seal, checked, on every paper, for a small fee.” He turns over the single sheet on his desk. “It was not a bad idea. That was rather the problem with it. The best bad ideas always arrive on very good paper.”"])
		if str(Game.state["completed"].get("CW-ST-04", {}).get("finding", "")) == "proved-away":
			lines.append(["Lord Vetinari", "“His brother is, for the moment, somewhere in the Shades with a lantern. Commander Vimes does not expect the moment to last.”"])
		lines.append(["Lord Vetinari", "“Commander Vimes tells me Mr James Ledgsay said one thing when he was arrested. ‘He taught us all. Mark just had the hands for it.’ He meant their father, who cut this city’s seals once, and was not thanked for it.” A pause. “The city seldom thanks anyone. That is not, however, a licence.”"])
	else:
		lines.append(["Lord Vetinari", "“The petition has been withdrawn. The Bakers have discovered that they never really signed it. The traders keep their pennies.” He turns over the single sheet on his desk. “And Mr Ledgsay is selling very good paper on Upper Broad Way.”"])
		lines.append(["Lord Vetinari", "“Not proved is not the same as innocent, Corporal. It merely means the city waits.” He almost smiles. “The city is very good at waiting. So, I find, am I.”"])
	lines.append(["Lord Vetinari", "“You may go.” That is all. It is, you gather later from Commander Vimes, quite a lot."])
	lines.append(["Short Street, next morning", "A trader on Short Street is handed back her pennies, counted into her palm by Lance-Constable Spindle, who loses count and starts again. She counts them twice herself. There is no medal. The carts go through for nothing, and the city goes on, which was the point.\n\nThe Lantern Files: the story is over. The city still needs walking."])
	var step := [0]
	var next := [Callable()]
	next[0] = func():
		if step[0] >= lines.size():
			var st: Dictionary = Game.state.get("story", {})
			st["palace"] = true
			Game.state["story"] = st
			Game.save_game()
			return
		var l: Array = lines[step[0]]
		step[0] += 1
		var face := "res://assets/portraits/vetinari.webp"
		r.dialogue_face.texture = load(face) if str(l[0]) == "Lord Vetinari" and ResourceLoader.exists(face) else null
		r.dialogue_face.visible = r.dialogue_face.texture != null
		if step[0] == lines.size():
			Audio.play("case-closed")
		r._open_dialogue(str(l[0]), str(l[1]))
		r.after_dialogue = next[0]
	next[0].call()


func _vimes_office():
	for r in rooms:
		if r["id"] == "lm-vimes-office" and ResourceLoader.exists(str(r["image"])):
			return r.duplicate(true)
	return null


func _vimes_promotion() -> void:
	## Story beats 2 and 3 (docs/STORY-PLAN.md): upstairs at Pseudopolis Yard. Lance-Constable: Vimes shows you
	## the permit and gives you The Forged Permit with Sergeant Littlebottom. Constable: the papers you brought
	## him, The Back Room, and your own choice of partner.
	var r = room
	r.talk_hook = Callable()
	var lvl := int(Game.state.get("rank_seen", 0)) + 1
	var gift := str(load("res://scripts/partners.gd").RANKS[lvl]["gift"])
	var lines: Array = []
	var case_id: String = {1: "CW-SC-03", 2: "CW-ST-02", 3: "CW-ST-03"}.get(lvl, "")
	# #397: the story case only starts if the case before it is really filed. The board's own rule decides.
	var was := int(Game.state.get("rank_seen", 0))
	Game.state["rank_seen"] = lvl
	var story_case = Game.case_by_id(case_id)
	var ready: bool = story_case != null and Game.available_cases().has(story_case)
	Game.state["rank_seen"] = was
	if lvl == 1:
		var answer := "“Looks right, sir. Feels wrong.” You can’t say why yet. Vimes seems to like that better than an answer."
		if Game.state["completed"].has("CW-ST-01"):
			answer += " You take the purse-snatcher’s licence out of your notebook and lay it beside the permit. “Same paper, sir. Feels the same.”\n\nVimes looks at the two of them for a long moment. “Does it, now.”"
		lines = [["Commander Vimes", "“Colon says you can run and you write things down, which puts you ahead of half the Watch.” He taps a permit lying on the desk. “Night cart up by the Guild Archives had this. What do you make of it?”"],
			["You", answer],
			["Commander Vimes", "“Could be nothing. Most things are nothing, right up until they aren’t.” He pushes a breastplate across the desk that has clearly been someone else’s first. “Lance-Constable. Don’t let it go to your head, there isn’t room in the helmet. Take Sergeant Littlebottom. Find out who made that.”"]]
	elif lvl == 3 and not ready:
		lines = [["Commander Vimes", "“Corporal.” He says it as though it were a sentence, and you had been given one. “Two stripes. People will start asking you things. Try to know the answers, and when you don’t, look as if you’re about to.”"],
			["Commander Vimes", "He nods at the papers on his desk. “Finish what you’re on first. Then come and see me. There’s more to this, and I want it done in the right order.”"]]
	elif lvl == 3:
		lines = [["Commander Vimes", "“Corporal.” He says it as though it were a sentence, and you had been given one. “Two stripes. People will start asking you things. Try to know the answers, and when you don’t, look as if you’re about to.”"],
			["Commander Vimes", "He turns to the window. “The Brass Bridge is being mended. Properly, this time: real works, carts round by Short Street, and my own notice saying so. Not a penny to pay.” He does not turn round. “If anybody charges a penny for that detour, Corporal, I want to know who.”"]]
	elif not ready:
		lines = [["Commander Vimes", "“Constable. You’ve been noticed. That’s usually bad news in this city, but today it isn’t.”"],
			["Commander Vimes", "He slides an iron-bound truncheon across the desk. “That forged permit is still out there, and whoever made it. Find them first; then we’ll talk about who’s behind them.” He looks at you properly for the first time. “And take who you like this time. You’ve earned the choosing.”"]]
	else:
		var opening := "“Constable. You’ve been noticed. That’s usually bad news in this city, but today it isn’t.”"
		# Only what you really brought him (#398): a save that filed a thin report before the fix gets the plain line.
		if str(Game.state["completed"].get("CW-SC-03", {}).get("finding", "")) == "paper":
			opening = "“Constable.” He has the permit, the licence and the pad of forms laid out in a row on the desk. “Same paper, same hand, sold by the pad to anyone with a shilling and a reason.”"
		lines = [["Commander Vimes", opening],
			["Commander Vimes", "He slides an iron-bound truncheon across the desk. “Somebody is printing this city, a seal at a time. Find the press. Find who works it.” He looks at you properly for the first time. “And take who you like this time. You’ve earned the choosing.”"]]
	var step := [0]
	var finish := func():
		Game.state["rank_seen"] = lvl
		if lvl == 1:
			Game.state["partner"] = "cheery"
		var kase = Game.case_by_id(case_id)
		var line := "Promoted: %s.\n\n✦  %s" % [load("res://scripts/partners.gd").RANKS[lvl]["name"], gift]
		if not ready:
			kase = null      # it comes up on the board once the case before it is filed
		if kase != null and Game.active() == null and not Game.is_completed(kase) and Game.accept(kase):
			if lvl == 1:
				Game.active()["partner"] = "cheery"
			line += "\n\nYour case: %s%s." % [kase["title"], ", with Sergeant Littlebottom" if lvl == 1 else ""]
		elif kase != null and not Game.is_completed(kase):
			line += "\n\n%s is on the board for when your hands are free." % kase["title"]
		Game.save_game()
		Audio.play("case-closed")
		r.dialogue_face.visible = false
		r._open_dialogue("Pseudopolis Yard", line)
		if lvl == 2:
			# Your own choice of partner, downstairs at the duty desk.
			r.after_dialogue = func():
				room.queue_free()
				room = null
				_open_duty()
				if duty != null:
					duty.call_deferred("show_partners")
	var next := [Callable()]      # held in an array so the step can hand itself on to the next line
	next[0] = func():
		if step[0] >= lines.size():
			finish.call()
			return
		var l: Array = lines[step[0]]
		step[0] += 1
		# His face beside his own words; nobody's beside yours.
		var face := "res://assets/portraits/vimes.webp"
		r.dialogue_face.texture = load(face) if str(l[0]) == "Commander Vimes" and ResourceLoader.exists(face) else null
		r.dialogue_face.visible = r.dialogue_face.texture != null
		r._open_dialogue(str(l[0]), str(l[1]))
		r.after_dialogue = next[0]
	next[0].call()


func _open_story_fight(kind: String, duty_layer: CanvasLayer) -> void:
	## A fight that's part of a case: hide the duty screen, fight, then report back.
	duty_layer.visible = false
	Audio.scene("pursuit")
	var layer := CanvasLayer.new()
	add_child(layer)
	var fight = BattleScreen.new()
	fight.logic = {"lookout": Logic.bridge_lookout, "hobb": Logic.bridge_hobb, "thief": Logic.incident_thief, "brawl": Logic.incident_brawl}[kind].call()
	fight.logic.equip(Game.partner(), Game.rank_level())
	for line in load("res://scripts/wares.gd").apply_to_fight(Game, fight.logic):
		fight.logic.scene["intro"] = str(fight.logic.scene["intro"]) + "  " + line
	fight.story = true
	layer.add_child(fight)
	fight.finished.connect(func(result: String):
		layer.queue_free()
		if result == "again":
			_open_story_fight(kind, duty_layer)
		else:
			duty_layer.visible = true
			Audio.scene("patrol" if kind in ["thief", "brawl"] else "interior")
			duty.after_fight(kind, result))


func _open_papers() -> void:
	_close_menu()
	var layer := CanvasLayer.new()
	add_child(layer)
	var paper = load("res://scripts/newspaper.gd").new()
	layer.add_child(paper)
	paper.closed.connect(func():
		layer.queue_free()
		_show_title())
	load("res://scripts/footnotes.gd").show(paper, load("res://scripts/footnotes.gd").for_event(Game, "newspaper"), Game)


func _open_battle() -> void:
	_close_menu()
	Audio.scene("pursuit")
	var layer := CanvasLayer.new()
	add_child(layer)
	var fight = BattleScreen.new()
	fight.practice = true
	fight.logic = Logic.bridge_lookout()
	fight.logic.equip(Game.partner(), Game.rank_level())
	for line in load("res://scripts/wares.gd").apply_to_fight(Game, fight.logic):
		fight.logic.scene["intro"] = str(fight.logic.scene["intro"]) + "  " + line
	layer.add_child(fight)
	fight.finished.connect(func(result: String):
		layer.queue_free()
		if result == "again":
			_open_battle()
		else:
			_show_title())


var rebinding := ""   # the action waiting for a key


func _input(event: InputEvent) -> void:
	if rebinding != "" and event is InputEventKey and event.pressed and not event.echo:
		var action := rebinding
		rebinding = ""
		get_viewport().set_input_as_handled()
		if event.physical_keycode != KEY_ESCAPE:
			Audio.rebind(action, event.physical_keycode)
		_show_controls()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F11 or (event.physical_keycode == KEY_ENTER and event.alt_pressed):
			Audio.set_fullscreen(not Audio.fullscreen)
			get_viewport().set_input_as_handled()


func _setting_label(box: VBoxContainer, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", Color("e2c98f"))
	box.add_child(l)


func _show_settings() -> void:
	_close_menu()
	var box := _screen()
	box.add_theme_constant_override("separation", 10)
	_title_label(box, "Settings", 48, Color("f3e6c4"))
	if not OS.has_feature("web"):
		_setting_label(box, "Display (F11 or Alt+Enter switches)")
		var mode := OptionButton.new()
		mode.add_theme_font_size_override("font_size", 24)
		for i in Audio.DISPLAY_MODES.size():
			mode.add_item(Audio.DISPLAY_MODES[i][1])
			if Audio.DISPLAY_MODES[i][0] == Audio.display_mode:
				mode.select(i)
		box.add_child(mode)
		var size := OptionButton.new()
		size.add_theme_font_size_override("font_size", 24)
		for i in Audio.WINDOW_SIZES.size():
			size.add_item("Window size %d × %d" % [Audio.WINDOW_SIZES[i].x, Audio.WINDOW_SIZES[i].y])
			if Audio.WINDOW_SIZES[i] == Audio.window_size:
				size.select(i)
		size.disabled = Audio.display_mode != "windowed"
		size.item_selected.connect(func(i: int): Audio.set_window_size(Audio.WINDOW_SIZES[i]))
		box.add_child(size)
		mode.item_selected.connect(func(i: int):
			Audio.set_display_mode(Audio.DISPLAY_MODES[i][0])
			size.disabled = Audio.display_mode != "windowed")
		var vs := CheckButton.new()
		vs.text = "V-sync (smooth, no tearing)"
		vs.button_pressed = Audio.vsync
		vs.add_theme_font_size_override("font_size", 24)
		vs.toggled.connect(Audio.set_vsync)
		box.add_child(vs)
	var lamps := CheckButton.new()
	lamps.text = "Lamp light at night and firelight indoors"
	lamps.button_pressed = Audio.lamp_light
	lamps.add_theme_font_size_override("font_size", 24)
	lamps.toggled.connect(Audio.set_lamp_light)
	box.add_child(lamps)
	var music := CheckButton.new()
	music.text = "Music"
	music.button_pressed = Audio.music_on
	music.add_theme_font_size_override("font_size", 24)
	music.toggled.connect(Audio.set_music_on)
	box.add_child(music)
	for row in [["Music volume", Audio.music_volume, Audio.set_music_volume], ["Sound effects volume", Audio.effects_volume, Audio.set_effects_volume]]:
		_setting_label(box, row[0])
		var s := HSlider.new()
		s.min_value = 0
		s.max_value = 1
		s.step = 0.05
		s.value = row[1]
		s.custom_minimum_size = Vector2(480, 32)
		s.value_changed.connect(row[2])
		if row[0].begins_with("Sound"):
			s.drag_ended.connect(func(_c): Audio.play("ui"))
		box.add_child(s)
	_menu_button(box, "Controls", _show_controls)
	var back := _menu_button(box, "Back", _show_title)
	back.grab_focus()


func _show_controls(waiting := "") -> void:
	_close_menu()
	rebinding = waiting
	var box := _screen()
	box.add_theme_constant_override("separation", 8)
	_title_label(box, "Controls", 48, Color("f3e6c4"))
	_title_label(box, "Press a key now (Esc cancels)." if waiting != "" else "You walk with the mouse: right-click where to go, left-click doors and people. Click an action below, then press its new key.", 22, Color("c9b58a"))
	for row in Audio.KEY_LABELS:
		var names: Array = []
		for code in Audio.keys[row[0]]:
			names.append(OS.get_keycode_string(code))
		var text := "%s:   %s" % [row[1], "…" if waiting == row[0] else " / ".join(names)]
		var b := _menu_button(box, text, _show_controls.bind(row[0]))
		b.custom_minimum_size = Vector2(620, 58)
	_title_label(box, "In a fight: 1–5 pick a move.  F11: fullscreen.", 22, Color("c9b58a"))
	_menu_button(box, "Put the keys back as they were", func():
		Audio.reset_keys()
		_show_controls())
	if waiting == "leave":
		_menu_button(box, "Use Esc for Menu/Back", func():
			Audio.rebind("leave", KEY_ESCAPE)
			_show_controls())
	var back := _menu_button(box, "Back", func():
		rebinding = ""
		_show_settings())
	if waiting == "":
		back.grab_focus()


func _show_menu() -> void:
	_close_menu()
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)

	var bg := ColorRect.new()
	bg.color = Color("1a140d")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	center.add_child(box)

	var title := Label.new()
	title.text = "City Watch: The Lantern Files"
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("f3e6c4"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var sub := Label.new()
	sub.text = "Godot test build: pick a shop to walk around in"
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color("c9b58a"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)

	var first: Button = null
	for r in rooms:
		if not ResourceLoader.exists(r["image"]) or (r.get("npc") != null and r["npc"].get("optional", false)):
			continue   # art not in yet, or opened from its street door only
		var b := Button.new()
		b.text = r["name"]
		b.custom_minimum_size = Vector2(320, 56)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_open_room.bind(r))
		grid.add_child(b)
		if first == null:
			first = b

	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(320, 56)
	back.add_theme_font_size_override("font_size", 22)
	back.pressed.connect(_show_title)
	box.add_child(back)

	var help := Label.new()
	var au = get_tree().root.get_node_or_null("Audio")
	var ki: String = au.key_name("interact") if au != null else "E"
	var kl: String = au.key_name("leave") if au != null else "Esc"
	help.text = "Right-click where to go (hold it to keep walking).   Left-click or %s to look / talk.   %s to leave." % [ki, kl]
	help.add_theme_font_size_override("font_size", 18)
	help.add_theme_color_override("font_color", Color("a8987a"))
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(help)

	if first:
		first.grab_focus()


const PUBS := ["landmark-drum", "lm-bucket", "lm-singing-hippos", "lm-stab-in-the-back", "lm-trolls-head", "lm-shop-tavern",
	"lm-butchers-eagle", "lm-biers"]
const EATERIES := ["lm-hargas", "lm-curry-gardens", "street-curry-house", "lm-shop-eating-house", "lm-coffee-house", "lm-tea-rooms"]

func _open_room(data: Dictionary) -> void:
	_close_menu()
	# Pubs have a crowd and pub music; places you eat have a quieter murmur (15 Dec: only the Drum had any).
	var pub: bool = PUBS.has(data["id"])
	Audio.scene("tavern" if pub else "interior")
	Audio.ambience({"hearth": 0.4, "crowd": 0.35 if pub else (0.15 if EATERIES.has(data["id"]) else 0.0)})
	Audio.play("door-open")
	room = RoomScene.new()
	add_child(room)
	room.build(data)
	room.exited.connect(_on_room_exited)
	room.go_room.connect(_on_go_room)


func _on_go_room(id: String) -> void:
	## Through a door inside a building: the same street door, a different room behind it.
	var next: Variant = _story_room(id)
	if next == null or room == null:
		return
	next["door"] = room.data.get("door", "")
	Audio.play("door-open")
	room.queue_free()
	room = null
	_open_room(next)


func _on_room_exited() -> void:
	Audio.play("door-close")
	room.queue_free()
	room = null
	if city_door != "":
		_open_city(city_door)
	else:
		_show_menu()


# ---------------------------------------------------------------- the streets

var loaded_packs := {"watch-square": true}


func _district_ready(area: String) -> bool:
	## On the web each district's pictures come as their own download.
	if not OS.has_feature("web") or loaded_packs.has(area):
		return true
	return false


func _fetch_district(area: String, at_door: String, show_loading := false) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.04, 0.03)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var label := Label.new()
	label.text = "Walking to " + load("res://scripts/districts.gd").name_of(area) + "…"
	label.add_theme_font_size_override("font_size", 34)
	label.add_theme_color_override("font_color", Color("e8d2a0"))
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(label)
	var http := HTTPRequest.new()
	add_child(http)
	var base := str(JavaScriptBridge.eval("location.href.replace(/[^/]*([?#].*)?$/, '')"))
	var file := "user://city-%s.pck" % area
	http.download_file = file
	http.request_completed.connect(func(result: int, code: int, _h, _b):
		http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code == 200 and ProjectSettings.load_resource_pack(file):
			loaded_packs[area] = true
			layer.queue_free()
			_open_city(at_door, show_loading)
		else:
			label.text = "Couldn't reach that part of the city (no connection?). Back to Watch Square."
			await get_tree().create_timer(2.5).timeout
			layer.queue_free()
			city_area = "watch-square"
			_open_city("watch", show_loading))
	http.request(base + "city-%s.pck" % area)


func _open_city(at_door: String, show_loading := false) -> void:
	if show_loading and loading_screen == null:
		loading_screen = LoadingScreen.new()
		add_child(loading_screen)
	_close_menu()
	if city != null:
		city.queue_free()
		city = null
	if not FileAccess.file_exists("res://data/city-%s.json" % city_area):
		# A district name from an older save or a slip elsewhere: start from the Watch House instead of failing.
		city_area = "watch-square"
		at_door = "watch"
	if not _district_ready(city_area):
		_fetch_district(city_area, at_door, show_loading)
		return
	Audio.scene("patrol")
	city = load("res://scripts/city.gd").new()
	add_child(city)
	if show_loading:
		# City polls movement directly, so eating events alone isn't enough.
		city.set_process(false)
		# Let the overlay actually draw before the synchronous district build.
		await get_tree().process_frame
		await get_tree().process_frame
		loading_screen.mark_displayed()
	city.door_open = func(id: String) -> bool: return id == "watch" or _room_for(id) != null
	city.build(city_area, at_door)
	city.enter_door.connect(_on_city_door)
	city.fight_requested.connect(_city_fight)
	city.travel.connect(func(to_area: String):
		# Straight to a district you've walked through before.
		var mid: Vector2i = load("res://scripts/districts.gd").centre(to_area)
		city_area = to_area
		_open_city("cell:%d,%d" % [mid.x, mid.y]))
	city.area_changed.connect(func(to_area: String): city_area = to_area)
	city.cross.connect(func(to_area: String, cell: Vector2i, goal):
		# Walked off the edge of this district's ground: carry on in the next.
		city_area = to_area
		_open_city("cell:%d,%d" % [cell.x, cell.y])
		if city != null and city.camera != null:
			city.camera.reset_smoothing()
		if goal != null and city != null:
			city.walk_to(goal)
			var far = load("res://scripts/districts.gd").spot_anywhere(city.to_cell(goal), 3)
			if far != null and not city._same_piece(city._near_walkable(city.to_cell(city.player.position)), far):
				city.beyond = goal)
	city.leave_city.connect(func():
		city.queue_free()
		city = null
		city_door = ""
		_show_title())
	if show_loading:
		# City exposes only its ready flag, so the hourglass cycles until built.
		while not city.built:
			await get_tree().process_frame
		loading_screen.set_progress(1.0)
		while loading_screen.remaining_ms() > 0:
			await get_tree().process_frame
		loading_screen.hide()
		loading_screen.set_process_input(false)
		loading_screen.queue_free()
		loading_screen = null
		city.set_process(true)


func _city_fight(kind: String) -> void:
	## A street incident turned into a fight: fight, then back to the same spot.
	city.visible = false
	city.set_process(false)
	city.ui.visible = false
	if city.light_rect != null:
		city.light_rect.visible = false   # the night layer would otherwise sit over the fight
	Audio.scene("pursuit")
	var layer := CanvasLayer.new()
	add_child(layer)
	var fight = BattleScreen.new()
	fight.logic = {"thief": Logic.incident_thief, "brawl": Logic.incident_brawl, "lookout": Logic.bridge_lookout, "hobb": Logic.bridge_hobb}[kind].call()
	if city.case_fight != null:
		# The end of a case: same scrap, their name and their story.
		var cf: Dictionary = city.case_fight["f"]["fight"]
		for act in fight.logic.actors:
			if act["team"] == "foe":
				act["name"] = str(cf.get("name", act["name"]))
		fight.logic.scene["intro"] = str(cf.get("intro", fight.logic.scene["intro"]))
		if cf.has("sheet"):
			for foe in fight.logic.scene["foes"]:
				foe["sheet"] = "res://assets/cast/combat/%s.webp" % str(cf["sheet"])
				if cf.has("scale"):
					foe["scale"] = float(cf["scale"])     # a lad is smaller than a grown man (play test, 13 Dec)
		var res: Dictionary = fight.logic.scene["results"]
		res["won"] = cf.get("won", res["won"])
		for k in ["escaped", "fled", "lost"]:
			res[k] = cf.get("lost", res[k])
	fight.logic.equip(Game.partner(), Game.rank_level())
	for line in load("res://scripts/wares.gd").apply_to_fight(Game, fight.logic):
		fight.logic.scene["intro"] = str(fight.logic.scene["intro"]) + "  " + line
	fight.story = true
	layer.add_child(fight)
	fight.finished.connect(func(result: String):
		layer.queue_free()
		if result == "again":
			_city_fight(kind)
			return
		city.visible = true
		city.set_process(true)
		city.ui.visible = true
		city.camera.make_current()
		Audio.scene("patrol")
		city.after_fight(kind, result))


func _on_city_door(id: String, door_name: String) -> void:
	if id.begins_with("exit:"):
		# Walk on into the next part of the city.
		var from := city_area
		city_area = id.substr(5)
		_open_city("exit:" + from)
		return
	var inside = _room_for(id)
	if id == "watch" or inside != null:
		city_door = id
		city.queue_free()
		city = null
		Audio.play("door-open")
		if id == "watch":
			_open_duty()
		else:
			var room_data: Dictionary = inside
			if SHARED_ROOMS.has(id) or landmark_rooms.has(id):
				room_data["name"] = door_name
			room_data["door"] = id
			_open_room(room_data)
		return
	load("res://scripts/footnotes.gd").show(_city_ui(), door_name + " is shut for now.", null)


func _city_ui() -> Control:
	return city.ui.get_child(0)


func _save_failed() -> void:
	## #401: say so, on top of everything, and keep playing; the next save tries again.
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var l := Label.new()
	l.text = "Couldn't save just now. Your last save is safe; the game will try again shortly."
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", Color("ffe0a0"))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 6)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	l.offset_top = 110
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(l)
	get_tree().create_timer(5.0).timeout.connect(layer.queue_free)
