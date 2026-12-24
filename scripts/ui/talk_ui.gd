extends CanvasLayer
## The conversation screen. Pick something to say, hear the answer, pick again.

const CREAM := Color(0.98, 0.94, 0.84)
const INK := Color(0.10, 0.10, 0.20)
const SUN := Color(1.0, 0.80, 0.30)
const QUEST := Color(0.62, 0.92, 0.70)
var npc: NPC
var disp: Font = load("res://assets/fonts/shrikhand-400.woff2")
var body: Font = load("res://assets/fonts/barlow-600.woff2")
var c: Control
var sel := 0
var text := ""
var beats: Array = []
var menu := true          # options showing
var you := ""
var choices: Array = []     # replies to a question they asked: [you say, they answer]
var _after: Array = []      # choices that open when they finish talking
var _t := 0.0


func _ready() -> void:
	layer = 6
	c = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.draw.connect(_draw_all)
	Game.talk = self


func open(n: NPC) -> void:
	npc = n
	n.listen()
	Game.player.chatting = true
	Game.say("", "", 0.0)
	sel = 0
	you = ""
	beats.clear()
	choices = []
	_after = []
	menu = false
	beats = Array(Quests.hello(n).split("//"))
	if n.title == "Rainbow family": _after = Talk.family_choices()
	_next()
	# somebody with a quest on their mind: start on that line
	var qs := Quests.for_person(n)
	for i in qs.size():
		if qs[i].wants(n):
			sel = n.scripts.size() + i
			break


func close() -> void:
	if npc and is_instance_valid(npc): npc.done()
	npc = null
	Game.player.chatting = false


## What you can say: this person's own conversations, quests, one thing to do together, and goodbye.
func options() -> Array[String]:
	var o: Array[String] = []
	if choices.size():
		for k in choices: o.append(k[0])
		return o
	for s in npc.scripts: o.append(s.get_slice("|", 0))
	for q in Quests.for_person(npc): o.append(q.option(npc))
	for x in _extras(): o.append(x[0])
	o.append(_together())
	o.append("See you around.")
	return o


## Things you can offer or buy that belong to no quest: [what you say, what happens -> what they say]
func _extras() -> Array:
	var r := []
	if npc.title == "Guy in the beanie" and not Book.has_paper():
		r.append(["Five dollars for the very small stationery.", func() -> String:
			if Game.cash < 5.0: return "It's five. I don't do installments, and I don't do bongos."
			Game.cash -= 5.0
			Game.play_at("coin", npc.global_position)
			_got(Book.PAPER)
			return "I sell paper. That's all I sell. //I don't know what it is, you don't know what it is, and that's what makes it a nice day. //Press B if you want a look at it."])
	if Book.me.can_give(npc): r.append([Book.GIVE, func() -> String: return Book.me.give(npc)])
	return r


func _together() -> String:
	if npc.title == "Brother Bear": return "Hug Brother Bear."
	if npc.riding(): return "Wave at them."
	if npc.who == "cop": return "Give a nod."
	if npc.act in ["bench", "lie"] or npc.act.begins_with("sit") or npc.act.begins_with("drum") or Talk.PERSONA.get(npc.who, "") in ["kid", "elder", "parent"]: return "High five!"
	return "Dance with them."


func _show(s: String) -> void:
	text = Trip.me.hear(s) if npc and not npc.title in ["Brother Bear", "Raven"] and _after.is_empty() else s
	_t = 0.0


func pick(i: int) -> void:
	if not menu or i < 0 or i >= options().size(): return
	sel = i
	Game.play_at("click", Game.player.global_position + Vector3(0, 1.5, 0), -18, 1.2, 8)
	var quests := Quests.for_person(npc)
	var q := i - npc.scripts.size()
	if choices.size():
		you = choices[i][0]
		beats = Array(choices[i][1].split("//"))
		choices = []
		menu = false
		sel = 0
		_next()
		# back to the usual list, on the first thing not asked yet
		sel = options().size() - 1
		for k in npc.scripts.size():
			if not npc.asked.has(k):
				sel = k
				break
	elif i < npc.scripts.size():
		var s := npc.scripts[i]
		you = s.get_slice("|", 0)
		beats = [Talk.bear()] if npc.title == "Brother Bear" else Array(s.get_slice("|", 1).split("//"))
		if npc.title != "Brother Bear": npc.asked[i] = true
		menu = false
		_next()
	elif q < quests.size():
		you = quests[q].option(npc)
		var a := Quests.ask(quests[q], npc)
		beats = Array(a.line.split("//"))
		_after = a.choices
		menu = false
		_next()
	elif q < quests.size() + _extras().size():
		var x: Array = _extras()[q - quests.size()]
		you = x[0]
		beats = Array(x[1].call().split("//"))
		menu = false
		_next()
	elif q == quests.size() + _extras().size(): _do_together()
	else: close()


func _next() -> void:
	if beats.is_empty():
		menu = true
		_t = 99.0
		# move on to the next thing you have not asked yet
		for k in npc.scripts.size():
			if not npc.asked.has(k):
				sel = k
				return
		sel = npc.scripts.size() + 1
		return
	var s: String = beats.pop_front()
	while s.contains("{"):
		var tag := s.get_slice("{", 1).get_slice("}", 0)
		s = s.replace("{%s}" % tag, "")
		var no := _tag(tag)
		if no != "":
			s = no
			beats.clear()
	_show(s.strip_edges())
	if beats.is_empty():
		menu = true
		if _after.size():
			choices = _after
			_after = []
			sel = 0


## Things that happen because of an answer. Returns a different answer if it cannot happen.
func _tag(t: String) -> String:
	var w := t.split(" ")
	var again: bool = npc.asked.has(t)
	match w[0]:
		"dance":
			npc.react(["flowA", "flowB", "flowC"].pick_random(), 6.0)
			Game.player.gesture("flowB", 6.0)
		"clap":
			npc.react("clap", 2.2)
			Game.play_at("bongo_slap", npc.global_position + Vector3(0, 1.2, 0), -6, 1.3, 15)
		"give":
			if again: return "I already gave you some! Share it with the ducks."
			Game.bag[w[1]] += int(w[2])
			Game.money_changed.emit()
		"book":
			npc.greeting = ["Well? Did it slip in between yet?", "Still awake? That's what they all say.", "You're back. Or you never left. The book's fuzzy on that."].pick_random()
		"key":
			Game.take_key(w[1], " ".join(w.slice(2)))
		"find":
			if again: return "You've still got the last one, haven't you?"
			_got(t.substr(5))
		"pay":
			var cost := float(w[1])
			if again: return "One each! Leave some for the others."
			if cost > Game.cash: return "Looks like you're a little short. No rush. I'm here till dark."
			Game.cash -= cost
			Game.play_at("coin", npc.global_position)
			_got(t.substr(4 + w[1].length() + 1))
		_: Quests.tag(w, npc)
	npc.asked[t] = true
	return ""


func _got(what: String) -> void:
	Game.finds.append(what)
	Game.found.emit(what)
	Game.money_changed.emit()


func _do_together() -> void:
	match _together():
		"Dance with them.":
			_tag("dance")
			_show(["Oh, we're doing this? We're doing this!", "Go, go, go!", "Ha! You've got moves."].pick_random())
		"Hug Brother Bear.":
			npc.react("talk2", 3.0)
			_show(["(He smells like campfire and oranges. He doesn't let go first. He never lets go first.)", "(Your feet leave the ground a little. You decide that's fine.)", "(Everything goes quiet for about four seconds. You didn't know it was loud.)"].pick_random())
		"High five!":
			_tag("clap")
			_show(["Nice one!", "Right in the middle. Good hands.", "Ow. Worth it."].pick_random())
		"Give a nod.": _show("(Nods back.)")
		_: _show("(They wave back with both hands.)")
	menu = true


func done_typing() -> bool:
	return _t * 48.0 >= text.length()


func _input(e: InputEvent) -> void:
	if npc == null or not Game.player.active: return
	var hit := true
	var n := options().size()
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode < KEY_1 + n: _advance(e.physical_keycode - KEY_1)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: _move(-1)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _move(1)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _advance(sel)
	elif e.is_action_pressed("talk") or e.is_action_pressed("use"): _advance(sel)
	elif e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_UP: _move(-1)
	elif e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_DPAD_DOWN: _move(1)
	elif not Game.player.is_mounted() and e.is_action_pressed("forward"): _move(-1)
	elif not Game.player.is_mounted() and e.is_action_pressed("back"): _move(1)
	elif e.is_action_pressed("pause"): close()
	else: hit = false
	if hit: get_viewport().set_input_as_handled()


func _move(d: int) -> void:
	if menu: sel = posmod(sel + d, options().size())


func _advance(i: int) -> void:
	if not menu: _next()
	elif not done_typing(): _t = 99.0
	else: pick(i)


func _process(d: float) -> void:
	_t += d
	if npc:
		if not is_instance_valid(npc): close()
		elif npc.global_position.distance_to(Game.player.global_position) > (12.0 if npc.riding() else 6.0):
			var who := npc.person
			close()
			Game.say("(%s is out of earshot.)" % who, "", 2.5)
	c.queue_redraw()


func _draw_all() -> void:
	if npc == null or not Game.player.active: return
	var S := c.size
	var opts := options()
	# to the right of the person, never over them
	var w := clampf(S.x * 0.40, 420.0, 620.0)
	var x := S.x - w - 36
	var th := body.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w - 56, 23).y
	var show_menu := menu and done_typing()
	var h := 62.0 + th + (opts.size() * 27.0 + 16.0 if show_menu else 24.0) + (22.0 if you else 0.0)
	var y := maxf(24.0, (S.y - h) * 0.55)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(INK, 0.86)
	sb.set_corner_radius_all(16)
	c.draw_style_box(sb, Rect2(x, y, w, h))
	c.draw_string(disp, Vector2(x + 28, y + 38), npc.person, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, SUN)
	y += 48
	if you:
		c.draw_string(body, Vector2(x + 28, y + 14), "You: " + you, HORIZONTAL_ALIGNMENT_LEFT, w - 56, 17, Color(CREAM, 0.6))
		y += 22
	if Game.trip > 0.12:
		var left := int(_t * 48.0)
		var ls := Trip.fold(body, text, w - 56, 23)
		for i in ls.size():
			Trip.wave(c, body, Vector2(x + 28, y + 22 + i * 28), ls[i].substr(0, maxi(left, 0)), 23, CREAM, Game.trip, i * 0.3, false)
			left -= ls[i].length()
	else: c.draw_multiline_string(body, Vector2(x + 28, y + 22), text.substr(0, int(_t * 48.0)), HORIZONTAL_ALIGNMENT_LEFT, w - 56, 23, -1, CREAM)
	y += th + 14
	if show_menu:
		var qa := npc.scripts.size()
		var qb := qa + Quests.for_person(npc).size()
		for i in opts.size():
			var on := i == sel
			if on:
				var hb := StyleBoxFlat.new()
				hb.bg_color = Color(SUN, 0.20)
				hb.set_corner_radius_all(7)
				c.draw_style_box(hb, Rect2(x + 18, y, w - 36, 26))
			var col := Color(CREAM, 1.0 if on else (0.45 if npc.asked.has(i) and choices.is_empty() else 0.85))
			if choices.is_empty() and i >= qa and i < qb: col = QUEST if on else Color(QUEST, 0.85)
			c.draw_string(body, Vector2(x + 28, y + 20), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, SUN)
			c.draw_string(body, Vector2(x + 52, y + 20), opts[i], HORIZONTAL_ALIGNMENT_LEFT, w - 90, 19, col)
			y += 27
	elif not menu and done_typing(): c.draw_string(body, Vector2(x + w - 110, y + 8), "E  more", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, SUN)
