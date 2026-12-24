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
	for t in L: if t != "title": await call("s_" + t)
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
