extends Node
## The list of quests. Conversations, the screen and the pause menu all read it from here.

signal news(text: String)

var all: Array[Quest] = []
var endings: Array[String] = []   # waiting to be shown when the player stops talking
var off := false                  # tests only
var park: Node                    # the main scene, once it is built
var people := {}                  # key -> NPC made for a quest
var _talking: Quest


func _ready() -> void:
	reset()


func reset() -> void:
	all = [BusHome.new(), LostDog.new(), Squabble.new(), Census.new(), EveryRide.new(), Overboard.new(), NoiseComplaint.new(), SlushEmergency.new(), LongSunday.new()]
	endings.clear()
	if park:
		for q in all: q.setup()


## Called while the park is being built, before everyone gets their voice.
func cast(main: Node) -> void:
	park = main
	for q in all: q.setup()


## Someone who is in the park for a quest. Made the first time, found again after that.
func person(who: String, name_: String, look: String, act: String, x: float, z: float, yaw: float, up := 0.0) -> NPC:
	if not people.has(name_) or not is_instance_valid(people[name_]):
		var n: NPC = park.get_node("Crowd").add(who, act, x, z, yaw, "", up)
		n.alias = name_
		n.alias_look = look
		people[name_] = n
	return people[name_]


## Quests this person can be asked about right now.
func for_person(n: NPC) -> Array[Quest]:
	var r: Array[Quest] = []
	if off: return r
	for q in all:
		if q.option(n) != "": r.append(q)
	return r


func ask(q: Quest, n: NPC) -> Dictionary:
	_talking = q
	return q.ask(n)


func hello(n: NPC) -> String:
	if not off:
		for q in all:
			var h := q.hello(n)
			if h != "": return h
	return n.greeting


## Running quests, the one that moved last first.
func active() -> Array[Quest]:
	var r := all.filter(func(q): return q.started and not q.done)
	r.sort_custom(func(a, b): return a.touched > b.touched)
	return r


func tag(w: PackedStringArray, n: NPC) -> void:
	if _talking: _talking.tag(w, n)


func log_text() -> String:
	var t := ""
	for q in active(): t += "%s: %s\n" % [q.title, q.progress()]
	var fin := all.filter(func(q): return q.done).map(func(q): return q.title)
	var left := all.filter(func(q): return not q.started).size()
	if fin.size(): t += "Finished: %s\n" % ", ".join(fin)
	if left: t += "%d quest%s still out there. Look for a yellow ! over somebody's head.\n" % [left, "" if left == 1 else "s"]
	return t.strip_edges()


func _process(_d: float) -> void:
	if endings.size() and Game.talk and not Game.talk.npc:
		Game.say(endings.pop_front(), "", 11.0)
