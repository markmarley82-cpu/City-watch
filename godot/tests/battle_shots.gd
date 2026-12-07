extends SceneTree
## Plays the lookout fight on screen with a scripted player and saves screenshots
## (needs a display; set SHOTS_DIR). Also catches script errors in battle.gd.

func _initialize() -> void:
	await process_frame
	root.get_node("Game").save_path = "user://test-save.json"
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	_save("title2")
	# Something from the shops in your pockets, to be eaten when you choose.
	root.get_node("Game").state["kit"] = {"pie": 2, "curry": 1, "pint": 1}
	main._open_battle()
	for i in 30: await process_frame
	var fight = _find_fight(main)
	fight.logic.rng.seed = 7
	_save("fight-start")
	fight._open_skills()
	for i in 5: await process_frame
	_save("fight-skills")
	fight._on_attack()
	await _until(fight)
	_save("fight-turn2")
	fight._on_skill("bash")
	await _until(fight)
	fight.logic.get_actor("you")["hp"] = 12
	fight._refresh()
	fight._open_items()
	for i in 5: await process_frame
	_save("fight-items")
	fight._on_item("curry")
	await _until(fight)
	print("ate the curry: health now ", fight.logic.get_actor("you")["hp"], ", curries left in the kit ", int(root.get_node("Game").state["kit"].get("curry", 0)), ", pies ", int(root.get_node("Game").state["kit"].get("pie", 0)))
	fight.logic.get_actor("you")["hp"] = 6
	fight._refresh()
	for i in 70: await process_frame
	_save("fight-death")
	fight.logic.get_actor("you")["hp"] = 30
	fight._refresh()
	var steps := 0
	while fight.logic.result == "" and steps < 20:
		steps += 1
		var t: Dictionary = fight.logic.target()
		if fight.logic.arrest_ready(t):
			fight._on_talk()
		elif fight.logic.can_use_skill("smash"):
			fight._on_skill("smash")
		else:
			fight._on_attack()
		await _until(fight)
	for i in 120: await process_frame
	_save("fight-result")
	print("RESULT ", fight.logic.result)
	quit()

func _find_fight(main):
	for c in main.get_children():
		if c is CanvasLayer:
			for d in c.get_children():
				if d.has_method("_show_commands"):
					return d
	return null

func _until(fight) -> void:
	await process_frame
	var n := 0
	while fight.busy and n < 2000:
		n += 1
		await process_frame

func _save(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(OS.get_environment("SHOTS_DIR").path_join(name + ".png"))
