extends SceneTree

const Depth = preload("res://scripts/street_house_depth.gd")
var failures := 0


func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		failures += 1


func find_sprite(area: String, suffix: String) -> Dictionary:
	var city: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-%s.json" % area))
	for s in city.sprites:
		if str(s.tex).ends_with(suffix):
			return s
	return {}


func _or_fixture(found: Dictionary, fixture: Dictionary) -> Dictionary:
	return found if not found.is_empty() else fixture


func previous(s: Dictionary) -> float:
	var dst: Array = s.dst
	return dst[1] + dst[3] - dst[2] / 4.0


func depth(s: Dictionary) -> float:
	return Depth.sort_y(s.tex, s.dst)


func _initialize() -> void:
	await process_frame
	var ramkin := find_sprite("d07", "/ramkin-house.webp")
	# The cream house and the shop were later taken off the street because
	# they hid Ramkin House and the Bandstand. Their records from the map are
	# kept here so the sorting rule is still tested with the real art.
	var cottage := _or_fixture(find_sprite("d07", "/u-16541cc20c0f.webp"), {"tex": "res://assets/city/d07/u-16541cc20c0f.webp", "src": [0, 0, 381, 416], "dst": [1556.7120825667787, 1764.0247687035626, 343.15373763183646, 374.67704686310753], "flat": false, "order": 52})
	var other_copy := _or_fixture(find_sprite("northwest", "/u-16541cc20c0f.webp"), {"tex": "res://assets/city/northwest/u-16541cc20c0f.webp", "src": [0, 0, 381, 416], "dst": [1556.7120825667787, 1764.0247687035626, 343.15373763183646, 374.67704686310753], "flat": false, "order": 82})
	var bandstand := find_sprite("d07", "/hide-park-bandstand.webp")
	var shop := _or_fixture(find_sprite("d07", "/u-9d3da000c3c3.webp"), {"tex": "res://assets/city/d07/u-9d3da000c3c3.webp", "src": [0, 0, 400, 420], "dst": [1697.6439999999998, 2028.324, 400, 420], "flat": false, "order": 55, "glow": "res://assets/city/lights/u-9d3da000c3c3-lights.webp"})
	var roof := find_sprite("northwest", "/canvas-6b69f247a22b.webp")
	var roof_wall := find_sprite("northwest", "/canvas-502ada29e93b.webp")
	var ground := find_sprite("northwest", "/canvas-0a95cb3b69f2.webp")
	check(not ramkin.is_empty() and not cottage.is_empty() and not other_copy.is_empty() and not bandstand.is_empty() and not shop.is_empty() and not roof.is_empty() and not roof_wall.is_empty() and not ground.is_empty(), "the repro houses and landmarks are found")
	if failures:
		quit(failures)
		return
	check(previous(cottage) > previous(ramkin), "old padded canvas put the cream house in front of Ramkin House")
	check(depth(cottage) < depth(ramkin) - 15.0, "the cream house now sorts behind the nearer Ramkin frontage")
	check(is_equal_approx(depth(cottage), depth(other_copy)), "crossing the district join does not change its depth")
	check(is_equal_approx(depth(ramkin), previous(ramkin)), "hand-positioned landmarks retain their anchors")
	check(depth(shop) < depth(bandstand) and is_equal_approx(depth(bandstand), previous(bandstand)), "the shop behind the Bandstand does not obscure it")
	check(is_equal_approx(Depth.sort_y("res://not-a-house.webp", [10, 20, 40, 60]), 70.0), "unregistered assets retain legacy depth")
	# Run the production renderer path, using the real PNG/WebP textures
	# without requiring a full editor import in this focused test.
	var city_script = load("res://scripts/city.gd")
	var city = city_script.new()
	city.actors = Node2D.new()
	city.actors.y_sort_enabled = true
	city.add_child(city.actors)
	root.add_child(city)
	city.set_process(false)
	city.set_physics_process(false)
	check(roof.flat and Depth.is_raised_roof(roof.tex) and depth(roof) > depth(roof_wall), "the mislabeled Sailmaker-neighbour roof is drawn above its walls")
	check(ground.flat and not Depth.is_raised_roof(ground.tex), "real flat artwork remains below the street")
	var test_textures := {}
	for s in [ramkin, cottage, shop, bandstand, roof, ground]:
		for path in [s.tex, s.get("glow", "")]:
			if not path.is_empty() and not test_textures.has(path):
				var im := Image.new()
				im.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))
				check(not im.is_empty(), "production texture exists: " + str(path))
				test_textures[path] = ImageTexture.create_from_image(im)
	city._kept["depth-test"] = test_textures
	var rec := {"keys": []}
	for s in [ramkin, cottage, shop, bandstand, roof, ground]:
		city._add_sprite("depth-test", s, rec)
	var lit_holder: Node2D = city.actors.get_child(0)
	var cottage_holder: Node2D = city.actors.get_child(1)
	check(is_equal_approx(cottage_holder.position.y, depth(cottage)), "production _add_sprite uses the measured house depth")
	check(lit_holder.get_child_count() == 2 and city.window_glows.size() >= 2, "lamplight and facade stay on the same holder")
	check(city.tall[1][1] == cottage_holder, "player occlusion uses the same corrected holder")
	city._add_sprite("depth-test", other_copy, rec)
	check(city.actors.get_child_count() == 5 and is_equal_approx(city.actors.get_child(4).position.y, depth(roof)), "production renderer raises only the roof")
	check(city.get_child(1).z_index == -50, "production renderer keeps the real ground below actors")
	check(city.actors.get_child_count() == 5, "district aliases do not create a second house node")
	city._kept.erase("depth-test")
	city.free()
	quit(failures)
