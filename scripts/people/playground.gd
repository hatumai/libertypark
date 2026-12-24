extends Node3D
## Kids on the playground in the northeast corner: on the swings, down the slide, round and round.

const C := Vector2(148, -312)
var _swings := []
var _sliders := []
var _t := 0.0


func build(crowd: Node) -> void:
	var o := Game.at(C.x, C.y)
	var who := ["girl", "", "boy", "kid2"]
	for i in 4:
		var piv := Node3D.new()
		piv.position = o + Vector3(-2.6 + i * 1.7, 2.7, 0)
		add_child(piv)
		var m := MB.new()
		for s in [-0.24, 0.24]: m.tube("metal", Vector3(s, 0, 0), Vector3(s, -2.2, 0), 0.008, 0.008, Color(0.5, 0.5, 0.5), 4, false)
		m.b("gloss", Vector3(0, -2.22, 0), Vector3(0.52, 0.03, 0.2), Color(0.08, 0.08, 0.08))
		m.node(piv, Vector3.ZERO, false, 120.0)
		if who[i] != "": crowd.put(piv, who[i], "bench", Transform3D(Basis(), Vector3(0, -2.66, 0.05)))
		_swings.append([piv, 0.0 if who[i] == "" else randf_range(0.45, 0.8), 2.05 + 0.07 * i, i * 1.9])
	# two of them take turns on the slide: up the ladder, down on their bottoms, round again
	for i in 2:
		var n: NPC = crowd.add(["boy", "girl"][i], "walk", C.x - 4, C.y + 6, 0.0)
		n.set_process(false)
		_sliders.append([n, i * 5.5, ""])
	# tag, with nobody quite sure who is it
	for i in 5:
		var r: Array[Vector3] = []
		for k in 9:
			var a := TAU * k / 9.0 + i * 0.35
			var far := 5.5 + 2.2 * sin(k * 2.7 + i * 0.8)
			r.append(Vector3(C.x + 11 + cos(a) * far * 1.2, 0, C.y + 2 + sin(a) * far))
		var n: NPC = crowd.add(["kid2", "boy", "girl", "kid2", "boy"][i], "jog", r[0].x, r[0].z, 0.0)
		n.rate = 0.9 + 0.05 * i
		n.walk(r, "jog")
	for q in [["mom", "stand2", -7.0, 3.0, 1.3], ["dad", "talk", -7.8, 4.4, 2.0], ["girl", "clap", -3.4, 7.6, 1.7], ["kid2", "danceA", 1.0, 9.0, 0.0], ["gramps", "bench", 0, 0, 0]]:
		if q[1] == "bench": continue
		crowd.add(q[0], q[1], C.x + q[2], C.y + q[3], q[4], "")


func _process(d: float) -> void:
	_t += d
	var cam := get_viewport().get_camera_3d()
	if cam == null or Vector2(cam.global_position.x, cam.global_position.z).distance_to(C) > 130.0: return
	for s in _swings: s[0].rotation.x = sin(_t * s[2] + s[3]) * s[1]
	var o := Game.at(C.x, C.y) + Vector3(-1, 0, 6)
	for s in _sliders:
		var n: NPC = s[0]
		if n.busy: continue
		var u := fmod(_t + s[1], 11.0)
		var act := "walk"
		var p := Vector3.ZERO
		var yaw := PI / 2
		if u < 1.8: p = Vector3(-1.05, 0, 0).lerp(Vector3(-0.68, 1.74, 0), u / 1.8)                 # ladder
		elif u < 2.8:
			p = Vector3(-0.5, 1.74, 0).lerp(Vector3(0.5, 1.74, 0), u - 1.8)
		elif u < 4.0:
			act = "bench"
			var k := pow((u - 2.8) / 1.2, 1.7)
			p = Vector3(0.75, 1.30, 0).lerp(Vector3(3.1, -0.36, 0), k)
		else:
			# back round the outside to the ladder
			var path := [Vector3(3.5, 0, 0), Vector3(3.2, 0, 1.7), Vector3(0, 0, 2.3), Vector3(-2.2, 0, 1.6), Vector3(-1.7, 0, 0), Vector3(-1.05, 0, 0)]
			var w := (u - 4.0) / 7.0 * (path.size() - 1)
			var i := mini(int(w), path.size() - 2)
			p = path[i].lerp(path[i + 1], w - i)
			var to: Vector3 = path[i + 1] - path[i]
			yaw = atan2(to.x, to.z)
			p.y = Game.h(o.x + p.x, o.z + p.z) - o.y
		if s[2] != act:
			s[2] = act
			n.play(act, 0.2)
		n.global_position = o + p
		n.rotation.y = lerp_angle(n.rotation.y, yaw, minf(1.0, d * 8.0))
