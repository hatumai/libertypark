class_name Club
extends CanvasLayer
## The Sunday Club's notebook, and the little lock with three wheels. N opens the notebook.

const NOTEBOOK := "The Sunday Club's notebook"
## piece, who hid it, the verse, and a small push in the right direction once you've been looking a while
const VERSES := [
	["shell", "H.", "Go up where the flour came down like the snow,\nto five wooden barrels, all stood in a row.\nKnock like a neighbor. Be patient. Be kind.\nThe one that knocks back is the one you're to find.", "The old mill by the aviary. The bird keepers have the key."],
	["ring", "L.", "She's never gone anywhere, round though she goes.\nReach out as you pass her. (On outside. On your toes.)\nIron for trying and iron for luck,\nthen brass for whoever refuses to duck.", "The carousel. Outside horse. Space when the arm comes by."],
	["rope", "J.", "Go up where the valley is stitched like a quilt.\nThey'll all tell you \"Look how the houses are built!\"\nLet them look out at the lake and the town.\nLook up, my dear. Then you can come down.", "The ferris wheel, from the very top. Look straight up."],
	["skin", "B.", "It's kept by the geese on the island they own.\nThey don't take a dollar. They don't have a phone.\nGo by the water, and pedal, and then\nsay sorry, say thank you, and pedal again.", "The north island in the pond. Take a paddleboat right up to the shore."],
	["mallet", "F.", "Count how many times the laugher will laugh.\nCount how the boomer booms. (No, not a half.)\nCount how the dancer bows when you say please.\nThree wheels on a lock. In the shed. By the trees.", "The aviary: kookaburra, ground hornbill, sandhill crane, in that order. The trunk is in the keepers' shed."],
]
static var me: Club
var mode := ""            # "", "book" or "lock"
var page := 0
var dial := [0, 0, 0]
var wheel := 0
var code := [7, 2, 0]
var opened: Callable
var c: Control
var disp: Font = load("res://assets/fonts/shrikhand-400.woff2")
var body: Font = load("res://assets/fonts/barlow-600.woff2")
var thin: Font = load("res://assets/fonts/barlow-400.woff2")
var photo: Texture2D = load("res://assets/tex/sunday_club.jpg") if ResourceLoader.exists("res://assets/tex/sunday_club.jpg") else null
var _t := 0.0


static func showing() -> bool:
	return me != null and me.mode != ""


func _ready() -> void:
	me = self
	layer = 7
	c = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.visible = false
	c.draw.connect(_draw_all)
	add_child(c)


func open(m: String) -> void:
	mode = m
	_t = 0.0
	c.visible = m != ""
	Game.player.chatting = m != ""
	Game.play_at("step_grass1" if m != "lock" else "click", Game.player.global_position + Vector3(0, 1.4, 0), -14, 1.9, 8)


func pages() -> int:
	return VERSES.size() + 1 + (1 if LongSunday.me.step >= 5 else 0)


func _input(e: InputEvent) -> void:
	if Game.player == null or not Game.player.active or Game.talk == null: return
	if mode == "":
		if e.is_action_pressed("notebook") and NOTEBOOK in Game.finds and Game.talk.npc == null and not Book.showing() and not Game.player.bongos.playing:
			open("book")
			get_viewport().set_input_as_handled()
		return
	var hit := true
	if e.is_action_pressed("pause") or e.is_action_pressed("notebook"): open("")
	elif mode == "book":
		if e.is_action_pressed("use") or e.is_action_pressed("talk") or e.is_action_pressed("right") or _button(e, MOUSE_BUTTON_LEFT) or _button(e, MOUSE_BUTTON_WHEEL_DOWN): _turn(1)
		elif e.is_action_pressed("left") or _button(e, MOUSE_BUTTON_WHEEL_UP): _turn(-1)
	elif e.is_action_pressed("left") or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_LEFT: wheel = posmod(wheel - 1, 3)
	elif e.is_action_pressed("right") or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_RIGHT: wheel = posmod(wheel + 1, 3)
	elif e.is_action_pressed("forward") or _button(e, MOUSE_BUTTON_WHEEL_UP) or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_UP: _roll(1)
	elif e.is_action_pressed("back") or _button(e, MOUSE_BUTTON_WHEEL_DOWN) or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_DOWN: _roll(-1)
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_0 and e.physical_keycode <= KEY_9:
		dial[wheel] = e.physical_keycode - KEY_0
		wheel = mini(wheel + 1, 2)
		_roll(0)
	elif e.is_action_pressed("use") or e.is_action_pressed("jump") or _button(e, MOUSE_BUTTON_LEFT): _try()
	if hit: get_viewport().set_input_as_handled()


func _button(e: InputEvent, b: int) -> bool:
	return e is InputEventMouseButton and e.pressed and e.button_index == b


func _turn(d: int) -> void:
	page = posmod(page + d, pages())
	_t = 0.0
	Game.play_at("step_grass%d" % (page % 4), Game.player.global_position + Vector3(0, 1.4, 0), -14, 1.9, 8)


func _roll(d: int) -> void:
	dial[wheel] = posmod(dial[wheel] + d, 10)
	Game.play_at("click", Game.player.global_position + Vector3(0, 1.2, 0), -10, 1.5, 8)


func _try() -> void:
	if dial == code:
		open("")
		opened.call()
		return
	Game.play_at("step_hard1", Game.player.global_position + Vector3(0, 1.2, 0), -6, 0.7, 10)
	_t = 0.0
	Game.say("It doesn't budge. Laugher, boomer, dancer. Count them again.", "", 4.0)


func _process(d: float) -> void:
	if mode == "": return
	_t += d
	c.queue_redraw()


# ---------------------------------------------------------------- pictures

func _write(f: Font, s: String, x: float, y: float, w: float, size: int, col: Color, mid := false) -> float:
	for l in s.split("\n"):
		for q in Trip.fold(f, l, w, size):
			var wide := f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			var o := x + ((w - wide) * 0.5 if mid else 0.0)
			if Game.trip > 0.1: Trip.wave(c, f, Vector2(o, y), q, size, col, Game.trip, 0.0, false)
			else: c.draw_string(f, Vector2(o, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
			y += size * 1.38
	return y


func _draw_all() -> void:
	if mode == "lock": _draw_lock()
	elif mode == "book": _draw_book()


func _draw_book() -> void:
	var S := c.size
	c.draw_rect(Rect2(Vector2.ZERO, S), Color(0.06, 0.05, 0.10, 0.45))
	var h := minf(minf(S.y * 0.74, 640.0), S.x * 0.94 / 1.84)
	var w := h * 0.92
	var o := Vector2(S.x * 0.5 - w, (S.y - h) * 0.5 - 18 + 30 * maxf(0.0, 0.25 - _t) * 4.0)
	var ink := Color(0.13, 0.18, 0.42)
	var pencil := Color(0.45, 0.36, 0.30)
	# a school notebook: marbled cover, ruled paper, a red margin
	c.draw_rect(Rect2(o - Vector2(12, 10), Vector2(w * 2 + 24, h + 22)), Color(0.10, 0.10, 0.12))
	c.draw_rect(Rect2(o, Vector2(w * 2, h)), Color(0.95, 0.93, 0.84))
	for i in range(3, int(h / 26)): c.draw_line(o + Vector2(0, i * 26), o + Vector2(w * 2, i * 26), Color(0.45, 0.62, 0.80, 0.35), 1.0)
	for x in [40.0, w + 40.0]: c.draw_line(o + Vector2(x, 0), o + Vector2(x, h), Color(0.85, 0.35, 0.35, 0.45), 1.5)
	for i in 18:
		c.draw_rect(Rect2(o + Vector2(w - 18 + i, 0), Vector2(1, h)), Color(0.3, 0.2, 0.1, 0.014 * i))
		c.draw_rect(Rect2(o + Vector2(w + i, 0), Vector2(1, h)), Color(0.3, 0.2, 0.1, 0.25 - 0.014 * i))
	var left := o.x + 54
	var right := o.x + w + 54
	var tw := w - 78
	var q := LongSunday.me
	if page == 0:
		_photo(o + Vector2(w * 0.5 + 8, h * 0.36), w * 0.80, -0.035)
		_write(body, "Sunday, July 20, 1969", left, o.y + h * 0.74, tw, int(h * 0.036), pencil)
		_write(thin, "Hollis, Flor, Lou, Bear, me, and one more, who asked not to be in it.", left, o.y + h * 0.80, tw, int(h * 0.034), pencil)
		_write(disp, "THE\nSUNDAY\nCLUB", right, o.y + h * 0.20, tw, int(h * 0.088), ink)
		_write(thin, "If you are reading this, it is probably still ten past five.\n\nOur drum is in five pieces. We each hid one. I have written down everybody's verse, because a thing that's hidden with nobody looking for it is only lost.\n\nPlease look for it.", right, o.y + h * 0.53, tw, int(h * 0.0325), ink)
	elif page <= VERSES.size():
		var v: Array = VERSES[page - 1]
		var have: bool = v[0] in q.got
		_sketch(v[0], o + Vector2(w * 0.5 + 10, h * 0.42), h * 0.30, Color(ink, 1.0 if have else 0.38))
		_write(disp, LongSunday.PIECES[v[0]] if have else "?", left, o.y + h * 0.84, tw, int(h * 0.050), ink if have else Color(ink, 0.5), true)
		if have: _write(body, "FOUND", left, o.y + h * 0.90, tw, int(h * 0.036), Color(0.75, 0.22, 0.16), true)
		var y := _verse(v[2], right, o.y + h * 0.20, tw, int(h * 0.046), ink)
		_write(disp, v[1], right, y + h * 0.04, tw - 20, int(h * 0.056), ink)
		if not have: _write(body, "In the margin, in pencil: " + v[3], right, o.y + h * 0.80, tw, int(h * 0.031), pencil)
	else:
		_write(thin, "(The stub of a page, cut out very neatly.\n\nYou can still read the pressed-in letters if you tilt it to the light.)", left, o.y + h * 0.30, tw, int(h * 0.036), pencil)
		var a := "Five of them hid what a drum's made of. So.\nThe sixth of us kept what makes afternoons go.\nHe did it for love, and he'd do it again.\nSit down on his bench, dear. Ask gently. Ask when."
		var y := _verse(a, right, o.y + h * 0.20, tw, int(h * 0.046), ink)
		_write(disp, "W.", right, y + h * 0.04, tw, int(h * 0.056), ink)
		if q.step > 5: _write(body, "In the margin, in pencil: the bench on the west side of the pond.", right, o.y + h * 0.80, tw, int(h * 0.031), pencil)
	_write(body, "E  next page      A  back      N  close", o.x, o.y + h + 44, w * 2, 19, Color(0.98, 0.94, 0.84), true)


## As big as it can be with every line of the verse still on one line.
func _verse(s: String, x: float, y: float, w: float, size: int, col: Color) -> float:
	for l in s.split("\n"):
		while size > 11 and thin.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w: size -= 1
	return _write(thin, s, x, y, w, size, col)


func _photo(at: Vector2, w: float, tilt: float) -> void:
	var h := w * 0.70
	c.draw_set_transform(at, tilt)
	c.draw_rect(Rect2(-w * 0.5 - 5, -h * 0.5 - 4, w + 20, h + 20), Color(0, 0, 0, 0.16))
	c.draw_rect(Rect2(-w * 0.5 - 8, -h * 0.5 - 8, w + 16, h + 16), Color(0.97, 0.95, 0.88))
	if photo:
		c.draw_texture_rect(photo, Rect2(-w * 0.5, -h * 0.5, w, h), false)
	for s in [-1.0, 1.0]: c.draw_rect(Rect2(s * w * 0.5 - 16, -h * 0.5 - 14, 34, 15), Color(0.93, 0.88, 0.62, 0.75))
	c.draw_set_transform(Vector2.ZERO)


## Ink drawings of the five pieces.
func _sketch(what: String, p: Vector2, r: float, col: Color) -> void:
	var ln := func(a: Vector2, b: Vector2, k := 2.5) -> void: c.draw_line(p + a * r, p + b * r, col, k, true)
	var oval := func(m: Vector2, a: float, b: float, k := 2.5) -> void:
		var pts := PackedVector2Array()
		for i in 41: pts.append(p + (m + Vector2(cos(TAU * i / 40) * a, sin(TAU * i / 40) * b)) * r)
		c.draw_polyline(pts, col, k, true)
	match what:
		"shell":
			oval.call(Vector2(0, -0.62), 0.62, 0.20)
			oval.call(Vector2(0, -0.62), 0.52, 0.15, 1.5)
			var side := PackedVector2Array()
			for i in 21: side.append(Vector2(0.62 + sin(PI * i / 20.0) * 0.16, -0.62 + 1.25 * i / 20.0))
			for s in [-1.0, 1.0]:
				for i in 20: ln.call(side[i] * Vector2(s, 1), side[i + 1] * Vector2(s, 1))
			for i in 20: ln.call(Vector2(cos(PI * i / 20) * 0.62, 0.63 + sin(PI * i / 20) * 0.20), Vector2(cos(PI * (i + 1) / 20) * 0.62, 0.63 + sin(PI * (i + 1) / 20) * 0.20))
			for x in [-0.36, 0.0, 0.36]: ln.call(Vector2(x, -0.44), Vector2(x * 1.2, 0.80), 1.2)
		"ring":
			oval.call(Vector2(0, 0.1), 0.62, 0.62, 4.0)
			oval.call(Vector2(0, 0.1), 0.46, 0.46, 4.0)
			for i in 8: ln.call(Vector2.from_angle(TAU * i / 8 + 0.2) * 0.76 + Vector2(0, 0.1), Vector2.from_angle(TAU * i / 8 + 0.2) * 0.92 + Vector2(0, 0.1), 1.5)
		"rope":
			for i in 5: oval.call(Vector2(0, 0.42 - i * 0.17), 0.66 - (i % 2) * 0.05, 0.22)
			ln.call(Vector2(0.62, 0.42), Vector2(0.95, 0.75))
			ln.call(Vector2(0.95, 0.75), Vector2(0.80, 0.88))
		"skin":
			oval.call(Vector2.ZERO, 0.80, 0.80, 3.0)
			for i in 16:
				var a := TAU * i / 16
				c.draw_circle(p + Vector2.from_angle(a) * r * 0.70, 3.0, col)
			for i in 7: ln.call(Vector2(-0.4 + i * 0.05, -0.3 + i * 0.11), Vector2(0.15 + i * 0.05, -0.36 + i * 0.11), 1.0)
		"mallet":
			ln.call(Vector2(-0.75, 0.75), Vector2(0.35, -0.35), 7.0)
			oval.call(Vector2(0.50, -0.50), 0.30, 0.30, 3.0)
			for i in 4: ln.call(Vector2(0.28 + i * 0.12, -0.70), Vector2(0.34 + i * 0.12, -0.32), 1.2)


func _draw_lock() -> void:
	var S := c.size
	c.draw_rect(Rect2(Vector2.ZERO, S), Color(0.06, 0.05, 0.10, 0.40))
	var o := S * 0.5 + Vector2(sin(_t * 50.0) * 6.0 * maxf(0.0, 0.3 - _t) * 3.0, 0)
	var ring := PackedVector2Array()
	for i in 25: ring.append(o + Vector2(cos(PI + PI * i / 24) * 74, -92 + sin(PI + PI * i / 24) * 80))
	c.draw_polyline(ring, Color(0.62, 0.64, 0.66), 20, true)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.72, 0.55, 0.22)
	sb.set_corner_radius_all(18)
	c.draw_style_box(sb, Rect2(o - Vector2(160, 96), Vector2(320, 196)))
	for i in 3:
		var r := Rect2(o + Vector2(-126 + i * 88, -58), Vector2(76, 118))
		c.draw_rect(r, Color(0.98, 0.94, 0.84) if i == wheel else Color(0.80, 0.76, 0.66))
		c.draw_rect(r, Color(0.93, 0.40, 0.18) if i == wheel else Color(0.3, 0.22, 0.1), false, 4)
		c.draw_string(disp, r.position + Vector2(0, 80), str(dial[i]), HORIZONTAL_ALIGNMENT_CENTER, 76, 62, Color(0.13, 0.10, 0.08))
		for d in [-1, 1]: c.draw_string(body, r.position + Vector2(0, 17 if d < 0 else 113), str(posmod(dial[i] + d, 10)), HORIZONTAL_ALIGNMENT_CENTER, 76, 18, Color(0.13, 0.10, 0.08, 0.35))
	_write(body, "Left and right pick a wheel. Up and down turn it.\nE  try it      Esc  leave it", 0, o.y + 146, S.x, 20, Color(0.98, 0.94, 0.84), true)
