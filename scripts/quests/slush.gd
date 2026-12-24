class_name SlushEmergency
extends Quest
## Dot's slush machine is in pieces, and the pieces are all over the neighborhood.

const PARTS := ["handle", "syrup", "lids"]
const WHAT := {"handle": "Slush machine handle", "syrup": "Cherry syrup, five jugs", "lids": "A sleeve of dome lids"}
var who := {}      # part -> who has it
var got: Array[String] = []


func _init() -> void:
	super("slush", "Slush emergency")


func setup() -> void:
	giver = Quests.people["Dot"] if Quests.people.has("Dot") else null
	who.handle = Quests.person("latino", "Dallas", "the guy with the lucky stick", "stand2", 273.5, 470.5, 2.4)
	who.syrup = Quests.person("gramps", "Merle", "the man in the lawn chair", "sitstool", -157.3, 446.6, PI)
	who.lids = Quests.person("dreadman", "Juniper", "the guy shaking something", "clap", 71.5, 124.5, 2.3)


func _who(n: NPC) -> String:
	for p in PARTS:
		if who[p] == n: return p
	return ""


func option(n: NPC) -> String:
	if n == giver: return super(n)
	var p := _who(n)
	return words["option " + p][0].line if p != "" and started and not done and not p in got else ""


func keep() -> Array[String]:
	return ["got"]


func resume() -> void:
	if done: Quests.park.get_node("Store").fix()


func ask(n: NPC) -> Dictionary:
	if n != giver: return talk(_who(n))
	return talk("back") if started and got.size() == 3 else super(n)


func hello(n: NPC) -> String:
	if n == giver: return super(n)
	var p := _who(n)
	return "" if p == "" else words["hello " + p][1 if p in got or done else 0].line


func wants(n: NPC) -> bool:
	return option(n) != "" and (n != giver or not started or got.size() == 3)


func tag(w: PackedStringArray, n: NPC) -> bool:
	if w[0] != "got": return super(w, n)
	if not w[1] in got:
		got.append(w[1])
		Game.finds.append(WHAT[w[1]])
		Quests.news.emit("You got: " + WHAT[w[1]])
		touch()
	return true


func finish() -> void:
	super()
	for p in PARTS: Game.finds.erase(WHAT[p])
	Quests.park.get_node("Store").fix()


func marks() -> Array[Vector3]:
	if got.size() == 3: return [over(giver)]
	var r: Array[Vector3] = []
	for p in PARTS:
		if not p in got: r.append(over(who[p]))
	return r


func place() -> String:
	return "Dot" if got.size() == 3 else "Slush parts"


func progress() -> String:
	return "Bring it all back to Dot" if got.size() == 3 else "Find the handle, the syrup and the lids, %d of 3" % got.size()
