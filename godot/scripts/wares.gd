extends RefCounted
## Things you can buy with your coins, who sells them, and what they do.

const ITEMS := {
	"pie": {"name": "Hot pie", "price": 1, "max": 3, "does": "For a fight."},
	"pencil": {"name": "A sharp pencil", "price": 0, "max": 1, "does": "From Mr Ledgsay, the stationer. No charge."},
	"curry": {"name": "Curry, extra hot", "price": 2, "max": 2, "does": "For a fight."},
	"cordial": {"name": "Restorative cordial", "price": 3, "max": 2, "does": "For a fight."},
	"truncheon": {"name": "Ironbound truncheon", "price": 9, "max": 1, "does": "Yours to keep: every hit lands 1 harder."},
	"boots": {"name": "Hobnailed boots", "price": 6, "max": 1, "does": "Yours to keep: you walk and run a little faster."},
	"lantern": {"name": "Bullseye lantern", "price": 5, "max": 1, "does": "Yours to keep: lights the street around you at night."},
	"notebook": {"name": "Bound notebook", "price": 3, "max": 1, "does": "Neater notes: +1 merit on the next report you file."},
	"pint": {"name": "A pint for your partner", "price": 1, "max": 2, "does": "For a fight."},
	"whistle": {"name": "Brass Watch whistle", "price": 4, "max": 1, "does": "Yours to keep: your partner comes running, +4 health in every fight."},
	"rat": {"name": "Rat-onna-stick", "price": 1, "max": 3, "does": "For a fight."},
	"tea": {"name": "Tea and a bun", "price": 1, "max": 3, "does": "For a fight."},
	"fish": {"name": "Fish supper", "price": 2, "max": 2, "does": "For a fight."},
	"dwarfbread": {"name": "Dwarf bread", "price": 2, "max": 1, "does": "For a fight."},
	"whisky": {"name": "Flask of Bearhugger’s", "price": 3, "max": 2, "does": "For a fight."},
	"jerkin": {"name": "Padded jerkin", "price": 7, "max": 1, "does": "Yours to keep: +3 health in every fight."},
	"helmet": {"name": "Steel-lined helmet", "price": 8, "max": 1, "does": "Yours to keep: +2 health in every fight."},
	"charm": {"name": "Lucky charm", "price": 4, "max": 1, "does": "Yours to keep: +1 coin on every report you file."},
	"flowers": {"name": "Flowers for the duty desk", "price": 2, "max": 1, "does": "The sergeant is touched: +1 merit on the next report you file."},
	"sulphur": {"name": "Mug of molten sulphur", "price": 2, "max": 2, "does": "For a fight."},
	"rockcake": {"name": "Granite rock cake", "price": 2, "max": 2, "does": "For a fight."},
	"polish": {"name": "Tin of brass polish", "price": 2, "max": 1, "does": "A breastplate you can see your face in: +1 merit on the next report you file."},
	# Side quests (15 Dec): things a quest asks for, sold where you would expect to find them.
	"biscuit": {"name": "Beef dog biscuit", "price": 1, "max": 2, "does": "An old dog’s favourite. Any dog will get up for one."},
	"charcoal": {"name": "Bag of charcoal", "price": 1, "max": 1, "does": "Plain charcoal, the safe sort. Swamp dragons love it."},
	"lilac": {"name": "Sprig of lilac", "price": 2, "max": 1, "does": "Out of season, at a price that is also out of season."},
}
const SHOPS := {
	"street-provision-shop": ["pie"], "street-butcher": ["pie"], "landmark-bakery": ["pie"], "landmark-drum": ["pint"], "street-curry-house": ["curry"],
	"street-apothecary": ["cordial"], "street-smithy": ["truncheon", "charcoal"], "street-cobbler": ["boots"],
	"street-ship-chandler": ["lantern"], "street-stationer": ["notebook"], "street-watch-outpost": ["whistle"],
}
## Food does you good according to who you are: health before your next fight for a human, a dwarf, a troll.
## Dwarfs love a rat and honour their bread. Trolls are mostly rock and get little from anything that grew;
## what feeds a troll would break a human's teeth. One meal a fight: the one that does you most good.
const FIGHT_FOOD := {"cordial": [8, 8, 4], "curry": [6, 5, 1], "fish": [5, 4, 1], "pie": [4, 4, 1], "tea": [3, 2, 0],
	"rat": [1, 6, 0], "dwarfbread": [0, 6, 5], "rockcake": [0, 0, 6], "sulphur": [0, 0, 7]}
const FOOD_SAYS := {
	"rat": ["You get it down by not looking.", "Rat, done properly, with the tail on.", "Too soft and too small to notice. No good to a troll."],
	"dwarfbread": ["A human cannot eat this. A human has tried. No good to you.", "The bread of home. A dwarf gnaws a corner and remembers who he is.", "Good and gritty."],
	"rockcake": ["It is a rock. No good to you.", "It is a rock, and not even a well-made one. No good to you.", "Granite with a bit of quartz for crunch."],
	"sulphur": ["It has melted the spoon. Not for you.", "Even a dwarf knows better. Not for you.", "Hot, yellow and bubbling, the way a troll likes it."],
	"tea": ["A sit-down in a cup.", "Weak stuff with no beer in it.", "Warm water with a leaf in. No good to a troll."],
	"pie": ["Hot, and best eaten before you find out what is in it.", "Hot, and a dwarf does not ask what is in it.", "Meat. A troll gets very little out of meat."],
	"curry": ["Sets you up, and clears the street round you.", "Nearly as good as rat.", "It tingles a bit. A troll gets very little out of it."],
	"fish": ["In paper, with the vinegar soaked through.", "River fish. A dwarf prefers things that lived underground.", "Soft. A troll gets very little out of it."],
	"cordial": ["The apothecary swears by it, and at it.", "It would strip rust. A dwarf approves.", "Mostly salts, which is nearly food."],
}


static func race(game) -> int:
	## 0 human, 1 dwarf, 2 troll.
	var look := str((game.state.get("recruit", {}) as Dictionary).get("look", "human"))
	return 1 if look.begins_with("dwarf") else (2 if look.begins_with("troll") else 0)


static func food(game, id: String) -> int:
	return int(FIGHT_FOOD[id][race(game)]) if FIGHT_FOOD.has(id) else 0


static func heal(game, id: String) -> int:
	## What a meal puts back when you eat it in the middle of a fight.
	return food(game, id) * 2


static func does(game, id: String) -> String:
	## What a thing does for you in particular.
	if FIGHT_FOOD.has(id):
		var said := str(FOOD_SAYS[id][race(game)]) if FOOD_SAYS.has(id) else ""
		var n := heal(game, id)
		return (said + " " + ("Eaten in a fight: +%d health." % n if n > 0 else "")).strip_edges()
	if PARTNER_DRINK.has(id):
		return "Passed to your partner in a fight: +%d health for them." % (int(PARTNER_DRINK[id]) * 2)
	return str(ITEMS[id]["does"])


static func fight_wares(game) -> Dictionary:
	## The food and drink you are carrying that is any use in a fight: id -> {name, heal, who, text, count}.
	var out := {}
	for id in FIGHT_FOOD:
		if count(game, id) > 0 and heal(game, id) > 0:
			out[id] = {"name": ITEMS[id]["name"], "heal": heal(game, id), "who": "you", "count": count(game, id), "text": "+%d health. Takes your turn." % heal(game, id)}
	for id in PARTNER_DRINK:
		if count(game, id) > 0:
			out[id] = {"name": ITEMS[id]["name"], "heal": int(PARTNER_DRINK[id]) * 2, "who": "partner", "count": count(game, id), "text": "Your partner: +%d health. Takes your turn." % (int(PARTNER_DRINK[id]) * 2)}
	return out


## A drink you can pass to your partner in a fight.
const PARTNER_DRINK := {"whisky": 6, "pint": 3}
## Worn into every fight.
const ARMOUR := {"jerkin": 3, "helmet": 2}
## Each adds a merit to the next report, once.
const REPORT_MERIT := ["notebook", "flowers", "polish"]
## What the shops behind the named doors sell, by the door you came in at. Anything not listed here
## sells by its trade (BY_TRADE), so every counter in the city has something on it.
const BY_DOOR := {"landmark:the-bucket": ["pint", "whisky"], "landmark:times-office": ["notebook"], "landmark:gimlets-delicatessen": ["rat", "dwarfbread"], "landmark:trolls-head": ["pint", "sulphur", "rockcake"], "landmark:chalkys-yard": ["rockcake", "boots"], "landmark:dwarf-bread-museum": ["dwarfbread"], "landmark:artificers-workshop": ["whistle"], "landmark:seamstresses-guild": ["jerkin"], "landmark:inquirer-office": ["notebook"], "landmark:burleigh-and-stronginthearm": ["truncheon", "helmet"], "landmark:lady-sybil-hospital": ["cordial"], "landmark:temple-of-blind-io": ["charm"], "landmark:hobsons-livery-stable": ["boots"], "landmark:curry-gardens": ["curry"], "landmark:hargas-house-of-ribs": ["pie"], "landmark:treacle-mine-watch-house": ["polish"], "landmark:mrs-cakes-lodging-house": ["tea"], "landmark:biers": ["pint"], "landmark:boffo-joke-shop": ["charm"], "landmark:stab-in-the-back": ["pint"], "landmark:butchers-eagle": ["pint", "pie"], "landmark:singing-hippos": ["pint"], "landmark:short-street-toy-shop": ["whistle"], "landmark:crumleys": ["jerkin", "helmet"], "landmark:teemer-and-spools": ["notebook"], "landmark:bearhuggers-distillery": ["whisky"]}
const BY_TRADE := {"lm-shop-craft": ["boots"], "lm-shop-fine": ["jerkin"], "lm-shop-food": ["pie"], "lm-shop-eating-house": ["tea"],
	"lm-shop-dockside": ["lantern"], "lm-shop-office": ["notebook"], "lm-shop-cobbler": ["boots"], "lm-shop-clockmaker": ["whistle"],
	"lm-shop-pawnbroker": ["whistle", "lantern"], "lm-shop-tavern": ["pint"], "lm-shop-bakery": ["pie"], "lm-shop-stationer": ["notebook"],
	"lm-shop-fortune": ["charm"], "lm-shop-smithy": ["truncheon", "charcoal"],
	# Shops moved into rooms of their own (13 Dec) keep what they sold.
	"lm-coffee-house": ["tea"], "lm-tea-rooms": ["tea"], "lm-fortune-teller": ["charm"], "lm-ironmonger": ["truncheon", "charcoal"],
	"lm-counting-house": ["notebook"], "lm-law-stationer": ["notebook"],
	"lm-scrivener": ["notebook"], "lm-chandler": ["lantern"], "lm-candle-maker": ["lantern"], "lm-costumier": ["jerkin"]}
## Words in a shop's name that say what it sells.
const BY_NAME := [["cobbler", ["boots"]], ["farrier", ["boots"]], ["locksmith", ["truncheon"]], ["ironmonger", ["truncheon", "helmet"]], ["pole", ["truncheon"]],
	["lamp", ["lantern"]], ["candle", ["lantern"]], ["chandler", ["lantern", "polish"]], ["clock", ["whistle"]], ["instrument", ["whistle"]], ["music", ["whistle"]],
	["bookbinder", ["notebook"]], ["engraver", ["notebook"]], ["stationer", ["notebook"]], ["scriven", ["notebook"]],
	["cooper", ["pint"]], ["brewer", ["pint"]], ["wine", ["whisky", "pint"]], ["gin", ["pint"]], ["inn", ["pint", "pie"]], ["lodging", ["tea"]],
	["coffee", ["tea"]], ["tea", ["tea"]], ["eating", ["pie", "tea"]], ["bakery", ["pie", "dwarfbread"]], ["pie", ["pie"]], ["fish", ["fish"]], ["smoke", ["fish"]],
	["goldsmith", ["charm"]], ["relic", ["charm"]], ["astrolog", ["charm"]], ["fortune", ["charm"]], ["magic", ["charm"]], ["pet", ["biscuit", "charm"]], ["pawn", ["whistle", "lantern"]],
	["florist", ["flowers", "lilac"]], ["barber", ["polish"]], ["apothecary", ["cordial"]], ["undertaker", ["flowers"]],
	["wig", ["helmet"]], ["millin", ["helmet"]], ["outfitter", ["jerkin"]], ["costum", ["jerkin"]], ["tailor", ["jerkin"]], ["laundry", ["polish"]],
	["rope", ["lantern"]], ["sail", ["jerkin"]], ["boat", ["lantern"]], ["net", ["fish"]], ["glass", ["cordial"]], ["rag", ["boots"]], ["customs", ["notebook"]],
	["yard", ["boots"]], ["counting", ["notebook"]], ["bank", ["notebook"]], ["honey", ["polish"]]]


## The item pictures: one sheet, five across, 128 x 128 each, in this order (the last is the purse).
const PICTURES := ["pie", "curry", "cordial", "truncheon", "boots", "lantern", "notebook", "pint", "whistle", "rat",
	"tea", "fish", "dwarfbread", "whisky", "jerkin", "helmet", "charm", "flowers", "polish", "purse"]


## The side quests' things (art #520, batch E1): one sheet, eight across, 128 x 128 each.
const QUEST_PICTURES := ["biscuit", "sausage", "charcoal", "loaf", "dwarfloaf", "book", "lilac", "coffee"]


static func picture(id: String) -> Texture2D:
	var i := PICTURES.find(id)
	if QUEST_PICTURES.has(id):
		var qpath := "res://assets/ui/quest-items.webp"
		if not ResourceLoader.exists(qpath):
			return null
		var q := AtlasTexture.new()
		q.atlas = load(qpath)
		var qi := QUEST_PICTURES.find(id)
		q.region = Rect2((qi % 8) * 128, (qi / 8) * 128, 128, 128)
		return q
	if id == "sulphur" or id == "rockcake":
		# the troll fare has a small sheet of its own: sulphur, then rock cake
		var extra := "res://assets/ui/shop-items-troll.webp"
		if not ResourceLoader.exists(extra):
			return null
		var cut := AtlasTexture.new()
		cut.atlas = load(extra)
		cut.region = Rect2(0 if id == "sulphur" else 128, 0, 128, 128)
		return cut
	var path := "res://assets/ui/shop-items.webp"
	if i < 0 or not ResourceLoader.exists(path):
		return null
	var a := AtlasTexture.new()
	a.atlas = load(path)
	a.region = Rect2((i % 5) * 128, (i / 5) * 128, 128, 128)
	return a


static func stock_for(room: Dictionary) -> Array:
	## What is for sale in this room: by its own id, by the door you came in at, by its name, then by its trade.
	var id := str(room.get("id", ""))
	if SHOPS.has(id):
		return SHOPS[id]
	var door := str(room.get("door", ""))
	if BY_DOOR.has(door):
		return BY_DOOR[door]
	# Any shop with a keeper, not only the old shared rooms (13 Dec: shops moved into rooms of their own sold
	# nothing, and flowers were sold nowhere). The back room at the engraver's is a story room, not a shop.
	if not id.begins_with("lm-") or id.ends_with("-back") or room.get("npc") == null:
		return []
	if BY_TRADE.has(id) and not id.begins_with("lm-shop-"):
		return BY_TRADE[id]
	var words := str(room.get("name", "")).to_lower().replace("’", " ").replace("'", " ").replace("-", " ").split(" ", false)
	for pair in BY_NAME:
		for w in words:
			if w.begins_with(str(pair[0])):     # the start of a word: "gin" is not in "lodging", "rag" not in "dragons"
				return pair[1]
	return BY_TRADE.get(id, [])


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
	# Food and drink are not swallowed at the door any more: they go in with you, to use when you choose.
	logic.wares = fight_wares(game)
	for id in ARMOUR:
		if count(game, id) > 0:
			you["max_hp"] += ARMOUR[id]
			you["hp"] += ARMOUR[id]
	if count(game, "truncheon") > 0:
		you["hit"] += Vector2i(1, 1)
	if count(game, "whistle") > 0:
		var p: Dictionary = logic.get_actor("partner")
		p["max_hp"] += 4
		p["hp"] += 4
	return said


static func summary(game) -> String:
	var parts: Array = []
	for id in ITEMS:
		var n := count(game, id)
		if n > 0:
			parts.append(ITEMS[id]["name"] + ((" ×%d" % n) if n > 1 else ""))
	return ", ".join(parts)
