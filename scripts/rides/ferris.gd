extends Ride
## The small eight-carriage wheel by the promenade. Carriage count from a 2002 newspaper report;
## colours and size are guesses.

const R := 5.4
const HUB := 7.6
const COLS := [Color(0.78, 0.13, 0.12), Color(0.93, 0.70, 0.12), Color(0.10, 0.35, 0.65), Color(0.13, 0.50, 0.28)]
var wheel: Node3D


func build(crowd: Node) -> void:
	ride_name = "ferris wheel"
	cruise = TAU / 26.0
	ride_time = 104.0
	seat_off = Transform3D(Basis(Vector3.UP, 0), Vector3(0.0, -1.72, 0.0))
	gate = Game.at(position.x + 1.6, position.z - 2.9)
	var b := MB.new()
	var steel := Color(0.88, 0.87, 0.83)
	for s in [-1.25, 1.25]:
		for e in [-2.7, 2.7]: b.tube("gloss", Vector3(e, 0, s * 1.35), Vector3(0, HUB, s), 0.11, 0.08, Color(0.12, 0.30, 0.55), 10)
		b.tube("gloss", Vector3(-1.45, 3.55, s * 1.19), Vector3(1.45, 3.55, s * 1.19), 0.05, 0.05, Color(0.12, 0.30, 0.55), 8)
		b.lathe("gloss", Transform3D(Basis(Vector3.RIGHT, PI / 2 * signf(s)), Vector3(0, HUB, s)), [[0.26, 0.0], [0.26, 0.12], [0.0, 0.2]], COLS[1], 16)
	# loading deck, ticket box, fence
	b.b("wood", Vector3(0, 0.12, 0), Vector3(3.6, 0.26, 2.2), Color(0.50, 0.40, 0.30))
	b.b("wood", Vector3(0.6, 0.06, -1.7), Vector3(1.6, 0.13, 1.2), Color(0.50, 0.40, 0.30))
	b.b("paint", Vector3(-2.3, 0.6, -2.4), Vector3(0.7, 1.2, 0.6), COLS[2])
	b.b("metal", Vector3(-2.3, 1.25, -2.4), Vector3(0.74, 0.06, 0.64), steel)
	b.tube("metal", Vector3(-2.2, 1.25, -2.4), Vector3(-2.1, 1.55, -2.45), 0.02, 0.02, steel)
	for seg in [[Vector2(-6.2, -3.2), Vector2(-0.2, -3.2)], [Vector2(3.0, -3.2), Vector2(6.2, -3.2)], [Vector2(-6.2, 3.0), Vector2(6.2, 3.0)], [Vector2(-6.2, -3.2), Vector2(-6.2, 3.0)], [Vector2(6.2, -3.2), Vector2(6.2, 3.0)]]:
		var n := maxi(1, int(seg[0].distance_to(seg[1]) / 0.16))
		for i in n + 1:
			var p: Vector2 = seg[0].lerp(seg[1], float(i) / n)
			var post := i % 12 == 0 or i == n
			b.tube("gloss", Vector3(p.x, 0, p.y), Vector3(p.x, 1.08 if post else 0.98, p.y), 0.03 if post else 0.008, 0.03 if post else 0.008, steel, 5, false)
		for y in [0.14, 0.98]: b.tube("gloss", Vector3(seg[0].x, y, seg[0].y), Vector3(seg[1].x, y, seg[1].y), 0.018, 0.018, steel, 5)
		var mid: Vector2 = (seg[0] + seg[1]) / 2
		var ln: float = seg[0].distance_to(seg[1])
		MB.solid(self, Vector3(mid.x, 0.6, mid.y), Vector3(ln, 1.4, 0.1) if seg[0].y == seg[1].y else Vector3(0.1, 1.4, ln))
	b.node(self, Vector3.ZERO, true)

	wheel = Node3D.new()
	wheel.position.y = HUB
	add_child(wheel)
	var w := MB.new()
	w.tube("metal", Vector3(0, 0, -1.3), Vector3(0, 0, 1.3), 0.13, 0.13, steel, 14)
	for s in [-1.0, 1.0]:
		w.lathe("gloss", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, s)), [[0.0, -0.06], [0.62, -0.06], [0.62, 0.06], [0.0, 0.06]], COLS[0], 20)
		for i in 8:
			var a := TAU * i / 8.0
			var c := TAU * (i + 1) / 8.0
			var p := Vector3(cos(a), sin(a), 0) * R + Vector3(0, 0, s)
			var q := Vector3(cos(c), sin(c), 0) * R + Vector3(0, 0, s)
			w.tube("gloss", Vector3(0, 0, s), p, 0.055, 0.045, steel, 8)
			w.tube("gloss", p, q, 0.045, 0.045, COLS[i % 4], 8)
			w.tube("gloss", p * Vector3(0.6, 0.6, 1), q * Vector3(0.6, 0.6, 1), 0.03, 0.03, steel, 6)
			w.tube("gloss", p * Vector3(0.6, 0.6, 1), q, 0.018, 0.018, steel, 4)
			w.tube("gloss", q * Vector3(0.6, 0.6, 1), p, 0.018, 0.018, steel, 4)
			bulbs(w, p + Vector3(0, 0, s * 0.07), q + Vector3(0, 0, s * 0.07), 9)
			bulbs(w, Vector3(0, 0, s * 1.08) + (p - Vector3(0, 0, s)) * 0.13, p + Vector3(0, 0, s * 0.07), 9)
			if s > 0: w.tube("metal", p, Vector3(p.x, p.y, -1.0), 0.04, 0.04, steel, 8)
	w.node(wheel)
	var riders := {1: ["mom", "girl"], 3: ["halter", "skater"], 4: ["dad", "boy"], 6: ["college", "raver"]}
	for i in 8:
		var s := Node3D.new()
		wheel.add_child(s)
		var a := TAU * i / 8.0
		s.position = Vector3(cos(a), sin(a), 0) * R
		seats.append(s)
		_carriage(COLS[i % 4]).node(s)
		if riders.has(i):
			for k in 2: crowd.put(s, riders[i][k], "bench", Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.0, -1.72, -0.30 + 0.60 * k)))
		else: free_seats.append(i)
	seat_off = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0.0, -1.72, 0.22))
	crowd.add("college", "stand2", position.x - 2.4, position.z - 2.9 + 1.2, 2.2, "Ride operator", ["Two bucks. Four times around, five if I am not paying attention.", "Drums all day long. I hear them in my sleep.", "From the top you can see clear to Olympus."])
	Game.loop_at("motor", self, Vector3(0, 1, 0), -16, 2.0, 25)
	finish_setup("Ride the ferris wheel")


func _carriage(c: Color) -> MB:
	# open tub with a bench and a little canopy, hung from the pivot at the origin
	var b := MB.new()
	var cream := Color(0.93, 0.89, 0.78)
	b.b("metal", Vector3(0, -1.74, 0), Vector3(1.0, 0.05, 1.3), Color(0.45, 0.45, 0.45))
	for z in [-0.66, 0.66]:
		b.quad("gloss", Vector3(-0.55, -0.92, z), Vector3(0.0, -1.10, z), Vector3(0.0, -1.76, z), Vector3(-0.45, -1.76, z), c)
		b.quad("gloss", Vector3(0.0, -1.10, z), Vector3(0.62, -1.28, z), Vector3(0.50, -1.76, z), Vector3(0.0, -1.76, z), c)
		b.quad("gloss", Vector3(0.0, -1.10, z), Vector3(-0.55, -0.92, z), Vector3(-0.45, -1.76, z), Vector3(0.0, -1.76, z), c)
		b.quad("gloss", Vector3(0.62, -1.28, z), Vector3(0.0, -1.10, z), Vector3(0.0, -1.76, z), Vector3(0.50, -1.76, z), c)
		b.tube("metal", Vector3(0, -1.10, z), Vector3(0, 0.12, z), 0.022, 0.022, cream, 8)
		b.path("metal", [Vector3(-0.55, -0.92, z), Vector3(0, -1.10, z), Vector3(0.62, -1.28, z)], 0.025, cream)
	b.b("gloss", Vector3(0.56, -1.52, 0), Vector3(0.05, 0.48, 1.32), c)
	b.b("gloss", Vector3(-0.50, -1.34, 0), Vector3(0.05, 0.84, 1.32), c)
	b.b("cloth", Vector3(-0.18, -1.30, 0), Vector3(0.55, 0.09, 1.22), Color(0.16, 0.14, 0.13))
	b.b("cloth", Vector3(-0.42, -1.02, 0), Vector3(0.08, 0.50, 1.22), Color(0.16, 0.14, 0.13))
	b.tube("metal", Vector3(0.36, -1.06, -0.66), Vector3(0.36, -1.06, 0.66), 0.022, 0.022, cream, 8)
	b.tube("metal", Vector3(0, 0, -0.98), Vector3(0, 0, 0.98), 0.03, 0.03, cream, 8)
	for i in 8:
		b.lathe("cloth", Transform3D(Basis(), Vector3(0, 0.1, 0)), [[0.88, -0.02], [0.45, 0.22], [0.0, 0.34]], c if i % 2 else cream, 1, TAU * i / 8, TAU * (i + 1) / 8)
		b.lathe("cloth", Transform3D(Basis(), Vector3(0, 0.1, 0)), [[0.87, -0.14], [0.88, -0.02]], c if i % 2 else cream, 1, TAU * i / 8, TAU * (i + 1) / 8)
	return b


func board_error() -> float:
	# pivot at the very bottom of the wheel. The wheel turns so riders face forward going up.
	return wrapf(-PI / 2 - (TAU * _seat / 8.0 + angle), -PI, PI) if _seat >= 0 else 1.0


func pose(_d: float) -> void:
	wheel.rotation.z = angle
	for i in 8:
		seats[i].rotation.z = -angle + sin(clock * 1.7 + i) * 0.03 * (0.4 + absf(omega) * 6.0)


func on_board() -> String:
	return "Bar down. Look east when you get to the top."
