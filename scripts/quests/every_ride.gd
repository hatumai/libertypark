class_name EveryRide
extends Quest
## A kid bets you cannot eat a snow cone and then ride everything in the park.

const LIST := {"snow cone": "a snow cone", "ferris wheel": "the ferris wheel", "carousel": "the carousel", "swings": "the swings", "paddleboat": "a paddleboat"}
var had: Array[String] = []


func _init() -> void:
	super("every_ride", "Every ride, one stomach")
	bar = true


func setup() -> void:
	giver = Quests.person("boy", "Dallin", "the boy sizing you up", "stand2", -19, 133, 2.4)
	if not Game.rode.is_connected(_heard): Game.rode.connect(_heard)


func _heard(what: String) -> void:
	# an old copy of this quest may still be listening after a reset
	if not self in Quests.all: return
	if not started or done or had.has(what) or not LIST.has(what): return
	if what != "snow cone" and not had.has("snow cone"):
		Game.say("Doesn't count. Dallin said snow cone FIRST.", "", 5.0)
		return
	had.append(what)
	touch()
	Quests.news.emit("%d of %d: %s" % [had.size(), LIST.size(), what])
	Game.say(words.stomach[had.size() - 1].line, "Your stomach", 5.0)


func keep() -> Array[String]:
	return ["had"]


func ask(n: NPC) -> Dictionary:
	return talk("won") if started and had.size() >= LIST.size() else super(n)


func left() -> Array:
	return LIST.keys().filter(func(k): return not had.has(k))


func marks() -> Array[Vector3]:
	if had.size() >= LIST.size(): return [over(giver, 1.7)]
	var next: String = left()[0]
	for r in Quests.park.get_node("Rides").get_children():
		if r is Ride and r.ride_name == next: return [r.gate + Vector3(0, 2.0, 0)]
	return [Game.at(-26.6, 141.0, 2.4) if next == "snow cone" else Vector3(Game.DOCK[1].x, Game.dock_y() + 1.6, Game.DOCK[1].y)]


func place() -> String:
	return "Dallin" if had.size() >= LIST.size() else String(left()[0]).capitalize()


func progress() -> String:
	if had.size() >= LIST.size(): return "Go tell Dallin"
	return "%d of %d. Next: %s" % [had.size(), LIST.size(), LIST[left()[0]]]


func part() -> float:
	return float(had.size()) / LIST.size()
