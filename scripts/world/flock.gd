class_name Flock
extends Node3D
## Every bird in the aviary: standing about, perching, paddling, hopping and flying short hops.
## Only the ones near you are thinking.

const NEAR := 62.0
var birds: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var t := 0.0
var lured := 0.0              # seconds left of parrots wanting your cup
var dancing := 0.0
var _src: Node
var _info: Dictionary
var _frame := 0
var _tints := {}


func _init() -> void:
	rng.seed = 2000


func open() -> void:
	_src = (load("res://assets/props/birds.glb") as PackedScene).instantiate()
	_info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/birds.json"))


func close() -> void:
	_src.free()


func has(kind: String) -> bool:
	return _info.has(kind)


func _mesh(part: String) -> MeshInstance3D:
	var m: MeshInstance3D = _src.find_child(part, true, false)
	var n := MeshInstance3D.new()
	n.mesh = m.mesh
	return n


## zone: {xf: middle of the place, half: Vector2, perches: [Vector3 in the zone's own frame], round: bool, y: height of the floor or water}
## how: "ground" "perch" "swim" "wade" "roam"
func add(kind: String, how: String, zone: Dictionary, size := 1.0) -> Dictionary:
	var n := Node3D.new()
	add_child(n)
	var body := _mesh(kind)
	var i: Dictionary = _info[kind]
	var big: float = i.neck
	body.visibility_range_end = clampf(28.0 + big * 75.0, 32.0, 110.0) * [0.85, 1.1, 1.3][Game.quality]
	if big < 0.3 and Game.quality == 0: body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(body)
	n.scale = Vector3.ONE * size * (1.3 if float(i.len) < 0.3 else 1.1) * rng.randf_range(0.95, 1.06)
	var b := {"kind": kind, "n": n, "body": body, "how": how, "zone": zone, "at": Vector3.ZERO, "to": Vector3.ZERO, "yaw": rng.randf() * TAU, "want": 0.0, "t": rng.randf() * 4.0, "st": "idle", "ph": rng.randf() * TAU, "k": 0.0, "from": Vector3.ZERO, "wings": [], "len": float(i.len), "tall": big, "back": float(i.back), "perch": -1, "act": 0.0}
	b.want = b.yaw
	if how == "perch" and zone.perches.size():
		b.perch = _free_perch(zone)
		zone.taken[b.perch] = true
		b.at = zone.perches[b.perch]
		b.yaw = zone.get("face", 0.0) + rng.randf_range(-0.7, 0.7) + (PI if rng.randf() < 0.25 else 0.0)
		b.want = b.yaw
		for s in [1.0, -1.0]:
			var w := _mesh("wing")
			w.material_override = _tint(i.wing)
			w.visible = false
			w.visibility_range_end = 60.0
			w.position = Vector3(s * float(i.half) * 0.6, float(i.back) * 0.92, 0)
			w.scale = Vector3(s, 1, 1) * float(i.len) * 1.5
			n.add_child(w)
			b.wings.append(w)
	else: b.at = _spot(b)
	b.to = b.at
	birds.append(b)
	_place(b)
	return b


func _tint(hex: String) -> Material:
	if not _tints.has(hex):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.albedo_color = Color(hex)
		m.roughness = 0.85
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_tints[hex] = m
	return _tints[hex]


func _free_perch(z: Dictionary) -> int:
	if not z.has("taken"): z.taken = {}
	for k in 12:
		var i := rng.randi() % int(z.perches.size())
		if not z.taken.has(i): return i
	for i in z.perches.size():
		if not z.taken.has(i): return i
	# more birds than perches: make another place to sit, beside an old one
	z.perches.append(z.perches[rng.randi() % int(z.perches.size())] + Vector3(rng.randf_range(-0.12, 0.12), 0, 0))
	return z.perches.size() - 1


func _spot(b: Dictionary) -> Vector3:
	var z: Dictionary = b.zone
	var h: Vector2 = z.half
	var p := Vector2.ZERO
	for k in 40:
		p = Vector2(rng.randf_range(-h.x, h.x), rng.randf_range(-h.y, h.y))
		if z.has("near") and rng.randf() < 0.6: p.y = lerpf(p.y, z.near * h.y, 0.7)
		if z.get("round", false) and Vector2(p.x / h.x, p.y / h.y).length() > 1.0: continue
		if z.has("ok") and not z.ok.call(z.xf * Vector3(p.x, 0, p.y)): continue
		break
	return Vector3(p.x, 0, p.y)


func _floor(b: Dictionary, p: Vector3) -> float:
	var z: Dictionary = b.zone
	if b.how == "swim": return float(z.y) - float(b.back) * 0.42
	if b.how == "wade": return maxf(Game.h(p.x, p.z), float(z.y) - float(b.tall) * 0.22)
	if z.has("floor"): return z.floor
	return Game.h(p.x, p.z)


func _place(b: Dictionary) -> void:
	var w: Vector3 = b.zone.xf * b.at
	if b.how != "perch" and b.st != "fly": w.y = _floor(b, w)
	b.n.position = w
	b.n.rotation = Vector3(0, b.yaw, 0)


func _process(d: float) -> void:
	t += d
	_frame += 1
	if Game.player == null: return
	lured = maxf(0.0, lured - d)
	dancing = maxf(0.0, dancing - d)
	var me: Vector3 = Game.player.global_position
	if me.x > 25.0 or me.z < 130.0 or me.z > 470.0 or me.x < -290.0: return
	for i in birds.size():
		var b: Dictionary = birds[i]
		var far: float = b.n.position.distance_squared_to(me)
		if far > NEAR * NEAR: continue
		if far > 900.0 and (i + _frame) % 3: continue
		_think(b, d * (3.0 if far > 900.0 else 1.0), me)


func _think(b: Dictionary, d: float, me: Vector3) -> void:
	b.t -= d
	var n: Node3D = b.n
	if b.st == "fly":
		_fly(b, d)
		return
	var tilt := 0.0
	var roll := 0.0
	var hop := 0.0
	if b.how == "perch":
		if b.has("lure") and lured > 0.0 and b.t < 0.0:
			_launch(b, Vector3.INF)
			return
		if b.t < 0.0:
			b.t = rng.randf_range(1.5, 6.0)
			if rng.randf() < 0.30 and b.zone.perches.size() > 1 and not b.get("still", false):
				var i := _free_perch(b.zone)
				b.zone.taken.erase(b.perch)
				b.zone.taken[i] = true
				b.perch = i
				_launch(b, b.zone.perches[i])
				return
			b.want = b.zone.get("face", 0.0) + rng.randf_range(-1.1, 1.1) + (PI if rng.randf() < 0.2 else 0.0)
			b.act = rng.randf()
		b.yaw = lerp_angle(b.yaw, b.want, minf(1.0, d * 5.0))
		# preen, shuffle, stretch
		if b.act < 0.25: tilt = maxf(0.0, sin(t * 7.0 + b.ph)) * 0.22
		elif b.act < 0.4: roll = sin(t * 5.0 + b.ph) * 0.10
		n.scale.y = n.scale.x * (1.0 + sin(t * 3.2 + b.ph) * 0.008)
	else:
		var to: Vector3 = b.to - b.at
		to.y = 0.0
		var pace: float = (0.18 + float(b.tall) * 0.42) * (0.75 if b.how == "swim" else 1.0)
		if b.how == "swim" or b.how == "roam":
			var corn: Variant = _corn(n.position)
			if corn:
				b.to = b.zone.xf.affine_inverse() * corn.p
				to = b.to - b.at
				to.y = 0
				pace *= 2.0
				if to.length() < 0.5: get_parent().get_parent().get_node("Wildlife")._eat(corn)
		if to.length() > 0.12:
			var want: float = atan2(to.x, to.z) - 0.0
			var yaw_w: float = want + (b.zone.xf as Transform3D).basis.get_euler().y
			b.yaw = lerp_angle(b.yaw, yaw_w, minf(1.0, d * 3.0))
			b.at += to.normalized() * minf(pace * d, to.length())
			b.k += pace * d / maxf(0.05, float(b.tall) * 0.28)
			if b.how != "swim":
				hop = absf(sin(b.k * PI)) * 0.02 * float(b.tall)
				roll = sin(b.k * PI) * 0.06
				tilt = sin(b.k * TAU) * 0.05
		elif b.t < 0.0:
			b.t = rng.randf_range(2.0, 9.0)
			if rng.randf() < 0.55 and not b.get("still", false): b.to = _spot(b)
			else:
				b.act = rng.randf()
				b.want = b.yaw + rng.randf_range(-1.2, 1.2)
		else:
			b.yaw = lerp_angle(b.yaw, b.want, minf(1.0, d * 1.5)) if b.want != 0.0 else b.yaw
			# eating off the ground, the way long legs make you
			if b.act < 0.5 and b.how != "swim": tilt = clampf(sin(t * 1.6 + b.ph) * 1.4, 0.0, 1.0) * (0.55 if b.tall < 0.8 else 0.32)
		if b.how == "swim":
			hop = sin(t * 1.5 + b.ph) * 0.008
			roll = sin(t * 1.1 + b.ph) * 0.02
	if dancing > 0.0 and b.get("dancer", false):
		hop = absf(sin(t * 5.2)) * 0.45
		b.yaw += d * 2.4
		tilt = sin(t * 5.2) * 0.18
	_place(b)
	n.position.y += hop
	n.rotation.x = tilt
	n.rotation.z = roll


func _corn(p: Vector3) -> Variant:
	var w: Node = get_parent().get_parent().get_node_or_null("Wildlife")
	return w._corn_near(p, 9.0) if w and w.corn.size() else null


## From where it sits to a perch, or to you if there is nectar in your hand.
func _launch(b: Dictionary, to: Vector3) -> void:
	b.st = "fly"
	b.k = 0.0
	b.from = b.n.position
	b.to = to
	for w in b.wings: w.visible = true


func _fly(b: Dictionary, d: float) -> void:
	var goal: Vector3 = b.zone.xf * b.to if b.to != Vector3.INF else _on_you(b)
	var dist: float = maxf(0.6, b.from.distance_to(goal))
	b.k = minf(1.0, b.k + d * (3.2 + float(b.len) * 3.0) / dist)
	var e: float = smoothstep(0.0, 1.0, b.k)
	var p: Vector3 = (b.from as Vector3).lerp(goal, e) + Vector3(0, sin(PI * e) * minf(0.5, dist * 0.12), 0)
	var dir: Vector3 = goal - (b.from as Vector3)
	b.n.position = p
	if b.k < 1.0: b.yaw = lerp_angle(b.yaw, atan2(dir.x, dir.z), minf(1.0, d * 9.0))
	b.n.rotation = Vector3(0.35 if b.k < 0.85 else 0.0, b.yaw, 0)
	var flap := sin(t * (30.0 / (0.6 + float(b.len) * 3.0))) * 0.9
	for i in 2: b.wings[i].rotation.z = (flap + 0.15) * (1.0 if i == 0 else -1.0)
	if b.k < 1.0: return
	if b.to == Vector3.INF:
		b.n.position = goal
		b.n.rotation = Vector3(0, Game.player.yaw + PI + float(b.lure) * 0.8, 0)
		for w in b.wings: w.visible = fmod(t + b.ph, 2.0) < 0.35
		if lured <= 0.0: _launch(b, b.zone.perches[b.perch])
		return
	b.st = "idle"
	b.at = b.to
	b.t = rng.randf_range(1.0, 5.0)
	for w in b.wings: w.visible = false


func _on_you(b: Dictionary) -> Vector3:
	var pl := Game.player
	var i := int(b.lure)
	var off: Vector3 = [Vector3(0.21, 1.46, 0.0), Vector3(-0.21, 1.46, 0.0), Vector3(0.0, 1.78, 0.0), Vector3(0.36, 1.18, -0.42), Vector3(-0.42, 1.12, -0.50), Vector3(0.10, 1.10, -0.62)][i % 6]
	return pl.global_position + Basis(Vector3.UP, pl.yaw) * off
