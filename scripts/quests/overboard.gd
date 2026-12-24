class_name Overboard
extends Quest
## Something is floating in the pond. It takes a paddleboat, and more than one try, to find out what.

const WISH := [Vector2(58, 215), Vector2(92, 222), Vector2(66, 246)]
const NAMES := ["One wet flip-flop", "Somebody's toupee", "Kip's frisbee"]
var things: Array = []        # [node, position]
var got := 0


func _init() -> void:
	super("overboard", "Frisbee overboard")


func setup() -> void:
	giver = Quests.person("skater", "Kip", "the skater glaring at the pond", "stand", 26, 183, 0.8)


func start() -> void:
	super()
	_float()


func _float() -> void:
	for i in WISH.size():
		# nearest open water to the wished spot
		var at: Vector2 = WISH[i]
		var r := 0.0
		while Game.lake_depth(at) < 5.0 and r < 60.0:
			r += 1.0
			at = WISH[i] + Vector2.from_angle(r * 2.4) * r
		var b := MB.new()
		match i:
			0:
				b.box("cloth", Transform3D(Basis(), Vector3(0, 0.01, 0)), Vector3(0.11, 0.03, 0.27), Color(0.20, 0.70, 0.65))
				b.path("gloss", [Vector3(-0.05, 0.02, 0), Vector3(0, 0.07, 0.07), Vector3(0.05, 0.02, 0)], 0.008, Color(0.95, 0.35, 0.55), 5)
			1: b.lathe("cloth", Transform3D(Basis().scaled(Vector3(1.0, 1, 1.25)), Vector3.ZERO), [[0.15, 0.0], [0.14, 0.04], [0.09, 0.07], [0.0, 0.08]], Color(0.36, 0.20, 0.09), 14)
			2: b.lathe("gloss", Transform3D(), [[0.137, 0.0], [0.137, 0.02], [0.10, 0.032], [0.0, 0.034]], Color(0.98, 0.45, 0.10), 20)
		var n := b.node(Quests.park, Vector3(at.x, Game.water_level + 0.01, at.y))
		n.scale = Vector3.ONE * 1.6
		things.append(n)
	Quests.park.get_tree().process_frame.connect(_look)


## Every frame while the quest runs: bob, and hand over what the boat reaches.
func _look() -> void:
	if done or got >= NAMES.size() or not self in Quests.all:
		Quests.park.get_tree().process_frame.disconnect(_look)
		for t in things: if is_instance_valid(t): t.queue_free()
		return
	var now := Time.get_ticks_msec() / 1000.0
	for i in things.size():
		if is_instance_valid(things[i]):
			things[i].position.y = Game.water_level + 0.01 + sin(now * 1.4 + i) * 0.012
			things[i].rotation.y = now * 0.15 + i
	if not Game.player.ride is PaddleBoat: return
	for t in things:
		if is_instance_valid(t) and plan(t.global_position, Game.player.ride.global_position) < 2.6:
			things.erase(t)
			t.queue_free()
			# whichever one you reach first, the frisbee is always the last
			Game.finds.append(NAMES[got])
			Game.found.emit(NAMES[got])
			Game.play_at("splash", Game.player.global_position, -10, 1.3)
			Game.say(words.fished[got].line, "", 6.0)
			got += 1
			touch()
			return


func keep() -> Array[String]:
	return ["got"]


func resume() -> void:
	if done or got >= NAMES.size(): return
	_float()
	for i in got: things.pop_front().queue_free()


func ask(n: NPC) -> Dictionary:
	return talk("back") if started and got >= NAMES.size() else super(n)


func tag(w: PackedStringArray, n: NPC) -> bool:
	if w[0] == "throw":
		Game.finds.erase(NAMES[2])
		Game.play_at("splash", n.global_position + Vector3(8, 0, 12), -4)
		return true
	return super(w, n)


func marks() -> Array[Vector3]:
	if got >= NAMES.size(): return [over(giver)]
	var r: Array[Vector3] = []
	if Game.player.ride is PaddleBoat:
		for t in things: if is_instance_valid(t): r.append(t.global_position + Vector3(0, 0.7, 0))
	else: r.append(Vector3(Game.DOCK[1].x, Game.dock_y() + 1.6, Game.DOCK[1].y))
	return r


func place() -> String:
	return "Kip" if got >= NAMES.size() else ("Something" if Game.player.ride is PaddleBoat else "Boats")


func progress() -> String:
	if got >= NAMES.size(): return "Bring Kip the frisbee"
	return "Check what's floating out there" if Game.player.ride is PaddleBoat else "Take a paddleboat out from the dock"
