extends Ride
## Chain swing on the round pad.

var top: Node3D
var _arms: Array[Node3D] = []


func build(crowd: Node) -> void:
	ride_name = "swings"
	cruise = TAU / 7.5
	ride_time = 45.0
	gate = Game.at(position.x + 0.5, position.z + 6.3)
	var b := MB.new()
	var teal := Color(0.10, 0.42, 0.48)
	var cream := Color(0.94, 0.90, 0.80)
	b.lathe("stone", Transform3D(Basis(), Vector3(0, -0.4, 0)), [[1.5, 0.0], [1.5, 0.75], [0.0, 0.75]], Color(0.6, 0.6, 0.58), 16)
	b.lathe("gloss", Transform3D(), [[0.55, 0.3], [0.42, 1.2], [0.36, 5.2], [0.5, 5.4]], teal, 16)
	for i in 6: b.lathe("gloss", Transform3D(), [[0.60 - i * 0.02, 0.9 + i * 0.7], [0.60 - i * 0.02, 1.02 + i * 0.7]], cream if i % 2 else Color(0.90, 0.45, 0.12), 16)
	for i in 40:
		var a := TAU * i / 40.0
		var c := TAU * (i + 1) / 40.0
		if absf(angle_difference(a, 0.08)) < 0.2: continue
		var p := Vector3(sin(a), 0, cos(a)) * 6.0
		var q := Vector3(sin(c), 0, cos(c)) * 6.0
		b.tube("gloss", p, p + Vector3(0, 0.95, 0), 0.02, 0.02, cream, 5)
		for y in [0.5, 0.95]: b.tube("gloss", p + Vector3(0, y, 0), q + Vector3(0, y, 0), 0.016, 0.016, cream, 5)
	b.node(self, Vector3.ZERO, true)
	top = Node3D.new()
	add_child(top)
	top.position.y = 5.4
	var t := MB.new()
	for i in 16:
		var a := TAU * i / 16.0
		var c := TAU * (i + 1) / 16.0
		var col: Color = [Color(0.90, 0.45, 0.12), cream, teal, cream][i % 4]
		t.lathe("cloth", Transform3D(), [[3.7, 0.25], [1.6, 0.75], [0.0, 1.5]], col, 1, a, c)
		t.lathe("gloss", Transform3D(), [[3.7, -0.12], [3.74, 0.27]], col, 1, a, c)
		t.lathe("wood", Transform3D(), [[3.68, 0.2], [0.5, 0.1]], Color(0.5, 0.42, 0.34), 1, a, c)
		t.b("bulb", Vector3(sin(a), 0.08, cos(a)) * Vector3(3.78, 1, 3.78), Vector3(0.07, 0.07, 0.07), Color(1, 0.9, 0.65))
	t.node(top)
	var who := {0: "boy", 2: "raver", 3: "girl", 5: "skater", 7: "kid2", 8: "halter"}
	for i in 12:
		var a := TAU * i / 12.0
		var piv := Node3D.new()
		piv.position = Vector3(sin(a), 0, cos(a)) * 3.3
		piv.rotation.y = a
		top.add_child(piv)
		_arms.append(piv)
		var s := Node3D.new()
		s.position.y = -4.15
		s.rotation.y = PI / 2
		piv.add_child(s)
		seats.append(s)
		var m := MB.new()
		m.b("gloss", Vector3(0, 0, 0), Vector3(0.44, 0.04, 0.36), [teal, Color(0.90, 0.45, 0.12)][i % 2])
		m.b("gloss", Vector3(0, 0.24, -0.2), Vector3(0.44, 0.34, 0.03), [teal, Color(0.90, 0.45, 0.12)][i % 2])
		for x in [-0.22, 0.22]:
			m.tube("metal", Vector3(x, 0.02, 0.15), Vector3(x, 0.40, 0), 0.008, 0.008, Color(0.7, 0.7, 0.7), 4)
			m.tube("metal", Vector3(x, 0.40, -0.18), Vector3(x, 0.40, 0.1), 0.012, 0.012, Color(0.7, 0.7, 0.7), 4)
			m.tube("metal", Vector3(x, 0.40, 0), Vector3(x, 4.15, 0), 0.008, 0.008, Color(0.7, 0.7, 0.7), 4)
		m.node(s, Vector3.ZERO, false, 90)
		if who.has(i): crowd.put(s, who[i], "bench", Transform3D(Basis(), Vector3(0, -0.47, 0.05)))
		else: free_seats.append(i)
	seat_off = Transform3D(Basis(), Vector3(0, -0.47, 0.05))
	finish_setup("Ride the swings")


func board_error() -> float:
	if _seat < 0: return 1.0
	return wrapf(TAU * _seat / 12.0 + angle - 0.08, -PI, PI) * -1.0


func pose(_d: float) -> void:
	top.rotation.y = angle
	var lean := atan(omega * omega * 5.0 / 9.8) * 0.95
	for i in _arms.size(): _arms[i].rotation = Vector3(-lean + sin(clock * 2.0 + i) * 0.015, TAU * i / 12.0, 0)
