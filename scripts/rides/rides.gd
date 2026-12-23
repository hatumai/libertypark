extends Node3D
## Places the rides, the boat dock and the stand. Positions follow the mapped plaza and pier;
## which ride sat on which spot in 2000 is a guess.

func build(crowd: Node) -> void:
	for q in [["ferris", -56, 151], ["carousel", -70, 120], ["swings", -42, 119.5]]:
		var r: Ride = load("res://scripts/rides/%s.gd" % q[0]).new()
		r.name = q[0].capitalize()
		add_child(r)
		r.position = Game.at(q[1], q[2])
		r.build(crowd)
	_stand(crowd)
	_dock(crowd)
	Game.loop_at("kids", self, Game.at(-48, 138, 1.5), -14, 5.0, 60)


func _stand(crowd: Node) -> void:
	var b := MB.new()
	var o := Game.at(-27, 143.6)
	var red := Color(0.74, 0.14, 0.12)
	var cream := Color(0.94, 0.90, 0.80)
	b.b("paint", Vector3(0, 0.55, -1.2), Vector3(4.2, 1.1, 0.12), red)
	b.b("paint", Vector3(0, 1.45, 1.2), Vector3(4.2, 2.9, 0.12), cream)
	for s in [-1, 1]:
		b.b("paint", Vector3(s * 2.05, 1.45, 0), Vector3(0.12, 2.9, 2.5), cream)
		b.b("paint", Vector3(s * 1.95, 1.8, -1.2), Vector3(0.16, 1.6, 0.14), cream)
	b.b("wood", Vector3(0, 1.12, -1.32), Vector3(4.2, 0.05, 0.42), Color(0.72, 0.58, 0.40))
	b.b("paint", Vector3(0, 2.92, 0), Vector3(4.6, 0.10, 2.9), Color(0.85, 0.84, 0.80))
	for i in 12:
		var x := -2.3 + i * 4.6 / 12
		var c := red if i % 2 else cream
		b.quad("cloth", Vector3(x, 2.95, -1.3), Vector3(x + 4.6 / 12, 2.95, -1.3), Vector3(x + 4.6 / 12, 2.25, -2.5), Vector3(x, 2.25, -2.5), c)
		b.quad("cloth", Vector3(x + 4.6 / 12, 2.95, -1.3), Vector3(x, 2.95, -1.3), Vector3(x, 2.25, -2.5), Vector3(x + 4.6 / 12, 2.25, -2.5), c.darkened(0.2))
	# popcorn cart glass and syrup bottles
	b.b("gloss", Vector3(-1.3, 1.30, -1.0), Vector3(0.7, 0.3, 0.5), red)
	b.b("glass", Vector3(-1.3, 1.72, -1.0), Vector3(0.66, 0.55, 0.46), Color.WHITE)
	b.b("cloth", Vector3(-1.3, 1.58, -1.0), Vector3(0.6, 0.22, 0.4), Color(0.98, 0.90, 0.62))
	b.b("gloss", Vector3(-1.3, 2.05, -1.0), Vector3(0.74, 0.1, 0.54), red)
	for i in 7: b.tube("gloss", Vector3(0.1 + i * 0.16, 1.15, -1.05), Vector3(0.1 + i * 0.16, 1.42, -1.05), 0.045, 0.03, Color.from_hsv(i * 0.14, 0.85, 0.85), 8)
	b.node(self, o, true)
	for t in [["POPCORN  1.25    SNOW CONE  1.50", 2.75, 72, Color(0.98, 0.95, 0.86)]]:
		var l := Label3D.new()
		l.text = t[0]
		l.font = load("res://assets/fonts/barlow-600.woff2")
		l.font_size = t[2]
		l.pixel_size = 0.005
		l.modulate = cream
		l.outline_size = 0
		l.rotation.y = PI
		l.position = o + Vector3(0, 0.62, -1.28)
		l.shaded = false
		add_child(l)
	crowd.add("vendor", "stand", -27.2, 143.6 - 0.4, PI, "Stand worker", ["Eighteen summers I have run this stand. I have seen everything twice.", "Popcorn is for you, not the squirrels. But I am not the squirrel police."])
	for it in [["popcorn", 1.25, -1.3, "Buy popcorn ($1.25)"], ["snowcone", 1.50, 0.7, "Buy a snow cone ($1.50)"]]:
		var n := Node3D.new()
		n.position = o + Vector3(it[2], 0, -2.4)
		add_child(n)
		Game.add_interact(n, Vector3(0, 1.1, 0), 1.6, it[3], func():
			if not Game.spend(it[1]): return
			Game.bag[it[0]] += 12 if it[0] == "popcorn" else 1
			Game.play_at("coin", n.global_position)
			Game.money_changed.emit()
			Game.say("Fresh batch. Press F to toss some to the birds and squirrels." if it[0] == "popcorn" else "Tiger's blood, good choice. It will be on your shirt by the pond.", "Stand worker", 5.0))
	for q in [["girl", -25.2, 139.6, 0.2], ["dad", -24.4, 139.0, -0.1], ["skater", -28.6, 138.8, 0.1]]: crowd.add(q[0], "stand2", q[1], q[2], q[3])


func _dock(crowd: Node) -> void:
	var b := MB.new()
	var a := Vector2(Game.DOCK[0].x, Game.DOCK[0].y)
	var c := Vector2(Game.DOCK[1].x, Game.DOCK[1].y)
	var dir := (c - a).normalized()
	var yaw := atan2(dir.x, dir.y)
	var L := a.distance_to(c)
	var y := Game.dock_y()
	var mid := (a + c) / 2
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(mid.x, y, mid.y))
	var wood := Color(0.52, 0.45, 0.37)
	var n := int(L / 0.16)
	for i in n: b.box("wood", xf * Transform3D(Basis(), Vector3(0, -0.03, -L / 2 + (i + 0.5) * L / n)), Vector3(Game.DOCK_W, 0.05, 0.148), wood.lightened(fmod(i * 0.37, 0.14)))
	for s in [-1, 1]:
		b.box("wood", xf * Transform3D(Basis(), Vector3(s * (Game.DOCK_W / 2 - 0.1), -0.13, 0)), Vector3(0.1, 0.18, L), wood.darkened(0.3))
		for i in 5:
			var p := xf * Vector3(s * (Game.DOCK_W / 2 - 0.02), 0, -L / 2 + 0.3 + i * (L - 0.6) / 4)
			b.tube("wood", p - Vector3(0, 1.8, 0), p + Vector3(0, 0.55, 0), 0.09, 0.09, wood.darkened(0.2), 8)
	b.node(self)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(Game.DOCK_W, 0.4, L + 2.0)
	cs.shape = bx
	sb.add_child(cs)
	add_child(sb)
	sb.transform = xf * Transform3D(Basis(), Vector3(0, -0.2, -0.6))
	# rental hut
	var h := MB.new()
	var hx := Transform3D(Basis(Vector3.UP, yaw + PI / 2), Game.at(a.x + 3.2, a.y - 4.2))
	h.box("wood", hx * Transform3D(Basis(), Vector3(0, 1.2, 0)), Vector3(2.4, 2.4, 2.0), Color(0.42, 0.55, 0.52))
	h.box("paint", hx * Transform3D(Basis(), Vector3(0, 1.5, -1.0)), Vector3(1.5, 0.9, 0.08), Color(0.12, 0.13, 0.13))
	h.box("wood", hx * Transform3D(Basis(), Vector3(0, 1.02, -1.15)), Vector3(1.8, 0.05, 0.4), wood)
	h.box("wood", hx * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 2.5, 0)), Vector3(3.0, 0.1, 2.9), Color(0.30, 0.26, 0.22))
	h.node(self, Vector3.ZERO, true)
	var l := Label3D.new()
	l.text = "PADDLEBOATS"
	l.font = load("res://assets/fonts/shrikhand-400.woff2")
	l.font_size = 64
	l.pixel_size = 0.005
	l.modulate = Color(0.95, 0.90, 0.75)
	l.outline_size = 0
	l.transform = hx * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 2.13, -1.02))
	add_child(l)
	var hp := hx * Vector3(1.9, 0, -1.4)
	crowd.add("college", "stand2", hp.x, hp.z, yaw + 2.4, "Boat dock kid", ["Four bucks a half hour. Any color, they all steer the same: badly.", "Seven boats, one summer job, zero shade."])
	var boats: Array = []
	var spots := [["red", 1, 3.0], ["blue", 1, 0.2], ["yellow", -1, 3.0], ["green", -1, 0.2]]
	for s in spots:
		var p := xf * Vector3(s[1] * (Game.DOCK_W / 2 + 1.25), 0, s[2])
		if Game.lake_depth(Vector2(p.x, p.z)) < 1.3: continue
		var bo := PaddleBoat.new()
		add_child(bo)
		bo.build(s[0], p.x, p.z, yaw, crowd)
		boats.append(bo)
	for s in [["yellow", 70, 240, 1.0, ["dad", "girl"]], ["blue", 120, 220, 2.0, ["halter", "skater"]], ["red", 60, 300, 0.0, ["raver", "raverboy"]], ["green", 95, 205, 4.0, ["gramps", "abuela"]]]:
		# nearest open water to the wished spot
		var at := Vector2(s[1], s[2])
		var r := 0.0
		while Game.lake_depth(at) < 6.0 and r < 60.0:
			r += 1.0
			at = Vector2(s[1], s[2]) + Vector2.from_angle(r * 2.4) * r
		var bo := PaddleBoat.new()
		add_child(bo)
		bo.build(s[0], at.x, at.y, s[3], crowd, s[4])
		boats.append(bo)
	for bo in boats: bo.all = boats
