extends RefCounted
## Watch partners and what each brings to a fight. Nobby is your partner until
## you make Corporal; then you choose. Sprites are the browser game's own
## (dist/assets/characters-drawn-v1/mentor-*). Numbers are game design, not canon.

const LIST := {
	"nobby": {"name": "Nobby", "full": "Corporal Nobbs", "hp": 18, "hit": Vector2i(1, 3),
		"sheet": "res://assets/fighters/mentor-nobby-painted-v2.webp", "cell": Vector2i(192, 168), "foot": Vector2(96, 158), "visible": 102.0, "scale": 0.9,
		"portrait": "res://assets/portraits/nobby.webp",
		"ability": "Dirty tricks: often trips the other fellow so he loses his turn.",
		"pitch": "“Me? I know every alley, every fence and every bloke who owes me money. Which is most of them.”",
		"win": "Nobby: “Told you we had him.”"},
	"carrot": {"name": "Carrot", "full": "Captain Carrot", "hp": 26, "hit": Vector2i(2, 4),
		"sheet": "res://assets/fighters/mentor-carrot-combat-painted.webp", "cell": Vector2i(128, 160), "foot": Vector2(64, 152), "visible": 106.0, "scale": 1.08,
		"portrait": "res://assets/portraits/partner-carrot.webp",
		"ability": "Reasonable: when you Talk, people tend to listen to him. Talking someone down works far more often.",
		"pitch": "“I find most people want to do the right thing, if you explain it to them slowly enough.”",
		"win": "Carrot: “There. Nobody needs to get hurt any more than they already have.”"},
	"angua": {"name": "Angua", "full": "Sergeant Angua", "hp": 22, "hit": Vector2i(3, 5),
		"sheet": "res://assets/fighters/mentor-angua.webp", "cell": Vector2i(128, 160), "foot": Vector2(64, 152), "visible": 96.0, "scale": 1.0,
		"portrait": "res://assets/portraits/partner-angua.webp",
		"ability": "Nobody outruns her: anyone who tries to flee gets caught.",
		"pitch": "“Run if you like. I'd rather you did. It saves time arguing.”",
		"win": "Angua: “He ran. They always run. I don't know why they bother.”"},
	"detritus": {"name": "Detritus", "full": "Sergeant Detritus", "hp": 34, "hit": Vector2i(4, 7),
		"sheet": "res://assets/fighters/mentor-detritus.webp", "cell": Vector2i(160, 192), "foot": Vector2(80, 184), "visible": 105.5, "scale": 1.25,
		"portrait": "res://assets/portraits/partner-detritus.webp",
		"ability": "Hits like a falling wall, when he hits. Misses quite a lot.",
		"pitch": "“I am a very reasonable troll. Ask anyone. Ask dem quickly, before dey wake up.”",
		"win": "Detritus: “Dat is what we call a result.”"},
	"cheery": {"name": "Cheery", "full": "Constable Littlebottom", "hp": 18, "hit": Vector2i(1, 3),
		"sheet": "res://assets/fighters/mentor-cheery.webp", "cell": Vector2i(96, 128), "foot": Vector2(48, 120), "visible": 54.4, "scale": 0.7,
		"portrait": "res://assets/portraits/partner-cheery.webp",
		"ability": "Careful hands: patches you up in the middle of a fight.",
		"pitch": "“I've got a bag of bandages and a theory about everything. Mostly the bandages are useful.”",
		"win": "Cheery: “Hold still, I'll write that down. And then I'll see to that cut.”"},
}

const RANKS := [
	{"merit": 0, "name": "Recruit", "gift": ""},
	{"merit": 8, "name": "Lance-Constable", "gift": "You're issued a proper breastplate: +5 health in fights."},
	{"merit": 22, "name": "Constable", "gift": "You're issued an iron-bound truncheon: every swing hits harder."},
	{"merit": 40, "name": "Corporal", "gift": "You choose your own partner from the Watch."},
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
