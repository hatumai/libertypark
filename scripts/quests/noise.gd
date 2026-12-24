class_name NoiseComplaint
extends Quest
## Somebody across the street has something to say to the drum circle about the volume.

const NEED := 3
const GROOVE := 0.6
var told := {}
var played := false


func _init() -> void:
	super("noise", "Noise complaint")


func setup() -> void:
	giver = Quests.person("abuela", "Ardith", "the older lady with a hand on one ear", "stand", 112, 133, -2.2)


func option(n: NPC) -> String:
	if n == giver: return super(n)
	if not started or done or told.has(n) or told.size() >= NEED or not n.act.begins_with("drum"): return ""
	return "The lady over there has a complaint about the volume."


func keep() -> Array[String]:
	return ["told", "played"]


func ask(n: NPC) -> Dictionary:
	if n == giver: return talk("tell") if started and played else super(n)
	told[n] = true
	touch()
	return talk("deal" if told.size() == NEED else "drummer")


func wants(n: NPC) -> bool:
	return super(n) or option(n) != ""


func marks() -> Array[Vector3]:
	if played: return [over(giver)]
	var b: Node3D = Quests.park.get_node("Bongos")
	if told.size() >= NEED:
		watch(b)
		return [over(b, 1.1)] if not b.playing else [] as Array[Vector3]
	return [Game.at(Game.data.pit[0], Game.data.pit[1], 3.0)]


func watch(b: Node) -> void:
	if played or told.size() < NEED or not b.playing or b.groove < GROOVE: return
	played = true
	touch()
	Quests.news.emit("They heard you")
	Game.say("The whole circle comes up under you. That's as loud as it has been all day. Go see what Ardith thinks.", "", 8.0)
	if not giver.busy: giver.play("flowA", 0.4)


func place() -> String:
	return "Ardith" if played else ("Bongos" if told.size() >= NEED else "Drummers")


func progress() -> String:
	if played: return "Go see what Ardith thinks"
	if told.size() >= NEED: return "Sit at the bongos and get the groove past %d%%" % int(GROOVE * 100)
	return "Talk to the drummers, %d of %d" % [told.size(), NEED]
