extends SceneTree
## Plays the bridge lookout fight many times with a sensible player and a button-masher.
## Run: godot --headless --script res://tests/battle.gd

const Logic := preload("res://scripts/battle_logic.gd")

func _initialize() -> void:
	for fight in ["lookout", "hobb", "thief", "brawl"]:
		for style in ["sensible", "counters", "attack only", "random"]:
			_run(fight, style, "nobby", 0)
	# Each partner, as a corporal, in the hardest fight.
	for p in ["nobby", "carrot", "angua", "detritus", "cheery"]:
		_run("hobb", "attack only", p, 3)
		_run("hobb", "counters", p, 3)
	quit()


func _run(fight: String, style: String, partner: String, lvl: int) -> void:
		var tally := {}
		var rounds := 0
		for i in 1000:
			var b = {"lookout": Logic.bridge_lookout, "hobb": Logic.bridge_hobb, "thief": Logic.incident_thief, "brawl": Logic.incident_brawl}[fight].call(i)
			b.equip(partner, lvl)
			var steps := 0
			while b.result == "" and steps < 200:
				steps += 1
				if b.is_players_turn():
					_player(b, style)
				else:
					b.ai_turn()
			tally[b.result] = tally.get(b.result, 0) + 1
			rounds += b.round_no
		print(fight, " / ", style, " / ", partner, " L", lvl, ": ", tally, "  average rounds ", rounds / 1000.0)

func _player(b, style: String) -> void:
	var t: Dictionary = b.target()
	var you: Dictionary = b.get_actor("you")
	if style == "counters":
		# Answers what the foe is about to do.
		if b.arrest_ready(t):
			b.player_talk(t["id"]); return
		if b.round_no >= 2 and b.can_use_special():
			b.partner_special(t["id"]); return
		var want := ""
		if not t["stunned"] and not t["floored"]:
			want = {"heavy": "guard", "grab": "bash", "bolt": "trip", "winded": "smash"}.get(t["intent"], "")
		if want != "" and b.can_use_skill(want):
			b.player_skill(want, t["id"]); return
		if you["sta"] < 5:
			b.player_skill("guard"); return
		b.player_attack(t["id"]); return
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
				else: b.player_attack(t["id"])
			2:
				if b.can_use_item("sausage") == "": b.player_item("sausage")
				else: b.player_attack(t["id"])
			3: b.player_talk()
			4: b.player_attack()
		return
	for f in b.foes():
		if b.arrest_ready(f):
			b.player_talk(f["id"])
			return
	var weakest: Dictionary = b.foes()[0]
	for f in b.foes():
		if f["hp"] < weakest["hp"]: weakest = f
	t = weakest
	if false: pass
	elif you["hp"] <= 10 and b.can_use_item("bandage") == "": b.player_item("bandage")
	elif b.can_use_skill("smash"): b.player_skill("smash", t["id"])
	elif you["sta"] < 5: b.player_skill("guard")
	else: b.player_attack(t["id"])
