extends RefCounted
## Townspeople for the streets: the browser game's own street figures
## (dist/assets/characters-drawn-v1, 6×9 sheets, rows idle/walk/...), each with
## a few things to say if you stop them. Lines are game-original.

const PEOPLE := [
	{"id": "wizard", "walk_right": true, "name": "Senior wizard", "cell": Vector2i(320, 448), "foot": Vector2(147, 425), "visible": 350.0, "height": 60.0,
		"lines": ["“Is it lunch? It feels like lunch. It has felt like lunch since breakfast.”", "“Magic? Good heavens, no. We mostly try not to do any. It’s safer for everyone.”"]},
	{"id": "student-wizard", "walk_right": true, "name": "Student wizard", "cell": Vector2i(320, 448), "foot": Vector2(149, 425), "visible": 330.0, "height": 55.0,
		"lines": ["“I’m not lost. I’m revising geography. On foot.”", "“If a wizard asks, you haven’t seen me. If a different wizard asks, also that.”"]},
	{"id": "docker", "walk_right": true, "name": "Docker", "cell": Vector2i(320, 448), "foot": Vector2(148, 425), "visible": 338.0, "height": 59.0,
		"lines": ["“Mind the hook, officer. It’s not for you. Probably.”", "“Three ships in and one tally book. Somebody’s sums are going to hurt by tonight.”"]},
	{"id": "drover", "walk_right": true, "name": "Drover", "cell": Vector2i(320, 448), "foot": Vector2(148, 425), "visible": 334.0, "height": 58.0,
		"lines": ["“Forty head in at dawn. Thirty-nine by breakfast. I’m not accusing the city, I’m just counting.”", "“You get used to the smell. Then you go home and the country smells wrong.”"]},
	{"id": "clerk-woman", "walk_right": true, "name": "Counting-house clerk", "cell": Vector2i(320, 448), "foot": Vector2(145, 425), "visible": 315.0, "height": 55.0,
		"lines": ["“If it isn’t in the ledger it didn’t happen, and if it is, it happened twice and somebody owes interest.”", "“I can’t stop, the quarter closes at noon. It closes at noon every day, somewhere.”"]},
	{"id": "seamstress", "walk_right": true, "name": "Needlewoman", "cell": Vector2i(320, 448), "foot": Vector2(154, 425), "visible": 310.0, "height": 55.0,
		"lines": ["“A real one, officer. With a real needle. Somebody has to do the hems.”", "“That tunic’s been let out twice. I can tell. I can always tell.”"]},
	{"id": "watchman-beat", "walk_right": true, "name": "Constable on the beat", "cell": Vector2i(320, 448), "foot": Vector2(146, 425), "visible": 351.0, "height": 58.0,
		"lines": ["“All quiet. Which in this city means somebody’s being quiet on purpose.”", "“Twelve o’clock and all’s well. Well. All’s the usual.”"]},
	{"id": "nobleman", "walk_right": true, "name": "Gentleman of Ankh", "cell": Vector2i(320, 448), "foot": Vector2(160, 425), "visible": 358.0, "height": 60.0,
		"lines": ["“The Watch? In daylight? Has something happened to someone who matters?”", "“My man will give you a statement. He gives all my statements.”"]},
	{"id": "farmer", "name": "Farmer in from the country", "cell": Vector2i(320, 448), "foot": Vector2(155, 428), "visible": 340.0, "height": 58.0,
		"lines": ["“Cabbages. Two cartloads. Don't ask me what the third cart's for.”", "“Is it always this noisy? Back home the loudest thing's the cows.”"]},
	{"id": "townswoman", "name": "Townswoman", "cell": Vector2i(320, 448), "foot": Vector2(144, 428), "visible": 340.0, "height": 55.0,
		"lines": ["“If you're looking for trouble, officer, try the Shades. If you're looking for a bargain, also the Shades, but bring a friend.”", "“My husband says the Watch never does anything. I tell him at least they do it in uniform.”"]},
	{"id": "fish-vendor", "name": "Fish seller", "cell": Vector2i(320, 448), "foot": Vector2(152, 428), "visible": 340.0, "height": 56.0,
		"lines": ["“Fresh this morning! Well. Fresh this week.”", "“You lot moved me on twice yesterday. I've moved back. Saves us all the walk.”"]},
	{"id": "produce-vendor", "name": "Market porter", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 340.0, "height": 57.0,
		"lines": ["“Mind your back, officer, mind your back! No, the other back.”", "“Somebody's been nicking turnips off the barrows. I'm not saying who. I'm saying it's not me.”"]},
	{"id": "scholar", "name": "Wandering scholar", "cell": Vector2i(320, 448), "foot": Vector2(148, 428), "visible": 340.0, "height": 57.0,
		"lines": ["“I'm told this square is three hundred years old. Parts of the pavement certainly feel it.”", "“Fascinating. Every street in this city leads somewhere you didn't mean to go.”"]},
	{"id": "urchin", "name": "Street urchin", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 225.0, "height": 40.0,
		"lines": ["“Wasn't me.” You hadn't asked.", "“Carry your message for a penny, guv? Two pennies and I'll even deliver it.”"]},
	{"id": "dwarf", "name": "Dwarf on an errand", "cell": Vector2i(320, 448), "foot": Vector2(156, 426), "visible": 236.0, "height": 42.0,
		"lines": ["“Busy. Sorry. Very busy. Got a very important nothing to get to.”", "“You want to stop someone, try the tall ones. They're easier to find.”"]},
	{"id": "troll", "name": "Troll labourer", "cell": Vector2i(320, 448), "foot": Vector2(146, 428), "visible": 419.0, "height": 78.0,
		"lines": ["“Hello, officer. I am being very law-abiding today. Ask anyone. Ask dem quick.”", "“Is cold. Is good for thinking. I am thinking about lunch.”"]},
	{"id": "young-citizen", "name": "Apprentice on a delivery", "cell": Vector2i(320, 448), "foot": Vector2(154, 428), "visible": 340.0, "height": 54.0,
		"lines": ["“Can't stop, I'm late. I'm always late. My master says it's the only thing I'm reliable at.”"]},
	{"id": "tavern-worker", "name": "Pot-boy from the tavern", "cell": Vector2i(320, 448), "foot": Vector2(152, 428), "visible": 340.0, "height": 56.0,
		"lines": ["“Fetching ice. Don't ask what for. Nobody ever tells me what for.”"]},
	{"id": "p3_human_01", "name": "Passer-by", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 340.0, "height": 58.0,
		"lines": ["“Lovely day for it.” For what, they don't say.", "“Is that the new Watch uniform? It's very... issued.”"]},
	{"id": "p3_human_02", "name": "Woman with a basket", "cell": Vector2i(320, 448), "foot": Vector2(157, 428), "visible": 340.0, "height": 55.0,
		"lines": ["“Eggs. Mind the eggs. I've carried them halfway across the city and they've only broken twice.”"]},
	{"id": "goblin", "name": "Goblin rag-and-bone man", "cell": Vector2i(320, 448), "foot": Vector2(161, 428), "visible": 200.0, "height": 38.0,
		"lines": ["“Anything you don't want, officer? Anything at all? I collect it professionally.”"]},
	{"id": "igor", "name": "Polite stranger", "cell": Vector2i(320, 448), "foot": Vector2(156, 428), "visible": 340.0, "height": 55.0,
		"lines": ["“Good afternoon. If you ever need a spare anything, I know a man. The man is me.”"]},
	{"id": "dibbler", "name": "Dibbler", "cell": Vector2i(320, 448), "foot": Vector2(156, 428), "visible": 340.0, "height": 56.0, "one": true,
		"lines": ["“Sausage in a bun, officer? Hot. Well, warm. Well, it’s been near something warm.”", "“Special price for the Watch. Same as everyone else’s, but I say it nicer.”", "“You want onions? Onions are extra. Everything is extra. It’s how I stay so reasonable.”"]},
	{"id": "gaspode", "name": "Small scruffy dog", "cell": Vector2i(320, 448), "foot": Vector2(171, 428), "visible": 112.0, "height": 19.0, "one": true,
		"lines": ["The dog looks up at you. “Woof,” it says, quite distinctly, in the manner of someone reading it off a card.", "It scratches, yawns, and gives you the look of a dog who knows where you buried things.", "“Don’t mind me,” says a voice from about knee height. When you look down, there is only the dog."]},
	# Mark's cameo (#510): Wee Dee, a Nac Mac Feegle, rides his dog Teddy like a horse.
	{"id": "teddy-wee-dee", "name": "Wee Dee", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 131.0, "height": 22.0, "one": true,
		"lines": ["He’s small, but I would not mess with him."]},
	{"id": "foul-ole-ron", "name": "Foul Ole Ron", "papers": "times", "cell": Vector2i(320, 448), "foot": Vector2(154, 428), "visible": 340.0, "height": 56.0, "one": true, "not": ["grand"],
		"lines": ["He mutters something long and private at a lamp-post, then nods to you as one professional to another.", "The smell arrives a moment before he does, and stays a moment after.", "He presses a damp newspaper on you, changes his mind, and takes it back."]},
	{"id": "coffin-henry", "name": "Coffin Henry", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 340.0, "height": 56.0, "one": true, "papers": "times", "not": ["grand"],
		"lines": []},
	{"id": "duck-man", "name": "The Duck Man", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 340.0, "height": 56.0, "one": true, "papers": "times",
		"lines": []},
	{"id": "inquirer-seller", "name": "Inquirer seller", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 340.0, "height": 56.0, "one": true, "papers": "inquirer",
		"lines": []},
	{"id": "moist-von-lipwig", "name": "The Postmaster", "cell": Vector2i(320, 448), "foot": Vector2(148, 428), "visible": 340.0, "height": 57.0, "one": true, "only": ["centre", "d09", "watch-square"],
		"lines": ["“Officer! Lovely day for a letter. Have you written to anyone lately? You should. They’d be thrilled.”", "“The Post Office never closes, never sleeps and never loses anything. One of those is nearly true.”"]},
	{"id": "opening-trader", "name": "Pie seller", "cell": Vector2i(320, 448), "foot": Vector2(178, 428), "visible": 340.0, "height": 56.0,
		"lines": ["“Pies! Hot pies! Meat in every one, mostly!”", "“You look like a man who's missed his breakfast. Everyone in the Watch does.”"]},
	{"id": "opening-clerk", "name": "Fussy clerk", "cell": Vector2i(320, 448), "foot": Vector2(152, 428), "visible": 339.0, "height": 57.0,
		"lines": ["“I count the carts, officer. Somebody has to. Seventeen this hour, and one of them was a wheelbarrow, which I counted under protest.”"]},
	# The lived-in city (Mark, 15 Dec 2026; art #520). Each waits for its sheet before it walks the streets.
	{"id": "troll-hauler", "new": true, "walk_right": true, "name": "Old troll hauler", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 408.0, "height": 80.0,
		"lines": ["“Sack of flour. Is light. Everything is light, when you is old as me.”", "“I carry dis for forty years. Before dat, I was a bit of a cliff.”"]},
	{"id": "troll-young", "new": true, "walk_right": true, "name": "Young troll", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 415.0, "height": 72.0,
		"lines": ["“My mum say I gotta wear the waistcoat. My mum is a mountain. I wear the waistcoat.”", "*crunch* “Coke. Want some?” He holds out a lump of it, kindly."]},
	{"id": "troll-woman", "new": true, "walk_right": true, "name": "Troll matron", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 413.0, "height": 76.0,
		"lines": ["“You seen my boy? Small. Waistcoat. Eating somethin’ he shouldn’t.”", "“Is nice to see a copper. Is nicer when he not looking for my boy.”"]},
	{"id": "dwarf-woman", "new": true, "walk_right": true, "name": "Dwarf merchant", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 240.0, "height": 43.0,
		"lines": ["“Three for a dollar is robbery. Four for a dollar is business. Five and we’re friends.”", "“He says he’s a dwarf of the old ways. I say the old ways didn’t pay rent.”"]},
	{"id": "dwarf-elder", "new": true, "walk_right": true, "name": "Old dwarf", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 237.0, "height": 42.0,
		"lines": ["“Hear that? Hollow under there. Somebody’s been digging. Somebody always has, in this city.”", "“I remember when this street was a hole. It was a better hole than it is a street.”"]},
	{"id": "dwarf-apprentice", "new": true, "walk_right": true, "name": "Dwarf apprentice", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 237.0, "height": 41.0,
		"lines": ["“Twenty per cent goes home to the mine. Mum says I’m doing very well. Mum says that to everyone.”", "“I’m to fetch a left-handed hammer. I’m starting to think there isn’t one.”"]},
	{"id": "lamplighter", "new": true, "walk_right": true, "name": "Lamplighter", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 339.0, "height": 58.0,
		"lines": ["“Up at dusk, down at dawn. I see more of this city than you lot do. I see it from higher up, too.”", "“Somebody’s been pinching the wicks again. Nobody steals the light. They steal what makes it.”"]},
	{"id": "street-sweeper", "new": true, "walk_right": true, "name": "Doorstep sweeper", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 344.0, "height": 56.0,
		"lines": ["“Sweep it in the morning, it’s back by noon. Sweep it at noon, it’s back by tea. I’m on a winning streak.”", "“Mind where you tread, officer. I mean that kindly and also as a warning.”"]},
	{"id": "washerwoman", "new": true, "walk_right": true, "name": "Washerwoman", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 343.0, "height": 55.0,
		"lines": ["“Wash it in the Ankh? Gods, no. I wash it in rainwater and pray.”", "“If you see a pair of drawers on a lamp-post, they’re mine and the wind’s a thief.”"]},
	{"id": "street-preacher", "new": true, "walk_right": true, "name": "Street preacher", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 342.0, "height": 57.0,
		"lines": ["“Have you heard the word of my god? No? Nor has he, yet. I’m working up to it.”", "“There are a great many gods in this city, officer. Mine is the small one at the back.”"]},
	{"id": "clacks-runner", "new": true, "walk_right": true, "name": "Clacks runner", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 226.0, "height": 39.0,
		"lines": ["“Message for a Mr… Mr… I can read it, I just can’t read his handwriting, and it came by clacks.”", "“From the tower to your door in an hour, or my feet hurt.”"]},
	{"id": "gentlewoman", "new": true, "walk_right": true, "name": "Lady of quality", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 340.0, "height": 56.0, "not": ["rough"],
		"lines": ["“The Watch? Here? How reassuring. How very… visible.”", "“I am waiting for my carriage, officer. I have been waiting since Tuesday.”"]},
	{"id": "goblin-porter", "new": true, "walk_right": true, "name": "Goblin porter", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 348.0, "height": 39.0,
		"lines": ["“Carry anything, anywhere. Fair price. Fair price means the same price as anybody else.”", "“They used to shut the door on us. Now they shut it after us. That is progress, officer.”"]},
	{"id": "golem", "new": true, "walk_right": true, "name": "Golem labourer", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 354.0, "height": 66.0,
		"lines": ["He writes on his slate and holds it up: I AM ON MY BREAK. I BOUGHT IT MYSELF.", "He writes slowly, with care: GOOD AFTERNOON, OFFICER. THE WORK IS GOOD TODAY."]},
	{"id": "child-ball", "new": true, "walk_right": true, "name": "Lad with a rag ball", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 228.0, "height": 39.0,
		"lines": ["“Dolly Sisters for ever! Don’t tell me mam, she’s Dimwell.”", "“It’s not a window if it’s already broken, is it, officer?”"]},
	{"id": "child-hopscotch", "new": true, "walk_right": true, "name": "Girl at hopscotch", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 222.0, "height": 38.0,
		"lines": ["“You’re standing on seven. You can’t stand on seven, it’s mine.”", "“Are you a real copper? Have you got a real truncheon? Have you ever hit a troll?”"]},
	# Side quest folk (art #520 C) who also walk the streets.
	{"id": "librarian", "new": true, "walk_right": true, "name": "The Librarian", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 252.0, "height": 46.0, "one": true,
		"lines": ["He looks at you over an armful of books. “Ook,” he says, which covers it.", "He knuckles past with great dignity. You find you have stepped aside without being asked."]},
	{"id": "swamp-dragon", "new": true, "walk_right": true, "name": "Loose swamp dragon", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 120.0, "height": 20.0, "one": true,
		"lines": ["It hiccups. A small green flame comes out, mostly from the front.", "It sniffs your boots hopefully, in case they are coal, and looks let down."]},
	{"id": "vampire-ribbon", "new": true, "walk_right": true, "name": "Polite vampire", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 341.0, "height": 57.0, "not": ["rough"],
		"lines": ["He lifts his hat. “Good day, officer. League of Temperance. Eleven years, three months, and four days.”", "His eyes go to your neck, then very firmly to a lamp-post. “Lovely weather,” he says, through his teeth."]},
	{"id": "clacks-towerman", "new": true, "walk_right": true, "name": "Clacks tower-man", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 341.0, "height": 57.0,
		"lines": ["“Up the tower at dawn, down at dusk. You hear the shutters in your sleep. Clack-clack. Clack.”"]},
	{"id": "clacks-manager", "new": true, "walk_right": true, "name": "Young manager", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 340.0, "height": 57.0, "not": ["rough"],
		"lines": ["“Every shutter costs money, officer. Every gap between the words costs money. I’m looking into the gaps.”"]},
	{"id": "flower-girl", "new": true, "walk_right": true, "name": "Flower girl", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 339.0, "height": 53.0,
		"lines": ["“Flowers, officer? For your lady? For your sergeant? He looks like he needs cheering.”"]},
	{"id": "poor-man-boots", "new": true, "walk_right": true, "name": "Man in cheap boots", "cell": Vector2i(320, 448), "foot": Vector2(150, 428), "visible": 338.0, "height": 56.0,
		"lines": ["“Ten dollars, these were. A good pair’s fifty and lasts ten years. These last a season. I’ve spent more on boots than a rich man ever has.”", "He looks down. His socks look back up at him, through the soles."]},
]


static func frames_for(p: Dictionary) -> SpriteFrames:
	var path := "res://assets/people/" + str(p["id"]) + ".webp"
	var Cast = load("res://scripts/cast.gd")
	if Cast.has("street", str(p["id"])):
		path = Cast.sheet("street", str(p["id"]))["path"]
	elif ResourceLoader.exists("res://assets/cast/street/%s.webp" % p["id"]):
		path = "res://assets/cast/street/%s.webp" % p["id"]
	var tex: Texture2D = load(path)
	var frames := SpriteFrames.new()
	var cell: Vector2i = p["cell"]
	for anim in [["idle", 0, 5.0], ["walk", 1, 9.0]]:
		frames.add_animation(anim[0])
		frames.set_animation_speed(anim[0], anim[2])
		frames.set_animation_loop(anim[0], true)
		for c in 6:
			var a := AtlasTexture.new()
			a.atlas = tex
			a.region = Rect2(c * cell.x, anim[1] * cell.y, cell.x, cell.y)
			frames.add_frame(anim[0], a)
	_add_busy(frames, tex, path, cell)
	return frames


static func _add_busy(frames: SpriteFrames, tex: Texture2D, path: String, cell: Vector2i) -> void:
	## Something of their own to do (Mark, 15 Dec: folk "wandering the same three steps"): a third row on
	## the sheet, or a separate <id>-busy.webp strip of six frames that lines up with the sheet.
	var busy_tex: Texture2D = null
	var row := 0
	if tex == null:
		return
	if tex.get_height() >= cell.y * 3:
		busy_tex = tex
		row = 2
	else:
		var strip := path.get_basename() + "-busy.webp"
		if ResourceLoader.exists(strip):
			busy_tex = load(strip)
	if busy_tex == null:
		return
	frames.add_animation("busy")
	frames.set_animation_speed("busy", 6.0)
	frames.set_animation_loop("busy", true)
	for c in 6:
		var a := AtlasTexture.new()
		a.atlas = busy_tex
		a.region = Rect2(c * cell.x, row * cell.y, cell.x, cell.y)
		frames.add_frame("busy", a)


static func available() -> Array:
	## Everyone whose picture is in the game. Folk listed ahead of their art (the lived-in city job, #520)
	## stay off the streets until ChatGPT's sheet arrives.
	var Cast = load("res://scripts/cast.gd")
	return PEOPLE.filter(func(p): return not p.get("new", false) or Cast.has("street", str(p["id"])) \
		or ResourceLoader.exists("res://assets/cast/street/%s.webp" % p["id"]))
