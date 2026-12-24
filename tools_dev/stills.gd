extends "res://tools_dev/play.gd"
## Dev only: sets up a scene and takes its picture without waiting. --stills --only=...
func shot(n: String, k := 2):
	for i in k: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out + n + ".png")
	print("snap ", n, " ", Time.get_ticks_msec(), "  tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))

func on(nm: String, idx: int, ang: float):
	var r: Ride = m.get_node("Rides/" + nm)
	r.angle = ang; r._seat = idx; r.state = 3; r.clock = 5; r.omega = r.cruise
	pl.mount(r.seats[idx], r.seat_off, r.seat_anim, r); r._mounted = true; pl._ease = 0.99
	return r

func _ready():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7)
	m = get_parent(); pl = m.player
	var L := only.split(",")
	if "title" in L: await shot("title", 6)
	m.menu.start.emit()
	m.hud._msg_t = 0; m.hud._money_t = 0
	await get_tree().process_frame
	for t in L:
		if t == "title": continue
		if t.begins_with("h/"): await hall(t.split("/")[1], t.split("/")[2])
		elif t.begins_with("d/"): await dusk(float(t.split("/")[1]) / 100.0, t.split("/")[2])
		elif t.begins_with("q/"): await sunday(t.split("/")[1])
		elif t.begins_with("x/"): await exhibit(t.split("/")[1])
		else: await call("s_" + t)
	get_tree().quit()

func s_start(): await shot("start")
func s_circle():
	var b: Node = m.get_node("Bongos"); var p: Vector3 = b.global_transform * Vector3(0, 0, -2.4)
	await go(p.x, p.z, Vector2(83,112)); await shot("circle")
func s_bongo():
	var b: Node = m.get_node("Bongos"); b.sit(); pl._ease = 0.99
	for i in 6: b.hit(["low","high"][i%2]); await get_tree().process_frame
	await shot("bongo", 1); b.leave()
func s_ferris(): await go(-45, 138, Vector2(-56,151)); pl.pitch = .22; await shot("ferris")
func s_ftop():
	on("Ferris", 0, PI/2 - .1); await shot("ftop"); pl.third = true; pl.look = 0.9; await shot("ftop3", 2); pl.third = false
	var r = m.get_node("Rides/Ferris"); r._mounted = false; pl.dismount(r.gate); r.state = 0
func s_carousel(): await go(-59, 133, Vector2(-70,120)); pl.pitch = .06; await shot("carousel")
func s_cride():
	on("Carousel", 0, 1.0); await shot("cride"); pl.third = true; pl.look=.7; await shot("cride3", 2); pl.third = false
	var r = m.get_node("Rides/Carousel"); r._mounted = false; pl.dismount(r.gate); r.state = 0
func s_swings(): await go(-36, 131, Vector2(-42,119)); pl.pitch = .15; await shot("swings")
func s_stand(): await go(-28, 138.2, Vector2(-27,143)); await shot("stand")
func s_dock(): await go(29, 184, Vector2(60,215)); await shot("dock")
func s_boat():
	var b = Game.interactables.filter(func(i): return i.node is PaddleBoat)[1].node
	b.position = Vector3(62, b.position.y, 215); b.rotation.y = 0.6; b.paid = true; b._board(); pl._ease=.99
	await shot("boat"); pl.third = true; pl.look = 0.8; await shot("boat3", 2); pl.third = false
	b.driver = ""; pl.dismount(Vector3(20, Game.h(20,180), 180))
func s_disc():
	await go(14, 60, Vector2(3, 0)); m.hud.discman.toggle(); pl.third = true; pl.yaw += 2.6; await shot("disc"); pl.third = false
	m.hud.set_camcorder(true); await go(30, 100, Vector2(83,112)); await shot("camcorder"); m.hud.set_camcorder(false); m.hud.discman.toggle()
func s_squirrel():
	var w = m.get_node("Wildlife"); var s = w.squirrels[0]; s.t = 60.0
	var p: Vector3 = s.n.position; await go(p.x + 1.3, p.z + 1.0, Vector2(p.x, p.z)); s.st = "sit"; pl.pitch = -.7
	w.set_process(false); pl.cam.fov = 45; await shot("squirrel")
	s.st="climb"; s.up=1.2; s.t=5.0; s.a = 0.6; w._sq(s, .01, Vector3.ZERO + s.n.position + Vector3(3,0,0), 0.0)
	await go(s.tree.x + 1.6, s.tree.z + 1.6, Vector2(s.tree.x, s.tree.z)); pl.pitch = -.05; await shot("climb"); w.set_process(true); pl.cam.fov = 70
func s_birds():
	var w = m.get_node("Wildlife"); var b = w.birds[19]; await go(b.p.x + 2.5, b.p.y - 2.5, b.p); pl.pitch = -.25; await shot("birds")
func s_dogs():
	var w = m.get_node("Wildlife"); var p = w.dogs[0].n.position; await go(p.x - 1.8, p.z + 1.8, Vector2(p.x,p.z)); pl.pitch=-.35; await shot("dogs")
func s_people():
	await go(25, 107, Vector2(24,112)); await shot("hacky"); await go(38, 99.5, Vector2(36,96)); pl.pitch=-.3; await shot("blanket")
	var c = m.get_node("Crowd").npcs.filter(func(n): return n.who == "cop")[0]; var q: Vector3 = c.global_transform * Vector3(2, 0, 2.6)
	await go(q.x, q.z, Vector2(c.position.x, c.position.z)); await shot("cop", 1)
	await go(49,80.5, Vector2(52,78)); await shot("guitar"); await go(50,-292, Vector2(53,-299)); await shot("party")
const P := {"chase":[-12,14,-41,0],"fountain":[9,44,-3,68],"mill":[-4,222,-22,236],"green":[-34,84,-59,65],"pool":[-128,40,-165,64],"play_g":[132,-300,150,-314],"youth":[12,-104,29,-118],"prom":[3,-200,3,-100],"gate":[3,-398,3,-300],"tennis":[-120,-20,-143,-70],"plaza":[-6,136,-56,151]}
func s_placesa(): await places(["chase","fountain","mill","green","pool"])
func s_placesb(): await places(["play_g","gate","tennis","plaza","youth"])
func places(l):
	for k in l: await go(P[k][0],P[k][1],Vector2(P[k][2],P[k][3])); await shot(k)
func s_vendor(): await go(66, 110, Vector2(67.5,113.5)); pl.pitch=-.25; await shot("vendor")

func s_swim():
	var w = m.get_node("Wildlife")
	for q in [[18, "goose_swim"]]:
		var b = w.birds[q[0]]; b.t = 99.0; b.to = b.p + Vector2(3, 0)
		pl.active = false; pl.global_position = Vector3(b.p.x, 5, b.p.y + 6); pl.body.root.visible = false
		pl.cam.fov = 40
		for i in 4: await get_tree().process_frame
		var at = Vector3(b.p.x, Game.water_level + .1, b.p.y)
		pl.cam.look_at_from_position(at + Vector3(.6, .75, 2.2), at); await shot(q[1])
func s_probe():
	var b = m.get_node("Wildlife").birds[18]; print("bird ", b.p, " depth ", Game.lake_depth(b.p))
	for n in m.find_children("*", "GeometryInstance3D", true, false):
		var a: AABB = n.global_transform * n.get_aabb()
		if a.size.length() < 30 and Vector2(a.get_center().x, a.get_center().z).distance_to(b.p) < 5: print(n.get_path(), a.get_center(), a.size)
	for i in Game.lake.size():
		if Game.lake[i].distance_to(b.p) < 8: print(i, Game.lake[i])
func s_talk():
	var all: Array = m.get_node("Crowd").npcs
	for q in [["oldhippie","\"It's church\" regular"],["tiered","Craft seller"]]:
		var n = all.filter(func(x): return x.title == q[1])[0]
		var p: Vector3 = n.global_position + n.global_basis.z * 1.9
		await go(p.x, p.z, Vector2(n.global_position.x, n.global_position.z))
		if q[0] == "tiered": pl.pitch = -.35
		Game.talk.open(n); Game.talk.pick(0) if q[0] == "tiered" else null; Game.talk._t = 99
		await shot("talk_" + q[0], 4); Game.talk.close()
	var n2 = all.filter(func(x): return x.who == "halter" and x.route.size() > 1)[0]
	var p2: Vector3 = n2.global_position + n2.global_basis.z * 2.0
	await go(p2.x, p2.z, Vector2(n2.global_position.x, n2.global_position.z))
	Game.talk.open(n2); Game.talk.pick(4); Game.talk._t = 99; pl.cam.h_offset=0; await shot("talk_dance", 5)

func s_pause():
	m.hud.discman.toggle(); m.hud.discman.track = 5; await go(14, 60, Vector2(3, 0)); await shot("discnew")
	Game.finds.assign(["Hemp necklace", "Slice of birthday cake", "Kandi bracelet"]); m._pause(); await shot("pause"); m.menu.start.emit()

func s_quest():
	var n = m.get_node("Crowd").npcs.filter(func(x): return x.who == "halter" and x.route.size() > 1)[0]
	var p: Vector3 = n.global_position + n.global_basis.z * 2.0
	await go(p.x, p.z, Vector2(n.global_position.x, n.global_position.z))
	var b = Quests.all[0]; b.started = true; b.got = 325; b._bag = ["doubt"]
	Game.talk.open(n); Game.talk._t = 99; await shot("quest_ask", 4)
	Game.talk.pick(n.scripts.size())
	while not Game.talk.menu: Game.talk._next()
	Game.talk._t = 99; await shot("quest_reply", 3); Game.talk.close()
	m._pause(); await shot("quest_pause"); m.menu.start.emit()
	await go(-231.2, -125.6, Vector2(-233.4, -126.4)); pl.pitch = .1; await shot("quest_sign", 3)
	await go(-228, -119, Vector2(-233.4, -126.4)); await shot("quest_stop", 3)

func s_sign():
	await go(-231.4, -126.0, Vector2(-233.4, -126.1)); pl.pitch = .2; await shot("quest_sign", 3)

func s_quests():
	var gs := Quests.all.filter(func(q): return q.giver)
	for q in gs:
		var n: NPC = q.giver
		var f: Vector3 = n.global_position + n.global_basis.z * 5.0 + n.global_basis.x * 0.8
		await go(f.x, f.z, Vector2(n.global_position.x, n.global_position.z)); await shot("g_" + q.id, 3)
	for q in Quests.all: q.start()
	await go(9, 90, Vector2(40, 110)); await shot("q_all", 3)
	m._pause(); await shot("q_pause", 2); m.menu.start.emit()

func s_quests2():
	for q in Quests.all: if q is Overboard or q is LostDog: q.start()
	var o = Quests.all.filter(func(q): return q is Overboard)[0]
	var b = Game.interactables.filter(func(i): return i.node is PaddleBoat)[0].node
	b._board(); b.position = o.things[2].position + Vector3(5, 0, 2); b.rotation.y = -2.0; pl._ease = 0.99; pl.pitch = -.25; await shot("q_boat", 4)
	pl.dismount(Game.at(9, 90))
	var d = Quests.all.filter(func(q): return q is LostDog)[0]
	var p: Vector3 = d.dog.n.global_position
	await go(p.x + 2.2, p.z + 1, Vector2(p.x, p.z)); pl.pitch = -.3; await shot("q_dog", 3)

func s_quests3():
	for id in ["census", "lost_dog"]:
		var n: NPC = Quests.all.filter(func(q): return q.id == id)[0].giver
		var f: Vector3 = n.global_position + n.global_basis.z * 2.3 + n.global_basis.x * (0.8 if id == "census" else -0.8)
		await go(f.x, f.z, Vector2(n.global_position.x, n.global_position.z)); pl.pitch = -.25; await shot("h_" + id, 3)
	for q in Quests.all:
		if q.id in ["squabble", "noise", "every_ride"]: q.start()
	await go(9, 90, Vector2(40, 110)); await shot("h_marks", 3)
	await go(9, 90, Vector2(-40, 130)); await shot("h_marks2", 3)

func s_photo():
	var c = Quests.all.filter(func(q): return q is Census)[0]; c.start()
	var s = m.get_node("Wildlife").squirrels[2].n
	var p: Vector3 = s.global_position
	await go(p.x + 4.5, p.z + 1, Vector2(p.x, p.z)); p = s.global_position
	pl.yaw = atan2(-(p.x - pl.global_position.x), -(p.z - pl.global_position.z)); pl.pitch = -.25
	await get_tree().process_frame
	await m.hud._photo(); print("counted ", c.counted.size(), " ", m.hud._msg); await shot("photo", 2)

## The pictures used to compare a graphics change: light, ground, wood, people, water.
func s_look():
	await go(9, 90, Vector2(-14, 150)); await shot("walk")
	await s_circle()
	var n: NPC = Quests.people["Shauna"]
	var f: Vector3 = n.global_position + n.global_basis.z * 1.5
	n = m.get_node("Crowd").npcs.filter(func(x): return x.who == "tiered" and x.act == "stand2" or x.who == "halter" and x.route.size() > 1)[0]
	f = n.global_position + n.global_basis.z * 1.25 + n.global_basis.x * 0.3
	await go(f.x, f.z, Vector2(n.global_position.x, n.global_position.z)); pl.pitch = -.05; await shot("face")
	await go(29, 184, Vector2(60, 215)); pl.pitch = -.06; await shot("pond", 4)
	await go(24, 197.5, Vector2(40, 199)); pl.pitch = -.42; await shot("shore", 3)
	await go(-150, 52, Vector2(-168, 66)); pl.pitch = -.2; await shot("pool")
	await go(3, 40, Vector2(-3, 62)); pl.pitch = -.15; await shot("fountain")

## How long a frame takes, for comparing one version with another on the same machine.
func s_time():
	for q in [["walk", 9, 90, Vector2(-14, 150)], ["pond", 29, 184, Vector2(60, 215)]]:
		await go(q[1], q[2], q[3])
		for i in 3: await get_tree().process_frame
		var t := Time.get_ticks_msec()
		for i in 6: await get_tree().process_frame
		print("frame ", q[0], " ", (Time.get_ticks_msec() - t) / 6, " ms  tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))


func s_two():
	await go(9, 90, Vector2(-14, 150)); await shot("walk", 2)
	await go(24, 197.5, Vector2(40, 199)); pl.pitch = -.42; await shot("shore", 3)
	await s_circle()


func s_town():
	await go(-232, 455, Vector2(-222, 475)); await shot("t_store", 3)
	await go(-249, 60, Vector2(-262, -20)); await shot("t_500", 2)
	await go(-150, 540, Vector2(-100, 531)); await shot("t_sherman", 2)
	await go(212, 420, Vector2(260, 460)); await shot("t_700", 2)
	await go(290, 610, Vector2(300, 560)); await shot("t_ball", 2)


## One of each kind of house from its own front walk.
func s_house():
	var seen := {}
	for r in Game.town.buildings:
		if seen.has(r[6]) or absf(r[0]) > 400 or absf(r[1]) > 600 or int(r[7]) % 10 < 2: continue
		seen[r[6]] = true
		var f := Vector2(sin(r[4]), cos(r[4]))
		var p: Vector2 = Vector2(r[0], r[1]) + f * (r[3] * 0.5 + 9.0) + f.orthogonal() * 5.0
		await go(p.x, p.y, Vector2(r[0], r[1])); pl.pitch = 0.08; await shot("h_" + r[6], 2)


func s_cars():
	for i in 200: m.get_node("Traffic")._process(0.1)
	await go(212, 420, Vector2(240, 470)); pl.pitch = -.05; await shot("c_700", 2)
	await go(-233, 424, Vector2(-250, 460)); await shot("c_500", 2)
	await go(-150, 526, Vector2(-110, 531)); await shot("c_park", 2)
	var t: Traffic = m.get_node("Traffic")
	var i := 0
	for k in Traffic.KINDS:
		t.park(-20 + i * 3.2, -20, 0.5, k, i)
		i += 1
	await go(-12, -11, Vector2(-12, -20)); pl.pitch = -.12; await shot("c_kinds", 2)


func s_store():
	await go(-228, 458, Vector2(-216, 476)); await shot("st_out", 2)
	await go(-220.5, 470, Vector2(-214, 478)); await shot("st_front", 2)
	await go(-214.6, 476, Vector2(-203, 474)); pl.global_position.y = 2.62; await shot("st_in", 2)
	await go(-207, 477, Vector2(-211, 482)); pl.global_position.y = 2.62; await shot("st_dot", 2)
	await go(-205, 472.5, Vector2(-208, 468)); pl.global_position.y = 2.62; await shot("st_slush", 2)
	await go(-202.3, 477.2, Vector2(-201.5, 484)); pl.global_position.y = 2.62; await shot("st_back", 2)
	await go(-201.5, 473, Vector2(-203, 468)); pl.global_position.y = 2.62; await shot("st_cold", 2)


func s_newfolk():
	var cr: Node = m.get_node("Crowd")
	for q in [["raven", "stand2", -20.0], ["raven", "walk", -18.6], ["bear", "stand", -17.0], ["bear", "flowA", -15.4]]:
		var n: NPC = cr.add(q[0], q[1], q[2], -20, 0.0)
		n.set_process(false)
	await go(-17.7, -15.2, Vector2(-17.7, -20)); pl.pitch = -.12; await shot("nf_front", 2)
	await go(-17.7, -24.2, Vector2(-17.7, -20)); pl.pitch = -.12; await shot("nf_back", 2)
	await go(-20.4, -17.6, Vector2(-19.3, -20)); pl.pitch = -.1; await shot("nf_raven", 2)


func s_trip():
	var tr: Trip = m.get_node("Trip")
	Book.me.open(4); await shot("tr_book0", 2); Book.me.ask = true; await shot("tr_book", 1); Book.me._flip(false)
	tr.begin()
	for q in [["tr_a", 70.0, 30, 100, Vector2(80, 112)], ["tr_b", 300.0, 60, 95, Vector2(83, 112)], ["tr_c", 420.0, 20, 180, Vector2(90, 260)], ["tr_d", 520.0, 3, 40, Vector2(3, -100)]]:
		await go(q[2], q[3], q[4]); tr.t = q[1]; tr._next = 0.0
		for i in 14: await get_tree().process_frame
		await shot(q[0], 2)


func s_folk():
	print("people ", m.get_node("Crowd").npcs.size())
	await go(-14, 437, Vector2(-20.5, 442)); await shot("fo_lemon", 2)
	await go(-88, 437, Vector2(-100, 450)); await shot("fo_mow", 2)
	await go(276, 458, Vector2(300, 480)); await shot("fo_ball", 2)
	await go(-226, 474, Vector2(-216, 480)); await shot("fo_store", 2)
	await go(-150, 440, Vector2(-160, 452)); await shot("fo_merle", 2)
	await go(47, 137, Vector2(40, 131)); await shot("fo_fam", 2)
	await go(35, 106, Vector2(41, 109)); await shot("fo_raven", 2)
	await go(93, 120, Vector2(95.5, 125.5)); await shot("fo_bear", 2)


func s_folk2():
	await go(-17, 437.5, Vector2(-20.5, 442)); await shot("fo_lemon", 2)
	await go(-154, 442.5, Vector2(-157, 447)); await shot("fo_merle", 2)
	await go(-60, 442, Vector2(-90, 444)); await shot("fo_walk", 2)
	await go(-215, 440, Vector2(-160, 432)); for i in 60: await get_tree().process_frame
	await shot("fo_cars", 2)


func s_gl():
	await go(-214.6, 476, Vector2(-203, 474)); pl.global_position.y = 2.62; await shot("gl_in", 2)
	await go(-150, 440, Vector2(-215, 446)); await shot("gl_street", 2)
	var tr: Trip = m.get_node("Trip")
	tr.begin()
	for q in [["gl_a", 300.0, 45, 80, Vector2(83, 112)], ["gl_b", 430.0, 20, 180, Vector2(90, 260)]]:
		await go(q[2], q[3], q[4]); tr.t = q[1]; tr._next = 0.0
		for i in 14: await get_tree().process_frame
		await shot(q[0], 2)


## h/building/room: from the corner of a room across it. "*" does them all. "out" is the outside.
func hall(bid: String, rid: String):
	for bd in Game.places.buildings:
		if bd.id.begins_with("restroom") and bid == "*": continue
		if bd.id != bid and bid != "*": continue
		var h: Node3D = m.get_node("World").get_parent().get_node(String(bd.id).to_pascal_case())
		if rid == "out":
			var o: Vector3 = h.transform * Vector3(bd.s[0] * 0.5 + 6.0, 0, bd.s[1] * 0.5 + 8.0)
			await go(o.x, o.z, Vector2(bd.c[0], bd.c[1])); pl.pitch = 0.08; await shot(bd.id + "_out"); continue
		for r in bd.rooms:
			if rid != "*" and rid != r.id: continue
			var q := Rect2(r.r[0], r.r[1], r.r[2] - r.r[0], r.r[3] - r.r[1])
			var y: float = 3.1 if int(r.fl) == 1 else 0.0
			var a: Vector3 = h.transform * Vector3(q.end.x - 0.5, y + 0.1, q.end.y - 0.5)
			var c: Vector3 = h.transform * Vector3(q.position.x + 0.3, y, q.position.y + 0.3)
			pl.global_position = a; pl.velocity = Vector3.ZERO; pl.yaw = atan2(-(c.x - a.x), -(c.z - a.z)); pl.pitch = -0.28; pl.body.root.rotation.y = pl.yaw + PI
			await shot(bd.id + "_" + r.id)

func exhibit(id: String):
	for e in Game.places.exhibits:
		if e.id != id and id != "*": continue
		var best := INF; var at := Vector2.ZERO; var c := Vector2(e.c[0], e.c[1])
		for w in Game.places.walks:
			for k in w.size() - 1:
				var q := Geometry2D.get_closest_point_to_segment(c, Vector2(w[k][0], w[k][1]), Vector2(w[k + 1][0], w[k + 1][1]))
				if q.distance_to(c) < best: best = q.distance_to(c); at = q
		await go(at.x, at.y, c); await shot("x_" + e.id)

func s_play(): await go(139, -304, Vector2(149,-311)); await shot("play1"); await shot("play2", 10)
func s_gate(): await go(-10, 321.8, Vector2(-20,321.8)); await shot("gate1"); await go(-16.5, 322.6, Vector2(-22,318)); await shot("gate2")
func s_dome(): await go(-86.5, 262, Vector2(-73,259)); pl.pitch = 0.1; await shot("dome")
func s_ring(): await go(-45.6, 361.9, Vector2(-54,353.5)); await shot("ring1"); await go(-54, 357.7, Vector2(-50,362.0)); await shot("ring2")
## What the sky does: d/<how far, 0 to 200>/<where: circle, west, east, north>
func dusk(k: float, w: String):
	m.get_node("World").set_dusk(k)
	var e = m.get_node_or_null("Evening")
	if e: e.at(k, true)
	var c := Vector2(83, 112)
	match w:
		"circle": await go(c.x - 9, c.y - 10, c)
		"west": await go(60, 40, Vector2(0, 5)); pl.pitch = 0.12
		"east": await go(60, 40, Vector2(160, 95)); pl.pitch = 0.14
		"north": await go(9, 90, Vector2(5, -100)); pl.pitch = 0.2
		"pond": await go(29, 184, Vector2(60, 200))
	await shot("d%d_%s" % [int(k * 100), w], 3)
## The long quest: q/<scene>
func sunday(w: String):
	var q: LongSunday = LongSunday.me; q.start(); q.step = maxi(q.step, 3); q._hide_things(); m.hud._found_t = 0
	Game.finds.append(Club.NOTEBOOK); q.told.clear(); var b: Node = m.get_node("Bongos"); var c := Vector2(83, 112)
	match w:
		"bench": await go(10.8, 231.5, Vector2(8, 234)); pl.pitch = -0.12
		"behind": await go(4.5, 235.2, Vector2(30, 231))
		"book0": Club.me.page = 0; Club.me.open("book")
		"book1": Club.me.page = 2; Club.me.open("book")
		"book2": q.got.assign(["shell", "ring", "rope", "skin", "mallet"]); Club.me.page = 1; Club.me.open("book")
		"book6": q.step = 6; Club.me.page = 6; Club.me.open("book")
		"lock": Club.me.open("lock")
		"arm": on("Carousel", 0, 0.0); var r: Ride = m.get_node("Rides/Carousel"); r.angle = q._arm.rotation.y - 0.42; q.got.clear()
		"rope": on("Ferris", 0, PI / 2 - .1); q.got.clear(); pl.pitch = 0.9
		"trunk": var bo = Game.interactables.filter(func(i): return i.node is PaddleBoat)[1].node; bo.paid = true; bo._board(); pl._ease = .99; bo.position = Vector3(q.trunk_at.x - 9, bo.position.y, q.trunk_at.z - 5); bo.rotation.y = atan2(9, 5); q.got.append("skin")
		"drum": q._stand_drum(); await go(c.x - 3.0, c.y - 3.4, c)
		"end0", "end40", "end95", "end200", "side80", "side200", "late":
			q.step = 7; q._stand_drum()
			for x in Quests.all: if x != q: x.started = true; x.done = true
			b.sit(); pl._ease = .99; b.playing = false; Quests.off = true
			Evening.me.gather(true); Evening.me._mallet(); var k := float(w.trim_prefix("end").trim_prefix("side")) / 100.0 if w != "late" else 2.0
			if k > 1.5: for n in Evening.me.home: n.rotation.y += PI
			for i in 6: Evening.me.at(k); await get_tree().process_frame
			pl.pitch = 0.0; pl.cam.fov = 66.0
			if k > 1.5: pl.pitch = 0.13; pl.look = -0.30; pl.cam.fov = 62.0
			if not w.begins_with("end"): b.leave(); pl.dismount(Game.at(c.x, c.y)); await go(c.x - 15, c.y + 4, Vector2(c.x + 4, c.y - 1)); pl.pitch = 0.08
			if w == "late": Evening.me.gather(); Evening.me._bench(); await go(9.9, 231.8, Vector2(8, 234.3)); pl.pitch = -0.3
	for i in 3: await get_tree().process_frame
	await shot("q_" + w, 2)
	Club.me.mode = ""; Club.me.c.visible = false; pl.chatting = false
	if pl.seat: var r = pl.ride; if r is Ride: r._mounted = false; r.state = 0
	pl.dismount(Game.at(20, 100))
## Six friends and a drum, July 20, 1969: the picture in the notebook.
func s_club():
	Quests.off = true; m.hud.visible = false
	var q: LongSunday = LongSunday.me; q._stand_drum(); var o := Vector2(20, -10); q._drum.position = Game.at(o.x, o.y)
	var i := 0
	for w in [["hippie", -2.0, -0.7, "stand2"], ["dreadgirl", -1.35, -1.0, "nod"], ["college", 1.3, -1.0, "stand"], ["bear", 2.0, -0.7, "stand2"], ["halter", -0.5, -1.9, "sitcross"], ["skater", 0.5, -1.9, "sitground"]]:
		var n = m.get_node("Crowd").add(w[0], w[3], o.x + w[1], o.y - w[2], 0.0); n.frozen = true; i += 1
	pl.body.root.visible = false; await go(o.x, o.y + 5.6, o); pl.pitch = -0.02; pl.cam.fov = 52
	await shot("club", 3)
