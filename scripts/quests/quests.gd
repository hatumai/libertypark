extends Node
## The list of quests. Conversations, the screen and the pause menu all read it from here.

signal news(text: String)

var all: Array[Quest] = []
var endings: Array[String] = []   # waiting to be shown when the player stops talking
var off := false                  # tests only


func _ready() -> void:
	reset()


func reset() -> void:
	all = [BusHome.new()]
	endings.clear()


## Quests this person can be asked about right now.
func for_person(n: NPC) -> Array[Quest]:
	var r: Array[Quest] = []
	if off: return r
	for q in all:
		if q.option(n) != "": r.append(q)
	return r


func active() -> Array[Quest]:
	return all.filter(func(q): return q.started and not q.done)


func tag(w: PackedStringArray, n: NPC) -> void:
	for q in all:
		if q.tag(w, n): return


func log_text() -> String:
	var t := ""
	for q in all:
		var state := "done" if q.done else (q.progress() if q.started else "not started")
		t += "%s: %s. %s\n" % [q.title, state, "" if q.done else q.how]
	return t.strip_edges()


func _process(_d: float) -> void:
	if endings.size() and Game.talk and not Game.talk.npc:
		Game.say(endings.pop_front(), "", 11.0)
