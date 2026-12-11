extends SceneTree
## A room by day and by night: by day it should look as painted; at night, lamplit and warmer.
var fails := 0
func _warmth(img: Image) -> float:
	var s := 0.0
	var n := 0
	for y in range(0, img.get_height(), 8):
		for x in range(0, img.get_width(), 8):
			var c := img.get_pixel(x, y)
			if c.r + c.g + c.b > 0.12:
				s += (c.r - c.b) * 255.0
				n += 1
	return s / maxf(1.0, n)

func _initialize() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://test-save.json"
	game.reset()
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	var ids := OS.get_environment("ROOMS").split(",") if OS.get_environment("ROOMS") != "" else PackedStringArray(["lm-florist", "lm-music-shop", "lm-gimlets"])
	for rid in ids:
		var painted: Image = (load("res://assets/rooms/%s.webp" % rid) as Texture2D).get_image()
		painted.decompress()
		painted.resize(480, int(480.0 * painted.get_height() / painted.get_width()))
		var res := {}
		for when in [["noon", 720.0], ["night", 1380.0]]:
			game.state["clock"] = when[1]
			for r in main.rooms:
				if r["id"] == rid: main._open_room(r)
			for i in 40: await process_frame
			await RenderingServer.frame_post_draw
			var img: Image = root.get_texture().get_image()
			img.save_png(OS.get_environment("SHOTS_DIR") + "/%s-%s.png" % [rid, when[0]])
			img.resize(480, 270)
			res[when[0]] = _warmth(img)
			main.room.exited.emit()
			for i in 5: await process_frame
		var p := _warmth(painted)
		# A room with its own night painting is lit by that painting: no extra orange on top, so not warmer.
		var own_night := false
		for r in main.rooms:
			if r["id"] == rid and r.has("night"): own_night = true
		var ok: bool = absf(res["noon"] - p) < 8.0 and (res["night"] < res["noon"] + 5.0 if own_night else res["night"] > res["noon"] + 5.0)
		if not ok: fails += 1
		print("%s: painted %.1f, on screen at noon %.1f, at night %.1f  -> %s" % [rid, p, res["noon"], res["night"], "OK" if ok else "WRONG"])
	print("ROOM LIGHT ", "PASS" if fails == 0 else "FAIL")
	game.reset()
	quit(fails)
