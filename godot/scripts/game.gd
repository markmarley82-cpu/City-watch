extends Node
## "Game" autoload: saved progress and the City cases engine.
## The case rules are ported from the browser game's dist/cw-cases.js and read the
## same data file (data/city-cases.json, copied from dist/cases/city-cases.json),
## so a case written once plays in both versions.

signal changed
signal save_failed     # the game could not be written: the last good save is kept (#401)

var save_path := "user://save.json"  # tests use their own file
var slot := 1
const SLOTS := 3
const SLOT_FILE := "user://slot.cfg"
const SCHEMA := 1

var cases_data: Dictionary = {}
var state: Dictionary = {}


func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/city-cases.json"))
	if typeof(parsed) == TYPE_DICTIONARY:
		cases_data = parsed
	else:
		push_error("Could not read data/city-cases.json")
		cases_data = {"places": {}, "cases": []}
	var c := ConfigFile.new()
	if c.load(SLOT_FILE) == OK:
		slot = clampi(int(c.get_value("game", "slot", 1)), 1, SLOTS)
	save_path = slot_path(slot)
	load_game()


# ---------------------------------------------------------------- saving

func slot_path(n: int) -> String:
	return "user://save.json" if n == 1 else "user://save-%d.json" % n


func slot_summary(n: int):
	## What's in a save slot, or null if it's empty (nobody signed up there).
	var path := slot_path(n)
	if not FileAccess.file_exists(path):
		return null
	var saved = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(saved) != TYPE_DICTIONARY or not saved.has("recruit"):
		return null
	var P = load("res://scripts/partners.gd")
	var level: int = P.level(int(saved.get("merit", 0)))
	return {"name": str(saved["recruit"].get("name", "Recruit")), "rank": str(P.RANKS[level]["name"]),
		"merit": int(saved.get("merit", 0)), "cases": (saved.get("completed", {}) as Dictionary).size(),
		"saved": FileAccess.get_modified_time(path)}


func use_slot(n: int, wipe := false) -> void:
	slot = clampi(n, 1, SLOTS)
	save_path = slot_path(slot)
	var c := ConfigFile.new()
	c.set_value("game", "slot", slot)
	c.save(SLOT_FILE)
	if wipe:
		reset()
	else:
		load_game()
	changed.emit()


func has_recruit() -> bool:
	return state.has("recruit")

func new_state() -> Dictionary:
	return {"schema": SCHEMA, "merit": 0, "coins": 5, "active": null, "completed": {}}


func load_game() -> void:
	state = new_state()
	if not FileAccess.file_exists(save_path):
		return
	var saved = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if typeof(saved) == TYPE_DICTIONARY and int(saved.get("schema", 0)) == SCHEMA:
		for key in saved:
			state[key] = saved[key]
		_mend_old_save()
	else:
		push_warning("Save file not recognised; starting fresh (the old file is left alone).")


func _mend_old_save() -> void:
	## Saves made before a change to a case, part-way through it, get what the change added.
	var a = state.get("active")
	if not (a is Dictionary):
		return
	# #403: The Last Night gained a sample of Mr Ledgsay's hand (12 Dec), given by the visit to his shop. A save
	# that had already been to his shop would never get it, and could never prove the order.
	if str(a.get("id", "")) == "CW-ST-04":
		var done: Array = a.get("done", [])
		var clues: Array = a.get("clues", [])
		if (done.has("slip") or done.has("shut")) and not clues.has("hand"):
			clues.append("hand")


func save_game() -> bool:
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Could not save the game")
		return false
	f.store_string(JSON.stringify(state, "\t"))
	f.close()
	# Only say it saved once the new file is really in place (#401). If the swap fails, the old save is left
	# alone and the new one stays beside it as .tmp, so nothing is lost and the next save tries again.
	var from := ProjectSettings.globalize_path(tmp)
	var to := ProjectSettings.globalize_path(save_path)
	var err := DirAccess.rename_absolute(from, to)
	if err != OK:
		err = DirAccess.copy_absolute(from, to)
		if err == OK:
			DirAccess.remove_absolute(from)
	if err != OK:
		push_error("Could not save the game (error %d); the last good save is kept" % err)
		save_failed.emit()
		return false
	changed.emit()
	return true


func reset() -> void:
	state = new_state()
	save_game()


func merit() -> int:
	return int(state["merit"])


func coins() -> int:
	return int(state["coins"])


func rank_level() -> int:
	# Never below the rank you've been given: a save from before the thresholds went up keeps its stripes.
	return maxi(load("res://scripts/partners.gd").level(merit()), int(state.get("rank_seen", 0)))


func patrol_since(case_id: String) -> int:
	## Ordinary cases filed since a story case was filed (completed keeps the order they were filed in).
	var base = state["completed"].get(case_id, {}).get("n")
	if base == null:
		return 99 if state["completed"].has(case_id) else 0     # filed before cases were numbered: don't hold anyone up
	var n := 0
	for k in state["completed"]:
		var rec: Dictionary = state["completed"][k]
		if int(rec.get("n", -1)) > int(base) and not str(k).begins_with("CW-ST") and str(k) != "CW-SC-03":
			n += 1
	return n


const MINE_SHARE := 0.2


func rank_name() -> String:
	return load("res://scripts/partners.gd").RANKS[rank_level()]["name"]


func partner() -> String:
	return str(state.get("partner", "nobby"))


# ---------------------------------------------------------------- case data

func all_cases() -> Array:
	return cases_data["cases"]


func case_by_id(id: String):
	for c in cases_data["cases"]:
		if c["id"] == id:
			return c
	return null


func place_name(key: String) -> String:
	var p = cases_data["places"].get(key)
	return str(p["name"]) if p != null else key


func active():
	return state["active"]


func active_case():
	var a = state["active"]
	return case_by_id(a["id"]) if a != null else null


func is_completed(c: Dictionary) -> bool:
	return state["completed"].has(c["id"])


func available_cases() -> Array:
	var out: Array = []
	for c in all_cases():
		if is_completed(c):
			continue
		# A story case waits for the one before it, and for the rank it is given at (docs/STORY-PLAN.md).
		var ready := true
		for before in c.get("after", []):
			if not state["completed"].has(str(before)):
				ready = false
		if int(c.get("rank", 0)) > rank_level():
			ready = false
		# Some patrol work between two story beats at the same rank (the Last Night after the Detour Toll).
		var gap: Dictionary = c.get("patrolSince", {})
		if not gap.is_empty() and patrol_since(str(gap.get("case", ""))) < int(gap.get("count", 0)):
			ready = false
		if ready:
			out.append(c)
	return out


func clue_text(c: Dictionary, clue: String) -> String:
	return str(c["clues"].get(clue, ""))


# ---------------------------------------------------------------- case rules (cw-cases.js)

func has_all(a: Dictionary, list) -> bool:
	if list == null:
		return true
	for x in list:
		if not a["clues"].has(x):
			return false
	return true


func choice_ok(a: Dictionary, need) -> bool:
	if need == null:
		return true
	for k in need:
		if a["choices"].get(k) != need[k]:
			return false
	return true


func pick(obj, a: Dictionary):
	# Partner-specific variant of a line, if this case has one for your partner.
	var partner = a.get("partner")
	if obj is Dictionary and partner != null and obj.has(partner):
		return obj[partner]
	return null


func scene_open(a: Dictionary, s: Dictionary) -> bool:
	if a["done"].has(s["id"]):
		return false
	if not has_all(a, s.get("requires")) or not choice_ok(a, s.get("requiresChoice")):
		return false
	if s.has("unless") and has_all(a, s["unless"]):
		return false      # another way already got you this
	# A lead that depends on something the story remembers (whether you signed Ledgsay's petition).
	var st: Dictionary = state.get("story", {})
	for k in s.get("requiresStory", {}):
		if str(st.get(k, "")) != str(s["requiresStory"][k]):
			return false
	for k in s.get("unlessStory", {}):
		if str(st.get(k, "")) == str(s["unlessStory"][k]):
			return false
	# A lead that depends on another case you filed, and how (#396: the collector from The Fine on the Nail).
	for k in s.get("requiresFiled", {}):
		if not state["completed"].has(str(k)):
			return false
		var how: Array = s["requiresFiled"][k]
		if not how.is_empty() and not how.has(str(state["completed"][k].get("finding", ""))):
			return false
	for k in s.get("unlessFiled", {}):
		if state["completed"].has(str(k)):
			var how2: Array = s["unlessFiled"][k]
			if how2.is_empty() or how2.has(str(state["completed"][k].get("finding", ""))):
				return false
	return not s.has("requiresPartner") or s["requiresPartner"] == a.get("partner")


func file_ready(c: Dictionary, a: Dictionary) -> bool:
	for f in c["file"]["findings"]:
		if f.has("outcome") and has_all(a, f.get("requires")):
			return true
	return false


func open_leads(c: Dictionary, a: Dictionary) -> Array:
	## Every lead you can follow now, in order. Each: {scene?, file?, place, label, hint}.
	var leads: Array = []
	var mandatory := false
	for s in c["scenes"]:
		if scene_open(a, s):
			leads.append({"scene": s, "place": s["place"], "label": s["label"], "hint": s.get("hint", "")})
			if not s.get("optional", false):
				mandatory = true
	if leads.is_empty() or (file_ready(c, a) and not mandatory):
		var f: Dictionary = c["file"]
		leads.append({"file": true, "place": f["place"], "label": f["label"], "hint": f.get("hint", "")})
	return leads


func _derive(c: Dictionary, a: Dictionary) -> Array:
	# Some facts only follow from two clues together.
	var added: Array = []
	var more := true
	while more:
		more = false
		for d in c.get("derive", []):
			if has_all(a, d["when"]) and not a["clues"].has(d["gives"]):
				a["clues"].append(d["gives"])
				added.append(d["gives"])
				more = true
	return added


func _add_clues(c: Dictionary, a: Dictionary, gives: Array) -> Array:
	## Records clues and returns the notebook lines for the new ones.
	var new_ids: Array = []
	for g in gives:
		if not a["clues"].has(g):
			a["clues"].append(g)
			new_ids.append(g)
	new_ids.append_array(_derive(c, a))
	var notes: Array = []
	for g in new_ids:
		var t := clue_text(c, g)
		if t != "":
			notes.append(t)
	return notes


func accept(c: Dictionary) -> bool:
	if state["active"] != null or is_completed(c):
		return false
	var partner = null
	if c.has("partners"):
		partner = "nobby" if c["partners"].has("nobby") else c["partners"][0]
	state["active"] = {"id": c["id"], "title": c["title"], "clues": [], "done": [], "choices": {}, "partner": partner, "startedAt": Time.get_unix_time_from_system()}
	return save_game()


func abandon() -> void:
	state["active"] = null
	save_game()


func play_scene(c: Dictionary, s: Dictionary) -> Dictionary:
	## A scene without a choice: returns {title, speaker, text, notes}.
	var a: Dictionary = state["active"]
	var gives = pick(s.get("givesByPartner"), a)
	if gives == null:
		gives = s.get("gives", [])
	a["done"].append(s["id"])
	var notes := _add_clues(c, a, gives)
	_record_witness(a, s)
	if s.has("clock"):
		state["clock"] = float(s["clock"])      # the scene moves the evening on (the last night)
	if s.has("kit"):
		# Something handed to you in the scene goes on your belt (Mr Ledgsay's pencil).
		var kit: Dictionary = state.get("kit", {})
		kit[str(s["kit"])] = maxi(1, int(kit.get(str(s["kit"]), 0)))
		state["kit"] = kit
	save_game()
	var speaker = pick(s.get("speakerByPartner"), a)
	var text = pick(s.get("textByPartner"), a)
	return {
		"title": s["title"],
		"speaker": speaker if speaker != null else s.get("speaker", ""),
		"text": text if text != null else s["text"],
		"notes": notes,
	}


func choose(c: Dictionary, s: Dictionary, o: Dictionary) -> Dictionary:
	## Picks one option of a scene's choice: returns {title, text, notes}.
	var a: Dictionary = state["active"]
	var v: Dictionary = {}
	if o.has("byPartner") and a.get("partner") != null and o["byPartner"].has(a["partner"]):
		v = o["byPartner"][a["partner"]]
	var gives = v.get("gives", o.get("gives", []))
	a["done"].append(s["id"])
	a["choices"][s["id"]] = o["id"]
	var notes := _add_clues(c, a, gives)
	_record_witness(a, s, o)
	if o.has("sets"):
		# A choice the story remembers after this case is filed (signing Ledgsay's petition).
		var st: Dictionary = state.get("story", {})
		st.merge(o["sets"], true)
		state["story"] = st
	save_game()
	return {"title": s["title"], "text": v.get("text", o["text"]), "notes": notes}


func _witness_statement(a: Dictionary, s: Dictionary, option: Dictionary = {}) -> Dictionary:
	# Choice prompts use the scene's base speaker and text; normal scenes can vary by partner.
	var decision := s.has("choice")
	var who = s.get("speaker", "") if decision else pick(s.get("speakerByPartner"), a)
	var body = s.get("text", "") if decision else pick(s.get("textByPartner"), a)
	var speaker := str(s.get("speaker", "") if who == null else who).strip_edges()
	var statement := str(s.get("text", "") if body == null else body).strip_edges()
	if speaker.is_empty() or statement.is_empty():
		return {}
	var entry := {"speaker": speaker, "place": place_name(str(s["place"])), "text": statement}
	if not option.is_empty():
		var variant: Dictionary = option.get("byPartner", {}).get(a.get("partner"), {})
		entry["follow_up"] = str(variant.get("text", option.get("text", "")))
	return entry


func _record_witness(a: Dictionary, s: Dictionary, option: Dictionary = {}) -> void:
	var entry := _witness_statement(a, s, option)
	if not entry.is_empty():
		if not a.has("witnesses"):
			a["witnesses"] = {}
		a["witnesses"][s["id"]] = entry


func witness_statements(c: Dictionary, a: Dictionary) -> Array:
	# Older in-progress saves still have enough information to recover completed conversations.
	var saved: Dictionary = a.get("witnesses", {})
	var scenes := {}
	for scene in c["scenes"]:
		scenes[scene["id"]] = scene
	var entries := []
	for id in a.get("done", []):
		if saved.has(id):
			entries.append(saved[id])
		elif scenes.has(id):
			var scene: Dictionary = scenes[id]
			var selected: Dictionary = {}
			for option in scene.get("choice", {}).get("options", []):
				if option["id"] == (a.get("choices", {}) as Dictionary).get(id):
					selected = option
					break
			var entry := _witness_statement(a, scene, selected)
			if not entry.is_empty():
				entries.append(entry)
	return entries


const PROMPT_MINUTES := 600.0    # ten hours on the streets
const COLD_MINUTES := 1800.0     # thirty


func submit(c: Dictionary, f: Dictionary) -> Dictionary:
	## Files a report. Wrong or unproven findings come back with {ok: false, reject}.
	var a: Dictionary = state["active"]
	if not f.has("outcome") or not has_all(a, f.get("requires")):
		return {"ok": false, "reject": f.get("reject", c["file"].get("reject", "Not that. Have another look."))}
	var choice_key = null
	for k in a["choices"]:
		choice_key = a["choices"][k]
		break
	var reply = f.get("reply", "")
	var replies = f.get("replies")
	if replies is Dictionary:
		var partner = a.get("partner") if a.get("partner") != null else ""
		for key in [str(partner) + "+" + str(choice_key), str(choice_key), str(partner)]:
			if replies.has(key):
				reply = replies[key]
				break
	var paid_merit := int(f.get("merit", 0))
	var paid_coins := int(f.get("coins", 0))
	# Prompt work earns a little more; a case left to go cold earns less.
	var timing := ""
	if a.has("minutes") and paid_merit > 0:
		if float(a["minutes"]) <= PROMPT_MINUTES:
			paid_merit += 2
			timing = "prompt"
		elif float(a["minutes"]) >= COLD_MINUTES:
			paid_merit = maxi(1, paid_merit - 2)
			timing = "cold"
	state["completed"][c["id"]] = {
		"title": c["title"], "finding": f["id"], "outcome": f["outcome"], "choice": choice_key,
		"merit": paid_merit, "coins": paid_coins, "summary": f.get("summary", ""),
		"at": Time.get_unix_time_from_system(), "witnesses": witness_statements(c, a),
		"clues": (a.get("clues", []) as Array).duplicate(),     # kept with the case, to read again (#404)
	}
	var kit: Dictionary = state.get("kit", {})
	for id in ["notebook", "flowers", "polish"]:
		# Neat notes, flowers for the desk, a shining breastplate: each earns a little extra, once.
		if int(kit.get(id, 0)) > 0 and paid_merit > 0:
			paid_merit += 1
			kit[id] = 0
	if int(kit.get("charm", 0)) > 0:
		paid_coins += 1
	# A dwarf sends a fifth of every pay packet home to the mine.
	var home := 0
	if str((state.get("recruit", {}) as Dictionary).get("look", "")).begins_with("dwarf") and paid_coins > 0:
		home = int(round(paid_coins * MINE_SHARE))
		paid_coins -= home
		state["sent_home"] = int(state.get("sent_home", 0)) + home
	state["completed"][c["id"]]["n"] = state["completed"].size()     # the order it was filed in (saves sort the keys)
	state["completed"][c["id"]]["merit"] = paid_merit
	state["completed"][c["id"]]["coins"] = paid_coins
	state["completed"][c["id"]]["home"] = home
	state["merit"] = merit() + paid_merit
	state["coins"] = coins() + paid_coins
	state["active"] = null
	save_game()
	return {"ok": true, "reply": reply, "outcome": f["outcome"], "merit": paid_merit, "coins": paid_coins, "home": home, "summary": f.get("summary", ""), "timing": timing}
