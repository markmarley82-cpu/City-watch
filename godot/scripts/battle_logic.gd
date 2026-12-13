extends RefCounted
## Turn-based fight rules, kept apart from the screen so they can be tested.
## Every action returns a list of events for the screen to play, e.g.
## {"type": "hit", "by": "you", "target": "lookout", "amount": 4, "text": "..."}.
##
## Kept from the browser game: Dibbler's sausage is one action, gives back up to
## 20 stamina but costs 10 health, and can't be eaten at 10 health or less.

const SAUSAGE_STAMINA := 20
const SAUSAGE_COST := 10

const SKILLS := {
	"smash": {"name": "Truncheon smash", "stamina": 8, "text": "A big two-handed swing. 6–8 damage."},
	"bash": {"name": "Shoulder barge", "stamina": 5, "text": "2 damage and they lose their next turn."},
	"guard": {"name": "Guard", "stamina": 0, "text": "Brace: halves the next hit, +6 stamina. Against a big swing you take nothing and hit back for free."},
	"trip": {"name": "Trip", "stamina": 3, "text": "1 damage and he's on the floor: the next hit on him does +3. Stops a runner dead."},
	"shove": {"name": "Shove", "stamina": 4, "rank": 1, "text": "2–3 damage. Breaks a grab before it lands. +3 if he's on the floor or off balance."},
	"whistle": {"name": "Blow your whistle", "stamina": 6, "rank": 2, "once": true, "text": "Once a fight: your partner wades in and acts twice, right now."},
}
## What you can ask your partner for, once a fight, in place of your own move.
## Names and ideas follow the browser game's patrol mentors.
const SPECIALS := {
	"nobby": {"name": "Street distraction", "short": "they lose a turn, next hit +3", "target": true, "text": "Nobby does something unspeakable nearby. One of them loses a turn, and your next hit on them does 3 more."},
	"carrot": {"name": "Commanding appeal", "target": true, "text": "Carrot asks him, nicely, to stop. Twice as likely to work as your own talk; if not, Carrot covers you."},
	"angua": {"name": "Intercept", "target": true, "text": "Angua gets round behind him. 2 damage, he loses his turn, and he won't be running anywhere."},
	"detritus": {"name": "Piecemaker warning", "target": false, "text": "Detritus levels the Piecemaker, his converted siege bow. No shot fired: he isn't allowed. Anyone already hurting gives up; the rest freeze for a turn."},
	"cheery": {"name": "Spot an opening", "target": true, "text": "Cheery points out where he's weak. The next hit on him does +3, and she patches you up for 4."},
}
## What a foe is about to do, shown before his turn so you can answer it.
const INTENTS := {
	"swing": {"tag": "", "tell": ""},
	"heavy": {"tag": "Winding up a big swing", "tell": "%s draws his arm right back. This one is going to hurt.", "answer": "Guard now: you'll take nothing and hit back for free."},
	"grab": {"tag": "Going to grab you", "tell": "%s spreads his hands and comes in low, looking for a hold.", "answer": "Hit first with a Shoulder barge or a Shove. A guard won't stop a grab."},
	"bolt": {"tag": "Eyeing the way out", "tell": "%s keeps glancing past you at the open street.", "answer": "Trip him before he runs."},
	"winded": {"tag": "Out of breath", "tell": "%s is bent over, getting his breath back.", "answer": "Hit him hard now: a Truncheon smash does half as much again."},
}
const ITEMS := {
	"sausage": {"name": "Dibbler's sausage", "text": "+20 stamina, but costs 10 health. Not at 10 health or less."},
	"bandage": {"name": "Bandage", "text": "+10 health."},
}
const NEEDS_TARGET := ["attack", "smash", "bash", "trip", "shove", "talk"]

var actors: Array = []          # dictionaries, see _actor()
var order: Array = []           # actor ids in turn order
var turn := 0                   # index into order
var round_no := 1
var items := {"sausage": 2, "bandage": 1}
var wares := {}               # bought food and drink carried in: id -> {name, heal, who, count, text}
var wares_used: Array = []   # what was used up, for the purse to be told
var result := ""                # "", "won", "lost", "escaped", "fled"
var rng := RandomNumberGenerator.new()
var flee_below := 0.25          # a foe that can flee may try below this share of health
var scene := {}                 # how the screen should look: backdrop, sprites, words
var partner_id := "nobby"
var rank := 0                   # your rank level: later moves unlock with it
var whistled := false
var special_used := false
var intents_on := true          # foes show what they are about to do
var partner_info: Dictionary = load("res://scripts/partners.gd").LIST["nobby"]


func _actor(id: String, name: String, team: String, hp: int, stamina: int, hit: Vector2i, can_flee := false) -> Dictionary:
	return {"id": id, "name": name, "team": team, "hp": hp, "max_hp": hp, "sta": stamina, "max_sta": stamina,
		"hit": hit, "guarding": false, "stunned": false, "status": "ok", "can_flee": can_flee,
		"intent": "swing", "floored": false, "acted": 0}


static func _new(seed_value: int) -> RefCounted:
	var b = load("res://scripts/battle_logic.gd").new()
	if seed_value >= 0:
		b.rng.seed = seed_value
	else:
		b.rng.randomize()
	return b


static func bridge_lookout(seed_value := -1) -> RefCounted:
	## The opening's first fight: one lad, easy, to learn the controls by doing.
	var b = _new(seed_value)
	b.actors = [
		b._actor("you", "You", "watch", 30, 30, Vector2i(3, 5)),
		b._actor("lookout", "Lad in a flat cap", "foe", 24, 0, Vector2i(2, 4), true),
		b._actor("partner", "Nobby", "watch", 18, 0, Vector2i(1, 3)),
	]
	b.actors[0]["sta"] = 20
	b.order = ["you", "lookout", "partner"]
	b.scene = {
		"backdrop": backdrop("yard", "shades"),
		"intro": "Cornered in a dead-end yard, the lad in a flat cap squares up to you. Nobby looks for somewhere to stand that isn't near the fighting.",
		"foes": [{"id": "lookout", "sheet": "res://assets/fighters/opening-lookout.webp", "x": 0.68, "y": 0.69, "scale": 0.82}],
		"results": {
			"won": ["Arrested!", "Lad in a flat cap: “All right, all right! I was only watching the carts. A bloke in a carrier's coat paid me a shilling to whistle if the Watch turned up.”", "✎  Noted: someone paid the lookout to watch the carts on Brass Bridge.", "Nobby: “Told you we had him.”"],
			"escaped": ["He got away", "The lad vanishes into the crowd on the far bank, but something fluttered out of his pocket.", "Nobby: “Never mind. His sort always turns up again. Usually somewhere expensive.”"],
			"fled": ["You let him go", "Sometimes the better part of valour is standing well back. The lad is long gone.", "Nobby: “Very wise. That's what I always do.”"],
			"lost": ["Knocked down", "Nobby hauls you back onto your feet. “Happens to the best of us. Mostly to me.”", "Tip: Guard when you're hurt, use a bandage from Item, and choose Talk / Arrest once he's worn down."],
		},
	}
	return b


static func bridge_hobb(seed_value := -1) -> RefCounted:
	## The end of the Bridge case: Mr Hobb and his collector put up a proper fight.
	var b = _new(seed_value)
	b.actors = [
		b._actor("you", "You", "watch", 30, 30, Vector2i(3, 5)),
		b._actor("hobb", "Mr Hobb", "foe", 28, 0, Vector2i(3, 5), true),
		b._actor("partner", "Nobby", "watch", 18, 0, Vector2i(1, 3)),
		b._actor("collector", "Hobb's collector", "foe", 14, 0, Vector2i(1, 3)),
	]
	b.items = {"sausage": 2, "bandage": 2}
	b.order = ["you", "hobb", "partner", "collector"]
	b.scene = {
		"backdrop": "res://assets/battle/bridge.webp",
		"intro": "Mr Hobb drops his ledger and swings a cudgel. “No copper's taking me in!” His collector comes round the other side.",
		"foes": [
			{"id": "hobb", "sheet": "res://assets/fighters/opening-hobb.webp", "x": 0.66, "y": 0.72},
			{"id": "collector", "sheet": "res://assets/fighters/opening-collector.webp", "x": 0.80, "y": 0.64},
		],
		"results": {
			"won": ["Arrested!", "Mr Hobb sits on the cobbles with his hat over one eye. “A misunderstanding,” he says again, to nobody in particular.", "Mr Hobb is under arrest for posing as the Watch. His collector is cuffed beside him.", "Nobby: “Proper villain, that one. Didn't even offer us a cut.”"],
			"escaped": ["Hobb got away", "Mr Hobb shoves past and is over the rail and onto a passing barge before anyone can stop him.", "You still have the signed order and the tally. That's enough for a warrant.", "Nobby: “He'll be back. They always come back for their ledger.”"],
			"fled": ["You backed off", "Mr Hobb and his collector are gone by the time you've got your breath back.", "You still have the signed order and the tally. That's enough for a warrant."],
			"lost": ["Knocked down", "Nobby gets you sitting up against the rail. Hobb is still there, looking pleased with himself.", "Tip: deal with the collector first, shoulder-barge Hobb to stop his big swings, and Guard when you're hurt."],
		},
	}
	return b


static func incident_thief(seed_value := -1) -> RefCounted:
	## A pickpocket in the street: one quick lad who'll run if he can.
	var b = _new(seed_value)
	b.actors = [
		b._actor("you", "You", "watch", 30, 30, Vector2i(3, 5)),
		b._actor("thief", "Pickpocket", "foe", 18, 0, Vector2i(1, 3), true),
		b._actor("partner", "Nobby", "watch", 18, 0, Vector2i(1, 3)),
	]
	b.flee_below = 0.4
	b.order = ["you", "thief", "partner"]
	b.scene = {
		"backdrop": "res://assets/battle/market.webp",
		"intro": "The pickpocket drops the purse and squares up, eyes flicking for a gap in the crowd.",
		"foes": [{"id": "thief", "sheet": "res://assets/fighters/cutpurse.webp", "x": 0.68, "y": 0.69, "visible": 110.0}],
		"results": {
			"won": ["Arrested!", "The purse goes back to its owner, who counts every coin twice and then, grudgingly, thanks you.", "Nobby: “Nice bit of policing, that. I'll put it in my report. If I write one.”"],
			"escaped": ["He got away", "He's off through the crowd before you can stop him. At least he dropped the purse."],
			"fled": ["You let him go", "He's gone, and so is the purse."],
			"lost": ["Knocked down", "You're picking yourself up off the cobbles while he legs it.", "Tip: a shoulder barge stops him running for a turn."],
		},
	}
	return b


static func incident_brawl(seed_value := -1) -> RefCounted:
	## Two brawlers outside a tavern: a docker and a dwarf, both cross.
	var b = _new(seed_value)
	b.actors = [
		b._actor("you", "You", "watch", 30, 30, Vector2i(3, 5)),
		b._actor("docker", "Docker with a grudge", "foe", 18, 0, Vector2i(2, 4)),
		b._actor("partner", "Nobby", "watch", 18, 0, Vector2i(1, 3)),
		b._actor("dwarf", "Dwarf with a bigger grudge", "foe", 14, 0, Vector2i(2, 3)),
	]
	b.items = {"sausage": 2, "bandage": 2}
	b.order = ["you", "docker", "partner", "dwarf"]
	b.scene = {
		"backdrop": "res://assets/battle/tavern.webp",
		"intro": "The docker and the dwarf stop hitting each other and, as one, turn round to hit you.",
		"foes": [
			{"id": "docker", "sheet": "res://assets/fighters/dockworker-combat-painted.webp", "x": 0.66, "y": 0.71, "visible": 92.0},
			{"id": "dwarf", "sheet": "res://assets/people/dwarf.webp", "x": 0.80, "y": 0.66, "cell": Vector2i(96, 128), "foot": Vector2(48, 120), "visible": 61.0, "scale": 0.72},
		],
		"results": {
			"won": ["Both arrested", "Two sore heads, one lesson learned. The street gives you a smattering of applause.", "Nobby: “I softened them up for you.” He did not."],
			"escaped": ["They got away", "They both legged it while you were picking yourself up."],
			"fled": ["You backed off", "You leave them to it. By the sound of it, they're friends again."],
			"lost": ["Knocked down", "The docker and the dwarf help you up, then go back to arguing.", "Tip: take the dwarf down first, he's quicker to beat."],
		},
	}
	if seed_value < 0:
		_other_brawlers(b)
	return b


static func _other_brawlers(b) -> void:
	## It is not always the docker and the dwarf: two times in three it is somebody else.
	var pick: int = b.rng.randi() % 3
	if pick == 0:
		return
	var big: Array = [["shades-bruiser", "Woman with a rolling pin", 20, Vector2i(2, 4), 1.0], ["troll-tough", "Small troll in a bowler hat", 26, Vector2i(3, 5), 1.3]][pick - 1]
	var cast := [big, ["drunk-brawler", "Man with a tankard", 14, Vector2i(1, 3), 1.0]]
	var slots := ["docker", "dwarf"]
	for i in 2:
		for act in b.actors:
			if act["id"] == slots[i]:
				act["name"] = cast[i][1]
				act["she"] = str(cast[i][1]).begins_with("Woman")
				act["hp"] = cast[i][2]
				act["max_hp"] = cast[i][2]
				act["hit"] = cast[i][3]
		b.scene["foes"][i] = {"id": slots[i], "sheet": "res://assets/cast/combat/%s.webp" % cast[i][0], "x": 0.66 if i == 0 else 0.82, "y": 0.71 if i == 0 else 0.67, "scale": cast[i][4]}
	b.scene["intro"] = "They stop hitting each other and, as one, turn round to hit you."
	var res: Dictionary = b.scene["results"]
	res["won"] = ["Both arrested", "Two sore heads, one lesson learned. The street gives you a smattering of applause.", res["won"][2]]
	res["lost"] = ["Knocked down", "They help you up, then go back to arguing.", "Tip: take the one with the tankard down first, he's quicker to beat."]


func equip(partner: String, rank_level: int) -> void:
	## Your partner and your kit, from your saved progress.
	var P = load("res://scripts/partners.gd")
	if not P.LIST.has(partner):
		partner = "nobby"
	partner_id = partner
	partner_info = P.LIST[partner]
	var p := get_actor("partner")
	p["name"] = partner_info["name"]
	p["hp"] = partner_info["hp"]
	p["max_hp"] = partner_info["hp"]
	p["hit"] = partner_info["hit"]
	var you := get_actor("you")
	rank = rank_level
	if rank_level >= 1:
		you["max_hp"] += 5
		you["hp"] += 5
	if rank_level >= 2:
		you["hit"] += Vector2i(1, 1)
	if partner != "nobby":
		scene["intro"] = str(scene["intro"]).replace("Nobby", partner_info["name"])
		for key in scene["results"]:
			var lines: Array = scene["results"][key].filter(func(l): return not str(l).begins_with("Nobby"))
			lines = lines.map(func(l): return str(l).replace("Nobby", partner_info["name"]))
			if key == "won":
				lines.append(partner_info["win"])
			scene["results"][key] = lines


func get_actor(id: String) -> Dictionary:
	for a in actors:
		if a["id"] == id:
			return a
	return {}


func current() -> Dictionary:
	return get_actor(order[turn])


func is_players_turn() -> bool:
	return result == "" and order[turn] == "you"


func foes() -> Array:
	return actors.filter(func(a): return a["team"] == "foe" and a["status"] == "ok")


func target(id := "") -> Dictionary:
	## The foe you picked, or the first one still standing.
	if id != "":
		var a := get_actor(id)
		if not a.is_empty() and a["status"] == "ok":
			return a
	var list := foes()
	return list[0] if not list.is_empty() else {}


func skills() -> Array:
	## The moves you know at your rank, in menu order.
	var out: Array = []
	for id in SKILLS:
		if rank >= int(SKILLS[id].get("rank", 0)):
			out.append(id)
	return out


func can_use_skill(id: String) -> bool:
	if rank < int(SKILLS[id].get("rank", 0)):
		return false
	if id == "whistle" and (whistled or get_actor("partner").get("status", "") != "ok"):
		return false
	return get_actor("you")["sta"] >= SKILLS[id]["stamina"]


func intent_tag(id: String) -> String:
	## The short label over a foe's head: what he is about to do.
	var a := get_actor(id)
	if a.is_empty() or a["status"] != "ok" or a["team"] != "foe":
		return ""
	if a["stunned"]:
		return "Off balance"
	if a["floored"]:
		return "On the floor"
	return str(INTENTS[a["intent"]]["tag"])


func _plan(me: Dictionary) -> Array:
	## Decides a foe's next move and says so. His first is a plain swing, his second
	## a big one, so the first fight teaches the guard; after that it varies.
	if not intents_on or me["status"] != "ok":
		return []
	me["acted"] = int(me["acted"]) + 1
	var pick := "swing"
	if me["can_flee"] and round_no >= 3 and me["hp"] <= ceili(me["max_hp"] * flee_below) and rng.randf() < 0.45:
		pick = "bolt"
	elif me["acted"] == 1:
		pick = "heavy"
	else:
		var roll := rng.randf()
		pick = "swing" if roll < 0.5 else ("heavy" if roll < 0.67 else ("grab" if roll < 0.81 else "winded"))
	me["intent"] = pick
	if pick == "swing":
		return []
	return [{"type": "intent", "by": me["id"], "intent": pick, "text": str(INTENTS[pick]["tell"]) % me["name"]}]


func can_use_item(id: String) -> String:
	## "" if usable, otherwise why not.
	if wares.has(id):
		var w: Dictionary = wares[id]
		if int(w["count"]) <= 0:
			return "You haven't got any."
		var whom := get_actor(str(w["who"]))
		if whom.is_empty() or int(whom["hp"]) <= 0:
			return "They are in no state to take it."
		if int(whom["hp"]) >= int(whom["max_hp"]):
			return "You're not hurt." if str(w["who"]) == "you" else "Your partner isn't hurt."
		return ""
	if int(items.get(id, 0)) <= 0:
		return "You haven't got any."
	var you := get_actor("you")
	if id == "sausage" and you["hp"] <= SAUSAGE_COST:
		return "Not at 10 health or less. Even Dibbler wouldn't."
	if id == "bandage" and you["hp"] >= you["max_hp"]:
		return "You're not hurt."
	return ""


func arrest_ready(t: Dictionary) -> bool:
	return not t.is_empty() and t["status"] == "ok" and (t["stunned"] or t["hp"] <= ceili(t["max_hp"] * 0.35))


# ---------------------------------------------------------------- your actions

func player_attack(target_id := "") -> Array:
	var you := get_actor("you")
	var t := target(target_id)
	var ev: Array = []
	if rng.randf() < 0.1:
		ev.append({"type": "miss", "by": "you", "target": t["id"], "text": "You swing at " + _them(t) + ". The truncheon finds only air."})
	else:
		ev.append(_hit(you, t, rng.randi_range(you["hit"].x, you["hit"].y), "You catch " + _them(t) + " with the truncheon."))
	return _end_turn(ev)


func player_skill(id: String, target_id := "") -> Array:
	var you := get_actor("you")
	var t := target(target_id)
	var ev: Array = []
	you["sta"] -= SKILLS[id]["stamina"]
	match id:
		"smash":
			var big := rng.randi_range(6, 8)
			var line := "A full swing at " + _them(t) + ", all shoulder. That one landed."
			if t["intent"] == "winded" and not t["stunned"]:
				big = big * 3 / 2
				line = "He's still bent double when the truncheon arrives. That one really landed."
			ev.append(_hit(you, t, big, line))
		"bash":
			var was_grab: bool = t["intent"] == "grab"
			ev.append(_hit(you, t, 2, "You barge into " + _them(t) + " shoulder first."))
			if t["status"] == "ok":
				t["stunned"] = true
				if was_grab:
					t["intent"] = "swing"
					ev.append({"type": "counter", "target": t["id"], "text": t["name"] + " came in for a hold and met the shield instead."})
				else:
					ev.append({"type": "stun", "target": t["id"], "text": t["name"] + " staggers and loses " + _his(t) + " footing."})
		"trip":
			ev.append(_hit(you, t, 1, "You hook a boot round " + _them(t) + "'s ankle."))
			if t["status"] == "ok":
				t["floored"] = true
				var went: String = str(t["name"]) + " goes down on the cobbles."
				if t["intent"] == "bolt":
					t["intent"] = "swing"
					went = str(t["name"]) + " was half turned to run. He goes down flat instead."
					ev.append({"type": "counter", "target": t["id"], "text": went})
				else:
					ev.append({"type": "floor", "target": t["id"], "text": went})
		"shove":
			var push := rng.randi_range(2, 3)
			var how := "You put your shoulder into " + _them(t) + "."
			if t["floored"] or t["stunned"]:
				push += 3
				t["floored"] = false
				how = "You send " + _them(t) + " into the nearest hard thing. It was already having a bad day."
			var grabbing: bool = t["intent"] == "grab"
			ev.append(_hit(you, t, push, how, false))
			if grabbing and t["status"] == "ok":
				t["intent"] = "swing"
				t["stunned"] = true
				ev.append({"type": "counter", "target": t["id"], "text": t["name"] + " was reaching for you. Now he's reaching for his balance."})
		"whistle":
			whistled = true
			ev.append({"type": "whistle", "by": "you", "text": "You blow three sharp blasts. " + str(get_actor("partner")["name"]) + " takes it personally."})
			var mate := get_actor("partner")
			for i in 2:
				if not foes().is_empty():
					ev.append_array(_partner_turn(mate))
		"guard":
			you["guarding"] = true
			you["sta"] = mini(you["max_sta"], you["sta"] + 6)
			ev.append({"type": "guard", "by": "you", "text": "You raise your guard and get your breath back. (+6 stamina)"})
	return _end_turn(ev)


func can_use_special() -> bool:
	return not special_used and SPECIALS.has(partner_id) and get_actor("partner").get("status", "") == "ok"


func partner_special(target_id := "") -> Array:
	## Your partner's own trick, once a fight, in place of your move.
	special_used = true
	var mate := get_actor("partner")
	var t := target(target_id)
	var ev: Array = []
	match partner_id:
		"nobby":
			# He looks away; he does not fall over (he used to be put "on the floor" here without falling).
			t["stunned"] = true
			t["opened"] = true
			t["intent"] = "swing"
			ev.append({"type": "stun", "by": "partner", "target": t["id"], "text": "\"Oi! Is that your purse on the floor?\" It isn't. By the time " + str(t["name"]) + " looks up again, Nobby is somewhere else and you aren't."})
		"carrot":
			var chance: float = minf(0.95, 0.35 + 0.9 * (1.0 - float(t["hp"]) / t["max_hp"]))
			if rng.randf() < chance:
				t["status"] = "arrested"
				ev.append({"type": "arrest", "by": "partner", "target": t["id"], "text": "\"I think you'd feel better if you put that down,\" says Carrot, and means it. " + str(t["name"]) + " finds that he would."})
			else:
				get_actor("you")["guarding"] = true
				ev.append({"type": "guard", "by": "partner", "text": "Carrot appeals to " + str(t["name"]) + "'s better nature. It's in there somewhere, but not today. He steps in front of you instead."})
		"angua":
			ev.append(_hit(mate, t, 2, "Angua is behind " + str(t["name"]) + " before he's finished looking at where she was."))
			if t["status"] == "ok":
				t["stunned"] = true
				t["can_flee"] = false
				t["intent"] = "swing"
				ev.append({"type": "stun", "by": "partner", "target": t["id"], "text": str(t["name"]) + " decides, on reflection, to stay exactly where he is."})
		"detritus":
			ev.append({"type": "warning", "by": "partner", "text": "Detritus unslings the Piecemaker, a siege bow rebuilt to be carried by one troll, loaded with a whole bundle of arrows. The Commander has forbidden him to fire it at people. Nobody here knows that. \"Dis is your one warning,\" he says."})
			for f in foes():
				if f["hp"] <= ceili(f["max_hp"] * 0.6):
					f["status"] = "arrested"
					ev.append({"type": "arrest", "target": f["id"], "text": str(f["name"]) + " has his hands up before the string has finished creaking."})
				else:
					f["stunned"] = true
					f["intent"] = "swing"
					ev.append({"type": "stun", "target": f["id"], "text": str(f["name"]) + " goes very still. No shot is fired, which is the kindest thing that happens to the street all day."})
		"cheery":
			t["floored"] = true
			var you := get_actor("you")
			var heal := mini(4, int(you["max_hp"]) - int(you["hp"]))
			you["hp"] += heal
			ev.append({"type": "floor_mark", "by": "partner", "target": t["id"], "text": "\"He's favouring his left knee,\" says Cheery, not looking up from your arm. (Next hit on him +3, +%d health)" % heal})
	return _end_turn(ev)


func player_item(id: String) -> Array:
	var you := get_actor("you")
	if wares.has(id):
		var w: Dictionary = wares[id]
		var whom := get_actor(str(w["who"]))
		var back := mini(int(w["heal"]), int(whom["max_hp"]) - int(whom["hp"]))
		whom["hp"] += back
		w["count"] = int(w["count"]) - 1
		wares_used.append(id)
		var line := ("You get the %s down between blows. (+%d health)" if str(w["who"]) == "you" else "You pass your partner the %s. (+%d health)") % [str(w["name"]).to_lower(), back]
		return _end_turn([{"type": "heal", "by": "you", "target": str(w["who"]), "amount": back, "text": line}])
	items[id] = int(items[id]) - 1
	var ev: Array = []
	match id:
		"sausage":
			var gain := mini(SAUSAGE_STAMINA, you["max_sta"] - you["sta"])
			you["sta"] += gain
			you["hp"] -= SAUSAGE_COST
			ev.append({"type": "item", "by": "you", "amount": gain, "text": "You eat one of Dibbler's sausages. You feel stronger and a little bit worse. (+%d stamina, −%d health)" % [gain, SAUSAGE_COST]})
		"bandage":
			var heal := mini(10, you["max_hp"] - you["hp"])
			you["hp"] += heal
			ev.append({"type": "heal", "by": "you", "target": "you", "amount": heal, "text": "You strap up the worst of it. (+%d health)" % heal})
	return _end_turn(ev)


func player_talk(target_id := "") -> Array:
	## Talk him down, or arrest him once he's beaten or off balance.
	var t := target(target_id)
	var ev: Array = []
	if arrest_ready(t):
		t["status"] = "arrested"
		ev.append({"type": "arrest", "by": "you", "target": t["id"], "text": "\"In the name of the Watch!\" The cuffs go on. " + t["name"] + " is under arrest."})
	else:
		var chance: float = 0.1 + 0.5 * (1.0 - float(t["hp"]) / t["max_hp"])
		if partner_id == "carrot" and get_actor("partner")["status"] == "ok":
			chance = minf(0.95, chance * 2.0 + 0.15)
		if rng.randf() < chance:
			t["status"] = "arrested"
			ev.append({"type": "arrest", "by": "you", "target": t["id"], "text": "\"Come quietly and this goes easier.\" " + t["name"] + " weighs it up, then holds out his wrists."})
		else:
			ev.append({"type": "talk", "by": "you", "target": t["id"], "text": "\"Come quietly.\" " + t["name"] + " laughs. He's not beaten yet. Wear him down first."})
	return _end_turn(ev)


func player_run() -> Array:
	var ev: Array = []
	if rng.randf() < 0.75:
		result = "fled"
		ev.append({"type": "run", "by": "you", "text": "You back off, and they don't wait to be asked twice."})
		return ev
	ev.append({"type": "run_fail", "by": "you", "text": "You try to back away, but they're right on you."})
	return _end_turn(ev)


# ---------------------------------------------------------------- the others

func ai_turn() -> Array:
	var me := current()
	var ev: Array = []
	if me["status"] != "ok":
		return _end_turn(ev)
	if me["stunned"]:
		me["stunned"] = false
		ev.append({"type": "stunned", "by": me["id"], "text": me["name"] + " is still finding his feet."})
		return _end_turn(ev)
	if me["team"] == "foe":
		if me["floored"]:
			me["floored"] = false
			if me["intent"] == "bolt":
				me["intent"] = "swing"
			ev.append({"type": "stunned", "by": me["id"], "text": me["name"] + " picks himself up off the cobbles."})
			ev.append_array(_plan(me))
			return _end_turn(ev)
		var wants_out: bool = me["intent"] == "bolt" or (not intents_on and me["can_flee"] and round_no >= 3 and me["hp"] <= ceili(me["max_hp"] * flee_below) and rng.randf() < 0.12)
		if wants_out:
			if partner_id == "angua" and get_actor("partner")["status"] == "ok":
				me["stunned"] = true
				me["intent"] = "swing"
				ev.append({"type": "stun", "by": "partner", "target": me["id"], "text": me["name"] + " makes a break for it. Angua is there first. He sits down again, quickly."})
				return _end_turn(ev)
			if not intents_on or rng.randf() < 0.7:
				me["status"] = "fled"
				result = "escaped"
				ev.append({"type": "escape", "by": me["id"], "text": me["name"] + " shoves past and legs it into the crowd!"})
				return ev
			ev.append({"type": "idle", "by": me["id"], "text": me["name"] + " makes a dash for it and finds you in the way."})
			ev.append_array(_plan(me))
			return _end_turn(ev)
		var watch := actors.filter(func(a): return a["team"] == "watch" and a["status"] == "ok")
		var you_t := get_actor("you")
		match str(me["intent"]):
			"heavy":
				if you_t["guarding"]:
					you_t["guarding"] = false
					ev.append({"type": "miss", "by": me["id"], "target": "you", "text": me["name"] + " puts everything into it. You're braced, and it slides off."})
					ev.append({"type": "counter", "target": "you", "text": "He's wide open."})
					ev.append(_hit(you_t, me, rng.randi_range(you_t["hit"].x, you_t["hit"].y), "You hit back before he's got his balance."))
				else:
					ev.append(_hit(me, you_t, me["hit"].y + rng.randi_range(1, 2), me["name"] + " lands the big one. You feel it in your teeth."))
			"grab":
				you_t["guarding"] = false
				var lost := mini(8, int(you_t["sta"]))
				you_t["sta"] -= lost
				ev.append(_hit(me, you_t, me["hit"].x, me["name"] + " gets both arms round you and squeezes. (−%d stamina)" % lost))
			"winded":
				var back := mini(2, int(me["max_hp"]) - int(me["hp"]))
				me["hp"] += back
				ev.append({"type": "idle", "by": me["id"], "text": me["name"] + " gets his breath back."})
			_:
				var t: Dictionary = watch[0] if rng.randf() < 0.75 or watch.size() == 1 else watch[1]
				ev.append(_hit(me, t, rng.randi_range(me["hit"].x, me["hit"].y), me["name"] + " goes for " + ("you" if t["id"] == "you" else t["name"]) + "."))
		if me["status"] == "ok":
			ev.append_array(_plan(me))
	else:
		ev.append_array(_partner_turn(me))
	return _end_turn(ev)


func _partner_turn(me: Dictionary) -> Array:
	var t := target()
	var roll := rng.randf()
	var n: String = me["name"]
	var you := get_actor("you")
	match partner_id:
		"carrot":
			if roll < 0.8:
				return [_hit(me, t, rng.randi_range(me["hit"].x, me["hit"].y), "Carrot lands a tidy, regulation punch on " + t["name"] + ".")]
			return [{"type": "idle", "by": "partner", "text": "Carrot reminds " + t["name"] + " of his rights. All of them."}]
		"angua":
			if roll < 0.85:
				return [_hit(me, t, rng.randi_range(me["hit"].x, me["hit"].y), "Angua moves faster than seems fair and catches " + t["name"] + " clean.")]
			return [{"type": "idle", "by": "partner", "text": "Angua circles, watching for anyone thinking of running."}]
		"detritus":
			if roll < 0.6:
				return [_hit(me, t, rng.randi_range(me["hit"].x, me["hit"].y), "Detritus hits " + t["name"] + ". Bits of the street fall off.")]
			return [{"type": "miss", "by": "partner", "target": t["id"], "text": "Detritus swings and hits a wall. The wall comes off worse, but " + t["name"] + " doesn't."}]
		"cheery":
			if you["hp"] <= you["max_hp"] - 6 and roll < 0.6:
				var heal := mini(6, you["max_hp"] - you["hp"])
				you["hp"] += heal
				return [{"type": "heal", "by": "partner", "target": "you", "amount": heal, "text": "Cheery slaps a dressing on your worst cut. (+%d health)" % heal}]
			return [_hit(me, t, rng.randi_range(me["hit"].x, me["hit"].y), "Cheery kicks " + t["name"] + " in the shin. The boots have heels, and iron in them.")]
	# Nobby
	if roll < 0.55:
		return [_hit(me, t, rng.randi_range(me["hit"].x, me["hit"].y), "Nobby gets a sly kick in on " + t["name"] + ".")]
	if roll < 0.75 and t["status"] == "ok" and not t["stunned"]:
		t["stunned"] = true
		return [{"type": "stun", "by": "partner", "target": t["id"], "text": "Nobby sticks a foot out. " + t["name"] + " trips over it."}]
	var lines := ["Nobby hangs back, offering advice.", "Nobby checks whether anyone dropped any money.", "\"Go on, you've got him!\" says Nobby, from a safe distance."]
	return [{"type": "idle", "by": "partner", "text": lines[rng.randi() % lines.size()]}]


# ---------------------------------------------------------------- shared

func _them(t: Dictionary) -> String:
	return ("her" if t.get("she", false) else "him") if foes().size() <= 1 else t["name"]


func _he(t: Dictionary) -> String:
	return "she" if t.get("she", false) else "he"


func _his(t: Dictionary) -> String:
	return "her" if t.get("she", false) else "his"


func _hit(by: Dictionary, t: Dictionary, amount: int, text: String, use_floor := true) -> Dictionary:
	if use_floor and (t.get("floored", false) or t.get("opened", false)) and by["team"] != t["team"] and amount > 1:
		amount += 3
		text += (" " + _he(t).capitalize() + "'s on the floor and can't ride it.") if t.get("floored", false) else " Still looking the wrong way. That one counts."
		t["floored"] = false
		t["opened"] = false
	if t["guarding"]:
		amount = maxi(1, amount / 2)
		text += " The guard takes most of it."
		t["guarding"] = false
	t["hp"] = maxi(0, t["hp"] - amount)
	var ev := {"type": "hit", "by": by["id"], "target": t["id"], "amount": amount, "text": text}
	if t["hp"] == 0:
		t["status"] = "down"
		ev["down"] = true
	return ev


func _end_turn(ev: Array) -> Array:
	var you := get_actor("you")
	if you["hp"] <= 0:
		result = "lost"
		ev.append({"type": "lost", "text": "Your knees give out. The cobbles come up to meet you."})
		return ev
	if foes().is_empty() and result == "":
		for t in actors:
			if t["team"] == "foe" and t["status"] == "down":
				t["status"] = "arrested"
				ev.append({"type": "arrest", "target": t["id"], "text": t["name"] + " is down and not getting up. You get the cuffs on him."})
		result = "won"
		return ev
	if result != "":
		return ev
	# Next one who can act. Your guard lasts until your next turn.
	for i in order.size():
		turn = (turn + 1) % order.size()
		if turn == 0:
			round_no += 1
		var a := current()
		if a["status"] == "ok":
			if a["id"] == "you":
				a["guarding"] = false
			break
	return ev


func hint() -> String:
	## A nudge for the player, so the fights teach by doing.
	var you := get_actor("you")
	var list := foes()
	if list.is_empty():
		return ""
	for t in list:
		if arrest_ready(t):
			return t["name"] + " is beaten. Choose Talk / Arrest to put the cuffs on."
	for t in list:
		if not t["stunned"] and not t["floored"] and INTENTS[t["intent"]].has("answer"):
			if t["intent"] == "bolt" or t["intent"] == "winded" or t["intent"] == "heavy" or t["intent"] == "grab":
				return "%s: %s. %s" % [t["name"], str(INTENTS[t["intent"]]["tag"]).to_lower(), INTENTS[t["intent"]]["answer"]]
	if you["hp"] <= ceili(you["max_hp"] * 0.25):
		return "You're badly hurt. Guard, or use a bandage from Item."
	if you["sta"] < SKILLS["smash"]["stamina"]:
		return "Low on stamina. Guard to catch your breath, or try a Dibbler's sausage (costs health)."
	if list.size() > 1 and round_no <= 2:
		return "Two of them. You'll be asked who to go for. The weaker one first is often wise."
	if round_no == 1:
		return "Your turn. Choose Attack to swing your truncheon."
	if round_no == 2:
		return "Skills cost stamina but hit harder. A shoulder barge makes them miss their turn."
	return "Wear him down, then Talk / Arrest."


## The wanted backdrop if the art has arrived, otherwise a stand-in.
static func backdrop(want: String, stand_in: String) -> String:
	var p := "res://assets/battle/%s.webp" % want
	return p if ResourceLoader.exists(p) else "res://assets/battle/%s.webp" % stand_in
