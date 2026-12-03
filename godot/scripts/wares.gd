extends RefCounted
## Things you can buy with your coins, who sells them, and what they do.

const ITEMS := {
	"pie": {"name": "Hot pie", "price": 1, "max": 3, "does": "Eaten before your next fight: +4 health."},
	"curry": {"name": "Curry, extra hot", "price": 2, "max": 2, "does": "Sets you up for your next fight: +6 health."},
	"cordial": {"name": "Restorative cordial", "price": 3, "max": 2, "does": "Drunk before your next fight: +8 health."},
	"truncheon": {"name": "Ironbound truncheon", "price": 9, "max": 1, "does": "Yours to keep: every hit lands 1 harder."},
	"boots": {"name": "Hobnailed boots", "price": 6, "max": 1, "does": "Yours to keep: you walk and run a little faster."},
	"lantern": {"name": "Bullseye lantern", "price": 5, "max": 1, "does": "Yours to keep: lights the street around you at night."},
	"notebook": {"name": "Bound notebook", "price": 3, "max": 1, "does": "Neater notes: +1 merit on the next report you file."},
	"pint": {"name": "A pint for your partner", "price": 1, "max": 2, "does": "Stood before your next fight: your partner goes in with +3 health."},
	"whistle": {"name": "Brass Watch whistle", "price": 4, "max": 1, "does": "Yours to keep: your partner comes running, +4 health in every fight."},
}
const SHOPS := {
	"street-provision-shop": ["pie"], "street-butcher": ["pie"], "landmark-bakery": ["pie"], "landmark-drum": ["pint"], "street-curry-house": ["curry"],
	"street-apothecary": ["cordial"], "street-smithy": ["truncheon"], "street-cobbler": ["boots"],
	"street-ship-chandler": ["lantern"], "street-stationer": ["notebook"], "street-watch-outpost": ["whistle"],
}
## Used up when their moment comes; the rest you keep.
const FIGHT_FOOD := {"pie": 4, "curry": 6, "cordial": 8}


static func count(game, id: String) -> int:
	return int((game.state.get("kit", {}) as Dictionary).get(id, 0))


static func can_buy(game, id: String) -> String:
	## "" if you can, otherwise why not.
	var it: Dictionary = ITEMS[id]
	if count(game, id) >= int(it["max"]):
		return "You have one already." if int(it["max"]) == 1 else "You can't carry any more."
	if game.coins() < int(it["price"]):
		return "Not enough coins."
	return ""


static func buy(game, id: String) -> bool:
	if can_buy(game, id) != "":
		return false
	var kit: Dictionary = game.state.get("kit", {})
	kit[id] = count(game, id) + 1
	game.state["kit"] = kit
	game.state["coins"] = game.coins() - int(ITEMS[id]["price"])
	game.save_game()
	game.changed.emit()
	return true


static func use_up(game, id: String) -> void:
	var kit: Dictionary = game.state.get("kit", {})
	kit[id] = maxi(0, count(game, id) - 1)
	game.state["kit"] = kit


static func apply_to_fight(game, logic) -> Array:
	## Your bought kit going into a fight. Returns lines saying what it did.
	var said: Array = []
	var you: Dictionary = logic.get_actor("you")
	for id in FIGHT_FOOD:
		if count(game, id) > 0:
			use_up(game, id)
			you["max_hp"] += FIGHT_FOOD[id]
			you["hp"] += FIGHT_FOOD[id]
			said.append("%s: +%d health." % [ITEMS[id]["name"], FIGHT_FOOD[id]])
			break   # one meal a fight
	if count(game, "truncheon") > 0:
		you["hit"] += Vector2i(1, 1)
	if count(game, "pint") > 0:
		use_up(game, "pint")
		var mate: Dictionary = logic.get_actor("partner")
		mate["max_hp"] += 3
		mate["hp"] += 3
		said.append("A pint inside your partner: +3 health.")
	if count(game, "whistle") > 0:
		var p: Dictionary = logic.get_actor("partner")
		p["max_hp"] += 4
		p["hp"] += 4
	if not said.is_empty():
		game.save_game()
	return said


static func summary(game) -> String:
	var parts: Array = []
	for id in ITEMS:
		var n := count(game, id)
		if n > 0:
			parts.append(ITEMS[id]["name"] + ((" ×%d" % n) if n > 1 else ""))
	return ", ".join(parts)
