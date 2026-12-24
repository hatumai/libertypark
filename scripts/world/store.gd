class_name Store
extends Interior
## The Lucky Penny Food Mart, on the corner across 1300 South from the park. A real store stood here in
## 2000; the name, the look and everybody inside are made up.

const RED := Color(0.72, 0.13, 0.10)
const GOLD := Color(0.98, 0.76, 0.20)
const CREAM := Color(0.92, 0.89, 0.80)
const FY := 2.60
const HW := 8.3      # half width, front to back
const HD := 7.65
const H := 3.0
var machine: Node3D
var fixed := false
var bell_t := 0.0
var inside := false


static func open(parent: Node) -> Store:
	var s := Store.new()
	s.name = "Store"
	s.size = Vector2(HW * 2, HD * 2)
	s.rng.seed = 716
	s.position = Vector3(-207.6, FY, 476.07)
	parent.add_child(s)
	Game.rooms.append({"inv": s.transform.affine_inverse(), "half": s.size * 0.5})
	s.build()
	return s


func build() -> void:
	_shell()
	_front()
	_sales_floor()
	_counter()
	_staff()
	_canopy()
	finish(42.0)


func _shell() -> void:
	var out := ["stone", CREAM * 0.92]
	var inn := ["paint", Color(0.82, 0.79, 0.70)]
	ground(-HW, -HD, HW, HD, Color(0.78, 0.76, 0.70))
	tiles(-HW, -HD, HW, HD, Color(0.52, 0.50, 0.46), 0.61)
	ceiling(-HW, -HD, HW, HD, H, Color(0.80, 0.79, 0.75))
	ceiling_grid(-HW, -HD, 4.6, HD, H)
	# front wall: glass either side of the doors
	wall(Vector2(-HW, HD), Vector2(-HW, -HD), 0, H + 0.6, out, inn, [[3.4, 5.4, 0.55, 2.45, "glass"], [HD, 1.9, 0.0, 2.15, "open"], [11.9, 5.4, 0.55, 2.45, "glass"]], 0.24)
	wall(Vector2(-HW, -HD), Vector2(HW, -HD), 0, H + 0.6, out, inn, [], 0.24)
	wall(Vector2(HW, -HD), Vector2(HW, HD), 0, H + 0.6, out, inn, [[13.2, 1.0, 0.0, 2.1, "door"]], 0.24)
	wall(Vector2(HW, HD), Vector2(-HW, HD), 0, H + 0.6, out, inn, [], 0.24)
	# flat roof with gear on it, and a red band round the top
	b.b("paint", Vector3(0, H + 0.35, 0), Vector3(HW * 2, 0.1, HD * 2), Color(0.42, 0.41, 0.39))
	for q in [[Vector3(-HW - 0.16, H + 0.1, 0), Vector3(0.2, 0.95, HD * 2 + 0.5)], [Vector3(0, H + 0.1, -HD - 0.16), Vector3(HW * 2 + 0.5, 0.95, 0.2)], [Vector3(0, H + 0.1, HD + 0.16), Vector3(HW * 2 + 0.5, 0.95, 0.2)]]:
		b.b("gloss", q[0], q[1], RED)
		b.b("gloss", q[0] - Vector3(0, 0.36, 0), q[1] * Vector3(1.0, 0.0, 1.0) + Vector3(0.03, 0.10, 0.03), GOLD)
	b.b("metal", Vector3(2, H + 1.0, 2), Vector3(2.2, 1.2, 1.6), STEEL)
	b.b("metal", Vector3(3.6, H + 0.8, -3), Vector3(1.2, 0.8, 1.2), STEEL)
	for x in [-6.0, -1.5, 2.6]:
		for z in [-4.6, 0.0, 4.6]: lamp(x, H, z, 6.0, 0.38)


func _front() -> void:
	# walkway one step up from the lot, with a ramp at the doors
	b.b("stone", Vector3(-HW - 1.15, -0.32, 0), Vector3(2.3, 0.60, HD * 2 + 0.4), Color(0.62, 0.61, 0.57))
	hard(Vector3(-HW - 1.15, -0.32, 0), Vector3(2.3, 0.60, HD * 2 + 0.4))
	var ramp := Transform3D(Basis(Vector3.BACK, 0.16), Vector3(-HW - 2.9, -0.16, 0))
	b.box("stone", ramp, Vector3(1.4, 0.12, 2.6), Color(0.66, 0.65, 0.60))
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.5, 0.12, HD * 2)
	cs.shape = bs
	sb.add_child(cs)
	sb.transform = ramp
	add_child(sb)
	var half := door(-HW, 0.47, PI / 2, 0.93, 2.1, {"glass": true, "other_half": true})
	door(-HW, -0.47, -PI / 2, 0.93, 2.1, {"glass": true, "sign": "PULL", "side": 1.0, "ink": RED, "twin": half})
	Town.letters(self, "LUCKY PENNY", Vector3(-HW - 0.28, H + 0.14, 0), -PI / 2, 0.62, GOLD, 160, "shrikhand-400")
	Town.letters(self, "FOOD MART", Vector3(-HW - 0.28, H + 0.12, 5.7), -PI / 2, 0.26, CREAM, 90)
	Town.letters(self, "COLD DRINKS", Vector3(-HW - 0.28, H + 0.12, -5.7), -PI / 2, 0.26, CREAM, 90)
	Town.letters(self, "LUCKY PENNY", Vector3(1.0, H + 0.14, -HD - 0.28), PI, 0.55, GOLD, 160, "shrikhand-400")
	# posters in the windows
	for p in [[-6.0, "2 HOT DOGS\n99¢", RED], [-4.4, "ICE\n10 LB $1.29", Color(0.15, 0.35, 0.62)], [-2.6, "POLAR SLUSH\n24 FLAVORS*\n*4 flavors", Color(0.45, 0.16, 0.50)], [2.6, "FRESH-ISH\nCOFFEE", Color(0.35, 0.2, 0.1)], [6.2, "CLEAN\nRESTROOM\n(ask)", Color(0.15, 0.42, 0.25)]]:
		f.b("paint", Vector3(-HW - 0.05, 1.15, p[0]), Vector3(0.01, 0.85, 0.8), p[2])
		Town.letters(self, p[1], Vector3(-HW - 0.065, 1.15, p[0]), -PI / 2, 0.11, Color(1, 0.97, 0.85), 40)
	# ice chest, payphone, bin, propane cage, newspaper boxes
	f.b("gloss", Vector3(-HW - 0.75, 0.85, -5.6), Vector3(0.9, 1.7, 2.0), Color(0.92, 0.93, 0.93))
	hard(Vector3(-HW - 0.75, 0.85, -5.6), Vector3(0.9, 1.7, 2.0))
	Town.letters(self, "ICE", Vector3(-HW - 1.21, 1.2, -5.6), -PI / 2, 0.5, Color(0.10, 0.32, 0.68), 70)
	f.b("metal", Vector3(-HW - 0.3, 1.35, 4.9), Vector3(0.32, 0.75, 0.42), Color(0.20, 0.28, 0.50))
	f.b("gloss", Vector3(-HW - 0.47, 1.42, 4.98), Vector3(0.05, 0.36, 0.14), Color(0.05, 0.05, 0.05))
	f.tube("metal", Vector3(-HW - 0.3, 0, 4.9), Vector3(-HW - 0.3, 1.0, 4.9), 0.05, 0.05, STEEL, 8)
	look(-HW - 0.5, 1.2, 4.9, "Pick up the payphone", ["A dial tone. You try to remember a number that isn't in your own house.", "Thirty-five cents. Somebody has scratched FREE THURSDAY into the metal. It isn't Thursday.", "You check the coin return. A button and a Canadian penny. You leave them for the next person."])
	for i in 3: f.b("gloss", Vector3(-HW - 0.45, 0.55, 6.0 + i * 0.55), Vector3(0.42, 1.1, 0.46), [Color(0.10, 0.25, 0.55), RED, Color(0.85, 0.65, 0.10)][i])
	look(-HW - 0.6, 0.9, 6.5, "Read the headlines", ["Sunday, July 16, 2000. High near 100. Storms by the middle of the week, says the paper, which said that last week too.", "DOWNTOWN STILL ONE BIG HOLE. Everybody interviewed agrees it will be lovely when it's finished.", "OLYMPICS 572 DAYS AWAY. Below that: LOCAL MAN SAYS HE IS READY NOW."])
	f.lathe("paint", T(-HW - 0.7, 0, 1.8), [[0.27, 0.0], [0.29, 0.9], [0.20, 1.02], [0.12, 1.05]], Color(0.35, 0.30, 0.25), 14)


func _sales_floor() -> void:
	# three islands of shelves, low enough to see over
	for i in 3: shelf(-0.9, -2.2 + i * 1.95, 0, 5.2, 1.35, 0.72, "food", 4, true)
	for q in [["CHIPS  NUTS  JERKY", -2.2], ["CANDY  COOKIES", -0.25], ["SOUP  FOIL  STRING", 1.7]]: sign_(q[0], -3.55, 1.52, q[1], -PI / 2, 0.075, CREAM, RED, 0.9 + 0.0, 14)
	look(-1.6, 1.0, -2.2, "Look over the snacks", ["Sunflower seeds in five flavors. The dill ones have been faced to the front by somebody with an agenda.", "A bag of chips for 99 cents that is mostly the sound of a bag of chips.", "Beef jerky, by the stick or by the foot. There's a ruler taped to the shelf."])
	look(-0.6, 1.0, 1.7, "Look over the odds and ends", ["Cat food, fuses, shoelaces, birthday candles, one single wooden spoon. Everything a person has ever run out of on a Sunday.", "A postcard rack. Every card says GREETINGS FROM SALT LAKE and shows a different lake.", "A ball of string, $2. The sign says: YOU'LL KNOW WHEN YOU NEED IT."])
	# cold case along the back: glass doors, bottles you can see from both sides
	for i in 5:
		var z := -HD + 0.75 + i * 1.18
		for e in [Vector3(4.6, 1.12, z - 0.57)]: f.b("metal", e, Vector3(0.10, 2.25, 0.07), STEEL)
		g.b("glass", Vector3(4.58, 1.15, z), Vector3(0.02, 1.95, 1.04), Color.WHITE)
		f.b("metal", Vector3(4.52, 1.15, z + 0.42), Vector3(0.04, 0.6, 0.04), STEEL)
		for r in 5:
			var y := 0.25 + r * 0.40
			f.b("metal", Vector3(4.95, y, z), Vector3(0.62, 0.02, 1.1), STEEL)
			var c: Color = GOODS[(i * 2 + r) % GOODS.size()]
			for k in 9: f.tube("gloss", Vector3(4.78, y + 0.01, z - 0.46 + k * 0.115), Vector3(4.78, y + 0.25, z - 0.46 + k * 0.115), 0.042, 0.022, c if k % 3 else c.lightened(0.3), 7)
	f.b("bulb", Vector3(4.68, 2.24, -HD + 3.1), Vector3(0.05, 0.05, 5.6), Color(0.95, 0.98, 1.0))
	b.b("paint", Vector3(4.6, 2.65, -HD + 3.05), Vector3(0.14, 0.72, 6.1), RED)
	hard(Vector3(4.6, 1.5, -HD + 3.05), Vector3(0.12, 3.0, 6.1))
	Town.letters(self, "COLD", Vector3(4.51, 2.66, -HD + 3.05), -PI / 2, 0.36, GOLD, 40, "shrikhand-400")
	sale(4.3, 1.1, -6.0, "Bottle of water ($0.99)", 0.99, "", ["So cold it hurts your hand. You drink half of it standing right there.", "You finish it before the door closes. The clerk watches with respect."])
	sale(4.3, 1.1, -3.6, "Root beer in glass ($1.09)", 1.09, "Root beer bottle cap", ["Brewed up some canyon or other. It tastes like a front porch."])
	# coffee, hot dogs and the slush machine on the north side
	counter(-2.0, -HD + 0.55, 0, 8.4, 0.75, 0.92, Color(0.60, 0.40, 0.24), Color(0.80, 0.78, 0.72))
	var t := T(-4.9, 0.93, -HD + 0.5)
	f.box("metal", t * T(0, 0.12, 0), Vector3(1.0, 0.22, 0.5), STEEL)
	for i in 7: f.tube("metal", t * Vector3(-0.44, 0.25, -0.18 + i * 0.06), t * Vector3(0.44, 0.25, -0.18 + i * 0.06), 0.022, 0.022, Color(0.85, 0.85, 0.86), 8)
	for i in 5: f.tube("gloss", t * Vector3(-0.32 + (i % 3) * 0.24, 0.285, -0.15 + i * 0.06), t * Vector3(-0.18 + (i % 3) * 0.24, 0.285, -0.15 + i * 0.06), 0.017, 0.017, Color(0.62, 0.24, 0.14), 8)
	g.box("glass", t * T(0, 0.42, 0.24), Vector3(1.0, 0.35, 0.01), Color.WHITE)
	sale(-4.9, 1.0, -HD + 1.1, "Hot dog off the roller ($0.69)", 0.69, "", ["It has been turning since before church. It is, somehow, perfect.", "Mustard, relish, onions, and a moment of doubt. Then it's gone.", "The last one on the roller. You feel you've released it."])
	for i in 3:
		f.lathe("metal", T(-3.4 + i * 0.36, 0.93, -HD + 0.5), [[0.14, 0.0], [0.14, 0.42], [0.10, 0.46], [0.0, 0.47]], [Color(0.10, 0.10, 0.10), STEEL, Color(0.45, 0.24, 0.12)][i], 14)
		f.b("gloss", Vector3(-3.4 + i * 0.36, 1.0, -HD + 0.66), Vector3(0.03, 0.05, 0.08), Color(0.1, 0.1, 0.1))
	sale(-3.1, 1.0, -HD + 1.1, "Coffee ($0.79)", 0.79, "", ["Ninety-eight degrees out, and you bought coffee. Nobody can tell you anything today.", "It tastes like a road trip in 1983. You mean that kindly."])
	_slush()
	sign_("POLAR SLUSH", 0.7, 2.25, -HD + 0.17, 0, 0.26, GOLD, Color(0.35, 0.12, 0.42), 2.6, 40, "shrikhand-400")
	# magazine rack and the arcade cabinet by the windows
	shelf(-HW + 0.45, 3.3, PI / 2, 2.2, 1.5, 0.4, "book", 4)
	look(-HW + 0.6, 1.0, 3.3, "Browse the magazines", ["Truck magazine, hair magazine, boat magazine. Utah has more boats per person than you would think.", "A computer magazine asks IS THE INTERNET OVER? on page one, and answers WHO KNOWS on page ninety.", "A guitar magazine with the good page already torn out."])
	var a := T(-HW + 0.75, 0, -5.9, PI / 2)
	f.box("paint", a * T(0, 0.9, -0.15), Vector3(0.72, 1.8, 0.7), Color(0.08, 0.08, 0.12))
	f.box("paint", a * T(0, 0.95, 0.24), Vector3(0.72, 0.10, 0.36), Color(0.10, 0.10, 0.16))
	f.box("bulb", a * T(0, 1.28, 0.205), Vector3(0.52, 0.42, 0.01), Color(0.05, 0.10, 0.22))
	for i in 9: f.box("bulb", a * T(-0.2 + 0.05 * i, 1.16 + 0.03 * ((i * 5) % 9), 0.213), Vector3(0.025, 0.025, 0.004), GOODS[i % 8])
	f.box("bulb", a * T(0, 1.68, 0.21), Vector3(0.66, 0.2, 0.01), Color(0.90, 0.35, 0.10))
	f.tube("gloss", a * Vector3(-0.15, 1.0, 0.28), a * Vector3(-0.15, 1.10, 0.28), 0.008, 0.008, Color.BLACK, 6)
	f.lathe("gloss", a * T(-0.15, 1.12, 0.28), [[0.0, -0.022], [0.022, 0.0], [0.0, 0.022]], RED, 8)
	hard(a * Vector3(0, 0.9, 0), Vector3(0.72, 1.8, 1.0), PI / 2)
	Town.letters(self, "MOTH PATROL", a * Vector3(0, 1.67, 0.222), PI / 2, 0.075, Color(1, 0.95, 0.7), 14, "shrikhand-400")
	var plays := [0]
	Game.add_interact(self, Vector3(-HW + 1.1, 1.2, -5.9), 1.5, "Play Moth Patrol ($0.25)", func():
		if not Game.spend(0.25): return
		plays[0] += 1
		Game.play_at("coin", global_position + Vector3(-HW, 1, -5.9), -4)
		var pts := rng.randi_range(2, 60) * 50
		Game.say("%d points. %s" % [pts, "The moths have won. The moths always win." if pts < 1500 else "The high score is 99,950 and belongs to DOT. You look at the clerk. The clerk looks away."], "", 5.0))


## Something to buy. what: "" = used up on the spot, otherwise it goes in your pocket.
func sale(x: float, y: float, z: float, label: String, cost: float, what: String, lines: Array, r := 1.5) -> void:
	var st := {"i": 0}
	Game.add_interact(self, Vector3(x, y, z), r, "Buy: " + label, func():
		if not Game.spend(cost): return
		Game.play_at("coin", global_position + Vector3(x, y, z), -6)
		if what != "" and not what in Game.finds:
			Game.finds.append(what)
			Game.found.emit(what)
		Game.say(lines[st.i % lines.size()], "", 5.0)
		st.i += 1)


func _slush() -> void:
	machine = Node3D.new()
	machine.position = Vector3(0.7, 0.93, -HD + 0.5)
	add_child(machine)
	var m := MB.new()
	m.b("metal", Vector3(0, 0.45, -0.05), Vector3(1.5, 0.9, 0.45), STEEL)
	m.b("gloss", Vector3(0, 0.98, -0.03), Vector3(1.5, 0.18, 0.5), Color(0.35, 0.12, 0.42))
	m.b("metal", Vector3(0, 0.02, 0.25), Vector3(1.5, 0.05, 0.3), Color(0.25, 0.25, 0.26))
	for i in 4:
		var x := -0.54 + i * 0.36
		m.tube("gloss", Vector3(x, 0.62, 0.18), Vector3(x, 0.62, 0.21), 0.14, 0.14, [Color(0.85, 0.06, 0.12), Color(0.10, 0.35, 0.90), Color(0.25, 0.75, 0.20), Color(0.95, 0.55, 0.10)][i], 18)
		m.b("metal", Vector3(x, 0.36, 0.22), Vector3(0.06, 0.12, 0.08), Color(0.15, 0.15, 0.15))
		if i > 0: _handle(m, x)
	m.node(machine, Vector3.ZERO, false, 45.0)
	hard(machine.position + Vector3(0, 0.45, 0), Vector3(1.5, 0.95, 0.5))
	var tag := Town.letters(machine, "OUT OF ORDER\n(so is the clerk)", Vector3(0, 0.62, 0.26), 0.05, 0.07, Color(0.1, 0.1, 0.1), 16)
	tag.name = "Tag"
	var paper := MB.new()
	paper.b("paint", Vector3(0, 0.62, 0.245), Vector3(0.62, 0.30, 0.004), Color(0.96, 0.94, 0.80), 0.0)
	paper.node(machine, Vector3.ZERO, false, 30.0).name = "Paper"
	Game.add_interact(machine, Vector3(0, 0.1, 0.4), 1.7, func() -> String: return "Pour a slush (free for life)" if fixed else "Look at the slush machine", func():
		if not fixed:
			Game.say("The motor hums a single sad note. One handle is missing, the cherry tank is dry, and there isn't a lid in sight. Ask at the counter.", "", 6.0)
			return
		Game.bag.slush += 1
		Game.money_changed.emit()
		Game.play_at("water", machine.global_position, -6, 1.6, 12)
		Game.say(["Cherry to the brim. Press F to drink it.", "You mix all four. It comes out brown. It is wonderful.", "A little dome of ice slides off the top and you catch it with your mouth like a champion."].pick_random(), "", 5.0))


static func _handle(m: MB, x: float) -> void:
	m.tube("metal", Vector3(x, 0.44, 0.24), Vector3(x, 0.52, 0.36), 0.012, 0.012, STEEL, 6)
	m.lathe("gloss", T(x, 0.54, 0.37), [[0.0, -0.03], [0.03, 0.0], [0.0, 0.03]], Color(0.08, 0.08, 0.08), 10)


## Dot has her machine back.
func fix() -> void:
	if fixed: return
	fixed = true
	machine.get_node("Tag").queue_free()
	machine.get_node("Paper").queue_free()
	var m := MB.new()
	_handle(m, -0.54)
	m.node(machine)
	Game.loop_at("motor", machine, Vector3(0, 0.5, 0), -24, 2, 9)


func _counter() -> void:
	# an L by the south windows; the clerk stands behind it
	counter(-3.2, 4.35, 0, 4.6, 0.7, 1.02, RED * 0.9, Color(0.75, 0.72, 0.64))
	counter(-5.6, 5.35, PI / 2, 2.7, 0.7, 1.02, RED * 0.9, Color(0.75, 0.72, 0.64))
	shelf(-3.0, HD - 0.35, PI, 5.0, 2.1, 0.35, "food", 5)
	# till, lottery sign, take-a-penny, jars
	f.b("paint", Vector3(-3.0, 1.18, 4.45), Vector3(0.45, 0.28, 0.45), Color(0.30, 0.30, 0.32))
	f.b("bulb", Vector3(-3.0, 1.42, 4.32), Vector3(0.26, 0.09, 0.02), Color(0.10, 0.45, 0.30))
	Town.letters(self, "$0.00", Vector3(-3.0, 1.42, 4.30), PI, 0.06, Color(0.6, 1.0, 0.75), 10)
	for i in 4: g.lathe("glass", T(-1.9 + i * 0.26, 1.03, 4.25), [[0.10, 0.0], [0.10, 0.22], [0.07, 0.26]], Color.WHITE, 12)
	for i in 4:
		for k in 14: f.b("gloss", Vector3(-1.9 + i * 0.26 + rng.randf_range(-0.05, 0.05), 1.05 + k * 0.012, 4.25 + rng.randf_range(-0.05, 0.05)), Vector3(0.04, 0.018, 0.02), GOODS[(i + k % 2) % 8], rng.randf() * 3)
	f.lathe("gloss", T(-3.8, 1.03, 4.2), [[0.05, 0.0], [0.08, 0.03], [0.07, 0.03], [0.0, 0.015]], Color(0.2, 0.4, 0.6), 14)
	for k in 6: f.lathe("metal", T(-3.8 + rng.randf_range(-0.03, 0.03), 1.045 + k * 0.002, 4.2 + rng.randf_range(-0.03, 0.03)), [[0.011, 0.0], [0.0, 0.002]], Color(0.72, 0.36, 0.18), 8)
	var pen := [0]
	Game.add_interact(self, Vector3(-3.8, 1.1, 4.0), 1.3, "Take a penny", func():
		pen[0] += 1
		if pen[0] > 7:
			Game.say("That's your bus-fare fortune made. Dot slides the dish six inches to the left.", "", 4.0)
			return
		Game.cash += 0.01
		Game.money_changed.emit()
		Game.play_at("coin", global_position + Vector3(-3.8, 1, 4), -10, 1.4)
		Game.say(["One lucky penny.", "Two. The sign does say TAKE a penny.", "Three. You're being watched, but fondly.", "Four. It's a hobby now.", "Five cents. Somewhere, a banker nods.", "Six.", "Seven. Lucky seven. That's enough."][pen[0] - 1], "", 3.0))
	sign_("NO, WE DON'T SELL\nLOTTERY TICKETS.\nIDAHO IS THAT WAY →", -5.6, 1.25, 4.02, PI, 0.05, Color(0.1, 0.1, 0.1), Color(0.95, 0.93, 0.80), 0.62, 12)
	sale(-2.3, 1.1, 4.0, "Sunflower seeds ($0.89)", 0.89, "Sunflower seeds, dill", ["Dill. You're one of those people now."], 1.2)
	sale(-1.4, 1.1, 4.0, "Salt water taffy, a nickel ($0.05)", 0.05, "Salt water taffy", ["Banana. It's always banana.", "It pulls out one memory and nearly one filling."], 1.2)
	var dot := person("vendor", "stand2", -3.6, 5.3, PI, "", 0.0)
	dot.alias = "Dot"
	dot.alias_look = "the clerk"
	dot.title = "Store clerk"
	Quests.people["Dot"] = dot
	person("skater", "stand", 2.9, -1.2, -PI / 2, "Shopper")
	person("jogger", "stand2", 3.4, -4.4, PI / 2, "Shopper")


func _staff() -> void:
	var inn := ["paint", Color(0.82, 0.79, 0.70)]
	var back := ["paint", Color(0.66, 0.70, 0.66)]
	# cold room in the north corner, stock room and office in the south one
	wall(Vector2(4.6, HD), Vector2(4.6, -HD + 6.1), 0, H, inn, back, [[3.5, 0.95, 0.0, 2.08, "door"]], 0.14)
	wall(Vector2(4.6, -HD + 6.15), Vector2(HW, -HD + 6.15), 0, H, back, ["metal", Color(0.75, 0.77, 0.78)], [[2.6, 0.95, 0.0, 2.05, "door"]], 0.14)
	door(4.6, HD - 3.5, PI / 2, 0.93, 2.05, {"col": Color(0.55, 0.56, 0.50), "sign": "STAFF\nONLY", "side": -1.0, "ink": RED, "name": "staff door", "say": ["Hey! Staff only back there! ...Oh, go on, then. Don't touch the mop.", "Mind the step. There isn't one, but people always look for it."], "who": "Dot"})
	door(7.2, -HD + 6.15, 0, 0.93, 2.02, {"col": Color(0.78, 0.79, 0.80), "mat": "metal", "name": "cooler door", "sign": "KEEP SHUT", "ink": Color(0.1, 0.1, 0.1), "say": ["Forty degrees colder in one step. You may live here now."]})
	door(HW, -HD + 13.2, PI / 2, 0.93, 2.05, {"col": Color(0.42, 0.42, 0.40), "name": "back door", "sign": "DELIVERIES", "side": 1.0})
	lamp(6.4, H, 1.6, 5.5, 0.45)
	lamp(6.4, H, 5.6, 5.5, 0.45)
	lamp(6.6, H, -4.6, 5.0, 0.4, Color(0.80, 0.92, 1.0))
	# stock room
	shelf(HW - 0.4, 0.7, -PI / 2, 3.2, 2.2, 0.5, "box", 4)
	boxes(5.5, 1.0, 3, 0.4, 4)
	# office corner: desk, safe, monitor, time clock, notices
	desk(5.6, HD - 0.55, PI, 1.5)
	chair(5.6, HD - 1.35, 0.3, Color(0.15, 0.15, 0.17))
	f.b("metal", Vector3(7.7, 0.35, HD - 0.5), Vector3(0.6, 0.7, 0.6), Color(0.20, 0.24, 0.22))
	f.lathe("metal", T(7.55, 0.42, HD - 0.80) * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO), [[0.07, 0.0], [0.07, 0.03], [0.0, 0.03]], STEEL, 14)
	board(6.7, 1.6, HD - 0.14, PI, 1.0, 0.8, 11)
	f.b("paint", Vector3(4.72, 1.45, 2.0), Vector3(0.12, 0.36, 0.28), Color(0.45, 0.46, 0.44))
	f.lathe("paint", T(4.79, 1.52, 2.0) * Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3.ZERO), [[0.09, 0.0], [0.0, 0.004]], Color(0.95, 0.94, 0.88), 16)
	look(6.7, 1.5, HD - 0.5, "Read the notices", ["SCHEDULE. Mon: Dot. Tue: Dot. Wed: Dot. Thu: Dot. Fri: Dot. Sat: Dot. Sun: ask Dot.", "TO WHOEVER TOOK MY YOGURT: I know it was you, and we both know there are only two of us. D.", "EMPLOYEE OF THE MONTH: Dot (1994 to present).", "THINGS WE HAVE BEEN ASKED FOR: a canoe. A priest. Half a stamp. 'The other kind.' Directions to a different store."], 1.4)
	look(5.6, 0.9, HD - 0.8, "Look at the desk", ["The security monitor shows four pictures of the store. In one of them, you're looking at the security monitor.", "A crossword, all filled in, every word in pen. 14 across is wrong, and so are all the ones that touch it.", "An order form: CHERRY SYRUP, 6 JUGS. Sent last Tuesday. There's a question mark drawn next to it, and then several more."], 1.4)
	look(7.6, 0.6, HD - 0.9, "Try the safe", ["Three turns right, two left. Nothing. Taped to the side: IT'S JUST MY LUNCH.", "Still lunch."], 1.2)
	look(4.95, 1.4, 2.0, "Punch the time clock", ["KA-CHUNK. You now work here. Congratulations. Your shift ended a minute ago.", "KA-CHUNK. Overtime."], 1.1)
	# mop sink and the restroom, which is a closet with ambitions
	sink(HW - 0.45, 3.1, -PI / 2, 0.6, true, false)
	f.tube("wood", Vector3(HW - 0.3, 0.1, 3.7), Vector3(HW - 0.18, 1.6, 3.75), 0.014, 0.014, OAK, 6)
	f.lathe("cloth", T(HW - 0.32, 0, 3.7), [[0.13, 0.0], [0.09, 0.14], [0.02, 0.2]], Color(0.75, 0.74, 0.68), 10)
	bucket(HW - 0.9, 4.1, Color(0.90, 0.72, 0.10), 0.0, Color(0.42, 0.44, 0.42))
	# inside the cold room: racks behind the glass, and Dot's coat
	for z in [-6.6, -4.4]: shelf(HW - 0.35, z, -PI / 2, 2.0, 2.0, 0.45, "box", 4)
	f.b("cloth", Vector3(5.4, 1.35, -HD + 6.02), Vector3(0.5, 0.9, 0.12), Color(0.55, 0.12, 0.20))
	look(5.4, 1.2, -HD + 5.7, "Check the coat", ["A heavy winter coat on a hook, in July. The label says DOT. The pocket says a half-eaten yogurt. Case closed.", "You put it back exactly as it was."], 1.3)
	look(5.2, 1.3, -5.6, "Look out through the bottles", ["From in here, the store is a row of hands reaching for root beer. You could pull one back. You don't. You think about it a lot.", "Somebody opens the door, sees you, closes it again, and picks a different door."], 1.2)


func _canopy() -> void:
	# two pumps under a flat roof, in the lot out front
	var c := Vector3(-223.4 - position.x, 0, 463.5 - position.z)
	var y := -0.15
	for z in [-3.4, 3.4]:
		b.b("paint", c + Vector3(0, 2.2 + y, z), Vector3(0.42, 4.6, 0.42), CREAM)
		hard(c + Vector3(0, 2, z), Vector3(0.45, 4.6, 0.45))
	b.b("paint", c + Vector3(0, 4.75, 0), Vector3(7.4, 0.75, 11.0), RED)
	b.b("paint", c + Vector3(0, 4.45, 0), Vector3(7.46, 0.14, 11.06), GOLD)
	b.b("paint", c + Vector3(0, 4.365, 0), Vector3(7.2, 0.03, 10.8), Color(0.93, 0.92, 0.88))
	Town.letters(self, "LUCKY PENNY", c + Vector3(-3.74, 4.8, 0), -PI / 2, 0.5, GOLD, 150, "shrikhand-400")
	Town.letters(self, "LUCKY PENNY", c + Vector3(0, 4.8, -5.55), PI, 0.5, GOLD, 150, "shrikhand-400")
	b.b("stone", c + Vector3(0, -0.12, 0), Vector3(1.5, 0.34, 8.4), Color(0.62, 0.61, 0.57))
	hard(c + Vector3(0, -0.12, 0), Vector3(1.5, 0.34, 8.4))
	for z in [-1.6, 1.6]:
		var o := c + Vector3(0, 0.05, z)
		f.b("gloss", o + Vector3(0, 0.75, 0), Vector3(0.55, 1.5, 0.95), Color(0.90, 0.89, 0.84))
		f.b("gloss", o + Vector3(0, 1.62, 0), Vector3(0.60, 0.26, 1.0), RED)
		for s in [-1.0, 1.0]:
			f.b("gloss", o + Vector3(s * 0.28, 1.15, 0), Vector3(0.02, 0.36, 0.6), Color(0.08, 0.09, 0.08))
			Town.letters(self, "$1.559", o + Vector3(s * 0.297, 1.2, 0), s * PI / 2, 0.09, Color(0.75, 1.0, 0.7), 20)
			f.b("gloss", o + Vector3(s * 0.31, 0.8, 0.40), Vector3(0.08, 0.24, 0.1), Color(0.05, 0.05, 0.05))
			var hose := []
			for k in 9: hose.append(o + Vector3(s * (0.32 + 0.10 * sin(PI * k / 8.0)), 0.8 - 0.55 * sin(PI * k / 8.0), 0.40 - 0.06 * k))
			f.path("cloth", hose, 0.018, Color(0.05, 0.05, 0.05), 6)
		hard(o + Vector3(0, 0.9, 0), Vector3(0.6, 1.8, 1.0))
	var note := ["Regular, $1.559 a gallon. A man at the other pump says it was ninety-nine cents last year, to nobody, and then says it again.", "The squeegee bucket is mostly bugs. The squeegee is mostly handle."]
	look(c.x, 1.0, c.z, "Look at the pump", note, 2.0)
	# price sign on the corner
	var s := Vector3(-231.0 - position.x, -0.2, 452.0 - position.z)
	for z in [-0.8, 0.8]: b.b("paint", s + Vector3(0, 2.4, z), Vector3(0.18, 5.0, 0.18), Color(0.35, 0.34, 0.32))
	b.b("gloss", s + Vector3(0, 5.4, 0), Vector3(0.35, 1.5, 3.0), RED)
	b.b("gloss", s + Vector3(0, 3.9, 0), Vector3(0.30, 1.3, 2.6), Color(0.95, 0.94, 0.88))
	hard(s + Vector3(0, 2, 0), Vector3(0.3, 4, 1.9))
	for q in [-1.0, 1.0]:
		Town.letters(self, "LUCKY\nPENNY", s + Vector3(q * 0.19, 5.4, 0), q * PI / 2, 0.42, GOLD, 170, "shrikhand-400")
		Town.letters(self, "UNLEADED\n1.55⁹", s + Vector3(q * 0.165, 3.9, 0), q * PI / 2, 0.36, Color(0.12, 0.12, 0.12), 130)


func _process(d: float) -> void:
	if Game.player == null: return
	bell_t -= d
	var q := to_local(Game.player.global_position)
	var now := absf(q.x) < HW and absf(q.z) < HD
	if now != inside:
		inside = now
		if bell_t < 0.0 and q.x < -HW + 1.5:
			bell_t = 2.0
			Game.play_at("bell", global_position + Vector3(-HW, 2.2, 0), -8, 1.0, 14)
