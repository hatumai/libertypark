extends Node3D
## Who is in the park this Sunday, and where. Based on the research notes in docs/cast.md.

var npcs: Array[NPC] = []
var dancers: Array[NPC] = []
var rng := RandomNumberGenerator.new()
var graph := AStar2D.new()
var drums: MB
var bear: NPC
var _bear_t := 6.0
var _frame := 0
var _bark_t := 25.0
var _riders := []

const DRUM := {
	"djembe": [[[0.13, 0.0], [0.085, 0.22], [0.10, 0.32], [0.165, 0.50], [0.175, 0.60]], Color(0.42, 0.22, 0.11)],
	"conga": [[[0.13, 0.0], [0.17, 0.22], [0.165, 0.45], [0.145, 0.60]], Color(0.62, 0.17, 0.10)],
}


func build() -> void:
	rng.seed = 2000
	_graph()
	drums = MB.new()
	_circle()
	drums.node(self, Vector3.ZERO, false, 170.0)
	drums = MB.new()
	_lawns()
	drums.node(self)
	drums = MB.new()
	_walkers()
	_benches()
	_bike_cops()



func add(who: String, act: String, x: float, z: float, yaw: float, title := "", up := 0.0) -> NPC:
	# nobody stands inside a tree
	if act != "bench" and not act.begins_with("drum"):
		for t in get_parent().get_node("World").tree_xf:
			var from := Vector2(x - t[0].origin.x, z - t[0].origin.z)
			var r: float = (0.75 if t[1].begins_with("cotton") else 0.32) * t[0].basis.get_scale().x + 0.55
			if from.length() < r:
				from = from.normalized() * r if from.length() > 0.01 else Vector2(r, 0)
				x = t[0].origin.x + from.x
				z = t[0].origin.z + from.y
	var n := NPC.new()
	add_child(n)
	n.setup(who, act, Transform3D(Basis(Vector3.UP, yaw), Game.at(x, z, up)), title)
	npcs.append(n)
	return n


## Someone riding on something that moves.
func put(parent: Node3D, who: String, act: String, xf: Transform3D) -> NPC:
	var n := NPC.new()
	parent.add_child(n)
	n.setup(who, act, xf)
	npcs.append(n)
	return n


func drum(kind: String, x: float, z: float, y: float, s := 1.0) -> void:
	var xf := Transform3D(Basis().scaled(Vector3.ONE * s), Vector3(x, y, z))
	var d: Array = DRUM[kind]
	drums.lathe("wood", xf, d[0], d[1], 16)
	var r: float = d[0][-1][0]
	drums.lathe("cloth", xf, [[r + 0.004, 0.565], [r + 0.006, 0.60], [r, 0.605], [0.0, 0.605]], Color(0.88, 0.82, 0.70), 16)
	drums.lathe("cloth", xf, [[r + 0.004, 0.50], [r + 0.012, 0.515], [r + 0.004, 0.53]], Color(0.12, 0.25, 0.45), 12)


func _circle() -> void:
	var c := Vector2(Game.data.pit[0], Game.data.pit[1])
	# the ring of drummers, thickest on the hill side
	var players := ["dreadman", "drumgirl", "afroman", "oldhippie", "shirtless", "hippie", "latino", "bandtee", "dreadgirl", "poly", "raverboy", "hippie", "dreadman", "shirtless", "skater", "drumgirl", "afroman", "latino"]
	var clips := ["drumA", "drumB", "drumC", "drumA", "drumB"]
	var stool := Color(0.45, 0.33, 0.22)
	for i in players.size():
		var a := TAU * (i + 0.5) / 20.0 - 2.07  # leaves an open seat for you
		var p := c + Vector2(sin(a), cos(a)) * rng.randf_range(7.9, 8.5)
		var yaw := atan2(c.x - p.x, c.y - p.y)
		add(players[i], clips[i % clips.size()], p.x, p.y, yaw)
		var y := Game.h(p.x, p.y)
		var f := Vector2(sin(yaw), cos(yaw))
		drum("djembe" if i % 3 else "conga", p.x + f.x * 0.36, p.y + f.y * 0.36, y)
		if i % 2: drums.lathe("wood", Transform3D(Basis(), Vector3(p.x - f.x * 0.05, y, p.y - f.y * 0.05)), [[0.20, 0.0], [0.19, 0.42], [0.0, 0.43]], stool, 12)
		else: drums.b("paint", Vector3(p.x - f.x * 0.05, y + 0.20, p.y - f.y * 0.05), Vector3(0.34, 0.42, 0.34), [Color(0.15, 0.32, 0.55), Color(0.70, 0.68, 0.62), Color(0.55, 0.13, 0.12)][i % 3 - 0 if i % 3 < 3 else 0], yaw)
	# dancers in the dirt
	var who := [["tiered", "flowA"], ["halter", "flowB"], ["dreadgirl", "danceC"], ["hulagirl", "hula"], ["hippie", "flowB"], ["raver", "danceB"], ["girl", "flowC"], ["boy", "flowC"], ["shirtless", "danceA"], ["raverboy", "danceE"], ["tiered", "danceD"], ["halter", "flowA"]]
	for i in who.size():
		var a := TAU * i / who.size() + rng.randf() * 0.4
		var r := rng.randf_range(2.2, 5.2)
		var n := add(who[i][0], who[i][1], c.x + sin(a) * r, c.y + cos(a) * r, rng.randf() * TAU)
		dancers.append(n)
		if who[i][1] == "hula":
			var hb := MB.new()
			var ring := []
			for k in 25: ring.append(Vector3(cos(TAU * k / 24) * 0.5, 0, sin(TAU * k / 24) * 0.5))
			hb.path("gloss", ring, 0.014, Color(0.95, 0.35, 0.65), 5)
			People.hold(n.p, "Hips", hb.mesh(), Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.05, 0.12)))
	# watchers: standing, nodding, clapping, sitting on the grass
	var crowd := ["college", "skater", "bandtee", "raver", "halter", "latino", "dealer", "mom", "dad", "hulagirl", "raverboy", "tiered", "hippie", "gramps", "drumgirl", "poly", "jogger", "shirtless", "afroman", "dreadgirl"]
	var stand := ["nod", "clap", "stand", "nod", "stand2", "talk", "clap", "flowC"]
	var sit := ["sitcross", "sitback", "sitground", "sitcross", "sitback"]
	for i: int in [30, 42, 52][Game.quality]:
		var a := TAU * i / 26.0 + rng.randf() * 0.25
		var seated := i % 3 == 0
		var r := rng.randf_range(10.0, 12.0) if seated else rng.randf_range(11.0, 18.0)
		if absf(angle_difference(a, 3.9)) < 0.22: continue  # the way in
		var p := c + Vector2(sin(a), cos(a)) * r
		var yaw := atan2(c.x - p.x, c.y - p.y) + rng.randf_range(-0.35, 0.35)
		add(crowd[rng.randi() % crowd.size()], sit[i % sit.size()] if seated else stand[rng.randi() % stand.size()], p.x, p.y, yaw)
	var di := add("dreadgirl", "didge", c.x - 10.2, c.y + 2.0, 1.4, "Didgeridoo player")
	var pipe := MB.new()
	pipe.tube("wood", Vector3(0, 0.70, 0.17), Vector3(0, 0.05, 1.45), 0.024, 0.052, Color(0.45, 0.27, 0.14), 10)
	pipe.tube("cloth", Vector3(0, 0.40, 0.76), Vector3(0, 0.34, 0.88), 0.041, 0.043, Color(0.75, 0.30, 0.15), 10, false)
	pipe.node(di, Vector3.ZERO, false, 90.0)
	add("mom", "bench", c.x + 17.5, c.y - 9, -2.0)
	drums.b("wood", Game.at(c.x + 17.5, c.y - 9, 0.2), Vector3(0.6, 0.42, 0.5), stool, -2.0)
	add("oldhippie", "talk", c.x - 13, c.y - 7, 1.1, "\"It's church\" regular")
	add("dealer", "stand2", c.x - 19, c.y + 11, 1.9, "Guy in the beanie")
	_vendor(c + Vector2(-15.5, 1.5))
	bear = add("bear", "flowA", c.x + 12.5, c.y + 13.5, -2.4, "Brother Bear")
	bear.alias = "Brother Bear"
	bear.alias_look = "the big guy all in tie-dye"
	var rv := add("raven", "stand2", 41, 109, -2.1, "Raven")
	rv.alias = "Raven"
	rv.alias_look = "the guy in the black trench coat"
	_families()


## Small camps of the rainbow family, each round a blanket of things they made.
## [middle, [[who, how they sit, family name, how you'd point them out], ...]]
const FAMILIES := [
	[Vector2(40, 132), [["tiered", "sitcross", "Mama Juniper", "the woman tying knots"], ["hippie", "sitback", "Turtle", "the guy in tie-dye by the blanket"], ["dreadgirl", "sitcross", "Sparrow Moon", "the woman with bells on"], ["oldhippie", "stand", "Uncle Thunder", "the gray-haired man with the crystals"]]],
	[Vector2(-28, 84), [["dreadman", "sitcross", "Wandering Tom", "the guy with the big backpack"], ["drumgirl", "sitground", "Cricket", "the woman braiding hemp"], ["halter", "sitcross", "Rainwater", "the woman with glitter on her cheeks"]]],
	[Vector2(118, 40), [["hippie", "guitar", "Pinecone", "the guy with half a guitar song"], ["tiered", "sitcross", "Sister Marigold", "the woman with flowers in her lap"], ["shirtless", "sitback", "Breeze", "the shirtless guy on the blanket"], ["dreadgirl", "stand2", "Little Creek", "the woman holding up a necklace"]]],
	[Vector2(-34, -62), [["drumgirl", "sitcross", "Honeybee", "the woman sorting beads"], ["dreadman", "stand", "Star Route", "the guy with the walking stick"], ["oldhippie", "sitground", "Grandpa Moss", "the old man polishing stones"]]],
]


func _families() -> void:
	for q in FAMILIES:
		var m: Vector2 = q[0]
		var o := Game.at(m.x, m.y, 0.015)
		var cloth := [Color(0.35, 0.16, 0.42), Color(0.14, 0.34, 0.40), Color(0.55, 0.22, 0.14), Color(0.20, 0.30, 0.18)][FAMILIES.find(q)] as Color
		drums.b("cloth", o, Vector3(2.2, 0.025, 1.7), cloth, 0.3)
		for i in 7: drums.b("cloth", o + Vector3(0, 0.004, 0) + Basis(Vector3.UP, 0.3) * Vector3(-0.96 + i * 0.32, 0, 0), Vector3(0.05, 0.025, 1.7), Color.from_hsv(i / 7.0, 0.65, 0.75), 0.3)
		# rows of bracelets, stones with a glint in them, a few bottles
		for i in 34:
			var p := o + Basis(Vector3.UP, 0.3) * Vector3(rng.randf_range(-0.95, 0.95), 0.02, rng.randf_range(-0.7, 0.7))
			if i % 3 == 0:
				var ring := []
				for k in 9: ring.append(p + Vector3(cos(TAU * k / 8), 0, sin(TAU * k / 8)) * 0.045)
				drums.path("cloth", ring, 0.005, Color(0.62, 0.52, 0.34), 4)
				drums.b("gloss", p + Vector3(0.045, 0.008, 0), Vector3(0.016, 0.014, 0.016), Color.from_hsv(rng.randf(), 0.4, 0.95), 0.6)
			elif i % 3 == 1: drums.lathe("gloss", Transform3D(Basis(Vector3(1, 0, 0.3).normalized(), 0.6), p), [[0.018, 0.0], [0.020, 0.03], [0.0, 0.055]], [Color(0.62, 0.42, 0.80), Color(0.93, 0.93, 0.97), Color(0.90, 0.62, 0.72), Color(0.45, 0.72, 0.68)][i % 4], 6)
			else: drums.b("gloss", p, Vector3(0.07, 0.01, 0.025), Color.from_hsv(rng.randf(), 0.7, 0.8), rng.randf() * TAU)
		drums.b("cloth", o + Vector3(1.5, 0.28, -0.9), Vector3(0.42, 0.6, 0.30), Color(0.32, 0.36, 0.22), 0.5)
		var n: int = q[1].size()
		for i in n:
			var a := TAU * (i + 0.35) / n + m.x
			var p := m + Vector2(sin(a), cos(a)) * 1.75
			var k: Array = q[1][i]
			var f := add(k[0], k[1], p.x, p.y, atan2(m.x - p.x, m.y - p.y), "Rainbow family")
			f.alias = k[2]
			f.alias_look = k[3]


func _vendor(p: Vector2) -> void:
	add("tiered", "sitcross", p.x - 1.1, p.y, 1.57, "Craft seller")
	var o := Game.at(p.x + 0.5, p.y, 0.02)
	drums.b("cloth", o, Vector3(1.6, 0.03, 2.4), Color(0.45, 0.16, 0.38))
	for i in 40: drums.b("gloss", o + Vector3(rng.randf_range(-0.7, 0.7), 0.03, rng.randf_range(-1.1, 1.1)), Vector3(0.10, 0.02, 0.02), Color.from_hsv(rng.randf(), 0.7, 0.8), rng.randf() * TAU)


func _blanket(p: Vector2, col: Color) -> void:
	var o := Game.at(p.x, p.y, 0.015)
	drums.b("cloth", o, Vector3(2.4, 0.02, 1.9), col, 0.4)
	for i in 5: drums.box("cloth", Transform3D(Basis(Vector3.UP, 0.4), o) * Transform3D(Basis(), Vector3(0, 0.002, -0.76 + i * 0.38)), Vector3(2.4, 0.022, 0.07), col.lightened(0.35))
	drums.b("paint", o + Vector3(1.5, 0.18, 0.3), Vector3(0.5, 0.34, 0.32), Color(0.72, 0.12, 0.12), 0.7)
	drums.b("paint", o + Vector3(1.5, 0.37, 0.3), Vector3(0.52, 0.05, 0.34), Color(0.93, 0.93, 0.90), 0.7)


func _lawns() -> void:
	# picnics, naps, guitar, hacky sack, frisbee, the family party on the north lawn
	var cols := [Color(0.62, 0.18, 0.16), Color(0.16, 0.30, 0.52), Color(0.20, 0.40, 0.26), Color(0.70, 0.55, 0.22)]
	var spots := [Vector2(36, 96), Vector2(128, 84), Vector2(-22, -120), Vector2(40, -40), Vector2(90, 20), Vector2(-60, -260), Vector2(70, -230), Vector2(20, 200), Vector2(140, 150), Vector2(-118, -300)]
	var pairs := [["college", "bandtee"], ["halter", "shirtless"], ["mom", "girl"], ["raver", "raverboy"], ["tiered", "hippie"], ["jogger", "skater"], ["abuela", "gramps"], ["drumgirl", "latino"], ["hulagirl", "dealer"], ["dreadgirl", "dreadman"]]
	for i in spots.size():
		var s: Vector2 = spots[i]
		_blanket(s, cols[i % 4])
		add(pairs[i][0], ["sitback", "sitcross", "sitground"][i % 3], s.x - 0.5, s.y + 0.1, 0.5)
		add(pairs[i][1], ["lie", "sitcross", "sitback"][i % 3], s.x + 0.6, s.y - 0.1, -0.3 if i % 3 else 0.6)
	var g := add("bandtee", "guitar", 52, 78, 0.8, "Guitar player")
	var gb := MB.new()
	gb.lathe("gloss", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, 0)), [[0.0, -0.05], [0.19, -0.05], [0.19, 0.05], [0.0, 0.05]], Color(0.72, 0.45, 0.20), 16)
	gb.lathe("gloss", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.22, 0, 0)), [[0.0, -0.045], [0.14, -0.045], [0.14, 0.045], [0.0, 0.045]], Color(0.72, 0.45, 0.20), 16)
	gb.b("wood", Vector3(0.62, 0, 0.05), Vector3(0.66, 0.05, 0.03), Color(0.25, 0.15, 0.09))
	People.hold(g.p, "Spine", gb.mesh(), Transform3D(Basis(Vector3.BACK, 0.35), Vector3(-0.02, -0.02, 0.24)))
	# hacky sack ring
	var hc := Vector2(24, 112)
	for i in 4:
		var a := TAU * i / 4.0 + 0.3
		var n := add(["skater", "bandtee", "raverboy", "shirtless"][i], "hacky", hc.x + sin(a) * 1.5, hc.y + cos(a) * 1.5, a + PI)
		n.p.anim.advance(i * Game.BEAT)
	var hs := preload("res://scripts/people/hacky.gd").new()
	hs.center = Game.at(hc.x, hc.y)
	add_child(hs)
	# frisbee pair
	add("jogger", "frisbee", 60, 8, PI / 2)
	add("shirtless", "frisbee", 82, 10, -PI / 2)
	var fr := preload("res://scripts/people/frisbee.gd").new()
	fr.a = Game.at(60.6, 8, 1.2)
	fr.b = Game.at(81.4, 10, 1.2)
	add_child(fr)
	# birthday party near the pavilions
	for q in [["poly", "talk", 48, -298, 0.6], ["abuela", "bench", 53.2, -300.4, 0.2], ["latino", "stand2", 59.2, -303.5, 2.6], ["kid2", "flowB", 56, -296, 0], ["girl", "flowC", 57.5, -294.5, 3], ["boy", "clap", 54.5, -294, 2], ["mom", "talk2", 49.5, -296.5, -2.4], ["gramps", "stand", 62.5, -299, -1.2]]:
		add(q[0], q[1], q[2], q[3], q[4])
	for i in 9:
		var o := Game.at(52 + sin(i) * 1.2, -300 + cos(i * 2.0) * 0.8, 2.0 + 0.1 * (i % 3))
		drums.lathe("gloss", Transform3D(Basis(), o), [[0.0, -0.17], [0.10, -0.10], [0.14, 0.02], [0.10, 0.13], [0.0, 0.17]], Color.from_hsv(i * 0.13, 0.75, 0.9), 10)
		drums.tube("cloth", o - Vector3(0, 0.17, 0), Game.at(52, -300, 0.8), 0.003, 0.003, Color.WHITE, 3)


func _graph() -> void:
	var id := 0
	for w in Game.data.walks:
		var prev := -1
		for i in w.size() - 1:
			var a := Vector2(w[i][0], w[i][1])
			var c := Vector2(w[i + 1][0], w[i + 1][1])
			var k := maxi(1, int(a.distance_to(c) / 6.0))
			for j in k + (1 if i == w.size() - 2 else 0):
				var q := a.lerp(c, float(j) / k)
				if absf(q.x) > 215 or Game.surface(q.x, q.y) == "water": prev = -1; continue
				var near := graph.get_closest_point(q) if graph.get_point_count() else -1
				var me := near if near >= 0 and graph.get_point_position(near).distance_to(q) < 1.6 else id
				if me == id:
					graph.add_point(id, q)
					id += 1
				if prev >= 0 and prev != me: graph.connect_points(prev, me)
				prev = me


func loop_route() -> Array[Vector3]:
	# Constitution Drive as one closed ring
	var r: Array[Vector3] = []
	var pts: Array[Vector2] = []
	for l in Game.data.loop:
		for q in l:
			if absf(q[1]) < 402: pts.append(Vector2(q[0], q[1]))
	pts.sort_custom(func(a, b): return a.angle() > b.angle())
	for q in pts:
		if r.is_empty() or Vector2(r[-1].x, r[-1].z).distance_to(q) > 6.0: r.append(Vector3(q.x, 0, q.y))
	return r


func _wander() -> Array[Vector3]:
	# a long there-and-back stroll across the path network; most people favour the
	# promenade, the rides and the drum circle
	var ids := graph.get_point_ids()
	var busy := [Vector2(3, -330), Vector2(3, -120), Vector2(3, 60), Vector2(-40, 140), Vector2(-10, 145), Vector2(30, 185), Vector2(20, 95), Vector2(3, 330)]
	for tries in 30:
		var from: int = graph.get_closest_point(busy[rng.randi() % busy.size()]) if rng.randf() < 0.75 else ids[rng.randi() % ids.size()]
		var to: int = graph.get_closest_point(busy[rng.randi() % busy.size()]) if rng.randf() < 0.75 else ids[rng.randi() % ids.size()]
		var path := graph.get_point_path(from, to)
		if path.size() < 14: continue
		var r: Array[Vector3] = []
		var side := rng.randf_range(0.35, 0.8)
		for dir in [1, -1]:
			for i in range(1, path.size()):
				var j := i if dir == 1 else path.size() - 1 - i
				var k: int = clampi(j + dir, 0, path.size() - 1)
				var n := (path[k] - path[j]).normalized().orthogonal() * -side
				r.append(Vector3(path[j].x + n.x, 0, path[j].y + n.y))
		return r
	return [] as Array[Vector3]


func _walkers() -> void:
	var folk := ["dad", "mom", "college", "skater", "gramps", "abuela", "raver", "tiered", "latino", "poly", "girl", "boy", "dealer", "halter", "bandtee", "jogger", "hippie", "drumgirl"]
	for i: int in [30, 52, 70][Game.quality]:
		var w: String = folk[i % folk.size()]
		var r := _wander()
		if r.size() < 4: continue
		var st := rng.randi() % (r.size() - 1)
		var rr: Array[Vector3] = []
		rr.assign(r.slice(st) + r.slice(0, st))
		var n := add(w, "walk", rr[0].x, rr[0].z, 0)
		n.rate = rng.randf_range(0.82, 1.05)
		n.walk(rr, ["walk", "stroll", "walk"][i % 3])
		if i % 4 == 0: # someone beside them
			var m := add(folk[(i + 7) % folk.size()], "walk", rr[0].x + 0.8, rr[0].z, 0)
			var r2: Array[Vector3] = []
			for q in rr: r2.append(q + Vector3(0.75, 0, 0.35))
			m.rate = n.rate
			m.walk(r2, "walk")
	var ring := loop_route()
	for i in 6:
		var s := rng.randi() % ring.size()
		var rr: Array[Vector3] = []
		rr.assign(ring.slice(s) + ring.slice(0, s))
		var off := Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-3, 3))
		for k in rr.size(): rr[k] += off
		var n := add(["jogger", "jogman"][i % 2], "jog", rr[0].x, rr[0].z, 0)
		n.rate = rng.randf_range(0.9, 1.1)
		n.walk(rr, "jog")


func _benches() -> void:
	var s: Array = get_parent().get_node("Structures").bench_spots
	var who := ["gramps", "abuela", "college", "dad", "dealer", "mom", "bandtee", "oldhippie", "halter"]
	for i in s.size():
		if rng.randf() > [0.16, 0.26, 0.32][Game.quality]: continue
		var xf: Transform3D = s[i]
		var o := xf * Vector3(rng.randf_range(-0.45, 0.45), 0, 0.02)
		add(who[i % who.size()], "bench", o.x, o.z, xf.basis.get_euler().y, "", xf.origin.y - Game.h(o.x, o.z))


func bike_mesh() -> Mesh:
	var b := MB.new()
	var fr := Color(0.12, 0.16, 0.30)
	for z in [-0.52, 0.52]:
		var ring := []
		for k in 25: ring.append(Vector3(0, 0.33 + cos(TAU * k / 24) * 0.315, z + sin(TAU * k / 24) * 0.315))
		b.path("paint", ring, 0.021, Color(0.05, 0.05, 0.05), 6)
		for k in 12: b.tube("metal", Vector3(0, 0.33, z), Vector3(0, 0.33 + cos(TAU * k / 12) * 0.30, z + sin(TAU * k / 12) * 0.30), 0.002, 0.002, Color(0.7, 0.7, 0.7), 3, false)
	var bb := Vector3(0, 0.31, -0.06)
	var seat := Vector3(0, 0.80, -0.20)
	var head := Vector3(0, 0.82, 0.32)
	for e in [[bb, seat], [seat, head], [bb, Vector3(0, 0.72, 0.35)], [head, Vector3(0, 0.70, 0.36)]]: b.tube("gloss", e[0], e[1], 0.018, 0.018, fr, 7)
	for s in [-0.05, 0.05]:
		b.tube("gloss", bb + Vector3(s, 0, 0), Vector3(s, 0.33, -0.52), 0.010, 0.010, fr, 5)
		b.tube("gloss", seat + Vector3(s * 0.5, -0.06, 0), Vector3(s, 0.33, -0.52), 0.009, 0.009, fr, 5)
		b.tube("gloss", Vector3(s, 0.72, 0.36), Vector3(s, 0.33, 0.52), 0.013, 0.011, Color(0.7, 0.7, 0.7), 5)
	b.tube("metal", seat, seat + Vector3(0, 0.10, -0.02), 0.013, 0.013, Color(0.7, 0.7, 0.7), 5)
	b.b("cloth", seat + Vector3(0, 0.12, -0.02), Vector3(0.14, 0.05, 0.26), Color(0.06, 0.06, 0.06))
	b.tube("metal", head, head + Vector3(0, 0.16, 0.05), 0.014, 0.014, Color(0.1, 0.1, 0.1), 5)
	b.tube("metal", head + Vector3(-0.30, 0.17, 0.07), head + Vector3(0.30, 0.17, 0.07), 0.012, 0.012, Color(0.1, 0.1, 0.1), 5)
	b.b("cloth", Vector3(0, 0.72, -0.56), Vector3(0.22, 0.16, 0.30), Color(0.05, 0.05, 0.08))
	return b.mesh()


func _bike_cops() -> void:
	var m := bike_mesh()
	var ring := loop_route()
	for i in 4:
		var s := (i / 2) * (ring.size() / 2)
		var rr: Array[Vector3] = []
		rr.assign(ring.slice(s) + ring.slice(0, s))
		for k in rr.size(): rr[k] += Vector3(1.3 * (i % 2), 0, 0.8 * (i % 2))
		var n := add("cop", "bike", rr[0].x, rr[0].z, 0)
		n.route = rr
		n.route_i = 1
		n.speed = 3.4
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.visibility_range_end = 130
		n.add_child(mi)
	# two more stopped at the edge of the circle
	var c := Vector2(Game.data.pit[0], Game.data.pit[1])
	for i in 2:
		var p := c + Vector2(23.5 + i * 1.6, -10 + i * 1.8)
		add("cop", ["stand2", "stand"][i], p.x, p.y, atan2(c.x - p.x, c.y - p.y))
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.transform = Transform3D(Basis(Vector3.UP, 0.7 + i) * Basis(Vector3.BACK, 0.12), Game.at(p.x + 1.0, p.y - 0.8))
		add_child(mi)


## Once everyone is in place: names and conversations for all of them.
func give_voices() -> void:
	Talk.load_all()
	for n in npcs:
		Talk.give(n)
		var ride := n.riding()
		Game.add_interact(n, Vector3(0, 1.0, 0), (6.5 if n.get_parent() is PaddleBoat else 4.5) if ride else (3.6 if n.route.size() > 1 else 2.6), n.label, n.talk)


## Now and then somebody you pass says hello first.
func _bark(d: float) -> void:
	if Evening.busy() or Club.showing(): return
	_bark_t -= d
	# Brother Bear says what comes to him, whether or not anybody asked
	_bear_t -= d
	if _bear_t < 0.0 and Game.talk.npc == null and Game.player.active and not Book.showing() and bear.global_position.distance_to(Game.player.global_position) < 11.0:
		_bear_t = rng.randf_range(15.0, 22.0)
		_bark_t = maxf(_bark_t, 9.0)
		Game.say(Talk.bear(), "Brother Bear", 8.0)
		return
	if _bark_t > 0.0 or Game.talk.npc or not Game.player.active or Game.player.is_mounted(): return
	for n in npcs:
		if n.met or n.riding() or n.global_position.distance_to(Game.player.global_position) > 3.2: continue
		var hi := Quests.hello(n)
		if hi.begins_with("(") or hi.contains("{"): continue
		Game.say(hi.replace("//", ""), n.look.capitalize() if n.look.length() < 5 else n.look[0].to_upper() + n.look.substr(1), 3.0)
		_bark_t = rng.randf_range(18.0, 34.0)
		return


func _process(d: float) -> void:
	_frame += 1
	var cam := get_viewport().get_camera_3d()
	if cam == null: return
	if Game.player and Game.talk: _bark(d)
	var c := cam.global_position
	for i in npcs.size(): npcs[i].tick(d, c, _frame + i)
