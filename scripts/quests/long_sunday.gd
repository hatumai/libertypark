class_name LongSunday
extends Quest
## The long one. It has been ten past five all day, and there is a reason, and the reason is kind.
## A drum in five pieces, a notebook, a tape, and two people on a bench. evening.gd does the ending.

const PIECES := {"shell": "Grandmother's shell", "ring": "The brass ring", "rope": "A hundred feet of rope", "skin": "The drumskin", "mallet": "The mallet"}
const WHERE := {"shell": "Old mill", "ring": "Carousel", "rope": "Ferris wheel", "skin": "North island", "mallet": "Aviary"}
const NEED := 3
const LOUD := 3            # which barrel knocks back
const BENCH := Vector2(8.0, 234.0)
static var me: LongSunday
## 1 asking the time, 2 see Raven, 3 five pieces, 4 back to Bear, 5 the tape, 6 the bench, 7 play, 8 night
var step := 0
var told := {}
var got: Array[String] = []
var iron := 0
var talks := 0             # with the two on the bench: 1 he sent you to her, 2 she said it's time
var heard := false         # the right barrel has answered
var reach := ""            # something to grab, shown by the screen
var raven: NPC
var flor: NPC
var lou: NPC
var walt: NPC
var june: NPC
var trunk_at := Vector3.ZERO
var _drum: Node3D
var _arm: Node3D
var _coil: Node3D
var _tin: Node3D
var _up := 0.0
var _said_top := false
var _passed := true
var _held := false         # the grab button was already down
var _after := ""           # afternoon or night, once the conversation is over
var _built := false


func _init() -> void:
	super("long_sunday", "Ten past five")
	me = self


func setup() -> void:
	me = self
	var crowd: Node = Quests.park.get_node("Crowd")
	giver = crowd.bear
	flor = Game.staff.get("gardener")
	for n: NPC in crowd.npcs:
		if n.title == "Raven": raven = n
		elif n.title == "Carousel operator": lou = n
	if lou:
		lou.alias = "Lou"
		lou.alias_look = "the carousel operator"
	var xf := Transform3D(Basis(Vector3.UP, PI / 2), Game.at(BENCH.x, BENCH.y))
	walt = Quests.person("gramps", "Walt", "the old man with the watch", "bench", BENCH.x + 0.02, BENCH.y - 0.36, PI / 2, xf.origin.y - Game.h(BENCH.x, BENCH.y - 0.36))
	june = Quests.person("abuela", "June", "the old woman beside him", "bench", BENCH.x + 0.02, BENCH.y + 0.36, PI / 2, xf.origin.y - Game.h(BENCH.x, BENCH.y + 0.36))
	if _built: return
	_built = true
	var b := MB.new()
	Quests.park.get_node("Structures").bench(b, xf)
	b.node(Quests.park, Vector3.ZERO, false, 150.0)
	MB.solid(Quests.park, xf.origin + Vector3(0, 0.3, 0), Vector3(1.7, 0.6, 0.5), PI / 2)
	# the three birds with something to count
	var birds := [["wilson_6", "Count the kookaburra", "kookaburra"], ["ground_hornbill", "Count the ground hornbill", "boom"], ["sandhill", "Bow to the crane, and say please", "crane"]]
	for i in 3:
		for e in Game.places.exhibits:
			if e.id != birds[i][0]: continue
			var n := Node3D.new()
			Quests.park.add_child(n)
			n.position = Vector3(e.c[0], e.y + 1.0, e.c[1])
			Game.add_interact(n, Vector3.ZERO, maxf(e.s[0], e.s[1]) * 0.5 + 2.6, func() -> String: return birds[i][1] if LongSunday.me.hunting("mallet") else "", func():
				Game.play_at(birds[i][2], n.global_position, 2.0, 1.0, 45)
				Game.say(LongSunday.me.words.count[i].line, "", 7.0))


## Still looking for this piece?
func hunting(piece: String) -> bool:
	return step == 3 and not piece in got


func keep() -> Array[String]:
	return ["step", "told", "got", "iron", "talks", "heard"]


func resume() -> void:
	_go()
	if step >= 3: _hide_things()
	if step >= 5: _stand_drum()


func start() -> void:
	super()
	_go()


func _go() -> void:
	step = maxi(step, 1)
	var t := Quests.park.get_tree()
	if not t.process_frame.is_connected(_each): t.process_frame.connect(_each)


func _to(s: int, what: String) -> void:
	step = s
	touch()
	Quests.news.emit(what)


# ---------------------------------------------------------------- talking

func option(n: NPC) -> String:
	if n == giver:
		if done: return words.option[2 if Evening.me.night() else 3].line
		if step == 5 or step == 6 and talks == 0: return words["option sixth"][0].line
		return words.option[0 if step == 0 else 1].line if step != 6 else ""
	if done: return ""
	if n == raven and step in [2, 3]: return words["option raven"][0].line if step == 2 else words.option[1].line
	if n == flor and step == 3: return words["option flor"][0].line
	if n == lou and hunting("ring"): return words["option lou"][0].line
	if n == walt and step == 6: return words["option walt"][0].line if talks != 1 else words["option walt"][1].line
	if n == june and step == 6 and talks >= 1: return words["option june"][0].line
	if step == 1 and not told.has(n) and told.size() < NEED and not n in [walt, june, raven]: return words["option time"][0].line
	return ""


func ask(n: NPC) -> Dictionary:
	if n == giver:
		if done: return talk("again" if Evening.me.night() else "again night")
		match step:
			0: return talk("offer")
			1: return talk("counted" if told.size() >= NEED else "wait")
			2: return talk("club")
			3: return talk("bear pieces")
			4: return talk("bear back")
			5, 6: return talk("bear sixth")
		return talk("bear ready")
	if n == raven: return talk("raven" if step == 2 else "raven wait")
	if n == flor and step == 3: return talk("flor")
	if n == lou and step == 3: return talk("lou")
	if n == walt: return talk("walt" if talks == 0 else ("walt wait" if talks == 1 else "walt yes"))
	if n == june: return talk("june" if talks == 1 else "june wait")
	told[n] = true
	touch()
	if told.size() >= NEED: Quests.news.emit("Ten past five, three times. Tell Brother Bear")
	return talk("time kid" if Talk.PERSONA.get(n.who, "") == "kid" else "time")


func hello(n: NPC) -> String:
	if n == giver: return words.hello[2 if done else (1 if started else 0)].line if not done or Evening.me.night() else ""
	if n == raven: return "" if step < 2 else words["hello raven"][0 if step == 2 else (2 if done else 1)].line
	if n == flor: return "" if step < 3 else words["hello flor"][0 if step < 5 else (2 if done and Evening.me.night() else 1)].line
	if n == lou: return "" if step < 3 else words["hello lou"][2 if done and Evening.me.night() else (1 if "ring" in got else 0)].line
	if n == walt: return words["hello walt"][2 if done else (1 if step >= 3 else 0)].line
	if n == june: return words["hello june"][2 if done else (1 if step >= 3 else 0)].line
	return ""


func wants(n: NPC) -> bool:
	if done: return false
	match step:
		0, 4, 5, 7: return n == giver
		1: return option(n) != "" and (n != giver or told.size() >= NEED)
		2: return n == raven
		3: return n in [flor, lou] and option(n) != ""
		6: return n == (june if talks == 1 else walt)
	return false


func tag(w: PackedStringArray, n: NPC) -> bool:
	match w[0]:
		"club":
			if step == 1: _to(2, "Raven has something for you")
		"notebook":
			if step == 2:
				Game.finds.append(Club.NOTEBOOK)
				Game.found.emit(Club.NOTEBOOK)
				_hide_things()
				_to(3, "The Sunday Club's notebook. Press N to read it")
		"shopkey":
			Game.take_key("shop", "Parks shop key")
		"built":
			if step == 4:
				_stand_drum()
				Game.play_at("bongo_low", giver.global_position + Vector3(0, 1, 0), -4, 0.6, 20)
				for p in PIECES: Game.finds.erase(PIECES[p])
				_to(5, "She's together, but she isn't awake")
		"asked":
			if talks == 0:
				talks = 1
				touch()
		"told":
			if talks == 1:
				talks = 2
				Quests.news.emit("It's time. Tell Walt")
				touch()
		"watch":
			if step == 6:
				Game.finds.append("Walt's watch, not ticking yet")
				Game.found.emit("Walt's watch, not ticking yet")
				_to(7, "Go to the drums, when you're ready")
		"day", "night": _after = w[0]
		_: return super(w, n)
	return true


# ---------------------------------------------------------------- where next

func marks() -> Array[Vector3]:
	var r: Array[Vector3] = []
	match step:
		1: if told.size() >= NEED: r.append(over(giver))
		2: r.append(over(raven))
		3:
			var p := following()
			if p == "": return r
			if p == "shell": r.append(Game.at(-23.6, 229.0, 2.4))
			elif p == "ring": r.append(Quests.park.get_node("Rides/Carousel").gate + Vector3(0, 2.4, 0))
			elif p == "rope": r.append(Quests.park.get_node("Rides/Ferris").gate + Vector3(0, 2.4, 0))
			elif p == "skin": r.append(trunk_at + Vector3(0, 1.4, 0) if Game.player.ride is PaddleBoat else Vector3(Game.DOCK[1].x, Game.dock_y() + 1.6, Game.DOCK[1].y))
			elif p == "mallet": r.append(Vector3(Game.places.gate[0], 6.4, Game.places.gate[1]) if not Game.keys.has("ticket") else Vector3(-166.4, 5.6, 355.5))
			if Game.player.is_mounted() and not Game.player.ride is PaddleBoat: r.clear()
		4: r.append(over(giver))
		5: r.append(Game.at(-43.4, 1.7, 3.5))
		6: r.append(over(june if talks == 1 else walt, 1.45))
		7: if not Evening.busy(): r.append(over(Quests.park.get_node("Bongos"), 1.1))
	return r


## The piece whose verse you read last.
func following() -> String:
	var p: int = Club.me.page if Club.me else 0
	if p < 1 or p > Club.VERSES.size(): return ""
	return Club.VERSES[p - 1][0] if not Club.VERSES[p - 1][0] in got else ""


func place() -> String:
	match step:
		1, 4: return "Brother Bear"
		2: return "Raven"
		3: return ("Dock" if following() == "skin" and not Game.player.ride is PaddleBoat else WHERE.get(following(), ""))
		5: return "Chase house"
		6: return "June" if talks == 1 else "Walt"
	return "Bongos"


func progress() -> String:
	match step:
		1: return "Tell Brother Bear he isn't crazy" if told.size() >= NEED else "Ask people what time it is, %d of %d" % [told.size(), NEED]
		2: return "Tell Raven it's time"
		3: return "Find the drum, %d of 5. " % got.size() + ("Pick a page in the notebook (N)" if following() == "" else "Now: " + WHERE[following()])
		4: return "Take all five pieces to Brother Bear"
		5: return "Hear the tape in the Chase house office"
		6: return ["Talk to the man with the watch", "Ask June", "Tell Walt it's time"][talks]
		7: return "Keep the beat until the sun goes down" if Evening.busy() else "Sit down at the bongos"
	return ""


# ---------------------------------------------------------------- the five pieces

func _found(p: String) -> void:
	if p in got: return
	got.append(p)
	Game.finds.append(PIECES[p])
	Game.found.emit(PIECES[p])
	Game.play_at("bell", Game.player.global_position + Vector3(0, 1.5, 0), -6, 0.8, 20)
	Game.say(words["found " + p][0].line, "", 11.0)
	touch()
	if got.size() == PIECES.size():
		step = 4
		Quests.news.emit(words["pieces done"][0].line)


func barrel_label(i: int) -> String:
	if not hunting("shell"): return "Look at the barrels" if i == 2 else ""
	return "Lift the lid" if heard and i == LOUD else "Knock on the barrel"


func knock(i: int, at: Vector3) -> void:
	if not hunting("shell"):
		Game.say(words.misc[3].line, "", 5.0)
	elif i != LOUD:
		Game.play_at("step_hard1", at, 2.0, [0.62, 0.70, 0.58, 1.0, 0.66][i], 18)
		Game.say(words.misc[i % 3].line, "", 4.5)
	elif not heard:
		heard = true
		Game.play_at("step_hard1", at, 2.0, 0.6, 18)
		await Quests.park.get_tree().create_timer(1.1, false).timeout
		Game.play_at("grandmother", at, -9.0, 1.0, 40)
		Game.say(words.misc[6].line, "", 7.0)
	else: _found("shell")


func trunk_label() -> String:
	return "Look at the lock" if hunting("mallet") else "Look at the trunk"


func trunk() -> void:
	if not hunting("mallet"):
		Game.say(words.misc[5 if "mallet" in got else 4].line, "", 6.0)
		return
	Club.me.opened = func(): LongSunday.me._found("mallet")
	Club.me.open("lock")


func tape_label() -> String:
	return "Play the tape marked SUNDAY" if step >= 5 else "Look at the tape machine"


func play_tape() -> void:
	if step < 5:
		Game.say("A reel of tape, already threaded. The label says SUNDAY, and nothing else. It can wait. It looks good at waiting.", "", 6.0)
		return
	if Evening.busy(): return
	Game.play_at("click", Game.player.global_position + Vector3(0, 1, 0), 0, 0.6, 15)
	var lines := []
	for l in words.tape: lines.append([l.line.get_slice("|", 0), l.line.get_slice("|", 1)])
	Evening.me.scene(lines, func():
		if step != 5: return
		_to(6, "Two people on a bench by the pond")
		Game.say(words["after tape"][0].line, "", 12.0))


## The ring arm on the carousel, the rope in the ferris wheel, the tin trunk on the island.
func _hide_things() -> void:
	if _arm: return
	var car: Node3D = Quests.park.get_node("Rides/Carousel")
	var b := MB.new()
	var red := Color(0.70, 0.12, 0.11)
	b.tube("gloss", Vector3(0, 0.05, 8.5), Vector3(0, 2.5, 8.5), 0.07, 0.06, red, 10)
	b.lathe("gloss", Transform3D(Basis(), Vector3(0, 2.5, 8.5)), [[0.10, 0.0], [0.12, 0.08], [0.0, 0.18]], Color(0.80, 0.58, 0.20), 12)
	b.tube("wood", Vector3(0, 2.32, 8.6), Vector3(0, 2.12, 7.0), 0.06, 0.05, Color(0.94, 0.90, 0.78), 8)
	var ring := []
	for i in 19: ring.append(Vector3(cos(TAU * i / 18) * 0.09, 1.98 + sin(TAU * i / 18) * 0.09, 6.95))
	b.path("metal", ring, 0.014, Color(0.86, 0.66, 0.22), 6)
	_arm = b.node(car, Vector3.ZERO, false, 90.0)
	var g: Vector3 = car.gate - car.global_position
	_arm.rotation.y = atan2(g.x, g.z) + PI
	b = MB.new()
	for i in 6:
		var loop := []
		for k in 25: loop.append(Vector3(cos(TAU * k / 24) * (0.36 - 0.012 * (i % 3)), 0.0 + 0.035 * i, sin(TAU * k / 24) * (0.36 - 0.012 * (i % 3))))
		b.path("cloth", loop, 0.022, Color(0.80, 0.68, 0.46), 6)
	b.b("cloth", Vector3(-0.30, -0.06, 0.2), Vector3(0.10, 0.12, 0.006), Color(0.95, 0.92, 0.80))
	_coil = b.node(Quests.park.get_node("Rides/Ferris"), Vector3(0, -60, 0), false, 60.0)
	# the near side of the north island, a step up from the water
	var isl: PackedVector2Array = Game.islands[0]
	for q in Game.islands: if _middle(q).y < _middle(isl).y: isl = q
	var best := isl[0]
	for q in isl: if q.distance_to(Game.DOCK[1]) < best.distance_to(Game.DOCK[1]): best = q
	best = best.move_toward(_middle(isl), 2.2)
	trunk_at = Game.at(best.x, best.y)
	b = MB.new()
	b.b("metal", Vector3(0, 0.24, 0), Vector3(0.95, 0.44, 0.55), Color(0.42, 0.20, 0.16))
	b.b("metal", Vector3(0, 0.49, 0), Vector3(0.99, 0.07, 0.59), Color(0.48, 0.24, 0.18))
	for s in [-0.34, 0.34]: b.b("metal", Vector3(s, 0.28, 0), Vector3(0.05, 0.52, 0.61), Color(0.70, 0.66, 0.56))
	b.b("cloth", Vector3(0.1, 0.54, 0), Vector3(0.5, 0.03, 0.4), Color(0.85, 0.75, 0.20), 0.3)
	_tin = b.node(Quests.park, trunk_at, false, 120.0)
	_tin.rotation.y = 0.6


static func _middle(p: PackedVector2Array) -> Vector2:
	var s := Vector2.ZERO
	for q in p: s += q
	return s / p.size()


## Grandmother, in the middle of the dirt.
func _stand_drum() -> void:
	if _drum: return
	var b := MB.new()
	var oak := Color(0.46, 0.24, 0.12)
	b.lathe("wood", Transform3D(), [[0.62, 0.10], [0.80, 0.35], [0.88, 0.70], [0.84, 1.02], [0.76, 1.22]], oak, 28)
	b.lathe("metal", Transform3D(), [[0.775, 1.13], [0.805, 1.15], [0.805, 1.21], [0.775, 1.23]], Color(0.88, 0.66, 0.24), 28)
	b.lathe("cloth", Transform3D(), [[0.765, 1.215], [0.74, 1.245], [0.0, 1.25]], Color(0.90, 0.78, 0.55), 28)
	b.lathe("cloth", Transform3D(), [[0.655, 0.16], [0.685, 0.19], [0.66, 0.22]], Color(0.80, 0.68, 0.46), 24)
	for i in 24:
		var a := TAU * i / 24
		var c := TAU * (i + 0.5) / 24
		var e := TAU * (i + 1) / 24
		for q in [[a, c], [e, c]]:
			var pts := []
			for k in 7:
				var t := k / 6.0
				pts.append(Vector3(sin(lerpf(q[0], q[1], t)), 0, cos(lerpf(q[0], q[1], t))) * lerpf(0.80, 0.69, t) * (1.0 + 0.17 * sin(t * PI)) + Vector3(0, lerpf(1.14, 0.20, t), 0))
			b.path("cloth", pts, 0.009, Color(0.82, 0.71, 0.50), 4)
	for i in 3:
		var a := TAU * i / 3 + 0.4
		b.b("wood", Vector3(sin(a) * 0.52, 0.06, cos(a) * 0.52), Vector3(0.24, 0.14, 0.24), oak * 0.6, a)
	_drum = b.node(Quests.park, Game.at(Game.data.pit[0], Game.data.pit[1]), true)
	MB.solid(_drum, Vector3(0, 0.6, 0), Vector3(1.4, 1.3, 1.4))


# ---------------------------------------------------------------- every frame while it runs

func _each() -> void:
	if not self in Quests.all:
		Quests.park.get_tree().process_frame.disconnect(_each)
		return
	var pl: Node = Game.player
	reach = ""
	if pl == null or pl.get_tree().paused: return
	if step == 3:
		if pl.ride is PaddleBoat and hunting("skin") and plan(pl.ride.global_position, trunk_at) < 7.0:
			Game.play_at("duck", trunk_at, 2.0, 0.8, 40)
			_tin.visible = false
			_found("skin")
		elif pl.ride is Ride and pl.ride.ride_name == "carousel" and hunting("ring"): _ring(pl)
		elif pl.ride is Ride and pl.ride.ride_name == "ferris wheel" and hunting("rope"): _rope(pl)
	elif step == 7:
		var b: Node = Quests.park.get_node("Bongos")
		if b.playing and not Evening.busy(): Evening.me.begin()
	if _after != "" and Game.talk.npc == null:
		Evening.me.turn(_after == "night")
		_after = ""


func _ring(pl: Node) -> void:
	var car: Ride = pl.ride
	if car.state != Ride.RIDE: return
	var s: Vector3 = car.seats[car._seat].global_position - car.global_position
	var down := Input.is_action_pressed("jump")
	var now := down and not _held
	_held = down
	var off := angle_difference(_arm.rotation.y, atan2(s.x, s.z))
	if off < -0.9 or off > 0.9:
		_passed = false
		return
	if _passed: return
	if absf(off) < 0.20: reach = "Grab the ring!"
	if not now:
		if off > 0.45: _passed = true
		return
	_passed = true
	if absf(off) < 0.24:
		iron += 1
		Game.play_at("coin", pl.global_position + Vector3(0, 1.5, 0), 0, 0.7, 20)
		if iron > 2:
			_found("ring")
			Game.play_at("crowd", car.global_position, 4.0, 1.1)
		else: Game.say(words.ring[iron - 1].line, "", 5.0)
	else: Game.say(words.ring[2 if off < 0.0 else 3].line, "", 4.0)


func _rope(pl: Node) -> void:
	var w: Ride = pl.ride
	var s: Node3D = w.seats[w._seat]
	if _coil.get_parent() != s:
		_coil.reparent(s, false)
		_coil.transform = Transform3D(Basis(), Vector3(-0.05, 0.06, 0.1))
	if w.state != Ride.RIDE: return
	if s.global_position.y - w.wheel.global_position.y < w.R * 0.55:
		_up = 0.0
		return
	if not _said_top:
		_said_top = true
		Game.say(words.top[0].line, "", 6.0)
	_up = _up + pl.get_process_delta_time() if pl.pitch > 0.5 else 0.0
	if _up > 0.7:
		_coil.visible = false
		_found("rope")
