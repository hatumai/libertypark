class_name Evening
extends Node3D
## Letting the sun go down: lamps, string lights, crickets, the people who come to see it, and the
## few minutes at the drums that do it. World.set_dusk() paints the sky; this decides when.

const LAMPS := 5
## When each line of the ending is said, by how far down the sun is.
const WHEN := [0.02, 0.09, 0.18, 0.44, 0.34, 0.58, 0.94, 0.80]
const FRIENDS := [0.13, 0.24, 0.29, 0.39, 0.51, 0.65, 0.70, 0.74]
static var me: Evening
var k := 0.0               # 0 ten past five, 1 sundown, 2 moonlight
var running := false
var world: Node
var bongos: Node
var music: Array[AudioStreamPlayer] = []
var tune: AudioStreamPlayer
var night_loop: AudioStreamPlayer
var globes: MultiMeshInstance3D
var strings: Node3D
var glow: Array[OmniLight3D] = []
var walking: Array[OmniLight3D] = []
var posts: Array[Vector3] = []
var home := {}             # where people were before they came to the circle
var keepsake: Node3D
var mallet: Node3D
var veil: ColorRect
var card: Label
var small: Label
var _q: Array = []         # lines waiting to be said: [who, text]
var _left := 0.0
var _then := Callable()
var _tick := 0.0
var _hush := false
var _shake := 0.0


static func busy() -> bool:
	return me != null and (me.running or me._hush)


func night() -> bool:
	return k > 1.0


func build() -> void:
	me = self
	world = get_parent().get_node("World")
	bongos = get_parent().get_node("Bongos")
	for f in Game.data.features:
		if f.kind == "street_lamp": posts.append(Game.at(f.xz[0], f.xz[1], 3.66))
	var warm := Color(1.0, 0.84, 0.58)
	var b := MB.new()
	b.lathe("bulb", Transform3D(), [[0.0, -0.25], [0.18, -0.12], [0.205, 0.02], [0.15, 0.19], [0.0, 0.27]], Color(1.0, 0.90, 0.68), 10)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = b.mesh()
	mm.instance_count = posts.size()
	for i in posts.size(): mm.set_instance_transform(i, Transform3D(Basis(), posts[i]))
	globes = MultiMeshInstance3D.new()
	globes.multimesh = mm
	globes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	globes.visible = false
	add_child(globes)
	for i in LAMPS: walking.append(_light(Vector3.ZERO, 15.0, warm))
	_strings()
	night_loop = _sound("crickets", true)
	tune = _sound("moonrise", false)
	for n in ["dusk_a", "dusk_b", "dusk_c"]: music.append(_sound(n, true))
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	veil = ColorRect.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.color = Color(0.03, 0.02, 0.06, 0.0)
	layer.add_child(veil)
	card = _label(layer, "shrikhand-400", 68, -46)
	small = _label(layer, "barlow-600", 26, 40)
	Game.loaded.connect(func():
		if LongSunday.me.done: turn(Game.extra.get("night", false), true))


func _label(on: Node, font: String, size: int, down: float) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", load("res://assets/fonts/%s.woff2" % font))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	l.add_theme_color_override("font_outline_color", Color(0.10, 0.08, 0.16, 0.7))
	l.add_theme_constant_override("outline_size", 8)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_top = down
	l.offset_bottom = down
	l.offset_left = 120
	l.offset_right = -120
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.modulate.a = 0.0
	on.add_child(l)
	return l


func _sound(nm: String, loop: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	var s: AudioStreamOggVorbis = Game.sound(nm)
	s.loop = loop
	p.stream = s
	p.volume_db = -80.0
	p.bus = &"World"
	add_child(p)
	return p


func _light(at: Vector3, reach: float, col: Color) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.omni_range = reach
	l.omni_attenuation = 1.1
	l.light_color = col
	l.light_energy = 0.0
	l.visible = false
	add_child(l)
	return l


## Poles and coloured bulbs round the drum circle. Up all day once built, lit when the sun is low.
func _strings() -> void:
	var c := Vector2(Game.data.pit[0], Game.data.pit[1])
	var b := MB.new()
	var bulbs := MB.new()
	var cols := [Color(1.0, 0.86, 0.55), Color(1.0, 0.50, 0.28), Color(1.0, 0.80, 0.42), Color(0.95, 0.42, 0.50), Color(1.0, 0.88, 0.62), Color(0.50, 0.80, 0.90)]
	var tops: Array[Vector3] = []
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		var p := c + Vector2(sin(a), cos(a)) * 19.0
		var o := Game.at(p.x, p.y)
		b.tube("wood", o, o + Vector3(0, 4.0, 0), 0.06, 0.045, Color(0.42, 0.30, 0.19), 7)
		tops.append(o + Vector3(0, 3.95, 0))
	for i in 10:
		var p := tops[i]
		var q := tops[(i + 1) % 10]
		var line := []
		for j in 17:
			var t := j / 16.0
			var o := p.lerp(q, t) - Vector3(0, sin(t * PI) * 0.9, 0)
			line.append(o)
			if j % 2: bulbs.lathe("bulb", Transform3D(Basis(), o - Vector3(0, 0.13, 0)), [[0.0, 0.0], [0.055, 0.045], [0.05, 0.09], [0.02, 0.13]], cols[(i * 8 + j / 2) % cols.size()], 7)
		b.path("cloth", line, 0.010, Color(0.10, 0.10, 0.10), 4)
	strings = Node3D.new()
	add_child(strings)
	b.node(strings, Vector3.ZERO, false, 160.0)
	var lit := bulbs.node(strings, Vector3.ZERO, false, 0.0, false)
	lit.name = "Lit"
	strings.visible = false
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		glow.append(_light(Game.at(c.x + sin(a) * 10.5, c.y + cos(a) * 10.5, 4.2), 17.0, Color(1.0, 0.78, 0.50)))


# ---------------------------------------------------------------- what time it is

func at(v: float, sure := false) -> void:
	k = v
	world.set_dusk(k)
	var low := smoothstep(0.35, 0.75, k)
	strings.visible = sure or k > 0.0 or LongSunday.me.step >= 7
	(strings.get_node("Lit") as Node3D).visible = k > 0.43
	globes.visible = k > 0.70
	for l in glow:
		l.visible = k > 0.43
		l.light_energy = lerpf(0.30, 0.75, low) * smoothstep(0.43, 0.55, k)
	for l in walking: l.visible = k > 0.70
	var n := smoothstep(0.85, 1.4, k)
	if n > 0.0 and not night_loop.playing: night_loop.play()
	elif n == 0.0: night_loop.stop()
	night_loop.volume_db = linear_to_db(maxf(n * 0.75, 0.0001))


## Straight to one or the other, with your eyes closed for a moment.
func turn(to_night: bool, now := false) -> void:
	Game.extra.night = to_night
	if not now: await _fade(1.0, 0.7)
	at(2.0 if to_night else 0.0)
	if to_night:
		gather()
		_bench()
	else: scatter()
	if not now:
		Game.play_at("grandmother", LongSunday.me._drum.global_position, 0.0, 1.0, 200)
		await get_tree().create_timer(0.8, false).timeout
		await _fade(0.0, 1.6)


func _fade(to: float, secs: float) -> void:
	var t := create_tween()
	t.tween_property(veil, "color:a", to, secs)
	await t.finished


# ---------------------------------------------------------------- who comes

func _put(n: NPC, right: float, back: float, act: String, east := false) -> void:
	if n == null or not is_instance_valid(n) or n.riding(): return
	if not home.has(n): home[n] = [n.transform, n.act]
	var v := Vector2(-sin(3.9), -cos(3.9))     # what you see from the bongos
	var r := Vector2(-v.y, v.x)
	var p := Vector2(Game.data.pit[0], Game.data.pit[1]) + v * back + r * right
	n.position = Game.at(p.x, p.y)
	n.rotation.y = atan2(v.x, v.y) + (0.0 if east else PI)
	n.home_yaw = n.rotation.y
	n.route.clear()
	n.play(act)


func gather(first := false) -> void:
	var q := LongSunday.me
	var east := not first
	_put(q.giver, -1.9, 2.0, "flowA" if first else "stand2", east)
	_put(q.flor, 2.4, 2.4, "clap" if first else "stand2", east)
	_put(q.lou, -3.4, 3.2, "nod", east)
	_put(q.raven, 7.4, 6.2, "stand2", east)
	if first:
		_put(q.june, 1.35, 0.1, "stand2")
		_put(q.walt, 1.75, 1.05, "stand")
	else:
		# nobody saw them go
		for n in [q.june, q.walt]:
			if not home.has(n): home[n] = [n.transform, n.act]
			n.position.y = -80.0
	var i := 0
	for x in Quests.all:
		if x == q or not x.done or x.giver == null or x.giver.riding(): continue
		_put(x.giver, -5.6 + i * 1.6, 5.2 + 0.6 * (i % 2), ["clap", "flowB", "nod", "flowC", "danceA"][i % 5])
		i += 1
	if get_parent().get_node_or_null("Crowd"):
		var c := Vector2(Game.data.pit[0], Game.data.pit[1])
		for n: NPC in get_parent().get_node("Crowd").dancers:
			var o := Vector2(n.position.x, n.position.z) - c
			# nobody between you and the drum
			var v := Vector2(-sin(3.9), -cos(3.9))
			var r := Vector2(-v.y, v.x)
			var side := o.dot(r)
			if o.dot(v) < 2.6 and absf(side) < 3.0: o += r * ((3.0 + 0.9 * absf(side)) * (1.0 if side >= 0.0 else -1.0) - side)
			if o.length() < 3.4: o = o.normalized() * 3.8
			if o.length() > 6.6: o = o.normalized() * 6.6
			n.position = Game.at(c.x + o.x, c.y + o.y)


## Everybody back to where they spent the afternoon.
func scatter() -> void:
	for n in home:
		if not is_instance_valid(n): continue
		n.transform = home[n][0]
		n.home_yaw = n.rotation.y
		n.play(home[n][1])
	home.clear()
	if keepsake: keepsake.visible = false


## What they left on the bench.
func _bench() -> void:
	if keepsake:
		keepsake.visible = true
		return
	var b := MB.new()
	for i in 4:
		for j in 4: b.b("cloth", Vector3(-0.42 + i * 0.09, 0.50 + 0.02 * (j % 2), -0.14 + j * 0.09), Vector3(0.09, 0.09, 0.09), [Color(0.75, 0.28, 0.26), Color(0.92, 0.87, 0.74), Color(0.26, 0.38, 0.58), Color(0.88, 0.70, 0.30)][(i + j * 3) % 4])
	b.lathe("metal", Transform3D(Basis(), Vector3(0.25, 0.47, 0.05)), [[0.042, 0.0], [0.048, 0.008], [0.042, 0.016], [0.0, 0.017]], Color(0.86, 0.70, 0.34), 20)
	b.lathe("gloss", Transform3D(Basis(), Vector3(0.25, 0.487, 0.05)), [[0.037, 0.0], [0.0, 0.001]], Color(0.96, 0.94, 0.88), 20)
	keepsake = b.node(get_parent(), Game.at(LongSunday.BENCH.x, LongSunday.BENCH.y), false, 60.0)
	keepsake.rotation.y = PI / 2
	var l := _light(Vector3(0.1, 1.3, 0.5), 5.0, Color(1.0, 0.82, 0.55))
	l.reparent(keepsake, false)
	l.light_energy = 0.9
	l.visible = true
	var n := [0]
	Game.add_interact(keepsake, Vector3(0, 0.8, 0), 2.2, func() -> String: return "Look at what they left" if night() else "", func():
		var t := Time.get_ticks_msec() / 60000.0
		var m := 21 * 60 + 20 + int(t) % 90
		Game.say(LongSunday.me.words.bench[n[0] % 2].line.replace("%s", "%d:%02d" % [m / 60 - 12, m % 60]), "", 9.0)
		n[0] += 1)


# ---------------------------------------------------------------- lines said one after another

func scene(lines: Array, then := Callable()) -> void:
	_q = lines.duplicate()
	_then = then
	_hush = true
	_left = 0.0


func _speak(d: float) -> void:
	if not _hush: return
	_left -= d
	if _left > 0.0: return
	if _q.is_empty():
		_hush = false
		if _then.is_valid(): _then.call()
		return
	var l: Array = _q.pop_front()
	var parts: PackedStringArray = String(l[1]).split("//")
	if parts.size() > 1: _q.push_front([l[0], "//".join(parts.slice(1))])
	var t := parts[0].strip_edges()
	_left = 1.8 + t.length() * 0.058
	Game.say(t, l[0], _left + 0.3)


func _unhandled_input(e: InputEvent) -> void:
	# E moves a tape or a speech along, but not while your hands are busy with the drums
	if _hush and not running and _left > 0.0 and e.is_action_pressed("use") and Game.player.near.is_empty():
		_left = 0.0
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- the ending

func begin() -> void:
	if running: return
	running = true
	var q := LongSunday.me
	if Discman.is_on(): get_parent().get_node("Discman").toggle()
	await _fade(1.0, 0.6)
	gather(true)
	_mallet()
	at(0.0)
	_look(-0.10, 0.0, 66.0, 0.1)
	await _fade(0.0, 1.2)
	var say := []
	for i in q.words.finale.size(): say.append([WHEN[i], q.words.finale[i].line.get_slice("|", 0), q.words.finale[i].line.get_slice("|", 1)])
	var f := 0
	for l in q.words.friends:
		var w: PackedStringArray = l.line.split("|")
		for x in Quests.all:
			if x.id == w[0] and x.done and f < FRIENDS.size():
				say.append([FRIENDS[f], w[1], w[2]])
				f += 1
	say.sort_custom(func(a, b): return a[0] < b[0])
	# the band comes in on the drummers' own downbeat
	while int(Game.beat()) % 8 != 0: await get_tree().process_frame
	for p in music: p.play()
	var p := 0.0
	while p < 1.0:
		await get_tree().process_frame
		if get_tree().paused: continue
		var d := get_process_delta_time()
		p = minf(1.0, p + d * (0.0026 + 0.0062 * bongos.groove))
		at(p)
		var g: float = 0.55 + 0.45 * bongos.groove
		for i in 3:
			var lo: float = [0.0, 0.20, 0.52][i]
			music[i].volume_db = linear_to_db(maxf(smoothstep(lo, lo + 0.18, p) * g * [0.55, 0.6, 0.75][i], 0.0001))
		if say.size() and p >= say[0][0] and _left <= 0.0:
			var l: Array = say.pop_front()
			_left = 2.0 + l[2].length() * 0.05
			Game.say(l[2], l[1], _left + 0.4)
		_left -= d
	# the quiet
	Game.say(q.words.last[0].line, "", 7.0)
	bongos.hush = -80.0
	var t := create_tween().set_parallel()
	for m in music: t.tween_property(m, "volume_db", -60.0, 0.5)
	await get_tree().create_timer(4.6, false).timeout
	for m in music: m.stop()
	var up := create_tween()
	up.tween_property(mallet, "rotation:x", -1.1, 1.1).set_trans(Tween.TRANS_SINE)
	up.tween_property(mallet, "rotation:x", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await up.finished
	var hit := AudioStreamPlayer.new()
	hit.stream = Game.sound("grandmother")
	hit.bus = &"World"
	add_child(hit)
	hit.play()
	hit.finished.connect(hit.queue_free)
	_shake = 1.0
	await get_tree().create_timer(3.0, false).timeout
	Game.play_at("crowd", q._drum.global_position, 6.0, 1.05, 120)
	for n: NPC in get_parent().get_node("Crowd").npcs:
		if not n.riding() and n != q.june and n != q.walt and Quest.plan(n.global_position, q._drum.global_position) < 24.0: n.react("clap", 7.0)
	tune.volume_db = -3.0
	tune.play()
	# everyone turns round
	_look(0.13, -0.30, 62.0, 9.0)
	create_tween().tween_method(func(v: float): at(v), 1.0, 2.0, 34.0)
	await get_tree().create_timer(5.0, false).timeout
	for n in home:
		if is_instance_valid(n) and n.position.y > -20.0: create_tween().tween_property(n, "rotation:y", n.rotation.y + PI, 2.2).set_trans(Tween.TRANS_SINE)
	var lines := []
	for l in q.words.night: lines.append([l.line.get_slice("|", 0), l.line.get_slice("|", 1)])
	var over := [false]
	scene(lines, func(): over[0] = true)
	while not over[0] or k < 1.99: await get_tree().process_frame
	await get_tree().create_timer(1.5, false).timeout
	card.text = "Sunday, July 16, 2000"
	small.text = q.words.epilogue[0].line
	var c := create_tween()
	c.tween_property(card, "modulate:a", 1.0, 1.5)
	c.tween_interval(4.0)
	c.tween_property(veil, "color:a", 0.92, 1.5)
	c.parallel().tween_property(small, "modulate:a", 1.0, 1.5)
	c.tween_interval(9.0)
	await c.finished
	Game.extra.night = true
	mallet.visible = false
	gather()
	_bench()
	Game.finds.erase("Walt's watch, not ticking yet")
	Game.finds.append("A Sunday that ended")
	q.step = 8
	running = false
	q.finish()
	var o := create_tween().set_parallel()
	o.tween_property(card, "modulate:a", 0.0, 1.2)
	o.tween_property(small, "modulate:a", 0.0, 1.2)
	o.tween_property(veil, "color:a", 0.0, 2.5)
	create_tween().tween_property(bongos, "hush", 0.0, 12.0)
	Save.soon()


## Lift your eyes from your hands. After that they're yours again.
func _look(pitch: float, side: float, fov: float, secs: float) -> void:
	var pl: Node = Game.player
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(pl, "pitch", pitch, secs)
	t.tween_property(pl, "look", side, secs)
	t.tween_property(pl.cam, "fov", fov, secs)


func _mallet() -> void:
	if mallet == null:
		var b := MB.new()
		b.tube("wood", Vector3(0, 0, 0), Vector3(0, 0.05, -0.85), 0.022, 0.018, Color(0.60, 0.42, 0.24), 8)
		b.lathe("cloth", Transform3D(Basis(), Vector3(0, 0.05, -0.92)), [[0.0, -0.11], [0.09, -0.06], [0.11, 0.0], [0.09, 0.06], [0.0, 0.11]], Color(0.78, 0.16, 0.14), 14)
		mallet = b.node(self, Vector3.ZERO)
	var q := LongSunday.me
	var to: Vector3 = q._drum.global_position
	var from: Vector3 = q.june.global_position
	mallet.visible = true
	mallet.position = from.lerp(to, 0.20) + Vector3(0, 1.32 + to.y - from.y, 0)
	mallet.rotation.y = atan2(from.x - to.x, from.z - to.z)


func _process(d: float) -> void:
	_speak(d)
	if _shake > 0.0 and Game.player:
		_shake = maxf(0.0, _shake - d * 0.9)
		Game.player.cam.h_offset = sin(_shake * 60.0) * 0.018 * _shake
		Game.player.cam.v_offset = cos(_shake * 47.0) * 0.022 * _shake
	_tick -= d
	if _tick > 0.0 or k < 0.7 or Game.player == null: return
	_tick = 0.25
	# a handful of lights keep up with whichever lamps are near you
	var c: Vector3 = Game.player.global_position
	var near := posts.filter(func(p): return Quest.plan(p, c) < 60.0)
	near.sort_custom(func(a, b): return a.distance_squared_to(c) < b.distance_squared_to(c))
	for i in walking.size():
		var l := walking[i]
		if i < near.size():
			l.position = near[i]
			l.light_energy = 2.2 * smoothstep(0.7, 1.1, k) * (1.0 - smoothstep(38.0, 58.0, Quest.plan(near[i], c)))
		else: l.light_energy = 0.0
