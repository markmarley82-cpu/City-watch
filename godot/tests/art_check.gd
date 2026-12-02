extends SceneTree
func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	var News = load("res://scripts/news.gd")
	var Logic = load("res://scripts/battle_logic.gd")
	print("yard ", Logic.bridge_lookout().scene["backdrop"])
	var seen := {}
	for c in game.all_cases():
		var pic: String = News.case_picture(str(c["title"]))
		seen[pic] = seen.get(pic, []) + [c["title"]]
	for k in seen: print(k, " <- ", seen[k])
	quit()
