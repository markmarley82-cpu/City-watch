extends SceneTree
## Run against an exported pack: the whole Bridge case on the streets, both ways.
##   PICK=first|last godot --main-pack build/windows/CityWatch.pck --script godot/tests/pack_bridge.gd
var main
var n := 0
var done := {}
var tried_stops := false
func _save(tag: String) -> void:
	for i in 6: await process_frame
	n += 1
	root.get_texture().get_image().save_png("/home/claude/qa/sweep/bridge-%s-%02d-%s.png" % [OS.get_environment("PICK"), n, tag])

func _fight():
	for x in main.get_children():
		if x is CanvasLayer:
			for d in x.get_children():
				if d.has_method("_pick_target"): return d
	return null

func _initialize() -> void:
	await process_frame
	var pick_last := OS.get_environment("PICK") == "last"
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_duty()
	main.duty.signup_name = "Lindsay"
	main.duty._sign()
	for i in 30: await process_frame
	var stuck := 0
	for step in 60:
		var c = main.city
		if c == null: print("NO CITY at step ", step); break
		if not c.bridge.in_progress(): break
		c.since_incident = -1e9
		c.skip_talk()
		for i in 4: await process_frame
		if main.city != c: continue
		var f = _fight()
		if f != null:
			await _save("fight")
			f.finished.emit("won")
			for i in 20: await process_frame
			continue
		if OS.get_environment("PICK") == "proof" and not done.has("tally") and c.bridge.page()["actions"].any(func(x): return x[0] == "tally"):
			c.walk_to(c.to_world(c.bridge.STOPS["clerk"]))
			for i in 3000:
				await process_frame
				if main.city != c or c.route.is_empty(): break
			if main.city != c: continue
		elif OS.get_environment("PICK") == "proof" and done.has("tally") and c.to_cell(c.player.position).distance_to(c.bridge.STOPS["bridge"]) > 3 and not c.bridge.page()["actions"].any(func(x): return x[0].begins_with("file")):
			c.walk_to(c.to_world(c.bridge.STOPS["bridge"]))
			for i in 3000:
				await process_frame
				if main.city != c or c.route.is_empty(): break
			if main.city != c: continue
		var acts: Array = c.bridge.actions_at(c.to_cell(c.player.position)).filter(func(a): return a[0] != "alarm")
		if acts.is_empty():
			if not c.marker.visible:
				print("STUCK: no marker, no action. stage=", game.state["bridge"].get("stage"), " page=", c.bridge.page()["actions"]); break
			if c.panel != null: c.panel.visible = false
			c.walk_to(c.marker.position)
			for i in 3000:
				await process_frame
				if main.city != c or c.route.is_empty(): break
			if main.city != c: continue
			stuck += 1
			if stuck > 3: print("STUCK walking to marker at ", c.to_cell(c.marker.position), " from ", c.to_cell(c.player.position), " label ", c.task_label.text); break
			continue
		stuck = 0
		var a: Array = acts[-1] if pick_last else acts[0]
		if OS.get_environment("PICK") == "proof":
			for want in ["tally", "observe", "collector", "order", "confront", "arrest", "repay", "file-proved"]:
				var hit: Array = acts.filter(func(x): return x[0] == want)
				if not hit.is_empty() and not done.has(want):
					a = hit[0]
					done[want] = true
					break
		c.skip_talk()
		await _save("at-" + str(a[0]))
		print("step ", step, " [", c.task_label.text, "] do ", a[0], "  figs ", c.case_figs.keys())
		var walked_to := false
		if acts.size() >= 2:
			# Several things to do: one small numbered box. Click the one wanted.
			for i in 6: await process_frame
			var box = c.spot_choice.get("box")
			if box != null:
				for btn in box.find_children("*", "Button", true, false):
					var n := int(str(btn.text).split(" ")[0]) - 1
					if n >= 0 and n < c.spot_choice["targets"].size() and c.spot_choice["targets"][n]["id"] == a[0]:
						var before: String = str(game.state["bridge"])
						btn.pressed.emit()
						for i in 30: await process_frame
						walked_to = str(game.state["bridge"]) != before or _fight() != null
						print("   picked '", a[0], "' from the box of ", box.find_children("*", "Button", true, false).size(), ": ", "done" if walked_to else "NOT TAKEN")
						break
		if not walked_to:
			c._case_act(a[0])
		for i in 20: await process_frame
		if main.city != null: main.city.skip_talk()
		if _fight() == null and main.city != null and main.city.panel != null and main.city.panel.visible:
			await _save("after-" + str(a[0]))
			main.city.panel.visible = false
	print("END status=", game.state["bridge"]["status"], " merit=", game.merit(), " rank=", game.rank_name())
	game.reset()
	quit()
