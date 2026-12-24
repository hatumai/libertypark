extends Node3D
## Red squirrels in the conifers, ducks and geese on the pond, dogs, and popcorn for all of them.

var rng := RandomNumberGenerator.new()
var squirrels: Array[Dictionary] = []
var birds: Array[Dictionary] = []
var dogs: Array[Dictionary] = []
var corn: Array[Dictionary] = []
var t := 0.0
var _call := 8.0
var _corn_mesh: Mesh


func build(crowd: Node) -> void:
	rng.seed = 77
	_squirrels(get_parent().get_node("World").tree_xf)
	_birds()
	_dogs(crowd)
	var b := MB.new()
	b.b("cloth", Vector3(0.007, 0.012, 0), Vector3(0.022, 0.02, 0.02), Color(0.99, 0.94, 0.78), 0.4)
	b.b("cloth", Vector3(-0.008, 0.012, 0.006), Vector3(0.018, 0.022, 0.018), Color(0.98, 0.90, 0.68), 1.1)
	_corn_mesh = b.mesh()
	for p in [Vector3(-60, 9, -120), Vector3(60, 9, 60), Vector3(-10, 9, 230)]: Game.loop_at("birds", self, p + Vector3(0, Game.h(p.x, p.z), 0), -8, 30.0, 220)
	Game.loop_at("water", self, Vector3(60, Game.water_level, 200), -22, 6.0, 40)


func _part(file: String, part: String) -> MeshInstance3D:
	var sc: Node = (load("res://assets/props/%s.glb" % file) as PackedScene).instantiate()
	var m: MeshInstance3D = sc.find_child(part, true, false).duplicate()
	m.owner = null
	sc.free()
	m.visibility_range_end = 70
	return m


func _squirrels(trees: Array) -> void:
	var pines := trees.filter(func(q): return q[1].begins_with("pine"))
	# start with the ones people will actually walk past
	var hubs := [Vector2(83, 112), Vector2(30, 140), Vector2(-39, 99), Vector2(-7, 113), Vector2(0, -60), Vector2(0, -250), Vector2(40, 200), Vector2(-150, 0), Vector2(120, 60)]
	for i in 22:
		var hub: Vector2 = hubs[i % hubs.size()]
		pines.sort_custom(func(a, b): return Vector2(a[0].origin.x, a[0].origin.z).distance_to(hub) < Vector2(b[0].origin.x, b[0].origin.z).distance_to(hub))
		var tr: Transform3D = pines[(i / hubs.size()) * 2 + i % 2][0]
		var n := Node3D.new()
		add_child(n)
		var sit := _part("squirrel", "sit")
		var run := _part("squirrel", "run")
		n.add_child(sit)
		n.add_child(run)
		var a := rng.randf() * TAU
		n.position = Game.at(tr.origin.x + sin(a) * 3.0, tr.origin.z + cos(a) * 3.0)
		n.scale = Vector3.ONE * 1.15
		squirrels.append({"n": n, "sit": sit, "run": run, "tree": tr.origin, "r": 0.32 * tr.basis.get_scale().x, "st": "sit", "t": rng.randf() * 4.0, "to": n.position, "a": a, "up": 0.0})


func _sq(s: Dictionary, d: float, me: Vector3, my_speed: float) -> void:
	var n: Node3D = s.n
	s.t -= d
	var gap := n.global_position.distance_to(me)
	if gap > 90.0: return
	var scare := gap < (4.5 if my_speed > 2.5 else 2.2)
	var food := _corn_near(n.global_position, 16.0)
	match s.st:
		"sit":
			n.rotation.x = 0.0
			if scare: _flee(s, me)
			elif food: s.to = food.p; s.st = "run"; s.food = food
			elif s.t < 0.0:
				var a := rng.randf() * TAU
				var r := rng.randf_range(1.2, 7.0)
				s.to = Game.at(s.tree.x + sin(a) * r, s.tree.z + cos(a) * r)
				s.st = "run"
				s.food = null
		"run", "flee":
			if s.st == "run" and scare: _flee(s, me)
			var to: Vector3 = s.to - n.position
			to.y = 0
			var v := 4.6 if s.st == "flee" else 2.7
			if to.length() < v * d + 0.12:
				if s.st == "flee":
					s.st = "climb"
					s.up = 0.0
					s.t = rng.randf_range(5, 9)
				else:
					s.st = "sit"
					s.t = rng.randf_range(1.5, 6.0)
					if s.get("food") and s.food in corn: _eat(s.food); s.t = 4.0
					s.food = null
			else:
				var q := n.position + to.normalized() * v * d
				n.position = Game.at(q.x, q.z, absf(sin(t * 13.0 + s.a)) * 0.07)
				n.rotation = Vector3(cos(t * 13.0 + s.a) * 0.25, atan2(to.x, to.z), 0)
		"climb":
			# nose up on the trunk, spiralling round to the far side
			var target := 5.5 if gap < 6.0 else 3.0
			var dy := clampf(target - s.up, -1.0, 1.0)
			if s.t > 0.0: s.up += signf(dy) * minf(absf(dy), 2.6 * d) * float(fmod(t + s.a, 1.1) < 0.75)
			else: s.up -= 1.8 * d
			var a: float = s.a + s.up * 0.35
			var out := Vector3(sin(a), 0, cos(a))
			n.position = Vector3(s.tree.x, s.tree.y + s.up, s.tree.z) + out * (s.r + 0.03)
			var f := Vector3.UP if s.t > 0.0 else Vector3.DOWN
			n.basis = Basis(out.cross(f).normalized() * -1.0, out, f).orthonormalized().scaled(Vector3.ONE * 1.15)
			if s.up < 0.05 and s.t <= 0.0:
				s.st = "sit"
				s.t = 2.0
				n.rotation = Vector3(0, a, 0)
	var moving: bool = s.st != "sit"
	s.run.visible = moving
	s.sit.visible = not moving
	if not moving: s.sit.scale.y = 1.0 + sin(t * 9.0 + s.a) * 0.012


func _flee(s: Dictionary, me: Vector3) -> void:
	s.a = atan2(s.tree.x - me.x, s.tree.z - me.z)
	s.to = Game.at(s.tree.x + sin(s.a) * s.r, s.tree.z + cos(s.a) * s.r)
	s.st = "flee"
	s.food = null
	if rng.randf() < 0.5: Game.play_at("squirrel", s.n.global_position, -6, rng.randf_range(0.95, 1.15), 30)


## Soft rings on the water around a floating bird.
func _ripple() -> Mesh:
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var r := Vector2(x - 31.5, y - 31.5).length() / 32.0
			var a := maxf(0.0, sin(r * 22.0)) * smoothstep(1.0, 0.45, r) * 0.38
			im.set_pixel(x, y, Color(0.86, 0.92, 0.95, a))
	im.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.2
	m.render_priority = 1
	var q := PlaneMesh.new()
	q.size = Vector2(0.62, 0.72)
	q.material = m
	return q


func _birds() -> void:
	var ripple := _ripple()
	for i in 26:
		var goose := i >= 18
		var n := Node3D.new()
		add_child(n)
		n.add_child(_part("goose", "goose") if goose else _part("duck", "drake" if i % 2 else "hen"))
		n.get_child(0).visibility_range_end = 110
		var p := Vector2.ZERO
		for k in 300:
			p = [Vector2(40, 200), Vector2(75, 200), Vector2(20, 225), Vector2(110, 205)][i % 4] + Vector2(rng.randf_range(-16, 16), rng.randf_range(-16, 16))
			var dep := Game.lake_depth(p)
			if goose and i % 2 and dep < -2.0 and dep > -9.0 and Game.surface(p.x, p.y) == "grass": break
			if not (goose and i % 2) and dep > 1.2 and dep < 9.0 and not Game.on_dock(p, 1.5): break
		var ring := MeshInstance3D.new()
		ring.mesh = ripple
		ring.top_level = true
		ring.visibility_range_end = 60
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(ring)
		birds.append({"ring": ring, "n": n, "goose": goose, "p": p, "home": p, "to": p, "yaw": rng.randf() * TAU, "t": rng.randf() * 5.0, "ph": rng.randf() * TAU})


func _bird(b: Dictionary, d: float) -> void:
	b.t -= d
	var food: Variant = _corn_near(Vector3(b.p.x, Game.water_level, b.p.y), 24.0)
	if food: b.to = Vector2(food.p.x, food.p.z)
	elif b.t < 0.0:
		b.t = rng.randf_range(5, 14)
		var q: Vector2 = b.home + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8))
		if (Game.lake_depth(q) > 1.0) == (Game.lake_depth(b.home) > 0.0) and not Game.on_dock(q, 0.8): b.to = q
	var to: Vector2 = b.to - b.p
	var wet := Game.surface(b.p.x, b.p.y) == "water"
	if to.length() > 0.25:
		b.yaw = lerp_angle(b.yaw, atan2(to.x, to.y), minf(1.0, d * 2.0))
		var nx: Vector2 = b.p + Vector2(sin(b.yaw), cos(b.yaw)) * d * ((1.1 if food else 0.4) if wet else (0.9 if food else 0.35))
		if not Game.on_dock(nx, 0.1): b.p = nx
	elif food:
		_eat(food)
		if rng.randf() < 0.7: Game.play_at("duck", b.n.global_position, -6, 0.7 if b.goose else rng.randf_range(0.95, 1.1), 40)
	# float with the belly under and, for geese, the legs well out of sight
	var float_y: float = Game.water_level - (0.27 if b.goose else 0.045) + sin(t * 1.6 + b.ph) * 0.008
	var y: float = lerpf(b.n.position.y, float_y if wet else Game.h(b.p.x, b.p.y), minf(1.0, d * 5.0)) if b.get("set") else (float_y if wet else Game.h(b.p.x, b.p.y))
	b.set = true
	b.ring.visible = wet
	if wet:
		var speed := minf(to.length() * 2.0, 1.0)
		var grow := 1.0 + 0.06 * sin(t * 2.3 + b.ph)
		b.ring.global_transform = Transform3D(Basis(Vector3.UP, b.yaw).scaled_local(Vector3(grow, 1, grow * (1.0 + speed * 0.9)) * (1.7 if b.goose else 1.0)), Vector3(b.p.x, Game.water_level + 0.012, b.p.y) - Vector3(sin(b.yaw), 0, cos(b.yaw)) * speed * 0.16)
	b.n.position = Vector3(b.p.x, y, b.p.y)
	b.n.rotation = Vector3(0.0 if wet else sin(t * 2 + b.ph) * 0.05, b.yaw, 0.0 if wet or to.length() < 0.25 else sin(t * 11 + b.ph) * 0.09)


func _dogs(crowd: Node) -> void:
	var c := Vector2(Game.data.pit[0], Game.data.pit[1])
	var walkers: Array = crowd.npcs.filter(func(n): return n.route.size() > 1 and n.who in ["college", "gramps", "halter", "hippie"])
	for q in [["dog_lab", c + Vector2(-9.2, 5.0), null], ["dog_black", c + Vector2(12.5, 4.0), null], ["dog_brown", Vector2(70, 9), "fetch"], ["dog_lab", Vector2.ZERO, "w0"], ["dog_brown", Vector2.ZERO, "w1"]]:
		var n := Node3D.new()
		add_child(n)
		n.add_child(_part(q[0], "body"))
		var legs := []
		for i in 4:
			var l := _part(q[0], "leg")
			l.position = Vector3(0.075 * (1 if i % 2 else -1), 0.46, 0.30 if i < 2 else -0.34)
			n.add_child(l)
			legs.append(l)
		var who: Node3D = null
		if q[2] is String and q[2].begins_with("w") and walkers.size(): who = walkers[int(q[2][1]) % walkers.size()]
		n.position = Game.at(q[1].x, q[1].y)
		n.rotation.y = rng.randf() * TAU
		if who: n.position = who.global_position + Vector3(0.8, 0, 0)
		dogs.append({"n": n, "legs": legs, "with": who, "fetch": q[2] == "fetch", "ph": 0.0, "home": n.position})
		if q[2] == null: Game.add_interact(n, Vector3(0, 0.5, 0), 1.9, "Pet the dog", func(): Game.say("Tail goes like a windshield wiper. The bandana smells like campfire.", "", 4.0))


## A dog with a story, for the lost dog quest. Made once, then only moved.
var _kevin: Dictionary
func quest_dog(at: Vector2, action: Callable, label: Callable) -> Dictionary:
	if _kevin.is_empty():
		var n := Node3D.new()
		add_child(n)
		n.add_child(_part("dog_brown", "body"))
		var legs := []
		for i in 4:
			var l := _part("dog_brown", "leg")
			l.position = Vector3(0.075 * (1 if i % 2 else -1), 0.46, 0.30 if i < 2 else -0.34)
			n.add_child(l)
			legs.append(l)
		_kevin = {"n": n, "legs": legs, "with": null, "fetch": false, "ph": 0.0, "home": Vector3.ZERO}
		dogs.append(_kevin)
	_kevin.with = null
	_kevin.n.position = Game.at(at.x, at.y)
	_kevin.n.rotation.y = 1.0
	Game.drop_interacts(_kevin.n)
	Game.add_interact(_kevin.n, Vector3(0, 0.5, 0), 2.6, label, action)
	return _kevin


func _dog(g: Dictionary, d: float) -> void:
	var n: Node3D = g.n
	var to := Vector3.ZERO
	var v := 1.3
	if g.with:
		var w: Node3D = g.with
		to = w.global_transform * Vector3(0.75, 0, 0.35) - n.position
		if w == Game.player:
			# comes along behind you, and waits on the bank if you go boating
			to = w.global_position - n.position
			to.y = 0
			to -= to.limit_length(1.3)
			v = clampf(to.length() * 1.6, 0.0, 7.5)
			var ahead := n.position + to.normalized() * 0.6
			if Game.surface(ahead.x, ahead.z) == "water": to = Vector3.ZERO
		else: v = clampf(to.length() * 1.6, 0.0, 3.0)
	elif g.fetch:
		var k := fmod(t, 9.8)
		to = (Game.at(64, 11) if k > 4.9 else Game.at(78, 7)) - n.position
		v = 4.2
	to.y = 0
	if to.length() > 0.25:
		n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x, to.z), minf(1.0, d * 6.0))
		var q := n.position + to.normalized() * minf(v * d, to.length())
		n.position = Game.at(q.x, q.z, absf(sin(g.ph)) * 0.03 * v * 0.4)
		g.ph += d * (5.5 + v * 2.6)
		for i in 4: g.legs[i].rotation.x = sin(g.ph + (0.0 if i in [0, 3] else PI)) * clampf(v * 0.3, 0.1, 0.75)
	else:
		for i in 4: g.legs[i].rotation.x *= 0.9
	n.get_child(0).rotation.y = sin(t * 9.0) * 0.03


func toss(from: Vector3, vel: Vector3) -> void:
	for i in 5:
		var m := MeshInstance3D.new()
		m.mesh = _corn_mesh
		add_child(m)
		m.global_position = from
		corn.append({"m": m, "v": vel + Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.4, 0.4), rng.randf_range(-0.7, 0.7)), "p": from, "down": false, "t": 40.0})


func _corn_near(p: Vector3, r: float) -> Variant:
	var best = null
	for c in corn:
		if not c.down: continue
		var l := Vector2(c.p.x - p.x, c.p.z - p.z).length()
		if l < r:
			r = l
			best = c
	return best


func _eat(c: Dictionary) -> void:
	corn.erase(c)
	c.m.queue_free()


func _process(d: float) -> void:
	t += d
	if Game.player == null: return
	var me: Vector3 = Game.player.global_position
	for c in corn.duplicate():
		if not c.down:
			c.v.y -= 9.8 * d
			c.p += c.v * d
			var y := Game.water_level if Game.surface(c.p.x, c.p.z) == "water" else Game.h(c.p.x, c.p.z)
			if c.p.y < y:
				c.p.y = y
				c.down = true
			c.m.global_position = c.p
		c.t -= d
		if c.t < 0.0: _eat(c)
	var sp: float = Vector2(Game.player.velocity.x, Game.player.velocity.z).length()
	for s in squirrels: _sq(s, d, me, sp)
	for b in birds:
		if Vector2(me.x, me.z).distance_to(b.p) < 120.0: _bird(b, d)
	for g in dogs: _dog(g, d)
	_call -= d
	if _call < 0.0:
		_call = rng.randf_range(35, 90)
		Game.play_at("peacock", Vector3(-95, 8, 270), 2.0, rng.randf_range(0.95, 1.05), 260)
