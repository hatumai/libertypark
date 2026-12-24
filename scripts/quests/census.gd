class_name Census
extends Quest
## The parks department needs an official squirrel count, with photographs.

const NEED := 5
const RANGE := 15.0
var counted := {}


func _init() -> void:
	super("census", "The squirrel census")
	bar = true


func setup() -> void:
	giver = Quests.person("vendor", "Verla", "the park worker with a clipboard", "stand", -13, 117, 0.6)
	if giver.p.has("board"): return
	var b := MB.new()
	b.b("wood", Vector3.ZERO, Vector3(0.31, 0.012, 0.23), Color(0.45, 0.30, 0.18))
	b.b("paint", Vector3(0.01, 0.008, 0), Vector3(0.26, 0.004, 0.20), Color(0.95, 0.95, 0.90))
	b.b("metal", Vector3(-0.14, 0.012, 0), Vector3(0.03, 0.012, 0.09), Color(0.75, 0.75, 0.76))
	giver.p.board = People.hold(giver.p, "LeftHand", b.mesh(), Transform3D(Basis(), Vector3(0.06, 0.035, 0.05)))


func keep() -> Array[String]:
	return ["counted"]


func ask(n: NPC) -> Dictionary:
	return talk("report") if started and counted.size() >= NEED else super(n)


func _squirrels() -> Array:
	return Quests.park.get_node("Wildlife").squirrels


## A picture was just taken. Which new squirrels are in it?
func photo(cam: Camera3D) -> void:
	if not started or done or counted.size() >= NEED: return
	var list := _squirrels()
	var fresh := 0
	var old := false
	var size := cam.get_viewport().get_visible_rect().size
	for i in list.size():
		var at: Vector3 = list[i].n.global_position + Vector3(0, 0.15, 0)
		var far := cam.global_position.distance_to(at)
		if far > RANGE or cam.is_position_behind(at): continue
		var s := cam.unproject_position(at) / size
		if s.x < 0.12 or s.x > 0.88 or s.y < 0.08 or s.y > 0.92: continue
		var q := PhysicsRayQueryParameters3D.create(cam.global_position, at)
		q.exclude = [Game.player.get_rid()]
		var hit := cam.get_world_3d().direct_space_state.intersect_ray(q)
		if hit and cam.global_position.distance_to(hit.position) < far - 0.5: continue
		if counted.has(i): old = true
		elif counted.size() < NEED:
			counted[i] = true
			fresh += 1
	if fresh:
		touch()
		Quests.news.emit("Squirrel %d of %d" % [counted.size(), NEED])
		Game.say(words.click[(counted.size() - 1) % words.click.size()].line if counted.size() < NEED else "That's five. Verla is going to want to see these.", "", 4.5)
	elif old: Game.say("You already counted that one. It remembers you, too.", "", 4.0)
	else: Game.say("No squirrel in that one. Get closer, and keep it in the middle.", "", 4.0)


func marks() -> Array[Vector3]:
	if counted.size() >= NEED: return [over(giver)]
	var best := Vector3.INF
	var least := 1e9
	var list := _squirrels()
	for i in list.size():
		if counted.has(i): continue
		var at: Vector3 = list[i].n.global_position
		var d := plan(at, Game.player.global_position)
		if d < least:
			least = d
			best = at + Vector3(0, 0.55, 0)
	return [best] if best != Vector3.INF else [] as Array[Vector3]


func place() -> String:
	return "Verla" if counted.size() >= NEED else "Squirrel"


func progress() -> String:
	return "Show Verla the photos" if counted.size() >= NEED else "%d of %d. Press P to photograph one" % [counted.size(), NEED]


func part() -> float:
	return float(counted.size()) / NEED
