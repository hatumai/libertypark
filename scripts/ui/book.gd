class_name Book
extends CanvasLayer
## Raven's copy of The Interpretation of Dreams, and what is between its pages.
## The printed lines are from A. A. Brill's translation of 1913. The pencil is Raven's.

const TITLE := "The Interpretation of Dreams"
const PAPER := "A small bit of paper"
const PAGES := [
	["THE\nINTERPRETATION\nOF DREAMS", "By Sigmund Freud\n\nTranslated by A. A. Brill\n1913", "This book belongs to RAVEN.\n(It belongs to whoever is awake.)"],
	["\"Flectere si nequeo superos,\nAcheronta movebo.\"", "On the title page.", "If I can't move the ones upstairs,\nI'll stir up the river underneath."],
	["\"Dreams come from\nthe stomach.\"", "A popular saying, says the book.", "I had the chili dog. I dreamed about\na staircase with no opinion."],
	["\"The dream shows only fragments\nof reproduction;\"", "", "So does this park. Look at it.\nEverybody brought one piece."],
	["", "", "(Something slides out from between the pages.)"],
	["\"nothing which we have once psychically\npossessed is ever entirely lost\"", "Scholz, quoted by Freud", "I underlined this one twice.\nThen I went and found my mom's phone number."],
]
const FIND := 4
const PAPER_ASK := ["Eat it", "Keep it to give to someone", "Save it for later", "Toss it"]
static var me: Book
var open_ := false
var page := 0
var ask := false
var sel := 0
var c: Control
var disp: Font = load("res://assets/fonts/shrikhand-400.woff2")
var serif: Font
var body: Font = load("res://assets/fonts/barlow-600.woff2")
var _t := 0.0


static func showing() -> bool:
	return me != null and me.open_


static func has_paper() -> bool:
	return PAPER in Game.finds


func _ready() -> void:
	me = self
	layer = 7
	serif = load("res://assets/fonts/barlow-400.woff2")
	c = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.visible = false
	c.draw.connect(_draw_all)
	add_child(c)


func open(at := 0) -> void:
	page = at
	ask = false
	sel = 0
	_flip(true)


## Just the paper, taken out of your pocket.
func open_paper() -> void:
	page = FIND
	ask = true
	sel = 0
	_flip(true)


func _flip(v: bool) -> void:
	open_ = v
	_t = 0.0
	c.visible = v
	Game.player.chatting = v
	if v: Game.play_at("step_grass1", Game.player.global_position + Vector3(0, 1.4, 0), -14, 1.9, 8)


func _input(e: InputEvent) -> void:
	if Game.player == null or not Game.player.active or Game.talk == null: return
	if not open_:
		if Game.talk.npc == null and e.is_action_pressed("book") and not Game.player.is_mounted():
			if has_paper(): open_paper()
			elif TITLE in Game.finds: open()
			else: return
			get_viewport().set_input_as_handled()
		return
	var hit := true
	if e is InputEventKey and e.pressed and not e.echo and ask and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4: choose(e.physical_keycode - KEY_1)
	elif e.is_action_pressed("pause"): choose(2) if ask else _flip(false)
	elif e.is_action_pressed("book") and not ask: _flip(false)
	elif e.is_action_pressed("use") or e.is_action_pressed("talk") or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: next()
	elif e.is_action_pressed("forward") or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_UP: sel = posmod(sel - 1, 4)
	elif e.is_action_pressed("back") or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_DOWN: sel = posmod(sel + 1, 4)
	elif e is InputEventMouseMotion: hit = false
	if hit: get_viewport().set_input_as_handled()


func next() -> void:
	if ask:
		choose(sel)
		return
	if page == FIND:
		if not has_paper():
			Game.finds.append(PAPER)
			Game.found.emit("something")
		ask = true
		sel = 2
		return
	page += 1
	_t = 0.0
	# once the paper is out, those pages are just pages
	if page == FIND and Game.keys.has("paper found"): page += 1
	if page == FIND: Game.keys["paper found"] = true
	if page >= PAGES.size(): _flip(false)
	else: Game.play_at("step_grass%d" % (page % 4), Game.player.global_position + Vector3(0, 1.4, 0), -14, 1.9, 8)


func choose(i: int) -> void:
	_flip(false)
	match i:
		0:
			Game.finds.erase(PAPER)
			Trip.me.begin()
			Game.say("You put it on your tongue. It tastes like paper. You stand there for a moment, waiting to feel silly.", "", 7.0)
		1: Game.say("You hold on to it. Somebody in this park will know what to do with it. Ask one of the grown-ups.", "", 6.0)
		2: Game.say("Into your pocket it goes. Press B when you want another look.", "", 5.0)
		3:
			Game.finds.erase(PAPER)
			Game.say(["The wind takes it, thinks about it, and sets it down on the pond. A duck looks at it for a long time and then decides against it.", "You let it go. It turns over once in the sun, and for a second it's the prettiest thing in the park. Then it's litter. You pick it up and find a trash can."].pick_random(), "", 8.0)


# ---------------------------------------------------------------- giving it away

const GIVE := "I found this bit of paper. Do you want it?"
const THANKS := [
	"Oh. Oh, wow. I haven't seen one of these since... //You're a kind person. I'm going to go stand by that tree for about nine hours.",
	"Is this what I think it is? //Don't tell me. Let's both not know.",
	"For me? //You know what, sure. It's Sunday.",
	"Huh. Somebody drew a tiny sun on it. //I'll take good care of it. Or it'll take good care of me.",
]
const NO_THANKS := [
	"I don't take small paper from strangers, honey. I take big paper. I'm a mail carrier.",
	"That's nice. You hang on to that. Or don't. Definitely don't leave it where the kids are.",
	"My doctor says I'm not allowed to have anything interesting.",
]
var given := {}


## Grown-ups can be offered it. Never children, and nobody offers it to the police.
func can_give(n: NPC) -> bool:
	return has_paper() and not given.has(n) and not n.who == "cop" and Talk.PERSONA.get(n.who, "") != "kid" and not n.riding() and n.alias == ""


func give(n: NPC) -> String:
	given[n] = true
	if Talk.PERSONA.get(n.who, "young") in ["parent", "elder"] or n.act == "jog" or n.who == "vendor": return NO_THANKS[given.size() % NO_THANKS.size()]
	Game.finds.erase(PAPER)
	n.greeting = ["Have you ever really LOOKED at a snow cone?", "You! Paper person! Everything's got a second everything!", "Shh. Listen. The trees are applauding."].pick_random()
	# they have a lovely time of their own
	get_tree().create_timer(12.0, false).timeout.connect(func():
		if is_instance_valid(n) and n.route.is_empty() and not n.busy and not n.act.begins_with("drum") and not n.act.begins_with("sit") and not n.act in ["bench", "lie", "guitar", "didge"]: n.play(["flowA", "flowB", "flowC"].pick_random(), 1.0))
	return THANKS[given.size() % THANKS.size()]


# ---------------------------------------------------------------- pictures

func _process(d: float) -> void:
	if not open_: return
	_t += d
	c.queue_redraw()


func _centre(f: Font, s: String, x: float, y: float, w: float, size: int, col: Color) -> float:
	for l in s.split("\n"):
		for q in Trip.fold(f, l, w, size):
			var wide := f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			if Game.trip > 0.1: Trip.wave(c, f, Vector2(x + (w - wide) * 0.5, y), q, size, col, Game.trip, 0.0, false)
			else: c.draw_string(f, Vector2(x + (w - wide) * 0.5, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
			y += size * 1.3
	return y


func _draw_all() -> void:
	var S := c.size
	c.draw_rect(Rect2(Vector2.ZERO, S), Color(0.06, 0.05, 0.10, 0.45))
	var h := minf(S.y * 0.70, 540.0)
	var w := h * 0.74
	var o := Vector2(S.x * 0.5 - w, (S.y - h) * 0.5 - 18 + 30 * maxf(0.0, 0.25 - _t) * 4.0)
	var ink := Color(0.20, 0.15, 0.12)
	var pencil := Color(0.30, 0.33, 0.45)
	if not ask or page != FIND or true:
		c.draw_rect(Rect2(o - Vector2(12, 10), Vector2(w * 2 + 24, h + 22)), Color(0.18, 0.08, 0.09))
		for i in 5: c.draw_rect(Rect2(o + Vector2(-6 + i, -5 + i), Vector2(w * 2 + 12 - i * 2, h + 11 - i * 2)), Color(0.80 + i * 0.02, 0.74 + i * 0.02, 0.60 + i * 0.02))
		c.draw_rect(Rect2(o, Vector2(w * 2, h)), Color(0.93, 0.88, 0.76))
		for i in 18: c.draw_rect(Rect2(o + Vector2(w - 18 + i, 0), Vector2(1, h)), Color(0.35, 0.25, 0.15, 0.02 * i))
		for i in 18: c.draw_rect(Rect2(o + Vector2(w + i, 0), Vector2(1, h)), Color(0.35, 0.25, 0.15, 0.36 - 0.02 * i))
	var p: Array = PAGES[page]
	if page == 0:
		_centre(disp, p[0], o.x + w + 24, o.y + h * 0.26, w - 48, int(h * 0.062), ink)
		_centre(serif, p[1], o.x + w + 24, o.y + h * 0.58, w - 48, int(h * 0.036), ink)
		_centre(body, p[2], o.x + 24, o.y + h * 0.42, w - 48, int(h * 0.034), pencil)
	elif page != FIND:
		_centre(body, p[0], o.x + 30, o.y + h * 0.36, w - 60, int(h * 0.044), ink)
		_centre(serif, p[1], o.x + 30, o.y + h * 0.66, w - 60, int(h * 0.032), Color(ink, 0.75))
		_centre(serif, "Raven, in pencil:", o.x + w + 30, o.y + h * 0.32, w - 60, int(h * 0.030), Color(pencil, 0.7))
		_centre(body, p[2], o.x + w + 30, o.y + h * 0.42, w - 60, int(h * 0.038), pencil)
	else:
		# a small square of paper with a tiny sun on it
		var q := o + Vector2(w * 1.5, h * 0.36)
		c.draw_set_transform(q, 0.18 + sin(_t * 0.8) * 0.02)
		c.draw_rect(Rect2(-27, -25, 58, 58), Color(0, 0, 0, 0.16))
		c.draw_rect(Rect2(-29, -29, 58, 58), Color(0.98, 0.97, 0.93))
		c.draw_circle(Vector2.ZERO, 9, Color(0.95, 0.62, 0.15), true, -1, true)
		for i in 10: c.draw_line(Vector2.from_angle(TAU * i / 10) * 13, Vector2.from_angle(TAU * i / 10) * 20, Color(0.95, 0.62, 0.15), 2.0, true)
		c.draw_set_transform(Vector2.ZERO)
		_centre(body, "A small bit of paper, no bigger than a thumbnail.\nYou're not sure exactly what it is." if ask else p[2], o.x + 30, o.y + h * 0.38, w - 60, int(h * 0.040), ink)
	if ask:
		for i in 4:
			var r := Rect2(o.x + w + 26, o.y + h * 0.54 + i * 42, w - 52, 36)
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.93, 0.40, 0.18) if i == sel else Color(0.80, 0.72, 0.56)
			sb.set_corner_radius_all(8)
			c.draw_style_box(sb, r)
			c.draw_string(body, r.position + Vector2(14, 25), "%d   %s" % [i + 1, PAPER_ASK[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 0.97, 0.90) if i == sel else ink)
	else: _centre(body, "E  turn the page      B  close the book", o.x, o.y + h + 44, w * 2, 19, Color(0.98, 0.94, 0.84))
