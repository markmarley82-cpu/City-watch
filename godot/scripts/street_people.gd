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
]


static func frames_for(p: Dictionary) -> SpriteFrames:
	var path := "res://assets/people/" + str(p["id"]) + ".webp"
	var Cast = load("res://scripts/cast.gd")
	if Cast.has("street", str(p["id"])):
		path = Cast.sheet("street", str(p["id"]))["path"]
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
	return frames
