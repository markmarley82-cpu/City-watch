extends RefCounted
## "The Bridge That Was Closed" (CW-NC-01) with the opening that leads into it:
## the alarm, the robbed carter, the chase, the fight with the lookout, then the
## enquiry proper, ending with Mr Hobb. Ported from dist/cases/bridge-closure.mjs,
## following the Nobby route. State lives in Game.state["bridge"].
##
## page() says what to show; act(id) moves the case on and returns
## {"title", "speaker", "text", "fight"?}. The duty screen does the drawing.

const TITLE := "The Bridge That Was Closed"
const TRADER := "Mr Hobb"
const CARTER_STATEMENT := "“That lad by the rail! He was watching every cart, then he had my purse!” The lad bolts west into the yards. After him!"
const LEADS := {
	"lookout": "The lookout was paid a shilling by a man in a carrier’s coat to watch which carts crossed Brass Bridge and tell them the Watch had shut it.",
	"notice": "You copied the closure notice into your notebook, line for line. It looks official enough at a glance. The paper is better than the job deserves: thick, smooth, and it doesn’t curl in the damp. Something about it nags at you. Set it beside a genuine Watch notice and look properly.",
	"tally": "The dispatch clerk’s tally shows one trader’s carts arriving early on both mornings when others were diverted.",
	"collector": "You saw the collector take money for directions. The payer’s identity was not visible.",
	"order": "When the collector returned, they handed back a signed route order. Its trader’s mark matches the tally.",
}

## Where each step happens on the streets (cells, from dist/cases/bridge-closure.mjs STOPS).
## The dispatch clerk stands a few paces west of the Watch Outpost's door, not on it: on the door, his
## spot and "Enter Watch Outpost" fought over the same step (play test, 10 December).
const STOPS := {"watch": Vector2i(121, 134), "bridge": Vector2i(133, 163), "clerk": Vector2i(121, 164),
	"alley": Vector2i(121, 158), "copy": Vector2i(107, 162)}
## The way the lookout runs: west along Lower Broad Way past the dispatch clerk, up through a yard,
## round the block to the north, back east along the lane behind, and into the yard with no way out
## (cells he passes through, in order).
const CHASE_VIA := [Vector2i(130, 160), Vector2i(125, 161), Vector2i(125, 163), Vector2i(109, 164),
	Vector2i(107, 161), Vector2i(107, 157), Vector2i(107, 155), Vector2i(99, 151), Vector2i(98, 146),
	Vector2i(104, 145), Vector2i(112, 146), Vector2i(112, 152), Vector2i(120, 153), Vector2i(121, 155)]
var chasing := false    # he is still running: nobody can be collared until he is cornered
var lookout_at = null   # where he stopped, if you cut him off before the yard (a cell)
const STOP_NAMES := {"watch": "Watch Square", "bridge": "Brass Bridge", "clerk": "the dispatch clerk on Lower Broad Way",
	"alley": "where the lookout ran", "copy": "Contract Bridge approach"}
const ACTION_STOP := {"alarm": "", "carter": "bridge", "chase": "bridge", "collar": "alley", "paid": "",
	"notice": "bridge", "tally": "clerk", "clear": "bridge", "observe": "bridge", "collector": "bridge", "order": "bridge",
	"reopen": "bridge", "confront": "bridge", "arrest": "bridge", "repay": "bridge",
	"file-relief": "watch", "file-proved": "watch", "stand-down": "watch"}   # report to Colon in person (play test 13 Dec)

var game


func _init(g) -> void:
	game = g


const FRESH := {"status": "prologue", "stage": "alarm", "evidence": [], "choice": null,
	"reopened": false, "confront": null, "lookout": null}


func state():
	## A save from an older build may lack a field added since: fill it in rather than crash.
	var c = game.state.get("bridge")
	if c is Dictionary:
		for k in FRESH:
			if not c.has(k) and k not in ["stage", "status"]:     # "stage" is removed on purpose once the opening is over
				c[k] = FRESH[k].duplicate() if FRESH[k] is Array else FRESH[k]
	return c


func started() -> bool:
	return state() != null


func in_progress() -> bool:
	var c = state()
	return c != null and c["status"] != "filed"


func witness_statements() -> Array:
	var c = state()
	if c == null:
		return []
	var entries := []
	if c["status"] != "prologue" or c.get("stage") in ["chase", "cornered", "collar", "fought"]:
		entries.append({"speaker": "The carter", "place": STOP_NAMES["bridge"], "text": CARTER_STATEMENT})
	if _has("tally"):
		entries.append({"speaker": "The dispatch clerk", "place": "Lower Broad Way", "text": LEADS["tally"]})
	return entries


func start() -> void:
	game.state["bridge"] = FRESH.duplicate(true)
	game.save_game()


func _has(id: String) -> bool:
	return (state().get("evidence", []) as Array).has(id)


func _proof() -> bool:
	return _has("tally") and _has("order")


# ---------------------------------------------------------------- what to show

func page() -> Dictionary:
	var c = state()
	var out := {"title": TITLE, "speaker": "", "text": "", "actions": [], "evidence": []}
	if c["status"] == "prologue":
		out["title"] = "Thief on Brass Bridge!"
		match c["stage"]:
			"alarm":
				out["speaker"] = "Sergeant Colon"
				out["text"] = "A runner bursts through the Watch House door, out of breath. “Thief! On Brass Bridge! A carter’s just been robbed!” Sergeant Colon jerks a thumb at you. “Well, don’t stand there, recruit. Take Nobby.”"
				out["actions"] = [["alarm", "Run for Brass Bridge"]]
			"robbery":
				out["text"] = "Nobby falls in beside you, grumbling about his tea. On Brass Bridge a carter is standing by his horse, patting his empty pockets and shouting at anyone who'll listen."
				out["actions"] = [["carter", "Talk to the robbed carter"]]
			"chase":
				out["speaker"] = "The carter"
				out["text"] = "“That lad by the rail! He was watching every cart, then he had my purse!” The lad in the flat cap bolts west into the yards."
				out["actions"] = [["chase", "After him!"]]
			"cornered", "collar":
				out["text"] = "You chase him off the bridge, past the fish stalls and round the houses until he has nowhere left to go. Nobby arrives some time later, out of breath. The lad turns, fists up. “Come on then, copper!”"
				out["actions"] = [["collar", "Collar the lookout (fight)"]]
			"fought":
				out["text"] = "He slipped away, but something fell from his pocket." if c["lookout"] == "escaped" else "The lad is caught. Ask him what he was really doing on the bridge."
				out["actions"] = [["paid", "Ask what he was doing on the bridge" if c["lookout"] != "escaped" else "Pick up what he dropped"]]
		return out
	for id in c["evidence"]:
		out["evidence"].append(LEADS[id])
	if c["status"] == "filed":
		out["text"] = _filed_line()
		return out
	if c["choice"] == "observe" and not c["reopened"]:
		out["text"] = "The drivers are still waiting while you watch. End the watch at the bridge before you file."
	elif c["confront"] == "faced":
		out["text"] = TRADER + " is at the bridge with Nobby between him and the alley. Decide what happens to him."
	elif c["reopened"]:
		out["text"] = "The passage is open. You can file your report."
	else:
		out["text"] = "Drivers say the Watch has diverted them away from Brass Bridge, but the Watch has no closure on record. Check the notice on the bridge, or the dispatch clerk who counts the carts."
	out["actions"] = _actions()
	return out


func _actions() -> Array:
	var c = state()
	var a: Array = []
	if not _has("notice"):
		a.append(["notice", "Inspect the closure notice on Brass Bridge"])
	if not _has("tally"):
		a.append(["tally", "Ask the dispatch clerk about the diverted carts"])
	if _has("notice") and c["choice"] == null:
		a.append(["clear", "Take the notice down and let the drivers through"])
		a.append(["observe", "Send Nobby to blend into the queue; keep watching"])
	if c["choice"] == "observe" and not _has("collector"):
		a.append(["collector", "Watch the collector come back"])
	if c["choice"] == "observe" and _has("collector") and not _has("order"):
		a.append(["order", "Watch for the signed route order"])
	if c["choice"] == "observe" and not c["reopened"]:
		a.append(["reopen", "End the watch and reopen the passage"])
	if c["reopened"] and _proof() and c["confront"] == null:
		a.append(["confront", "Confront the trader who signed the order"])
	if c["confront"] == "faced":
		a.append(["arrest", "Arrest him for posing as the Watch (fight)"])
		a.append(["repay", "Make him pay back every carter he turned away"])
	if c["reopened"] and c["confront"] != "faced":
		if c["confront"] == null:
			a.append(["file-relief", "Report to Colon: the bridge is open"])
		if _proof() and c["confront"] != null:
			var label: String = {"arrested": "Close the case: the arrest, the signed order and the tally", "escaped": "Close the case: the signed order and the tally; Hobb fled"}.get(c["confront"], "Close the case: the repayment, the signed order and the tally")
			a.append(["file-proved", label])
	if not c["reopened"]:
		a.append(["stand-down", "Give up the case"])    # not offered beside the report, where it read as the only way on
	return a


func _filed_line() -> String:
	var c = state()
	if c.get("outcome", "") == "organiser-proved":
		return {"arrested": "Filed: " + TRADER + " arrested for posing as the Watch, proved by the signed order and the tally.",
			"repaid": "Filed: " + TRADER + " repaid the carters he turned away, proved by the signed order and the tally.",
			"escaped": "Filed: " + TRADER + " fled, but the signed order and the tally prove he ran the diversion. A warrant is out."}.get(c["confront"], "Filed.")
	# A real win, said as one: the bridge is open. Who set it up is still an open question, kept in the notebook.
	if c.get("outcome", "") == "collector-observed":
		return "Brass Bridge is open and the drivers are through. You saw the money change hands, but we haven't got enough to name who set it up. Keep it in your notebook."
	return "Brass Bridge is open and the drivers are through. We haven't got enough to name who set it up. Keep it in your notebook."


# ---------------------------------------------------------------- moving the case on

func act(id: String) -> Dictionary:
	var c = state()
	var r := {"title": TITLE, "speaker": "", "text": ""}
	match id:
		"alarm":
			c["stage"] = "robbery"
			r["text"] = "Nobby falls in beside you, grumbling about his tea. You run for Brass Bridge."
		"carter":
			c["stage"] = "chase"
			r["speaker"] = "The carter"
			r["text"] = CARTER_STATEMENT
		"chase":
			c["stage"] = "cornered"
			r["text"] = "He's off! After him."
		"collar":
			c["stage"] = "collar"
			r["fight"] = "lookout"
		"paid":
			var won: bool = c["lookout"] != "escaped"
			c["status"] = "active"
			c.erase("stage")
			c["evidence"] = ["lookout"]
			r["speaker"] = "Lad in a flat cap" if won else ""
			r["text"] = ("Sat on a crate, nursing his ear, the lad talks. " if won else "It's a scrap of paper with a few words scrawled on it. ") + "A man in a carrier’s coat paid him a shilling to watch which carts crossed Brass Bridge, and to tell them the Watch had shut it. The Watch never shut it. Now it’s your case."
		"notice", "tally", "collector", "order":
			c["evidence"].append(id)
			r["speaker"] = "The dispatch clerk" if id == "tally" else ""
			r["text"] = LEADS[id]
		"clear", "reopen":
			if id == "clear":
				c["choice"] = "clear"
			c["reopened"] = true
			r["text"] = "The notice is down and the waiting drivers can pass. Report to the Watch when you're ready."
		"observe":
			c["choice"] = "observe"
			r["speaker"] = "Nobby"
			r["text"] = "Nobby joins the waiting drivers, looking more like one of them than seems fair. You can watch the collector, or call it off and reopen the crossing."
		"confront":
			c["confront"] = "faced"
			r["text"] = "Mr Ernest Hobb, carrier, comes to collect the morning’s takings and finds you holding his signed order. “A misunderstanding,” he says, and looks for the nearest alley."
		"arrest":
			r["fight"] = "hobb"
		"repay":
			c["confront"] = "repaid"
			r["text"] = TRADER + " pays back every carter he turned away, coin by coin, in front of the whole queue. The carters cheer the Watch, which makes a change."
		"stand-down":
			game.state.erase("bridge")
			game.save_game()
			return {"title": TITLE, "speaker": "", "text": "Enquiry stood down. You can take it up again from City cases.", "stood_down": true}
		"file-relief", "file-proved":
			var proved := id == "file-proved"
			c["status"] = "filed"
			c["filedAt"] = Time.get_unix_time_from_system()
			c["outcome"] = "organiser-proved" if proved else ("collector-observed" if _has("collector") else "passage-reopened")
			var merit := 5 if proved else 2
			if c["lookout"] != null and c["lookout"] != "escaped":
				merit += 1
			c["merit"] = merit
			game.state["merit"] = game.merit() + merit
			r["title"] = "Report filed · " + TITLE
			r["speaker"] = "Sergeant Colon"
			r["text"] = _filed_line() + " +%d merit." % merit
	game.save_game()
	return r


func fight_over(kind: String, result: String) -> Dictionary:
	## The fight screen reports back here.
	var c = state()
	var won := result == "won"
	var r := {"title": TITLE, "speaker": "", "text": ""}
	if kind == "lookout":
		c["stage"] = "fought"
		c["lookout"] = "arrested" if won else "escaped"
		r["text"] = "The lad is caught." if won else "The lad got away, but something fell from his pocket."
	else:
		c["confront"] = "arrested" if won else "escaped"
		r["text"] = TRADER + " is under arrest for posing as the Watch." if won else TRADER + " got away. You still have the signed order and the tally."
	game.save_game()
	return r


func stop_of(action_id: String) -> String:
	## "" = anywhere; "*" = any of the Watch, the bridge or the clerk.
	return ACTION_STOP.get(action_id, "")


func actions_at(cell: Vector2i, reach := 2.6) -> Array:
	## The steps you can take standing here.
	var out: Array = []
	if not in_progress():
		return out
	for a in page()["actions"]:
		var st := stop_of(a[0])
		if chasing and a[0] == "collar":
			continue
		if st == "":
			out.append(a)
		elif st == "*":
			for k in ["watch", "bridge", "clerk"]:
				if Vector2(cell - STOPS[k]).length() <= reach:
					out.append(a)
					break
		elif Vector2(cell - (lookout_at if a[0] == "collar" and lookout_at != null else STOPS[st])).length() <= reach:
			out.append(a)
	return out


func next_stop() -> String:
	## Where the arrow should point: the first step that has a place.
	if not in_progress():
		return ""
	for a in page()["actions"]:
		var st := stop_of(a[0])
		if st == "*":
			return "watch"
		if st != "" and a[0] != "stand-down":
			return st
	return ""
