extends RefCounted
## Watch partners and what each brings to a fight. Nobby is your partner until
## you make Corporal; then you choose. Sprites are the browser game's own
## (dist/assets/characters-drawn-v1/mentor-*). Numbers are game design, not canon.

const LIST := {
	"nobby": {"name": "Nobby", "full": "Corporal Nobbs", "hp": 18, "hit": Vector2i(1, 3),
		"sheet": "res://assets/cast/combat/partner-nobby.webp", "cell": Vector2i(320, 448), "foot": Vector2(156, 428), "visible": 270.0, "scale": 0.9,
		"portrait": "res://assets/portraits/nobby.webp",
		"ability": "Dirty tricks: often trips the other fellow so he loses his turn.",
		"pitch": "“Me? I know every alley, every fence and every bloke who owes me money. Which is most of them.”",
		"win": "Nobby: “Told you we had him.”"},
	"carrot": {"name": "Carrot", "full": "Captain Carrot", "hp": 26, "hit": Vector2i(2, 4),
		"sheet": "res://assets/cast/combat/partner-carrot.webp", "cell": Vector2i(320, 448), "foot": Vector2(151, 428), "visible": 365.0, "scale": 1.08,
		"portrait": "res://assets/portraits/carrot.webp",
		"ability": "Reasonable: when you Talk, people tend to listen to him. Talking someone down works far more often.",
		"pitch": "“I find most people want to do the right thing, if you explain it to them slowly enough.”",
		"win": "Carrot: “There. Nobody needs to get hurt any more than they already have.”"},
	"angua": {"name": "Angua", "full": "Captain Angua", "hp": 22, "hit": Vector2i(3, 5),
		"sheet": "res://assets/cast/combat/partner-angua.webp", "cell": Vector2i(320, 448), "foot": Vector2(156, 423), "visible": 330.0, "scale": 1.0,
		"portrait": "res://assets/portraits/angua.webp",
		"ability": "Nobody outruns her: anyone who tries to flee gets caught.",
		"pitch": "“Run if you like. I'd rather you did. It saves time arguing.”",
		"win": "Angua: “He ran. They always run. I don't know why they bother.”"},
	"detritus": {"name": "Detritus", "full": "Sergeant Detritus", "hp": 34, "hit": Vector2i(4, 7),
		"sheet": "res://assets/cast/combat/partner-detritus.webp", "cell": Vector2i(320, 448), "foot": Vector2(153, 427), "visible": 419.0, "scale": 1.25,
		"portrait": "res://assets/portraits/detritus.webp",
		"ability": "Hits like a falling wall, when he hits. Misses quite a lot.",
		"pitch": "“I am a very reasonable troll. Ask anyone. Ask dem quickly, before dey wake up.”",
		"win": "Detritus: “Dat is what we call a result.”"},
	"cheery": {"name": "Cheery", "full": "Sergeant Littlebottom", "hp": 18, "hit": Vector2i(1, 3),
		"sheet": "res://assets/cast/combat/partner-cheery.webp", "cell": Vector2i(320, 448), "foot": Vector2(160, 428), "visible": 235.0, "scale": 0.7,
		"portrait": "res://assets/portraits/cheery.webp",
		"ability": "Careful hands: patches you up in the middle of a fight.",
		"pitch": "“I've got a bag of bandages and a theory about everything. Mostly the bandages are useful.”",
		"win": "Cheery: “Hold still, I'll write that down. And then I'll see to that cut.”"},
}

const RANKS := [
	# About five patrol cases between story beats (Mark, 13 Dec: Corporal after six cases was too quick).
	{"merit": 0, "name": "Recruit", "gift": ""},
	{"merit": 45, "name": "Lance-Constable", "gift": "You're issued a proper breastplate: +5 health in fights."},
	{"merit": 110, "name": "Constable", "gift": "You're issued an iron-bound truncheon: every swing hits harder. And you choose your own partner from the Watch."},
	{"merit": 170, "name": "Corporal", "gift": "Two stripes, and the new recruits look to you."},
]


static func level(merit: int) -> int:
	var lvl := 0
	for i in RANKS.size():
		if merit >= RANKS[i]["merit"]:
			lvl = i
	return lvl


static func next_rank(merit: int):
	var lvl := level(merit)
	return RANKS[lvl + 1] if lvl + 1 < RANKS.size() else null


## Things your partner says as you walk the streets. All game-original.
const CHATTER := {
	"nobby": {
		"any": ["I’m not saying I’m tired. I’m saying my feet have put in for a transfer.",
			"If anyone asks, we’ve been patrolling this bit for hours. That’s why it looks so safe.",
			"See that pie stall? I’m keeping it under observation. Close observation.",
			"Found a penny back there. Don’t worry, I’ve taken it into custody.",
			"You walk like a man who’s going somewhere. It’ll pass."],
		"night": ["Dark, innit. I do some of my best standing-still in the dark."],
		"case": ["This case of yours. Is there much running in it? Only I pulled something. Yesterday. In advance."]},
	"carrot": {
		"any": ["That’s Mrs Ottley’s nephew by the pump. He’s taken up the trombone. I must ask how it’s going.",
			"This street has been swept every Tuesday for two hundred years. Well. Most Tuesdays.",
			"I always think a patrol is just a walk with a purpose. And a helmet.",
			"I say good morning to everyone. One day the whole street will say it back.",
			"Mind the third cobble past the pump. It’s been loose since spring. I’ve written to the Guild."],
		"night": ["The lamps are lit on time tonight. I’ll write the lamplighters a note. People like to be told."],
		"case": ["Facts first, I always say. Then more facts. Then, usually, a cup of tea."]},
	"angua": {
		"any": ["Someone’s frying onions two streets over. And lying about something, nearer than that.",
			"You’re doing the recruit walk. Slow down. Nobody trusts a watchman in a hurry.",
			"Three people have crossed the road to avoid us. I’d call that a quiet day.",
			"Watch the hands, not the faces. Faces are for show.",
			"That man’s been to the fish market, the pawnshop and somewhere he’d rather not say. In that order."],
		"night": ["Nice night. Clear sky. Don’t ask me about the moon."],
		"case": ["Whoever did it was nervous. Nervous people leave things behind. Mostly themselves."]},
	"detritus": {
		"any": ["I count der lamp-posts. Dere is many. After many I start again.",
			"Dis a good street. Nobody throw anything yet.",
			"When it colder, I think better. Today I think… medium.",
			"You want I should loom at someone? I am good at loom.",
			"Dat door is not locked. I know because I lean on it one time. It was a accident."],
		"night": ["Night is good. Cooler. My brain come out to play."],
		"case": ["Dis case. We find who done it, den I ask him questions. Wid my voice. Mostly."]},
	"cheery": {
		"any": ["That stain on the wall? Rust, vinegar and optimism. Somebody tried to clean it.",
			"I brought litmus paper. You never know when something will turn out to be an acid.",
			"My boots are regulation. The heels are near regulation.",
			"People think evidence is big things. It’s nearly always something stuck to a shoe.",
			"Somebody round here is boiling glue. Either that or dinner’s gone badly wrong."],
		"night": ["The lamp oil’s been watered on this street. You can tell by the colour of the flame."],
		"case": ["If you find anything odd, don’t lick it. That’s my first rule. It used to be my third."]},
}
