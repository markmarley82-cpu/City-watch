extends SceneTree
## Street incidents are played with your feet: no list of choices anywhere.
var fails := 0
var main
var game
func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok: fails += 1

func _walk(to: Vector2, frames := 1500, run := false) -> void:
	var c = main.city
	if run: Input.action_press("run")
	c.walk_to(to)
	for i in frames:
		await process_frame
		if c.route.is_empty() or c.talking(): break
	if run: Input.action_release("run")
	for i in 8: await process_frame

func _start(type: String) -> void:
	var c = main.city
	c.skip_talk()
	c._incident_lapse()
	for w in c.walkers: if is_instance_valid(w["node"]): w["node"].queue_free()
	c.walkers.clear()
	c.since_incident = -1e9
	for i in 4: await process_frame
	game.state["incidents"]["active"] = {"type": type, "stage": "open"}
	c.show_incident()
	for i in 6: await process_frame

func _arrive() -> void:
	## Walk to the scene, hear the first line, and be left to it.
	var c = main.city
	await _walk(c.to_world(c.incident_spot))
	c.skip_talk()
	for i in 6: await process_frame

func _no_menu() -> bool:
	var c = main.city
	return (c.panel == null or not c.panel.visible) and (c.action_bar == null or not c.action_bar.visible)

func _done(how: String) -> bool:
	var log: Array = game.state["incidents"]["log"]
	return game.state["incidents"]["active"] == null and not log.is_empty() and str(log[log.size() - 1]["how"]) == how

func _initialize() -> void:
	await process_frame
	game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main.city_area = "watch-square"
	main._open_city("watch")
	for i in 30: await process_frame
	var c = main.city
	c.incidents = load("res://scripts/incidents.gd").new(game)
	game.state["incidents"] = {"done": 4, "merit": 0, "active": null, "log": [], "walks": 9}
	var fought := []
	c.fight_requested.disconnect(main._city_fight)
	c.fight_requested.connect(func(k): fought.append(k))
	var dir := OS.get_environment("SHOTS_DIR")

	if OS.get_environment("ONLY") == "lost":
		pass
	# Hawker: he edges away. Catch him up and it is his licence; let him go and he has moved on.
	await _start("hawker")
	_check(c.incident_stage == "far" and _no_menu() and not c._on_screen(c.to_world(c.incident_spot), 0.0), "hawker: up the street, out of view, no menu")
	await _arrive()
	_check(c.incident_stage == "play" and _no_menu(), "hawker: after his line you are left to it, no menu")
	var man = c.incident_figs[0]
	for i in 240:
		await process_frame
		if i % 5 == 0: c.walk_to(man.position)
		if game.state["incidents"]["active"] == null: break
	_check(_done("licence"), "hawker: caught up with him, licence checked")
	c.skip_talk()
	await _start("hawker")
	await _arrive()
	for i in 900:
		await process_frame
		if game.state["incidents"]["active"] == null: break
	var lg0: Array = game.state["incidents"]["log"]
	_check(_done("moveon"), "hawker: stood and watched, and he moved along (active " + str(game.state["incidents"]["active"]) + " last " + str(lg0[lg0.size() - 1]["how"]) + " stage " + c.incident_stage + " play " + str(c.incident_play.get("mode", "-")) + " talking " + str(c.talking()) + ")")

	# Cart: two things to walk up to, each with a few words over it.
	await _start("cart")
	await _arrive()
	_check(c.incident_tags.size() == 2 and _no_menu(), "cart: two labelled things in the street, no menu")
	if dir != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "/incident-cart.png")
	var cart = c.incident_figs.filter(func(x): return x.get_meta("prop", false))[0]
	await _walk(cart.position)
	for i in 40: await process_frame
	var lg: Array = game.state["incidents"]["log"]
	_check(_done("push"), "cart: walked to the cart and pushed it clear (got " + (str(lg[lg.size() - 1]["how"]) if game.state["incidents"]["active"] == null else "nothing, " + str(int(cart.position.distance_to(c.player.position))) + " px off") + ")")

	# Lost child: he follows you, and you take him to his mam.
	await _start("lost")
	print("  lost started: child ", c.lost_child != null, " spot ", c.incident_spot, " stage ", c.incident_stage, " active ", game.state["incidents"]["active"])
	await _arrive()
	print("  lost arrived: child ", c.lost_child != null, " play ", c.incident_play, " stage ", c.incident_stage, " active ", game.state["incidents"]["active"])
	_check(c.incident_play.get("mode", "") == "follow" and c.lost_mum != null, "lost child: his mam is somewhere up the street")
	var mum_at: Vector2 = c.lost_mum.position
	var child = c.lost_child
	await _walk(mum_at)
	for i in 120:
		await process_frame
		if game.state["incidents"]["active"] == null: break
	print("   child ", int(child.position.distance_to(c.player.position)) if is_instance_valid(child) else -1, " px from you; you ", int(c.player.position.distance_to(mum_at)), " px from mum; mode ", c.incident_play.get("mode", "-"), " route ", (c.incident_play.get("route", []) as Array).size(), " stage ", c.incident_stage, " talking ", c.talking(), " active ", game.state["incidents"]["active"])
	_check(_done("shawl"), "lost child: led him to her")
	_check(is_instance_valid(child) and child.position.distance_to(mum_at) < 220.0, "lost child: he came with you")

	# Brawl: walk in and you talk; run in and it is a fight.
	await _start("brawl")
	await _walk(c.to_world(c.incident_spot))
	_check(_done("talk") and fought.is_empty(), "brawl: walked in, talked them down")
	await _start("brawl")
	await _walk(c.to_world(c.incident_spot), 1500, true)
	_check(fought == ["brawl"], "brawl: ran in, and it is a scrap " + str(fought))
	c.after_fight("brawl", "won")
	fought.clear()

	# Barrel: stand in its way.
	await _start("barrel")
	var barrel = c.incident_figs.filter(func(x): return x.get_meta("prop", false))[0]
	c.walk_to(c.to_world(c.incident_spot))
	for i in 1500:
		await process_frame
		if game.state["incidents"]["active"] == null: break
		if c.incident_stage == "play" and i % 5 == 0: c.walk_to(barrel.position)
	_check(_done("stopit"), "barrel: stood in its way and stopped it")

	# Goose: walk behind her to market.
	await _start("goose")
	await _arrive()
	var goose = c.incident_figs[0]
	var g0: Vector2 = goose.position
	for i in 1800:
		await process_frame
		if game.state["incidents"]["active"] == null: break
		if i % 10 == 0 and is_instance_valid(goose) and goose.position.distance_to(c.player.position) > 110.0: c.walk_to(goose.position)
	_check(_done("herd"), "goose: driven to market on foot")

	# Pickpocket: still a chase.
	await _start("pickpocket")
	await _arrive()
	_check(c.job.get("kind", "") == "chase", "pickpocket: he bolts and it is a chase")

	print("FAILS ", fails)
	game.reset()
	quit()
