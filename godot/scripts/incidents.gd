extends RefCounted
## Street incidents between cases (Mark, 28 Nov 2026: "it feels like just walking
## about and nothing happens"). Ported from dist/cases/street-incidents.mjs:
## a pickpocket, a brawl, a cart in the road and a lost child, taken in turn.
## Two of them can turn into fights. Each pays a little merit.
## State lives in Game.state["incidents"]; the log feeds the newspapers.

const ORDER := ["pickpocket", "brawl", "cart", "lost"]
const TYPES := {
	"pickpocket": {"title": "Stop, thief!", "speaker": "Woman with a cut purse-string",
		"alert": "“Stop, thief! He’s had my purse!”",
		"intro": "A woman is pointing at a lad edging away with something that is very clearly her purse.",
		"options": [["grab", "Grab him (fight)"], ["shout", "Shout “Stop! City Watch!”"]]},
	"brawl": {"title": "Brawl in the street", "speaker": "",
		"alert": "Shouting up ahead. Somebody has thrown the first punch.",
		"intro": "A docker and a dwarf are arguing about who owes whom for the last round. Fists are involved.",
		"options": [["talk", "Talk them down"], ["break", "Break it up (fight)"]]},
	"cart": {"title": "Cart in the road", "speaker": "",
		"alert": "A cart has lost a wheel and the whole street is backing up behind it.",
		"intro": "The carter is shouting at his horse, the horse is ignoring him, and the queue behind is getting creative with its language.",
		"options": [["push", "Help him get it clear"], ["ticket", "Write him a ticket for blocking the road"]]},
	"lost": {"title": "Lost child", "speaker": "Lost little lad",
		"alert": "A small boy is crying in the middle of the street.",
		"intro": "“I’ve lost me mam,” he says. “She’s got a big brown shawl and a very loud voice.”",
		"options": [["shawl", "Ask round for a woman in a brown shawl"], ["house", "Take him to the Watch House"]]},
}
const OUTCOMES := {
	"shout": [0, 0, "He bolts round the corner and is gone. The woman says the Watch is useless, loudly, to everyone."],
	"talk": [1, 0, "You point out that the barman is watching and so is the Watch. They decide they were friends all along."],
	"push": [1, 0, "Shoulder to the tailboard, one heave, and the street flows again. The carter calls you a gentleman, possibly sarcastically."],
	"ticket": [1, 2, "He pays the fine with the expression of a man composing a letter to the Times."],
	"shawl": [1, 0, "You don’t have to ask far. You hear her three streets away. The reunion is tearful and very loud."],
	"house": [1, 0, "You leave him with Sergeant Colon, who produces a biscuit from somewhere. His mam turns up within the hour."],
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


func walk() -> Dictionary:
	## One stretch of the beat. Every other walk turns something up.
	var d := data()
	if d["active"] != null:
		var t0: Dictionary = TYPES[d["active"]["type"]]
		return {"found": true, "title": t0["title"], "alert": t0["alert"], "speaker": t0["speaker"], "text": t0["intro"], "options": t0["options"]}
	d["walks"] = int(d.get("walks", 0)) + 1
	if int(d["walks"]) % 2 == 1:
		var type: String = ORDER[int(d["done"]) % ORDER.size()]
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
	var won := result == "won"
	if a["type"] == "pickpocket":
		return _done(2 if won else 0, 0, "The purse goes back to its owner, who says the Watch isn’t so useless after all." if won else "He got away with the purse. Not your finest minute.", "won" if won else "lost")
	return _done(2 if won else 0, 0, "Two sore heads, one lesson learned. The street gives you a smattering of applause." if won else "They both legged it while you were picking yourself up.", "won" if won else "lost")


func _done(merit: int, coins: int, text: String, how: String) -> Dictionary:
	var d := data()
	var type: String = d["active"]["type"]
	d["done"] = int(d["done"]) + 1
	d["merit"] = int(d["merit"]) + merit
	var log: Array = d["log"]
	log.append({"n": d["done"], "type": type, "how": how, "at": Time.get_unix_time_from_system()})
	d["log"] = log.slice(-5)
	d["active"] = null
	game.state["merit"] = game.merit() + merit
	game.state["coins"] = game.coins() + coins
	game.save_game()
	var pay: Array = []
	if merit > 0:
		pay.append("+%d merit" % merit)
	if coins > 0:
		pay.append("+%d coins" % coins)
	return {"title": TYPES[type]["title"], "text": text, "pay": ", ".join(pay)}
