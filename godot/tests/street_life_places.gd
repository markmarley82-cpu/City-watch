extends SceneTree
## godot --headless --path godot --script res://tests/street_life_places.gd
const KINDS := ["chimney-smoke", "chimney-smoke-thick", "cat-on-wall", "washing-line",
	"hide-park-duck", "rat-drain-peek", "shop-sign"]
var fails := 0


func check(ok: bool, label: String) -> void:
	if not ok:
		fails += 1
		push_error(label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var game = root.get_node("Game")
	game.save_path = "user://street-life-headless.json"
	game.reset()
	game.state["recruit"] = {"name": "Street life audit", "look": "human"}
	var all_seen := {}
	for name in KINDS:
		all_seen[name] = 0
	for config in [["shades", "bakery"], ["hidepark", "landmark:hide-park-boathouse"]]:
		var city = load("res://scripts/city.gd").new()
		root.add_child(city)
		city.build(config[0], config[1])
		check(city.built and city.area == config[0], "Actual city build: %s" % config[0])
		var life = city.street_life
		check(life != null and not life.place_buckets.is_empty(), "Placement data loaded at build")
		var walk_count: int = city.walkable.size()
		var door_pixels := []
		for door in city.doors:
			for c in [door["cell"], door.get("door", door["cell"])]:
				door_pixels.append(city.to_world(Vector2i(c[0], c[1])))
		# Count unique placements that can actually activate near this
		# district, sampling real walkable points within loaded street parts.
		var seen := {}
		for c in city.walkable:
			if (c.x + 2*c.y) % 27 != 0:
				continue
			var p: Vector2 = city.to_world(c)
			life._refresh_places(p)
			for id in life.placed:
				if seen.has(id):
					continue
				var holder: Node2D = life.placed[id]
				var at: Vector2 = holder.get_meta("street_life_origin")
				var kind: String = holder.get_meta("street_life_kind")
				check(p.distance_to(at) <= 1500.0, "Prop stays within the active radius")
				check(holder.get_parent() == city.actors, "Prop uses normal street depth sorting")
				check(not holder is CollisionObject2D, "Decorative prop has no collision")
				check(kind != "hide-park-duck" or config[0] == "hidepark", "Ducks restricted to Hide Park")
				for dp in door_pixels:
					check(not (absf(at.x-dp.x)<22.0 and absf(at.y-dp.y)<22.0), "Door and stand stay clear")
				seen[id] = kind
			await process_frame
		var tally := {}
		for name in KINDS:
			tally[name] = 0
		for kind in seen.values():
			tally[kind] += 1
			all_seen[kind] += 1
		print(config[0], " visible: ", tally)
		life._refresh_places(Vector2(1000000, 1000000))
		check(life.placed.is_empty(), "Leaving the active radius removes props")
		check(city.walkable.size() == walk_count, "Decorations never change the walk grid")
		city.queue_free()
		await process_frame
	for name in KINDS:
		check(all_seen[name] > 0, "At least one active placement for %s across the two districts" % name)
	print("FAILS ", fails)
	quit(fails)
