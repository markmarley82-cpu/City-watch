extends SceneTree
## Plays the bridge lookout fight many times with a sensible player and a button-masher.
## Run: godot --headless --script res://tests/battle.gd

const Logic := preload("res://scripts/battle_logic.gd")

func _initialize() -> void:
	for style in ["sensible", "attack only", "random"]:
		var tally := {}
		var rounds := 0
		for i in 1000:
			var b = Logic.bridge_lookout(i)
			var steps := 0
			while b.result == "" and steps < 200:
				steps += 1
				if b.is_players_turn():
					_player(b, style)
				else:
					b.ai_turn()
			tally[b.result] = tally.get(b.result, 0) + 1
			rounds += b.round_no
		print(style, ": ", tally, "  average rounds ", rounds / 1000.0)
	quit()

func _player(b, style: String) -> void:
	var t: Dictionary = b.target()
	var you: Dictionary = b.get_actor("you")
	if style == "attack only":
		b.player_attack()
		return
	if style == "random":
		var pick: int = b.rng.randi() % 5
		match pick:
			0: b.player_attack()
			1:
				var k: String = ["smash", "bash", "guard"][b.rng.randi() % 3]
				if b.can_use_skill(k): b.player_skill(k)
				else: b.player_attack()
			2:
				if b.can_use_item("sausage") == "": b.player_item("sausage")
				else: b.player_attack()
			3: b.player_talk()
			4: b.player_attack()
		return
	if b.arrest_ready(t): b.player_talk()
	elif you["hp"] <= 10 and b.can_use_item("bandage") == "": b.player_item("bandage")
	elif b.can_use_skill("smash"): b.player_skill("smash")
	elif you["sta"] < 5: b.player_skill("guard")
	else: b.player_attack()
