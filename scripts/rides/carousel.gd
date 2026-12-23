extends Ride
## 1930s Allan Herschell style merry-go-round under its pavilion.

var deck: Node3D
var _bob: Array = []


func build(crowd: Node) -> void:
	ride_name = "carousel"
	cruise = TAU / 19.0
	ride_time = 70.0
	seat_anim = "bike"
	gate = Game.at(position.x + 9.4, position.z + 3.0)
	var cream := Color(0.94, 0.90, 0.78)
	var red := Color(0.70, 0.12, 0.11)
	var gold := Color(0.80, 0.58, 0.20)
	var b := MB.new()
	b.lathe("stone", Transform3D(Basis(), Vector3(0, -0.6, 0)), [[10.4, 0.0], [10.4, 0.68], [0.0, 0.68]], Color(0.62, 0.60, 0.56), 8)
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(sin(a), 0, cos(a)) * 9.9
		b.tube("paint", p, p + Vector3(0, 4.3, 0), 0.14, 0.12, cream, 10)
		var c := TAU * (i + 1) / 8.0
		var q := Vector3(sin(c), 0, cos(c)) * 9.9
		b.tube("paint", p + Vector3(0, 4.2, 0), q + Vector3(0, 4.2, 0), 0.13, 0.13, cream, 6)
		bulbs(b, p * 1.02 + Vector3(0, 4.02, 0), q * 1.02 + Vector3(0, 4.02, 0), 14)
		MB.solid(self, p + Vector3(0, 1.5, 0), Vector3(0.3, 3, 0.3))
		b.lathe("wood", Transform3D(), [[11.0, 4.15], [10.9, 4.35], [5.0, 6.3], [1.2, 7.2], [1.2, 7.9], [0.0, 8.6]], red.darkened(0.35) if i % 2 else Color(0.80, 0.74, 0.60), 1, a, c)
		b.lathe("wood", Transform3D(), [[10.8, 4.2], [1.0, 6.9]], Color(0.55, 0.42, 0.30), 1, a, c)
	b.tube("metal", Vector3(0, 0, 0), Vector3(0, 6, 0), 0.35, 0.35, cream, 12)
	b.node(self, Vector3.ZERO, true)

	deck = Node3D.new()
	add_child(deck)
	var d := MB.new()
	d.lathe("wood", Transform3D(), [[7.2, 0.12], [7.2, 0.30], [1.4, 0.30]], Color(0.52, 0.37, 0.24), 36)
	d.lathe("gloss", Transform3D(), [[7.23, 0.14], [7.23, 0.28]], red, 36)
	for i in 16:
		var a := TAU * i / 16.0
		var c := TAU * (i + 1) / 16.0
		var col: Color = [red, cream, Color(0.10, 0.36, 0.46), cream][i % 4]
		# centre drum with mirrors, and the scalloped top
		d.lathe("paint", Transform3D(), [[1.5, 0.3], [1.5, 1.0]], col, 1, a, c)
		d.lathe("metal", Transform3D(), [[1.48, 1.0], [1.48, 2.6]], Color(0.82, 0.86, 0.88), 1, a, c)
		d.lathe("paint", Transform3D(), [[1.5, 2.6], [1.6, 3.4]], col, 1, a, c)
		d.lathe("cloth", Transform3D(), [[7.35, 3.45], [2.0, 4.6]], col, 2, a, c)
		d.lathe("gloss", Transform3D(), [[7.38, 3.05], [7.42, 3.5]], col, 1, a, c)
		d.lathe("gloss", Transform3D(), [[7.44, 3.48], [7.44, 3.56]], gold, 1, a, c)
		var m := (a + c) * 0.5
		d.b("bulb", Vector3(sin(a), 0, cos(a)) * 7.46 + Vector3(0, 3.28, 0), Vector3(0.08, 0.08, 0.08), Color(1, 0.88, 0.62))
		d.lathe("gloss", Transform3D(Basis(Vector3.UP, m) * Basis(Vector3.RIGHT, PI / 2), Vector3(sin(m), 0, cos(m)) * 7.40 + Vector3(0, 3.28, 0)), [[0.17, 0.0], [0.15, 0.03], [0.0, 0.03]], gold, 12)
		d.tube("wood", Vector3(sin(a), 0, cos(a)) * 1.5 + Vector3(0, 3.42, 0), Vector3(sin(a), 0, cos(a)) * 7.3 + Vector3(0, 3.42, 0), 0.04, 0.03, gold, 5)
	d.node(deck)

	var hs: Node = (load("res://assets/props/horses.glb") as PackedScene).instantiate()
	var kids := ["girl", "boy", "kid2", "girl", "mom", "boy", "kid2", "raver"]
	var poles := MB.new()
	var n := 0
	for ring in [[5.9, 14], [4.2, 10]]:
		for i in ring[1]:
			var a: float = TAU * (i + (0.5 if ring[1] == 10 else 0.0)) / ring[1]
			var s := Node3D.new()
			deck.add_child(s)
			s.position = Vector3(sin(a), 0, cos(a)) * ring[0]
			s.rotation.y = a + PI / 2
			var mi: MeshInstance3D = hs.find_child(["white", "brown", "black"][(n * 2 + n / 3) % 3], true, false).duplicate()
			s.add_child(mi)
			mi.owner = null
			mi.visibility_range_end = 110
			poles.tube("metal", s.position + Vector3(0, 0.3, 0), s.position + Vector3(0, 3.6, 0), 0.022, 0.022, gold, 7)
			seats.append(s)
			_bob.append(a * 3.0 + (0.0 if ring[1] == 14 else 2.0))
			if n % 3 == 1:
				var k: String = kids[(n / 3) % kids.size()]
				var hip: float = People.cast[k].hip if People.cast else 0.9
				var r: NPC = crowd.put(s, k, "bike", Transform3D(Basis(), Vector3(0, 1.17 - hip * 1.03, -0.12)))
				r.frozen = true
			elif ring[1] == 14: free_seats.append(n)
			n += 1
	poles.node(deck)
	hs.free()
	seat_off = Transform3D(Basis(), Vector3(0, 0.20, -0.12))
	crowd.add("vendor", "stand2", position.x + 8.6, position.z + 4.6, 1.2, "Carousel operator", ["Herschell built these animals in the thirties. Some are wood, some are metal. Knock and see.", "Pick a pony. The outside ones go faster."])
	music = Game.loop_at("carousel", self, Vector3(0, 3, 0), -5, 4.0, 60)
	finish_setup("Ride the carousel")


func board_error() -> float:
	if _seat < 0: return 1.0
	var g := gate - global_position
	var p := seats[_seat].position
	return wrapf(atan2(g.x, g.z) - atan2(p.x, p.z) - angle, -PI, PI)


func pose(_d: float) -> void:
	deck.rotation.y = angle
	for i in seats.size(): seats[i].position.y = 0.42 + sin(angle * 4.0 + _bob[i]) * 0.17


func on_board() -> String:
	return "Hold the pole. She is older than both of us."
