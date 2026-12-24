class_name Traffic
extends Node3D
## Cars. The main streets carry moving traffic that keeps its distance, obeys the lights and stops for
## people; everything else has cars parked along it. No real makes, just the shapes everybody drove.

const PAINT := [Color(0.72, 0.70, 0.64), Color(0.40, 0.42, 0.44), Color(0.10, 0.22, 0.17), Color(0.45, 0.07, 0.08), Color(0.10, 0.14, 0.30), Color(0.86, 0.86, 0.84), Color(0.06, 0.06, 0.07), Color(0.52, 0.45, 0.32)]
## length, width, bonnet height, roof height, how far the cabin starts and ends (from the nose), pickup bed
const KINDS := {
	"sedan": [4.7, 1.76, 0.92, 1.42, [1.35, 2.05, 3.35, 4.05]],
	"wagon": [4.7, 1.72, 0.94, 1.48, [1.35, 2.05, 4.30, 4.62]],
	"hatch": [4.0, 1.66, 0.92, 1.42, [1.10, 1.75, 3.30, 3.90]],
	"van": [4.8, 1.88, 1.02, 1.74, [0.95, 1.95, 4.45, 4.74]],
	"suv": [4.6, 1.82, 1.12, 1.80, [1.30, 1.85, 4.25, 4.54]],
	"pickup": [5.2, 1.86, 1.08, 1.76, [1.55, 2.10, 3.15, 3.35]],
}
const NAMES := ["sedan", "wagon", "hatch", "van", "suv", "pickup", "sedan", "van", "wagon"]
const CYCLE := 48.0
const COUNT := [44, 72, 96]
## Cars live within this far of you, up and down each street, so a few dozen can fill the whole neighborhood.
const REACH := [270.0, 360.0, 440.0]
## street, sideways offsets of its lanes (first direction, then the other), speed
const LANES := [
	["700 East S", [1.0, [-3.5, 0.0, 3.5]], 17.0], ["700 East N", [-1.0, [-3.5, 0.0, 3.5]], 17.0],
	["500 East", [0.0, [1.75, 5.0]], 13.0], ["400 East", [0.0, [1.75, 5.0]], 13.0], ["800 East", [0.0, [2.0]], 11.0],
	["900 South", [0.0, [1.75, 5.2]], 13.5], ["1300 South", [0.0, [1.75, 5.2]], 13.5], ["800 South", [0.0, [1.75, 5.2]], 13.5],
]


class Lane:
	var pts: PackedVector2Array
	var at: PackedFloat32Array      # distance along the lane of each point
	var len_ := 0.0
	var stops := []                 # [distance of the stop line, runs north-south]
	var cars := []                  # front to back
	var lo := 0.0                   # the stretch in use, moving along with the player
	var hi := 0.0
	var speed := 13.0

	func nearest(p: Vector2) -> float:
		var best := 0.0
		var bd := 1e18
		for i in pts.size() - 1:
			var q := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
			var d := q.distance_squared_to(p)
			if d < bd:
				bd = d
				best = at[i] + pts[i].distance_to(q)
		return best

	func pos(s: float) -> Vector2:
		var i := 0
		while i < at.size() - 2 and at[i + 1] < s: i += 1
		return pts[i].lerp(pts[i + 1], clampf((s - at[i]) / (at[i + 1] - at[i]), 0.0, 1.0))


class Car:
	var lane: Lane
	var s := 0.0
	var v := 0.0
	var want := 13.0
	var half := 2.4
	var node: Node3D
	var body: AnimatableBody3D
	var snd: AudioStreamPlayer3D
	var honk := 0.0
	var yaw := 0.0

var lanes: Array[Lane] = []
var cars: Array[Car] = []
var clock := 0.0
var rng := RandomNumberGenerator.new()
var _meshes := {}
var _heads := []      # [north-south?, [red, yellow, green]]
var _lamp := {}
var _shown := -1


func build() -> void:
	rng.seed = 2000
	_make_lanes()
	_parked()
	_signals()
	var total: int = COUNT[Game.quality]
	for l in lanes: _window(l, Vector2(9, 90))
	for i in total: _spawn(i)


# ---------------------------------------------------------------- shapes

func car_mesh(kind: String, paint: int) -> ArrayMesh:
	var key := "%s%d" % [kind, paint]
	if _meshes.has(key): return _meshes[key]
	var k: Array = KINDS[kind]
	var col: Color = PAINT[paint]
	var b := MB.new()
	var L: float = k[0]
	var hw: float = k[1] * 0.5
	var c: Array = k[4]
	var hood: float = k[2]
	var top: float = k[3]
	var z := func(d: float) -> float: return L * 0.5 - d
	# side view, nose first: [distance from the nose, height, half width]
	var low := 0.30
	var belt := hood + 0.03
	var body := [[0.0, 0.62, hw * 0.86], [0.10, hood - 0.14, hw * 0.92], [0.45, hood - 0.05, hw * 0.97], [c[0], hood, hw], [L - 0.75, belt, hw], [L - 0.12, belt - 0.05, hw * 0.95], [L, 0.66, hw * 0.88]]
	if kind == "pickup": body = [[0.0, 0.66, hw * 0.88], [0.10, hood - 0.12, hw * 0.94], [0.45, hood - 0.04, hw * 0.98], [c[0], hood, hw], [c[3], belt, hw], [L - 0.05, belt, hw], [L, 0.70, hw * 0.97]]
	for i in body.size() - 1:
		var p: Array = body[i]
		var q: Array = body[i + 1]
		var a := Vector3(-p[2], p[1], z.call(p[0]))
		var e := Vector3(p[2], p[1], z.call(p[0]))
		var f := Vector3(q[2], q[1], z.call(q[0]))
		var g := Vector3(-q[2], q[1], z.call(q[0]))
		b.quad("gloss", g, f, e, a, col)
		b.quad("gloss", f, Vector3(q[2], low, f.z), Vector3(p[2], low, e.z), e, col)
		b.quad("gloss", a, Vector3(-p[2], low, a.z), Vector3(-q[2], low, g.z), g, col)
	for e in [[body[0], 1.0], [body[-1], -1.0]]:
		var w: float = e[0][2]
		var zz: float = z.call(e[0][0])
		if e[1] > 0: b.quad("gloss", Vector3(-w, e[0][1], zz), Vector3(w, e[0][1], zz), Vector3(w, low, zz), Vector3(-w, low, zz), col)
		else: b.quad("gloss", Vector3(w, e[0][1], zz), Vector3(-w, e[0][1], zz), Vector3(-w, low, zz), Vector3(w, low, zz), col)
	# cabin: glass all round, painted roof and pillars
	var rw := hw * 0.80
	var gl := Color(0.07, 0.09, 0.10)
	var P := [Vector3(hw * 0.95, belt, z.call(c[0])), Vector3(rw, top, z.call(c[1])), Vector3(rw, top, z.call(c[2])), Vector3(hw * 0.95, belt, z.call(c[3]))]
	var m := func(v: Vector3) -> Vector3: return Vector3(-v.x, v.y, v.z)
	b.quad("gloss", P[1], P[2], P[3], P[0], gl)
	b.quad("gloss", m.call(P[2]), m.call(P[1]), m.call(P[0]), m.call(P[3]), gl)
	b.quad("gloss", m.call(P[1]), P[1], P[0], m.call(P[0]), gl)
	b.quad("gloss", P[2], m.call(P[2]), m.call(P[3]), P[3], gl)
	b.box("gloss", Transform3D(Basis(), Vector3(0, top + 0.01, (P[1].z + P[2].z) * 0.5)), Vector3(rw * 2 + 0.04, 0.06, P[1].z - P[2].z + 0.06), col)
	for q in P.size() / 2:
		for s in [1.0, -1.0]:
			var lo: Vector3 = P[0 if q == 0 else 3]
			var up: Vector3 = P[1 if q == 0 else 2]
			b.tube("gloss", Vector3(lo.x * s, lo.y, lo.z), Vector3(up.x * s, up.y, up.z), 0.045, 0.04, col, 5, false)
	for t in ([0.5] if kind in ["sedan", "hatch", "pickup"] else [0.36, 0.70]):
		for s in [1.0, -1.0]:
			var lo: Vector3 = P[0].lerp(P[3], t)
			var up: Vector3 = P[1].lerp(P[2], t)
			b.tube("gloss", Vector3(lo.x * s, lo.y, lo.z), Vector3(up.x * s, up.y, up.z), 0.05, 0.045, col, 5, false)
	# bumpers, lamps, plates, mirrors, sills
	var trim := Color(0.09, 0.09, 0.095) if paint % 3 == 0 else col * 0.92
	b.b("paint", Vector3(0, 0.48, L * 0.5 - 0.02), Vector3(hw * 1.86, 0.24, 0.20), trim)
	b.b("paint", Vector3(0, 0.50, -L * 0.5 + 0.02), Vector3(hw * 1.88, 0.24, 0.20), trim)
	b.b("paint", Vector3(0, hood - 0.27, L * 0.5 + 0.005), Vector3(hw * 0.86, 0.14, 0.06), Color(0.05, 0.05, 0.05))
	for s in [1.0, -1.0]:
		b.b("gloss", Vector3(s * hw * 0.66, hood - 0.26, L * 0.5 - 0.005), Vector3(0.36, 0.17, 0.10), Color(0.86, 0.86, 0.80))
		b.b("gloss", Vector3(s * hw * 0.90, hood - 0.26, L * 0.5 - 0.08), Vector3(0.10, 0.15, 0.20), Color(0.85, 0.42, 0.08))
		b.b("gloss", Vector3(s * hw * 0.74, hood - 0.20, -L * 0.5 + 0.01), Vector3(0.32, 0.20, 0.10), Color(0.50, 0.03, 0.03))
		b.b("gloss", Vector3(s * (hw + 0.09), belt + 0.09, z.call(c[0] + 0.45)), Vector3(0.17, 0.13, 0.09), trim)
		b.b("paint", Vector3(s * (hw + 0.006), 0.36, 0), Vector3(0.02, 0.10, L * 0.55), Color(0.10, 0.10, 0.10))
		b.b("gloss", Vector3(s * (hw + 0.004), belt - 0.13, -0.25), Vector3(0.02, 0.03, 0.17), trim * 0.7)
	b.b("paint", Vector3(0, 0.62, -L * 0.5 - 0.055), Vector3(0.31, 0.155, 0.01), Color(0.90, 0.90, 0.86))
	b.b("paint", Vector3(0, 0.48, L * 0.5 + 0.085), Vector3(0.31, 0.155, 0.01), Color(0.90, 0.90, 0.86))
	if kind == "pickup":
		b.b("paint", Vector3(0, belt + 0.005, (P[3].z - L * 0.5) * 0.5 + 0.0), Vector3(hw * 1.74, 0.02, P[3].z + L * 0.5 - 0.2), Color(0.06, 0.06, 0.06))
	if kind in ["wagon", "suv", "van"]:
		for s in [1.0, -1.0]: b.b("paint", Vector3(s * rw * 0.86, top + 0.09, (P[1].z + P[2].z) * 0.5), Vector3(0.04, 0.04, (P[1].z - P[2].z) * 0.8), Color(0.08, 0.08, 0.08))
	# wheels in dark arches
	for x in [1.0, -1.0]:
		for d in [0.82, L - 0.92]:
			var o := Vector3(x * (hw - 0.10), 0.32, z.call(d))
			var side := Vector3(x, 0, 0)
			b.tube("cloth", o - side * 0.10, o + side * 0.115, 0.40, 0.40, Color(0.02, 0.02, 0.02), 14)
			b.tube("paint", o - side * 0.08, o + side * 0.135, 0.32, 0.32, Color(0.045, 0.045, 0.045), 16)
			b.tube("metal", o, o + side * 0.145, 0.205, 0.19, Color(0.62, 0.63, 0.64), 12)
			for i in 5:
				var a := TAU * i / 5
				b.b("paint", o + side * 0.146 + Vector3(0, sin(a), cos(a)) * 0.13, Vector3(0.006, 0.05, 0.05), Color(0.08, 0.08, 0.08))
	b.b("cloth", Vector3(0, 0.27, 0), Vector3(hw * 1.8, 0.12, L * 0.9), Color(0.03, 0.03, 0.03))
	_meshes[key] = b.mesh()
	return _meshes[key]


func _pick() -> Array:
	return [NAMES[rng.randi() % NAMES.size()], rng.randi() % PAINT.size()]


## A parked car. Returns its node.
func park(x: float, z: float, yaw: float, kind := "", paint := -1) -> Node3D:
	var p := _pick()
	if kind != "": p[0] = kind
	if paint >= 0: p[1] = paint
	var mi := MeshInstance3D.new()
	mi.mesh = car_mesh(p[0], p[1])
	# sit on the slope of the street
	var f := Vector2(sin(yaw), cos(yaw)) * 1.4
	var up := Vector3(0, Game.h(x + f.x, z + f.y) - Game.h(x - f.x, z - f.y), 2.8).normalized()
	mi.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -asin(up.y)), Game.at(x, z, 0.005))
	mi.visibility_range_end = [150.0, 260.0, 420.0][Game.quality]
	add_child(mi)
	var k: Array = KINDS[p[0]]
	MB.solid(self, mi.position + Vector3(0, k[2] * 0.5 + 0.1, 0), Vector3(k[1], k[2] + 0.2, k[0]), yaw)
	return mi


func _parked() -> void:
	for q in Game.town.parked: park(q[0], q[1], q[2])


# ---------------------------------------------------------------- lights

func _signals() -> void:
	for k in [["r", Color(1.0, 0.10, 0.05)], ["y", Color(1.0, 0.62, 0.05)], ["g", Color(0.10, 0.95, 0.45)], ["off", Color(0.07, 0.07, 0.07)]]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = k[1]
		_lamp[k[0]] = m
	var disc := SphereMesh.new()
	disc.radius = 0.11
	disc.height = 0.10
	disc.radial_segments = 12
	disc.rings = 4
	var grey := Color(0.55, 0.56, 0.56)
	for c in Game.town.cross:
		if not (Town.HALF.has(c[0]) and Town.HALF.has(c[1])) or absf(c[2]) > 515: continue
		var hx: float = Town.HALF[c[0]]
		var hz: float = Town.HALF[c[1]]
		var o := Vector2(c[2], c[3])
		if c[0] == "700 East":
			o.x = 239.5 if c[3] < -600 else (236.0 if c[3] < 0 else 229.5)
			if c[3] < 0: hx += 2.0
		var b := MB.new()
		# one mast on the far side for each way in: [heading, corner post, arm direction]
		for q in [[Vector2(0, 1), Vector2(-hx, hz), Vector2(1, 0)], [Vector2(0, -1), Vector2(hx, -hz), Vector2(-1, 0)], [Vector2(1, 0), Vector2(hx, hz), Vector2(0, -1)], [Vector2(-1, 0), Vector2(-hx, -hz), Vector2(0, 1)]]:
			var head: Vector2 = q[0]
			var post: Vector2 = o + q[1] + (q[1] as Vector2).sign() * 1.7
			var arm: Vector2 = q[2]
			var reach := (hx if head.x == 0.0 else hz) * 0.95 + 1.7
			var base := Game.at(post.x, post.y)
			b.tube("metal", base, base + Vector3(0, 6.1, 0), 0.12, 0.10, grey, 9)
			b.tube("metal", base + Vector3(0, 5.9, 0), base + Vector3(arm.x * reach, 6.2, arm.y * reach), 0.09, 0.06, grey, 7)
			MB.solid(self, base + Vector3(0, 1.5, 0), Vector3(0.26, 3.0, 0.26))
			for d in [reach * 0.55, reach - 0.2, -0.0]:
				var hy := 5.45 if d > 0.0 else 3.2
				var at := base + Vector3(arm.x * d, hy, arm.y * d) - Vector3(head.x, 0, head.y) * 0.22
				b.box("paint", Transform3D(Basis(Vector3.UP, atan2(head.x, head.y)), at), Vector3(0.34, 1.05, 0.22), Color(0.62, 0.46, 0.06))
				var lamps := []
				for i in 3:
					var l := MeshInstance3D.new()
					l.mesh = disc
					l.material_override = _lamp.off
					l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					l.position = at + Vector3(0, 0.33 - 0.33 * i, 0) - Vector3(head.x, 0, head.y) * 0.12
					l.rotation = Vector3(PI / 2, atan2(head.x, head.y), 0)
					l.visibility_range_end = 220
					add_child(l)
					lamps.append(l)
				_heads.append([head.x == 0.0, lamps])
		b.node(self, Vector3.ZERO, false, 320.0)


## 0 green, 1 yellow, 2 red for traffic going north-south (or east-west).
func light(ns: bool) -> int:
	var t := fmod(clock + (0.0 if ns else CYCLE * 0.5), CYCLE)
	return 0 if t < 19.0 else (1 if t < 22.5 else 2)


func _show_lights() -> void:
	var now := light(true) * 3 + light(false)
	if now == _shown: return
	_shown = now
	for h in _heads:
		var s := light(h[0])
		h[1][0].material_override = _lamp.r if s == 2 else _lamp.off
		h[1][1].material_override = _lamp.y if s == 1 else _lamp.off
		h[1][2].material_override = _lamp.g if s == 0 else _lamp.off


# ---------------------------------------------------------------- driving

func _window(l: Lane, p: Vector2) -> void:
	var r: float = REACH[Game.quality]
	var s := l.nearest(p)
	l.lo = clampf(s - r, 2.0, l.len_ - 2.0 * r - 3.0)
	l.hi = l.lo + 2.0 * r


## Put a car in at one end of the stretch if there is room for it.
func _enter(l: Lane, c: Car, s: float) -> bool:
	var room := 200.0
	for o in l.cars:
		if o == c: continue
		if absf(o.s - s) < 16.0: return false
		if o.s > s: room = minf(room, o.s - s - o.half - c.half - 3.0)
	for st in l.stops:
		if st[0] > s and light(st[1]) > 0: room = minf(room, st[0] - s - c.half)
	c.s = s
	# no faster than it can stop from
	c.v = minf(c.want, sqrt(maxf(0.0, 5.0 * room)))
	var a := l.pos(s - 1.0)
	var b := l.pos(s + 1.0)
	c.yaw = atan2(b.x - a.x, b.y - a.y)
	l.cars.sort_custom(func(x, y): return x.s > y.s)
	return true


func _make_lanes() -> void:
	for q in LANES:
		var path := Town.street(q[0])
		var ns := path[0].x != path[-1].x if false else absf(path[0].y - path[-1].y) > 1000.0
		for way in ([1.0, -1.0] if q[1][0] == 0.0 else [q[1][0]]):
			var way_path := path.duplicate()
			if way < 0: way_path.reverse()
			for off in q[1][1]:
				var l := Lane.new()
				l.speed = q[2]
				for i in way_path.size():
					var a: Vector2 = way_path[maxi(i - 1, 0)]
					var e: Vector2 = way_path[mini(i + 1, way_path.size() - 1)]
					var dir := (e - a).normalized()
					l.pts.append(way_path[i] + Vector2(-dir.y, dir.x) * off)   # keep right
				l.at.append(0.0)
				for i in l.pts.size() - 1: l.at.append(l.at[i] + l.pts[i].distance_to(l.pts[i + 1]))
				l.len_ = l.at[-1]
				for c in Game.town.cross:
					var me: String = c[0] if ns else c[1]
					var other: String = c[1] if ns else c[0]
					if me != String(q[0]).trim_suffix(" S").trim_suffix(" N") or not Town.HALF.has(other) or absf(c[2]) > 515: continue
					var half: float = Town.HALF[other] + (2.0 if other == "700 East" else 0.0)
					var mid := Vector2(c[2] if other != "700 East" else (239.5 if c[3] < -600 else (236.0 if c[3] < 0 else 229.5)), c[3])
					# distance along the lane at the crossing, less the crosswalk
					var best := 0.0
					var bd := 1e9
					for s in range(0, int(l.len_), 4):
						var d := l.pos(s).distance_to(mid)
						if d < bd:
							bd = d
							best = s
					l.stops.append([best - half - 5.5, ns])
				l.stops.sort_custom(func(x, y): return x[0] < y[0])
				lanes.append(l)


func _spawn(i: int) -> void:
	# half of all traffic is on 700 East
	var l: Lane = lanes[i % 6] if i % 2 == 0 else lanes[6 + rng.randi() % (lanes.size() - 6)]
	var c := Car.new()
	var p := _pick()
	c.lane = l
	c.half = KINDS[p[0]][0] * 0.5
	c.want = l.speed * rng.randf_range(0.86, 1.12)
	c.v = c.want
	for tries in 40:
		c.s = rng.randf_range(l.lo, l.hi)
		if l.cars.all(func(o): return absf(o.s - c.s) > 14.0): break
	c.node = Node3D.new()
	add_child(c.node)
	var mi := MeshInstance3D.new()
	mi.mesh = car_mesh(p[0], p[1])
	mi.visibility_range_end = REACH[Game.quality] - 15.0
	c.node.add_child(mi)
	c.body = AnimatableBody3D.new()
	c.body.sync_to_physics = false
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(KINDS[p[0]][1], 1.3, KINDS[p[0]][0])
	cs.shape = bs
	cs.position.y = 0.8
	c.body.add_child(cs)
	c.node.add_child(c.body)
	c.snd = AudioStreamPlayer3D.new()
	var hum: AudioStreamOggVorbis = Game.sound("car")
	hum.loop = true
	c.snd.stream = hum
	c.snd.volume_db = -7.0
	c.snd.unit_size = 5.0
	c.snd.max_distance = 60.0
	c.snd.autoplay = true
	c.snd.pitch_scale = rng.randf_range(0.85, 1.15)
	c.node.add_child(c.snd)
	l.cars.append(c)
	l.cars.sort_custom(func(a, b): return a.s > b.s)
	cars.append(c)
	_place(c, 1.0)


func _place(c: Car, d: float) -> void:
	var a := c.lane.pos(c.s - 1.3)
	var b := c.lane.pos(c.s + 1.3)
	var dir := b - a
	if dir.length() < 0.1: return
	var p := (a + b) * 0.5
	var y0 := Game.h(a.x, a.y)
	var y1 := Game.h(b.x, b.y)
	c.yaw = lerp_angle(c.yaw, atan2(dir.x, dir.y), minf(1.0, d * 6.0))
	c.node.transform = Transform3D(Basis(Vector3.UP, c.yaw) * Basis(Vector3.RIGHT, -atan2(y1 - y0, 2.6)), Vector3(p.x, (y0 + y1) * 0.5, p.y))


## Somebody on foot in front of this car: how far ahead, or a long way.
func _walker(c: Car) -> float:
	var g := 1e9
	var o := c.node.global_position
	var f := Vector2(sin(c.yaw), cos(c.yaw))
	if Game.player and not Game.player.is_mounted(): g = _ahead(o, f, Game.player.global_position)
	return g - c.half


static func _ahead(o: Vector3, f: Vector2, p: Vector3) -> float:
	var r := Vector2(p.x - o.x, p.z - o.z)
	var on := r.dot(f)
	return on if on > 0.0 and on < 40.0 and absf(r.x * f.y - r.y * f.x) < 1.9 and absf(p.y - o.y) < 3.0 else 1e9


func _process(d: float) -> void:
	d = minf(d, 0.1)
	clock += d
	_show_lights()
	var who: Vector3 = Game.player.global_position if Game.player else Vector3(9, 0, 90)
	for l in lanes:
		_window(l, Vector2(who.x, who.z))
		for i in l.cars.size():
			var c: Car = l.cars[i]
			# whoever is in front; the first car follows nobody
			var gap := 1e9
			var lead := c.want
			if i > 0:
				gap = l.cars[i - 1].s - c.s - l.cars[i - 1].half - c.half
				lead = l.cars[i - 1].v
			for st in l.stops:
				var to: float = st[0] - c.s - c.half
				if to > -1.0 and to < 90.0:
					var sig := light(st[1])
					# on yellow, stop only if there is room to
					if sig == 2 or sig == 1 and to > c.v * c.v / 7.0:
						if to < gap:
							gap = to + 1.5
							lead = 0.0
					break
			var w := _walker(c)
			if w < gap:
				gap = w - 0.6
				lead = 0.0
				if c.v < 1.0 and w < 6.0:
					c.honk += d
					if c.honk > 3.5:
						c.honk = -7.0
						Game.play_at("honk", c.node.global_position, -4, rng.randf_range(0.9, 1.15), 70)
			# keep a gap that grows with speed
			var safe := 2.2 + maxf(0.0, c.v * 1.3 + c.v * (c.v - lead) / (2.0 * sqrt(1.8 * 3.0)))
			var a := 1.8 * (1.0 - pow(c.v / c.want, 4.0) - pow(safe / maxf(gap, 0.3), 2.0))
			c.v = maxf(0.0, c.v + clampf(a, -8.5, 1.8) * d)
			c.s += c.v * d
			_place(c, d)
			c.snd.pitch_scale = 0.75 + c.v * 0.035
		# out of one end of the stretch and in at the other, well out of sight
		if l.cars.size():
			if l.cars[0].s > l.hi: _enter(l, l.cars[0], l.lo + 1.0)
			elif l.cars[-1].s < l.lo - 2.0: _enter(l, l.cars[-1], l.hi - 2.0)
