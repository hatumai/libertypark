class_name Trip
extends Node3D
## Fifteen minutes of the afternoon seen another way. begin() starts it; everything else follows `level`,
## which the shaders read as `trip`. The game never says what happened, and neither do the comments.

const LENGTH := 900.0
static var me: Trip
var t := -1.0                 # seconds since it began, -1 when it hasn't
var level := 0.0
var done_once := false
var post: ColorRect
var trail: SubViewport
var sky: MeshInstance3D
var hum: AudioStreamPlayer
var words := {}
var shown: Array[Dictionary] = []   # thoughts on the screen: text, position, age, life
var draw: Control
var _deck := {}
var _next := 60.0
var _clock := 0.0
var _beat := 0
var _pulse := 0.0
var _flowers: MultiMesh
var _born := PackedFloat32Array()
var _where := []
var _fi := 0
var _last := Vector3.ZERO
var _herd: Array[Node3D] = []
var _fx := []
var rng := RandomNumberGenerator.new()
var disp: Font = load("res://assets/fonts/shrikhand-400.woff2")
var body: Font = load("res://assets/fonts/barlow-600.woff2")


func build() -> void:
	me = self
	rng.seed = 60
	var p := ""
	for l in FileAccess.get_file_as_string("res://assets/talk/thoughts.txt").split("\n"):
		if l == "" or l.begins_with("#"): continue
		if l.begins_with("@"):
			p = l.substr(1)
			words[p] = []
		else: words[p].append(l)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	post = ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post.visible = false
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/trip_post.gdshader")
	post.material = m
	layer.add_child(post)
	var top := CanvasLayer.new()
	top.layer = 4
	add_child(top)
	draw = Control.new()
	draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw.draw.connect(_draw_thoughts)
	top.add_child(draw)
	sky = MeshInstance3D.new()
	var dome := SphereMesh.new()
	dome.radius = 9000
	dome.height = 9000
	dome.is_hemisphere = true
	dome.radial_segments = 48
	dome.rings = 16
	sky.mesh = dome
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/trip_sky.gdshader")
	sky.material_override = sm
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky.visible = false
	add_child(sky)
	_make_flowers()


func on() -> bool:
	return t >= 0.0


## 0..1 over the fifteen minutes: a quiet minute, a climb, a long top with waves in it, a slow way down.
static func curve(s: float) -> float:
	if s < 0.0 or s > LENGTH: return 0.0
	var k := smoothstep(12.0, 60.0, s) * 0.35 + smoothstep(50.0, 150.0, s) * 0.65
	k *= 1.0 - smoothstep(LENGTH - 190.0, LENGTH, s)
	return k * (0.90 + 0.10 * sin(s * 0.045))


func begin() -> void:
	if on():
		# one more on top of the first just keeps you there a while longer
		t = minf(t, 160.0)
		return
	t = 0.0
	_next = 7.0
	shown.clear()
	var g := MB.new()
	_herd_up(g)
	trail = SubViewport.new()
	trail.size = Vector2i(get_viewport().get_visible_rect().size * 0.5)
	trail.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	trail.disable_3d = true
	var r := TextureRect.new()
	r.texture = get_viewport().get_texture()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	trail.add_child(r)
	add_child(trail)
	post.material.set_shader_parameter("trail", trail.get_texture())
	hum = AudioStreamPlayer.new()
	var s: AudioStreamOggVorbis = Game.sound("hum")
	s.loop = true
	hum.stream = s
	hum.volume_db = -60
	hum.bus = &"UI"
	add_child(hum)
	hum.play()
	for b in ["World", "Music"]:
		var i := AudioServer.get_bus_index(b)
		var ph := AudioEffectPhaser.new()
		var ch := AudioEffectChorus.new()
		var de := AudioEffectDelay.new()
		de.dry = 1.0
		de.tap1_delay_ms = Game.BEAT * 750.0
		de.tap2_delay_ms = Game.BEAT * 1500.0
		de.feedback_active = true
		de.feedback_delay_ms = Game.BEAT * 1500.0
		for e in [ph, ch, de]: AudioServer.add_bus_effect(i, e)
		_fx.append([i, ph, ch, de])


func end() -> void:
	if not on(): return
	t = -1.0
	level = 0.0
	Game.trip = 0.0
	done_once = true
	post.visible = false
	sky.visible = false
	if trail: trail.queue_free()
	trail = null
	if hum: hum.queue_free()
	hum = null
	for f in _fx:
		for k in range(AudioServer.get_bus_effect_count(f[0]) - 1, -1, -1):
			if AudioServer.get_bus_effect(f[0], k) in f: AudioServer.remove_bus_effect(f[0], k)
	_fx.clear()
	for h in _herd: h.queue_free()
	_herd.clear()
	_flowers.visible_instance_count = 0
	for n in get_parent().get_node("Crowd").npcs: n.p.root.position.y = 0.0
	Game.player.cam.fov = 70.0
	Game.finds.append("Most of an afternoon, folded very small")
	Game.found.emit("Most of an afternoon, folded very small")


## The same hills the shaders make, so nobody walks through them.
func lift(p: Vector3) -> float:
	if level < 0.005: return 0.0
	var at: Vector3 = Game.player.global_position
	var d := Vector2(p.x - at.x, p.z - at.z).length()
	var s := _shader_time()
	return level * smoothstep(6.0, 75.0, d) * (sin(d * 0.10 - s * 0.55) * 0.9 + sin(p.x * 0.045 + s * 0.30) * 0.7 + cos(p.z * 0.05 - s * 0.24) * 0.7)


static func _shader_time() -> float:
	return fmod(Time.get_ticks_msec() / 1000.0, 3600.0)


func _process(d: float) -> void:
	if Game.player == null: return
	_clock += d
	for w in shown: w.age += d
	shown = shown.filter(func(w): return w.age < w.life)
	draw.queue_redraw()
	if not Game.player.active: return
	_next -= d
	if _next <= 0.0 and not Game.talk.npc and not Book.showing() and not Club.showing() and not Evening.busy(): _think()
	if not on(): return
	t += d
	if t >= LENGTH:
		end()
		return
	level = curve(t)
	Game.trip = level * (0.45 if Game.calm else 1.0)
	var pl: Node = Game.player
	RenderingServer.global_shader_parameter_set("trip_at", pl.global_position)
	# the ground answers the drums
	var b := int(Game.beat())
	if b != _beat:
		_beat = b
		_pulse = 1.0 if b % 4 == 0 else 0.5
	_pulse = maxf(0.0, _pulse - d * 1.6)
	RenderingServer.global_shader_parameter_set("trip_b", _pulse * level)
	post.visible = level > 0.01
	post.material.set_shader_parameter("k", Game.trip)
	post.material.set_shader_parameter("t", _clock)
	var v := get_viewport().get_visible_rect().size
	post.material.set_shader_parameter("asp", v.x / v.y)
	sky.visible = level > 0.05
	var cam := get_viewport().get_camera_3d()
	sky.global_position = cam.global_position - Vector3(0, 400, 0)
	if not Game.calm: pl.cam.fov = 70.0 + (sin(_clock * 0.23) * 5.0 + sin(_clock * 0.61) * 1.5) * level
	hum.volume_db = linear_to_db(maxf(level, 0.001) * 0.42)
	for f in _fx:
		f[1].depth = 1.2 * level
		f[1].rate_hz = 0.12
		f[1].feedback = 0.55 * level
		f[2].wet = 0.45 * level
		f[3].tap1_active = level > 0.05
		f[3].tap2_active = level > 0.05
		f[3].tap1_level_db = lerpf(-40.0, -9.0, level)
		f[3].tap2_level_db = lerpf(-44.0, -14.0, level)
		f[3].feedback_level_db = lerpf(-50.0, -13.0, level)
	if Engine.get_process_frames() % 2 == 0:
		for n in get_parent().get_node("Crowd").npcs:
			if not n.riding(): n.p.root.position.y = lift(n.global_position)
	_bloom(d)
	_gallop()


# ---------------------------------------------------------------- thoughts

func _pick(group: String) -> String:
	if not _deck.has(group) or _deck[group].is_empty():
		_deck[group] = words[group].duplicate()
		# the beginning goes in order, the rest does not
		if group != "start":
			for i in range(_deck[group].size() - 1, 0, -1):
				var j := rng.randi() % (i + 1)
				var q = _deck[group][i]
				_deck[group][i] = _deck[group][j]
				_deck[group][j] = q
	return _deck[group].pop_front()


func _where_am_i() -> String:
	var p: Vector3 = Game.player.global_position
	if Game.indoors(p): return "inside"
	if Game.player.is_mounted(): return "high" if p.y > Game.h(p.x, p.z) + 4.0 else "water" if Game.player.ride is PaddleBoat else ""
	if Vector2(p.x - Game.data.pit[0], p.z - Game.data.pit[1]).length() < 24.0: return "drums"
	if Game.in_park(p.x, p.z):
		if Game.lake_depth(Vector2(p.x, p.z)) > -7.0: return "water"
		if Game._mask(Game.mask_b, p.x, p.z).b > 0.7: return "tree"
	return ""


func _think() -> void:
	if not on():
		_next = rng.randf_range(95.0, 170.0)
		if Quests.off: return
		_say(_pick("plain"), 6.0)
		return
	var g := "start" if t < 60.0 else ("rise" if t < 165.0 else ("peak" if t < LENGTH - 170.0 else "down"))
	var here := _where_am_i()
	if g in ["rise", "peak"] and here != "" and rng.randf() < 0.3: g = here
	_say(_pick(g), 7.5 + 3.0 * level)
	_next = lerpf(13.0, 6.5, level) + rng.randf() * 4.0


func _say(s: String, life: float) -> void:
	var spot := Vector2(0.5, 0.24)
	if level > 0.2:
		# anywhere but on top of the last one
		for i in 12:
			spot = Vector2(rng.randf_range(0.36, 0.64), rng.randf_range(0.16, 0.66))
			if shown.all(func(w): return absf(w.at.y - spot.y) > 0.20): break
	shown.append({"text": s, "at": spot, "age": 0.0, "life": life, "tilt": rng.randf_range(-0.16, 0.16) * level, "seed": rng.randf() * 99.0})


func _draw_thoughts() -> void:
	if Game.player == null or not Game.player.active: return
	var S := draw.size
	for w in shown:
		var a: float = clampf(w.age / 1.2, 0.0, 1.0) * clampf((w.life - w.age) / 1.6, 0.0, 1.0)
		var f := body if level < 0.2 else disp
		var size := 22 if level < 0.2 else int(24 + 14 * level)
		var lines := fold(f, w.text, minf(S.x * 0.62, 820.0), size)
		var grow: float = 1.0 + 0.012 * w.age * level
		draw.draw_set_transform(S * w.at + Vector2(0, -w.age * 3.0 * level), w.tilt * (1.0 + 0.1 * w.age), Vector2.ONE * grow)
		# old copies of the thought hang about behind it
		for e in ([3, 2, 1, 0] if level > 0.4 else [0]):
			for i in lines.size():
				var wide := f.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
				wave(draw, f, Vector2(-wide * 0.5, (i - lines.size() * 0.5) * size * 1.25), lines[i], size, Color(0.98, 0.94, 0.84, a * (1.0 if e == 0 else 0.22 / e)), maxf(level, 0.0), w.seed - e * 0.5, e == 0)
	draw.draw_set_transform(Vector2.ZERO)


static func fold(f: Font, s: String, w: float, size: int) -> PackedStringArray:
	var r := PackedStringArray()
	var cur := ""
	for word in s.split(" "):
		var n := word if cur == "" else cur + " " + word
		if f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w and cur != "":
			r.append(cur)
			cur = word
		else: cur = n
	r.append(cur)
	return r


## Letters that do not quite sit still.
static func wave(ci: CanvasItem, f: Font, p: Vector2, s: String, size: int, col: Color, k: float, seed_ := 0.0, shade := true) -> void:
	var now := Time.get_ticks_msec() / 1000.0 + seed_
	var x := 0.0
	for i in s.length():
		var ch := s[i]
		var o := p + Vector2(x + sin(now * 1.1 + i * 0.5) * 1.5 * k, sin(now * 1.7 + i * 0.42) * size * 0.13 * k)
		var c := col
		if k > 0.05: c = Color(col.lerp(Color.from_hsv(fposmod(now * 0.07 + i * 0.021, 1.0), 0.55, 1.0), minf(k * 0.85, 1.0)), col.a)
		if shade: ci.draw_char_outline(f, o, ch, size, 6, Color(0.10, 0.08, 0.14, 0.6 * col.a))
		ci.draw_char(f, o, ch, size, c)
		x += f.get_char_size(s.unicode_at(i), size).x


## Prompts lose the thread a little.
func reword(s: String) -> String:
	if level < 0.55: return s
	for q in [["Talk to ", "Become "], ["Buy: ", "Trade a little of your future for: "], ["Open the ", "Ask politely, then open the "], ["Look at ", "Fall gently into "], ["Read ", "Let yourself be read by "], ["Ride ", "Go round forever on "], ["Close the ", "Say goodbye to the "], ["Sit ", "Belong "]]:
		if s.begins_with(q[0]): return q[1] + s.substr(q[0].length())
	return s


## What you hear instead, now and then.
func hear(s: String) -> String:
	return _pick("heard") if level > 0.55 and rng.randf() < 0.22 and not s.contains("$") else s


# ---------------------------------------------------------------- flowers where you walk, horses overhead

const PETALS := 220


func _make_flowers() -> void:
	var b := MB.new()
	for i in 7:
		var a := TAU * i / 7.0
		var o := Vector3(cos(a), 0, sin(a))
		var s := Vector3(-sin(a), 0, cos(a))
		b.quad("cloth", o * 0.03 - s * 0.02 + Vector3(0, 0.20, 0), o * 0.10 - s * 0.045 + Vector3(0, 0.235, 0), o * 0.15 + Vector3(0, 0.22, 0), o * 0.10 + s * 0.045 + Vector3(0, 0.235, 0), Color(0.95, 0.90, 0.95))
	b.lathe("cloth", Transform3D(Basis(), Vector3(0, 0.205, 0)), [[0.035, 0.0], [0.03, 0.02], [0.0, 0.03]], Color(0.98, 0.75, 0.15), 8)
	b.tube("cloth", Vector3.ZERO, Vector3(0, 0.20, 0), 0.006, 0.006, Color(0.2, 0.5, 0.15), 4, false)
	_flowers = MultiMesh.new()
	_flowers.transform_format = MultiMesh.TRANSFORM_3D
	_flowers.mesh = b.mesh()
	_flowers.instance_count = PETALS
	_flowers.visible_instance_count = 0
	_born.resize(PETALS)
	_where.resize(PETALS)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _flowers
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-600, -5, -800), Vector3(1200, 60, 1600))
	add_child(mi)


func _bloom(_d: float) -> void:
	var pl: Node = Game.player
	if level > 0.35 and not pl.is_mounted() and pl.global_position.distance_to(_last) > 0.55 and not Game.indoors(pl.global_position):
		_last = pl.global_position
		for i in 3:
			var o := _last + Vector3(rng.randf_range(-1.1, 1.1), 0, rng.randf_range(-1.1, 1.1))
			if Game.lake_depth(Vector2(o.x, o.z)) > -0.3: continue
			_born[_fi] = _clock + rng.randf() * 0.5
			_where[_fi] = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.5)), Vector3(o.x, Game.floor_y(o.x, o.z), o.z))
			_fi = (_fi + 1) % PETALS
			_flowers.visible_instance_count = maxi(_flowers.visible_instance_count, _fi)
	for i in _flowers.visible_instance_count:
		if _where[i] == null: continue
		var age := _clock - _born[i]
		var s := clampf(age / 1.4, 0.0, 1.0)
		s = s * (1.0 + 0.5 * sin(s * PI)) * (1.0 - smoothstep(26.0, 34.0, age)) * smoothstep(0.1, 0.4, level)
		var x: Transform3D = _where[i]
		_flowers.set_instance_transform(i, Transform3D(x.basis.rotated(Vector3.UP, _clock * 0.25).scaled(Vector3.ONE * maxf(s, 0.0001)), x.origin))


func _herd_up(_g: MB) -> void:
	var hs: Node = (load("res://assets/props/horses.glb") as PackedScene).instantiate()
	for i in 9:
		var mi: MeshInstance3D = hs.find_child(["white", "brown", "black"][i % 3], true, false).duplicate()
		mi.owner = null
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var n := Node3D.new()
		n.visible = false
		n.add_child(mi)
		add_child(n)
		_herd.append(n)
	hs.free()


## Nine carousel horses have slipped their poles and are going round the sky.
func _gallop() -> void:
	var c: Vector3 = Game.player.global_position
	for i in _herd.size():
		var h := _herd[i]
		var k := smoothstep(0.62, 0.95, level)
		h.visible = k > 0.01
		if not h.visible: continue
		var a := _clock * 0.075 + i * 0.13 + (i % 3) * 0.06
		var r := 95.0 + (i % 3) * 14.0
		var y := 40.0 + (i % 4) * 6.0 + sin(_clock * 1.5 + i * 1.1) * 3.5
		h.global_transform = Transform3D(Basis(Vector3.UP, a + PI / 2) * Basis(Vector3.RIGHT, sin(_clock * 1.5 + i * 1.1 + 1.5) * -0.16), Vector3(c.x * 0.6 + sin(a) * r, y, c.z * 0.6 + cos(a) * r)).scaled_local(Vector3.ONE * 7.0 * k)
