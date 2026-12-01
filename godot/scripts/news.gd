extends RefCounted
## The morning papers: which stories go in today's Times and Inquirer.
## Ambient city copy comes from data/editorial.json (the browser game's own,
## all game-original). The Watch stories write up what you actually did: the
## Bridge case (ported from dist/newspapers/watch-news.mjs) and every City case
## you've filed. Stories are reading only: they never give evidence or merit.

const PAPERS := {
	"times": {"name": "The Ankh-Morpork Times", "motto": "THE TRUTH SHALL MAKE YE FRET", "price": "One penny"},
	"inquirer": {"name": "The Ankh-Morpork Inquirer", "motto": "", "price": "Half a penny. Worth it."},
}

var editorial: Dictionary
var game


func _init(g) -> void:
	game = g
	editorial = JSON.parse_string(FileAccess.get_file_as_string("res://data/editorial.json"))


func edition_key() -> int:
	## A new edition every time you file something.
	var n: int = game.state["completed"].size()
	var b = game.state.get("bridge")
	if b != null and b["status"] == "filed":
		n += 1
	return n


func rank_level() -> int:
	return game.rank_level()


func edition(paper: String) -> Dictionary:
	## The front page: the city's news leads, and your doings take a place that
	## grows with your rank. Small cases start as a line "In Brief"; the bigger
	## the case and the higher your rank, the further up the page it goes.
	var key := edition_key()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d|%s" % [key, paper])
	var news: Array = editorial["news"][paper].duplicate()
	_shuffle(news, rng)
	var pictured := news.filter(func(x): return x.has("illustration"))
	var plain := news.filter(func(x): return not x.has("illustration"))
	# Slots on the page: lead (3), second (2), side story (1). Anything else is "In Brief" (0).
	var slots := {3: pictured[0], 2: plain[0], 1: pictured[1]}
	var taken := {}
	var brief: Array = []
	var level := rank_level()
	for w in watch_stories(paper):
		var place: int = clampi(int(w["weight"]) + level, 0, 3)
		while place > 0 and taken.has(place):
			place -= 1
		if place == 0:
			if brief.size() < 3:
				brief.append(w)
			continue
		taken[place] = true
		slots[place] = w
	var out := {
		"paper": paper,
		"number": 1000 + key,
		"lead": slots[3],
		"second": slots[2],
		"side": slots[1],
		"brief": brief,
		# Spare city stories for the Times' extra columns and the Inquirer's "Inside" strip.
		"more": pictured.slice(2, 4) + plain.slice(1, 4),
		"letters": _pick(editorial["letters"], 2, rng),
		"notices": _pick(editorial["notices"], 2, rng),
		"classifieds": _pick(editorial["classifieds"], 10, rng),
		"vegetable": null,
	}
	if paper == "times" and (key % 3 == 0):
		out["vegetable"] = _pick(editorial["vegetables"], 1, rng)[0]
	return out


func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


func _pick(rows: Array, count: int, rng: RandomNumberGenerator) -> Array:
	var pool := rows.duplicate()
	_shuffle(pool, rng)
	return pool.slice(0, count)


# ---------------------------------------------------------------- what you did

func watch_stories(paper: String) -> Array:
	## Newest first, at most four. Each has a weight: 0 for a small case, 1 for a big one.
	var items: Array = []
	var b = game.state.get("bridge")
	if b != null and b["status"] == "filed":
		items.append({"at": float(b.get("filedAt", 0)), "story": _bridge_story(b, paper)})
	for id in game.state["completed"]:
		var rec: Dictionary = game.state["completed"][id]
		items.append({"at": float(rec.get("at", 0)), "story": _case_story(id, rec, paper)})
	var inc = game.state.get("incidents")
	if inc != null and not inc["log"].is_empty():
		var last: Dictionary = inc["log"][-1]
		var copy = INCIDENT.get(last["type"], {}).get(last["how"], {}).get(paper)
		if copy != null:
			var lead_in: String = copy[1].get_slice(".", 0)
			items.append({"at": float(last["at"]), "story": {"headline": copy[0], "body": copy[1], "picture": {"pickpocket": "story-watch-pickpocket.webp", "brawl": "story-watch-brawl.webp", "cart": "story-watch-cart.webp", "lost": "story-watch-lost-child.webp"}.get(last["type"], ""), "watch": true, "weight": 0, "brief": copy[0].capitalize() + ". " + lead_in + "."}})
	items.sort_custom(func(x, y): return x["at"] > y["at"])
	var out: Array = []
	for it in items.slice(0, 4):
		out.append(it["story"])
	return out


func _bridge_story(c: Dictionary, paper: String) -> Dictionary:
	var how = c.get("confront")
	var t: Array
	var i: Array
	match how:
		"arrested":
			t = ["False Watchman Arrested on Brass Bridge", "A man calling himself Mr Hobb, who charged carters a toll to cross a bridge that was never closed, has been arrested by the City Watch. The notice he posted was a forgery. The bridge is open."]
			i = ["FAKE COPPER NICKED ON BRIDGE!", "Real Watch collars pretend Watch! “His badge was painted on,” says carter. Our question: if you can’t tell the difference, what does that say about the real ones?"]
		"escaped":
			t = ["Bridge Toll Man Sought", "The Watch is looking for a man who charged carters to cross Brass Bridge using a forged closure notice. The bridge is open."]
			i = ["BRIDGE CROOK GIVES WATCH THE SLIP", "Toll-taker legs it. Watch “confident” of arrest. We are less confident."]
		"repaid":
			t = ["Bridge Tolls Repaid", "Carters charged to cross Brass Bridge under a forged notice have had their money returned. The Watch says the matter is closed."]
			i = ["WATCH LETS BRIDGE CROOK PAY UP AND WALK", "Is crime now just a loan? Carters have their money back. Our readers want more."]
		_:
			t = ["Brass Bridge Open Again", "The Watch removed a forged notice that had closed Brass Bridge to carts."]
			i = ["BRIDGE OPEN, QUESTIONS REMAIN", "Who printed the notice? Who stamped it upside down? Why won’t anyone tell the Inquirer?"]
	var copy: Array = i if paper == "inquirer" else t
	return {"headline": copy[0], "body": copy[1], "picture": "story-watch-bridge-arrest.webp" if how == "arrested" else "story-watch-house.webp", "watch": true, "weight": 1,
		"brief": copy[0] + ". " + copy[1].get_slice(".", 0) + "."}


## Street incident copy, from dist/newspapers/watch-news.mjs.
const INCIDENT := {
	"pickpocket": {
		"won": {
			"times": [
				"PURSE RETURNED IN STREET ARREST",
				"A pickpocket was detained by a Watch officer yesterday after a brief struggle. The purse was returned to its owner, who declined to comment beyond “about time”."
			],
			"inquirer": [
				"COPPER COLLARS CUTPURSE!",
				"“He went down like a sack of turnips,” says delighted eyewitness. Thief now enjoying the Watch House’s famous hospitality. Is the tide turning? (Probably not.)"
			]
		},
		"lost": {
			"times": [
				"THIEF ESCAPES WATCH OFFICER",
				"A pickpocket escaped a Watch officer yesterday. The Watch says enquiries continue."
			],
			"inquirer": [
				"WATCH FUMBLE: THIEF STROLLS OFF",
				"Our reader saw a Watchman fall over his own feet while a cutpurse waved goodbye. Your taxes at work."
			]
		},
		"shout": {
			"times": [
				"PICKPOCKET EVADES PURSUIT",
				"A shouted challenge from a Watch officer failed to stop a pickpocket yesterday."
			],
			"inquirer": [
				"“USELESS!” SAYS PURSE VICTIM",
				"Woman robbed in broad daylight while Watchman “shouted at him a bit”. Is shouting the new policing?"
			]
		}
	},
	"brawl": {
		"won": {
			"times": [
				"STREET BRAWL ENDED BY WATCH",
				"Two men were separated by a Watch officer after a dispute over a bar bill. Both were later released with advice."
			],
			"inquirer": [
				"ONE COPPER, TWO SORE HEADS",
				"Docker and dwarf both flattened in single bout! “I’ve paid for worse shows,” says passer-by."
			]
		},
		"lost": {
			"times": [
				"BRAWLERS LEAVE BEFORE ARREST",
				"A street fight ended before the Watch could make an arrest."
			],
			"inquirer": [
				"BRAWLERS BEAT WATCHMAN, THEN GO FOR A PINT",
				"Witnesses report both men “were still arguing about who’d buy”."
			]
		},
		"talk": {
			"times": [
				"WORDS, NOT FISTS",
				"A Watch officer calmed a street argument yesterday without anyone needing a doctor."
			],
			"inquirer": [
				"WATCHMAN TALKS BRAWLERS INTO HUG",
				"Is this the softest copper in the city? We investigate. (He was very polite.)"
			]
		}
	},
	"cart": {
		"push": {
			"times": [
				"TRAFFIC MOVING AGAIN",
				"A Watch officer helped clear a broken cart from a busy street."
			],
			"inquirer": [
				"COPPER PUTS HIS BACK INTO IT",
				"Watchman spotted doing actual work. Horse unimpressed."
			]
		},
		"ticket": {
			"times": [
				"CARTER FINED FOR OBSTRUCTION",
				"A carter was fined for blocking a public street. He has written to us. At length."
			],
			"inquirer": [
				"WATCH SQUEEZES HONEST CARTER",
				"Wheel falls off, Watch hands him a bill. “Typical,” says everybody."
			]
		}
	},
	"lost": {
		"shawl": {
			"times": [
				"CHILD RETURNED TO MOTHER",
				"A Watch officer reunited a lost boy with his mother. She was heard some distance away."
			],
			"inquirer": [
				"TEARS AS LOST LAD FOUND",
				"“She’s got a voice on her,” says Watchman, rubbing ears."
			]
		},
		"house": {
			"times": [
				"LOST BOY SAFE AT WATCH HOUSE",
				"A lost child was looked after at the Watch House until his mother arrived."
			],
			"inquirer": [
				"BOY GETS BISCUIT FROM SERGEANT",
				"Sergeant’s secret biscuit supply revealed! Where does he keep them? We demand answers."
			]
		}
	}
}


const INQUIRER_FULL := [
	["WATCH SOLVES ONE!", "Our readers were as surprised as we were."],
	["COPPERS GET THERE IN THE END", "It took them long enough, says everyone we asked."],
	["CASE CLOSED, SAYS WATCH", "The Inquirer will believe it when it stays closed."],
]
const INQUIRER_PARTIAL := [
	["WATCH SHRUGS", "Half a result is better than none, says the Watch. Our readers disagree."],
	["“ENQUIRIES CONTINUE”", "The two most dreaded words in policing. We asked what they're enquiring into. They didn't say."],
	["NEARLY THERE, COPPERS!", "A partial report has been filed. The rest, presumably, is in the post."],
]


## Case engravings by subject (issue #44); the Watch House until they arrive.
const CASE_PICTURES := {"clock": "clock", "bell": "clock", "chime": "clock", "river": "river", "fish": "river",
	"forged": "forgery", "permit": "forgery", "tax": "forgery", "fine": "forgery", "pie": "food", "bread": "food",
	"phantom": "ghost", "disappearing": "ghost", "portrait": "portrait", "bookseller": "portrait"}


static func case_picture(title: String) -> String:
	var t := title.to_lower()
	for k in CASE_PICTURES:
		if t.contains(k):
			var f: String = "story-case-%s.webp" % CASE_PICTURES[k]
			if ResourceLoader.exists("res://assets/news/" + f):
				return f
	return "story-watch-house.webp"


func _case_story(id: String, rec: Dictionary, paper: String) -> Dictionary:
	var summary := str(rec.get("summary", "")).strip_edges()
	var full: bool = rec.get("outcome") == "full"
	if paper == "times":
		var body := "The City Watch reports: " + summary
		body += (" The matter is now closed." if full else " The Watch says enquiries continue.")
		return {"headline": str(rec["title"]), "body": body, "picture": case_picture(str(rec["title"])), "watch": true, "weight": 0,
			"brief": str(rec["title"]) + ". " + summary}
	var pool: Array = INQUIRER_FULL if full else INQUIRER_PARTIAL
	var pick: Array = pool[abs(hash(id)) % pool.size()]
	var title := str(rec["title"]).to_upper()
	return {"headline": title + ": " + pick[0], "body": summary + " " + pick[1], "picture": case_picture(str(rec["title"])), "watch": true, "weight": 0,
		"brief": pick[0] + " " + summary}
