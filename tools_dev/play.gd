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
	for t in ["walk", "talk", "quest", "quests", "ferris", "carousel", "swings", "boat", "bongo", "disc", "animals", "misc", "trip", "store", "traffic", "birds", "keys", "halls", "ray", "save", "savefile", "sunday", "sunset"]:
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
	for k in b.words:
		for e in b.words[k]:
			if e.choices.size() != (3 if k.get_slice(" ", 0) in ["doubt", "overheard", "enough", "cop"] else 0): bad.append(e.line)
			for t in [e.line] + e.choices.map(func(c): return c[0] + c[1]):
				if t.contains("|") or t == "": bad.append(t)
				if t.contains("{") and not (t.contains("{change ") and int(t.get_slice("{change ", 1)) in range(25, 201)): bad.append(t)
				if k in ["kid", "no", "worker", "cop"] and t.contains("{"): bad.append(t)
	ok("words are well formed", bad.is_empty(), "%d pools %s" % [b.words.size(), bad])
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
			while not ui.menu: ui._next()
			if ui.choices.size():
				ui._t = 99.0; ui.pick(0)
				while not ui.menu: ui._next()
			var at := n.scripts.size() + Quests.for_person(n).find(b)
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
	ui.open(all[0]); ok("done, nothing left to ask", Quests.for_person(all[0]).filter(func(q): return q is BusHome).is_empty()); ui.close()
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
	var top := 0.0; var fx0 := AudioServer.get_bus_effect_count(AudioServer.get_bus_index("World")) - 3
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

func _say(n: NPC, q: Quest, reply: int) -> String:
	var ui = Game.talk
	ui.open(n)
	while not ui.menu: ui._next()
	var i := Quests.for_person(n).find(q)
	if i < 0: ui.close(); return "NOTHING TO SAY"
	ui._t = 99.0; ui.pick(n.scripts.size() + i)
	var said: String = ui.text
	for k in 12:
		if not ui.menu: ui._next(); said += " / " + ui.text
		elif ui.choices.size(): ui._t = 99.0; ui.pick(reply if reply >= 0 else ui.choices.size() - 1); said += " / " + ui.text
	if ui.text.contains("{") or said.contains("["): fails += 1; print("  FAIL raw text ", said)
	ui.close()
	return said

func t_quests():
	var q_all := Quests.all
	var crowd: Array = m.get_node("Crowd").npcs
	var bad := []
	for q in q_all:
		for g in q.words:
			for e in q.words[g]:
				if not e.choices.size() in [0, 3, 4]: bad.append(e.line)
				for t in [e.line] + e.choices.map(func(c): return c[0] + c[1]):
					if t == "" or (t.contains("|") and not g in ["tape", "finale", "friends", "night"]) or t.count("{") != t.count("}"): bad.append(t)
	ok("words", bad.is_empty(), str(bad))
	for q in q_all:
		if q.giver:
			var p: Vector3 = q.giver.global_position
			ok(q.title + " giver", Game.surface(p.x, p.z) != "water" and q.giver.person == q.giver.alias and Quests.hello(q.giver) != "", "%s at %d,%d %s" % [q.giver.person, p.x, p.z, Game.surface(p.x, p.z)])
	# saying no leaves it on offer
	for q in q_all: if q.giver: _say(q.giver, q, -1); ok("can decline " + q.id, not q.started and q.option(q.giver) != "")

	print(" lost dog")
	var dog: LostDog = q_all.filter(func(q): return q is LostDog)[0]
	for s in LostDog.SPOTS: ok("spot dry", Game.surface(s.x, s.y) in ["grass", "dirt"], str(s))
	_say(dog.giver, dog, 0); ok("begun", dog.started)
	var others := crowd.filter(func(n): return n != dog.giver and n.route.size() > 1 and n.who != "cop")
	for i in 7: print("    ", _say(others[i * 3], dog, 0))
	var dp: Vector3 = dog.dog.n.global_position
	await go(dp.x + 1.5, dp.z, Vector2(dp.x, dp.z))
	for i in 4:
		ok("near dog", pl.near.size() > 0 and pl.near.node == dog.dog.n, pl.label_of(pl.near) if pl.near else "none")
		await tap("use")
	ok("follows", dog.following)
	pl.global_position += Vector3(9, 0, 3); await wait(3.0)
	ok("caught up", Quest.plan(dog.dog.n.global_position, pl.global_position) < 2.5, str(Quest.plan(dog.dog.n.global_position, pl.global_position)))
	var g: Vector3 = dog.giver.global_position
	await go(g.x + 1.6, g.z, Vector2(g.x, g.z))
	_say(dog.giver, dog, 0); ok("not home without the dog", not dog.done)
	dog.dog.n.position = Game.at(g.x + 3, g.z + 1)
	print("    ", _say(dog.giver, dog, 1)); ok("dog done", dog.done)
	await wait(0.2); ok("nothing left", dog.option(dog.giver) == "")

	print(" squabble")
	for mood in [[1, "good"], [0, "fair"], [2, "bad"]]:
		var s := Squabble.new(); s.setup()
		var i: int = Quests.all.find_custom(func(q): return q is Squabble); Quests.all[i] = s
		_say(s.giver, s, 0)
		for k in 4:
			ok("wrong person has nothing", s.option(s.giver if s._target() == s.other else s.other) == "")
			_say(s._target(), s, mood[0])
		ok(mood[1], s.done and s.ending == s.words["end " + mood[1]][0].line, "%d %s" % [s.mood, s.ending])

	print(" census")
	var c: Census = q_all.filter(func(q): return q is Census)[0]
	_say(c.giver, c, 0)
	pl.cam.global_position = Vector3(0, 60, 0); c.photo(pl.cam); ok("empty photo", c.counted.is_empty(), m.hud._msg)
	for i in 14:
		if c.counted.size() >= 5: break
		var sp: Vector3 = m.get_node("Wildlife").squirrels[i].n.global_position
		await go(sp.x + 5, sp.z + 1, Vector2(sp.x, sp.z)); sp = m.get_node("Wildlife").squirrels[i].n.global_position
		pl.yaw = atan2(-(sp.x - pl.global_position.x), -(sp.z - pl.global_position.z)); pl.pitch = -0.2
		await get_tree().process_frame; await get_tree().process_frame
		c.photo(pl.cam)
	ok("five squirrels", c.counted.size() == 5, m.hud._msg)
	var cash: float = Game.cash
	print("    ", _say(c.giver, c, 1)); ok("census done, paid", c.done and Game.cash == cash + 4.0)

	print(" every ride")
	var r: EveryRide = q_all.filter(func(q): return q is EveryRide)[0]
	_say(r.giver, r, 1)
	Game.rode.emit("carousel"); ok("snow cone first", r.had.is_empty())
	Game.cash = 30.0
	await go(-26.4, 140.0, Vector2(-26.4, 144)); await tap("use")
	ok("snow cone counts", r.had == ["snow cone"], (pl.label_of(pl.near) if pl.near else "none") + str(r.had))
	for k in 3: print("    ", r.progress(), " ", r.marks()); Game.rode.emit(r.left()[0])
	print("    ", r.progress(), " ", r.marks()); Game.rode.emit("paddleboat")
	print("    ", _say(r.giver, r, 0)); ok("rides done", r.done)
	var names := m.get_node("Rides").get_children().filter(func(x): return x is Ride).map(func(x): return x.ride_name)
	ok("ride names match", names.all(func(x): return x in EveryRide.LIST), str(names))

	print(" overboard")
	var o: Overboard = q_all.filter(func(q): return q is Overboard)[0]
	_say(o.giver, o, 0)
	ok("things float", o.things.size() == 3 and o.things.all(func(t): return Game.lake_depth(Vector2(t.position.x, t.position.z)) > 4.0), str(o.things.map(func(t): return t.position)))
	var boat: PaddleBoat = Game.interactables.filter(func(i): return i.node is PaddleBoat)[0].node
	var moored := boat.transform
	boat._board()
	for k in 3:
		var t: Node3D = o.things[0]
		boat.position = t.position + Vector3(6, 0, 0); boat.rotation.y = -PI / 2; boat.speed = 0.0
		var had := o.got
		ok("not from 6 m", o.got == k)
		Input.action_press("forward")
		for f in 40:
			if o.got > had: break
			await wait(0.25)
		Input.action_release("forward")
		ok("fished out", o.got == k + 1, Overboard.NAMES[k])
	boat.driver = ""; pl.dismount(Game.at(26, 180)); boat.transform = moored; boat.speed = 0.0
	print("    ", _say(o.giver, o, 0)); ok("overboard done", o.done and not "Kip's frisbee" in Game.finds, str(Game.finds))

	print(" noise")
	var z: NoiseComplaint = q_all.filter(func(q): return q is NoiseComplaint)[0]
	_say(z.giver, z, 0)
	var dr := crowd.filter(func(n): return n.act.begins_with("drum"))
	for i in 3: print("    ", _say(dr[i], z, 0))
	ok("three told", z.told.size() == 3 and z.option(dr[5]) == "", z.progress())
	var b: Node = m.get_node("Bongos")
	var bp: Vector3 = b.global_transform * Vector3(0, 0, -1.2)
	await go(bp.x, bp.z, Vector2(b.global_position.x, b.global_position.z)); await tap("use")
	ok("sat", b.playing)
	var last := -1
	for f in 3000:
		if z.played: break
		var k := int(Game.beat() * 2.0)
		if k != last: last = k; b.hit(["low", "high", "low", "slap"][k % 4])
		await get_tree().process_frame
	ok("groove heard", z.played, "%.2f" % b.groove)
	await tap("use"); ok("she dances", z.giver.act == "flowA")
	print("    ", _say(z.giver, z, 0)); ok("noise done", z.done)
	print(Quests.log_text())
	Quests.reset(); Game.cash = 20.0; Game.finds.clear()
	ok("reset", Quests.active().is_empty() and Quests.all[1].giver.person == "Marcy")

func _who(alias: String) -> NPC:
	return m.get_node("Crowd").npcs.filter(func(n): return n.alias == alias)[0]

## Talk through whatever is being said until there is something to pick.
func _hear() -> String:
	var r := ""
	for i in 12:
		r += Game.talk.text + " "
		Game.talk._t = 99.0
		if Game.talk.menu: break
		Game.talk._next()
	return r

func t_trip():
	var ui = Game.talk
	var trip: Trip = m.get_node("Trip")
	var rv := _who("Raven")
	await go(rv.position.x + 1.4, rv.position.z, Vector2(rv.position.x, rv.position.z))
	rv.talk(); print("    ", _hear()); ok("got the book", Book.TITLE in Game.finds and Game.finds.size() == 1, str(Game.finds)); ui.close()
	rv.talk(); _hear(); ok("only one book", Game.finds.size() == 1); ui.close()
	await tap("book"); ok("book opens", Book.showing())
	for i in 5: await tap("use")
	ok("paper found", Book.has_paper() and Book.me.ask)
	Book.me.choose(2); ok("saved", Book.has_paper() and not Book.showing() and not pl.chatting)
	# who can be offered it
	var cr: Array = m.get_node("Crowd").npcs
	ok("never kids or police", cr.all(func(n): return not (Talk.PERSONA.get(n.who, "") == "kid" or n.who == "cop") or not Book.me.can_give(n)))
	var hip: NPC = cr.filter(func(n): return n.who == "hippie" and Book.me.can_give(n))[0]
	hip.talk(); _hear(); ui.pick(ui.options().find(Book.GIVE)); print("    ", _hear()); ok("given", not Book.has_paper()); ui.close()
	var de: NPC = cr.filter(func(n): return n.title == "Guy in the beanie")[0]
	var cash: float = Game.cash
	de.talk(); _hear(); ui.pick(ui.options().find("Five dollars for the very small stationery.")); print("    ", _hear()); ok("stationery", Book.has_paper() and is_equal_approx(Game.cash, cash - 5.0)); ui.close()
	await tap("book"); Book.me.choose(3); ok("tossed", not Book.has_paper())
	Game.finds.append(Book.PAPER); await tap("book"); ok("paper opens", Book.me.ask); Book.me.choose(0)
	ok("begun", trip.on() and not Book.has_paper())
	var top := 0.0; var fx0 := AudioServer.get_bus_effect_count(AudioServer.get_bus_index("World")) - 3
	for at in [5.0, 61.0, 160.0, 400.0, 720.0, 800.0, 899.5]:
		trip.t = at; trip._next = 0.0
		await wait(0.6)
		top = maxf(top, trip.level)
		print("    %4d s level %.2f  %s" % [at, trip.level, trip.shown[-1].text if trip.shown.size() else ""])
		if at == 400.0:
			var n: NPC = cr.filter(func(q): return q.global_position.distance_to(pl.global_position) > 60.0)[0]
			ok("people ride the hills", n.p.root.position.y != 0.0, str(n.p.root.position.y)); ok("prompt reworded", trip.reword("Talk to Raven") == "Become Raven")
	ok("full strength", top > 0.85, str(top)); ok("over", not trip.on() and Game.trip == 0.0 and pl.cam.fov == 70.0 and AudioServer.get_bus_effect_count(AudioServer.get_bus_index("World")) == fx0, str([trip.t, Game.trip, pl.cam.fov, AudioServer.get_bus_effect_count(AudioServer.get_bus_index("World"))]))
	# nothing in the game's words says what it was
	var bad := []
	for f in ["assets/talk/people.txt", "assets/talk/doing.txt", "assets/talk/folks.txt", "assets/talk/thoughts.txt", "CREDITS.txt", "scripts/ui/book.gd", "scripts/world/trip.gd"]:
		var re := RegEx.create_from_string("(?i)\\b(lsd|acid|tabs?|dos(e|ing)|drugs?|psychedelic|tripping|hallucin\\w*|blotter|stoned)\\b")
		for h in re.search_all(FileAccess.get_file_as_string("res://" + f)): bad.append(f + ":" + h.get_string())
	ok("never named", bad.is_empty(), str(bad))
	print(" brother bear")
	var bear := _who("Brother Bear"); var said := {}
	bear.talk(); _hear()
	for i in 40: ui.pick(i % 4); said[_hear()] = true
	ok("forty different", said.size() == 40, str(said.size())); ui.close()
	print(" families")
	var fam := cr.filter(func(n): return n.title == "Rainbow family"); Game.cash = 60.0
	ok("families", fam.size() == 14, str(fam.size()))
	for n in fam:
		n.talk(); var h := _hear()
		if not h.to_lower().contains("family") or not h.contains("?") or ui.choices.size() != 3: ok("asks " + n.alias, false, h)
		var had := Game.finds.size(); ui.pick(0); _hear()
		for i in n.scripts.size(): ui.pick(i); _hear()
		if Game.finds.size() == had: ok("sells " + n.alias, false, str(n.scripts))
		ui.close(); Game.cash = 60.0
	print("    ", Game.finds)
	Game.finds.clear(); Game.keys.clear(); Game.cash = 20.0

func t_store():
	var st: Store = m.get_node("Store")
	await go(-219, 476, Vector2(-210, 476))
	Input.action_press("forward"); await wait(1.5); Input.action_release("forward")
	ok("door in reach", pl.near.size() > 0 and pl.label_of(pl.near).contains("door"), pl.label_of(pl.near) if pl.near else "none " + str(pl.global_position))
	await tap("use"); await wait(0.7)
	Input.action_press("forward"); await wait(1.6); Input.action_release("forward")
	var q := st.to_local(pl.global_position)
	for i in pl.get_slide_collision_count(): var k: KinematicCollision3D = pl.get_slide_collision(i); print("   hit ", k.get_collider().get_parent().name, " ", st.to_local(k.get_position()), k.get_normal())
	ok("walked in", absf(q.x) < Store.HW and absf(q.y) < 0.2, str(q))
	# staff door from the shop side
	pl.global_position = st.to_global(Vector3(3.6, 0.1, 4.15)); pl.yaw = -PI / 2; await wait(0.3)
	print("    ", pl.label_of(pl.near) if pl.near else "none"); await tap("use"); await wait(0.8)
	Input.action_press("forward"); await wait(1.2); Input.action_release("forward")
	q = st.to_local(pl.global_position); ok("in the back room", q.x > 4.7 and q.z > -1.5, str(q))
	var s: SlushEmergency = Quests.all.filter(func(x): return x is SlushEmergency)[0]
	_say(s.giver, s, 0); ok("begun", s.started)
	for p in SlushEmergency.PARTS:
		var n: NPC = s.who[p]; ok(p + " person", Game.surface(n.position.x, n.position.z) != "water" and n.scripts.size() >= 4, "%s at %d,%d %s" % [n.alias, n.position.x, n.position.z, Game.surface(n.position.x, n.position.z)])
		print("    ", _say(n, s, 0))
	ok("all parts", s.got.size() == 3, str(Game.finds)); print("    ", _say(s.giver, s, 0)); ok("slush done", s.done and st.fixed, str(Game.finds))
	Quests.reset(); Game.finds.clear(); Game.cash = 20.0

func t_traffic():
	var t: Traffic = m.get_node("Traffic")
	for where in [Vector2(-215, 440), Vector2(200, -455), Vector2(-440, 100)]:
		await go(where.x, where.y, Vector2(0, 0))
		var honks := 0; var ran := 0; var hit := 0; var close := {}
		for i in 1500:
			var was := t.cars.map(func(c): return c.s)
			t._process(0.05)
			for k in t.cars.size():
				var c = t.cars[k]
				for st in c.lane.stops:
					if was[k] + c.half < st[0] and c.s + c.half >= st[0] and c.s - was[k] < 3.0 and t.light(st[1]) == 2: ran += 1
				if Vector2(c.node.position.x, c.node.position.z).distance_to(where) < 120.0: close[k] = true
			for l in t.lanes:
				for k in l.cars.size() - 1:
					if l.cars[k].s - l.cars[k + 1].s < l.cars[k].half + l.cars[k + 1].half - 0.2: hit += 1
		var moving := t.cars.filter(func(c): return c.v > 1.0).size()
		ok("traffic at %s" % where, ran < 3 and hit == 0 and close.size() > 3 and moving > t.cars.size() / 4, "passed close in 75 s: %d, moving %d of %d, red lights run %d, overlaps %d" % [close.size(), moving, t.cars.size(), ran, hit])
	# a person in the road
	var c = t.cars[0]
	for q in t.cars: if q.v > 8.0: c = q
	pl.global_position = Vector3(c.node.position.x + sin(c.yaw) * 24.0, c.node.position.y, c.node.position.z + cos(c.yaw) * 24.0)
	var near := 99.0
	for i in 160: t._process(0.05); near = minf(near, Quest.plan(c.node.position, pl.global_position) - c.half)
	ok("stops for you", c.v < 0.3 and near > 0.4, "gap %.1f m, speed %.1f" % [near, c.v])

func t_birds():
	var f: Node = m.get_node("Aviary/Flock")
	print("birds ", f.birds.size())
	for id in ["pheas_a", "flight"]:
		var i: Node3D = m.get_node("Aviary/" + id.to_pascal_case())
		for b in f.birds:
			if b.zone.xf.origin.distance_to(i.position) < 16.0 and id != "": print(id, " ", b.kind, " ", b.how, " local ", i.to_local(b.n.global_position).snapped(Vector3.ONE * 0.1))

func _use(word: String) -> String:
	for i in 12: await get_tree().physics_frame
	var l: String = pl.label_of(pl.near) if pl.near else "nothing"
	if word in l: await tap("use")
	else: print("    wanted ", word, ", got ", l)
	return l

## Every door in every building: open it and walk through.
func t_halls():
	Game.keys = {"shop": 1, "parks": 1, "aviary": 1, "mill": 1, "ticket": 1}
	Engine.time_scale = 3.0
	var n := 0; var bad := 0
	for bd in Game.places.buildings:
		var h: Node3D = m.get_node(String(bd.id).to_pascal_case())
		for d in bd.doors:
			if d.kind == "stairs": continue
			n += 1
			var ra: Dictionary = bd.rooms.filter(func(r): return r.id == d.a)[0]
			var y: float = h.H2 if int(ra.fl) == 1 else 0.0
			var on_x: bool = absf(d.at[0] - ra.r[0]) < 0.05 or absf(d.at[0] - ra.r[2]) < 0.05
			if on_x and (absf(d.at[1] - ra.r[1]) < 0.05 or absf(d.at[1] - ra.r[3]) < 0.05): on_x = false
			var nn := Vector3(1, 0, 0) if on_x else Vector3(0, 0, 1)
			var mid := Vector3((ra.r[0] + ra.r[2]) * 0.5, 0, (ra.r[1] + ra.r[3]) * 0.5)
			var at := Vector3(d.at[0], y, d.at[1])
			if (mid - at).dot(nn) > 0: nn = -nn
			var from: Vector3 = h.to_global(at - nn * 0.95 + Vector3(0, 0.08, 0)); var to: Vector3 = h.to_global(at + nn * 1.2)
			pl.global_position = from; pl.velocity = Vector3.ZERO; pl.yaw = atan2(-(to.x - from.x), -(to.z - from.z)); pl.pitch = 0
			if d.kind == "door":
				var best = null
				for i in Game.interactables:
					if is_instance_valid(i.node) and i.node.get_parent() == h and i.node.has_meta("toggle") and i.node.global_position.distance_to(h.to_global(at)) < 0.9: best = i
				if best == null: bad += 1; print("  no door node ", bd.id, d.at); continue
				for i in 4: await get_tree().physics_frame
				var lab = best.label.call()
				if not "Close" in lab: best.do.call()
				await wait(0.7)
			Input.action_press("forward"); await wait(1.9); Input.action_release("forward")
			var q: Vector3 = h.to_local(pl.global_position)
			if (q - at).dot(nn) < 0.45 or absf(q.y - y) > 0.6:
				bad += 1; print("  STUCK ", bd.id, " ", d.a, ">", d.b, " at ", d.at, " ended ", q.snapped(Vector3.ONE * 0.1))
				for i in pl.get_slide_collision_count(): print("     hit ", h.to_local(pl.get_slide_collision(i).get_position()).snapped(Vector3.ONE * 0.01), pl.get_slide_collision(i).get_collider().get_parent().name)
	ok("doors", bad == 0, "%d of %d" % [n - bad, n])
	# up both staircases
	for q in [["ChaseHouse", Vector3(0.92, 0.1, 4.6), Vector3(0.92, 0, -1.2)], ["ChaseMill", Vector3(-0.5, 0.1, 5.35), Vector3(-6.6, 0, 5.35)]]:
		var h: Node3D = m.get_node(q[0]); var a: Vector3 = h.to_global(q[1]); var c: Vector3 = h.to_global(q[2])
		pl.global_position = a; pl.velocity = Vector3.ZERO; pl.yaw = atan2(-(c.x - a.x), -(c.z - a.z))
		Input.action_press("forward"); await wait(5.0); Input.action_release("forward")
		for i in pl.get_slide_collision_count(): print("     hit ", h.to_local(pl.get_slide_collision(i).get_position()).snapped(Vector3.ONE * 0.01))
		ok("stairs " + q[0], h.to_local(pl.global_position).y > h.H2 - 0.2, str(h.to_local(pl.global_position)))
	Engine.time_scale = 1.0; Game.keys = {}

## The chain of keys, the ticket and the lory cage, by the button a player would press.
func t_keys():
	Game.keys = {}; Game.cash = 20.0
	print("  staff ", Game.staff.keys())
	var t: Node = m.get_node("Talk")
	for i in Game.interactables:
		var l = i.label.call() if i.label is Callable else i.label
		if l is String and ("key" in l.to_lower() or "ticket" in l.to_lower() or "nectar" in l): print("    has: ", l, " at ", i.node.global_position.snapped(Vector3.ONE), " parent ", i.node.get_parent().name)

func t_ray():
	var h: Node3D = m.get_node("Greenhouse")
	for c in h.get_children():
		if c is StaticBody3D:
			var q: Vector3 = c.position; var z: Vector3 = c.get_child(0).shape.size
			if absf(q.x - 6.0) < z.x * 0.5 + 0.4 and absf(q.z + 2.9) < z.z * 0.5 + 0.5 and q.y + z.y * 0.5 > 0.05: print("  ", q.snapped(Vector3.ONE*.01), z.snapped(Vector3.ONE*.01))
	await wait(0.3)
	var sp: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
	for z in [-1.9, -2.3, -2.6, -2.8, -3.0, -3.3, -3.8]:
		var a: Vector3 = h.to_global(Vector3(6.0, 1.9, z))
		var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, a - Vector3(0, 3, 0)))
		if r: print(z, " ", h.to_local(r.position).y, " ", r.collider.get_path(), " ", r.collider.position)

func t_save():
	Save.on = true; await wait(0.3)
	Save.new_game()
	for q in Quests.all: q.start()
	var cr: Node = m.get_node("Crowd"); var some: Array = cr.npcs.slice(20, 24)
	for n in some: n.met = true; n.asked["give popcorn 3"] = true
	var by := {}
	for q in Quests.all: by[q.id] = q
	by.bus_home.told[some[0]] = "gave"; by.bus_home.got = 325; by.lost_dog.following = true; by.squabble.step = 3; by.overboard.got = 1; by.slush.got.append("lids"); by.census.counted[4] = true; by.noise.told[some[1]] = true
	Game.cash = 13.25; Game.finds.assign(["Peacock feather", Book.TITLE]); Game.keys = {"parks": true}; Game.once = {"feather -66,299": true}
	await go(-60, 280, Vector2(-70, 280)); await wait(0.5)
	m.get_node("Trip").begin(); m.get_node("Trip").t = 200.0
	ok("written", Save.write(), Save.about())
	m.get_node("Trip").end()
	Quests.reset(); Game.cash = 1; Game.finds.clear(); Game.keys = {}; Game.once = {}
	for n in some: n.met = false; n.asked = {}
	await go(10, 90, Vector2(0, 90))
	ok("read", Save.read())
	by = {}
	for q in Quests.all: by[q.id] = q
	await wait(0.3)
	ok("place", pl.global_position.distance_to(Game.at(-60, 280)) < 0.6, str(pl.global_position))
	ok("things", Game.cash == 13.25 and Game.finds.has("Peacock feather") and Game.keys.has("parks"))
	ok("people", some.all(func(n): return n.met and n.asked.has("give popcorn 3")), str(some[0].uid))
	ok("quests", by.bus_home.told.get(some[0]) == "gave" and by.bus_home.got == 325 and by.squabble.step == 3 and by.slush.got == ["lids"] and by.census.counted.has(4) and by.noise.told.size() == 1, by.census.progress())
	ok("dog follows", by.lost_dog.dog.n.global_position.distance_to(pl.global_position) < 4.0); ok("two things afloat", by.overboard.things.size() == 2)
	ok("trip", m.get_node("Trip").t > 199.0, str(m.get_node("Trip").t)); m.get_node("Trip").end()
	var ids := {}; for n in cr.npcs: ids[n.uid] = ids.get(n.uid, 0) + 1
	print("    shared tags: ", ids.values().filter(func(x): return x > 1).size(), " of ", cr.npcs.size())
	Save.new_game(); ok("kept the one before", Save.exists(true) and not Save.exists()); Save.swap(); ok("swapped back", Save.exists() and not Save.exists(true))
	DirAccess.remove_absolute(Save.file)
	Quests.reset(); Game.cash = 20.0; Game.finds.clear(); Game.keys = {}; Save.on = false

func t_savefile():
	Save.on = true; Game.cash = 31.5; Save.played = 4300; await wait(0.3); Save.write(); Save.new_game(); Quests.all[1].done = true; Save.write()

func _step(n: int, what: String):
	ok(what, LongSunday.me.step == n, "step %d  %s" % [LongSunday.me.step, LongSunday.me.progress()])

## Stand in a room and use whatever is called `word`.
func _room(hall: String, at: Vector3, word: String) -> bool:
	var h: Node3D = m.get_node(hall)
	for a in 12:
		var p: Vector3 = h.transform * (at + Vector3(sin(TAU * a / 12), 0, cos(TAU * a / 12)) * 0.95)
		pl.global_position = p + Vector3(0, 0.06, 0); pl.velocity = Vector3.ZERO
		var t: Vector3 = h.transform * at; pl.yaw = atan2(-(t.x - p.x), -(t.z - p.z))
		for i in 6: await get_tree().physics_frame
		await get_tree().process_frame; await get_tree().process_frame
		if pl.near.size() and pl.label_of(pl.near).begins_with(word): await tap("use"); return true
	return false

func t_sunday():
	var q: LongSunday = LongSunday.me; var c: Node = m.get_node("Crowd")
	ok("giver", q.giver == c.bear and q.raven != null and q.flor != null and q.lou != null and q.walt != null and q.june != null)
	ok("the !", q.option(c.bear) != "" and q.wants(c.bear))
	_say(c.bear, q, 0); _step(1, "asked for the time"); ok("runs", q.started)
	var n := 0
	for x: NPC in c.npcs:
		if n < 3 and x.alias == "" and not x.riding() and q.option(x) != "": _say(x, q, 0); n += 1
	ok("three times", q.told.size() == 3, q.progress())
	_say(c.bear, q, 1); _step(2, "Raven next")
	_say(q.raven, q, 0); _step(3, "notebook"); ok("in pocket", Club.NOTEBOOK in Game.finds)
	await go(10, 60, Vector2(0, 60)); await tap("notebook"); ok("opens", Club.showing()); await tap("use"); await tap("use"); ok("page", Club.me.page == 2, q.progress()); await tap("notebook"); ok("closes", not Club.showing() and not pl.chatting)
	for p in 6: Club.me.page = p; print("    ", q.progress(), "  ", q.place(), "  ", q.marks())
	print("    ", _say(q.flor, q, 0).left(160)); ok("key", Game.keys.has("shop")); print("    ", _say(q.lou, q, 0).left(160))
	# the barrels
	var y: float = m.get_node("ChaseMill").H2
	ok("wrong barrel", await _room("ChaseMill", Vector3(-3.4, y, 0.1), "Knock")); ok("still looking", q.hunting("shell"))
	ok("right barrel", await _room("ChaseMill", Vector3(-3.4 + 1.7 * 3, y, 0.1), "Knock")); await wait(1.4)
	ok("lid", await _room("ChaseMill", Vector3(-3.4 + 1.7 * 3, y, 0.1), "Lift")); ok("shell", "shell" in q.got)
	# birds, then the lock
	for id in ["wilson_6", "ground_hornbill", "sandhill"]:
		for e in Game.places.exhibits:
			if e.id == id:
				var hit := ""
				for a in 16:
					var r: float = maxf(e.s[0], e.s[1]) * 0.5 + 1.6; var p := Vector2(e.c[0] + sin(TAU * a / 16) * r, e.c[1] + cos(TAU * a / 16) * r)
					await go(p.x, p.y, Vector2(e.c[0], e.c[1]))
					if pl.near.size() and (pl.label_of(pl.near).begins_with("Count") or pl.label_of(pl.near).begins_with("Bow")): hit = pl.label_of(pl.near); break
				ok(id, hit != "", hit)
	ok("lock", await _room("AvShed", Vector3(-3.6, 0, 0.8), "Look at the lock")); ok("lock shows", Club.me.mode == "lock")
	await tap("use"); ok("wrong number", Club.showing())
	Club.me.dial = [7, 2, 9]; Club.me.wheel = 2; await tap("forward"); ok("wheel turns", Club.me.dial == [7, 2, 0], str(Club.me.dial)); await tap("use"); ok("mallet", "mallet" in q.got and not Club.showing())
	# out to the island
	var b: PaddleBoat = Game.interactables.filter(func(i): return i.node is PaddleBoat)[0].node
	b.paid = true; b._board(); await wait(0.3); var o := Vector2(q.trunk_at.x, q.trunk_at.z); var dir := (Vector2(Game.DOCK[1]) - o).normalized(); var t := 0.0
	b.position = Vector3(o.x + dir.x * 16, b.position.y, o.y + dir.y * 16); b.rotation.y = atan2(-dir.x, -dir.y)
	Input.action_press("forward")
	while q.hunting("skin") and t < 20: await wait(0.25); t += 0.25
	Input.action_release("forward"); ok("skin by boat", "skin" in q.got, "%.1fs  depth %.1f" % [t, Game.lake_depth(Vector2(b.position.x, b.position.z))]); b.driver = ""; pl.dismount(Game.at(20, 180))
	if only != "" and "sunday" in only.split(","): await _rides(q)
	else:
		for p in ["ring", "rope"]: if q.hunting(p): q._found(p)
	_step(4, "five pieces")
	_say(c.bear, q, 0); _step(5, "drum stands"); ok("drum there", q._drum != null)
	_say(c.bear, q, 0)
	ok("tape", await _room("ChaseHouse", Vector3(4.7, 0, -0.8), "Play")); t = 0.0
	while q.step == 5 and t < 90: await wait(0.5); t += 0.5; if fmod(t, 3.0) == 0.0: Evening.me._left = 0.0
	_step(6, "tape heard"); print("    tape skipped through in ", t)
	await go(q.BENCH.x + 1.8, q.BENCH.y, Vector2(q.BENCH.x, q.BENCH.y)); await snap("bench")
	ok("June won't yet", q.option(q.june) == ""); print("    ", _say(q.walt, q, 1).left(200)); ok("ask her", q.talks == 1); _say(q.walt, q, 0); ok("still ask her", q.talks == 1)
	print("    ", _say(q.june, q, 0).left(200)); ok("told", q.talks == 2); print("    ", _say(q.walt, q, 0).left(200)); _step(7, "watch"); _say(c.bear, q, 0)
	Save.on = true; await go(60, 95, Vector2(83, 112)); await wait(0.5); ok("saves", Save.write()); Quests.reset(); ok("reads", Save.read()); q = LongSunday.me; _step(7, "comes back"); ok("all there", q.got.size() == 5 and q._drum != null and q.talks == 2); Save.on = false; DirAccess.remove_absolute(Save.file)

## Three passes of the ring arm, then the top of the wheel.
func _rides(q: LongSunday):
	for go_round in 2:
		if not q.hunting("ring"): break
		var r: Ride = m.get_node("Rides/Carousel"); Game.cash = 50.0; r._ask(); var t := 0.0
		while not r._mounted and t < 40: await wait(0.25); t += 0.25
		t = 0.0
		while r._mounted and t < 110 and q.hunting("ring"):
			await get_tree().process_frame; t += get_process_delta_time()
			if q.reach != "": Input.action_press("jump"); await get_tree().process_frame; await get_tree().process_frame; Input.action_release("jump"); print("    grab at ", snappedf(t, 0.1), " iron ", q.iron); await wait(1.0)
		if r._mounted: r.end_ride()
		while r._mounted: await wait(0.25)
	ok("brass", "ring" in q.got)
	var f: Ride = m.get_node("Rides/Ferris"); f._ask(); var u := 0.0
	while not f._mounted and u < 60: await wait(0.25); u += 0.25
	ok("on the wheel", f._mounted, "%.1fs" % u); u = 0.0
	while q.hunting("rope") and u < 60: pl.pitch = 0.8; await wait(0.25); u += 0.25
	ok("rope", "rope" in q.got, "%.1fs" % u); f.end_ride()
	while f._mounted: await wait(0.25)

func t_sunset():
	var q: LongSunday = LongSunday.me; q.start(); q.step = 7; q.got.assign(LongSunday.PIECES.keys()); q._hide_things(); q._stand_drum()
	for x in Quests.all: if x != q: x.started = true; x.done = true
	Quests.endings.clear()
	var b: Node = m.get_node("Bongos"); b.sit(); await wait(1.0); ok("begins", Evening.busy()); ok("can't wander off", b.leave_label() == "")
	var t := 0.0; var last := ""; var beat := 0
	while Evening.me.running and t < 420:
		await get_tree().process_frame; t += get_process_delta_time()
		var h := int(Game.beat() * 2.0); if h != beat and Evening.me.k < 1.0: beat = h; b.hit("low" if h % 2 == 0 else "high")
		if m.hud._msg != last and m.hud._msg != "": last = m.hud._msg; print("    %5.1f  k %.2f  groove %.2f  %s: %s" % [t, Evening.me.k, b.groove, m.hud._who, last.left(90)])
	ok("ends", not Evening.me.running and q.done, "%.0fs" % t); ok("night", Evening.me.k == 2.0); ok("they went", q.june.position.y < -50.0 and Evening.me.keepsake.visible)
	await wait(3.0); b.leave(); ok("free", not pl.is_mounted())
	print("    ", _say(q.giver, q, 0).left(120)); await wait(4.0); ok("afternoon again", Evening.me.k == 0.0 and q.june.position.y > 0.0, str(q.june.position))
	Game.extra.night = true; Save.on = true; await go(60, 95, Vector2(83, 112)); await wait(0.5); ok("writes", Save.write()); Quests.reset(); ok("reads", Save.read()); await wait(0.3); ok("night kept", Evening.me.k == 2.0 and LongSunday.me.done); Save.on = false; DirAccess.remove_absolute(Save.file)
