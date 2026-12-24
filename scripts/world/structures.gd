extends Node3D
## Buildings, benches, lamps, fences, courts, pool, the dry fountain, gate and playground.

const BRICK := Color(0.55, 0.30, 0.22)
const ADOBE := Color(0.86, 0.80, 0.68)
const WHITE := Color(0.93, 0.92, 0.88)
const GREEN := Color(0.13, 0.27, 0.19)
const ROOF := Color(0.32, 0.27, 0.23)
var rng := RandomNumberGenerator.new()
var bench_spots: Array[Transform3D] = []


func build() -> void:
	rng.seed = 21
	_furniture()
	_buildings()
	_fences()
	_courts()
	_pool()
	_fountain()
	_gate()
	_bus_stop()
	_playground()
	_picnic()
	_bushes()
	_houses()


func _base_y(p: PackedVector2Array) -> float:
	var y := 1e9
	for q in p: y = minf(y, Game.h(q.x, q.y))
	return y


## center, half size, yaw of a 4-ish sided footprint
static func obb(p: PackedVector2Array) -> Dictionary:
	var best := {"a": INF}
	for i in p.size():
		var d := (p[(i + 1) % p.size()] - p[i]).normalized()
		if d == Vector2.ZERO: continue
		var n := d.orthogonal()
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in p:
			var v := Vector2(q.dot(d), q.dot(n))
			lo = lo.min(v)
			hi = hi.max(v)
		var s := hi - lo
		if s.x * s.y < best.a:
			var c := (lo + hi) * 0.5
			best = {"a": s.x * s.y, "c": d * c.x + n * c.y, "s": s, "yaw": -d.angle()}
	if best.s.x < best.s.y:
		best.s = Vector2(best.s.y, best.s.x)
		best.yaw += PI / 2
	return best


func gable(b: MB, xf: Transform3D, L: float, W: float, y0: float, rise: float, col: Color, wall: Color, over := 0.5) -> void:
	var hl := L * 0.5 + over
	var hw := W * 0.5 + over
	var drop := over * rise / (W * 0.5)
	var r0 := xf * Vector3(-hl, y0 + rise, 0)
	var r1 := xf * Vector3(hl, y0 + rise, 0)
	for s in [-1.0, 1.0]:
		var e0: Vector3 = xf * Vector3(-hl, y0 - drop, s * hw)
		var e1: Vector3 = xf * Vector3(hl, y0 - drop, s * hw)
		if s > 0: b.quad("wood", r0, r1, e1, e0, col)
		else: b.quad("wood", r1, r0, e0, e1, col)
		var x: float = s * L * 0.5
		var a := xf * Vector3(x, y0, -W * 0.5)
		var c := xf * Vector3(x, y0, W * 0.5)
		var t := xf * Vector3(x, y0 + rise, 0)
		if s > 0: b.tri("stone", a, t, c, wall)
		else: b.tri("stone", c, t, a, wall)


func window(b: MB, xf: Transform3D, p: Vector3, w: float, h: float, face: float, trim := WHITE) -> void:
	b.box("paint", xf * Transform3D(Basis(), p), Vector3(w + 0.22, h + 0.22, 0.10), trim)
	b.box("gloss", xf * Transform3D(Basis(), p + Vector3(0, 0, face * 0.05)), Vector3(w, h, 0.05), Color(0.10, 0.13, 0.15))
	b.box("paint", xf * Transform3D(Basis(), p + Vector3(0, 0, face * 0.075)), Vector3(0.05, h, 0.03), trim)
	b.box("paint", xf * Transform3D(Basis(), p + Vector3(0, 0, face * 0.075)), Vector3(w, 0.05, 0.03), trim)


func _buildings() -> void:
	for f in Game.data.features:
		if f.layer != "building": continue
		var p := Game.pts(f.xz)
		var c := Vector2.ZERO
		for q in p: c += q / p.size()
		if absf(c.x) > 232 or absf(c.y) > 430: continue
		var o := obb(p)
		var y := _base_y(p) - 0.2
		var xf := Transform3D(Basis(Vector3.UP, o.yaw), Vector3(o.c.x, y, o.c.y))
		var b := MB.new()
		var nm: String = f.name if f.name else ""
		# tennis bubble and the 2008 stand came later; rides.gd owns the ride pavilion
		if c.distance_to(Vector2(-143, -70)) < 8 or c.distance_to(Vector2(-70, 120)) < 8: continue
		if nm.begins_with("Chase Home"): _chase_house(b, xf, o.s)
		elif f.kind == "greenhouse": _greenhouse(b, p, y)
		elif nm == "The Chase Mill":
			b.box("stone", xf * Transform3D(Basis(), Vector3(0, 3.4, 0)), Vector3(o.s.x, 6.8, o.s.y), Color(0.74, 0.66, 0.53))
			gable(b, xf, o.s.x, o.s.y, 6.8, 3.2, Color(0.36, 0.29, 0.22), Color(0.72, 0.64, 0.52))
			for s in [-1.0, 1.0]:
				for i in 4:
					for k in 2: window(b, xf, Vector3(-o.s.x * 0.36 + i * o.s.x * 0.24, 2.0 + k * 2.8, s * o.s.y * 0.5), 0.9, 1.3, s)
		elif f.kind in ["shelter", "roof"] or c.distance_to(Vector2(-27, 162)) < 6: _pavilion(b, xf, o.s)
		else:
			var small: bool = o.s.x * o.s.y < 60.0
			var wall: Color = [BRICK, Color(0.70, 0.62, 0.50), Color(0.62, 0.55, 0.46)][absi(int(c.x * 7 + c.y)) % 3]
			var hh := 2.8 if small else 3.6
			if o.s.x < 26.0 and p.size() <= 7:
				b.box("stone", xf * Transform3D(Basis(), Vector3(0, hh * 0.5, 0)), Vector3(o.s.x, hh, o.s.y), wall)
				gable(b, xf, o.s.x, o.s.y, hh, minf(o.s.y * 0.26, 3.0), ROOF, wall.lightened(0.1), 0.6)
			else:
				b.prism("stone", p, y, y + hh, wall, true, ROOF)
				b = _shift(b)
				var rim: Array = Geometry2D.offset_polygon(p, 0.35)
				if rim.size(): b.prism("paint", rim[0], y + hh - 0.1, y + hh + 0.28, WHITE.darkened(0.2), true, ROOF)
			for s in [-1.0, 1.0]:
				var n := int(o.s.x / 3.4)
				for i in n: window(b, xf, Vector3((i + 0.5 - n * 0.5) * 3.2, 1.75, s * o.s.y * 0.5), 1.1, 1.0, s)
			b.box("wood", xf * Transform3D(Basis(), Vector3(o.s.x * 0.5 + 0.02, 1.05, 0)), Vector3(0.08, 2.1, 1.0), GREEN)
		b.node(self, Vector3.ZERO, true)


func _shift(b: MB) -> MB:
	return b


func _chase_house(b: MB, xf: Transform3D, s: Vector2) -> void:
	# two-story adobe of 1853-54, mid-restoration in 2000: scaffold on one side
	var L := minf(s.x - 3.0, 17.0)
	var W := minf(s.y - 3.0, 10.5)
	b.box("stone", xf * Transform3D(Basis(), Vector3(0, 0.25, 0)), Vector3(L + 0.4, 0.5, W + 0.4), Color(0.55, 0.45, 0.38))
	b.box("stone", xf * Transform3D(Basis(), Vector3(0, 3.5, 0)), Vector3(L, 6.4, W), ADOBE)
	gable(b, xf, L, W, 6.7, 2.7, Color(0.38, 0.32, 0.27), ADOBE, 0.55)
	for x in [-1.0, 1.0]: b.box("stone", xf * Transform3D(Basis(), Vector3(x * (L * 0.5 - 0.6), 8.9, 0)), Vector3(0.8, 2.0, 0.8), BRICK)
	for f in [-1.0, 1.0]:
		for i in 5:
			for k in 2:
				if i == 2 and k == 0: b.box("wood", xf * Transform3D(Basis(), Vector3(0, 1.6, f * W * 0.5)), Vector3(1.1, 2.2, 0.12), GREEN)
				else:
					window(b, xf, Vector3((i - 2) * L * 0.19, 2.0 + k * 3.1, f * W * 0.5), 0.95, 1.55, f)
					for q in [-1.0, 1.0]: b.box("wood", xf * Transform3D(Basis(), Vector3((i - 2) * L * 0.19 + q * 0.86, 2.0 + k * 3.1, f * (W * 0.5 + 0.03))), Vector3(0.42, 1.6, 0.06), GREEN)
	# porch
	for z in [W * 0.5 + 2.2]:
		b.box("wood", xf * Transform3D(Basis(), Vector3(0, 0.42, z - 1.1)), Vector3(L * 0.62, 0.16, 2.3), Color(0.55, 0.52, 0.47))
		b.box("wood", xf * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 3.35, z - 1.1)), Vector3(L * 0.66, 0.14, 2.7), ROOF)
		for i in 5: b.tube("paint", xf * Vector3((i - 2) * L * 0.148, 0.45, z - 0.15), xf * Vector3((i - 2) * L * 0.148, 3.2, z - 0.15), 0.09, 0.08, WHITE)
	# scaffold
	var x0 := L * 0.5 + 0.5
	for x in [x0, x0 + 1.2]:
		for i in 4: b.tube("metal", xf * Vector3(x, 0, -W * 0.5 + i * W / 3.0), xf * Vector3(x, 7.4, -W * 0.5 + i * W / 3.0), 0.03, 0.03, Color(0.75, 0.55, 0.15), 6)
		for y in [1.0, 2.2, 4.2, 5.4, 6.4]: b.tube("metal", xf * Vector3(x, y, -W * 0.5), xf * Vector3(x, y, W * 0.5), 0.025, 0.025, Color(0.75, 0.55, 0.15), 6)
	for y in [2.2, 4.4]: b.box("wood", xf * Transform3D(Basis(), Vector3(x0 + 0.6, y, 0)), Vector3(1.1, 0.06, W), Color(0.62, 0.50, 0.34))


func _greenhouse(b: MB, p: PackedVector2Array, y: float) -> void:
	b.prism("stone", p, y, y + 0.9, Color(0.70, 0.66, 0.58), false)
	b.prism("glass", p, y + 0.9, y + 2.8, WHITE, false)
	# long glass vaults over each wing
	for r in [[Vector2(-53, 65.5), 40.0, 14.0, PI / 2], [Vector2(-69, 51), 13.0, 11.0, 0.0]]:
		var xf := Transform3D(Basis(Vector3.UP, r[3]), Vector3(r[0].x, y + 2.8, r[0].y))
		var n := 8
		var pts := []
		for i in n + 1:
			var a := PI * i / n
			pts.append(Vector3(0, sin(a) * 2.6, -cos(a) * r[2] * 0.5))
		for i in n:
			var hx := Vector3(r[1] * 0.5, 0, 0)
			b.quad("glass", xf * (pts[i] - hx), xf * (pts[i] + hx), xf * (pts[i + 1] + hx), xf * (pts[i + 1] - hx), WHITE)
		var ribs := int(r[1] / 2.0)
		for k in ribs + 1:
			var x: float = -r[1] * 0.5 + r[1] * k / ribs
			b.path("paint", pts.map(func(q): return xf * (q + Vector3(x, 0, 0))), 0.035, WHITE, 4)
			for s in [0, n]: b.tube("paint", xf * (pts[s] + Vector3(x, -1.9, 0)), xf * (pts[s] + Vector3(x, 0, 0)), 0.035, 0.035, WHITE, 4)
	for i in 60:
		var q := Vector2(rng.randf_range(-58, -48), rng.randf_range(48, 84))
		b.lathe("cloth", Transform3D(Basis(), Vector3(q.x, y + 0.7, q.y)), [[0.0, 0.0], [0.4, 0.3], [0.45, 0.7], [0.0, 1.1]], Color(0.18, rng.randf_range(0.3, 0.45), 0.12), 6)


func _pavilion(b: MB, xf: Transform3D, s: Vector2) -> void:
	for x in range(-2, 3):
		for z in [-1.0, 1.0]:
			b.box("stone", xf * Transform3D(Basis(), Vector3(x * s.x * 0.23, 0.5, z * s.y * 0.42)), Vector3(0.6, 1.0, 0.6), Color(0.58, 0.50, 0.42))
			b.box("wood", xf * Transform3D(Basis(), Vector3(x * s.x * 0.23, 1.9, z * s.y * 0.42)), Vector3(0.24, 2.2, 0.24), Color(0.40, 0.28, 0.18))
	gable(b, xf, s.x, s.y, 3.0, s.y * 0.2, Color(0.30, 0.36, 0.28), Color(0.45, 0.33, 0.22), 0.8)
	for i in 3: _table(b, xf * Transform3D(Basis(Vector3.UP, PI / 2), Vector3((i - 1) * 4.5, 0.2, 0)))


func _table(b: MB, xf: Transform3D) -> void:
	var w := Color(0.50, 0.36, 0.24)
	for i in 4: b.box("wood", xf * Transform3D(Basis(), Vector3(0, 0.74, -0.3 + i * 0.2)), Vector3(1.9, 0.05, 0.18), w)
	for s in [-1.0, 1.0]:
		for i in 2: b.box("wood", xf * Transform3D(Basis(), Vector3(0, 0.44, s * (0.62 + i * 0.17))), Vector3(1.9, 0.05, 0.15), w)
		b.box("wood", xf * Transform3D(Basis(), Vector3(s * 0.68, 0.40, 0)), Vector3(0.08, 0.09, 1.6), w)
		for q in [-1.0, 1.0]: b.box("wood", xf * Transform3D(Basis(Vector3.RIGHT, q * 0.45), Vector3(s * 0.68, 0.36, q * 0.32)), Vector3(0.08, 0.82, 0.09), w)


func bench(b: MB, xf: Transform3D) -> void:
	var w := Color(0.21, 0.33, 0.25)
	for i in 4: b.box("wood", xf * Transform3D(Basis(), Vector3(0, 0.45, -0.17 + i * 0.12)), Vector3(1.7, 0.03, 0.095), w)
	for i in 3: b.box("wood", xf * Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(0, 0.58 + i * 0.13, -0.25 - i * 0.03)), Vector3(1.7, 0.10, 0.03), w)
	for s in [-0.72, 0.72]:
		b.path("metal", [xf * Vector3(s, 0, 0.22), xf * Vector3(s, 0.43, 0.2), xf * Vector3(s, 0.43, -0.2), xf * Vector3(s, 0.92, -0.33)], 0.022, Color(0.12, 0.12, 0.12), 5)
		b.tube("metal", xf * Vector3(s, 0, -0.28), xf * Vector3(s, 0.43, -0.2), 0.022, 0.022, Color(0.12, 0.12, 0.12), 5)
		b.path("metal", [xf * Vector3(s, 0.43, 0.2), xf * Vector3(s, 0.64, 0.18), xf * Vector3(s, 0.66, -0.22)], 0.018, Color(0.12, 0.12, 0.12), 5)


func _nearest_walk(p: Vector2) -> Vector2:
	var best := INF
	var r := p + Vector2(1, 0)
	for w in Game.data.walks:
		for i in w.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, Vector2(w[i][0], w[i][1]), Vector2(w[i + 1][0], w[i + 1][1]))
			var d := p.distance_squared_to(q)
			if d < best:
				best = d
				r = q
	return r


func _furniture() -> void:
	var cells := {}
	for f in Game.data.features:
		if f.type != "point": continue
		var p := Vector2(f.xz[0][0], f.xz[0][1]) if f.xz[0] is Array else Vector2(f.xz[0], f.xz[1])
		if p.x < -235 or p.x > 214 or absf(p.y) > 462: continue
		var b: MB = cells.get_or_add(Vector2i((p / 60.0).floor()), MB.new())
		var o := Game.at(p.x, p.y)
		if f.kind == "bench":
			var q := _nearest_walk(p)
			var d := (q - p)
			var dist := d.length()
			d = d.normalized() if dist > 0.05 else Vector2(1, 0)
			if dist < 1.9: p = q - d * 1.9
			o = Game.at(p.x, p.y)
			var xf := Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), o)
			bench(b, xf)
			bench_spots.append(xf)
			MB.solid(self, o + Vector3(0, 0.3, 0), Vector3(1.7, 0.6, 0.5), atan2(d.x, d.y))
		elif f.kind == "street_lamp":
			b.lathe("metal", Transform3D(Basis(), o), [[0.17, 0.0], [0.17, 0.15], [0.09, 0.35], [0.055, 0.5], [0.045, 3.3], [0.10, 3.36], [0.10, 3.42]], Color(0.11, 0.17, 0.13), 8)
			b.lathe("gloss", Transform3D(Basis(), o + Vector3(0, 3.42, 0)), [[0.08, 0.0], [0.17, 0.12], [0.19, 0.25], [0.13, 0.42], [0.0, 0.50]], Color(0.95, 0.94, 0.88), 10)
			MB.solid(self, o + Vector3(0, 1.5, 0), Vector3(0.2, 3, 0.2))
		elif f.kind == "drinking_water":
			b.lathe("stone", Transform3D(Basis(), o), [[0.26, 0.0], [0.20, 0.1], [0.17, 0.75], [0.27, 0.85], [0.27, 0.93], [0.20, 0.90], [0.0, 0.86]], Color(0.70, 0.67, 0.60), 10)
			b.tube("metal", o + Vector3(0, 0.88, 0.1), o + Vector3(0, 0.99, 0.02), 0.012, 0.012, Color(0.8, 0.8, 0.8), 5)
	# painted steel-drum trash cans, everywhere in city parks then
	for i in range(0, bench_spots.size(), 3):
		var o := bench_spots[i] * Vector3(1.35, 0, 0)
		o.y = Game.h(o.x, o.z)
		var b: MB = cells.get_or_add(Vector2i((Vector2(o.x, o.z) / 60.0).floor()), MB.new())
		b.lathe("paint", Transform3D(Basis(), o), [[0.28, 0.0], [0.28, 0.28], [0.295, 0.30], [0.28, 0.32], [0.28, 0.58], [0.295, 0.60], [0.28, 0.62], [0.28, 0.88], [0.25, 0.88], [0.25, 0.6, Color(0.05, 0.05, 0.05)], [0.0, 0.6]], Color(0.16, 0.30, 0.22), 14)
	for c in cells: cells[c].node(self, Vector3.ZERO, false, 150.0)


func _fences() -> void:
	for f in Game.data.features:
		if f.kind != "fence": continue
		var p := Game.pts(f.xz)
		if p.size() < 2: continue
		var zoo: bool = f.type == "polygon" and f.name == "Tracy Aviary"
		if not zoo and Geometry2D.is_point_in_polygon(p[0], _zoo()): continue
		var hh := 2.4 if zoo else 3.0
		var b := MB.new()
		var n := p.size() if f.type == "polygon" else p.size() - 1
		var body := StaticBody3D.new()
		for i in n:
			var a := p[i]
			var q := p[(i + 1) % p.size()]
			var L := a.distance_to(q)
			var k := maxi(1, int(L / 3.0))
			for j in k:
				var u := a.lerp(q, float(j) / k)
				var v := a.lerp(q, float(j + 1) / k)
				var U := Game.at(u.x, u.y)
				var V := Game.at(v.x, v.y)
				b.tube("metal", U, U + Vector3(0, hh, 0), 0.03, 0.03, Color(0.45, 0.47, 0.46), 5, false)
				b.tube("metal", U + Vector3(0, hh, 0), V + Vector3(0, hh, 0), 0.022, 0.022, Color(0.45, 0.47, 0.46), 4, false)
				b.quad("wire", U + Vector3(0, hh, 0), V + Vector3(0, hh, 0), V, U, WHITE, Vector2(L / k * 9.0, hh * 9.0))
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(L, 6, 0.15)
			cs.shape = bs
			var m := (a + q) * 0.5
			cs.position = Game.at(m.x, m.y, 1.5)
			cs.rotation.y = -(q - a).angle()
			body.add_child(cs)
		add_child(body)
		b.node(self, Vector3.ZERO, false, 130.0, zoo)


func _zoo() -> PackedVector2Array:
	for f in Game.data.features:
		if f.kind == "zoo": return Game.pts(f.xz)
	return PackedVector2Array()


func _courts() -> void:
	var b := MB.new()
	for f in Game.data.features:
		if f.kind != "pitch": continue
		var p := Game.pts(f.xz)
		var o := obb(p)
		var y := Game.h(o.c.x, o.c.y)
		var xf := Transform3D(Basis(Vector3.UP, o.yaw), Vector3(o.c.x, y + 0.02, o.c.y))
		var W := Color(0.92, 0.92, 0.88)
		var line := func(x0: float, z0: float, x1: float, z1: float) -> void:
			var c := Vector3((x0 + x1) * 0.5, 0, (z0 + z1) * 0.5)
			var wp: Vector3 = xf * c
			c.y = Game.h(wp.x, wp.z) - y + 0.0
			b.box("paint", xf * Transform3D(Basis(), c), Vector3(absf(x1 - x0) + 0.05, 0.012, absf(z1 - z0) + 0.05), W)
		if o.c.x < -110.0:
			for s in [-1.0, 1.0]:
				line.call(-11.9, s * 5.48, 11.9, s * 5.48)
				line.call(-11.9, s * 4.11, 11.9, s * 4.11)
				line.call(s * 11.9, -5.48, s * 11.9, 5.48)
				line.call(s * 6.4, -4.11, s * 6.4, 4.11)
				b.tube("metal", xf * Vector3(0, 0, s * 6.4), xf * Vector3(0, 1.07, s * 6.4), 0.05, 0.05, GREEN, 6)
			line.call(-6.4, 0, 6.4, 0)
			b.quad("wire", xf * Vector3(0, 0.95, -6.4), xf * Vector3(0, 0.95, 6.4), xf * Vector3(0, 0.05, 6.4), xf * Vector3(0, 0.05, -6.4), WHITE, Vector2(130, 9))
			b.box("cloth", xf * Transform3D(Basis(), Vector3(0, 0.96, 0)), Vector3(0.03, 0.09, 12.8), W)
		elif o.c.y < -300:
			for s in [-1.0, 1.0]: b.tube("metal", xf * Vector3(0, 0, s * 4.8), xf * Vector3(0, 2.5, s * 4.8), 0.05, 0.05, Color(0.5, 0.5, 0.5), 6)
			b.quad("wire", xf * Vector3(0, 2.43, -4.8), xf * Vector3(0, 2.43, 4.8), xf * Vector3(0, 1.45, 4.8), xf * Vector3(0, 1.45, -4.8), WHITE, Vector2(60, 6))
			b.box("cloth", xf * Transform3D(Basis(), Vector3(0, 2.43, 0)), Vector3(0.03, 0.08, 9.6), W)
		else:
			var hx: float = o.s.x * 0.5 - 1.0
			for s in [-1.0, 1.0]:
				line.call(-hx, s * (o.s.y * 0.5 - 0.8), hx, s * (o.s.y * 0.5 - 0.8))
				line.call(s * hx, -(o.s.y * 0.5 - 0.8), s * hx, o.s.y * 0.5 - 0.8)
				b.tube("metal", xf * Vector3(s * (hx + 0.4), 0, 0), xf * Vector3(s * (hx + 0.4), 3.3, 0), 0.08, 0.08, Color(0.45, 0.46, 0.46), 8)
				b.box("paint", xf * Transform3D(Basis(), Vector3(s * (hx - 0.5), 3.4, 0)), Vector3(0.06, 1.05, 1.75), WHITE)
				b.tube("metal", xf * Vector3(s * (hx + 0.4), 3.2, 0), xf * Vector3(s * (hx - 0.5), 3.2, 0), 0.05, 0.05, Color(0.45, 0.46, 0.46), 6)
				var ring := []
				for i in 13: ring.append(xf * Vector3(s * (hx - 0.78) + cos(TAU * i / 12) * 0.23, 3.05, sin(TAU * i / 12) * 0.23))
				b.path("metal", ring, 0.012, Color(0.85, 0.35, 0.12), 5)
			line.call(0, -(o.s.y * 0.5 - 0.8), 0, o.s.y * 0.5 - 0.8)
	b.node(self, Vector3.ZERO, false, 220.0)


func _pool() -> void:
	for f in Game.data.features:
		if f.kind != "swimming_pool": continue
		var p := Game.pts(f.xz)
		var y := 1e9
		for q in p: y = minf(y, Game.h(q.x, q.y))
		y = maxf(y, Game.h((p[0].x + p[2].x) * 0.5, (p[0].y + p[2].y) * 0.5)) + 0.16
		var b := MB.new()
		var o: Array = Geometry2D.offset_polygon(p, 0.4)
		b.prism("stone", o[0], y - 0.8, y - 0.02, Color(0.80, 0.78, 0.72), true)
		b.node(self)
		var w := MB.new()
		w.flat("glass", p, y, Color.WHITE)
		var pm := ShaderMaterial.new()
		pm.shader = load("res://shaders/pool.gdshader")
		pm.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"))
		w.node(self, Vector3.ZERO, false, 0.0, false).material_override = pm


func _fountain() -> void:
	# Seven Canyons Fountain (1993). Shut off in 2000 after a failed water test: dry stone, seven creek beds, a tired sign.
	var b := MB.new()
	var rocks := (load("res://assets/props/rocks.glb") as PackedScene).instantiate()
	var x0 := -2.5
	var hill := Color(0.66, 0.60, 0.50)
	for i in 7:
		var z := 30.0 + i * 9.6
		var bed := []
		for k in 9:
			var t := k / 8.0
			var x := 1.2 - t * 6.4
			var zz := z + sin(t * 5.0 + i) * 1.0 + t * 1.5
			bed.append(Game.at(x, zz, 0.03 + (1.0 - t) * 0.42))
		for k in 8:
			var a: Vector3 = bed[k]
			var c: Vector3 = bed[k + 1]
			var s := Vector3(0, 0, 0.45)
			b.quad("stone", a - s, c - s, c + s, a + s, Color(0.42, 0.44, 0.42))
			for q in [-1.0, 1.0]:
				var r: Vector3 = s * 1.9 * q
				if q > 0: b.quad("stone", a + s, c + s, Game.at(c.x, c.z + r.z, 0.02), Game.at(a.x, a.z + r.z, 0.02), hill)
				else: b.quad("stone", c - s, a - s, Game.at(a.x, a.z + r.z, 0.02), Game.at(c.x, c.z + r.z, 0.02), hill)
		for k in 9:
			var mi := MeshInstance3D.new()
			mi.mesh = (rocks.get_child(rng.randi() % 4) as MeshInstance3D).mesh
			var s := rng.randf_range(0.5, 1.5) * (1.4 if k < 3 else 0.7)
			var px := (1.6 if k < 3 else rng.randf_range(-5.0, 1.0))
			var pz := z + rng.randf_range(1.6, 3.6) * (1 if rng.randf() < 0.5 else -1) if k >= 3 else z + (k - 1) * 1.6
			mi.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.75, s)), Game.at(px, pz, 0.12 * s))
			mi.material_override = _vc_mat()
			mi.visibility_range_end = 120
			add_child(mi)
	rocks.free()
	# Great Salt Lake basin at the west side, empty but for leaves
	b.lathe("stone", Transform3D(Basis().scaled(Vector3(0.75, 1, 1.6)), Game.at(-4.2, 61, 0)), [[3.0, 0.0], [3.0, 0.4], [2.6, 0.4], [2.5, 0.08, Color(0.5, 0.52, 0.5)], [0.0, 0.05, Color(0.5, 0.52, 0.5)]], Color(0.70, 0.65, 0.55), 26)
	b.b("wood", Game.at(-6.8, 47, 0.6), Vector3(0.06, 1.2, 0.06), Color(0.5, 0.4, 0.3))
	b.b("paint", Game.at(-6.8, 47, 1.2), Vector3(0.04, 0.5, 0.8), WHITE)
	b.node(self, Vector3.ZERO, true)
	var l := Label3D.new()
	l.text = "FOUNTAIN\nCLOSED"
	l.font_size = 40
	l.pixel_size = 0.0036
	l.modulate = Color(0.5, 0.08, 0.06)
	l.outline_size = 0
	l.position = Game.at(-6.83, 47, 1.2)
	l.rotation.y = -PI / 2
	l.visibility_range_end = 40
	add_child(l)


static var _vc: StandardMaterial3D
static func _vc_mat() -> StandardMaterial3D:
	if _vc == null:
		_vc = StandardMaterial3D.new()
		_vc.vertex_color_use_as_albedo = true
		_vc.roughness = 0.95
	return _vc


func _gate() -> void:
	var b := MB.new()
	for x in [-10.5, -6.0, 9.5, 14.0]:
		var o := Game.at(x, -459, 0)
		var big: bool = x in [-6.0, 9.5]
		var hh := 3.4 if big else 2.2
		b.b("stone", o + Vector3(0, hh * 0.5, 0), Vector3(1.1, hh, 1.1), Color(0.70, 0.55, 0.42))
		b.b("stone", o + Vector3(0, 0.25, 0), Vector3(1.4, 0.5, 1.4), Color(0.62, 0.50, 0.40))
		b.b("stone", o + Vector3(0, hh + 0.12, 0), Vector3(1.45, 0.24, 1.45), Color(0.76, 0.68, 0.56))
		if big: b.lathe("gloss", Transform3D(Basis(), o + Vector3(0, hh + 0.24, 0)), [[0.12, 0.0], [0.30, 0.25], [0.30, 0.45], [0.0, 0.75]], Color(0.95, 0.93, 0.84), 12)
	for s in [[-16.0, -10.5], [14.0, 20.0]]:
		for x in range(int(s[0]), int(s[1]) + 1): b.tube("metal", Game.at(x, -459), Game.at(x, -459, 1.7), 0.02, 0.02, Color(0.08, 0.08, 0.08), 4)
		b.tube("metal", Game.at(s[0], -459, 1.6), Game.at(s[1], -459, 1.6), 0.025, 0.025, Color(0.08, 0.08, 0.08), 4)
	b.node(self, Vector3.ZERO, true)
	var l := Label3D.new()
	l.text = "LIBERTY PARK"
	l.font_size = 72
	l.pixel_size = 0.004
	l.modulate = Color(0.25, 0.18, 0.12)
	l.outline_size = 0
	l.position = Game.at(9.5, -459.56, 2.2)
	l.rotation.y = PI
	l.pixel_size = 0.0021
	add_child(l)


## The stop on 500 East. The fine print matters.
func _bus_stop() -> void:
	var x := -233.4
	var z := -126.4
	var b := MB.new()
	var o := Game.at(x, z)
	b.tube("metal", o, o + Vector3(0, 2.75, 0), 0.03, 0.03, Color(0.45, 0.46, 0.46), 8)
	b.b("paint", o + Vector3(0, 2.35, 0.26), Vector3(0.03, 0.62, 0.46), Color(0.12, 0.25, 0.50))
	b.b("paint", o + Vector3(0, 1.62, 0.26), Vector3(0.03, 0.60, 0.46), WHITE)
	b.node(self)
	MB.solid(self, o + Vector3(0, 1.3, 0), Vector3(0.12, 2.6, 0.12))
	for s in [["BUS", 96, 2.35, WHITE], ["FARE $1.00\nMON - SAT\n\nNO SUNDAY\nSERVICE", 34, 1.62, Color(0.10, 0.12, 0.20)]]:
		for side in [1.0, -1.0]:
			var l := Label3D.new()
			l.text = s[0]
			l.font = load("res://assets/fonts/barlow-600.woff2")
			l.font_size = s[1]
			l.pixel_size = 0.0021
			l.modulate = s[3]
			l.outline_size = 0
			l.position = o + Vector3(0.022 * side, s[2], 0.26)
			l.rotation.y = PI / 2 * side
			l.visibility_range_end = 60
			add_child(l)
	var spot := Node3D.new()
	spot.position = o
	add_child(spot)
	Game.add_interact(spot, Vector3(0, 1.3, 0), 2.6, "Read the bus sign", func(): Quests.all[0].read_sign())


func _playground() -> void:
	var b := MB.new()
	var c := Vector2(148, -312)
	var red := Color(0.72, 0.16, 0.12)
	var blue := Color(0.12, 0.28, 0.58)
	var o := Game.at(c.x, c.y)
	for x in [-3.5, 3.5]:
		for s in [-1.0, 1.0]: b.tube("metal", o + Vector3(x, 0, s * 1.4), o + Vector3(x, 2.7, 0), 0.05, 0.05, red)
	b.tube("metal", o + Vector3(-3.5, 2.7, 0), o + Vector3(3.5, 2.7, 0), 0.05, 0.05, red)
	for i in 4:
		var x := -2.6 + i * 1.7
		for s in [-0.24, 0.24]: b.tube("metal", o + Vector3(x + s, 2.7, 0), o + Vector3(x + s, 0.5, 0), 0.008, 0.008, Color(0.5, 0.5, 0.5), 4, false)
		b.b("gloss", o + Vector3(x, 0.48, 0), Vector3(0.52, 0.03, 0.2), Color(0.08, 0.08, 0.08))
	var q := o + Vector3(-1, 0, 6)
	for x in [-0.6, 0.6]:
		for z in [-0.6, 0.6]: b.tube("metal", q + Vector3(x, 0, z), q + Vector3(x, 2.6, z), 0.05, 0.05, blue)
	b.b("paint", q + Vector3(0, 1.7, 0), Vector3(1.3, 0.08, 1.3), blue)
	b.box("metal", Transform3D(Basis(Vector3.BACK, -0.62), q + Vector3(1.95, 0.95, 0)), Vector3(2.9, 0.04, 0.55), Color(0.72, 0.73, 0.74))
	for i in 7: b.tube("metal", q + Vector3(-0.65 - 0.06 * (6 - i), 0.25 * i, -0.25), q + Vector3(-0.65 - 0.06 * (6 - i), 0.25 * i, 0.25), 0.02, 0.02, red, 5)
	b.node(self, Vector3.ZERO, true, 180.0)


func _picnic() -> void:
	var b := MB.new()
	for p in [Vector2(-60, -300), Vector2(-48, -312), Vector2(52, -300), Vector2(66, -312), Vector2(-120, -210), Vector2(-40, -190), Vector2(98, -250), Vector2(150, 40), Vector2(172, 74), Vector2(-30, -350)]:
		_table(b, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Game.at(p.x, p.y)))
	for p in [Vector2(-54, -306), Vector2(60, -305), Vector2(101, -244)]:
		var o := Game.at(p.x, p.y)
		b.tube("metal", o, o + Vector3(0, 0.8, 0), 0.05, 0.05, Color(0.15, 0.13, 0.12))
		b.b("metal", o + Vector3(0, 0.9, 0), Vector3(0.6, 0.22, 0.45), Color(0.13, 0.11, 0.10))
	b.node(self, Vector3.ZERO, true, 160.0)


func _bushes() -> void:
	var m: Mesh = get_parent().get_node("World").bush_mesh()
	var list := []
	for f in Game.data.features:
		if f.kind != "garden": continue
		var p := Game.pts(f.xz)
		var c := Vector2.ZERO
		for q in p: c += q / p.size()
		if Geometry2D.is_point_in_polygon(c, _zoo()): continue
		var bb := Rect2(p[0], Vector2.ZERO)
		for q in p: bb = bb.expand(q)
		for i in int(clampf(bb.get_area() / 3.0, 2, 26)):
			var q := bb.position + Vector2(rng.randf(), rng.randf()) * bb.size
			if Geometry2D.is_point_in_polygon(q, p): list.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.45, 0.9)), Game.at(q.x, q.y, -0.05)))
	# screen planting along the aviary fence
	var z := _zoo()
	for i in z.size():
		var a := z[i]
		var c := z[(i + 1) % z.size()]
		for k in int(a.distance_to(c) / 2.6):
			if rng.randf() < 0.65:
				var q := a.lerp(c, rng.randf()) - (c - a).orthogonal().normalized() * rng.randf_range(1.0, 1.8) * (1.0 if Geometry2D.is_polygon_clockwise(z) else -1.0) * -1.0
				list.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(1.0, 1.8), 1) * rng.randf_range(0.9, 1.4)), Game.at(q.x, q.y, -0.05)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = list.size()
	for i in list.size(): mm.set_instance_transform(i, list[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	add_child(mi)


func _houses() -> void:
	# the bungalows around the park, from real footprints, seen through the trees
	var b := MB.new()
	var walls := [Color(0.56, 0.32, 0.24), Color(0.80, 0.74, 0.62), Color(0.63, 0.43, 0.32), Color(0.72, 0.72, 0.68), Color(0.48, 0.30, 0.24)]
	for t in Game.data.houses:
		if t[2] * t[3] < 35: continue
		var L: float = maxf(t[2], t[3])
		var W: float = minf(t[2], t[3])
		var yaw: float = -t[4] + (0.0 if t[2] >= t[3] else PI / 2)
		var hh := 3.4 if L * W < 260 else 6.5
		var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(t[0], Game.h(t[0], t[1]) - 0.4 if absf(t[0]) < 235 else 4.0 + t[0] * 0.012, t[1]))
		var col: Color = walls[rng.randi() % walls.size()]
		b.box("stone", xf * Transform3D(Basis(), Vector3(0, hh * 0.5, 0)), Vector3(L, hh, W), col)
		gable(b, xf, L, W, hh, minf(W * 0.32, 3.6), [ROOF, Color(0.28, 0.28, 0.29), Color(0.40, 0.30, 0.24)][rng.randi() % 3], col.lightened(0.15))
		for s in [-1.0, 1.0]:
			for i in 2: b.box("gloss", xf * Transform3D(Basis(), Vector3(s * L * 0.5, 1.9, (i - 0.5) * W * 0.5)), Vector3(0.1, 1.2, 1.3), Color(0.12, 0.14, 0.16))
	b.node(self, Vector3.ZERO, false, 0.0, false)
