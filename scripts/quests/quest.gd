class_name Quest
extends RefCounted
## One quest. To add another: extend this, override what you need, put its words in
## assets/quests/<id>.txt, and list it in quests.gd.
##
## Words file: "@name" starts a group. Each line is something a person says, "//" splits it into beats.
## "+you say|they answer" lines under it are your replies. {begin} starts the quest, {finish} ends it,
## {earn 4} hands you $4, {find Thing} puts a thing in your pocket; a quest can add tags of its own.

var id := ""
var title := ""
var ending := ""         # shown once the conversation that finished it is over
var started := false
var done := false
var touched := 0         # when something last happened, so the screen shows the freshest quests
var bar := false         # draw part() as a bar
var giver: NPC           # the person who hands it out, if anyone does
var words := {}          # group -> [{"line", "choices"}]
var _turn := {}


func _init(id_: String, title_: String) -> void:
	id = id_
	title = title_
	var p := ""
	for l in FileAccess.get_file_as_string("res://assets/quests/%s.txt" % id).split("\n"):
		if l == "" or l.begins_with("#"): continue
		if l.begins_with("@"):
			p = l.substr(1)
			words[p] = []
		elif l.begins_with("+"): words[p][-1].choices.append([l.substr(1).get_slice("|", 0), l.get_slice("|", 1)])
		else: words[p].append({"line": l, "choices": []})


## Put people and things in the park. Called once the park is built.
func setup() -> void:
	pass


## The next line of a group, with [blanks] filled in.
func talk(group: String, fill := {}) -> Dictionary:
	var i: int = _turn.get(group, 0)
	_turn[group] = i + 1
	var e: Dictionary = words[group][i % words[group].size()]
	var f := func(t: String) -> String:
		for k in fill: t = t.replace("[%s]" % k, str(fill[k]))
		return t
	return {"line": f.call(e.line), "choices": e.choices.map(func(c): return [f.call(c[0]), f.call(c[1])])}


## What the player can say to this person about the quest. "" = nothing.
func option(n: NPC) -> String:
	if n != giver or done: return ""
	return words.option[0 if not started else 1].line


## The person answers: {"line": text, "choices": [[what you say, what they answer], ...]}. Choices may be empty.
func ask(_n: NPC) -> Dictionary:
	return talk("wait" if started else "offer")


## How this person says hello while the quest matters to them. "" = their usual way.
func hello(n: NPC) -> String:
	if n != giver: return ""
	return words.hello[2 if done else (1 if started else 0)].line


## True for people whose quest line should be picked out for you.
func wants(n: NPC) -> bool:
	return n == giver and not done


## An answer contained {word ...}. Return true if dealt with.
func tag(w: PackedStringArray, _n: NPC) -> bool:
	match w[0]:
		"begin": start()
		"finish": finish()
		"earn":
			Game.cash += float(w[1])
			Game.money_changed.emit()
			Game.play_at("coin", Game.player.global_position)
		_: return false
	return true


## Names of the variables a saved game has to remember, besides the usual ones.
func keep() -> Array[String]:
	return []


## Called after a saved quest has its variables back, to put things in the park to match.
func resume() -> void:
	pass


func pack() -> Dictionary:
	var d := {"started": started, "done": done, "ending": ending, "turn": _turn, "touched": touched}
	for k in keep(): d[k] = Save.names(get(k))
	return d


func unpack(d: Dictionary) -> void:
	started = d.started
	done = d.done
	ending = d.ending
	_turn = d.turn
	touched = mini(d.touched, 0)
	for k in keep():
		if not d.has(k): continue
		var v: Variant = Save.people(d[k])
		if get(k) is Array: get(k).assign(v)
		else: set(k, v)
	if started: resume()


## Where to go next: positions to point at while the quest is running.
func marks() -> Array[Vector3]:
	return []


## One or two words to write beside the pointer.
func place() -> String:
	return giver.alias if giver else ""


## What to do now, in a few words.
func progress() -> String:
	return ""


func part() -> float:
	return 1.0 if done else 0.0


func touch() -> void:
	touched = Time.get_ticks_msec()


func start() -> void:
	if started: return
	started = true
	touch()
	Quests.news.emit("New quest: " + title)


func finish() -> void:
	if done: return
	done = true
	touch()
	Quests.news.emit("Quest complete: " + title)
	if ending: Quests.endings.append(ending)


static func over(n: Node3D, up := 2.05) -> Vector3:
	return n.global_position + Vector3(0, up, 0)


static func plan(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
