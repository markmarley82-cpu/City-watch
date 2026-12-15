extends RefCounted
## Street incidents between cases (Mark, 28 Nov 2026: "it feels like just walking
## about and nothing happens"). Ported from dist/cases/street-incidents.mjs:
## a pickpocket, a brawl, a cart in the road and a lost child, and more since.
## Mark, 15 Dec: they came round in a fixed order (pickpocket every time at the start) and paid
## 1 merit each, "a repetitive slog". Now they are dealt from a shuffled deck, never the same kind
## twice running, pay 2-3, and now and then one leads on to a second step paying 5-6.
## State lives in Game.state["incidents"]; the log feeds the newspapers.

const ORDER := ["pickpocket", "brawl", "cart", "lost", "hawker", "dog", "neighbours", "singer", "barrel", "weights", "ladder", "goose",
	"unlicensed", "grudge", "preacher", "pitch"]
## Second steps: only ever reached from the outcome of another incident, never dealt.
const LEADS := {"won-pickpocket": "fence", "talk": "debt", "askdown": "candles", "knock": "candles", "guild": "fence"}
const LEAD_CHANCE := 0.4
const DAY_ONLY := ["lost", "hawker", "weights", "ladder", "goose", "preacher", "pitch"]
const NIGHT_ONLY := ["singer"]
const TYPES := {
	"pickpocket": {"title": "Stop, thief!", "speaker": "Woman with a cut purse-string",
		"alert": "“Stop, thief! He’s had my purse!”",
		"intro": "A woman is pointing at a lad edging away with something that is very clearly her purse.",
		"options": [["grab", "Grab him (fight)"], ["shout", "Shout “Stop! City Watch!”"]]},
	"brawl": {"title": "Brawl in the street", "speaker": "",
		"alert": "Shouting up ahead. Somebody has thrown the first punch.",
		"intro": "Two regulars are settling who owes whom for the last round. Fists are involved, and both are losing.",   # who they are is picked in the fight (battle_logic._other_brawlers)
		"options": [["talk", "Talk them down"], ["break", "Break it up (fight)"]]},
	"cart": {"title": "Cart in the road", "speaker": "",
		"alert": "A cart has lost a wheel and the whole street is backing up behind it.",
		"intro": "The carter is shouting at his horse, the horse is ignoring him, and the queue behind is getting creative with its language.",
		"options": [["push", "Help him get it clear"], ["ticket", "Write him a ticket for blocking the road"]]},
	"lost": {"title": "Lost child", "speaker": "Lost little lad",
		"alert": "A small boy is crying in the middle of the street.",
		"intro": "“I’ve lost me mam,” he says. “She’s got a big brown shawl and a very loud voice.”",
		"options": [["shawl", "Ask round for a woman in a brown shawl"], ["house", "Take him to the Watch House"]]},
	"hawker": {"title": "Tray in the way", "speaker": "Man with a tray", "figures": ["fish-vendor"],
		"alert": "A man with a tray of something hot has set up exactly where the pavement is narrowest.",
		"intro": "“Pies! Hot pies! Guaranteed contents!” He lowers his voice. “Don’t ask contents of what. Free to a friend in uniform?”",
		"options": [["moveon", "Move him on, politely"], ["licence", "Ask to see his street licence"], ["pie", "Buy a pie (1 coin)"]]},
	"dog": {"title": "Sausage thief", "speaker": "Butcher’s boy", "figures": ["sausage-dog", "young-citizen"],
		"alert": "A small dog comes round the corner at speed, trailing a string of sausages longer than itself.",
		"intro": "“Stop that dog!” The butcher’s boy is a long way behind and losing. The dog has stopped to look at you, sausages and all.",
		"options": [["corner", "Corner it, gently"], ["paydog", "Let it go and pay for the sausages (1 coin)"]]},
	"neighbours": {"title": "Words over a washing line", "speaker": "", "figures": ["townswoman", "p3_human_02"],
		"alert": "Two neighbours are arguing across an alley, each holding one end of the same washing line.",
		"intro": "It was her line first, and her wall, and her mother’s wall before that. The other one says the same, word for word, only louder.",
		"options": [["measure", "Pace out the alley and split it down the middle"], ["share", "Tell them to take turns, Mondays and Thursdays"]]},
	"singer": {"title": "A song at the fountain", "speaker": "Man with a bottle", "figures": ["tavern-worker"],
		"alert": "Somebody is singing. It has a great many verses and he knows nearly two of them.",
		"intro": "“Ossifer! You’re my best friend. You and this lamp-post.” He is holding on to the lamp-post as if the street were at sea.",
		"options": [["home", "Walk him home"], ["cell", "A night in the cells to sleep it off"]]},
	"barrel": {"title": "Loose barrel", "speaker": "", "figures": ["drayman"],
		"alert": "“MIND YOUR BACKS!” A barrel has got away from a drayman at the top of the hill and is picking up speed.",
		"intro": "It is coming your way, bouncing off the kerbs, with the drayman running after it and gaining nothing.",
		"options": [["stopit", "Get in front and stop it"], ["clear", "Shout the street clear and let it run"]]},
	"weights": {"title": "A thumb on the scales", "speaker": "Customer with a small bag", "figures": ["produce-vendor", "p3_human_01"],
		"alert": "A customer is holding up a very small bag of flour and a very large grievance.",
		"intro": "“A pound, he says! My cat weighs more than this and my cat is mostly opinion.” The stallholder studies the sky.",
		"options": [["testscale", "Test the scales with your own truncheon"], ["warn", "Have a quiet word with the stallholder"]]},
	"ladder": {"title": "Ladder against a window", "speaker": "Man on a ladder", "figures": ["young-citizen"],
		"alert": "A ladder is leaning against an upstairs window, and a pair of boots is halfway up it.",
		"intro": "“Window cleaner!” he says, without a bucket, a cloth or any water. “It’s a dry clean.”",
		"options": [["askdown", "Ask him down and ask whose window it is"], ["knock", "Knock on the door and see who answers"]]},
	"goose": {"title": "Goose at large", "speaker": "Farmer", "figures": ["market-goose", "farmer"],
		"alert": "A goose is walking down the middle of the street as if it owned the place, and nobody feels like arguing.",
		"intro": "“She’s for market, only she don’t agree,” says the farmer, from behind a barrow. “She’s had two porters and a priest already.”",
		"options": [["coat", "Throw your cloak over it"], ["herd", "Walk behind it, slowly, towards the market"]]},
	# From the books: the Guild licenses theft, so a thief without a licence is in trouble twice over.
	"unlicensed": {"title": "No licence", "speaker": "Shopkeeper", "figures": ["urchin", "townswoman"],
		"alert": "“He hasn’t got a licence! I asked! He just took it!”",
		"intro": "A shopkeeper has a lad by the collar. A licensed thief gives you a receipt. This one gave her a cheeky grin and a lot of running.",
		"options": [["book", "Book him for theft"], ["guild", "Walk him round to the Thieves’ Guild"]]},
	# Koom Valley is old history and old grudges (Thud!): settle it with what happened, not who they are.
	"grudge": {"title": "An old grudge", "speaker": "", "figures": ["troll", "dwarf"],
		"alert": "A troll and a dwarf are squaring up in the street, and a crowd is gathering to see who wins.",
		"intro": "“He say Koom Valley.” “I said ‘come, valued customer’!” Nobody in the crowd heard which. Everybody in the crowd has an opinion.",
		"options": [["witness", "Ask the crowd what was actually said"], ["between", "Stand between them until they cool down"]]},
	# The city has a great many small gods, and most of them have one preacher each.
	"preacher": {"title": "The word of a small god", "speaker": "Street preacher", "figures": ["p3_human_01"],
		"alert": "A preacher has set up in the middle of the road, and the carts are going round him on both sides.",
		"intro": "“Repent! The end is nigh!” He checks a scrap of paper. “Ish. Nigh-ish. Repent anyway, it does no harm.”",
		"options": [["pavement", "Move him on to the pavement"], ["listen", "Listen to the sermon"]]},
	# The Beggars' Guild keeps its pitches by street, and woe betide a beggar on somebody else's.
	"pitch": {"title": "Somebody else’s pitch", "speaker": "Beggar", "figures": ["street-beggar", "p3_human_02"],
		"alert": "Two beggars are having a very loud argument about which of them is allowed to be miserable here.",
		"intro": "“This is my pitch! Thirty years! I’m a registered Mutterer!” The other says nothing, which, he points out, is his speciality.",
		"options": [["molly", "Send them both to the Beggars’ Guild to settle it"], ["split", "Morning for one, afternoon for the other"]]},
	# Second steps.
	"fence": {"title": "Where it goes after", "speaker": "", "figures": ["pawnbroker"], "lead": true,
		"alert": "The lad let slip where he sells what he takes: a back door, three streets over. The door is open.",
		"intro": "A narrow room behind a shop. Purses, pocket-watches and a great many handkerchiefs, none of them matching, sorted with care.",
		"options": [["raid", "Go in and seize the lot"], ["watchit", "Watch the door and note who comes"]]},
	"debt": {"title": "Who owes whom", "speaker": "Barman", "figures": ["tavern-worker"], "lead": true,
		"alert": "The barman catches your sleeve. “That wasn’t about a round, officer. That was about the slate.”",
		"intro": "Behind the bar hangs a slate with a great deal of chalk on it, and one name rubbed out and written in again, larger.",
		"options": [["slate", "Go through the slate and settle it fairly"], ["lender", "Find out who’s buying up the debts"]]},
	"candles": {"title": "The sack by the ladder", "speaker": "", "figures": ["young-citizen"], "lead": true,
		"alert": "There’s a sack at the foot of the ladder, and it clinks.",
		"intro": "Two silver candlesticks, a carriage clock and somebody’s christening mug. None of it is from the house with the ladder.",
		"options": [["doors", "Knock along the street until somebody claims them"], ["claim", "Take them in for claiming at the Watch House"]]},
}
const OUTCOMES := {
	"shout": [0, 0, "He bolts round the corner and is gone. The woman says the Watch is useless, loudly, to everyone."],
	"talk": [2, 0, "You point out that the barman is watching and so is the Watch. They decide they were friends all along."],
	"push": [2, 0, "Shoulder to the tailboard, one heave, and the street flows again. The carter calls you a gentleman, possibly sarcastically."],
	"ticket": [2, 2, "He pays the fine with the expression of a man composing a letter to the Times."],
	"shawl": [3, 0, "You don’t have to ask far. You hear her three streets away. The reunion is tearful and very loud."],
	"house": [2, 0, "You leave him with Sergeant Colon, who produces a biscuit from somewhere. His mam turns up within the hour."],
	"moveon": [2, 0, "He moves ten yards down the street, which is technically on. The pavement breathes out."],
	"licence": [2, 1, "The licence is for a different man, a different street and a different year. He pays the fine in small change, warm from the tray."],
	"pie": [0, -1, "It is hot, and it is certainly a pie. You decide not to investigate further, being off the case."],
	"corner": [3, 0, "You crouch, hold out a hand and say something foolish. The dog trades the sausages for a scratch behind the ear. Most of the sausages."],
	"paydog": [2, -1, "You pay the boy. The dog watches from an alley with the look of somebody who has found a good officer and means to remember the face."],
	"measure": [3, 0, "Nine paces. Four and a half each. Neither is pleased, which is how you know it’s fair."],
	"share": [2, 0, "They agree at once, because it lets them both be cross with you instead. You leave them comparing notes."],
	"home": [3, 0, "It’s only two streets, and four verses. His wife thanks you in the voice of a woman who has done this walk herself."],
	"cell": [2, 0, "He sleeps like a baby and wakes like a much older man. Sergeant Colon charges him tuppence for the tea."],
	"stopit": [3, 0, "You brace against a horse trough and take it on the shoulder. It stops. So, briefly, does your breathing. The drayman stands you a pint’s worth of thanks."],
	"clear": [2, 0, "The street empties like a jug. The barrel runs out of hill by the bridge and comes to rest against a wall, which survives."],
	"testscale": [3, 1, "Your truncheon is regulation weight. On his scales it comes out lighter than a pork pie. He pays the fine and refills the bag."],
	"warn": [2, 0, "You mention, to nobody in particular, that the Watch owns a set of weights. The bag is topped up before you’ve finished the sentence."],
	"askdown": [2, 0, "It is, he admits, not his window. It is also, it turns out, not his ladder. He helps you carry it back."],
	"knock": [2, 0, "A large man answers the door. The boots come down the ladder a great deal faster than they went up."],
	"coat": [2, 0, "A short, loud struggle under a regulation cloak. You win on points. The cloak will need mending."],
	"herd": [3, 0, "It takes half an hour and what’s left of your dignity, but she walks into the market like a duchess, with you as the footman."],
	"book": [2, 0, "You write him up. He gives his name as “Mr Smith”, then “Mr Jones”, then gives up and gives the right one. Sergeant Colon says the Guild will be very interested to hear about him."],
	"guild": [2, 0, "The clerk at the Thieves’ Guild looks him up, finds nothing, and thanks you very politely. The lad goes very pale. You get the impression he will be applying for a licence, eventually, once he can hold a pen again."],
	"witness": [3, 0, "Three people heard “come, valued customer”. The dwarf was selling boots. The troll shakes his hand very carefully, and buys a pair."],
	"between": [2, 0, "You stand between them, which is like standing between a wall and a smaller, angrier wall. After a while they get bored and go their separate ways, muttering."],
	"pavement": [2, 0, "He moves to the pavement. The end is still nigh, he says, but it can be nigh from over here."],
	"listen": [2, 0, "You listen to the whole sermon. So does a goat. At the end he is so pleased to have had a congregation that he packs up and goes to tell his god."],
	"molly": [2, 0, "Queen Molly’s book settles it in a minute: the pitch is his, the other one is a Dribbler from two streets over who got lost. Everyone goes home miserable, as is proper."],
	"split": [2, 0, "Mornings for the Mutterer, afternoons for the silent one. They shake on it. It is the most either has earned all week."],
	"raid": [6, 2, "Forty-one purses, eleven watches and a great many handkerchiefs. The fence says he just found them. All of them. In his back room. Sergeant Colon puts a notice up for the owners."],
	"watchit": [5, 0, "You spend an hour in a doorway. Six people come and go, and you know four of them. By the morning so does Sergeant Colon."],
	"slate": [5, 1, "It takes a long time and some arithmetic, but in the end everyone owes somebody a little, and nobody owes anybody a fight. The barman stands you a cup of tea."],
	"lender": [6, 0, "A small man in a large coat has been buying up the slates of half the pubs in the street, cheap, and sending round friends to collect. He has fewer friends by the end of the afternoon."],
	"doors": [6, 0, "The fourth door claims the candlesticks, the seventh the clock, and an old lady at the end weeps over the christening mug. You are given a great deal of cake."],
	"claim": [5, 0, "They go into the claims cupboard at the Watch House. By the end of the week every one is home, and three people have written to the Times about the Watch."],
}
const QUIET := [
	"You walk the length of Broad Way. A dog follows you for a while, then thinks better of it.",
	"Nothing doing on the Street of Cunning Artificers. Somebody's clock strikes thirteen and pretends it didn't.",
	"A man sells you a hot chestnut, then tries to sell you the same chestnut back. You decline.",
	"The fog comes up off the river. Somewhere a bell rings, and nobody seems to mind.",
]

var game


func _init(g) -> void:
	game = g


func data() -> Dictionary:
	if not game.state.has("incidents"):
		game.state["incidents"] = {"done": 0, "merit": 0, "active": null, "log": [], "walks": 0}
	return game.state["incidents"]


func active():
	return data()["active"]


## What doesn't happen where: no geese in the Shades, no brawls outside the Palace.
const NOT_IN := {"rough": ["goose", "hawker", "weights", "ladder"], "grand": ["brawl", "singer", "dog", "barrel"]}


func _fits(type: String, night: bool, mood: String) -> bool:
	return not ((night and DAY_ONLY.has(type)) or (not night and NIGHT_ONLY.has(type)) or NOT_IN.get(mood, []).has(type))


func _rng(d: Dictionary, salt: String) -> RandomNumberGenerator:
	## Random, but the same for the same save at the same point, so a reload deals the same card.
	var r := RandomNumberGenerator.new()
	if not d.has("seed"):
		d["seed"] = randi()
	r.seed = hash(str(d["seed"]) + salt + str(d["done"]) + str(d.get("walks", 0)))
	return r


func _next_type(d: Dictionary, night: bool, mood := "") -> String:
	## The next card off a shuffled deck that suits the time of day and the district. Every kind comes up
	## once before any comes up twice, and never the same kind twice running.
	if d.get("lead", "") != "":
		var lead: String = d["lead"]
		d["lead"] = ""
		return lead
	var deck: Array = d.get("deck", [])
	deck = deck.filter(func(x): return ORDER.has(x))
	if deck.is_empty():
		deck = ORDER.duplicate()
		var r := _rng(d, "deck")
		for i in range(deck.size() - 1, 0, -1):
			var j := r.randi_range(0, i)
			var tmp = deck[i]
			deck[i] = deck[j]
			deck[j] = tmp
		if deck[0] == d.get("last", ""):
			deck.push_back(deck.pop_front())
	for i in deck.size():
		var type: String = deck[i]
		if type == d.get("last", "") or not _fits(type, night, mood):
			continue
		deck.remove_at(i)
		d["deck"] = deck
		d["last"] = type
		return type
	# Nothing left in the deck suits the hour: take any kind that does, other than the last.
	d["deck"] = deck
	for type in ORDER:
		if type != d.get("last", "") and _fits(type, night, mood):
			d["last"] = type
			return type
	return ORDER[0]


func walk(night := false, mood := "") -> Dictionary:
	## One stretch of the beat. Every other walk turns something up.
	var d := data()
	if d["active"] != null:
		var t0: Dictionary = TYPES[d["active"]["type"]]
		return {"found": true, "title": t0["title"], "alert": t0["alert"], "speaker": t0["speaker"], "text": t0["intro"], "options": t0["options"]}
	d["walks"] = int(d.get("walks", 0)) + 1
	if int(d["walks"]) % 2 == 1:
		var type: String = _next_type(d, night, mood)
		d["active"] = {"type": type, "stage": "open"}
		game.save_game()
		var t: Dictionary = TYPES[type]
		return {"found": true, "title": t["title"], "alert": t["alert"], "speaker": t["speaker"], "text": t["intro"], "options": t["options"]}
	game.save_game()
	return {"found": false, "text": QUIET[int(d["walks"]) / 2 % QUIET.size()]}


func choose(id: String) -> Dictionary:
	var d := data()
	var a = d["active"]
	if id == "grab":
		a["stage"] = "fight"
		game.save_game()
		return {"fight": "thief", "text": "You lunge. He drops the purse and squares up instead."}
	if id == "break":
		a["stage"] = "fight"
		game.save_game()
		return {"fight": "brawl", "text": "You wade in. Both of them turn on you, which is at least progress."}
	var o: Array = OUTCOMES[id]
	return _done(int(o[0]), int(o[1]), o[2], id)


func fight_over(result: String) -> Dictionary:
	var a = data()["active"]
	if a == null:
		# A scrap with nothing behind it (it was already dealt with): nothing more to say.
		return {"title": "", "text": "You dust yourself down." if result == "won" else "You pick yourself up.", "pay": ""}
	var won := result == "won"
	if a["type"] == "pickpocket":
		return _done(3 if won else 0, 0, "The purse goes back to its owner, who says the Watch isn’t so useless after all." if won else "He got away with the purse. Not your finest minute.", "won" if won else "lost")
	return _done(3 if won else 0, 0, "Two sore heads, one lesson learned. The street gives you a smattering of applause." if won else "They both legged it while you were picking yourself up.", "won" if won else "lost")


func _done(merit: int, coins: int, text: String, how: String) -> Dictionary:
	var d := data()
	var type: String = d["active"]["type"]
	d["done"] = int(d["done"]) + 1
	d["merit"] = int(d["merit"]) + merit
	var log: Array = d["log"]
	log.append({"n": d["done"], "type": type, "how": how, "at": Time.get_unix_time_from_system()})
	d["log"] = log.slice(-5)
	d["active"] = null
	# Now and then a good outcome leads on to a second step, met on the next stretch of the beat.
	var lead_key := how + "-" + type if how == "won" else how
	var told := ""
	if LEADS.has(lead_key) and not TYPES[type].get("lead", false) and _rng(d, "lead").randf() < LEAD_CHANCE:
		d["lead"] = LEADS[lead_key]
		d["walks"] = int(d.get("walks", 0)) + (1 if int(d.get("walks", 0)) % 2 == 1 else 0)   # the very next stretch turns it up
		told = "\n\n" + str(TYPES[LEADS[lead_key]]["alert"])
	text += told
	game.state["merit"] = game.merit() + merit
	game.state["coins"] = maxi(0, game.coins() + coins)
	game.save_game()
	var pay: Array = []
	if merit > 0:
		pay.append("+%d merit" % merit)
	if coins > 0:
		pay.append("+%d coins" % coins)
	return {"title": TYPES[type]["title"], "text": text, "pay": ", ".join(pay)}
