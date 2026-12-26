class_name Aviary
extends Node3D
## The bird exhibits, the round pavilion, the gate and everybody inside the fence.
## Which birds lived here is from the research notes; where most cages stood is our own guess.

const POST := Color(0.30, 0.36, 0.31)
const BARK := Color(0.40, 0.30, 0.21)
const SIGN := Color(0.15, 0.31, 0.25)
const CREAM := Color(0.96, 0.92, 0.80)
const WALLS := Color(0.66, 0.58, 0.47)

var flock := Flock.new()
var signs := {}
var ex := {}
var crowd: Node
var rng := RandomNumberGenerator.new()
var _bush: Mesh
var _bushes := []
var _calls := 6.0
var seen := {}


func build(crowd_: Node) -> void:
	crowd = crowd_
	rng.seed = 1938
	for l in FileAccess.get_file_as_string("res://assets/data/bird_signs.txt").split("\n"):
		if l == "" or l.begins_with("#"): continue
		var q := l.split("|")
		signs[q[0]] = q
	for e in Game.places.exhibits: ex[e.id] = e
	_bush = get_parent().get_node("World").bush_mesh()
	flock.name = "Flock"
	add_child(flock)
	flock.open()
	_gate()
	_flight()
	_pheasants("pheas_a", 6, [["swinhoe", 2, "bluemagpie", 2], ["bulbul", 2, "robin_p", 4], ["lacedove", 2, "bamboo", 2], ["greypeacock", 2], ["monal", 2], ["tragopan", 2]])
	_pheasants("pheas_b", 7, [["golden", 2], ["amherst", 2], ["silver", 2], ["reeves", 2], ["cheer", 2], ["laughing", 3], ["argus", 1]])
	_wilson()
	_ibis()
	_lory()
	_hornbills()
	_big_pens()
	_owls()
	_yards()
	_ponds()
	_show()
	_loose()
	_people()
	flock.close()
	_plant()


# ---------------------------------------------------------------- cages

func pen(id: String) -> Interior:
	var e: Dictionary = ex[id]
	return spot(String(id).to_pascal_case(), Vector2(e.c[0], e.c[1]), -deg_to_rad(e.yaw), Vector2(e.s[0], e.s[1]), e.y)


func spot(nm: String, at: Vector2, yaw: float, s: Vector2, y: float) -> Interior:
	var i := Interior.new()
	i.name = nm
	i.size = s
	i.rng.seed = hash(nm)
	i.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, y, at.y))
	add_child(i)
	return i


func done(i: Interior, near := 60.0, far := 170.0) -> void:
	i.finish(near * [0.7, 1.0, 1.2][Game.quality], far * [0.7, 1.0, 1.3][Game.quality])


## Which long side the nearest walk is on: -1 or 1 along the pen's own z.
func front(i: Interior) -> float:
	var best := INF
	var side := 1.0
	for w in Game.places.walks:
		for k in w.size() - 1:
			var a := Vector2(w[k][0], w[k][1])
			var c := Vector2(w[k + 1][0], w[k + 1][1])
			var q := Geometry2D.get_closest_point_to_segment(Vector2(i.position.x, i.position.z), a, c)
			var d := q.distance_to(Vector2(i.position.x, i.position.z))
			if d < best:
				best = d
				side = signf(i.to_local(Vector3(q.x, i.position.y, q.y)).z)
	return side if side != 0.0 else 1.0


func mesh_wall(i: Interior, a: Vector3, c: Vector3, h: float, posts := 3.0, solid := true) -> void:
	var L := Vector2(a.x - c.x, a.z - c.z).length()
	var up := Vector3(0, h, 0)
	i.b.quad("net", a + up, c + up, c, a, Color.WHITE, Vector2(L * 7.0, h * 7.0))
	var n := maxi(1, int(round(L / posts)))
	for k in n + 1:
		var p := a.lerp(c, float(k) / n)
		i.b.tube("metal", p - Vector3(0, 0.1, 0), p + up, 0.035, 0.035, POST, 6, false)
	for y in [0.06, h * 0.5, h]: i.b.tube("metal", a + Vector3(0, y, 0), c + Vector3(0, y, 0), 0.024, 0.024, POST, 5, false)
	if solid: i.hard((a + c) * 0.5 + Vector3(0, minf(h, 4.0) * 0.5, 0), Vector3(L, minf(h, 4.0), 0.12), atan2(-(c.z - a.z), c.x - a.x))


## Four sides of wire, a peaked or flat wire top.
func cage(i: Interior, h: float, peak := 0.0, w := 0.0, d := 0.0, x0 := 0.0) -> void:
	var hx := (w if w > 0.0 else i.size.x) * 0.5
	var hz := (d if d > 0.0 else i.size.y) * 0.5
	var c := [Vector3(x0 - hx, 0, -hz), Vector3(x0 + hx, 0, -hz), Vector3(x0 + hx, 0, hz), Vector3(x0 - hx, 0, hz)]
	for k in 4: mesh_wall(i, c[k], c[(k + 1) % 4], h)
	var top := h + peak
	for s in [-1.0, 1.0]:
		i.b.quad("net", Vector3(x0 - hx, h, s * hz), Vector3(x0 + hx, h, s * hz), Vector3(x0 + hx, top, 0), Vector3(x0 - hx, top, 0), Color.WHITE, Vector2(hx * 14.0, hz * 7.0))
		if peak > 0.0:
			i.b.tri("net", Vector3(x0 + s * hx, h, -hz), Vector3(x0 + s * hx, top, 0), Vector3(x0 + s * hx, h, hz), Color.WHITE, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector2(0, 0), Vector2(hz * 7.0, peak * 7.0), Vector2(hz * 14.0, 0))
	i.b.tube("metal", Vector3(x0 - hx, top, 0), Vector3(x0 + hx, top, 0), 0.03, 0.03, POST, 5, false)


## Low rail for the big walkers.
func paddock(i: Interior, h: float) -> void:
	var hx := i.size.x * 0.5
	var hz := i.size.y * 0.5
	var c := [Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)]
	for k in 4: mesh_wall(i, c[k], c[(k + 1) % 4], h, 2.6)


func hut(i: Interior, x: float, z: float, w: float, d: float, h: float, face: float, col := WALLS) -> void:
	# back and sides solid, open toward the visitors
	var t := 0.1
	i.b.b("wood", Vector3(x, h * 0.5, z - face * d * 0.5), Vector3(w, h, t), col)
	for s in [-1.0, 1.0]: i.b.b("wood", Vector3(x + s * w * 0.5, h * 0.5, z), Vector3(t, h, d), col)
	i.b.box("wood", Transform3D(Basis(Vector3.RIGHT, 0.12 * face), Vector3(x, h + 0.05, z)), Vector3(w + 0.4, 0.08, d + 0.5), Color(0.30, 0.26, 0.22))
	i.f.lathe("bulb", Interior.T(x, h - 0.45, z), [[0.0, 0.0], [0.07, 0.04], [0.05, 0.1]], Color(0.9, 0.35, 0.2), 9)


func perch(i: Interior, z: Dictionary, a: Vector3, c: Vector3, r := 0.035) -> void:
	i.f.tube("wood", a, c, r * 1.2, r * 0.9, BARK * rng.randf_range(0.85, 1.15), 7)
	var n := maxi(1, int(a.distance_to(c) / 0.55))
	# perches are kept in the zone's own frame
	var home: Transform3D = (z.xf as Transform3D).affine_inverse() * i.transform
	for k in n: z.perches.append(home * (a.lerp(c, (k + 0.5) / n) + Vector3(0, r, 0)))


## A dead tree with branches to sit on.
func snag(i: Interior, z: Dictionary, x: float, zz: float, h: float, r := 0.11, arms := 5, reach := 1.2) -> void:
	i.f.tube("wood", Vector3(x, -0.1, zz), Vector3(x + 0.15, h, zz + 0.1), r, r * 0.45, BARK, 9)
	for k in arms:
		var y := h * (0.35 + 0.62 * k / arms)
		var a := k * 2.4 + rng.randf()
		perch(i, z, Vector3(x + 0.08, y, zz), Vector3(x + 0.08 + cos(a) * reach, y + reach * 0.25, zz + sin(a) * reach), 0.03)


func bush(i: Interior, x: float, z: float, s := 0.6) -> void:
	_bushes.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.5), s)), i.transform * Vector3(x, -0.05, z)))


func rock(i: Interior, x: float, z: float, s: float, y := 0.0) -> void:
	i.f.lathe("stone", Interior.T(x, y - s * 0.12, z, rng.randf() * 6.0) * Transform3D(Basis().scaled(Vector3(1.0, rng.randf_range(0.5, 0.9), rng.randf_range(0.6, 1.0))), Vector3.ZERO), [[s * 0.95, 0.0], [s, s * 0.35], [s * 0.62, s * 0.85], [0.0, s]], Color(0.56, 0.50, 0.43) * rng.randf_range(0.85, 1.1), 7)


func zone(i: Interior, half := Vector2.ZERO, off := Vector3.ZERO) -> Dictionary:
	return {"xf": i.transform * Transform3D(Basis(), off), "half": half if half != Vector2.ZERO else i.size * 0.5 - Vector2(0.7, 0.7), "perches": [], "floor": i.position.y + 0.02, "face": i.rotation.y, "near": front(i)}


## A little board on a post: names, then a line about each bird every time you read it.
func board(i: Interior, x: float, z: float, yaw: float, kinds: Array, head := "", h := 0.86) -> void:
	var t := Interior.T(x, h, z, yaw) * Transform3D(Basis(Vector3.RIGHT, -0.45), Vector3.ZERO)
	for s in [-0.26, 0.26]: i.f.tube("wood", Vector3(x, 0, z) + Basis(Vector3.UP, yaw) * Vector3(s, -0.1, 0), Vector3(x, h, z) + Basis(Vector3.UP, yaw) * Vector3(s, 0, 0), 0.035, 0.035, BARK, 6)
	i.f.box("paint", t, Vector3(0.78, 0.46, 0.03), SIGN)
	var names: Array = kinds.map(func(k): return signs[k][1])
	var txt := "\n".join(names.slice(0, 4)) + ("\nand more" if names.size() > 4 else "")
	if head != "": txt = head
	var long := 1
	var rows := txt.split("\n")
	for r in rows: long = maxi(long, r.length())
	var l := Town.letters(i, txt, t * Vector3(0, 0, 0.02), yaw, minf(minf(0.085, 1.05 / long), 0.29 / rows.size()), CREAM, 12, "barlow-600")
	l.basis = t.basis
	var st := {"i": 0}
	Game.add_interact(i, i.basis * Vector3(x, h, z), 1.9, "Read the sign", func():
		var q: PackedStringArray = signs[kinds[st.i % kinds.size()]]
		seen[q[0]] = true
		var n := kinds.size()
		Game.say(q[3], q[1] + ("  (%d of %d)" % [st.i % n + 1, n] if n > 1 else ""), 6.0 + q[3].length() * 0.03)
		st.i += 1)


# ---------------------------------------------------------------- gate

func _gate() -> void:
	# a little yard inside the fence: window on one side, turnstile ahead
	var i := spot("Gate", Vector2(-20.4, 321.8), 0.0, Vector2(11.6, 4.8), Game.h(-20.4, 321.8))
	mesh_wall(i, Vector3(5.8, 0, 2.5), Vector3(-5.8, 0, 2.5), 2.2)
	mesh_wall(i, Vector3(-5.8, 0, 2.5), Vector3(-5.8, 0, 0.6), 2.2)
	mesh_wall(i, Vector3(-5.8, 0, -0.6), Vector3(-5.8, 0, -2.4), 2.2)
	mesh_wall(i, Vector3(4.0, 0, -2.3), Vector3(5.8, 0, -2.3), 2.2)
	i.door(-5.8, 0.0, PI / 2, 1.14, 2.0, {"col": Color(0.17, 0.34, 0.28), "key": "ticket", "name": "gate", "sign": "TO THE\nBIRDS", "side": 1.0, "both": true, "shut": "You need a ticket. The window's right behind you, three dollars.", "say": ["The gate clicks behind you, and the park gets quieter, and then a great deal louder."]})
	i.b.b("wood", Vector3(-5.8, 2.25, 0), Vector3(0.12, 0.3, 1.5), SIGN)
	for s in [-2.3, 2.3]:
		i.b.b("stone", Vector3(6.0, 1.4, s), Vector3(0.6, 2.8, 0.6), Color(0.62, 0.40, 0.30))
		i.hard(Vector3(6.0, 1.4, s), Vector3(0.6, 2.8, 0.6))
	i.b.b("wood", Vector3(6.0, 3.05, 0), Vector3(0.18, 0.75, 5.4), SIGN)
	for s in [-1.0, 1.0]: Town.letters(i, "Trippy Aviary", Vector3(6.0 + s * 0.1, 3.05, 0), s * PI / 2, 0.46, CREAM, 90, "shrikhand-400")
	i.look(-4.9, 1.4, 1.9, "Read the rules", ["DO NOT FEED THE BIRDS. DO NOT FEED THE BIRDS YOUR FINGERS. DO NOT LET THE BIRDS TELL YOU THEY HAVEN'T BEEN FED.", "OPEN SINCE 1938. Somebody in 1938 gave the city his birds, and the city said: well, all right."])
	done(i)


# ---------------------------------------------------------------- the great flight cage of 1938

func _flight() -> void:
	var i := pen("flight")
	var L := i.size.x
	var R := i.size.y * 0.5
	var H := 11.0
	var n := 10
	var rib := func(x: float) -> Array:
		var r := []
		for k in n + 1:
			var a := PI * k / n
			r.append(Vector3(x, 0.4 + sin(a) * H, -cos(a) * R))
		return r
	var m := 8
	for k in m:
		var p: Array = rib.call(-L * 0.5 + L * k / m)
		var q: Array = rib.call(-L * 0.5 + L * (k + 1) / m)
		for j in n: i.b.quad("wood" if k == m - 1 and j > 2 and j < 7 else "net", p[j + 1], q[j + 1], q[j], p[j], Color.WHITE if k < m - 1 or j <= 2 or j >= 7 else Color(0.45, 0.42, 0.38), Vector2(L / m * 5.0, 14.0))
	for k in m + 1:
		var r: Array = rib.call(-L * 0.5 + L * k / m)
		i.b.path("metal", r, 0.06, POST, 6)
	for j in range(0, n + 1, 2):
		var a := PI * j / n
		var y := 0.4 + sin(a) * H
		i.b.tube("metal", Vector3(-L * 0.5, y, -cos(a) * R), Vector3(L * 0.5, y, -cos(a) * R), 0.04, 0.04, POST, 5, false)
	for s in [-1.0, 1.0]:
		var r: Array = rib.call(s * L * 0.5)
		for j in n: i.b.tri("net", r[j], r[j + 1], Vector3(s * L * 0.5, 0.4, 0), Color.WHITE, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector2(r[j].z, r[j].y) * 5.0, Vector2(r[j + 1].z, r[j + 1].y) * 5.0, Vector2(0, 2.0))
		i.b.b("stone", Vector3(0, 0.15, s * R), Vector3(L + 0.4, 0.7, 0.35), Color(0.62, 0.58, 0.50))
		i.b.b("stone", Vector3(s * L * 0.5, 0.15, 0), Vector3(0.35, 0.7, R * 2 + 0.3), Color(0.62, 0.58, 0.50))
		i.hard(Vector3(0, 2, s * R), Vector3(L, 4, 0.3))
		i.hard(Vector3(s * L * 0.5, 2, 0), Vector3(0.3, 4, R * 2))
	var z := zone(i)
	z.ok = func(p: Vector3) -> bool: return Game.surface(p.x, p.z) != "water"
	z.erase("floor")
	for q in [[-11.0, -3.0, 6.5], [-7.0, 3.5, 5.0], [6.0, -3.5, 7.0], [10.5, 2.5, 5.5]]: snag(i, z, q[0], q[1], q[2], 0.16, 7, 1.8)
	for q in [Vector2(-9, 4), Vector2(-12, 0), Vector2(8, 4), Vector2(12, -3), Vector2(5, 1), Vector2(-5, -4.5), Vector2(1.0, 0.2)]: bush(i, q.x, q.y, rng.randf_range(0.5, 0.9))
	for k in 9: rock(i, rng.randf_range(-6, 6), rng.randf_range(-6, 6), rng.randf_range(0.2, 0.5))
	var wet := {"xf": i.transform, "half": Vector2(3.0, 6.0), "y": float(Game.places.water.stream), "perches": [], "ok": func(p: Vector3) -> bool: return Game.surface(p.x, p.z) == "water"}
	for q in [["avocet", 6], ["stilt", 6], ["willet", 4]]:
		for k in q[1]: flock.add(q[0], "wade" if k % 2 else "ground", wet if k % 2 else z)
	for q in [["teal", 4], ["ruddy", 3]]:
		for k in q[1]: flock.add(q[0], "swim", wet)
	for q in [["dove", 7], ["grosbeak_b", 4], ["grosbeak_e", 6], ["blackbird_y", 7], ["blackbird_r", 7], ["blackbird_b", 6], ["flicker", 4]]:
		for k in q[1]: flock.add(q[0], "perch", z)
	var f := front(i)
	board(i, -5.0, f * (R + 1.0), 0.0 if f > 0 else PI, ["avocet", "stilt", "willet", "teal", "ruddy", "dove"], "THE GREAT FLIGHT CAGE\nbuilt 1938\nShorebirds and ducks\nof the Great Salt Lake")
	board(i, 5.0, f * (R + 1.0), 0.0 if f > 0 else PI, ["blackbird_y", "blackbird_r", "blackbird_b", "grosbeak_b", "grosbeak_e", "flicker"], "THE GREAT FLIGHT CAGE\nbuilt 1938\nSongbirds of the West")
	board(i, -L * 0.5 - 1.0, 0.0, -PI / 2, ["dove", "flicker", "avocet"])
	done(i, 75.0, 260.0)


# ---------------------------------------------------------------- thirteen pheasant aviaries

func _pheasants(id: String, n: int, who: Array) -> void:
	var i := pen(id)
	var w := i.size.x / n
	var hz := i.size.y * 0.5
	var f := front(i)
	cage(i, 4.2, 1.6)
	for k in n:
		var x := -i.size.x * 0.5 + w * (k + 0.5)
		if k > 0: mesh_wall(i, Vector3(x - w * 0.5, 0, -hz), Vector3(x - w * 0.5, 0, hz), 4.2, 3.5, false)
		hut(i, x, -f * (hz - 1.0), w * 0.8, 1.6, 2.1, f, Color(0.46, 0.36, 0.27))
		var z := zone(i, Vector2(w * 0.5 - 0.7, hz - 1.6), Vector3(x, 0, f * 0.9))
		z.face = i.rotation.y + (0.0 if f > 0 else PI)
		snag(i, z, x - 0.8, -f * 0.3, 2.6, 0.08, 4, 1.1)
		perch(i, z, Vector3(x - w * 0.5 + 0.3, 2.9, f * 0.4), Vector3(x + w * 0.5 - 0.3, 3.0, -f * 0.2), 0.03)
		for q in 2: bush(i, x + rng.randf_range(-1.6, 1.6), rng.randf_range(-1.2, 1.4), rng.randf_range(0.3, 0.55))
		for q in 3: rock(i, x + rng.randf_range(-1.8, 1.8), rng.randf_range(-1.5, 2.2), rng.randf_range(0.12, 0.3))
		i.f.lathe("stone", Interior.T(x + 1.1, 0, f * 1.8), [[0.28, 0.0], [0.34, 0.1], [0.30, 0.1], [0.26, 0.05], [0.0, 0.04]], Color(0.58, 0.55, 0.50), 12)
		var kinds := []
		for q in range(0, who[k].size(), 2):
			kinds.append(who[k][q])
			var small: bool = float(flock._info[who[k][q]].len) < 0.2
			for c in who[k][q + 1] + (1 if who[k][q + 1] == 2 else 0): flock.add(who[k][q], "perch" if small and who[k][q] != "bamboo" else "ground", z)
		board(i, x - w * 0.5 + 0.1, f * (hz + 0.6), 0.0 if f > 0 else PI, kinds)
	done(i)


# ---------------------------------------------------------------- the round pavilion

func _wilson() -> void:
	var c := Vector2(Game.places.wilson.c[0], Game.places.wilson.c[1])
	var y: float = Game.places.wilson.y + 0.09
	var i := spot("Wilson", c, 0.0, Vector2(21, 21), y)
	Game.rooms.append({"inv": i.transform.affine_inverse(), "half": Vector2(7.6, 7.6)})
	var H := 2.9
	var P := func(a: float, r: float) -> Vector2: return Vector2(cos(a), sin(a)) * r
	var inn := ["paint", Color(0.55, 0.60, 0.50)]
	var out := ["stone", WALLS]
	i.b.lathe("stone", Interior.T(0, -0.6, 0), [[10.7, 0.0], [10.7, 0.6], [0.0, 0.6]], Color(0.56, 0.53, 0.47), 40)
	var gb := StaticBody3D.new()
	var gs := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = 10.7
	cy.height = 0.6
	gs.shape = cy
	gs.position.y = -0.3
	gb.add_child(gs)
	i.add_child(gb)
	i.b.lathe("paint", Interior.T(0, H, 0), [[0.0, 0.0], [10.6, 0.01]], Color(0.50, 0.47, 0.40), 32)
	i.b.lathe("wood", Interior.T(0, H, 0), [[11.3, -0.05], [11.3, 0.22], [3.6, 2.0], [3.6, 2.5], [0.0, 3.3]], Color(0.36, 0.28, 0.22), 32)
	i.b.lathe("wood", Interior.T(0, H, 0), [[10.5, 0.0], [11.3, -0.05]], Color(0.45, 0.36, 0.28), 32)
	var n := 32
	var half := deg_to_rad(14.0)
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		var mid := rad_to_deg((a0 + a1) * 0.5)
		var from_way := minf(absf(wrapf(mid - 45.0, -180, 180)), absf(wrapf(mid - 225.0, -180, 180)))
		# outer wall, with a way in at two places
		if from_way > 7.0: i.wall(P.call(a0, 10.4), P.call(a1, 10.4), 0, H, inn, out, [], 0.22)
		# inner ring: a window into each cage, plain wall between them
		var in_cage := absf(wrapf(mid - 22.5, -22.5, 22.5)) < 13.0
		var m0: Vector2 = P.call(a0, 5.6)
		var m1: Vector2 = P.call(a1, 5.6)
		if in_cage:
			i.b.quad("net", Vector3(m0.x, 2.5, m0.y), Vector3(m1.x, 2.5, m1.y), Vector3(m1.x, 0.6, m1.y), Vector3(m0.x, 0.6, m0.y), Color.WHITE, Vector2(8, 14))
			i.wall(m0, m1, 0, 0.6, inn, inn, [], 0.16)
			i.wall(m0, m1, 2.5, H, inn, inn, [], 0.16)
			var mm := (m0 + m1) * 0.5
			i.hard(Vector3(mm.x, 1.5, mm.y), Vector3(m0.distance_to(m1), 3.0, 0.1), atan2(-(m1.y - m0.y), m1.x - m0.x))
		elif from_way > 7.0: i.wall(m0, m1, 0, H, inn, inn, [], 0.16)
		# the keepers' core
		if k % 4 != 1 or k >= 8:
			i.wall(P.call(a0, 2.6), P.call(a1, 2.6), 0, H, inn, inn, [], 0.14)
	var dm: Vector2 = (P.call(TAU / n, 2.6) + P.call(TAU * 2 / n, 2.6)) * 0.5
	i.door(dm.x, dm.y, -(TAU * 1.5 / n) + PI / 2, 0.52, 2.0, {"col": Color(0.17, 0.34, 0.28), "key": "aviary", "name": "keepers' door", "sign": "STAFF", "both": true, "high": 0.06, "shut": "Locked. It's a very narrow door, for very narrow keepers."})
	i.wall(P.call(TAU / n, 2.6), P.call(TAU * 2 / n, 2.6), 2.05, H, inn, inn, [], 0.14)
	i.shelf(-1.6, -0.6, PI / 2, 1.6, 1.8, 0.35, "feed", 4)
	i.sink(0.2, -1.9, 0.0, 0.6, true, false)
	i.look(-0.9, 1.2, -0.8, "Look around the middle", ["The middle of the wheel. Eight little hatches, eight sets of eyes, all with the same question: is it four o'clock?", "A chart of who likes whom. It's mostly arrows, and one of them has been crossed out very hard."])
	for k in 5: i.lamp(cos(k * TAU / 5) * 4.1, H, sin(k * TAU / 5) * 4.1, 5.0, 0.35, Color(1.0, 0.85, 0.6), false)
	i.lamp(0, H, 0, 3.4, 0.4)
	var who := [["cardinal_rc", 2, "bleedheart", 2, "turquoisine", 2, "saffron", 4], ["vasa", 2, "korhaan", 2], ["witchdove", 2, "oriole", 2], ["pinkpigeon", 1], ["guira", 3], ["kookaburra", 2], ["turaco", 2], ["crownpigeon", 2]]
	for k in 8:
		var a := deg_to_rad(22.5 + 45.0 * k)
		for s in [-1.0, 1.0]:
			var e: float = a + s * half
			i.wall(P.call(e, 5.6), P.call(e, 10.4), 0, H, inn, inn, [], 0.14)
			var q0: Vector2 = P.call(e, 10.5)
			var q1: Vector2 = P.call(e, 19.5)
			mesh_wall(i, Vector3(q0.x, 0, q0.y), Vector3(q1.x, 0, q1.y), 2.9)
		var o0: Vector2 = P.call(a - half, 19.5)
		var o1: Vector2 = P.call(a + half, 19.5)
		mesh_wall(i, Vector3(o0.x, 0, o0.y), Vector3(o1.x, 0, o1.y), 2.9)
		var r0: Vector2 = P.call(a - half, 10.5)
		var r1: Vector2 = P.call(a + half, 10.5)
		i.b.quad("net", Vector3(r0.x, 2.9, r0.y), Vector3(o0.x, 2.9, o0.y), Vector3(o1.x, 2.9, o1.y), Vector3(r1.x, 2.9, r1.y), Color.WHITE, Vector2(60, 50))
		# birds in the sun outside and one of them indoors
		var z := zone(i, Vector2(1.1, 2.6))
		var at: Vector2 = P.call(a, 15.4)
		z.xf = i.transform * Transform3D(Basis(Vector3.UP, -a + PI / 2), Vector3(at.x, 0, at.y))
		z.floor = y - 0.05
		z.near = 1.0
		z.face = -a + PI / 2
		var inside := zone(i, Vector2(0.7, 1.6))
		var ai: Vector2 = P.call(a, 7.8)
		inside.xf = i.transform * Transform3D(Basis(Vector3.UP, -a + PI / 2), Vector3(ai.x, 0, ai.y))
		inside.face = -a - PI / 2
		for q in [[13.0, 1.9], [15.5, 2.2], [17.6, 1.5]]:
			var b0: Vector2 = P.call(a - half * 0.7, q[0])
			var b1: Vector2 = P.call(a + half * 0.7, q[0])
			var l0: Vector3 = (z.xf as Transform3D).affine_inverse() * (i.transform * Vector3(b0.x, q[1], b0.y))
			var l1: Vector3 = (z.xf as Transform3D).affine_inverse() * (i.transform * Vector3(b1.x, q[1] + 0.1, b1.y))
			i.f.tube("wood", Vector3(b0.x, q[1], b0.y), Vector3(b1.x, q[1] + 0.1, b1.y), 0.04, 0.03, BARK, 7)
			for u in 5: z.perches.append(l0.lerp(l1, 0.12 + 0.19 * u) + Vector3(0, 0.035, 0))
		var c0: Vector2 = P.call(a - half * 0.8, 7.6)
		var c1: Vector2 = P.call(a + half * 0.8, 7.6)
		i.f.tube("wood", Vector3(c0.x, 1.4, c0.y), Vector3(c1.x, 1.4, c1.y), 0.04, 0.04, BARK, 7)
		for u in 3: inside.perches.append((inside.xf as Transform3D).affine_inverse() * (i.transform * Vector3(lerpf(c0.x, c1.x, 0.2 + 0.3 * u), 1.44, lerpf(c0.y, c1.y, 0.2 + 0.3 * u))))
		i.f.b("cloth", Vector3(ai.x, 0.02, ai.y), Vector3(2.4, 0.04, 2.4), Color(0.78, 0.68, 0.48), -a)
		bush(i, at.x, at.y, 0.45)
		var kinds := []
		for q in range(0, who[k].size(), 2):
			kinds.append(who[k][q])
			var walks: bool = who[k][q] in ["bleedheart", "korhaan", "witchdove", "crownpigeon"]
			for u in who[k][q + 1]:
				flock.add(who[k][q], "ground" if walks else "perch", inside if u == 1 and who[k][q + 1] > 1 else z)
		var bs: Vector2 = P.call(a, 20.6)
		board(i, bs.x, bs.y, -a + PI / 2, kinds)
		var bi: Vector2 = P.call(a, 5.45)
		i.sign_("\n".join(kinds.map(func(q): return signs[q][1])), bi.x, 0.42, bi.y, -a - PI / 2, 0.055, CREAM, SIGN, 1.3, 9)
	for a in [45.0, 225.0]:
		var q: Vector2 = P.call(deg_to_rad(a), 11.4)
		Town.letters(i, "ROUND HOUSE\nwalk in, please don't run", Vector3(q.x, 2.65, q.y), -deg_to_rad(a) + PI / 2, 0.17, CREAM, 40, "barlow-600")
	Game.loop_at("birds", i, Vector3(0, 1.8, 0), -14, 4.0, 26)
	done(i, 55.0, 230.0)


# ---------------------------------------------------------------- walk-ins and pens

func _ibis() -> void:
	var i := pen("ibis")
	cage(i, 3.0, 0.4)
	var f := front(i)
	hut(i, 3.0, -f * 1.4, 2.4, 1.4, 2.0, f)
	var z := zone(i)
	z.ok = func(p: Vector3) -> bool: return Game.surface(p.x, p.z) != "water"
	snag(i, z, -2.8, 0.4, 2.3, 0.09, 5, 1.3)
	perch(i, z, Vector3(-1.5, 2.2, -1.2), Vector3(3.6, 2.3, 0.9), 0.04)
	for q in [Vector2(-3.8, -1.4), Vector2(0.6, -1.7), Vector2(3.8, 1.2)]: bush(i, q.x, q.y, 0.5)
	for k in 4: flock.add("scarletibis", "ground", z)
	for k in 4: flock.add("scarletibis", "perch", z)
	for k in 3: flock.add("faceibis", "ground", z)
	var wet := {"xf": i.transform * Transform3D(Basis(), Vector3(1.5, 0, 0.6)), "half": Vector2(1.4, 0.7), "round": true, "y": float(Game.places.water.ibis_pool), "perches": []}
	for k in 2: flock.add("silverteal", "swim", wet)
	# the walk passes the short west side
	board(i, -i.size.x * 0.5 - 0.8, 0.0, -PI / 2, ["scarletibis", "faceibis", "silverteal"])
	done(i)


func _lory() -> void:
	var i := pen("lory")
	var hx := i.size.x * 0.5
	var hz := i.size.y * 0.5
	var c := [Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)]
	for k in 4:
		if k != 2: mesh_wall(i, c[k], c[(k + 1) % 4], 3.4)
	# the door side faces the walk to the south
	mesh_wall(i, Vector3(hx, 0, hz), Vector3(0.55, 0, hz), 3.4)
	mesh_wall(i, Vector3(-0.55, 0, hz), Vector3(-hx, 0, hz), 3.4)
	i.b.quad("net", Vector3(-0.55, 3.4, hz), Vector3(0.55, 3.4, hz), Vector3(0.55, 2.05, hz), Vector3(-0.55, 2.05, hz), Color.WHITE, Vector2(8, 9))
	i.b.quad("net", Vector3(-hx, 3.4, -hz), Vector3(hx, 3.4, -hz), Vector3(hx, 3.9, 0), Vector3(-hx, 3.9, 0), Color.WHITE, Vector2(84, 32))
	i.b.quad("net", Vector3(-hx, 3.4, hz), Vector3(hx, 3.4, hz), Vector3(hx, 3.9, 0), Vector3(-hx, 3.9, 0), Color.WHITE, Vector2(84, 32))
	i.door(0, hz, 0, 1.06, 2.02, {"col": Color(0.30, 0.45, 0.36), "name": "cage door", "sign": "LORY WALK\nshut it behind you", "side": 1.0, "high": 0.06, "say": ["In you go. Quickly. They've been planning."]})
	var z := zone(i)
	for q in [[-3.8, -2.4], [3.6, -2.6], [-3.6, 2.4], [3.8, 2.2]]: snag(i, z, q[0], q[1], 2.6, 0.09, 5, 1.2)
	perch(i, z, Vector3(-4.8, 2.5, 0.2), Vector3(-1.4, 2.6, -0.6), 0.035)
	perch(i, z, Vector3(1.4, 2.6, 0.6), Vector3(4.8, 2.5, -0.2), 0.035)
	for q in [Vector2(-5, 0), Vector2(5, 0.4), Vector2(0, -3.8), Vector2(-5, -3.6), Vector2(5, 3.6)]: bush(i, q.x, q.y, 0.6)
	for k in 12:
		var b := flock.add("lory" if k % 3 else "lory_red", "perch", z)
		if k < 6: b.lure = k
	i.table(2.2, 3.4, 0, 1.0, 0.5, 0.9)
	for k in 8: i.f.lathe("paint", Interior.T(1.85 + 0.1 * (k % 4), 0.92, 3.3 + 0.12 * (k / 4)), [[0.025, 0.0], [0.035, 0.06], [0.0, 0.05]], Color(0.95, 0.95, 0.92), 9)
	var tries := [0]
	Game.add_interact(i, i.basis * Vector3(2.0, 1.0, 3.2), 2.0, func() -> String: return "" if flock.lured > 0.0 else "Buy a cup of nectar ($1)", func():
		if not Game.spend(1.0): return
		Game.play_at("coin", i.global_position)
		Game.play_at("squawk", i.global_position + Vector3(0, 2, 0), -4, 1.1, 30)
		flock.lured = 24.0
		Game.say(["Every bird in the cage turns around at once. (Turn on third person with V to see who's on you.)", "They come in like weather. One's on your head. One's in your pocket. One is reading your shirt.", "Six little brush tongues. It tickles. You laugh out loud, on purpose, in public."][tries[0] % 3], "", 7.0)
		tries[0] += 1)
	board(i, -1.6, hz + 0.6, 0.0, ["lory", "lory_red"])
	var k2 := crowd.add("college", "stand2", i.position.x + 3.2, i.position.z + 2.7, -0.6, "Aviary keeper") as NPC
	k2.alias_look = "the keeper with a parrot on their head"
	done(i)


func _hornbills() -> void:
	for q in [["gr_hornbill", ["hornbill_g", 2]], ["hornbills", ["hornbill_r", 2, "hornbill_t", 2, "hornbill_w", 2]]]:
		var i := pen(q[0])
		cage(i, 3.6, 0.6)
		var f := front(i)
		hut(i, 0, -f * (i.size.y * 0.5 - 0.9), 3.0, 1.4, 2.4, f)
		var z := zone(i)
		z.face = i.rotation.y + (0.0 if f > 0 else PI)
		snag(i, z, -2.2, 0.2, 3.0, 0.14, 4, 1.3)
		perch(i, z, Vector3(-3.4, 1.7, f * 0.6), Vector3(3.4, 1.9, f * 0.9), 0.06)
		perch(i, z, Vector3(-1.0, 2.7, 0), Vector3(3.5, 2.6, -f * 0.3), 0.06)
		for u in [Vector2(-3.2, -1.6), Vector2(3.2, 1.5)]: bush(i, u.x, u.y, 0.5)
		i.f.tube("wood", Vector3(2.4, 0, -f * 0.6), Vector3(2.4, 1.6, -f * 0.6), 0.34, 0.28, BARK, 12)
		var kinds := []
		for u in range(0, q[1].size(), 2):
			kinds.append(q[1][u])
			for k in q[1][u + 1]: flock.add(q[1][u], "perch", z)
		board(i, 0, f * (i.size.y * 0.5 + 0.7), 0.0 if f > 0 else PI, kinds)
		done(i)
	# and inside the bird house, behind its glass
	var h: Hall = get_parent().get_node("AvBirdhouse")
	for r in [["ex1", "hornbill_g"], ["ex2", "hornbill_r"], ["ex3", "hornbill_w"]]:
		var q := h.room(r[0])
		var z := {"xf": h.transform * Transform3D(Basis(), Vector3(q.get_center().x, 0, q.get_center().y)), "half": q.size * 0.4, "perches": [Vector3(-1.2, 1.36, 0.1), Vector3(-0.4, 1.38, 0.18)], "floor": h.position.y, "face": h.rotation.y}
		flock.add(r[1], "perch", z)


func _big_pens() -> void:
	# ground hornbills and their phone books
	var i := pen("ground_hornbill")
	cage(i, 2.8, 0.3)
	hut(i, -5.5, 0.0, 3.0, 2.4, 2.2, 1.0)
	var z := zone(i)
	for q in [Vector2(-1, 2), Vector2(4, -2.5), Vector2(6, 2.5)]: i.f.tube("wood", Vector3(q.x, -0.1, q.y), Vector3(q.x, 0.45, q.y), 0.32, 0.28, BARK, 11)
	for k in 7:
		var p := Vector3(rng.randf_range(-4, 6), 0.04, rng.randf_range(-4, 4))
		i.f.b("paint", p, Vector3(0.24, 0.07, 0.3), Color(0.93, 0.80, 0.15), rng.randf() * 3)
		for u in 6: i.f.b("paint", p + Vector3(rng.randf_range(-0.7, 0.7), -0.02, rng.randf_range(-0.7, 0.7)), Vector3(0.16, 0.004, 0.2), Color(0.95, 0.93, 0.80), rng.randf() * 3)
	for k in 3: flock.add("groundhornbill", "ground", z)
	board(i, 5.0, i.size.y * 0.5 + 0.7, 0.0, ["groundhornbill"])
	i.look(1.0, 0.8, i.size.y * 0.5 + 0.4, "Read the page by the fence", ["Half a page of the Yellow Pages: PIANO TUNERS to PIZZA. They've eaten PIZZA.", "Somebody's number is circled. It has been circled with a beak."])
	done(i)
	# the condor: one plain cage, a ledge, a dead tree, and him
	i = pen("condor")
	cage(i, 5.6, 0.4)
	z = zone(i)
	i.b.b("stone", Vector3(-2.4, 1.0, -2.4), Vector3(4.2, 2.0, 2.4), Color(0.52, 0.46, 0.39))
	i.b.b("stone", Vector3(-3.2, 2.3, -2.8), Vector3(2.4, 0.9, 1.5), Color(0.56, 0.50, 0.42))
	for q in 6: rock(i, rng.randf_range(-4, 1), rng.randf_range(-3, 0), rng.randf_range(0.3, 0.7))
	z.perches = [Vector3(-1.6, 2.02, -1.8)]
	snag(i, z, 2.2, 0.0, 3.6, 0.16, 3, 1.5)
	z.perches.resize(1)
	z.face = PI / 2
	var con := flock.add("condor", "perch", z)
	con.still = true
	for s in [[i.size.x * 0.5 + 0.8, 0.0, PI / 2], [0.0, i.size.y * 0.5 + 0.8, 0.0], [0.0, -i.size.y * 0.5 - 0.8, PI]]:
		if Game.surface((i.transform * Vector3(s[0], 0, s[1])).x, (i.transform * Vector3(s[0], 0, s[1])).z) != "water": board(i, s[0], s[1], s[2], ["condor"])
	var hello := [0]
	Game.add_interact(i, Vector3.ZERO, 7.6, "Say hello to the condor", func():
		Game.say(["He looks at you. He's been looked at by about forty years of people, and he's still deciding.", "He opens one wing. It keeps opening. It's still opening. Then he folds it up, like a man putting away a map.", "You tell him about your day. He listens better than most."][hello[0] % 3], "", 6.0)
		hello[0] += 1)
	done(i)
	i = pen("eagles")
	cage(i, 5.2, 0.6)
	mesh_wall(i, Vector3(0, 0, -4), Vector3(0, 0, 4), 5.2, 4.0, false)
	for s in [-1.0, 1.0]:
		z = zone(i, Vector2(2.6, 3.0), Vector3(s * 3.5, 0, 0))
		z.face = PI / 2
		snag(i, z, s * 3.5, 0.5, 3.4, 0.14, 3, 1.4)
		i.b.b("stone", Vector3(s * 3.5, 0.7, -2.6), Vector3(3.0, 1.4, 1.6), Color(0.52, 0.46, 0.39))
		for k in 2: flock.add("goldeneagle" if s < 0 else "baldeagle", "perch", z).still = true
	for s in [-1.0, 1.0]: board(i, s * 3.5, i.size.y * 0.5 + 0.7, 0.0, ["goldeneagle" if s < 0 else "baldeagle"])
	board(i, i.size.x * 0.5 + 0.8, 0.0, PI / 2, ["baldeagle", "goldeneagle"])
	done(i)


func _owls() -> void:
	var i := pen("owls")
	var hx := i.size.x * 0.5
	var hz := i.size.y * 0.5
	# solid back and roof, wire on the side of the walk
	i.b.b("wood", Vector3(0, 1.4, 0), Vector3(i.size.x, 2.8, 0.1), Color(0.40, 0.33, 0.26))
	i.b.b("wood", Vector3(0, 2.85, 0), Vector3(i.size.x + 0.5, 0.1, i.size.y + 0.6), Color(0.28, 0.24, 0.21))
	for s in [-1.0, 1.0]:
		mesh_wall(i, Vector3(-hx, 0, s * hz), Vector3(hx, 0, s * hz), 2.8, 3.6)
		mesh_wall(i, Vector3(s * hx, 0, -hz), Vector3(s * hx, 0, hz), 2.8)
	for k in range(1, 5): i.b.b("wood", Vector3(-hx + 3.6 * k, 1.4, 0), Vector3(0.1, 2.8, i.size.y), Color(0.40, 0.33, 0.26))
	for q in [[0, "spottedowl", 2], [1, "hornedowl", 2], [2, "barnowl", 2], [3, "burrowing", 3], [4, "redtail", 1]]:
		var x: float = -hx + 3.6 * (q[0] + 0.5)
		for s in [-1.0, 1.0]:
			i.f.b("wood", Vector3(x + 1.0, 1.9, s * 0.3), Vector3(0.7, 0.7, 0.5), BARK * 1.3)
			i.f.lathe("cloth", Interior.T(x + 1.0, 1.95, s * 0.56) * Transform3D(Basis(Vector3.RIGHT, s * PI / 2), Vector3.ZERO), [[0.13, 0.0], [0.0, 0.01]], Color(0.04, 0.03, 0.03), 12)
			var z := zone(i, Vector2(1.3, 0.5), Vector3(x, 0, s * 1.0))
			z.face = i.rotation.y + (0.0 if s > 0 else PI)
			i.f.tube("wood", Vector3(x - 1.7, 1.35, s * 1.0), Vector3(x + 1.7, 1.42, s * 1.0), 0.05, 0.045, BARK, 8)
			z.perches = [Vector3(-0.9, 1.43, 0), Vector3(0.0, 1.45, 0), Vector3(0.8, 1.46, 0)]
			if q[1] == "burrowing":
				i.f.lathe("cloth", Interior.T(x, -0.05, s * 0.9), [[0.8, 0.0], [0.5, 0.25], [0.16, 0.3], [0.12, 0.2]], Color(0.52, 0.42, 0.30), 14)
			var many: int = 1 if q[2] == 1 and s > 0 else (0 if q[2] == 1 else (q[2] + (1 if s > 0 else 0)) / 2)
			for k in many: flock.add(q[1], "ground" if q[1] == "burrowing" else "perch", z).still = q[1] != "burrowing"
			board(i, x, s * (hz + 0.6), 0.0 if s > 0 else PI, [q[1]])
	i.look(-hx + 5.4, 1.5, hz + 0.3, "Hoot at the owl", ["You hoot. The owl turns its head all the way around to look at who's behind it instead.", "You hoot again. It closes one eye. That's a no in owl."])
	done(i)


func _yards() -> void:
	var i := pen("sandhill")
	paddock(i, 1.7)
	hut(i, 4.8, -4.0, 2.6, 2.0, 2.0, 1.0)
	var z := zone(i)
	for k in 6: bush(i, rng.randf_range(-6, 3), -5.0 + rng.randf(), 0.4)
	var c := flock.add("sandhill", "ground", z)
	c.dancer = true
	var keeper := crowd.add("tiered", "stand2", i.position.x - 1.5, i.position.z + i.size.y * 0.5 - 1.4, 2.6, "Aviary keeper") as NPC
	keeper.alias_look = "the keeper in the crane yard"
	Game.add_interact(i, i.basis * Vector3(1.5, 1.0, i.size.y * 0.5 + 0.6), 2.4, func() -> String: return "" if flock.dancing > 0.0 else "Dance with the crane", func():
		flock.dancing = 7.0
		Game.player.gesture("flowB", 7.0)
		keeper.react("flowA", 7.0)
		Game.play_at("crane", i.global_position + Vector3(0, 1.5, 0), 0, 1.0, 60)
		Game.say("You bow. She bows. You hop. She goes four feet straight up with her wings out, and you understand you've been outclassed.", "", 7.0))
	board(i, -1.4, i.size.y * 0.5 + 0.7, 0.0, ["sandhill"])
	board(i, -i.size.x * 0.5 - 0.8, 0.0, -PI / 2, ["sandhill"])
	done(i)
	i = pen("redcrown")
	paddock(i, 1.7)
	z = zone(i)
	z.erase("floor")
	hut(i, -4.2, 2.6, 2.4, 1.8, 2.0, -1.0)
	for k in 40:
		var q := Vector2(rng.randf_range(0.0, 5.4), 3.2 + rng.randf_range(-0.6, 0.9))
		i.f.tube("cloth", Vector3(q.x, 0, q.y), Vector3(q.x + rng.randf_range(-0.2, 0.2), rng.randf_range(1.2, 2.3), q.y), 0.018, 0.008, Color(0.52, 0.62, 0.28) * rng.randf_range(0.8, 1.2), 4, false)
	z.half.y = 2.4
	for k in 2: flock.add("redcrown", "wade" if k else "ground", z.merged({"y": float(Game.places.water.crane_pool)}))
	board(i, 0, i.size.y * 0.5 + 0.7, 0.0, ["redcrown"])
	board(i, -i.size.x * 0.5 - 0.8, 0.0, -PI / 2, ["redcrown"])
	done(i)
	i = pen("emu")
	paddock(i, 1.7)
	hut(i, -7.5, -4.5, 3.4, 2.6, 2.2, 1.0)
	z = zone(i)
	for k in 5: bush(i, rng.randf_range(-3, 9), -6.0, 0.6)
	for k in 2: flock.add("emu", "ground", z)
	board(i, 3.0, i.size.y * 0.5 + 0.7, 0.0, ["emu"])
	var bit := [0]
	Game.add_interact(i, i.basis * Vector3(-2.0, 1.2, i.size.y * 0.5 + 0.3), 2.0, "Hold out your hand", func():
		Game.say(["The emu walks over, looks at your hand, looks at your watch, and takes the watch in its beak. You negotiate. You get the watch back.", "It makes a sound like somebody knocking on a barrel. You knock back, in spirit.", "It leans down until its eye is right next to your eye. It's orange. You feel completely understood, and a little afraid."][bit[0] % 3], "", 7.0)
		if bit[0] % 3 == 1: Game.play_at("boom", i.global_position + Vector3(0, 1, 0), 0, 1.5, 30)
		bit[0] += 1)
	done(i)


# ---------------------------------------------------------------- water

func _ponds() -> void:
	for q in [["pelican", [["pelican", 8, "swim"], ["redhead", 4, "swim"], ["canvasback", 3, "swim"], ["scaup", 3, "swim"], ["snowgoose", 6, "swim"]]], ["swan", [["trumpeter", 2, "swim"], ["blackswan", 2, "swim"], ["blackneckswan", 2, "swim"]]], ["ducks", [["mandarin", 4, "swim"], ["woodduck", 4, "swim"], ["baikal", 2, "swim"]]], ["flamingo", [["flamingo", 14, "wade"]]]]:
		var e: Dictionary = ex[q[0]]
		var i := pen(q[0])
		var y: float = Game.places.water[q[0]]
		var z := {"xf": i.transform, "half": i.size * (0.42 if q[0] != "flamingo" else 0.33), "round": true, "y": y, "perches": [], "ok": func(p: Vector3) -> bool: return Game.surface(p.x, p.z) == "water"}
		var kinds := []
		for u in q[1]:
			kinds.append(u[0])
			for k in u[1]: flock.add(u[0], u[2], z)
		# reeds and stones round the edge
		for f in Game.data.features:
			if f.get("name") != q[0]: continue
			var p := Game.pts(f.xz)
			for k in p.size():
				for u in 3:
					var a := p[k].lerp(p[(k + 1) % p.size()], rng.randf())
					var o: Vector3 = i.to_local(Vector3(a.x, Game.h(a.x, a.y), a.y))
					if rng.randf() < 0.35: rock(i, o.x, o.z, rng.randf_range(0.15, 0.42), o.y)
					elif rng.randf() < 0.5:
						for r in 7: i.f.tube("cloth", o + Vector3(rng.randf_range(-0.3, 0.3), -0.2, rng.randf_range(-0.3, 0.3)), o + Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(0.6, 1.3), rng.randf_range(-0.45, 0.45)), 0.015, 0.006, Color(0.40, 0.55, 0.24) * rng.randf_range(0.8, 1.2), 3, false)
		# signs where the walk comes closest
		var best := _near_walk(Vector2(i.position.x, i.position.z), z.half.length())
		var l: Vector3 = i.to_local(Vector3(best[0].x, 0, best[0].y))
		l.y = Game.h(best[0].x, best[0].y) - i.position.y
		var bh := 0.86 + l.y
		board(i, l.x, l.z, best[1] - i.rotation.y, kinds, "", bh)
		done(i, 90.0)
	Game.loop_at("water", self, Vector3(-140, Game.h(-140, 205) + 0.3, 205), -20, 6.0, 40)


## The edge of the nearest walk, on the pond's side, and which way a reader stands.
func _near_walk(c: Vector2, _r: float) -> Array:
	var best := INF
	var at := c
	for w in Game.places.walks:
		for k in w.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(c, Vector2(w[k][0], w[k][1]), Vector2(w[k + 1][0], w[k + 1][1]))
			if q.distance_to(c) < best:
				best = q.distance_to(c)
				at = q
	var d := (c - at).normalized()
	at += d * 1.9 + d.orthogonal() * 1.5
	return [at, atan2(-d.x, -d.y)]


# ---------------------------------------------------------------- the show arena

func _show() -> void:
	var i := pen("show")
	# stage at the east end, benches facing it
	i.b.b("wood", Vector3(7.4, 0.2, 0), Vector3(4.0, 0.4, 8.0), Color(0.55, 0.42, 0.28))
	i.hard(Vector3(7.4, 0.2, 0), Vector3(4.0, 0.4, 8.0))
	i.b.b("wood", Vector3(9.6, 1.6, 0), Vector3(0.12, 2.8, 8.0), Color(0.24, 0.42, 0.34))
	i.hard(Vector3(9.6, 1.6, 0), Vector3(0.12, 2.8, 8.0))
	Town.letters(i, "BIRDS OF THE WORLD", Vector3(9.52, 2.35, 0), -PI / 2, 0.42, CREAM, 60, "shrikhand-400")
	for k in 5:
		for s in [-1.0, 1.0]:
			var x := 2.8 - k * 1.9
			i.bench(x, s * 2.7, PI / 2, 4.2, Color(0.30, 0.44, 0.30))
	for s in [-1.0, 1.0]:
		i.f.tube("wood", Vector3(7.0, 0.4, s * 2.4), Vector3(7.0, 1.7, s * 2.4), 0.05, 0.05, BARK, 8)
		i.f.tube("wood", Vector3(7.0, 1.7, s * 2.4 - 0.7), Vector3(7.0, 1.7, s * 2.4 + 0.7), 0.045, 0.045, BARK, 8)
	var z := zone(i)
	z.face = -PI / 2
	z.perches = [Vector3(7.0, 1.75, -2.8), Vector3(7.0, 1.75, -2.1), Vector3(7.0, 1.75, 2.1), Vector3(7.0, 1.75, 2.8)]
	for q in ["macaw_b", "macaw_g", "cockatoo", "cockatoo"]: flock.add(q, "perch", z)
	for q in [["redtail", -3.0], ["falcon", 0.0], ["hornedowl", 3.0]]:
		var z2 := zone(i)
		z2.face = -PI / 2
		i.f.tube("wood", Vector3(8.7, 0.4, q[1]), Vector3(8.7, 1.2, q[1]), 0.06, 0.05, BARK, 8)
		i.f.lathe("cloth", Interior.T(8.7, 1.2, q[1]), [[0.10, 0.0], [0.12, 0.05], [0.0, 0.07]], Color(0.25, 0.42, 0.22), 12)
		z2.perches = [Vector3(8.7, 1.27, q[1])]
		flock.add(q[0], "perch", z2).still = true
	for k in 3: i.f.b("paint", Vector3(8.9, 0.65, -1.5 + k * 1.2), Vector3(0.6, 0.5, 0.7), Color(0.75, 0.74, 0.68))
	board(i, -7.0, 5.5, 0.0, ["macaw_b", "macaw_g", "cockatoo", "redtail", "falcon", "hornedowl"], "BIRD SHOW\nnoon and 2 o'clock\nYou missed it.\nThey didn't.")
	var word := [0]
	Game.add_interact(i, i.basis * Vector3(6.4, 1.6, 2.4), 2.4, "Say hello to the macaw", func():
		Game.play_at("squawk", i.global_position + i.basis * Vector3(7, 1.7, 2.4), 0, 0.9, 45)
		Game.say(["HELLO.", "WHAT'S YOUR NAME. WHAT'S YOUR NAME. ...KEVIN.", "SHOW'S OVER, FOLKS.", "(It does a perfect telephone. A person two paths away checks their bag.)", "PRETTY BIRD. (It waits.) PRETTY BIRD. (You say it back. It nods.)"][word[0] % 5], "Macaw", 4.5)
		word[0] += 1)
	var p := crowd.add("latino", "talk", i.position.x + 5.0, i.position.z - 0.4, -PI / 2, "Bird show presenter") as NPC
	p.alias_look = "the bird show presenter"
	for q in [["mom", 1.0, 2.0], ["boy", 1.0, 3.2], ["college", -0.9, -2.6]]: crowd.add(q[0], "bench", i.position.x + q[1] - 0.1, i.position.z + q[2], PI / 2, "Bird watcher" if q[0] != "boy" else "", 0.0)
	done(i)


# ---------------------------------------------------------------- loose on the paths

func _loose() -> void:
	var lawns := [[Vector2(-92, 312), Vector2(8, 7)], [Vector2(-60, 295), Vector2(8, 9)], [Vector2(-120, 272), Vector2(9, 6)], [Vector2(-62, 322), Vector2(9, 5)], [Vector2(-34, 306), Vector2(4, 9)], [Vector2(-148, 262), Vector2(12, 9)]]
	var zoo: PackedVector2Array = get_parent().get_node("Structures")._zoo()
	var blocked := func(p: Vector3) -> bool:
		if not Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), zoo) or Game.surface(p.x, p.z) in ["water", "dirt"]: return false
		for e in Game.places.exhibits:
			if absf(p.x - e.c[0]) < 20 and absf(p.z - e.c[1]) < 20:
				var q: Vector3 = Transform3D(Basis(Vector3.UP, -deg_to_rad(e.yaw)), Vector3(e.c[0], 0, e.c[1])).affine_inverse() * Vector3(p.x, 0, p.z)
				if absf(q.x) < e.s[0] * 0.5 + 1.0 and absf(q.z) < e.s[1] * 0.5 + 1.0: return false
		for b in Game.places.buildings:
			var q: Vector3 = Transform3D(Basis(Vector3.UP, -deg_to_rad(b.yaw)), Vector3(b.c[0], 0, b.c[1])).affine_inverse() * Vector3(p.x, 0, p.z)
			if absf(q.x) < b.s[0] * 0.5 + 1.0 and absf(q.z) < b.s[1] * 0.5 + 1.0: return false
		return true
	for k in 15:
		var l: Array = lawns[k % lawns.size()]
		var z := {"xf": Transform3D(Basis(), Vector3(l[0].x, 0, l[0].y)), "half": l[1], "perches": [], "ok": blocked}
		var b := flock.add("guineafowl" if k >= 10 else ("peacock" if k % 2 == 0 else "peahen"), "roam", z)
		if k == 0:
			var st := {"i": 0}
			Game.add_interact(b.n, Vector3(0, 0.5, 0), 2.0, "Greet the peacock", func():
				Game.play_at("peacock", b.n.global_position, -3, 1.0, 60)
				Game.say(["He screams. It's not personal. It's just how he says everything.", "He looks at your pockets, one at a time.", "He turns around slowly, so you can see all of it."][st.i % 3], "", 4.5)
				st.i += 1)
	# tail feathers dropped in July
	for q in [Vector2(-66, 299), Vector2(-117, 276), Vector2(-86, 315)]:
		var n := Node3D.new()
		n.position = Game.at(q.x, q.y, 0.03)
		n.rotation.y = rng.randf() * TAU
		add_child(n)
		var m := MB.new()
		m.tube("cloth", Vector3(0, 0, -0.45), Vector3(0, 0.01, 0.38), 0.004, 0.003, Color(0.75, 0.72, 0.60), 4)
		m.box("cloth", Transform3D(Basis(), Vector3(0, 0.005, 0.1)), Vector3(0.05, 0.003, 0.6), Color(0.25, 0.50, 0.30))
		for u in [[0.075, Color(0.52, 0.46, 0.16)], [0.052, Color(0.12, 0.60, 0.62)], [0.028, Color(0.08, 0.10, 0.40)]]: m.lathe("gloss", Transform3D(Basis(), Vector3(0, 0.008 + (0.08 - u[0]) * 0.05, 0.42)), [[u[0], 0.0], [0.0, 0.002]], u[1], 14)
		m.node(n, Vector3.ZERO, false, 45.0)
		var tag := "feather %d,%d" % [q.x, q.y]
		Game.loaded.connect(func(): n.visible = not Game.once.has(tag))
		Game.add_interact(n, Vector3(0, 0.2, 0), 1.7, func() -> String: return "Pick up the feather" if n.visible else "", func():
			if not n.visible: return
			n.visible = false
			Game.once[tag] = true
			Game.finds.append("Peacock feather")
			Game.found.emit("Peacock feather")
			Game.say(["Longer than your arm, and it looks back at you.", "Green, then blue, then gold, then green. You tilt it for quite a while."].pick_random(), "", 5.0))


# ---------------------------------------------------------------- people

func _people() -> void:
	var g := AStar2D.new()
	for w in Game.places.walks:
		var prev := -1
		for k in w.size():
			var q := Vector2(w[k][0], w[k][1])
			if q.x > -30.0 and q.y > 310.0 and q.y < 330.0:
				prev = -1
				continue
			var me := g.get_closest_point(q) if g.get_point_count() else -1
			if me < 0 or g.get_point_position(me).distance_to(q) > 2.4:
				me = g.get_available_point_id()
				g.add_point(me, q)
			if prev >= 0 and prev != me: g.connect_points(prev, me)
			prev = me
	var ids := g.get_point_ids()
	var who := ["mom", "girl", "gramps", "abuela", "dad", "boy", "college", "hippie", "halter", "latino", "tiered", "oldhippie", "bandtee", "poly", "dreadgirl", "jogger", "skater", "drumgirl", "raver", "afroman"]
	for k: int in [11, 17, 22][Game.quality]:
		var a := ids[rng.randi() % ids.size()]
		var c := ids[rng.randi() % ids.size()]
		var p := g.get_point_path(a, c)
		if p.size() < 4: continue
		var r: Array[Vector3] = []
		var side := rng.randf_range(-0.6, 0.6)
		for q in p: r.append(Vector3(q.x + side, 0, q.y + side))
		for u in range(p.size() - 2, 0, -1): r.append(Vector3(p[u].x - side, 0, p[u].y - side))
		var w: String = who[k % who.size()]
		var n: NPC = crowd.add(w, "stand", r[0].x, r[0].z, 0.0, "" if w in ["girl", "boy"] else "Bird watcher")
		n.rate = rng.randf_range(0.62, 0.85)
		n.walk(r)
	# and a few standing at the wire
	for q in [["dad", "stand2", -64.6, 281.9], ["girl", "clap", -65.6, 281.2], ["abuela", "stand", -131, 285.4], ["hippie", "nod", -177.0, 246.5], ["mom", "stand2", -128.0, 344.0], ["kid2", "clap", -127.2, 345.0], ["bandtee", "stand", -92.0, 341.2]]:
		var n: NPC = crowd.add(q[0], q[1], q[2], q[3], rng.randf() * TAU, "" if q[0] in ["girl", "kid2"] else "Bird watcher")
		var best := INF
		for e in Game.places.exhibits:
			var d := Vector2(e.c[0] - q[2], e.c[1] - q[3])
			if d.length() < best and e.id != "loose":
				best = d.length()
				n.rotation.y = atan2(d.x, d.y)
		n.home_yaw = n.rotation.y


func _plant() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _bush
	mm.instance_count = _bushes.size()
	for i in _bushes.size(): mm.set_instance_transform(i, _bushes[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	add_child(mi)


func _process(d: float) -> void:
	_calls -= d
	if _calls > 0.0 or Game.player == null: return
	_calls = rng.randf_range(7.0, 22.0)
	var me: Vector3 = Game.player.global_position
	if me.x > 10.0 or me.z < 170.0 or me.z > 420.0 or me.x < -240.0: return
	var q: Array = [["kookaburra", "wilson_6"], ["boom", "ground_hornbill"], ["squawk", "lory"], ["squawk", "show"], ["crane", "sandhill"], ["crane", "redcrown"], ["duck", "ducks"]][rng.randi() % 7]
	var e: Dictionary = ex[q[1]]
	Game.play_at(q[0], Vector3(e.c[0], float(e.y) + 1.5, e.c[1]), 1.0, rng.randf_range(0.92, 1.08), 95)
