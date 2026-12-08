extends SceneTree
## The papers come from the street sellers: one is always about, a coin buys them, no coin no paper.
func _initialize() -> void:
	await process_frame
	var Game = root.get_node("Game")
	Game.save_path = "user://test-save.json"
	Game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	Game.state["recruit"] = {"name": "L", "look": "human"}
	Game.state["bridge"] = {"status": "filed", "stage": "filed", "outcome": "x"}
	main.city_area = load("res://scripts/districts.gd").best_for(Vector2i(126, 134), "")
	main._open_city("cell:126,134")
	for i in 120: await process_frame
	var city = main.city
	city.since_incident = -1e9
	var fails := 0
	var game_inq = null
	var sellers: Array = city.people.filter(func(p): return p["info"].has("papers"))
	print("sellers on the street: ", sellers.size())
	var kinds := {}
	for x in sellers: kinds[x["info"]["papers"]] = x
	if not kinds.has("times") or not kinds.has("inquirer"):
		fails += 1; print("FAIL not one seller of each paper: ", kinds.keys())
	else:
		sellers = [kinds["times"]]
		game_inq = kinds["inquirer"]
	if sellers.is_empty():
		print("FAIL no seller"); quit(1); return
	Game.state["coins"] = 0
	city._talk(sellers[0])
	await process_frame
	if city.paper_sheet != null: fails += 1; print("FAIL paper with no coin")
	Game.state["coins"] = 3
	city._talk(sellers[0])
	for i in 5: await process_frame
	if city.paper_sheet == null or Game.coins() != 2: fails += 1; print("FAIL no paper for a coin")
	else:
		if city.paper_sheet.paper != "times" or city.paper_sheet.only != "times": fails += 1; print("FAIL not the Times alone")
		if not city._busy(): fails += 1; print("FAIL streets not waiting")
		if OS.get_environment("SHOTS_DIR") != "":
			for i in 20: await process_frame
			root.get_texture().get_image().save_png(OS.get_environment("SHOTS_DIR") + "/paper.png")
		city.paper_sheet.closed.emit()
		for i in 3: await process_frame
		if city.paper_sheet != null or city._busy(): fails += 1; print("FAIL paper did not close")
	if game_inq != null:
		Game.state["coins"] = 1
		city._talk(game_inq)
		for i in 5: await process_frame
		if city.paper_sheet == null or city.paper_sheet.only != "inquirer" or city.paper_sheet.paper != "inquirer": fails += 1; print("FAIL the Inquirer seller did not hand over the Inquirer alone")
		else:
			print("sellers: ", sellers[0]["info"]["name"], " (Times), ", game_inq["info"]["name"], " (Inquirer)")
			city.paper_sheet.closed.emit()
			for i in 3: await process_frame
	print("menu has papers: ", FileAccess.get_file_as_string("res://scripts/main.gd").contains("Read the morning papers"))
	print("FAILS ", fails)
	quit(fails)
