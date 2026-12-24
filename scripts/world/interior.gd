class_name Interior
extends Node3D
## A building you can walk into. The node sits on the middle of the floor; everything is in its own
## metres, x along the plan and z across it. `b` is the shell, `f` is what stands inside and only shows up close.

const PLASTER := Color(0.86, 0.84, 0.78)
const TILE := Color(0.80, 0.79, 0.74)
const STEEL := Color(0.66, 0.68, 0.69)
const OAK := Color(0.50, 0.33, 0.18)
const BOX := Color(0.62, 0.47, 0.29)
const PORCELAIN := Color(0.93, 0.93, 0.90)
const GOODS := [Color(0.80, 0.15, 0.12), Color(0.92, 0.72, 0.12), Color(0.15, 0.35, 0.68), Color(0.18, 0.52, 0.24), Color(0.92, 0.45, 0.10), Color(0.90, 0.88, 0.82), Color(0.48, 0.18, 0.50), Color(0.12, 0.55, 0.60)]

var b := MB.new()
var f := MB.new()
var g := MB.new()          # see-through things
var size := Vector2.ONE
var rng := RandomNumberGenerator.new()
var lamps: Array[OmniLight3D] = []


static func make(parent: Node, nm: String, at: Vector2, yaw: float, size_: Vector2, floor_y: float) -> Interior:
	var i := Interior.new()
	i.name = nm
	i.size = size_
	i.rng.seed = hash(nm)
	i.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, floor_y, at.y))
	parent.add_child(i)
	Game.rooms.append({"inv": i.transform.affine_inverse(), "half": size_ * 0.5 + Vector2(0.1, 0.1)})
	return i


func finish(near := 45.0, far := 0.0) -> void:
	b.node(self, Vector3.ZERO, false, far)
	if f.st.size(): f.node(self, Vector3.ZERO, false, near)
	if g.st.size(): g.node(self, Vector3.ZERO, false, 90.0, false)


static func T(x: float, y: float, z: float, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))


func hard(p: Vector3, s: Vector3, yaw := 0.0) -> void:
	MB.solid(self, p, s, yaw)


# ---------------------------------------------------------------- shell

func ground(x0: float, z0: float, x1: float, z1: float, col: Color, key := "gloss", y := 0.0, thick := 0.6) -> void:
	var c := Vector3((x0 + x1) * 0.5, y - thick * 0.5, (z0 + z1) * 0.5)
	b.b(key, c, Vector3(x1 - x0, thick, z1 - z0), col)
	hard(c, Vector3(x1 - x0, thick, z1 - z0))


func tiles(x0: float, z0: float, x1: float, z1: float, col: Color, step := 0.6, y := 0.0) -> void:
	var x := x0
	while x < x1 - 0.01:
		f.b("paint", Vector3(x, y + 0.002, (z0 + z1) * 0.5), Vector3(0.012, 0.004, z1 - z0), col)
		x += step
	var z := z0
	while z < z1 - 0.01:
		f.b("paint", Vector3((x0 + x1) * 0.5, y + 0.002, z), Vector3(x1 - x0, 0.004, 0.012), col)
		z += step


func ceiling(x0: float, z0: float, x1: float, z1: float, y: float, col := Color(0.88, 0.87, 0.83), thick := 0.12) -> void:
	b.b("paint", Vector3((x0 + x1) * 0.5, y + thick * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, thick, z1 - z0), col)


func ceiling_grid(x0: float, z0: float, x1: float, z1: float, y: float, step := 1.22) -> void:
	var c := Color(0.62, 0.61, 0.58)
	for i in range(1, int((x1 - x0) / step) + 1): f.b("paint", Vector3(x0 + i * step, y - 0.003, (z0 + z1) * 0.5), Vector3(0.025, 0.012, z1 - z0), c)
	for i in range(1, int((z1 - z0) / (step * 0.5)) + 1): f.b("paint", Vector3((x0 + x1) * 0.5, y - 0.003, z0 + i * step * 0.5), Vector3(x1 - x0, 0.012, 0.025), c)


## A wall from a to c. left/right: what each side is made of, [material, colour], seen walking from a to c.
## gaps: [distance to the middle, width, bottom, top, "door" / "window" / "glass" / "open"].
func wall(a: Vector2, c: Vector2, y0: float, y1: float, left: Array, right: Array, gaps := [], thick := 0.2) -> void:
	var L := a.distance_to(c)
	var dir := (c - a) / L
	var yaw := atan2(-dir.y, dir.x)      # local +x runs along the wall, local +z is to the right
	gaps = gaps.duplicate()
	gaps.sort_custom(func(p, q): return p[0] < q[0])
	var piece := func(s0: float, s1: float, h0: float, h1: float) -> void:
		if s1 - s0 < 0.01 or h1 - h0 < 0.01: return
		var m := a + dir * (s0 + s1) * 0.5
		var t := T(m.x, (h0 + h1) * 0.5, m.y, yaw)
		b.box(right[0], t * T(0, 0, thick * 0.25), Vector3(s1 - s0, h1 - h0, thick * 0.5), right[1])
		b.box(left[0], t * T(0, 0, -thick * 0.25), Vector3(s1 - s0, h1 - h0, thick * 0.5), left[1])
		hard(t.origin, Vector3(s1 - s0, h1 - h0, thick), yaw)
	var s := 0.0
	for q in gaps:
		var g0: float = q[0] - q[1] * 0.5
		var g1: float = q[0] + q[1] * 0.5
		piece.call(s, g0, y0, y1)
		piece.call(g0, g1, y0, y0 + q[2])
		piece.call(g0, g1, y0 + q[3], y1)
		s = g1
		var m := a + dir * float(q[0])
		var t := T(m.x, y0 + (q[2] + q[3]) * 0.5, m.y, yaw)
		var hh: float = q[3] - q[2]
		var frame := Color(0.90, 0.89, 0.85) if q[4] != "glass" else Color(0.55, 0.56, 0.57)
		if q[4] != "open":
			for e in [-1.0, 1.0]: b.box("paint", t * T(e * q[1] * 0.5, 0, 0), Vector3(0.07, hh, thick + 0.05), frame)
			b.box("paint", t * T(0, hh * 0.5, 0), Vector3(q[1] + 0.07, 0.07, thick + 0.05), frame)
		if q[4] in ["window", "glass"]:
			b.box("paint", t * T(0, -hh * 0.5, 0), Vector3(q[1] + 0.07, 0.07, thick + 0.09), frame)
			var n := maxi(1, int(round(q[1] / (0.9 if q[4] == "window" else 1.5))))
			for k in range(1, n): b.box("paint", t * T(-q[1] * 0.5 + q[1] * k / n, 0, 0), Vector3(0.05, hh, 0.06), frame)
			if q[4] == "window": b.box("paint", t, Vector3(q[1], 0.05, 0.05), frame)
			g.box("glass", t, Vector3(q[1], hh, 0.015), Color.WHITE)
			hard(t.origin, Vector3(q[1], hh, 0.08), yaw)
	piece.call(s, L, y0, y1)


## A door on hinges. key: "" opens for anybody, otherwise the name of the key it needs.
func door(x: float, z: float, yaw: float, w := 0.95, h := 2.05, o := {}) -> Node3D:
	var n := Node3D.new()
	n.transform = T(x, o.get("y", 0.0), z, yaw) * T(-w * 0.5, 0, 0)
	add_child(n)
	var m := MB.new()
	var col: Color = o.get("col", Color(0.36, 0.42, 0.44))
	if o.get("glass", false):
		for e in [[Vector3(w * 0.5, 0.12, 0), Vector3(w, 0.24, 0.05)], [Vector3(w * 0.5, h - 0.05, 0), Vector3(w, 0.1, 0.05)], [Vector3(0.045, h * 0.5, 0), Vector3(0.09, h, 0.05)], [Vector3(w - 0.045, h * 0.5, 0), Vector3(0.09, h, 0.05)], [Vector3(w * 0.5, 1.02, 0.05), Vector3(w * 0.9, 0.05, 0.05)]]: m.b("metal", e[0], e[1], STEEL)
		m.b("glass", Vector3(w * 0.5, h * 0.5, 0), Vector3(w - 0.1, h - 0.2, 0.012), Color.WHITE)
	else:
		m.b(o.get("mat", "paint"), Vector3(w * 0.5, h * 0.5, 0), Vector3(w - 0.02, h - 0.02, 0.05), col)
		for s in [-1.0, 1.0]:
			for q in ([[0.30, 0.55], [0.72, 0.50]] if o.get("panels", false) else []): m.b(o.get("mat", "paint"), Vector3(w * 0.5, h * q[0], s * 0.027), Vector3(w * 0.66, h * q[1] * 0.62, 0.012), col.lightened(0.08))
			m.b("metal", Vector3(w - 0.09, 1.0, s * 0.045), Vector3(0.05, 0.14, 0.02), STEEL)
			m.tube("metal", Vector3(w - 0.09, 1.0, s * 0.03), Vector3(w - 0.09, 1.0, s * 0.10), 0.022, 0.028, STEEL, 8)
	m.node(n, Vector3.ZERO, false, 90.0)
	if o.has("sign"):
		for s in ([1.0, -1.0] if o.get("both", false) else [o.get("side", 1.0)]):
			var l := Town.letters(n, o.sign, Vector3(w * 0.5, 1.62, s * 0.035), 0.0 if s > 0 else PI, o.get("high", 0.085), o.get("ink", Color(0.96, 0.95, 0.90)), 18)
			l.position = Vector3(w * 0.5, 1.62, s * 0.035)
	var sb := AnimatableBody3D.new()
	sb.sync_to_physics = false
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(w, h, 0.07)
	cs.shape = bs
	cs.position = Vector3(w * 0.5, h * 0.5, 0)
	sb.add_child(cs)
	n.add_child(sb)
	var st := {"open": false, "busy": false}
	var y0 := n.rotation.y
	var say: Array = o.get("say", [])
	var key: String = o.get("key", "")
	var swing: float = o.get("swing", 1.0)
	var name_: String = o.get("name", "door")
	var toggle := func(side: float) -> void:
		if st.busy: return
		st.busy = true
		st.open = not st.open
		var tw := n.create_tween()
		tw.tween_property(n, "rotation:y", y0 + (1.65 * side * swing if st.open else 0.0), 0.45).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(func(): st.busy = false)
	n.set_meta("toggle", toggle)
	if o.get("other_half", false): return n
	Game.add_interact(n, n.basis * Vector3(w * 0.5, 1.0, 0), 1.9, func() -> String:
		if st.busy: return ""
		if key != "" and not Game.keys.has(key): return "Try the " + name_
		return ("Close the " if st.open else "Open the ") + name_, func():
		if st.busy: return
		if key != "" and not Game.keys.has(key):
			Game.play_at("step_hard1", n.global_position, -4, 0.7, 15)
			Game.say(o.get("shut", "Locked. Somebody must have the key."), "", 4.0)
			return
		Game.play_at("click", n.global_position + Vector3(0, 1, 0), -4, 0.7, 18)
		if not st.open and say.size(): Game.say(say.pop_front(), o.get("who", ""), 4.5)
		# it swings away from whoever opens it
		var side := signf((Transform3D(Basis(Vector3.UP, global_rotation.y + y0), n.global_position).affine_inverse() * Game.player.global_position).z)
		toggle.call(side)
		if o.has("twin"): o.twin.get_meta("toggle").call(-side))
	return n


## Ceiling light. A few of these per building, and none reach far.
func lamp(x: float, y: float, z: float, reach := 7.0, energy := 1.1, col := Color(1.0, 0.97, 0.88), tube := true) -> void:
	if tube: b.b("bulb", Vector3(x, y - 0.03, z), Vector3(1.2, 0.05, 0.28), Color(1.0, 0.99, 0.94))
	else: b.lathe("bulb", T(x, y - 0.1, z), [[0.0, -0.05], [0.07, 0.0], [0.05, 0.08]], Color(1.0, 0.93, 0.75), 10)
	var l := OmniLight3D.new()
	l.position = Vector3(x, y - 0.35, z)
	l.omni_range = reach
	l.omni_attenuation = 0.8
	l.light_energy = energy
	l.light_color = col
	l.distance_fade_enabled = true
	l.distance_fade_begin = 22.0
	l.distance_fade_length = 10.0
	add_child(l)
	lamps.append(l)


func sign_(text: String, x: float, y: float, z: float, yaw: float, high: float, col: Color, back := Color(0, 0, 0, 0), wide := 0.0, far := 30.0, font := "barlow-600") -> Label3D:
	var t := T(x, y, z, yaw)
	if back.a > 0.0: f.box("paint", t * T(0, 0, -0.012), Vector3(wide if wide > 0.0 else text.length() * high * 0.52 + high, high * 1.7 * text.split("\n").size(), 0.02), back)
	return Town.letters(self, text, t * Vector3(0, 0, 0.004), yaw, high, col, far, font)


## Something to look at closely. Each press gives the next line.
func look(x: float, y: float, z: float, label: String, lines: Array, r := 1.7, who := "") -> void:
	var st := {"i": 0}
	Game.add_interact(self, basis * Vector3(x, y, z), r, label, func():
		Game.say(lines[st.i % lines.size()], who, 5.0 + String(lines[st.i % lines.size()]).length() * 0.02)
		st.i += 1)


## Someone inside. yaw is in the building's own frame.
func person(who: String, act: String, x: float, z: float, yaw: float, title := "", y := 0.0) -> NPC:
	var p := transform * Vector3(x, y, z)
	return get_tree().current_scene.get_node("Crowd").add(who, act, p.x, p.z, yaw + rotation.y, title, p.y - Game.h(p.x, p.z))


# ---------------------------------------------------------------- furniture

func counter(x: float, z: float, yaw: float, w: float, d := 0.65, h := 0.95, front := Color(0.72, 0.66, 0.55), top := Color(0.42, 0.40, 0.38)) -> void:
	var t := T(x, 0, z, yaw)
	f.box("paint", t * T(0, h * 0.5 - 0.02, 0), Vector3(w, h - 0.04, d), front)
	f.box("gloss", t * T(0, h - 0.02, 0), Vector3(w + 0.06, 0.05, d + 0.06), top)
	hard(t * Vector3(0, h * 0.5, 0), Vector3(w, h, d), yaw)


## Shelves with things on them. kind: "food" "box" "paint" "book" "feed" or "" for bare.
func shelf(x: float, z: float, yaw: float, w: float, h: float, d := 0.4, kind := "food", n := 4, both := false, col := Color(0.80, 0.79, 0.75)) -> void:
	var t := T(x, 0, z, yaw)
	for e in [-1.0, 1.0]: f.box("paint", t * T(e * w * 0.5, h * 0.5, 0), Vector3(0.04, h, d), col)
	if both: f.box("paint", t * T(0, h * 0.5, 0), Vector3(w, h, 0.03), col)
	else: f.box("paint", t * T(0, h * 0.5, -d * 0.5), Vector3(w, h, 0.02), col)
	for i in n:
		var y := 0.10 + (h - 0.12) * i / n
		f.box("paint", t * T(0, y, 0), Vector3(w, 0.025, d), col)
		if kind == "": continue
		for side in ([-1.0, 1.0] if both else [1.0]):
			var s := -w * 0.5 + 0.06
			var room := (h - 0.12) / n - 0.06
			while s < w * 0.5 - 0.10:
				var c: Color = GOODS[rng.randi() % GOODS.size()]
				var k := rng.randi_range(2, 5)
				var iw := rng.randf_range(0.07, 0.13)
				var ih := minf(room, rng.randf_range(0.10, 0.28))
				match kind:
					"box":
						k = 1
						iw = rng.randf_range(0.28, 0.5)
						ih = room * rng.randf_range(0.6, 0.95)
						c = BOX * rng.randf_range(0.8, 1.15)
					"paint":
						iw = 0.17
						ih = minf(room, 0.2)
						c = STEEL if rng.randf() < 0.6 else c
					"book":
						k = 6
						iw = rng.randf_range(0.03, 0.05)
						ih = minf(room, rng.randf_range(0.2, 0.3))
						c = c.darkened(0.35)
					"feed":
						k = 1
						iw = 0.42
						ih = minf(room, 0.24)
						c = [Color(0.85, 0.80, 0.66), Color(0.55, 0.62, 0.40), Color(0.72, 0.60, 0.44)][rng.randi() % 3]
				for j in k:
					if s + iw > w * 0.5 - 0.03: break
					var dd := d * (0.42 if both else 0.72)
					var o := t * T(s + iw * 0.5, y + ih * 0.5 + 0.013, side * d * 0.24 if both else 0.02)
					if kind == "paint": f.tube("metal", o * Vector3(0, -ih * 0.5, 0), o * Vector3(0, ih * 0.5, 0), iw * 0.46, iw * 0.46, c, 8)
					else:
						f.box("gloss" if kind == "food" else "paint", o, Vector3(iw * 0.92, ih, dd), c)
						if kind == "food": f.box("gloss", o * T(0, ih * 0.08, side * dd * 0.5), Vector3(iw * 0.7, ih * 0.36, 0.004), Color(0.95, 0.94, 0.88) if j % 2 == 0 else c.lightened(0.5))
					s += iw
				s += rng.randf_range(0.02, 0.07)
	hard(t * Vector3(0, h * 0.5, 0), Vector3(w, h, d), yaw)


func table(x: float, z: float, yaw: float, w := 1.5, d := 0.8, h := 0.74, col := OAK, legs := Color(0.3, 0.3, 0.3)) -> void:
	var t := T(x, 0, z, yaw)
	f.box("wood", t * T(0, h, 0), Vector3(w, 0.04, d), col)
	for i in 4: f.box("paint", t * T((w * 0.5 - 0.06) * (1 if i & 1 else -1), h * 0.5, (d * 0.5 - 0.06) * (1 if i & 2 else -1)), Vector3(0.045, h, 0.045), legs)
	hard(t * Vector3(0, h * 0.5, 0), Vector3(w, h, d), yaw)


func chair(x: float, z: float, yaw: float, col := Color(0.70, 0.35, 0.12)) -> void:
	var t := T(x, 0, z, yaw)
	f.box("gloss", t * T(0, 0.44, 0), Vector3(0.42, 0.035, 0.42), col)
	f.box("gloss", t * T(0, 0.70, -0.21) * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3.ZERO), Vector3(0.42, 0.34, 0.03), col)
	for i in 4: f.tube("metal", t * Vector3(0.18 * (1 if i & 1 else -1), 0.44, 0.18 * (1 if i & 2 else -1)), t * Vector3(0.21 * (1 if i & 1 else -1), 0, 0.21 * (1 if i & 2 else -1)), 0.012, 0.012, STEEL, 5, false)


func desk(x: float, z: float, yaw: float, w := 1.5) -> void:
	table(x, z, yaw, w, 0.75, 0.74, Color(0.42, 0.29, 0.17))
	var t := T(x, 0, z, yaw)
	f.box("wood", t * T(-w * 0.5 + 0.24, 0.37, 0), Vector3(0.42, 0.68, 0.68), Color(0.40, 0.27, 0.16))
	for i in 3: f.box("metal", t * T(-w * 0.5 + 0.24, 0.16 + 0.21 * i, 0.35), Vector3(0.14, 0.02, 0.02), STEEL)
	# a beige computer, a phone and a lot of paper
	f.box("paint", t * T(0.18, 0.97, -0.08, 0.15), Vector3(0.40, 0.36, 0.38), Color(0.80, 0.77, 0.66))
	f.box("gloss", t * T(0.18, 0.98, -0.08, 0.15) * T(0, 0, 0.192), Vector3(0.31, 0.25, 0.01), Color(0.06, 0.10, 0.12))
	f.box("paint", t * T(0.2, 0.775, 0.24, 0.1), Vector3(0.45, 0.025, 0.16), Color(0.80, 0.77, 0.66))
	f.box("gloss", t * T(-0.32, 0.79, 0.08, -0.3), Vector3(0.2, 0.06, 0.22), Color(0.12, 0.12, 0.13))
	for i in 6: f.box("paint", t * T(-0.05 + rng.randf_range(-0.4, 0.1), 0.763 + i * 0.003, 0.2 + rng.randf_range(-0.08, 0.08), rng.randf_range(-0.5, 0.5)), Vector3(0.21, 0.002, 0.28), Color(0.94, 0.93, 0.88))


func cabinet(x: float, z: float, yaw: float, w := 0.48, h := 1.32, col := Color(0.45, 0.47, 0.44), n := 4) -> void:
	var t := T(x, 0, z, yaw)
	f.box("paint", t * T(0, h * 0.5, 0), Vector3(w, h, 0.6), col)
	for i in n:
		f.box("paint", t * T(0, h * (i + 0.5) / n, 0.305), Vector3(w - 0.04, h / n - 0.03, 0.012), col.lightened(0.07))
		f.box("metal", t * T(0, h * (i + 0.62) / n, 0.32), Vector3(0.13, 0.02, 0.02), STEEL)
	hard(t * Vector3(0, h * 0.5, 0), Vector3(w, h, 0.6), yaw)


func locker_row(x: float, z: float, yaw: float, n: int, col := Color(0.28, 0.42, 0.55), h := 1.8) -> void:
	var t := T(x, 0, z, yaw)
	f.box("paint", t * T(0, h * 0.5, 0), Vector3(n * 0.32, h, 0.45), col * 0.8)
	for i in n:
		var o := t * T((i - (n - 1) * 0.5) * 0.32, h * 0.5, 0.23)
		f.box("paint", o, Vector3(0.30, h - 0.05, 0.015), col)
		for k in 3: f.box("paint", o * T(0, h * 0.34 + k * 0.04, 0.009), Vector3(0.18, 0.012, 0.004), col * 0.4)
		f.box("metal", o * T(0.10, 0, 0.015), Vector3(0.025, 0.09, 0.02), STEEL)
	hard(t * Vector3(0, h * 0.5, 0), Vector3(n * 0.32, h, 0.45), yaw)


func boxes(x: float, z: float, n := 5, spread := 0.9, high := 3) -> void:
	for i in n:
		var p := Vector2(x + rng.randf_range(-spread, spread), z + rng.randf_range(-spread, spread) * 0.6)
		var y := 0.0
		for k in rng.randi_range(1, high):
			var s := Vector3(rng.randf_range(0.35, 0.55), rng.randf_range(0.25, 0.4), rng.randf_range(0.3, 0.45))
			f.b("paint", Vector3(p.x, y + s.y * 0.5, p.y), s, BOX * rng.randf_range(0.8, 1.12), rng.randf_range(-0.25, 0.25))
			f.b("paint", Vector3(p.x, y + s.y, p.y), Vector3(s.x, 0.003, 0.05), Color(0.78, 0.68, 0.48), 0.0)
			y += s.y
		hard(Vector3(p.x, y * 0.5, p.y), Vector3(0.45, y, 0.4))


func fridge(x: float, z: float, yaw: float, h := 1.75, w := 0.75, col := Color(0.90, 0.89, 0.85)) -> void:
	var t := T(x, 0, z, yaw)
	f.box("gloss", t * T(0, h * 0.5, 0), Vector3(w, h, 0.68), col)
	f.box("gloss", t * T(0, h * 0.36, 0.345), Vector3(w - 0.02, h * 0.66, 0.03), col.lightened(0.05))
	f.box("gloss", t * T(0, h * 0.86, 0.345), Vector3(w - 0.02, h * 0.26, 0.03), col.lightened(0.05))
	for q in [0.55, 0.84]: f.box("metal", t * T(-w * 0.5 + 0.07, h * q, 0.375), Vector3(0.025, 0.24, 0.03), STEEL)
	hard(t * Vector3(0, h * 0.5, 0), Vector3(w, h, 0.68), yaw)


func sink(x: float, z: float, yaw: float, w := 0.5, steel := false, mirror := true) -> void:
	var t := T(x, 0, z, yaw)
	var c := STEEL if steel else PORCELAIN
	var k := "metal" if steel else "gloss"
	f.box(k, t * T(0, 0.80, 0.0), Vector3(w, 0.16, 0.42), c)
	f.box("gloss", t * T(0, 0.882, 0.02), Vector3(w * 0.74, 0.004, 0.28), c * 0.55)
	f.tube("metal", t * Vector3(0, 0.88, -0.17), t * Vector3(0, 1.02, -0.15), 0.014, 0.012, STEEL, 7)
	f.tube("metal", t * Vector3(0, 1.02, -0.15), t * Vector3(0, 0.99, -0.02), 0.012, 0.012, STEEL, 7)
	f.tube("metal", t * Vector3(0, 0.72, -0.1), t * Vector3(0, 0.3, -0.18), 0.018, 0.018, STEEL, 7)
	if mirror: f.box("metal", t * T(0, 1.5, -0.20), Vector3(w * 0.9, 0.6, 0.01), Color(0.78, 0.82, 0.84))
	hard(t * Vector3(0, 0.45, 0), Vector3(w, 0.9, 0.42), yaw)


func toilet(x: float, z: float, yaw: float) -> void:
	var t := T(x, 0, z, yaw)
	f.lathe("gloss", t * T(0, 0, 0.10), [[0.11, 0.0], [0.13, 0.12], [0.19, 0.34], [0.20, 0.39], [0.17, 0.40], [0.12, 0.28]], PORCELAIN, 16)
	f.lathe("gloss", t * T(0, 0, 0.10), [[0.215, 0.40], [0.215, 0.42], [0.14, 0.42]], Color(0.10, 0.10, 0.10), 16)
	f.box("gloss", t * T(0, 0.56, -0.20), Vector3(0.42, 0.36, 0.17), PORCELAIN)
	f.box("metal", t * T(-0.14, 0.68, -0.11), Vector3(0.07, 0.02, 0.02), STEEL)
	hard(t * Vector3(0, 0.25, 0), Vector3(0.45, 0.5, 0.6), yaw)


## Partitions with a toilet behind each door.
func stalls(x: float, z: float, yaw: float, n: int, col := Color(0.34, 0.42, 0.36)) -> void:
	var t := T(x, 0, z, yaw)
	for i in n + 1:
		var o := t * Vector3((i - n * 0.5) * 0.95, 1.05, 0.0)
		f.box("paint", T(0, 0, 0, yaw).translated(o), Vector3(0.03, 1.55, 1.45), col)
		hard(o, Vector3(0.04, 1.6, 1.45), yaw)
	for i in n:
		var o := t * T((i - (n - 1) * 0.5) * 0.95, 0, 0)
		var q := o * Vector3(0, 0, -0.32)
		toilet(q.x, q.z, yaw)
		f.box("paint", o * T(-0.38, 1.05, 0.72), Vector3(0.18, 1.55, 0.03), col)
		f.box("paint", o * T(-0.27, 1.05, 0.72) * T(0.0, 0, 0, -1.1 - 0.2 * (i % 2)) * T(0.31, 0, 0), Vector3(0.62, 1.45, 0.025), col.lightened(0.05))
		f.tube("cloth", o * Vector3(0.40, 0.72, -0.1), o * Vector3(0.40, 0.72, 0.02), 0.055, 0.055, Color(0.95, 0.95, 0.92), 9)


func urinal(x: float, z: float, yaw: float) -> void:
	var t := T(x, 0, z, yaw)
	f.box("gloss", t * T(0, 0.95, 0.03), Vector3(0.38, 0.75, 0.12), PORCELAIN)
	f.box("gloss", t * T(0, 0.64, 0.14), Vector3(0.36, 0.13, 0.26), PORCELAIN)
	f.box("gloss", t * T(0, 0.98, 0.092), Vector3(0.28, 0.55, 0.004), PORCELAIN * 0.72)
	f.tube("metal", t * Vector3(0, 1.32, 0.03), t * Vector3(0, 1.55, 0.0), 0.014, 0.014, STEEL, 6)


## Cork board with paper pinned all over it.
func board(x: float, y: float, z: float, yaw: float, w := 1.1, h := 0.75, n := 9) -> void:
	var t := T(x, y, z, yaw)
	f.box("cloth", t, Vector3(w, h, 0.02), Color(0.58, 0.42, 0.25))
	for e in [-1.0, 1.0]:
		f.box("wood", t * T(e * w * 0.5, 0, 0.005), Vector3(0.04, h + 0.04, 0.035), OAK)
		f.box("wood", t * T(0, e * h * 0.5, 0.005), Vector3(w, 0.04, 0.035), OAK)
	for i in n:
		var o := t * T(rng.randf_range(-0.38, 0.38) * w, rng.randf_range(-0.32, 0.32) * h, 0.012 + i * 0.0006) * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.12, 0.12)), Vector3.ZERO)
		f.box("paint", o, Vector3(0.15, 0.2, 0.001), [Color(0.95, 0.94, 0.90), Color(0.95, 0.92, 0.55), Color(0.80, 0.90, 0.95), Color(0.95, 0.80, 0.82)][rng.randi() % 4])
		f.box("gloss", o * T(0, 0.085, 0.004), Vector3(0.014, 0.014, 0.012), Color(0.85, 0.1, 0.1))


func bucket(x: float, z: float, col := Color(0.93, 0.92, 0.86), y := 0.0, full := Color(0.72, 0.58, 0.30)) -> void:
	f.lathe("gloss", T(x, y, z), [[0.12, 0.0], [0.15, 0.34], [0.158, 0.35], [0.14, 0.35]], col, 14)
	f.lathe("cloth", T(x, y, z), [[0.145, 0.30], [0.0, 0.31]], full, 12)


func bed(x: float, z: float, yaw: float, cloth := Color(0.25, 0.35, 0.55)) -> void:
	var t := T(x, 0, z, yaw)
	f.box("wood", t * T(0, 0.22, 0), Vector3(0.95, 0.3, 2.0), OAK)
	f.box("cloth", t * T(0, 0.46, 0), Vector3(0.92, 0.2, 1.95), Color(0.90, 0.89, 0.85))
	f.box("cloth", t * T(0, 0.54, 0.28), Vector3(0.97, 0.07, 1.4), cloth)
	f.box("cloth", t * T(0, 0.62, -0.72), Vector3(0.6, 0.12, 0.36), Color(0.95, 0.95, 0.92))
	hard(t * Vector3(0, 0.3, 0), Vector3(0.95, 0.6, 2.0), yaw)


func bench(x: float, z: float, yaw: float, w := 1.8, col := OAK) -> void:
	var t := T(x, 0, z, yaw)
	f.box("wood", t * T(0, 0.45, 0), Vector3(w, 0.05, 0.36), col)
	for s in [-1.0, 1.0]: f.box("wood", t * T(s * (w * 0.5 - 0.15), 0.22, 0), Vector3(0.06, 0.44, 0.32), col * 0.8)
	hard(t * Vector3(0, 0.24, 0), Vector3(w, 0.48, 0.36), yaw)
