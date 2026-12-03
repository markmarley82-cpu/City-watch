extends SceneTree
## Tells and counters on screen: the tag over the foe, the hint, the skill list, a counter landing.
func _fight(main):
	for x in main.get_children():
		if x is CanvasLayer:
			for d in x.get_children():
				if d.has_method("_pick_target"): return d
	return null

func _save(n: String) -> void:
	for i in 4: await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR").path_join("counter-" + n + ".png"))

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	game.state["recruit"] = {"name": "L", "look": "human"}
	game.state["merit"] = 25
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	main._open_battle()
	for i in 30: await process_frame
	var fight = _fight(main)
	fight.logic.rng.seed = 11
	fight._on_attack()
	for i in 900:
		await process_frame
		if not fight.busy and i > 40: break
	print("tell: ", fight.logic.target()["intent"], " tag: ", fight.logic.intent_tag(fight.logic.target()["id"]), " hint: ", fight.logic.hint())
	await _save("1-tell")
	fight._open_skills()
	await _save("2-skills")
	fight._on_skill("guard")
	var caught := false
	for i in 900:
		await process_frame
		if not caught and fight.message.text.contains("wide open"):
			caught = true
			for k in 8: await process_frame
			await _save("3-counter")
		if not fight.busy and i > 40: break
	print("counter shown: ", caught, "  you ", fight.logic.get_actor("you")["hp"], " foe ", fight.logic.target().get("hp"))
	game.reset()
	quit()
