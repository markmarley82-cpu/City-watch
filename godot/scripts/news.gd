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


func edition(paper: String) -> Dictionary:
	var key := edition_key()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d|%s" % [key, paper])
	var news: Array = editorial["news"][paper].duplicate()
	_shuffle(news, rng)
	# Put pictures where they'll be seen: at least two illustrated stories in the four.
	var pictured := news.filter(func(x): return x.has("illustration"))
	var plain := news.filter(func(x): return not x.has("illustration"))
	var picked: Array = pictured.slice(0, 2) + plain.slice(0, 2)
	var out := {
		"paper": paper,
		"number": 1000 + key,
		"watch": watch_stories(paper),
		"news": picked,
		"letters": _pick(editorial["letters"], 1, rng),
		"notices": _pick(editorial["notices"], 2, rng),
		"classifieds": _pick(editorial["classifieds"], 5, rng),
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
	## Newest first, at most two, so the paper still has room for the rest of the city.
	var items: Array = []
	var b = game.state.get("bridge")
	if b != null and b["status"] == "filed":
		items.append({"at": float(b.get("filedAt", 0)), "story": _bridge_story(b, paper)})
	for id in game.state["completed"]:
		var rec: Dictionary = game.state["completed"][id]
		items.append({"at": float(rec.get("at", 0)), "story": _case_story(id, rec, paper)})
	items.sort_custom(func(x, y): return x["at"] > y["at"])
	var out: Array = []
	for it in items.slice(0, 2):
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
	return {"headline": copy[0], "body": copy[1], "picture": "story-river.webp", "watch": true}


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


func _case_story(id: String, rec: Dictionary, paper: String) -> Dictionary:
	var summary := str(rec.get("summary", "")).strip_edges()
	var full: bool = rec.get("outcome") == "full"
	if paper == "times":
		var body := "The City Watch reports: " + summary
		body += (" The matter is now closed." if full else " The Watch says enquiries continue.")
		return {"headline": str(rec["title"]), "body": body, "picture": "", "watch": true}
	var pool: Array = INQUIRER_FULL if full else INQUIRER_PARTIAL
	var pick: Array = pool[abs(hash(id)) % pool.size()]
	var title := str(rec["title"]).to_upper()
	return {"headline": title + ": " + pick[0], "body": summary + " " + pick[1], "picture": "", "watch": true}
