extends CanvasLayer
## Everything drawn over the picture: prompt, messages, wallet, Discman, groove strip, camcorder.

var disp: Font = load("res://assets/fonts/shrikhand-400.woff2")
var body: Font = load("res://assets/fonts/barlow-600.woff2")
var lcd: Font = load("res://assets/fonts/vt323-400.woff2")
var c: Control
var cam_rect: ColorRect
var camcorder := false
var bongos: Node
var discman: Discman
var _msg := ""
var _who := ""
var _msg_t := 0.0
var _money_t := 6.0
var _found := ""
var _found_t := 0.0
var _spin := 0.0
var _rec := 0.0
var _flash := 0.0

const CREAM := Color(0.98, 0.94, 0.84)
const INK := Color(0.13, 0.10, 0.08)
const POPPY := Color(0.93, 0.40, 0.18)
const GOLD := Color(1.0, 0.80, 0.30)
const GREEN := Color(0.62, 0.92, 0.70)


func _ready() -> void:
	layer = 5
	var back := CanvasLayer.new()
	back.layer = 3
	add_child(back)
	cam_rect = ColorRect.new()
	cam_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cam_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/camcorder.gdshader")
	cam_rect.material = m
	cam_rect.visible = false
	back.add_child(cam_rect)
	c = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.draw.connect(_draw_all)
	Game.message.connect(func(t, w, s):
		_msg = t
		_who = w
		_msg_t = s)
	Game.found.connect(func(x):
		_found = "You got: " + x
		_found_t = 3.5)
	Quests.news.connect(func(x):
		_found = x
		_found_t = 5.0 if x.length() > 9 else 2.5)
	Game.money_changed.connect(func(): _money_t = 6.0)


func set_camcorder(v: bool) -> void:
	camcorder = v
	cam_rect.visible = v


func _unhandled_input(e: InputEvent) -> void:
	if not Game.player or not Game.player.active: return
	if e.is_action_pressed("camcorder"):
		set_camcorder(not camcorder)
		Game.play_at("click", Game.player.global_position + Vector3(0, 1.5, 0), -10, 0.8)
	elif e.is_action_pressed("photo"): _photo()


func _photo() -> void:
	c.visible = camcorder
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	c.visible = true
	DirAccess.make_dir_recursive_absolute("user://photos")
	var p := "user://photos/liberty_%d.png" % Time.get_unix_time_from_system()
	im.save_png(p)
	_flash = 1.0
	Game.say("Photo saved to " + ProjectSettings.globalize_path(p), "", 4.0)
	for q in Quests.active():
		if q is Census: q.photo(get_viewport().get_camera_3d())


func _process(d: float) -> void:
	_msg_t -= d
	_money_t -= d
	_found_t -= d
	_rec += d
	_flash = maxf(0.0, _flash - d * 3.0)
	if Discman.is_on(): _spin += d * 9.0
	c.queue_redraw()


func _text(f: Font, p: Vector2, s: String, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, shade := true) -> void:
	if Game.trip > 0.12 and s.length() > 1:
		var tw := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var ox := 0.0 if align == HORIZONTAL_ALIGNMENT_LEFT else ((w - tw) * (0.5 if align == HORIZONTAL_ALIGNMENT_CENTER else 1.0))
		Trip.wave(c, f, p + Vector2(ox, 0), s, size, col, Game.trip, p.y * 0.01, shade)
		return
	if shade: c.draw_string_outline(f, p, s, align, w, size, 5, Color(INK, 0.55 * col.a))
	c.draw_string(f, p, s, align, w, size, col)


func _panel(r: Rect2, col: Color, rad := 10) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	c.draw_style_box(sb, r)


func _draw_all() -> void:
	var S := c.size
	if Game.talk == null: return
	var pl: Node = Game.player
	if _flash > 0.0: c.draw_rect(Rect2(Vector2.ZERO, S), Color(1, 1, 1, _flash * 0.7))
	if pl == null or not pl.active: return
	if camcorder: _draw_cam(S)
	var prompt := ""
	if pl.seat and pl.ride and pl.ride.has_method("leave_label"): prompt = pl.ride.leave_label()
	elif not pl.near.is_empty(): prompt = Trip.me.reword(pl.label_of(pl.near))
	if prompt != "":
		var w := body.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		var x := S.x / 2 - (w + 40) / 2 if not pl.seat else S.x - w - 76
		var y := S.y * 0.64 if not pl.seat else (S.y - 180.0 if Discman.is_on() else S.y - 34.0)
		_panel(Rect2(x, y - 21, 29, 29), CREAM, 6)
		_text(body, Vector2(x + 9, y + 1), "E", 21, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, false)
		_text(body, Vector2(x + 40, y + 1), prompt, 21, CREAM)
	elif not pl.seat and not pl.third: c.draw_circle(S / 2, 2.0, Color(CREAM, 0.55))
	if pl.seat and LongSunday.me.reach != "": _reach(S, LongSunday.me.reach)
	if pl.seat and not pl.near_talk.is_empty() and not Game.talk.npc:
		var t: String = pl.label_of(pl.near_talk)
		var tw := body.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		var tx := S.x / 2 - (tw + 40) / 2
		_panel(Rect2(tx, S.y * 0.64 - 21, 29, 29), CREAM, 6)
		_text(body, Vector2(tx + 9, S.y * 0.64 + 1), "T", 21, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, false)
		_text(body, Vector2(tx + 40, S.y * 0.64 + 1), t, 21, CREAM)
	if _found_t > 0.0:
		_text(disp, Vector2(0, 74), _found, 27, Color(1.0, 0.82, 0.32, clampf(_found_t, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, S.x)
	if _msg_t > 0.0 and _msg != "" and not Game.talk.npc:
		var a := clampf(_msg_t * 2.0, 0, 1)
		var w := minf(640.0, S.x - 80)
		var h := body.get_multiline_string_size(_msg, HORIZONTAL_ALIGNMENT_CENTER, w, 23).y
		var y := S.y - 62 - h if not (bongos and bongos.playing) else 150.0
		if _who: _text(body, Vector2(S.x / 2 - w / 2, y - 6), _who, 18, Color(1.0, 0.76, 0.45, a), HORIZONTAL_ALIGNMENT_CENTER, w)
		if Game.trip > 0.12:
			var ls := Trip.fold(body, _msg, w, 23)
			for i in ls.size(): _text(body, Vector2(S.x / 2 - w / 2, y + 22 + i * 28), ls[i], 23, Color(CREAM, a), HORIZONTAL_ALIGNMENT_CENTER, w)
		else:
			c.draw_multiline_string_outline(body, Vector2(S.x / 2 - w / 2, y + 22), _msg, HORIZONTAL_ALIGNMENT_CENTER, w, 23, -1, 6, Color(INK, 0.6 * a))
			c.draw_multiline_string(body, Vector2(S.x / 2 - w / 2, y + 22), _msg, HORIZONTAL_ALIGNMENT_CENTER, w, 23, -1, Color(CREAM, a))
	var bag := ""
	if Game.bag.popcorn > 0: bag += "Popcorn %d" % Game.bag.popcorn
	if Game.bag.snowcone > 0: bag += ("   " if bag else "") + "Snow cone %d" % Game.bag.snowcone
	if Game.bag.slush > 0: bag += ("   " if bag else "") + "Slush %d" % Game.bag.slush
	if Game.finds.size() > 0: bag += ("   " if bag else "") + "Pocket finds %d" % Game.finds.size()
	if _money_t > 0.0 or bag != "":
		var x := 26.0
		if _money_t > 0.0: _text(disp, Vector2(x, S.y - 30), "$%.2f" % Game.cash, 30, Color(CREAM, clampf(_money_t, 0, 1)))
		if bag: _text(body, Vector2(x, S.y - 70 if _money_t > 0.0 else S.y - 30), bag, 18, CREAM)
	if Club.NOTEBOOK in Game.finds and _money_t > 0.0 and not Book.showing() and not Club.showing(): _text(body, Vector2(26, S.y - 126), "N  The Sunday Club's notebook", 17, GOLD)
	if (Book.TITLE in Game.finds or Book.has_paper()) and _money_t > 0.0 and not Book.showing(): _text(body, Vector2(26, S.y - 100), "B  " + ("Look at the bit of paper" if Book.has_paper() else "Read Raven's book"), 17, GOLD)
	if Book.showing() or Club.showing(): return
	if not camcorder: _draw_quests()
	if not camcorder and not Game.talk.npc: _draw_marks(S)
	if Discman.is_on(): _draw_disc(S)
	if bongos and bongos.playing: _draw_groove(S)


## Something to grab as it goes by.
func _reach(S: Vector2, what: String) -> void:
	var w := body.get_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	var x := S.x / 2 - (w + 100) / 2
	_panel(Rect2(x, S.y * 0.40, 84, 38), GOLD, 8)
	_text(body, Vector2(x + 12, S.y * 0.40 + 28), "SPACE", 23, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, false)
	_text(body, Vector2(x + 98, S.y * 0.40 + 28), what, 26, CREAM)


func _draw_quests() -> void:
	var y := 40.0
	var list := Quests.active()
	for q in list.slice(0, 3):
		_text(body, Vector2(26, y), q.title, 19, CREAM)
		if q.bar:
			_panel(Rect2(26, y + 8, 150, 6), Color(INK, 0.55), 3)
			if q.part() > 0.03: _panel(Rect2(26, y + 8, 150 * q.part(), 6), GOLD, 3)
			y += 9
		_text(body, Vector2(26, y + 22), q.progress(), 17, GOLD)
		y += 52
	if list.size() > 3: _text(body, Vector2(26, y), "and %d more on the pause screen" % (list.size() - 3), 16, Color(CREAM, 0.8))


## A yellow ! over people with something to ask, and a green pointer to wherever a quest goes next.
func _draw_marks(S: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or Quests.off: return
	var fresh := Quests.active().slice(0, 3)
	var stack := [0, 0]
	for q in Quests.all:
		if q.done: continue
		if not q.started:
			if q.giver == null: continue
			var at := Quest.over(q.giver, 1.45 if q.giver.act.begins_with("sit") else (1.65 if q.giver.who == "boy" else 2.1))
			var far := cam.global_position.distance_to(at)
			if far > 60.0 or cam.is_position_behind(at): continue
			var p := cam.unproject_position(at)
			var r := clampf(150.0 / far, 10.0, 17.0)
			var a := clampf((60.0 - far) / 12.0, 0.0, 1.0)
			c.draw_circle(p, r + 2, Color(INK, 0.55 * a), true, -1, true)
			c.draw_circle(p, r, Color(GOLD, a), true, -1, true)
			_text(disp, p + Vector2(-r, r * 0.52), "!", int(r * 1.55), Color(INK, a), HORIZONTAL_ALIGNMENT_CENTER, r * 2, false)
			continue
		if not q in fresh: continue   # only the quests listed at the top left
		for at in q.marks():
			var far := Quest.plan(at, Game.player.global_position)
			if far < 2.5: continue
			var p := cam.unproject_position(at)
			var behind := cam.is_position_behind(at)
			var side := (at - cam.global_position).dot(cam.global_basis.x)
			var edge := behind or p.x < 30 or p.x > S.x - 30
			if edge:
				var k := int(side >= 0)
				p = Vector2(30.0 if side < 0 else S.x - 30, S.y * 0.40 + stack[k] * 46)
				stack[k] += 1
			p.y = clampf(p.y, 30, S.y - 60)
			var d := Vector2(-1 if side < 0 else 1, 0) if edge else Vector2(0, 1)
			var o := d.orthogonal()
			for k in [[13.0, Color(INK, 0.6)], [9.0, GREEN]]:
				c.draw_colored_polygon(PackedVector2Array([p + d * k[0], p - d * k[0] * 0.55 + o * k[0] * 0.9, p - d * k[0] * 0.55 - o * k[0] * 0.9]), k[1])
			var ft := q.place() + "  %d ft" % (int(far * 3.28 / 10.0) * 10)
			_text(body, Vector2(clampf(p.x - 90, 10, S.x - 190), p.y - 16), ft, 16, GREEN, HORIZONTAL_ALIGNMENT_LEFT if p.x < 100 else (HORIZONTAL_ALIGNMENT_RIGHT if p.x > S.x - 100 else HORIZONTAL_ALIGNMENT_CENTER), 180)


func _draw_disc(S: Vector2) -> void:
	var o := Vector2(S.x - 92, S.y - 96)
	c.draw_circle(o + Vector2(2, 4), 64, Color(0, 0, 0, 0.28), true, -1, true)
	c.draw_circle(o, 63, Color(0.16, 0.30, 0.55), true, -1, true)
	c.draw_circle(o, 57, Color(0.24, 0.42, 0.70), true, -1, true)
	c.draw_circle(o, 43, Color(0.10, 0.13, 0.18), true, -1, true)
	c.draw_circle(o, 40, Color(0.80, 0.82, 0.86), true, -1, true)
	for i in 6:
		var a := _spin * 0.35 + i * TAU / 6
		var pts := PackedVector2Array([o])
		for k in 7: pts.append(o + Vector2.from_angle(a + k * 0.09) * 40)
		c.draw_colored_polygon(pts, Color.from_hsv(fmod(i / 6.0 + 0.1, 1.0), 0.45, 1.0, 0.42))
	c.draw_circle(o, 13, Color(0.93, 0.93, 0.95), true, -1, true)
	c.draw_circle(o, 6, Color(0.10, 0.13, 0.18), true, -1, true)
	var r := Rect2(S.x - 372, S.y - 78, 206, 44)
	_panel(r, Color(0.62, 0.70, 0.56), 5)
	var t := int(discman.at())
	var nm: String = discman.title().left(23)
	if discman.skipping > 0: nm = "S-S-SKIP"
	_text(lcd, r.position + Vector2(9, 19), "TRACK %d    %d:%02d" % [discman.track + 1, t / 60, t % 60], 20, Color(0.10, 0.14, 0.08), HORIZONTAL_ALIGNMENT_LEFT, -1, false)
	_text(lcd, r.position + Vector2(9, 37), nm.to_upper(), 20, Color(0.10, 0.14, 0.08), HORIZONTAL_ALIGNMENT_LEFT, -1, false)


func _draw_groove(S: Vector2) -> void:
	# one bar scrolling past a fixed line, plus the groove bar
	var w := 460.0
	var o := Vector2(S.x / 2 - w / 2, 58)
	_panel(Rect2(o - Vector2(16, 34), Vector2(w + 32, 92)), Color(INK, 0.62), 14)
	var b: float = Game.beat()
	var line := o.x + w * 0.72
	var per := w / 5.0
	for i in range(int(b) - 4, int(b) + 3):
		for k in 2:
			var x := line + (i + k * 0.5 - b) * per
			if x < o.x or x > o.x + w: continue
			var big := k == 0
			c.draw_line(Vector2(x, o.y - (12 if big else 6)), Vector2(x, o.y + (12 if big else 6)), Color(CREAM, 0.75 if big else 0.35), 3 if i % 4 == 0 and big else 1.5, true)
	for m in bongos.marks:
		var x: float = line + (m[0] - b) * per
		if x < o.x: continue
		var col: Color = POPPY if not m[2] else [Color(1.0, 0.80, 0.30), Color(0.50, 0.85, 0.62)][m[3]]
		c.draw_circle(Vector2(x, o.y), 7 if m[2] else 4, col, true, -1, true)
	c.draw_line(Vector2(line, o.y - 18), Vector2(line, o.y + 18), Color.WHITE, 2.5, true)
	var g: float = bongos.groove
	_panel(Rect2(o + Vector2(82, 30), Vector2(w - 82, 12)), Color(1, 1, 1, 0.14), 6)
	if g > 0.03: _panel(Rect2(o + Vector2(82, 30), Vector2((w - 82) * g, 12)), POPPY.lerp(Color(1.0, 0.82, 0.30), g), 6)
	_text(disp, o + Vector2(0, 44), "Groove", 21, CREAM, HORIZONTAL_ALIGNMENT_LEFT, -1, false)


func _draw_cam(S: Vector2) -> void:
	var W := Color(1, 1, 1, 0.92)
	var m := 44.0
	for q in [[Vector2(m, m), Vector2(1, 1)], [Vector2(S.x - m, m), Vector2(-1, 1)], [Vector2(m, S.y - m), Vector2(1, -1)], [Vector2(S.x - m, S.y - m), Vector2(-1, -1)]]:
		c.draw_line(q[0], q[0] + Vector2(34 * q[1].x, 0), Color(W, 0.6), 2)
		c.draw_line(q[0], q[0] + Vector2(0, 34 * q[1].y), Color(W, 0.6), 2)
	if fmod(_rec, 1.4) < 0.9: c.draw_circle(Vector2(m + 30, m + 31), 8, Color(0.95, 0.12, 0.10), true, -1, true)
	var s := int(_rec)
	_text(lcd, Vector2(m + 48, m + 41), "REC  %d:%02d:%02d" % [s / 3600, s / 60 % 60, s % 60], 34, W)
	_text(lcd, Vector2(S.x - m - 130, m + 41), "SP  62min", 30, W)
	var mins := 10 + s / 60
	_text(lcd, Vector2(m + 22, S.y - m - 44), "PM %d:%02d" % [5 + mins / 60, mins % 60], 36, W)
	_text(lcd, Vector2(m + 22, S.y - m - 14), "SUN JUL. 16 2000", 36, W)
