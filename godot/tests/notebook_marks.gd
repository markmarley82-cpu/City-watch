extends SceneTree
## The notebook's bookmarks: tucked into the top of the pages, readable, clickable with the mouse, the
## one in use standing prouder without moving the rest; and the book's wear picked by rank.
var fails := 0
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _click(at: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		root.push_input(ev, true)
		await process_frame
	await process_frame

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color("2a4a3a")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(holder)
	var NB = load("res://scripts/notebook.gd")
	var book: Control = NB.open(holder, game, null, "Cases")
	for i in 8: await process_frame
	var view: Vector2 = holder.get_viewport_rect().size
	var win: Vector2 = Vector2(DisplayServer.window_get_size())
	print("     window %dx%d, game view %dx%d" % [int(win.x), int(win.y), int(view.x), int(view.y)])
	_check(book.tab_buttons.size() == 7 and book.tab_buttons.keys() == NB.TABS, "seven bookmarks, in the same order: " + ", ".join(book.tab_buttons.keys()))
	var edge: Control = book.find_child("page-edge", true, false)
	var page_top: float = edge.get_global_rect().position.y + (106.0 - NB.EDGE_BOX.position.y) * NB.SCALE
	var rest_x := {}
	for t in book.tab_buttons: rest_x[t] = book.tab_buttons[t].global_position.x
	var strap: Control = book.find_children("*", "TextureButton", true, false)[0]
	var all_ok := true
	for t in NB.TABS:
		# Click it with the mouse, in the part of it you can see.
		var b: Button = book.tab_buttons[t]
		var r: Rect2 = b.get_global_rect()
		await _click(Vector2(r.get_center().x, (r.position.y + page_top) / 2.0))
		for i in 3: await process_frame
		var ok_tab: bool = book.tab == t
		var tops: Array = NB.TABS.map(func(n): return book.tab_buttons[n].global_position.y)
		var mine: float = b.global_position.y
		var others: Array = NB.TABS.filter(func(n): return n != t).map(func(n): return book.tab_buttons[n].global_position.y)
		var proud: bool = others.all(func(y): return mine < y - 6.0)
		var still: bool = NB.TABS.all(func(n): return absf(book.tab_buttons[n].global_position.x - rest_x[n]) < 0.5)
		var feet: bool = NB.TABS.all(func(n): return book.tab_buttons[n].get_global_rect().end.y > page_top + 4.0)
		var words_fit: bool = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x < b.size.x - 8.0
		var shown: float = (page_top - b.global_position.y) * win.y / view.y
		var clear_of_close: bool = not strap.get_global_rect().intersects(b.get_global_rect())
		var good: bool = ok_tab and proud and still and feet and words_fit and clear_of_close and shown > 30.0
		all_ok = all_ok and good
		print("     %-10s click opens it %s; stands prouder %s; row stays put %s; foot behind the paper %s; words fit %s; clear of Close %s; %d px of it showing" % [t, ok_tab, proud, still, feet, words_fit, clear_of_close, int(shown)])
	_check(all_ok, "all seven: readable, clickable with the mouse, tucked in, the one in use prouder")
	var dir: String = OS.get_environment("SHOTS_DIR")
	if dir != "":
		for t in ["Cases", "Witnesses"]:
			book.show_tab(t)
			for i in 8: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/marks-%s-%d.png" % [dir, t.to_lower(), int(win.y)])
	# Close still closes.
	strap.pressed.emit()
	for i in 4: await process_frame
	_check(not is_instance_valid(book) or book.is_queued_for_deletion(), "the Close strap still closes the notebook")

	# Rank wear: which picture for which rank, and the plain book when there is none.
	var want := {"Recruit": "", "Lance-Constable": "res://assets/ui/book/wear-lance-constable.webp", "Constable": "res://assets/ui/book/wear-constable.webp", "Corporal": "res://assets/ui/book/wear-corporal.webp"}
	var map_ok := true
	for rank in want:
		if NB.wear_path(rank) != want[rank]: map_ok = false
	_check(map_ok, "each rank asks for its own wear picture, and a Recruit for none")
	var ranks: Array = load("res://scripts/partners.gd").RANKS
	_check(ranks.map(func(r): return r["name"]) == want.keys(), "the four ranks in the game are the four mapped: " + ", ".join(ranks.map(func(r): return r["name"])))
	var by_merit := []
	for m in [0, 45, 110, 170]:
		game.state["merit"] = m
		game.save_game()
		game.load_game()
		by_merit.append("%d merit: %s -> %s" % [m, game.rank_name(), NB.wear_path(game.rank_name()).get_file() if NB.wear_path(game.rank_name()) != "" else "plain book"])
	print("     " + "; ".join(by_merit))
	_check(game.rank_name() == "Corporal", "the rank, and so the wear, survives save and reload")
	var probe := Control.new()
	holder.add_child(probe)
	var w = NB.add_wear(probe, game)
	var have: bool = ResourceLoader.exists(NB.wear_path(game.rank_name()))
	_check((w == null) == (not have), "wear art %s: %s" % ["present" if have else "not yet delivered", "drawn over the book, taking no clicks" if have else "the plain book is shown, no error"])
	if w != null:
		_check(w.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the wear takes no clicks")
	# With the art in: each rank's book, photographed, and the wear never in the way of a click or the writing.
	var dir2: String = OS.get_environment("SHOTS_DIR")
	var Compare = load("res://scripts/compare.gd")
	for m in [0, 45, 110, 170]:
		game.state["merit"] = m
		game.state["findings"] = {"permit-147": {"case": "CW-SC-03"}}
		var nb: Control = NB.open(holder, game, null, "Evidence")
		for i in 8: await process_frame
		var wear: Control = nb.find_child("wear", true, false)
		var should: bool = NB.wear_path(game.rank_name()) != "" and ResourceLoader.exists(NB.wear_path(game.rank_name()))
		var under: bool = true
		if wear != null:
			# Drawn straight after the book art, before the page columns: under the writing.
			under = wear.get_index() == 1 and wear.mouse_filter == Control.MOUSE_FILTER_IGNORE
		_check((wear != null) == should and under, "%s: %s" % [game.rank_name(), "wear drawn over the book, under the writing, taking no clicks" if should else "plain book"])
		# The bookmarks still answer the mouse with the wear on.
		var bm: Button = nb.tab_buttons["Timeline"]
		await _click(bm.get_global_rect().position + Vector2(bm.size.x / 2.0, 30))
		for i in 3: await process_frame
		_check(nb.tab == "Timeline", "%s: a bookmark still opens with the mouse" % game.rank_name())
		nb.show_tab("Evidence")
		if dir2 != "":
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/wear-%s-%d.png" % [dir2, str(game.rank_name()).to_lower(), int(win.y)])
		nb.close()
		for i in 3: await process_frame
		var cmp: Control = Compare.open(holder, game, "permit-147")
		for i in 8: await process_frame
		var cw: Control = cmp.find_child("wear", true, false)
		_check((cw != null) == should and cmp.marks.all(func(x): return x.visible) and cmp.note_line.visible, "%s: the permit comparison wears the same book and still shows the saved finding" % game.rank_name())
		if dir2 != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/wear-compare-%s-%d.png" % [dir2, str(game.rank_name()).to_lower(), int(win.y)])
		cmp.close()
		for i in 3: await process_frame
	print("FAILS ", fails)
	game.reset()
	quit(fails)
