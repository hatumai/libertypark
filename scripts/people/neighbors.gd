class_name Neighbors
extends Node3D
## Who is out on the streets around the park: dog-tired dads, porch sitters, a ball game, a lemonade stand.

var crowd: Node
var rng := RandomNumberGenerator.new()
var _tiles := {}
const FOLK := ["mom", "dad", "gramps", "abuela", "college", "latino", "poly", "skater", "bandtee", "jogger", "girl", "boy", "halter", "tiered", "afroman", "drumgirl", "raver", "jogman"]


func build(crowd_: Node) -> void:
	crowd = crowd_
	rng.seed = 1300
	_sidewalks()
	_yards()
	_ball_game()
	_lemonade()
	_mower()
	_corner()
	for k in _tiles: _tiles[k].node(self, Vector3.ZERO, false, 130.0)


## Furniture goes into one mesh per bit of street, so it can drop out of sight with distance.
func _at(p: Vector2) -> MB:
	return _tiles.get_or_add(Vector2i((p / 50.0).floor()), MB.new())


## People going round the block.
func _sidewalks() -> void:
	var near := []
	for r in Game.town.rings:
		var c := Vector2.ZERO
		for p in r: c += Vector2(p[0], p[1]) / r.size()
		if c.x > -400 and c.x < 330 and c.y > -620 and c.y < 560: near.append([c, r])
	near.sort_custom(func(x, y): return x[0].distance_to(Vector2(-60, 440)) < y[0].distance_to(Vector2(-60, 440)))
	var n: int = [30, 46, 62][Game.quality]
	for i in n:
		# busiest along the south side, by the store and the ball fields
		var ring: Array = near[i % near.size() if i % 3 else i % 7][1]
		var pts: Array[Vector3] = []
		for p in ring: pts.append(Vector3(p[0], 0, p[1]))
		if pts[0].distance_to(pts[-1]) < 0.5: pts.pop_back()
		if i % 2: pts.reverse()
		var s := rng.randi() % pts.size()
		var r: Array[Vector3] = []
		r.assign(pts.slice(s) + pts.slice(0, s))
		var w: String = FOLK[i % FOLK.size()]
		var jog := w.begins_with("jog")
		var side := rng.randf_range(-0.35, 0.35)
		for k in r.size(): r[k] += Vector3(side, 0, side)
		# start part way along the first stretch, so nobody sets out from a corner in step
		var at := r[0].lerp(r[1], rng.randf())
		var p: NPC = crowd.add(w, "jog" if jog else "walk", at.x, at.z, 0)
		p.rate = rng.randf_range(0.85, 1.08)
		p.walk(r, "jog" if jog else ["walk", "stroll", "walk2"][i % 3])
		if i % 5 == 0:
			var q: Array[Vector3] = []
			for v in r: q.append(v + Vector3(0.7, 0, 0.7))
			var m: NPC = crowd.add(FOLK[(i + 5) % FOLK.size()], "walk", at.x + 0.7, at.z + 0.7, 0)
			m.rate = p.rate
			m.walk(q, ["walk", "stroll", "walk2"][i % 3])


## In front of the house, in the shade, with an opinion.
func _yards() -> void:
	var homes := []
	for r in Game.town.buildings:
		if not r[6] in ["bungalow", "cottage", "victorian", "prairie", "minimal"]: continue
		var out := maxf(maxf(-234 - r[0], r[0] - 212), maxf(-462 - r[1], r[1] - 422))
		if out < 95.0: homes.append(r)
	var n: int = [34, 48, 64][Game.quality]
	for i in n:
		var r: Array = homes[int(float(i) / n * homes.size())]
		var f := Vector2(sin(r[4]), cos(r[4]))
		var s := Vector2(f.y, -f.x)
		var side := 1.0 if i % 2 else -1.0
		var p: Vector2 = Vector2(r[0], r[1]) + f * (r[3] * 0.5 + 1.6) + s * side * rng.randf_range(1.8, 2.8)
		if Game.surface(p.x, p.y) != "grass": continue
		var yaw: float = r[4] + rng.randf_range(-0.4, 0.4)
		var w: String = FOLK[(i * 5 + 2) % FOLK.size()]
		match i % 4:
			0, 1:
				if w in ["girl", "boy"]: w = "abuela"
				_chair(p, yaw, i)
				crowd.add(w, "sitstool", p.x, p.y, yaw)
				if i % 8 == 1:
					var q: Vector2 = p + s * side * 0.95
					_chair(q, yaw, i + 1)
					crowd.add(["gramps", "abuela", "mom", "dad"][i / 8 % 4], "sitstool", q.x, q.y, yaw - side * 0.3)
			2:
				crowd.add(w, "talk", p.x, p.y, yaw + PI / 2)
				crowd.add(FOLK[(i + 3) % FOLK.size()], "stand2", p.x + cos(yaw) * 0.1 + sin(yaw + PI / 2) * 1.2, p.y + cos(yaw + PI / 2) * 1.2, yaw - PI / 2)
			3:
				crowd.add(["girl", "boy", "kid2"][i / 4 % 3], ["flowC", "danceA", "flowB"][i / 4 % 3], p.x, p.y, yaw)


## Webbed aluminum lawn chair, green and white like everybody's.
func _chair(p: Vector2, yaw: float, i: int) -> void:
	var b := _at(p)
	var t := Transform3D(Basis(Vector3.UP, yaw), Game.at(p.x, p.y))
	var c: Color = [Color(0.20, 0.45, 0.28), Color(0.20, 0.35, 0.62), Color(0.70, 0.30, 0.16)][i % 3]
	for x in [-0.27, 0.27]:
		b.path("metal", [t * Vector3(x, 0, 0.22), t * Vector3(x, 0.62, 0.20), t * Vector3(x, 0.62, -0.24), t * Vector3(x, 0, -0.30)], 0.013, Interior.STEEL, 5)
		b.tube("metal", t * Vector3(x, 0.40, -0.18), t * Vector3(x, 0.98, -0.34), 0.013, 0.013, Interior.STEEL, 5, false)
	for k in 5:
		b.box("cloth", t * Transform3D(Basis(), Vector3(-0.2 + k * 0.1, 0.415, 0.02)), Vector3(0.075, 0.008, 0.44), c if k % 2 else Color(0.9, 0.9, 0.86))
		b.box("cloth", t * Transform3D(Basis(Vector3.RIGHT, -0.26), Vector3(-0.2 + k * 0.1, 0.72, -0.265)), Vector3(0.075, 0.5, 0.008), c if k % 2 else Color(0.9, 0.9, 0.86))


func _ball_game() -> void:
	var o: Vector2 = Town.FIELDS[1][0]
	var yaw: float = Town.FIELDS[1][1]
	var spot := func(x: float, z: float) -> Vector2: return o + Vector2(x, z).rotated(-yaw)
	var home := o
	for q in [["latino", "stand", 0.0, -14.0], ["bandtee", "stand2", 0.4, 2.0], ["poly", "stand", -0.9, 0.2], ["afroman", "stand2", 13.6, -14.4], ["jogger", "stand", 3.0, -27.0], ["dad", "stand2", -8.0, -20.5], ["skater", "stand", -14.0, -13.0], ["college", "stand2", 20.0, -40.0], ["shirtless", "stand", 0.0, -48.0], ["mom", "stand2", -21.0, -41.0]]:
		var p: Vector2 = spot.call(q[2], q[3])
		var to: Vector2 = home if q[3] < 0 else spot.call(0.0, -14.0)
		crowd.add(q[0], q[1], p.x, p.y, atan2(to.x - p.x, to.y - p.y), "Ball player")
	# the bat, over the shoulder, and a glove or two
	for s in [-1.0, 1.0]:
		for i in 4:
			var p: Vector2 = spot.call(s * 12.5 + (i - 1.5) * 0.85, -4.5 + s * (i - 1.5) * -0.85)
			crowd.add(["dad", "drumgirl", "poly", "jogman", "girl", "latino", "mom", "boy"][i + (4 if s > 0 else 0)], "bench" if i != 2 else "clap", p.x, p.y, yaw + PI + s * PI / 4, "Ball player" if i % 4 != 0 else "")
	for i in 5:
		var p: Vector2 = spot.call(-9.0 + i * 1.1, 6.5 + (i % 2) * 0.6)
		_chair(p, yaw + PI, i)
		crowd.add(["abuela", "gramps", "college", "halter", "dad"][i], "sitstool", p.x, p.y, yaw + PI)


func _lemonade() -> void:
	var p := Vector2(-20.5, 441.4)
	var o := Game.at(p.x, p.y)
	var b := _at(p)
	b.b("wood", o + Vector3(0, 0.62, 0), Vector3(1.5, 0.05, 0.6), Color(0.72, 0.55, 0.34))
	for x in [-0.6, 0.6]: b.b("paint", o + Vector3(x, 0.3, 0), Vector3(0.38, 0.6, 0.45), Color(0.30, 0.42, 0.62))
	b.b("paint", o + Vector3(0, 0.36, -0.29), Vector3(1.3, 0.42, 0.01), Color(0.97, 0.93, 0.62))
	b.lathe("gloss", Transform3D(Basis(), o + Vector3(-0.4, 0.645, 0)), [[0.10, 0.0], [0.12, 0.2], [0.10, 0.27], [0.0, 0.27]], Color(0.97, 0.88, 0.40), 14)
	for i in 6: b.lathe("paint", Transform3D(Basis(), o + Vector3(0.05 + i * 0.11, 0.645, 0.05 * (i % 2))), [[0.030, 0.0], [0.042, 0.10], [0.038, 0.10]], Color(0.95, 0.95, 0.95), 10)
	Town.letters(self, "LEMONADE 25¢\n(kold)", o + Vector3(0, 0.37, -0.30), PI, 0.13, Color(0.75, 0.25, 0.15), 60, "shrikhand-400")
	MB.solid(self, o + Vector3(0, 0.35, 0), Vector3(1.5, 0.7, 0.6))
	crowd.add("girl", "stand2", p.x - 0.35, p.y + 0.75, PI)
	crowd.add("kid2", "stand", p.x + 0.5, p.y + 0.8, PI)
	crowd.add("mom", "bench", p.x + 2.4, p.y + 2.6, PI - 0.4)
	b.b("wood", Game.at(p.x + 2.4, p.y + 2.65, 0.21), Vector3(0.6, 0.42, 0.45), Interior.OAK, -0.4)
	var n := [0]
	var stand := Node3D.new()
	stand.position = o
	add_child(stand)
	Game.add_interact(stand, Vector3(0, 0.8, -0.5), 1.8, "Buy: Lemonade ($0.25)", func():
		if not Game.spend(0.25): return
		n[0] += 1
		Game.play_at("coin", o)
		Game.say(["It's mostly sugar, with a rumor of lemon. It's perfect.", "There's a seed in it. \"That's the good part,\" she says.", "\"You're our best customer,\" he says. \"You and the mailman. And it's Sunday.\""][(n[0] - 1) % 3], "", 5.0))


## Someone who waited till the hottest hour of the hottest day to do the lawn.
func _mower() -> void:
	var r: Array[Vector3] = []
	for i in 6:
		var z := 446.2 + i * 0.6
		for x in ([-104.0, -96.5] if i % 2 == 0 else [-96.5, -104.0]): r.append(Vector3(x, 0, z))
	var n: NPC = crowd.add("jogman", "walk", r[0].x, r[0].z, PI / 2)
	n.rate = 0.8
	n.walk(r, "stroll")
	var m := MB.new()
	m.b("gloss", Vector3(0, 0.20, 0.85), Vector3(0.52, 0.14, 0.62), Color(0.72, 0.12, 0.10))
	m.lathe("paint", Transform3D(Basis(), Vector3(0, 0.27, 0.85)), [[0.15, 0.0], [0.15, 0.12], [0.09, 0.17], [0.0, 0.17]], Color(0.12, 0.12, 0.12), 14)
	for x in [-0.28, 0.28]:
		for z in [0.62, 1.08]: m.tube("cloth", Vector3(x - 0.03, 0.10, z), Vector3(x + 0.03, 0.10, z), 0.10, 0.10, Color(0.08, 0.08, 0.08), 12)
		m.tube("metal", Vector3(x * 0.8, 0.26, 0.60), Vector3(x * 0.8, 0.95, 0.20), 0.012, 0.012, Interior.STEEL, 5, false)
	m.tube("cloth", Vector3(-0.23, 0.95, 0.20), Vector3(0.23, 0.95, 0.20), 0.016, 0.016, Color(0.08, 0.08, 0.08), 7)
	m.node(n, Vector3.ZERO, false, 110.0)
	Game.loop_at("motor", n, Vector3(0, 0.3, 0.8), -6, 3.0, 45).pitch_scale = 1.7


## Out front of the store.
func _corner() -> void:
	_chair(Vector2(-157.3, 446.6), PI, 0)     # Merle, who ordered a hose
	crowd.add("dealer", "talk2", -217.4, 480.9, -PI / 2 + 0.2, "Shopper")
	crowd.add("skater", "sitground", -218.6, 484.6, -PI / 2, "", 0.0)
	crowd.add("raverboy", "stand2", -219.8, 485.2, 0.6)
	crowd.add("boy", "stand", -219.6, 472.0, -1.2)
	crowd.add("latino", "stand2", -221.3, 461.2, PI / 2, "Shopper")
	var t: Traffic = get_parent().get_node("Traffic")
	for q in [[-225.6, 465.2, 0.0, "pickup"], [-221.0, 461.8 + 5.0, PI, "sedan"], [-214.8, 459.4, PI / 2, "wagon"], [-219.0, 492.5, PI, "hatch"], [-222.4, 492.6, PI, "van"]]: t.park(q[0], q[1], q[2], q[3])
