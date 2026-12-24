extends Node
## Dev only: plays the game by itself. --play [--only=a,b] [--out=prefix]. Works headless (no pictures).
var out := "/tmp/p_"
var only := ""
var m: Node
var pl: Node
var fails := 0

func ok(name: String, v: bool, extra := ""):
	print("  PASS " if v else "  FAIL ", name, " ", extra)
	if not v: fails += 1

func wait(s: float): await get_tree().create_timer(s).timeout

func snap(n: String):
	if DisplayServer.get_name() == "headless": return
	for i in 3: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out + n + ".png")
	print("  snap ", n)

func tap(a: String):
	var e := InputEventAction.new()
	e.action = a
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await get_tree().process_frame

func go(x: float, z: float, look: Vector2):
	pl.global_position = Vector3(x, Game.floor_y(x, z) + 0.1, z)
	pl.velocity = Vector3.ZERO
	pl.yaw = atan2(-(look.x - x), -(look.y - z))
	pl.pitch = -0.05
	for i in 4: await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame

func _ready():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7)
	m = get_parent()
	pl = m.player
	for i in 5: await get_tree().process_frame
	await snap("title")
	m.menu.start.emit()
	await wait(0.2)
	for t in ["walk", "talk", "quest", "ferris", "carousel", "swings", "boat", "bongo", "disc", "animals", "misc"]:
		if only != "" and not t in only.split(","): continue
		print(t)
		await call("t_" + t)
	print("DONE fails=", fails, " fps=", Engine.get_frames_per_second())
	get_tree().quit()

func t_walk():
	await snap("start")
	var a: Vector3 = pl.global_position
	Input.action_press("forward")
	await wait(2.0)
	Input.action_release("forward")
	var w: float = a.distance_to(pl.global_position)
	ok("walk", w > 4.5 and w < 6.5, str(w))
	await wait(.5)
	a = pl.global_position
	Input.action_press("forward"); Input.action_press("jog")
	await wait(2.0)
	Input.action_release("forward"); Input.action_release("jog")
	ok("jog", a.distance_to(pl.global_position) > 9, str(a.distance_to(pl.global_position)))
	ok("on ground", absf(pl.global_position.y - Game.h(pl.global_position.x, pl.global_position.z)) < 0.2)
	# try to walk into the pond
	await go(25, 192, Vector2(90, 260))
	Input.action_press("forward"); await wait(4.0); Input.action_release("forward")
	ok("stays out of pond", Game.standable(Vector2(pl.global_position.x, pl.global_position.z)))
	await go(30, 186, Game.DOCK[1])
	Input.action_press("forward"); await wait(3.0); Input.action_release("forward")
	ok("walks on dock", Game.on_dock(Vector2(pl.global_position.x, pl.global_position.z)), str(pl.global_position))
	ok("dock height", absf(pl.global_position.y - Game.dock_y()) < 0.15, str(pl.global_position.y - Game.dock_y()))

func t_talk():
	Quests.off = true
	var ui = Game.talk
	var all: Array = m.get_node("Crowd").npcs
	var listed := {}
	for i in Game.interactables:
		if i.node is NPC: listed[i.node] = true
	var bad := []; var uses := {}; var stuck := []; var clash := 0
	for n in all:
		var u := {}
		for s in n.scripts: u[s] = true; uses[s] = uses.get(s, 0) + 1
		if u.size() < 4 or n.greeting == "" or n.person == "" or not listed.has(n): bad.append(n.who)
		for o in all:
			if o != n and o.global_position.distance_to(n.global_position) < 6.0:
				for s in n.scripts: if s in o.scripts: clash += 1
	ok("every person has 4+", bad.is_empty(), "%d people, %d different scripts used, most reused %d times, same script within 6 m: %d %s" % [all.size(), uses.size(), uses.values().max(), clash / 2, bad])
	# hold every conversation in the park
	var said := 0
	for n in all:
		Game.cash = 50.0
		ui.open(n)
		for k in ui.options().size() - 1:
			if ui.npc != n: stuck.append(n.who); break
			ui._t = 99.0
			ui.pick(k); said += 1
			if ui.text == "" or ui.text.contains("{"): stuck.append(n.who + str(k))
			for q in 4:
				if not ui.menu: ui._next()
			if not ui.menu: stuck.append(n.who + "!" + str(k))
		ui.close()
		if n.busy: stuck.append(n.who + " busy")
	ok("every conversation runs and ends", stuck.is_empty(), "%d said %s" % [said, stuck])
	print("  finds ", Game.finds.size())
	Game.finds.clear()
	# the way a player does it, with keys
	var n: NPC = all.filter(func(q): return q.who == "gramps" and q.route.size() > 1)[0]
	var p := n.global_position + n.global_basis.z * 1.6
	await go(p.x, p.z, Vector2(n.global_position.x, n.global_position.z))
	ok("prompt", pl.near.size() > 0, pl.label_of(pl.near) if pl.near else "none")
	await tap("use")
	ok("opened", ui.npc != null)
	if ui.npc == null: return
	n = ui.npc
	var at := n.global_position
	await wait(2.5); await snap("talk")
	await tap("back"); ok("moves down", ui.sel == 1)
	await tap("use"); ok("answers", ui.you != "", ui.text)
	Input.action_press("forward"); await wait(1.0); Input.action_release("forward")
	ok("stays put", n.global_position.distance_to(at) < 0.3)
	await wait(3); while ui.npc and not ui.menu: ui._next()
	ui._t = 99.0; ui.pick(ui.options().size() - 2); await wait(1.0); await snap("talk_do")
	ui.close(); await wait(1.5)
	ok("walks on", n.route.is_empty() or n.global_position.distance_to(at) > 0.4, str(n.global_position.distance_to(at)))
	ok("you can walk", not pl.chatting)
	Quests.off = false

func t_quest():
	var ui = Game.talk
	var all: Array = m.get_node("Crowd").npcs
	Quests.reset()
	var b: BusHome = Quests.all[0]
	# the words: every question has three replies, and every tag is money
	var bad := []; var best := 0
	for k in b.pools:
		for e in b.pools[k]:
			if e.choices.size() != (3 if k.get_slice(" ", 0) in ["doubt", "overheard", "enough", "cop"] else 0): bad.append(e.line)
			for t in [e.line] + e.choices.map(func(c): return c[0] + c[1]):
				if t.contains("|") or t == "": bad.append(t)
				if t.contains("{") and not (t.contains("{change ") and int(t.get_slice("{change ", 1)) in range(25, 201)): bad.append(t)
				if k in ["kid", "no", "worker", "cop"] and t.contains("{"): bad.append(t)
	ok("words are well formed", bad.is_empty(), "%d pools %s" % [b.pools.size(), bad])
	# several games, talking to people in a different order and picking replies blindly
	var need := []
	for g in 12:
		Quests.reset(); b = Quests.all[0]; Game.cash = 20.0; Game.finds.clear()
		var order := all.duplicate(); order.shuffle()
		var n_asked := 0; var wrong := []; var kids := 0
		for n: NPC in order:
			if b.done: break
			var before := b.got
			ui.open(n)
			var at := n.scripts.size()
			ui._t = 99.0; ui.pick(at); n_asked += 1
			for q in 8:
				if not ui.menu: ui._next()
				elif ui.choices.size(): ui._t = 99.0; ui.pick(randi() % 3)
			if not ui.menu or ui.choices.size() or ui.text.contains("{") or ui.text.contains("["): wrong.append(ui.text)
			if n.who in ["girl", "boy", "kid2"] and b.got != before and not n.title in BusHome.WORKERS: kids += 1
			if not b.done:
				var mid := b.got
				ui._t = 99.0; ui.pick(at)
				if b.got != mid or ui.choices.size(): wrong.append("paid twice " + ui.text)
			ui.close()
		need.append(n_asked)
		if g == 0 or wrong.size() or kids or not b.done or absf(Game.cash - 20.0 - b.got / 100.0) > 0.001:
			ok("a whole game", b.done and wrong.is_empty() and kids == 0 and absf(Game.cash - 20.0 - b.got / 100.0) < 0.001, "%s, cash %.2f, kids paid %d, %s" % [b.progress(), Game.cash, kids, wrong])
	need.sort()
	ok("ten dollars takes a fair number of people", need[0] >= 6 and need[-1] <= 45, str(need))
	ui.open(all[0]); ok("done, nothing left to ask", ui.options().size() == all[0].scripts.size() + 2); ui.close()
	# the way a player does it
	Quests.reset(); b = Quests.all[0]
	var n: NPC = all.filter(func(q): return q.who == "gramps" and q.route.size() > 1)[0]
	var p := n.global_position + n.global_basis.z * 1.6
	await go(p.x, p.z, Vector2(n.global_position.x, n.global_position.z))
	await tap("use"); ok("opened", ui.npc != null)
	n = ui.npc; ui._t = 99.0
	for i in n.scripts.size(): await tap("back")
	await tap("use"); ok("asked, quest begins", b.started and ui.you.contains("dollar") or ui.you.contains("bus"), ui.you + " / " + ui.text)
	ui.close(); await wait(0.3)
	# a neighbour heard that
	var near: Array = all.filter(func(q): return q != n and q.who != "cop" and q.title == "" and Talk.PERSONA.get(q.who, "") != "kid")
	b._last = near[0].global_position + Vector3(3, 0, 0)
	ok("neighbours overhear", b._kind(near[0]) == "overheard")
	await go(-231.6, -126.4, Vector2(-233.4, -126.4))
	ok("bus sign", pl.near.size() > 0 and pl.label_of(pl.near).contains("bus sign"), pl.label_of(pl.near) if pl.near else "none")
	await tap("use"); ok("no Sunday service", m.hud._msg.contains("NO SUNDAY"), m.hud._msg)
	Quests.reset(); Game.cash = 20.0; Game.finds.clear()

func ride(nm: String, t_max := 60.0):
	var r: Ride = m.get_node("Rides/" + nm)
	var c := Vector2(r.global_position.x, r.global_position.z)
	await go(r.gate.x, r.gate.z, c)
	ok("prompt", pl.near.size() > 0 and pl.label_of(pl.near).begins_with("Ride"), pl.label_of(pl.near) if pl.near else "none")
	var cash: float = Game.cash
	await tap("use")
	ok("paid", Game.cash < cash)
	var t := 0.0
	while not pl.is_mounted() and t < t_max: await wait(.25); t += .25
	ok("mounted", pl.is_mounted(), "%.1fs" % t)
	if not pl.is_mounted(): return r
	await wait(1.5)
	await snap(nm + "_seat")
	var heard := false
	for i in 60:
		if pl.near_talk: heard = true; break
		await wait(.2)
	print("  someone in earshot on the ride: ", heard)
	if heard:
		await tap("talk"); ok("talk on ride", Game.talk.npc != null and pl.is_mounted()); Game.talk.close()
	return r

func off(r: Ride):
	await tap("use")
	var t := 0.0
	while pl.is_mounted() and t < 60: await wait(.25); t += .25
	ok("off", not pl.is_mounted(), "%.1fs" % t)
	ok("off spot", pl.global_position.distance_to(r.gate) < 1.0 and Game.standable(Vector2(pl.global_position.x, pl.global_position.z)))

func t_ferris():
	var r = await ride("Ferris")
	var top := 0.0
	var y0: float = pl.global_position.y
	var shot := false
	for i in 120:
		await wait(.25)
		top = maxf(top, pl.global_position.y - y0)
		if not shot and pl.global_position.y - y0 > 10.2:
			shot = true
			await snap("ferris_top")
			pl.third = true; await wait(.3); await snap("ferris_third"); pl.third = false
	ok("went up", top > 10, str(top))
	await off(r)
	await go(-44, 140, Vector2(-56, 151)); pl.pitch = 0.2
	await snap("ferris_out")

func t_carousel():
	var r = await ride("Carousel")
	await wait(5)
	await snap("carousel_ride")
	pl.third = true; await wait(.3); await snap("carousel_third"); pl.third = false
	await off(r)
	await snap("carousel_off")

func t_swings():
	var r = await ride("Swings")
	await wait(9)
	await snap("swing_ride")
	pl.third = true; await wait(.3); await snap("swing_third"); pl.third = false
	await off(r)
	await go(-42, 130, Vector2(-42, 119)); pl.pitch = 0.15
	await snap("swing_out")

func t_boat():
	var boats: Array = Game.interactables.filter(func(i): return i.node is PaddleBoat)
	ok("boats moored", boats.size() >= 3, str(boats.size()))
	var b: PaddleBoat = boats[0].node
	var e: Vector2 = Game.DOCK[1]
	await go(e.x, e.y, Vector2(b.global_position.x, b.global_position.z))
	var bp := Vector2(b.global_position.x, b.global_position.z)
	var q: Vector2 = e
	for k in 20:
		var s: Vector2 = Game.DOCK[0].lerp(Game.DOCK[1], k / 20.0)
		if s.distance_to(bp) < q.distance_to(bp): q = s
	await go(q.x, q.y, bp)
	ok("prompt", pl.near.size() > 0 and pl.label_of(pl.near).contains("addleboat"), pl.label_of(pl.near) if pl.near else "none")
	await snap("dock")
	await tap("use")
	ok("aboard", pl.is_mounted())
	var a := b.position
	Input.action_press("forward")
	await wait(8)
	await snap("boat")
	ok("pedals", a.distance_to(b.position) > 6, str(a.distance_to(b.position)))
	Input.action_press("left"); await wait(3); Input.action_release("left")
	pl.third = true; await wait(.4); await snap("boat_third"); pl.third = false
	var bad := false
	for i in 80:
		await wait(.25)
		if Game.lake_depth(Vector2(b.position.x, b.position.z)) < 0.8: bad = true
	Input.action_release("forward")
	ok("stays on water", not bad)
	ok("at shore", b.leave_label() != "", str(Game.lake_depth(Vector2(b.position.x, b.position.z))))
	await tap("use")
	ok("ashore", not pl.is_mounted() and Game.standable(Vector2(pl.global_position.x, pl.global_position.z)))

func t_bongo():
	var b: Node = m.get_node("Bongos")
	var p: Vector3 = b.global_transform * Vector3(0, 0, -1.2)
	await go(p.x, p.z, Vector2(b.global_position.x, b.global_position.z))
	ok("prompt", pl.near.size() > 0 and pl.label_of(pl.near).contains("bongos"), pl.label_of(pl.near) if pl.near else "none")
	await snap("circle")
	await tap("use")
	ok("sat", b.playing)
	await wait(1.2)
	await snap("bongo")
	var last := -1
	var end := Time.get_ticks_msec() + 14000
	while Time.get_ticks_msec() < end:
		var k := int(Game.beat() * 2.0)
		if k != last:
			last = k
			b.hit(["low", "high", "low", "slap"][k % 4])
		await get_tree().process_frame
	print("  groove ", b.groove, " err ", b.last.err)
	await snap("bongo_play")
	if DisplayServer.get_name() == "headless": ok("groove builds", b.groove > 0.5, str(b.groove))
	await tap("use")
	ok("up", not pl.is_mounted())

func t_disc():
	await go(3, 84, Vector2(3, 200))
	await tap("discman"); await wait(1.5)
	ok("on", Discman.is_on() and m.hud.discman.at() > 0.5, str(m.hud.discman.at()))
	ok("world ducked", AudioServer.get_bus_volume_db(AudioServer.get_bus_index("World")) < -8)
	await tap("track")
	ok("next", m.hud.discman.track == 1)
	pl.third = true; await wait(.6); await snap("disc_third"); pl.third = false
	await tap("camcorder"); await snap("camcorder"); await tap("camcorder")
	await tap("discman"); ok("off", not Discman.is_on())
	var disc: Discman = m.hud.discman
	for t in Discman.CD: ok("song " + t[0], Game.sound(t[0]) != null and Game.sound(t[0]).get_length() > 60.0)
	# own songs: a good file plays first, a broken one is passed over
	var a := Discman.OWN_DIR + "/0 test_song.wav"
	var bad := Discman.OWN_DIR + "/00 broken.mp3"
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = 22050
	var by := PackedByteArray(); by.resize(22050 * 2 * 4); w.data = by; w.save_to_wav(a)
	var fb := FileAccess.open(bad, FileAccess.WRITE); fb.store_string("not music"); fb.close()
	disc.track = 0; disc.pos = 0.0; disc.load_tracks()
	ok("own first", disc.tracks[0][0] == bad and disc.tracks[1][0] == a, str(disc.tracks[0]))
	disc.track = 0; disc.pos = 0.0
	await tap("discman"); await wait(1.0)
	ok("own plays, broken skipped", disc.title() == "0 test song" and disc.at() > 0.3, disc.title())
	await tap("discman")
	DirAccess.remove_absolute(a); DirAccess.remove_absolute(bad); disc.load_tracks()

func t_animals():
	Game.cash = 20
	await go(-28.3, 140.0, Vector2(-28.3, 144))
	ok("popcorn prompt", pl.near.size() > 0 and pl.label_of(pl.near).contains("popcorn"), pl.label_of(pl.near) if pl.near else "none")
	await snap("stand")
	await tap("use")
	ok("bought", Game.bag.popcorn > 5)
	var w: Node = m.get_node("Wildlife")
	var s: Dictionary = w.squirrels[0]
	var sp: Vector3 = s.n.global_position
	await go(sp.x + 5, sp.z, Vector2(sp.x, sp.z)); pl.pitch = -0.2
	await tap("toss"); await wait(.8)
	ok("corn down", w.corn.size() > 0, str(w.corn.size()))
	var n: int = w.corn.size()
	await wait(9)
	ok("eaten", w.corn.size() < n, str(w.corn.size()))
	await snap("squirrel")
	pl.global_position = s.n.global_position + Vector3(1.2, .1, 0); await wait(3)
	var st := {}
	for q in w.squirrels: st[q.st] = st.get(q.st, 0) + 1
	print("  squirrels ", st)
	await snap("squirrel_climb")

func t_misc():
	await tap("pause"); ok("paused", get_tree().paused)
	m.menu.start.emit(); await wait(.1); ok("resumed", not get_tree().paused)
	var bad := []
	for n in m.get_node("Crowd").npcs:
		if n.route.size() > 1 and (not is_finite(n.position.x) or Game.surface(n.position.x, n.position.z) == "water"): bad.append(n.who)
	ok("nobody in the water", bad.is_empty(), str(bad))
	print("  people ", m.get_node("Crowd").npcs.size())
