class_name Hall
extends Interior
## The park's own buildings, walls and doors put up from assets/data/places.json and then furnished
## room by room. Where the rooms are is mostly our own guess; see SOURCES.md.
## Locked rooms open with a ring of keys. The gardener lends you the shop key, and the shop has the rest.

const LOOK := {
	"chase_house": {"wall": Color(0.76, 0.62, 0.48), "roof": "none", "floor": ["wood", Color(0.52, 0.38, 0.24)], "in": Color(0.80, 0.74, 0.64), "win": [0.95, 0.75, 2.25], "gap": 2.3, "door": Color(0.17, 0.29, 0.20)},
	"chase_mill": {"wall": Color(0.74, 0.66, 0.53), "roof": "none", "floor": ["wood", Color(0.60, 0.44, 0.26)], "in": Color(0.86, 0.83, 0.76), "win": [0.9, 1.1, 2.2], "gap": 3.0, "door": Color(0.30, 0.22, 0.15)},
	"greenhouse": {"wall": Color(0.70, 0.66, 0.58), "roof": "glass", "floor": ["paint", Color(0.56, 0.52, 0.45)], "in": Color(0.86, 0.87, 0.82), "win": [1.2, 0.9, 2.1], "gap": 2.6, "door": Color(0.85, 0.86, 0.82)},
	"north_shelter": {"floor": ["gloss", Color(0.62, 0.54, 0.42)], "wall": Color(0.62, 0.40, 0.30), "roof": "gable", "win": [1.8, 0.8, 2.3], "gap": 2.6, "door": Color(0.17, 0.29, 0.20)},
	"pool_building": {"floor": ["gloss", Color(0.62, 0.62, 0.54)], "wall": Color(0.80, 0.77, 0.70), "roof": "flat", "in": Color(0.80, 0.86, 0.86), "win": [1.2, 1.9, 2.4], "gap": 3.0, "door": Color(0.12, 0.36, 0.52)},
	"tennis_clubhouse": {"floor": ["paint", Color(0.30, 0.40, 0.32)], "wall": Color(0.64, 0.42, 0.32), "roof": "gable", "win": [1.3, 0.9, 2.1], "gap": 3.2, "door": Color(0.17, 0.29, 0.20)},
	"maintenance": {"floor": ["paint", Color(0.50, 0.47, 0.42)], "wall": Color(0.62, 0.55, 0.46), "roof": "flat", "in": Color(0.66, 0.68, 0.66), "win": [1.2, 1.4, 2.4], "gap": 3.6, "door": Color(0.35, 0.38, 0.36)},
	"utility_hut": {"floor": ["paint", Color(0.50, 0.47, 0.42)], "wall": Color(0.66, 0.60, 0.52), "roof": "gable", "win": [], "door": Color(0.35, 0.38, 0.36), "in": Color(0.62, 0.62, 0.60)},
	"av_ticket": {"floor": ["wood", Color(0.55, 0.41, 0.27)], "wall": Color(0.70, 0.52, 0.36), "roof": "gable", "win": [1.1, 0.95, 2.05], "gap": 2.4, "door": Color(0.17, 0.34, 0.28)},
	"av_office": {"floor": ["paint", Color(0.46, 0.40, 0.33)], "wall": Color(0.62, 0.40, 0.30), "roof": "gable", "win": [1.0, 0.85, 2.05], "gap": 2.8, "door": Color(0.17, 0.34, 0.28)},
	"av_feed": {"floor": ["gloss", Color(0.58, 0.50, 0.40)], "wall": Color(0.70, 0.62, 0.50), "roof": "gable", "win": [1.0, 1.2, 2.1], "gap": 3.2, "in": Color(0.86, 0.88, 0.85), "door": Color(0.17, 0.34, 0.28)},
	"av_birdhouse": {"floor": ["gloss", Color(0.45, 0.42, 0.34)], "wall": Color(0.70, 0.62, 0.50), "roof": "flat", "win": [], "in": Color(0.42, 0.52, 0.38), "door": Color(0.17, 0.34, 0.28)},
	"av_health": {"wall": Color(0.62, 0.55, 0.46), "roof": "gable", "win": [1.0, 1.2, 2.1], "gap": 3.4, "in": Color(0.86, 0.89, 0.88), "door": Color(0.17, 0.34, 0.28)},
	"av_store": {"floor": ["paint", Color(0.50, 0.47, 0.42)], "wall": Color(0.60, 0.62, 0.58), "roof": "gable", "win": [], "in": Color(0.60, 0.61, 0.58), "door": Color(0.17, 0.34, 0.28)},
	"av_shed": {"floor": ["paint", Color(0.46, 0.40, 0.33)], "wall": Color(0.52, 0.44, 0.34), "roof": "gable", "win": [0.9, 1.4, 2.2], "gap": 5.0, "in": Color(0.55, 0.47, 0.36), "door": Color(0.17, 0.34, 0.28)},
	"carousel_shop": {"floor": ["wood", Color(0.46, 0.35, 0.24)], "wall": Color(0.70, 0.18, 0.15), "roof": "gable", "win": [0.9, 1.0, 1.9], "gap": 3.0, "in": Color(0.80, 0.76, 0.66), "door": Color(0.94, 0.90, 0.78)},
	"stand_back": {"wall": Color(0.94, 0.90, 0.80), "roof": "flat", "win": [], "in": Color(0.84, 0.82, 0.75), "door": Color(0.74, 0.14, 0.12)},
	"wc": {"wall": Color(0.58, 0.32, 0.24), "roof": "gable", "win": [0.7, 1.95, 2.35], "gap": 2.4, "in": Color(0.78, 0.82, 0.78), "door": Color(0.17, 0.29, 0.20)},
}
const ROOF := Color(0.28, 0.24, 0.22)
const NO_SIGN := ["house1", "house2", "head"]
const DARK := Color(0.10, 0.11, 0.12)

var id := ""
var p: Dictionary
var l: Dictionary
var H := 2.6
var H2 := 0.0          # height of the upper floor, if there is one
var _well := Rect2()   # keep the stairs clear
var _shell_kids := 0
var _holes := []       # doors and windows: [x, z, storey, half width, "door" or "window"]
var y0 := 0.0          # the floor furniture is standing on


static func open_all(parent: Node) -> void:
	for q in Game.places.buildings:
		var h := Hall.new()
		h.id = q.id
		h.p = q
		h.name = String(q.id).to_pascal_case()
		h.rng.seed = hash(q.id)
		h.size = Vector2(q.s[0], q.s[1])
		h.transform = Transform3D(Basis(Vector3.UP, -deg_to_rad(q.yaw)), Vector3(q.c[0], q.y, q.c[1]))
		parent.add_child(h)
		Game.rooms.append({"inv": h.transform.affine_inverse(), "half": h.size * 0.5 + Vector2(0.1, 0.1)})
		h.build()


func build() -> void:
	H = p.h
	l = LOOK["wc" if "restroom" in id else id]
	for r in p.rooms: if r.fl > 0: H2 = H + 0.2
	_walls()
	_roof()
	_shell_kids = get_child_count()
	var fit := "_wc" if "restroom" in id else "_" + id
	if has_method(fit): call(fit)
	else: push_error("nothing inside " + id)
	_dress()
	finish([24.0, 38.0, 48.0][Game.quality])


func room(rid: String) -> Rect2:
	for r in p.rooms: if r.id == rid: return Rect2(r.r[0], r.r[1], r.r[2] - r.r[0], r.r[3] - r.r[1])
	return Rect2()


func _at(x: float, z: float, fl: int) -> int:
	for i in p.rooms.size():
		var r: Array = p.rooms[i].r
		if int(p.rooms[i].fl) == fl and x > r[0] and x < r[2] and z > r[1] and z < r[3]: return i
	return -1


# ---------------------------------------------------------------- walls, floors, doors

func _walls() -> void:
	var fl_mat: Array = l.get("floor", ["gloss", Color(0.70, 0.69, 0.64)])
	for r in p.rooms:
		if r.fl == 0:
			ground(r.r[0], r.r[1], r.r[2], r.r[3], fl_mat[1] * rng.randf_range(0.95, 1.03), fl_mat[0])
			if fl_mat[0] == "gloss": tiles(r.r[0], r.r[1], r.r[2], r.r[3], fl_mat[1] * 0.72, 0.61)
			elif fl_mat[0] == "wood":
				var x: float = r.r[0]
				while x < r.r[2] - 0.05:
					f.b("paint", Vector3(x, 0.002, (r.r[1] + r.r[3]) * 0.5), Vector3(0.008, 0.004, r.r[3] - r.r[1]), fl_mat[1] * 0.45)
					x += 0.19
			if H2 == 0.0 and not _glassy(r.id): ceiling(r.r[0], r.r[1], r.r[2], r.r[3], H)
			if not _glassy(r.id): _light(r, 0.0)
		else:
			ceiling(r.r[0], r.r[1], r.r[2], r.r[3], H2 + H - 0.15)
			_light(r, H2)
	for fl in (2 if H2 > 0.0 else 1):
		for across in 2:
			var lines := {}
			var stops := {}
			for r in p.rooms:
				if int(r.fl) != fl: continue
				for i in 2:
					lines[snappedf(r.r[across + i * 2], 0.01)] = true
					stops[snappedf(r.r[1 - across + i * 2], 0.01)] = true
			var s: Array = stops.keys()
			s.sort()
			for c: float in lines:
				var from := 0.0
				var pair := [-2, -2]
				for i in s.size():
					var now := [-1, -1]
					if i < s.size() - 1:
						var m: float = (s[i] + s[i + 1]) * 0.5
						now = [_at(c - 0.02, m, fl), _at(c + 0.02, m, fl)] if across == 0 else [_at(m, c - 0.02, fl), _at(m, c + 0.02, fl)]
					if now != pair:
						if pair[0] != pair[1]: _one_wall(across, c, from, s[i], pair, fl)
						pair = now
						from = s[i]


func _light(r: Dictionary, y: float) -> void:
	var w: float = r.r[2] - r.r[0]
	var d: float = r.r[3] - r.r[1]
	var top := (H if y == 0.0 else H2 + H - 0.15)
	var nx := maxi(1, int(round(w / 6.0)))
	var nz := maxi(1, int(round(d / 6.5)))
	var old: bool = id in ["chase_house", "chase_mill"]
	for i in nx:
		for k in nz: lamp(r.r[0] + w * (i + 0.5) / nx, top, r.r[1] + d * (k + 0.5) / nz, clampf(maxf(w / nx, d / nz) * 1.3, 3.5, 7.0), 0.42 if not old else 0.55, Color(1.0, 0.97, 0.88) if not old else Color(1.0, 0.82, 0.55), not old)


func _glassy(rid: String) -> bool:
	return rid in ["house1", "house2", "old"]


func _one_wall(across: int, c: float, s0: float, s1: float, pair: Array, fl: int) -> void:
	var y := H2 * fl
	var outer: bool = -1 in pair
	var thick := 0.26 if outer else 0.14
	var here: Dictionary = p.rooms[pair[0] if pair[0] >= 0 else pair[1]]
	var glassy := outer and _glassy(here.id)
	var e := thick * 0.5
	var a := Vector2(c, s0 - e) if across == 0 else Vector2(s0 - e, c)
	var z := Vector2(c, s1 + e) if across == 0 else Vector2(s1 + e, c)
	var L := a.distance_to(z)
	var gaps := []
	for d in p.doors:
		if d.kind == "stairs": continue
		var ra: Dictionary = p.rooms.filter(func(r): return r.id == d.a)[0]
		if int(ra.fl) != fl: continue
		var q := Vector2(d.at[0], d.at[1])
		var off := absf(q.x - c) if across == 0 else absf(q.y - c)
		var s := q.y if across == 0 else q.x
		if off > 0.4 or s < s0 or s > s1 or not (d.b == "out" or d.b == "stand") == outer: continue
		var wide: float = 3.0 if d.kind == "roll" else 1.0
		gaps.append([s - s0 + e, wide, 0.0, 2.6 if d.kind == "roll" else 2.1, "door" if d.kind == "door" else "open"])
		if d.kind == "door": _hang(d, across, c, s, y, ra, outer)
	if glassy:
		# tall panes on a low wall, all the way along
		var n := maxi(1, int(L / 3.0))
		var g0 := gaps.duplicate()
		for i in n:
			var m := L * (i + 0.5) / n
			if g0.all(func(q): return absf(q[0] - m) > L / n * 0.5 + 0.6): gaps.append([m, L / n - 0.12, 0.8, H - 0.1, "glass"])
	elif outer and l.win.size() and not p.rooms[maxi(pair[0], pair[1])].id in ["chase", "store", "pump", "bay"]:
		var n := int((L - 0.8) / float(l.gap))
		var g0 := gaps.duplicate()
		for i in n:
			var m := L * 0.5 + (i - (n - 1) * 0.5) * float(l.gap)
			if g0.all(func(q): return absf(q[0] - m) > 1.2 + l.win[0] * 0.5) and not _stairs_at(across, c, m + s0, fl): gaps.append([m, l.win[0], l.win[1], l.win[2], "window"])
	var out: Array = ["stone", l.wall]
	var inn: Array = ["paint", l.get("in", Color(0.84, 0.81, 0.73))]
	# walking along +z the right hand is west; along +x it is the +z side
	var lo: Array = out if pair[0] < 0 else inn
	var hi: Array = out if pair[1] < 0 else inn
	var top := (y + H + (0.3 if H2 == 0.0 else (0.2 if fl == 0 else 0.0))) if outer else y + H
	if outer and fl == 1: top = H2 + H
	for q in gaps:
		var m: Vector2 = a.lerp(z, float(q[0]) / L)
		_holes.append([m.x, m.y, fl, float(q[1]) * 0.5, "door" if q[4] in ["door", "open"] else "window"])
	if not glassy: _skirt(a, z, y, gaps, thick, pair)
	if across == 0: wall(a, z, y, top, hi, lo, gaps, thick)
	else: wall(a, z, y, top, lo, hi, gaps, thick)


## Skirting board, and a darker band of paint in the working rooms, on whichever sides are indoors.
func _skirt(a: Vector2, z: Vector2, y: float, gaps: Array, thick: float, pair: Array) -> void:
	var L := a.distance_to(z)
	var dir := (z - a) / L
	var yaw := atan2(-dir.y, dir.x)
	var cuts := gaps.filter(func(q): return q[2] < 0.5)
	cuts.sort_custom(func(u, v): return u[0] < v[0])
	var bits := []
	var s := thick
	for q in cuts:
		bits.append([s, q[0] - q[1] * 0.5 - 0.05])
		s = q[0] + q[1] * 0.5 + 0.05
	bits.append([s, L - thick])
	# side +1 of the wall is its local +z: east-west walls see the southern room there, north-south walls the western
	var along_x := absf(dir.x) > 0.5
	for side in [1.0, -1.0]:
		var who: int = pair[1] if (side > 0.0) == along_x else pair[0]
		if who < 0: continue
		var rid: String = p.rooms[who].id
		var kind := _kind(rid)
		if kind == "cage": continue
		var tall: float = {"wc": 1.25, "kitchen": 1.05, "work": 1.1, "store": 0.0, "old": 0.0, "clinic": 1.05}.get(kind, 0.0)
		for q in bits:
			if q[1] - q[0] < 0.05: continue
			var m: Vector2 = a + dir * (q[0] + q[1]) * 0.5
			var t := T(m.x, y, m.y, yaw)
			var inn: Color = l.get("in", Color(0.84, 0.81, 0.73))
			if tall > 0.0: f.box("gloss", t * T(0, tall * 0.5, side * (thick * 0.5 + 0.004)), Vector3(q[1] - q[0], tall, 0.008), {"wc": Color(0.46, 0.60, 0.56), "kitchen": Color(0.70, 0.60, 0.42), "work": Color(0.36, 0.44, 0.42), "clinic": Color(0.50, 0.62, 0.62)}[kind])
			f.box("paint", t * T(0, 0.055, side * (thick * 0.5 + 0.010)), Vector3(q[1] - q[0], 0.11, 0.02), inn.darkened(0.55) if kind != "old" else Color(0.86, 0.84, 0.78))


func _kind(rid: String) -> String:
	if rid in ["women", "men", "bath"]: return "wc"
	if rid in ["ex1", "ex2", "ex3", "house1", "house2", "old", "chase", "stand", "view"]: return "cage"
	if id == "chase_mill" or id == "chase_house": return "old"
	if rid == "kitchen" or rid == "prep": return "kitchen"
	if rid in ["incub", "brood", "exam", "quar", "service"]: return "clinic"
	if rid in ["office", "front", "guard", "booth", "string", "old_tanks"]: return "office"
	if rid in ["bay", "boiler", "pump", "in"] or id in ["maintenance", "carousel_shop"]: return "work"
	if rid in ["store", "shed", "back"]: return "store"
	if rid == "bed": return "bed"
	return "public"


# ---------------------------------------------------------------- the ordinary clutter along the walls

const PRINTS := [[Color(0.55, 0.72, 0.86), Color(0.30, 0.44, 0.30), Color(0.90, 0.82, 0.55)], [Color(0.92, 0.66, 0.42), Color(0.44, 0.30, 0.36), Color(0.95, 0.88, 0.62)], [Color(0.72, 0.82, 0.86), Color(0.62, 0.64, 0.68), Color(0.96, 0.96, 0.94)], [Color(0.36, 0.42, 0.62), Color(0.16, 0.20, 0.30), Color(0.94, 0.92, 0.80)]]
const NOTICES := ["WASH YOUR HANDS\nyes, you", "EMPLOYEE OF\nTHE MONTH:\nALL OF US", "THIS DOOR\nSTICKS. SO DO WE.", "IN CASE OF FIRE:\noutside", "LOST: one glove\nFOUND: one glove\nnot the same glove", "0 DAYS SINCE\nSOMEBODY FED\nTHE SQUIRREL", "PICK UP AFTER\nYOURSELF.\nBE KIND. LIFT\nWITH YOUR KNEES.", "LABEL YOUR LUNCH", "MEETING TUESDAY\nabout meetings"]


func _dress() -> void:
	var stuff := []           # furniture already standing: centre and reach
	var near := []            # things to press
	for i in range(_shell_kids, get_child_count()):
		var n := get_child(i)
		if n is StaticBody3D:
			var sz: Vector3 = ((n.get_child(0) as CollisionShape3D).shape as BoxShape3D).size
			if absf(n.position.y) < 6.0: stuff.append([n.position, sz, n.rotation.y])
		elif n is Label3D: near.append(n.position)
	for q in Game.interactables:
		if q.node == self: near.append(basis.inverse() * q.off)
	if _well.has_area(): stuff.append([Vector3(_well.get_center().x, 3.0, _well.get_center().y), Vector3(_well.size.x, 12.0, _well.size.y), 0.0])
	for r in p.rooms:
		var kind := _kind(r.id)
		if kind == "cage": continue
		if int(r.fl) == 1:
			_upstairs(_dress_room.bind(r, kind, stuff, near))
		else: _dress_room(r, kind, stuff, near)


func _dress_room(r: Dictionary, kind: String, stuff: Array, near: Array) -> void:
	var up: float = H2 * int(r.fl)
	var q := Rect2(r.r[0], r.r[1], r.r[2] - r.r[0], r.r[3] - r.r[1]).grow(-0.09)
	var free := func(c: Vector2, half: Vector2, y_lo: float, y_hi: float) -> bool:
		for u in stuff:
			var at: Vector3 = u[0]
			var sz: Vector3 = u[1]
			if at.y + sz.y * 0.5 < up + y_lo + 0.05 or at.y - sz.y * 0.5 > up + y_hi: continue
			var turn: bool = absf(sin(u[2])) > 0.7
			var hx := (sz.z if turn else sz.x) * 0.5 + half.x + 0.12
			var hz := (sz.x if turn else sz.z) * 0.5 + half.y + 0.12
			if absf(at.x - c.x) < hx and absf(at.z - c.y) < hz: return false
		return true
	var clear := func(c: Vector2, half: float, doors_only: bool) -> bool:
		for u in _holes:
			if int(u[2]) != int(r.fl): continue
			if doors_only and u[4] == "window": continue
			if Vector2(u[0], u[1]).distance_to(c) < float(u[3]) + half + (0.55 if u[4] == "door" else 0.1): return false
		return true
	# four walls: start, direction, inward yaw
	for w in [[q.position, Vector2(1, 0), q.size.x, 0.0], [Vector2(q.position.x, q.end.y), Vector2(1, 0), q.size.x, PI], [q.position, Vector2(0, 1), q.size.y, PI / 2], [Vector2(q.end.x, q.position.y), Vector2(0, 1), q.size.y, -PI / 2]]:
		var yaw: float = w[3]
		var inn := Vector2(sin(yaw), cos(yaw))
		var s := 0.65
		while s < float(w[2]) - 0.6:
			var c: Vector2 = w[0] + w[1] * s
			var hung: bool = near.any(func(k): return Vector2(k.x, k.z).distance_to(c) < 0.75 and absf(k.y - up - 1.5) < 0.9)
			if not hung and rng.randf() < 0.55 and clear.call(c, 0.35, false) and free.call(c + inn * 0.1, Vector2(0.3, 0.3), 1.0, 2.2): _hung(kind, c + inn * 0.012, yaw)
			var wide := 0.45
			var mid: Vector2 = c + inn * 0.34
			if rng.randf() < 0.62 and clear.call(c, 0.45, true) and free.call(mid, Vector2(wide, 0.36) if w[1].x > 0 else Vector2(0.36, wide), 0.0, 1.2) and not near.any(func(k): return Vector2(k.x, k.z).distance_to(mid) < 0.6):
				_stood(kind, mid, yaw)
			s += rng.randf_range(1.05, 1.5)
	# something out in the floor of the bigger rooms
	var many := int(q.get_area() / 26.0) if kind in ["old", "store", "work"] else 0
	for i in many:
		for k in 8:
			var c := q.position + Vector2(rng.randf_range(1.4, maxf(1.5, q.size.x - 1.4)), rng.randf_range(1.4, maxf(1.5, q.size.y - 1.4)))
			if not q.grow(-1.2).has_point(c) or not free.call(c, Vector2(1.0, 1.0), 0.0, 1.5) or not clear.call(c, 1.0, true): continue
			if near.any(func(u): return Vector2(u.x, u.z).distance_to(c) < 1.2): continue
			if kind == "old": _sheeted(c, rng.randf() * TAU)
			else: boxes(c.x, c.y, 2, 0.35, 3)
			stuff.append([Vector3(c.x, up + 0.5, c.y), Vector3(1.4, 1.2, 1.4), 0.0])
			break


## Furniture under a dust sheet.
func _sheeted(c: Vector2, yaw: float) -> void:
	var t := T(c.x, 0, c.y, yaw)
	var h := rng.randf_range(0.6, 1.1)
	var col := Color(0.66, 0.63, 0.56)
	var w := rng.randf_range(0.9, 1.5)
	f.box("cloth", t * T(0, h * 0.5, 0), Vector3(w, h, 0.7), col)
	f.box("cloth", t * T(0, h + 0.18, -0.24) * Transform3D(Basis(Vector3.RIGHT, -0.15), Vector3.ZERO), Vector3(w * 0.9, 0.5, 0.18), col * 0.97)
	for k in 6: f.box("cloth", t * T((k - 2.5) * w / 6.0, h * 0.45, 0.36, 0.2 if k % 2 else -0.2), Vector3(w / 5.6, h * 0.9, 0.03), col * (0.92 if k % 2 else 1.0))
	hard(Vector3(c.x, h * 0.5, c.y), Vector3(w, h, 0.7), yaw)


func _picture(c: Vector2, yaw: float, w: float, h: float) -> void:
	var t := T(c.x, 1.6, c.y, yaw)
	var k: Array = PRINTS[rng.randi() % PRINTS.size()]
	f.box("wood", t, Vector3(w + 0.08, h + 0.08, 0.03), OAK * rng.randf_range(0.5, 1.1))
	f.box("paint", t * T(0, 0, 0.012), Vector3(w, h, 0.012), Color(0.94, 0.92, 0.86))
	var iw := w * 0.82
	var ih := h * 0.78
	f.box("paint", t * T(0, 0, 0.018), Vector3(iw, ih, 0.004), k[0])
	f.box("paint", t * T(0, -ih * 0.34, 0.020), Vector3(iw, ih * 0.32, 0.004), k[1])
	for i in 3: f.lathe("paint", t * T((i - 1) * iw * 0.3, -ih * 0.18, 0.017) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[iw * 0.17, 0.0], [0.0, 0.006]], (k[1] as Color).lightened(0.12 * i), 3)
	f.lathe("paint", t * T(iw * 0.24, ih * 0.24, 0.02) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[ih * 0.09, 0.0], [0.0, 0.003]], k[2], 14)


func _hung(kind: String, c: Vector2, yaw: float) -> void:
	var t := T(c.x, 1.55, c.y, yaw)
	var u := rng.randf()
	match kind:
		"wc":
			if u < 0.5:
				f.box("metal", t * T(0, -0.15, 0.06), Vector3(0.28, 0.36, 0.12), STEEL)
				f.box("paint", t * T(0, -0.36, 0.07), Vector3(0.2, 0.1, 0.02), Color(0.86, 0.80, 0.66))
			else: sign_(NOTICES[0], c.x + sin(yaw) * 0.015, 1.6, c.y + cos(yaw) * 0.015, yaw, 0.05, Color(0.12, 0.25, 0.45), Color(0.95, 0.95, 0.92), 0.55, 9)
		"old":
			_picture(c, yaw, rng.randf_range(0.4, 0.8), rng.randf_range(0.35, 0.55))
		_:
			if u < 0.35: _picture(c, yaw, rng.randf_range(0.45, 0.7), rng.randf_range(0.4, 0.55))
			elif u < 0.6: sign_(NOTICES[rng.randi() % NOTICES.size()], c.x + sin(yaw) * 0.015, 1.6, c.y + cos(yaw) * 0.015, yaw, 0.05, Color(0.14, 0.14, 0.16), [Color(0.95, 0.93, 0.70), Color(0.94, 0.94, 0.92), Color(0.80, 0.90, 0.95)][rng.randi() % 3], 0.62, 9)
			elif u < 0.75 or kind in ["work", "store"]:
				hooks(c.x, 1.65, c.y, yaw, 0.7, 4, [Color(0.25, 0.35, 0.28), Color(0.62, 0.55, 0.40), Color(0.70, 0.25, 0.18), Color(0.30, 0.34, 0.45)], 0.55)
			elif u < 0.9:
				# a clock, right as far as anybody knows
				var o := t * T(0, 0.35, 0.0) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
				f.lathe("gloss", o, [[0.17, 0.0], [0.17, 0.05], [0.15, 0.05]], Color(0.12, 0.12, 0.13), 20)
				f.lathe("paint", o * T(0, 0.02, 0), [[0.152, 0.0], [0.0, 0.002]], Color(0.95, 0.94, 0.90), 20)
				f.box("paint", t * T(0.025, 0.31, 0.03) * Transform3D(Basis(Vector3.BACK, 0.6), Vector3.ZERO), Vector3(0.014, 0.10, 0.004), DARK)
				f.box("paint", t * T(0.03, 0.40, 0.03) * Transform3D(Basis(Vector3.BACK, -0.6), Vector3.ZERO), Vector3(0.01, 0.13, 0.004), DARK)
			else: board(c.x, 1.55, c.y, yaw, 0.8, 0.6, 6)


func _stood(kind: String, c: Vector2, yaw: float) -> void:
	var u := rng.randf()
	var t := T(c.x, 0, c.y, yaw)
	match kind:
		"wc":
			_bin(c, Color(0.45, 0.47, 0.46))
		"kitchen", "clinic":
			if u < 0.4: shelf(c.x, c.y, yaw, 0.9, 1.7, 0.36, "food" if kind == "kitchen" else "box", 4)
			elif u < 0.6: _bin(c, Color(0.80, 0.80, 0.76))
			elif u < 0.85: cabinet(c.x, c.y, yaw, 0.85, 0.95, Color(0.84, 0.84, 0.80), 3)
			else: for i in 3: bucket(c.x + (i - 1) * 0.36 * cos(yaw), c.y - (i - 1) * 0.36 * sin(yaw))
		"work", "store":
			if u < 0.35: shelf(c.x, c.y, yaw, 0.95, 1.9, 0.42, ["box", "paint", "feed"][rng.randi() % 3], 4, false, Color(0.40, 0.42, 0.42))
			elif u < 0.5: drum(c.x, c.y, [Color(0.16, 0.30, 0.45), Color(0.45, 0.20, 0.14), Color(0.20, 0.32, 0.24)][rng.randi() % 3])
			elif u < 0.75: boxes(c.x, c.y, 2, 0.3, 3)
			elif u < 0.85:
				for i in 3: sack(c.x + 0.02 * i, c.y, yaw + 0.1 * i, [Color(0.80, 0.74, 0.58), Color(0.62, 0.66, 0.50)][i % 2], 0.18 * i)
			else: broom(c.x, c.y)
		"office", "bed", "public":
			if u < 0.3 and kind == "office": cabinet(c.x, c.y, yaw)
			elif u < 0.45: shelf(c.x, c.y, yaw, 0.9, 1.8, 0.32, "book", 5, false, OAK)
			elif u < 0.65: pot(c.x, 0.0, c.y, 0.2, Color(0.20, 0.44, 0.18))
			elif u < 0.8:
				chair(c.x, c.y, yaw, [Color(0.70, 0.35, 0.12), Color(0.25, 0.42, 0.50), Color(0.45, 0.48, 0.25)][rng.randi() % 3])
			elif u < 0.9: _bin(c, Color(0.35, 0.33, 0.30))
			else: _heater(t)
		"old":
			if u < 0.35: _heater(t)
			elif u < 0.6: _sheeted(c, yaw)
			elif u < 0.8: chair(c.x, c.y, yaw, Color(0.42, 0.28, 0.16))
			else: boxes(c.x, c.y, 2, 0.3, 2)


func _bin(c: Vector2, col: Color) -> void:
	f.lathe("paint", T(c.x, 0, c.y), [[0.17, 0.0], [0.22, 0.58], [0.23, 0.60], [0.20, 0.60], [0.17, 0.35], [0.0, 0.34]], col, 14)
	for i in 5: f.lathe("cloth", T(c.x + rng.randf_range(-0.1, 0.1), 0.40 + 0.03 * i, c.y + rng.randf_range(-0.1, 0.1)), [[0.0, 0.0], [0.05, 0.04], [0.0, 0.09]], Color(0.92, 0.91, 0.86), 5)


## An iron radiator, cold in July.
func _heater(t: Transform3D) -> void:
	for i in 9: f.box("gloss", t * T((i - 4) * 0.085, 0.40, -0.2), Vector3(0.06, 0.62, 0.15), Color(0.80, 0.79, 0.74))
	f.box("gloss", t * T(0, 0.14, -0.2), Vector3(0.78, 0.05, 0.08), Color(0.76, 0.75, 0.70))
	hard(t * Vector3(0, 0.4, -0.2), Vector3(0.8, 0.8, 0.2), t.basis.get_euler().y)


func _stairs_at(across: int, c: float, s: float, fl: int) -> bool:
	return id == "chase_mill" and across == 1 and c > 0.0 and s < 0.0


func _hang(d: Dictionary, across: int, c: float, s: float, y: float, ra: Dictionary, outer: bool) -> void:
	var yaw := PI / 2 if across == 0 else 0.0
	var rb: Array = p.rooms.filter(func(r): return r.id == d.b)
	var staff: bool = ra.staff or (rb.size() and rb[0].staff)
	var o := {"col": l.door if outer else Color(0.62, 0.60, 0.53), "y": y, "mat": "wood" if id.begins_with("chase") else "paint", "panels": id.begins_with("chase")}
	var inside_name: String = ra.name if outer or not (rb.size() and rb[0].staff) else rb[0].name
	if staff and not ra.id in NO_SIGN:
		o.sign = "STAFF\nONLY"
		o.name = "staff door"
	if "restroom" in id or ra.id in ["women", "men"]:
		var w: String = ra.id if ra.id in ["women", "men"] else (d.b if d.b in ["women", "men"] else "")
		if w != "":
			o.sign = w.to_upper()
			o.name = w + "'s room door"
			o.high = 0.07
	if d.locked:
		o.key = "aviary" if id.begins_with("av_") else ("mill" if id == "chase_mill" else ("shop" if id == "maintenance" else "parks"))
		o.shut = {"aviary": "Locked. The keepers must hang their keys somewhere.", "mill": "Locked. A tag on the knob says: KEY IS WITH THE BIRDS.", "shop": "Locked. The gardener at the greenhouse might have a key.", "parks": "Locked. The parks shop has a key for everything, people say."}[o.key]
	if d.a == "shop" and id == "av_ticket" and outer and d.at[0] < -4.0:
		o.key = "ticket"
		o.shut = "That door leads in to the birds. You need a ticket first. The window's right here."
	if outer: o.side = 1.0 if (d.n[0] > 0 if across == 0 else d.n[1] > 0) else -1.0
	else: o.both = true
	if outer and o.has("sign") == false and ra.name: pass
	if outer:
		# a step of concrete outside
		var n := Vector2(d.n[0], d.n[1])
		var q := Vector2(c, s) if across == 0 else Vector2(s, c)
		b.b("stone", Vector3(q.x + n.x * 0.55, -0.22, q.y + n.y * 0.55), Vector3(1.5 if n.x == 0 else 1.1, 0.40, 1.5 if n.y == 0 else 1.1), Color(0.62, 0.61, 0.57))
	door(c if across == 0 else s, s if across == 0 else c, yaw, 0.94, 2.06, o)
	if inside_name == "" : pass


func _roof() -> void:
	var hx := size.x * 0.5
	var hz := size.y * 0.5
	var t := H + 0.28 if H2 == 0.0 else H2 + H
	match l.roof:
		"flat":
			b.b("paint", Vector3(0, t + 0.08, 0), Vector3(size.x + 0.5, 0.16, size.y + 0.5), Color(0.42, 0.41, 0.39))
			for s in [-1.0, 1.0]:
				b.b("paint", Vector3(0, t + 0.12, s * (hz + 0.25)), Vector3(size.x + 0.6, 0.34, 0.1), Color(0.80, 0.78, 0.72))
				b.b("paint", Vector3(s * (hx + 0.25), t + 0.12, 0), Vector3(0.1, 0.34, size.y + 0.6), Color(0.80, 0.78, 0.72))
			hard(Vector3(0, t + 0.08, 0), Vector3(size.x, 0.16, size.y))
		"gable": gable(hx, hz, t, minf(minf(hx, hz) * 0.55, 2.8), ROOF, l.wall)


## Two slopes along the longer side, seen from above and from under the eaves.
func gable(hx: float, hz: float, t: float, rise: float, col: Color, wall_col: Color, over := 0.5) -> void:
	var turn := hz > hx
	var xf := Transform3D(Basis(Vector3.UP, PI / 2 if turn else 0.0), Vector3.ZERO)
	var a := hz if turn else hx
	var w := hx if turn else hz
	var drop := over * rise / w
	for s in [-1.0, 1.0]:
		var r0 := xf * Vector3(-a - over, t + rise + 0.06, 0)
		var r1 := xf * Vector3(a + over, t + rise + 0.06, 0)
		var e0 := xf * Vector3(-a - over, t - drop + 0.06, s * (w + over))
		var e1 := xf * Vector3(a + over, t - drop + 0.06, s * (w + over))
		if s > 0:
			b.quad("wood", r0, r1, e1, e0, col)
			b.quad("wood", r1, r0, e0, e1, col * 1.4)
		else:
			b.quad("wood", r1, r0, e0, e1, col)
			b.quad("wood", r0, r1, e1, e0, col * 1.4)
		b.tube("paint", e0, e1, 0.05, 0.05, Color(0.82, 0.80, 0.74), 6)
		var x: float = s * (a + 0.13)
		var g0 := xf * Vector3(x, t, -w - 0.13)
		var g1 := xf * Vector3(x, t, w + 0.13)
		var g2 := xf * Vector3(x, t + rise, 0)
		if s > 0: b.tri("stone", g0, g2, g1, wall_col)
		else: b.tri("stone", g1, g2, g0, wall_col)
		hard((r0 + r1 + e0 + e1) * 0.25, (xf.basis * Vector3(a * 2, 0.3, 0)).abs() + (xf.basis * Vector3(0, 0, w * 0.5)).abs())


## Steps you can walk up, from (x0, z0) at the bottom to (x1, z1) at the top.
func stairs(q0: Vector2, q1: Vector2, w: float, up: float, col: Color) -> void:
	var d := (q1 - q0).normalized()
	var L := q0.distance_to(q1)
	var yaw := atan2(-d.y, d.x)
	var n := int(ceil(up / 0.19))
	for i in n:
		var m := q0 + d * L * (i + 0.5) / n
		var y := up * (i + 1) / n
		b.box("wood", T(m.x, y - 0.02, m.y, yaw), Vector3(L / n + 0.03, 0.04, w), col)
		b.box("wood", T(m.x - d.x * L / n * 0.5, y - up / n * 0.5, m.y - d.y * L / n * 0.5, yaw), Vector3(0.02, up / n, w), col * 0.8)
	for s in [-1.0, 1.0]:
		var o: Vector2 = Vector2(-d.y, d.x) * s * w * 0.5
		b.tube("wood", Vector3(q0.x + o.x, 0.0, q0.y + o.y), Vector3(q1.x + o.x, up - 0.1, q1.y + o.y), 0.09, 0.09, col * 0.7, 4)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	var a := atan2(up, L)
	bs.size = Vector3(Vector2(L, up).length() + 0.25, 0.1, w)
	cs.shape = bs
	sb.add_child(cs)
	sb.transform = T((q0.x + q1.x) * 0.5, up * 0.5 - 0.03, (q0.y + q1.y) * 0.5, yaw) * Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO)
	add_child(sb)


## The upper floor of one room with a hole for the stairs, and a rail round the hole.
func upper(r: Rect2, hole: Rect2, col: Color, open_side: int) -> void:
	var y := H2
	for q: Rect2 in [Rect2(r.position, Vector2(r.size.x, hole.position.y - r.position.y)), Rect2(r.position.x, hole.end.y, r.size.x, r.end.y - hole.end.y), Rect2(r.position.x, hole.position.y, hole.position.x - r.position.x, hole.size.y), Rect2(hole.end.x, hole.position.y, r.end.x - hole.end.x, hole.size.y)] if hole.has_area() else [r]:
		if q.size.x < 0.02 or q.size.y < 0.02: continue
		b.b("wood", Vector3(q.get_center().x, y - 0.03, q.get_center().y), Vector3(q.size.x, 0.06, q.size.y), col)
		b.b("paint", Vector3(q.get_center().x, y - 0.13, q.get_center().y), Vector3(q.size.x, 0.14, q.size.y), Color(0.80, 0.76, 0.68))
		hard(Vector3(q.get_center().x, y - 0.1, q.get_center().y), Vector3(q.size.x, 0.2, q.size.y))
	if not hole.has_area(): return
	_well = hole.grow(0.5)
	var c := [hole.position, Vector2(hole.end.x, hole.position.y), hole.end, Vector2(hole.position.x, hole.end.y)]
	for i in 4:
		var a: Vector2 = c[i]
		var e: Vector2 = c[(i + 1) % 4]
		var m := (a + e) * 0.5
		if i == open_side or m.x > r.end.x - 0.2 or m.x < r.position.x + 0.2 or m.y > r.end.y - 0.2 or m.y < r.position.y + 0.2: continue
		b.tube("wood", Vector3(a.x, y + 0.95, a.y), Vector3(e.x, y + 0.95, e.y), 0.04, 0.04, OAK, 8)
		var n := int(a.distance_to(e) / 0.16)
		for k in n + 1:
			var q := a.lerp(e, float(k) / n)
			b.tube("wood", Vector3(q.x, y, q.y), Vector3(q.x, y + 0.95, q.y), 0.014, 0.014, OAK, 5, false)
		hard(Vector3(m.x, y + 0.5, m.y), Vector3(absf(e.x - a.x) + 0.05, 1.0, absf(e.y - a.y) + 0.05))


# ---------------------------------------------------------------- odds and ends

func rod(a: Vector3, c: Vector3, r: float, col: Color, key := "metal") -> void:
	f.tube(key, a, c, r, r, col, 7)


## A line of hooks with things hanging on them.
func hooks(x: float, y: float, z: float, yaw: float, w: float, n: int, cols: Array, long := 0.35) -> void:
	var t := T(x, y, z, yaw)
	f.box("wood", t, Vector3(w, 0.09, 0.03), OAK)
	for i in n:
		var u := -w * 0.5 + w * (i + 0.5) / n
		f.box("cloth", t * T(u, -long * 0.5 - 0.04, 0.05), Vector3(w / n * 0.62, long, 0.05), cols[i % cols.size()])


func broom(x: float, z: float, col := Color(0.80, 0.66, 0.30)) -> void:
	rod(Vector3(x, 0.25, z), Vector3(x, 1.5, z - 0.12), 0.013, OAK, "wood")
	f.b("cloth", Vector3(x, 0.14, z), Vector3(0.28, 0.26, 0.06), col)


func drum(x: float, z: float, col: Color, h := 0.9, r := 0.29) -> void:
	f.lathe("paint", T(x, 0, z), [[r, 0.0], [r, h * 0.33], [r + 0.012, h * 0.35], [r, h * 0.37], [r, h * 0.66], [r + 0.012, h * 0.68], [r, h * 0.7], [r, h], [0.0, h]], col, 16)
	hard(Vector3(x, h * 0.5, z), Vector3(r * 1.8, h, r * 1.8))


func sack(x: float, z: float, yaw: float, col: Color, y := 0.0) -> void:
	f.box("cloth", T(x, y + 0.09, z, yaw), Vector3(0.72, 0.18, 0.42), col)
	f.box("cloth", T(x, y + 0.095, z, yaw), Vector3(0.52, 0.21, 0.32), col * 1.05)


func pot(x: float, y: float, z: float, r := 0.11, leaf := Color(0.22, 0.42, 0.16), bloom := Color(0, 0, 0, 0)) -> void:
	f.lathe("cloth", T(x, y, z), [[r * 0.72, 0.0], [r, r * 1.5], [r * 1.1, r * 1.5], [r * 1.1, r * 1.8], [r * 0.9, r * 1.75], [0.0, r * 1.7]], Color(0.68, 0.36, 0.22), 9)
	if leaf.a > 0.0: f.lathe("cloth", T(x, y + r * 1.6, z, rng.randf() * 3.0), [[r * 0.6, 0.0], [r * 1.5, r * 1.1], [r * 1.1, r * 2.2], [0.0, r * 2.7]], leaf * rng.randf_range(0.8, 1.2), 6)
	if bloom.a > 0.0:
		for i in 5: f.lathe("cloth", T(x + rng.randf_range(-r, r) * 1.1, y + r * rng.randf_range(3.2, 4.1), z + rng.randf_range(-r, r) * 1.1), [[0.0, 0.0], [r * 0.42, r * 0.2], [0.0, r * 0.3]], bloom, 6)


func couch(x: float, z: float, yaw: float, col: Color) -> void:
	var t := T(x, 0, z, yaw)
	f.box("cloth", t * T(0, 0.25, 0), Vector3(1.9, 0.36, 0.85), col)
	f.box("cloth", t * T(0, 0.62, -0.34), Vector3(1.9, 0.55, 0.22), col * 1.1)
	for s in [-1.0, 1.0]: f.box("cloth", t * T(s * 0.9, 0.42, 0), Vector3(0.2, 0.5, 0.85), col * 0.9)
	hard(t * Vector3(0, 0.3, 0), Vector3(1.9, 0.6, 0.85), yaw)


func radio(x: float, y: float, z: float, yaw: float) -> void:
	var t := T(x, y + 0.11, z, yaw)
	f.box("gloss", t, Vector3(0.42, 0.22, 0.13), Color(0.12, 0.12, 0.13))
	for s in [-1.0, 1.0]: f.lathe("metal", t * T(s * 0.13, 0, 0.066) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[0.075, 0.0], [0.07, 0.012], [0.0, 0.004]], Color(0.35, 0.36, 0.37), 14)
	rod(t * Vector3(0.18, 0.1, -0.05), t * Vector3(0.36, 0.5, -0.05), 0.004, STEEL)


func washroom(r: Rect2, men: bool, door_x: float) -> void:
	# stalls at the far end, sinks near the door
	var n := maxi(1, int((r.size.x - 0.3) / 1.0)) if r.size.x < r.size.y else 2
	n = mini(n, 3)
	stalls(r.get_center().x, r.position.y + 0.85, 0, n)
	var side := r.end.x - 0.30 if door_x < r.get_center().x else r.position.x + 0.30
	var yaw := -PI / 2 if door_x < r.get_center().x else PI / 2
	for i in 2 if r.size.y > 5.5 else 1: sink(side, r.end.y - 0.9 - i * 0.85, yaw, 0.55, true)
	if men: urinal(side + (0.18 if yaw < 0 else -0.18), r.end.y - (2.6 if r.size.y > 5.5 else 1.9), yaw)
	f.box("metal", T(r.get_center().x, 1.25, r.end.y - 0.22, PI), Vector3(0.28, 0.24, 0.16), Color(0.85, 0.86, 0.86))


# ---------------------------------------------------------------- restrooms, five of them

const WALL_WORDS := [
	["Someone has written I WAS HERE. Someone else has written SO WAS I. It goes on like that all the way to the door.", "In very small letters, near the floor: the drums sound better from in here."],
	["FOR A GOOD TIME GO OUTSIDE.", "Somebody has corrected the spelling of every single thing on this wall, in green ink. You feel safer."],
	["CLASS OF 2000 RULES. Under it, in the same hand: what do we rule", "A drawing of a duck. It's a really good duck. People have left it alone."],
	["Be excellent. Then, in another pen: at what", "Somebody has kept a tally of rainy Sundays. Four, this year."],
	["PLEASE DO NOT FEED THE HAND DRYER. The sign is official. You have questions.", "A phone number and the words I MISS MY COAT."],
]
static var _wc_n := 0


func _wc() -> void:
	var w := room("women")
	var q := room("men")
	washroom(w, false, w.position.x)
	washroom(q, true, q.end.x)
	look(q.get_center().x, 1.4, q.position.y + 1.9, "Read the wall", WALL_WORDS[_wc_n % 5], 1.5)
	look(w.get_center().x, 1.4, w.position.y + 1.9, "Read the wall", WALL_WORDS[(_wc_n + 2) % 5], 1.5)
	_wc_n += 1
	for s in [-1.0, 1.0]:
		Game.add_interact(self, basis * Vector3(s * (size.x * 0.25), 1.2, size.y * 0.5 - 0.5), 1.2, "Use the hand dryer", func():
			Game.play_at("motor", global_position, -4, 1.6, 12)
			Game.say(["Your hands are now warm and wet.", "It stops. You wave at it. It thinks it over. It starts again.", "You give up and use your shorts, like everybody else in history."].pick_random(), "", 4.0))
	# the narrow space between the two sides, where the pipes are
	var c := room("chase")
	for i in 4:
		var x := c.position.x + 0.18 + 0.12 * (i % 2)
		rod(Vector3(x, 0.4 + i * 0.35, c.position.y + 0.2), Vector3(x, 0.4 + i * 0.35, c.end.y - 1.2), 0.03 + 0.01 * (i % 2), [Color(0.72, 0.42, 0.24), Color(0.55, 0.56, 0.55)][i % 2])
	for i in 3: f.lathe("metal", T(c.position.x + 0.34, 0.75 + i * 0.35, c.get_center().y - 0.8 + i * 0.5) * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3.ZERO), [[0.07, 0.0], [0.07, 0.02], [0.0, 0.03]], Color(0.75, 0.12, 0.10), 10)
	for i in 6: f.tube("cloth", Vector3(c.end.x - 0.2, 0.08 + 0.12 * (i / 2), c.end.y - 1.7 + 0.15 * (i % 2)), Vector3(c.end.x - 0.2, 0.19 + 0.12 * (i / 2), c.end.y - 1.7 + 0.15 * (i % 2)), 0.06, 0.06, Color(0.95, 0.95, 0.92), 9)
	look(c.get_center().x, 1.2, c.get_center().y, "Look around", ["So this is what's behind the wall: pipes, forty rolls of paper, and a folding chair somebody clearly loves.", "You can hear both sides at once. Everybody hums the same song in here and nobody knows it."], 1.6)


# ---------------------------------------------------------------- the Chase house, a building site this summer

func _chase_house() -> void:
	var wood := Color(0.52, 0.38, 0.24)
	stairs(Vector2(0.92, 3.7), Vector2(0.92, -0.45), 0.86, H2, wood)
	upper(room("up_hall"), Rect2(0.46, -0.4, 0.94, 3.5), wood, 0)
	upper(room("up_w"), Rect2(), wood, 0)
	upper(room("up_e"), Rect2(), wood, 0)
	var hx := size.x * 0.5
	var hz := size.y * 0.5
	var top := H2 + H
	gable(hx, hz, top, 2.7, Color(0.38, 0.32, 0.27), l.wall, 0.55)
	for x in [-1.0, 1.0]: b.b("stone", Vector3(x * (hx - 0.6), top + 2.2, 0), Vector3(0.8, 2.0, 0.8), Color(0.55, 0.27, 0.20))
	# porch across the front
	b.b("wood", Vector3(0, -0.08, hz + 1.25), Vector3(10.6, 0.16, 2.3), Color(0.55, 0.52, 0.47))
	hard(Vector3(0, -0.08, hz + 1.25), Vector3(10.6, 0.16, 2.3))
	b.box("wood", Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 3.0, hz + 1.3)), Vector3(11.2, 0.14, 2.7), ROOF)
	for i in 5: b.tube("paint", Vector3((i - 2) * 2.52, 0, hz + 2.2), Vector3((i - 2) * 2.52, 2.85, hz + 2.2), 0.09, 0.08, Color(0.93, 0.92, 0.88))
	# scaffold
	var sc := Color(0.75, 0.55, 0.15)
	for x in [hx + 0.5, hx + 1.7]:
		for i in 4: b.tube("metal", Vector3(x, 0, -hz + i * hz * 2 / 3.0), Vector3(x, 7.0, -hz + i * hz * 2 / 3.0), 0.03, 0.03, sc, 6)
		for y in [1.0, 2.2, 4.2, 5.4, 6.4]: b.tube("metal", Vector3(x, y, -hz), Vector3(x, y, hz), 0.025, 0.025, sc, 6)
	for y in [2.2, 4.4]: b.b("wood", Vector3(hx + 1.1, y, 0), Vector3(1.1, 0.06, hz * 2), Color(0.62, 0.50, 0.34))
	hard(Vector3(hx + 1.1, 1.5, 0), Vector3(1.3, 3, hz * 2))
	sign_("CLOSED FOR RESTORATION\nPlease do not climb the history.", -2.6, 1.55, hz + 0.16, 0, 0.09, Color(0.45, 0.08, 0.06), Color(0.95, 0.94, 0.88), 1.9, 40)
	# west front room: walls opened up, cases pushed aside
	for i in 3:
		f.b("cloth", Vector3(-8.32, 1.1 + 0.3 * i, 1.2 + i * 0.7), Vector3(0.03, 0.9 - i * 0.2, 0.8), Color(0.60, 0.44, 0.30))
		for k in 5: f.b("cloth", Vector3(-8.30, 0.85 + 0.3 * i + k * 0.11, 1.2 + i * 0.7), Vector3(0.015, 0.012, 0.8), Color(0.42, 0.30, 0.20))
	for i in 2:
		f.b("wood", Vector3(-3.2 - i * 2.0, 0.45, 4.7), Vector3(1.5, 0.9, 0.6), OAK)
		g.b("glass", Vector3(-3.2 - i * 2.0, 1.05, 4.7), Vector3(1.45, 0.3, 0.55), Color.WHITE)
		hard(Vector3(-3.2 - i * 2.0, 0.6, 4.7), Vector3(1.5, 1.2, 0.6))
	for z in [1.5, 3.0]:
		for s in [-1.0, 1.0]:
			rod(Vector3(-5.4 + s * 0.25, 0, z), Vector3(-5.4, 0.8, z), 0.025, OAK, "wood")
	f.b("wood", Vector3(-5.4, 0.83, 2.25), Vector3(0.3, 0.04, 2.6), Color(0.72, 0.58, 0.38))
	f.b("cloth", Vector3(-5.6, 0.006, 2.4), Vector3(3.6, 0.008, 3.2), Color(0.85, 0.83, 0.76), 0.1)
	look(-8.0, 1.3, 2.0, "Look into the wall", ["Under the plaster: mud bricks, straw and all, laid by hand in the 1850s. One has a thumbprint. You put your thumb in it. It fits, more or less.", "Somebody has written on the bare wall in carpenter's pencil: NOT LOAD BEARING. And below: SAYS WHO."])
	look(-4.2, 1.1, 4.4, "Look in the empty cases", ["Empty glass, and a card that says PLEASE DO NOT TOUCH THE QUILT. There's no quilt. You don't touch it."])
	# hall
	f.lathe("gloss", T(-1.15, 0, 4.7), [[0.09, 0.0], [0.09, 0.45], [0.04, 0.52], [0.0, 0.55]], Color(0.78, 0.10, 0.08), 14)
	look(-0.9, 1.4, 4.9, "Read the permit", ["A building permit, taped to the glass. In the box marked USE: museum. In the box marked ALSO: dance floor? Somebody has circled the question mark."])
	# east front room: plaster and window frames
	f.b("stone", Vector3(8.2, 0.6, 2.6), Vector3(0.35, 1.2, 1.7), Color(0.50, 0.26, 0.19))
	f.b("paint", Vector3(8.0, 0.45, 2.6), Vector3(0.1, 0.75, 0.95), DARK)
	f.b("wood", Vector3(8.05, 1.28, 2.6), Vector3(0.6, 0.08, 2.1), Color(0.86, 0.83, 0.76))
	for i in 4: bucket(3.4 + i * 0.45, 4.6 - 0.1 * (i % 2), Color(0.92, 0.92, 0.90), 0.0, Color(0.88, 0.86, 0.80))
	for i in 5: f.box("paint", T(6.6 + i * 0.07, 0.75, 4.9) * Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3.ZERO), Vector3(1.0, 1.4, 0.04), Color(0.88, 0.86, 0.79))
	rod(Vector3(4.6, 0, 1.2), Vector3(4.6, 1.9, 1.2), 0.025, Color(0.85, 0.65, 0.10))
	f.b("bulb", Vector3(4.6, 1.95, 1.2), Vector3(0.3, 0.2, 0.08), Color(1, 0.95, 0.8))
	look(7.7, 0.9, 2.6, "Look up the chimney", ["A square of blue the size of a stamp, and a bird that didn't expect you.", "Soot, and a very old marble on the ledge. You leave it. It's been winning for a hundred years."])
	# kitchen, office, back
	f.b("stone", Vector3(-8.1, 0.9, -2.7), Vector3(0.6, 1.8, 2.2), Color(0.55, 0.28, 0.20))
	f.b("paint", Vector3(-7.8, 0.55, -2.7), Vector3(0.12, 0.95, 1.4), DARK)
	table(-4.6, -3.0, 0.0, 1.8, 0.75, 0.74, Color(0.85, 0.83, 0.76))
	radio(-5.1, 0.76, -3.0, 0.2)
	for i in 3: f.lathe("glass", T(-4.4 + i * 0.3, 0.76, -3.1), [[0.09, 0.0], [0.09, 0.22], [0.04, 0.3]], Color.WHITE, 10)
	chair(-4.6, -3.9, 0.1); chair(-3.9, -2.1, 2.9)
	look(-5.1, 1.0, -2.7, "Turn on the radio", ["Static, then a ball game, then somebody selling mattresses with real pain in his voice.", "The crew's station is set with a strip of tape that says DO NOT."])
	desk(3.2, -4.7, 0.0); desk(5.8, -4.7, 0.0)
	f.b("cloth", Vector3(4.5, 1.02, -4.6), Vector3(4.6, 0.02, 0.95), Color(0.80, 0.84, 0.86, 1.0))
	cabinet(8.1, -4.6, -PI / 2); cabinet(8.1, -4.05, -PI / 2)
	shelf(8.2, -2.0, -PI / 2, 2.4, 2.1, 0.4, "book", 5)
	look(7.8, 1.3, -2.0, "Look at the shelf", ["Boxes of tape, every one labeled by hand: fiddle tunes, a rug maker's kitchen, a man from Tooele whistling for eleven minutes.", "A slide sheet, held up to the light: twenty tiny people all dancing at the same festival, right outside."])
	# somebody has left the tape machine out, with a reel on it
	table(4.7, -0.55, PI, 1.1, 0.6)
	f.b("paint", Vector3(4.7, 0.86, -0.55), Vector3(0.52, 0.20, 0.42), Color(0.30, 0.31, 0.33))
	f.b("metal", Vector3(4.7, 0.965, -0.55), Vector3(0.50, 0.012, 0.40), STEEL)
	for s in [-0.12, 0.12]: f.lathe("gloss", T(4.7 + s, 0.975, -0.50), [[0.105, 0.0], [0.105, 0.012], [0.045, 0.013], [0.04, 0.02], [0.0, 0.02]], Color(0.28, 0.16, 0.10), 18)
	Game.add_interact(self, basis * Vector3(4.7, 1.0, -0.8), 1.7, func() -> String: return LongSunday.me.tape_label(), func(): LongSunday.me.play_tape())
	toilet(-0.9, -4.7, 0.0); sink(0.95, -4.6, -PI / 2, 0.45)
	f.b("metal", Vector3(-1.28, 1.5, -2.2), Vector3(0.1, 0.6, 0.4), Color(0.45, 0.47, 0.46))
	# upstairs: the collection, packed away. Built as if on the ground, then lifted.
	_upstairs(func():
		boxes(-6.2, -3.6, 5, 1.3, 2)
		for i in 3:
			f.b("wood", Vector3(-7.2 + i * 1.5, 0.45, 3.8), Vector3(1.1, 0.9, 0.9), Color(0.68, 0.54, 0.36))
			hard(Vector3(-7.2 + i * 1.5, 0.45, 3.8), Vector3(1.1, 0.9, 0.9))
			f.lathe("cloth", T(-7.2 + i * 1.5, 0.9, 3.8), [[0.2, 0.0], [0.34, 0.18], [0.30, 0.34], [0.12, 0.42]], [Color(0.45, 0.26, 0.14), Color(0.70, 0.42, 0.26), Color(0.30, 0.18, 0.10)][i], 12)
		table(-3.0, -3.6, PI / 2, 1.8, 0.8)
		for i in 5: f.lathe("cloth", T(-3.0 + 0.1 * (i % 2), 0.76, -4.3 + i * 0.35), [[0.07, 0.0], [0.13, 0.10], [0.10, 0.20], [0.05, 0.24], [0.06, 0.27]], Color(0.70, 0.40, 0.26) * (0.8 + 0.1 * i), 12)
		for i in 4: shelf(8.15, -4.2 + i * 2.6, -PI / 2, 2.2, 2.0, 0.5, "box", 4)
		for i in 7: f.tube("cloth", Vector3(2.0 + i * 0.02, 0.12 + 0.22 * (i / 3), -4.6 + 0.3 * (i % 3)), Vector3(4.2, 0.12 + 0.22 * (i / 3), -4.6 + 0.3 * (i % 3)), 0.11, 0.11, [Color(0.80, 0.30, 0.25), Color(0.30, 0.42, 0.62), Color(0.88, 0.80, 0.60), Color(0.35, 0.50, 0.34)][i % 4], 10)
		for i in 6: f.lathe("cloth", T(3.0 + (i % 3) * 0.6, 0.0, 3.6 + (i / 3) * 0.7), [[0.18, 0.0], [0.24, 0.22], [0.20, 0.24], [0.17, 0.06]], Color(0.72, 0.55, 0.32) * rng.randf_range(0.8, 1.1), 14))
	look(-5.7, H2 + 1.0, 3.6, "Lift the blanket", ["A saddle with flowers cut into the leather so deep they have shadows. It smells like a barn and a Sunday.", "Spurs, wrapped in newspaper from 1987. The horoscope says: a visitor. You wrap them up again."])
	look(-3.0, H2 + 1.0, -3.6, "Look at the pots", ["Pots made by people who live a few miles from here and learned it a few thousand miles away.", "The smallest one has a face. It has seen movers before."])
	look(3.2, H2 + 0.6, -4.0, "Read the tag on a quilt", ["DOUBLE WEDDING RING, 1931. Made by three sisters who were not speaking. You can see where the stitches change hands.", "There's a tiny mistake in one corner. The card says: On purpose. Only one of us is perfect and it isn't us."])


## Builds with the same furniture tools, one floor up.
func _upstairs(put: Callable) -> void:
	var was := f
	var kids := get_child_count()
	f = MB.new()
	put.call()
	if f.st.size(): f.node(self, Vector3(0, H2, 0), false, 42.0)
	f = was
	for i in range(kids, get_child_count()):
		var n := get_child(i)
		if n is StaticBody3D: n.position.y += H2


# ---------------------------------------------------------------- the mill

func _chase_mill() -> void:
	var pine := Color(0.60, 0.44, 0.26)
	var hx := size.x * 0.5
	var hz := size.y * 0.5
	gable(hx, hz, H2 + H, 3.0, Color(0.36, 0.29, 0.22), l.wall)
	stairs(Vector2(-1.4, 5.35), Vector2(-5.9, 5.35), 1.05, H2, pine)
	upper(room("upper"), Rect2(-5.85, 4.8, 3.9, 1.3), pine, 3)
	# two rows of thick tapered posts on both floors
	for x in [-5.0, -1.7, 1.7, 5.0]:
		for z in [-2.0, 2.0]:
			b.lathe("wood", T(x, 0, z, PI / 4), [[0.26, 0.0], [0.20, H]], Color(0.42, 0.29, 0.18), 4)
			b.lathe("wood", T(x, H2, z, PI / 4), [[0.24, 0.0], [0.18, H - 0.1]], Color(0.44, 0.31, 0.20), 4)
			hard(Vector3(x, 3.0, z), Vector3(0.36, 6.0, 0.36))
			b.b("wood", Vector3(x, H - 0.1, z), Vector3(0.9, 0.2, 0.3), Color(0.42, 0.29, 0.18))
	for z in [-2.0, 2.0]: b.b("wood", Vector3(0, H - 0.02, z), Vector3(size.x - 0.3, 0.24, 0.26), Color(0.40, 0.27, 0.17))
	# knotty pine up to the elbow, from the 1959 dances
	for s in [-1.0, 1.0]:
		b.b("wood", Vector3(0, 0.55, s * (hz - 0.15)), Vector3(size.x - 0.3, 1.1, 0.03), Color(0.74, 0.52, 0.30))
		b.b("wood", Vector3(-hx + 0.15, 0.55, 0), Vector3(0.03, 1.1, size.y - 0.3), Color(0.74, 0.52, 0.30))
		for i in 26: f.b("paint", Vector3(-hx + 0.4 + i * 0.57, 0.55, s * (hz - 0.17)), Vector3(0.012, 1.1, 0.012), Color(0.45, 0.30, 0.16))
	# lamps like old lanterns
	for x in [-3.3, 0.0, 3.3]:
		rod(Vector3(x, H - 0.5, 0), Vector3(x, H, 0), 0.008, DARK)
		f.lathe("bulb", T(x, H - 0.85, 0), [[0.05, 0.0], [0.10, 0.10], [0.07, 0.24]], Color(1.0, 0.82, 0.45), 10)
		f.lathe("metal", T(x, H - 0.6, 0), [[0.13, 0.0], [0.03, 0.12]], DARK, 10)
	# machinery and forty years of aviary leftovers
	f.lathe("stone", T(-5.6, 0.35, -4.4) , [[0.7, 0.0], [0.7, 0.28], [0.1, 0.30], [0.0, 0.25]], Color(0.66, 0.62, 0.55), 22)
	f.b("wood", Vector3(-5.6, 0.18, -4.4), Vector3(1.6, 0.34, 1.6), Color(0.35, 0.25, 0.17))
	hard(Vector3(-5.6, 0.35, -4.4), Vector3(1.6, 0.7, 1.6))
	for i in 10: f.box("wood", T(-2.9, 0.9, -4.9) * Transform3D(Basis(Vector3.BACK, TAU * i / 10), Vector3.ZERO) * T(0.42, 0, 0), Vector3(0.8, 0.09, 0.25), Color(0.40, 0.29, 0.19))
	for i in 7: chair(5.6, -4.9 + 0.12 * i, 0.0, Color(0.55, 0.20, 0.16))
	boxes(3.0, -4.8, 4, 0.9, 3)
	f.box("paint", T(0.4, 0.8, 4.5) * Transform3D(Basis(Vector3.RIGHT, -0.2), Vector3.ZERO), Vector3(1.8, 1.4, 0.04), Color(0.18, 0.34, 0.26))
	Town.letters(self, "SEE THE\nSEALS →", Vector3(0.4, 0.85, 4.48), PI, 0.2, Color(0.95, 0.90, 0.72), 14, "shrikhand-400")
	# a parade owl on a frame
	f.lathe("cloth", T(4.8, 0.3, 4.2), [[0.5, 0.0], [0.75, 0.5], [0.62, 1.1], [0.66, 1.5], [0.35, 1.85], [0.0, 1.9]], Color(0.55, 0.40, 0.24), 16)
	for s in [-1.0, 1.0]: f.lathe("gloss", T(4.8 + s * 0.24, 1.75, 3.6) * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3.ZERO), [[0.19, 0.0], [0.17, 0.04], [0.08, 0.05, Color(0.05, 0.05, 0.05)], [0.0, 0.05]], Color(0.95, 0.80, 0.20), 16)
	hard(Vector3(4.8, 1.0, 4.2), Vector3(1.3, 2.0, 1.3))
	look(-5.6, 0.8, -3.6, "Touch the millstone", ["Cold, even in July. Every loaf of bread in this valley started right here, for a while.", "The grooves still have flour in them. You don't taste it. You do. It tastes like a basement."], 2.0)
	look(0.4, 1.0, 4.0, "Look at the old sign", ["SEE THE SEALS. There haven't been seals here since before you were born. The arrow points at a wall.", "Behind it there's another one: MONKEYS. And behind that: EXIT, which feels personal."])
	look(4.8, 1.2, 3.3, "Look the owl in the eye", ["A parade owl, chicken wire and cloth. It rode down State Street once, waving. The wing still waves if you pull the string.", "You pull the string. (creak) It waves. You wave back. Nobody has to know."], 2.0)
	_upstairs(func():
		for i in 3:
			f.b("wood", Vector3(-1.5 + i * 2.4, 0.45, -4.6), Vector3(1.8, 0.9, 0.7), OAK)
			g.b("glass", Vector3(-1.5 + i * 2.4, H2 + 1.05, -4.6), Vector3(1.75, 0.3, 0.65), Color.WHITE)
			hard(Vector3(-1.5 + i * 2.4, 0.6, -4.6), Vector3(1.8, 1.2, 0.7))
		for i in 14: f.b("cloth", Vector3(rng.randf_range(-6, 6), 0.006, rng.randf_range(-4, 4)), Vector3(0.03, 0.004, 0.16), Color(0.75, 0.76, 0.78), rng.randf() * TAU))
	# five flour barrels in a row, one of which isn't
	for i in 5:
		var o := T(-3.4 + i * 1.7, H2, 0.1)
		f.lathe("wood", o, [[0.36, 0.0], [0.46, 0.28], [0.49, 0.50], [0.46, 0.72], [0.38, 1.0], [0.34, 1.0], [0.0, 0.98]], Color(0.52, 0.37, 0.22) * (0.9 + 0.05 * i), 16)
		for y in [0.16, 0.36, 0.66, 0.86]: f.lathe("metal", o * T(0, y, 0), [[0.465 - absf(y - 0.5) * 0.09, 0.0], [0.47 - absf(y - 0.5) * 0.09, 0.05]], Color(0.32, 0.30, 0.28), 16)
		hard(o * Vector3(0, 0.5, 0), Vector3(0.85, 1.0, 0.85))
		Game.add_interact(self, basis * Vector3(-3.4 + i * 1.7, H2 + 1.0, 0.1), 1.35, func() -> String: return LongSunday.me.barrel_label(i), func(): LongSunday.me.knock(i, transform * Vector3(-3.4 + i * 1.7, H2 + 1.0, 0.1)))
	look(1.0, H2 + 1.1, -4.0, "Look in the old cases", ["Left over from when this was a museum of the pioneers. One case still has its label: BUTTON, FOUND. No button. Lost again.", "A dead moth has been pinned by accident, very neatly, by a closing lid. It's the best thing here."], 2.2)
	look(6.8, H2 + 1.3, 0.0, "Look out the little window", ["From up here you can see the whole aviary, and hear the drums, and see that nobody anywhere is looking up.", "A pigeon lands on the sill, looks at you, and reports you to another pigeon."])


# ---------------------------------------------------------------- the city greenhouse

func _greenhouse() -> void:
	var white := Color(0.93, 0.93, 0.90)
	# glass vaults over the three growing rooms
	for r in [room("house1"), room("house2"), room("old")]:
		var along: float = r.size.x
		var n := 8
		var pts := []
		for i in n + 1:
			var a := PI * i / n
			pts.append(Vector3(r.get_center().x, H + sin(a) * 2.4, r.get_center().y - cos(a) * r.size.y * 0.5))
		var hx := Vector3(along * 0.5, 0, 0)
		for i in n: g.quad("glass", pts[i] - hx, pts[i] + hx, pts[i + 1] + hx, pts[i + 1] - hx, Color.WHITE)
		var ribs := int(along / 2.0)
		for k in ribs + 1: b.path("paint", pts.map(func(q): return q + Vector3(-along * 0.5 + along * k / ribs, 0, 0)), 0.035, white, 4)
	for r in [room("head"), room("boiler")]: b.b("paint", Vector3(r.get_center().x, H + 0.2, r.get_center().y), Vector3(r.size.x + 0.4, 0.2, r.size.y + 0.4), Color(0.45, 0.44, 0.41))
	var bloom := [Color(0.85, 0.20, 0.45), Color(0.95, 0.60, 0.10), Color(0.80, 0.12, 0.12), Color(0.60, 0.25, 0.65), Color(0.95, 0.90, 0.85)]
	var r1 := room("house1")
	for row in 4:
		var z: float = r1.position.y + 2.4 + row * 4.3
		f.b("wood", Vector3(6.0, 0.78, z), Vector3(15.5, 0.06, 1.7), Color(0.55, 0.50, 0.42))
		for i in 8:
			for s in [-0.7, 0.7]: f.b("wood", Vector3(-1.4 + i * 2.1, 0.38, z + s), Vector3(0.08, 0.76, 0.08), Color(0.50, 0.45, 0.38))
		hard(Vector3(6.0, 0.4, z), Vector3(15.5, 0.8, 1.7))
		for i in 30:
			for k in 3: pot(-1.5 + i * 0.515, 0.81, z - 0.55 + k * 0.55, 0.075, Color(0.24, 0.45, 0.17), bloom[(row * 2 + i / 10) % 5])
	var r2 := room("house2")
	for i in 14:
		var q := Vector2(r2.position.x + 1.2 + (i % 7) * 2.6, r2.position.y + 2.2 + (i / 7) * 8.0 + rng.randf_range(-0.6, 0.6))
		if absf(q.x - 6.0) < 1.3 or (absf(q.x - 2.0) < 1.2 and i >= 7): continue
		pot(q.x, 0, q.y, 0.28, Color(0, 0, 0, 0))
		for k in 9:
			var a := TAU * k / 9.0 + i
			var e := Vector3(q.x + cos(a) * 1.1, 1.9 + 0.5 * sin(k * 2.0), q.y + sin(a) * 1.1)
			f.path("cloth", [Vector3(q.x, 0.5, q.y), Vector3(q.x + cos(a) * 0.4, 1.9, q.y + sin(a) * 0.4), e], 0.03, Color(0.20, 0.42, 0.18), 4)
			f.tri("cloth", Vector3(q.x + cos(a) * 0.4, 1.9, q.y + sin(a) * 0.4), e + Vector3(-sin(a) * 0.3, -0.2, cos(a) * 0.3), e, Color(0.22, 0.45, 0.18))
			f.tri("cloth", Vector3(q.x + cos(a) * 0.4, 1.9, q.y + sin(a) * 0.4), e, e + Vector3(sin(a) * 0.3, -0.2, -cos(a) * 0.3), Color(0.22, 0.45, 0.18))
		hard(Vector3(q.x, 0.4, q.y), Vector3(0.5, 0.8, 0.5))
	var o := room("old")
	for i in 5:
		f.b("wood", Vector3(o.position.x + 0.6, 0.5 + i * 0.3, o.position.y + 1.2 + i * 0.35), Vector3(0.0, 0.0, 0.0), white)
	f.b("wood", Vector3(o.position.x + 1.0, 0.8, o.get_center().y), Vector3(1.4, 0.06, 8.0), white)
	hard(Vector3(o.position.x + 1.0, 0.4, o.get_center().y), Vector3(1.4, 0.8, 8.0))
	for i in 22:
		var z: float = o.position.y + 1.3 + (i / 2) * 0.68
		f.lathe("cloth", T(o.position.x + 0.7 + 0.6 * (i % 2), 0.83, z), [[0.06, 0.0], [0.09, 0.10 + 0.02 * (i % 5)], [0.05, 0.2 + 0.03 * (i % 4)], [0.0, 0.24 + 0.03 * (i % 4)]], Color(0.30, 0.48, 0.30), 7)
	# head house: potting bench, clay pots, seed drawers
	var h := room("head")
	counter(h.position.x + 0.55, h.get_center().y, PI / 2, 5.5, 0.9, 0.92, Color(0.52, 0.42, 0.30), Color(0.40, 0.31, 0.21))
	for i in 9: f.lathe("cloth", T(h.position.x + 0.5, 0.92, h.position.y + 2.0 + i * 0.5), [[0.09, 0.0], [0.12, 0.2 + 0.05 * (i % 4)], [0.10, 0.2 + 0.05 * (i % 4)]], Color(0.68, 0.36, 0.22), 10)
	for i in 6: sack(6.9, h.end.y - 1.2 - 0.0 * i, 0.1 * (i % 3), [Color(0.40, 0.55, 0.32), Color(0.85, 0.82, 0.72)][i % 2], 0.17 * i)
	hard(Vector3(6.9, 0.5, h.end.y - 1.2), Vector3(0.8, 1.1, 0.5))
	f.b("wood", Vector3(4.6, 0.75, h.position.y + 0.35), Vector3(1.6, 1.5, 0.45), OAK)
	for i in 24: f.b("metal", Vector3(3.95 + 0.26 * (i % 6), 0.25 + 0.35 * (i / 6), h.position.y + 0.59), Vector3(0.05, 0.02, 0.02), STEEL)
	hard(Vector3(4.6, 0.75, h.position.y + 0.35), Vector3(1.6, 1.5, 0.45))
	radio(4.3, 1.5, h.position.y + 0.35, 0.0)
	board(h.position.x + 0.16, 1.7, h.end.y - 1.3, PI / 2, 1.0, 0.8)
	look(4.6, 1.0, h.position.y + 0.8, "Open a seed drawer", ["MARIGOLD. MARIGOLD. MARIGOLD. MARIGOLD, BUT FANCY.", "One drawer is labeled MISC and holds a harmonica, a tooth, and fourteen beans."])
	look(h.position.x + 0.6, 1.5, h.end.y - 1.3, "Read the notices", ["The calendar's turned to July 2000. Every Sunday says WATER. Today's says WATER, in capitals, twice.", "FLOWER CLOCK: NO. FLOWER BEEHIVE: MAYBE. FLOWER SEAGULL: ASK ME IN AUGUST."])
	var bo := room("boiler")
	f.tube("metal", Vector3(bo.end.x - 1.4, 0.9, bo.position.y + 1.2), Vector3(bo.end.x - 1.4, 0.9, bo.end.y - 1.8), 0.75, 0.75, Color(0.30, 0.24, 0.21), 18)
	hard(Vector3(bo.end.x - 1.4, 0.9, bo.get_center().y - 0.3), Vector3(1.5, 1.8, bo.size.y - 3.0))
	for i in 3: rod(Vector3(bo.end.x - 1.9 + i * 0.4, 1.5, bo.get_center().y), Vector3(bo.end.x - 1.9 + i * 0.4, H, bo.get_center().y), 0.05, Color(0.55, 0.45, 0.40))
	cabinet(bo.position.x + 0.5, bo.position.y + 0.45, 0.0, 0.9, 1.8, Color(0.85, 0.70, 0.12), 1)
	sign_("POISON\nThis means you, Gary.", bo.position.x + 0.5, 1.3, bo.position.y + 0.78, 0, 0.06, DARK, Color(0.95, 0.93, 0.85), 0.7, 10)
	look(bo.end.x - 2.2, 1.0, bo.get_center().y, "Knock on the boiler", ["BONG. It's asleep until October. You've made it dream of October.", "A tag from 1903 says INSPECTED. That's all it says."])
	var gd := person("abuela", "stand2", 1.3, h.position.y + 3.6, 0.6, "Gardener")
	gd.alias = "Flor"
	gd.alias_look = "the gardener"
	Game.staff.gardener = gd


# ---------------------------------------------------------------- north shelter: somebody's family party

func _north_shelter() -> void:
	var r := room("hall")
	for i in 3:
		for k in 2:
			var x: float = r.position.x + 3.0 + i * 3.6
			var z: float = -2.6 + k * 4.9
			table(x, z, 0, 2.2, 0.8, 0.74, Color(0.92, 0.90, 0.86))
			f.b("cloth", Vector3(x, 0.77, z), Vector3(2.25, 0.012, 0.86), [Color(0.90, 0.35, 0.30), Color(0.25, 0.50, 0.75)][k])
			for s in 4: chair(x - 0.7 + (s % 2) * 1.4, z + (0.72 if s < 2 else -0.72), PI if s < 2 else 0.0, Color(0.55, 0.52, 0.48))
	# streamers from corner to corner, cake, punch
	for i in 6:
		var a := Vector3(r.position.x + 0.2, H - 0.12, r.position.y + 0.3 + i * 2.5)
		var c := Vector3(r.end.x - 0.2, H - 0.12, r.end.y - 0.3 - i * 2.5)
		var pts := []
		for k in 9: pts.append(a.lerp(c, k / 8.0) - Vector3(0, sin(PI * k / 8.0) * 0.35, 0))
		f.path("cloth", pts, 0.02, [Color(0.95, 0.30, 0.45), Color(0.98, 0.82, 0.20), Color(0.25, 0.65, 0.85)][i % 3], 4)
	f.b("cloth", Vector3(r.position.x + 3.0, 0.83, 2.3), Vector3(0.62, 0.1, 0.42), Color(0.98, 0.96, 0.90))
	Town.letters(self, "HAPPY 80th\nNANA!!", Vector3(r.position.x + 3.0, 0.886, 2.3), 0, 0.07, Color(0.75, 0.15, 0.35), 8).rotation.x = -PI / 2
	f.lathe("glass", T(r.position.x + 6.6, 0.78, 2.3), [[0.12, 0.0], [0.22, 0.16], [0.21, 0.18]], Color.WHITE, 14)
	f.lathe("gloss", T(r.position.x + 6.6, 0.79, 2.3), [[0.12, 0.0], [0.19, 0.12], [0.0, 0.12]], Color(0.85, 0.15, 0.25), 14)
	radio(r.end.x - 0.5, 0.95, 5.6, -PI / 2)
	counter(r.end.x - 0.4, 5.6, -PI / 2, 1.6, 0.5, 0.95)
	Game.add_interact(self, basis * Vector3(r.position.x + 3.0, 1.0, 2.3), 1.7, "Take a piece of cake", func():
		Game.say(["Corner piece. Somebody's aunt saw you, and nodded. You're in the photos now.", "White cake, pink roses, no regrets. They hand you a second fork in case the first one gets lonely.", "They make you take one home, too. You don't have a home here. You've got a paper plate."].pick_random(), "", 5.0))
	person("abuela", "sitstool", r.position.x + 3.0, 1.35, 0.0, "Party guest").alias_look = "the guest of honor"
	for q in [["dad", "talk", -3.4, 0.1, 1.2], ["mom", "stand2", -2.2, 0.6, -1.4], ["latino", "talk2", 1.6, 0.2, 2.2], ["girl", "flowC", 0.4, -0.3, 0.4], ["kid2", "flowB", -0.5, 0.0, 2.6]]:
		person(q[0], q[1] if People.info(q[1]).size() else "stand", q[2], q[3], q[4], "Party guest" if not q[0] in ["girl", "kid2"] else "")
	var k := room("kitchen")
	counter(k.end.x - 0.45, k.get_center().y, -PI / 2, k.size.y - 0.6, 0.65)
	sink(k.end.x - 0.5, 1.2, -PI / 2, 0.8, true, false)
	f.b("gloss", Vector3(k.get_center().x + 0.4, 0.46, k.end.y - 0.5), Vector3(0.76, 0.92, 0.65), Color(0.90, 0.88, 0.80))
	for i in 4: f.lathe("metal", T(k.get_center().x + 0.22 + 0.36 * (i % 2), 0.925, k.end.y - 0.66 + 0.3 * (i / 2)), [[0.11, 0.0], [0.09, 0.012], [0.0, 0.008]], DARK, 14)
	look(k.get_center().x + 0.4, 1.0, k.end.y - 0.9, "Check the oven", ["Rolls. Forty of them. Whoever's in charge of these is going to come running in about one minute.", "Still rolls. You close it with the respect it deserves."])
	var s := room("store")
	for i in 5: f.box("paint", T(s.end.x - 0.4 - i * 0.07, 0.75, s.position.y + 1.5, 0.0) * Transform3D(Basis(Vector3.BACK, 0.1), Vector3.ZERO), Vector3(0.04, 1.5, 1.8), Color(0.72, 0.68, 0.58))
	sink(s.position.x + 0.5, s.end.y - 0.8, PI / 2, 0.55, true, false)
	broom(s.position.x + 1.2, s.end.y - 0.3)
	boxes(s.position.x + 1.0, s.position.y + 1.0, 2, 0.3, 2)
	look(s.position.x + 1.0, 0.9, s.position.y + 1.0, "Dig in the lost and found", ["Eleven single socks, one tiara, a set of teeth (upper), and a photo of a boat.", "A sweater you're almost sure you owned in fifth grade. It's got your name in it. Well, a name.", "A sign that says LOST AND FOUND. It was in the lost and found."])


# ---------------------------------------------------------------- the pool

func _pool_building() -> void:
	var e := room("entry")
	counter(0.6, 1.4, 0, 3.6, 0.6, 1.0, Color(0.16, 0.42, 0.60))
	f.b("paint", Vector3(0.0, 1.14, 1.4), Vector3(0.45, 0.26, 0.4), Color(0.25, 0.25, 0.27))
	sign_("OPEN SWIM  1.75\nKIDS  1.25\nLOCKER  A QUARTER AND FAITH", 0, 2.1, 0.12, 0, 0.12, Color(0.98, 0.96, 0.88), Color(0.12, 0.34, 0.52), 2.9, 18)
	shelf(2.9, 0.4, 0, 1.0, 1.8, 0.4, "", 4)
	board(-3.36, 1.6, 4.2, PI / 2, 1.0, 0.8)
	look(-3.0, 1.5, 4.2, "Read the flyers", ["SWIM LESSONS. LEVEL 1: GET IN. LEVEL 2: STAY IN. LEVEL 3: PUT YOUR FACE IN.", "LOST: one contact lens, deep end. REWARD: my gratitude, blurry."])
	var gp := person("college", "stand2", 0.7, 0.75, 0.0, "Pool cashier")
	gp.alias_look = "the pool cashier"
	person("jogger", "stand", -1.6, 3.2, PI, "Swimmer")
	var u := room("guard")
	couch(-1.9, -4.5, 0.0, Color(0.52, 0.56, 0.60))
	desk(2.0, -0.55, PI, 1.3)
	bed(2.6, -4.0, 0.0, Color(0.85, 0.85, 0.82))
	hooks(-3.3, 1.7, -2.6, PI / 2, 1.6, 4, [Color(0.85, 0.14, 0.10)], 0.7)
	f.b("gloss", Vector3(0.2, 1.6, -0.12), Vector3(1.2, 0.8, 0.03), Color(0.95, 0.96, 0.96))
	Town.letters(self, "ROTATION\nTower: Brit\nDeep: Brit\nBreak: everyone but Brit", Vector3(0.2, 1.6, -0.14), PI, 0.075, Color(0.10, 0.20, 0.55), 10)
	look(2.0, 1.0, -1.0, "Press the PA button", ["\"HELLO.\" It comes out over the whole pool. Two hundred kids stop. They're waiting. You let go of the button.", "\"...Walk,\" you say, to the entire west side of the park. Everybody walks. It's the most power you've ever had."])
	person("jogman", "sitstool", -1.9, -4.25, 0.0, "Lifeguard").alias_look = "the lifeguard on break"
	for rid in ["women", "men"]:
		var r := room(rid)
		var s := -1.0 if rid == "women" else 1.0
		for i in 2: bench(r.get_center().x, -1.8 + i * 3.4, 0, 3.6, Color(0.55, 0.62, 0.62))
		locker_row(r.get_center().x, r.end.y - 0.4, PI, 14, Color(0.20, 0.46, 0.62))
		for i in 4:
			var x := r.get_center().x + s * (r.size.x * 0.5 - 0.2)
			rod(Vector3(x, 1.2, -4.4 + i * 1.1), Vector3(x, 2.1, -4.4 + i * 1.1), 0.014, STEEL)
			f.lathe("metal", T(x - s * 0.12, 2.05, -4.4 + i * 1.1), [[0.06, 0.0], [0.02, 0.06]], STEEL, 10)
		look(r.get_center().x + s * 3.3, 1.3, -2.8, "Pull the shower chain", ["Cold. Colder. Then a surprising amount of hot. Then nothing. That's the whole show.", "You're now wearing a wet shirt. In this heat, it's a promotion."])
	var pm := room("pump")
	for i in 2:
		f.lathe("gloss", T(pm.get_center().x + 0.5, 0, -3.6 + i * 1.9), [[0.35, 0.0], [0.62, 0.25], [0.62, 1.2], [0.3, 1.5], [0.0, 1.55]], Color(0.78, 0.76, 0.68), 18)
		hard(Vector3(pm.get_center().x + 0.5, 0.8, -3.6 + i * 1.9), Vector3(1.1, 1.6, 1.1))
	for i in 3: drum(pm.position.x + 0.7 + i * 0.7, 4.4, Color(0.15, 0.35, 0.70))
	for i in 3: rod(Vector3(pm.position.x + 0.3, 0.5 + i * 0.4, -5.0), Vector3(pm.position.x + 0.3, 0.5 + i * 0.4, 3.6), 0.06, Color(0.85, 0.86, 0.84))
	sign_("CHLORINE\nDO NOT SNIFF\nDO NOT LET GARY SNIFF", pm.get_center().x, 1.8, 5.02, PI, 0.08, Color(0.7, 0.1, 0.08), Color(0.95, 0.92, 0.70), 1.5, 12)
	Game.loop_at("motor", self, Vector3(pm.get_center().x, 0.6, -2.0), -12, 2.0, 13)
	var st := room("store")
	f.lathe("paint", T(st.get_center().x, 0.7, 1.5) * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0, 0.0, 0)), [[0.6, -0.7], [0.6, -0.65], [0.35, -0.65], [0.35, 0.65], [0.6, 0.65], [0.6, 0.7]], Color(0.20, 0.40, 0.65), 16)
	shelf(st.position.x + 0.38, -1.4, PI / 2, 2.6, 1.9, 0.5, "box", 4)
	for i in 6: f.b("cloth", Vector3(st.position.x + 0.5, 0.1 + i * 0.07, 4.2), Vector3(0.5, 0.06, 0.35), GOODS[i], 0.1 * i)
	look(st.get_center().x, 0.8, 1.5, "Spin the lane rope reel", ["It spins, and spins, and a long red and white rope thinks about its life.", "You've invented a job. You quit it."])


# ---------------------------------------------------------------- tennis

func _tennis_clubhouse() -> void:
	var r := room("lounge")
	couch(-3.6, -15.2, 0.0, Color(0.24, 0.40, 0.30))
	couch(-5.3, -12.6, PI / 2, Color(0.24, 0.40, 0.30))
	table(-3.4, -13.3, 0, 1.1, 0.6, 0.42)
	f.b("gloss", Vector3(4.6, 1.0, -15.3), Vector3(0.75, 0.6, 0.55), Color(0.12, 0.11, 0.11))
	f.b("gloss", Vector3(4.6, 1.03, -15.02), Vector3(0.6, 0.44, 0.02), Color(0.30, 0.50, 0.28))
	f.b("wood", Vector3(4.6, 0.35, -15.3), Vector3(1.0, 0.7, 0.6), OAK)
	f.b("wood", Vector3(0.6, 1.0, -15.75), Vector3(1.8, 2.0, 0.35), OAK)
	for i in 9: f.lathe("metal", T(-0.05 + 0.6 * (i % 3), 0.5 + 0.55 * (i / 3), -15.55), [[0.07, 0.0], [0.02, 0.06], [0.02, 0.14], [0.08, 0.22], [0.09, 0.32]], Color(0.82, 0.66, 0.25), 10)
	for i in 6: _racket(Vector3(-5.86, 1.7, -9.6 + i * 0.7), PI / 2, GOODS[i])
	board(5.86, 1.6, -13.2, -PI / 2, 1.3, 0.9)
	counter(4.0, -5.2, 0, 2.8, 0.6)
	for i in 5: f.lathe("gloss", T(3.0 + i * 0.4, 0.96, -5.2), [[0.037, 0.0], [0.037, 0.2], [0.0, 0.2]], Color(0.90, 0.80, 0.15), 10)
	look(5.3, 1.5, -13.2, "Read the sign-up sheet", ["COURT 4, 2:00: \"Agassi.\" COURT 5, 2:00: \"The other Agassi.\" COURT 6: \"Sampras (no relation).\"", "MIXED DOUBLES, PARTNER NEEDED. MUST BE PATIENT. The word PATIENT has been underlined by two different people."])
	look(4.6, 1.1, -14.6, "Watch the tape", ["Wimbledon, on tape, from last weekend. Everybody in the room knows who won. Everybody gasps anyway.", "Somebody has written on the tape box: DO NOT RECORD OVER. It's been recorded over. There's cooking now."])
	var tp := person("halter", "stand2", 4.0, -4.55, PI, "Tennis pro")
	tp.alias_look = "the tennis pro"
	person("gramps", "sitstool", -3.4, -14.9, 0.0, "Tennis player").alias_look = "the man with ice on his knee"
	var s := room("string")
	table(-3.0, 0.4, 0, 1.2, 0.8, 0.9)
	f.lathe("metal", T(-3.0, 0.92, 0.4), [[0.3, 0.0], [0.3, 0.05], [0.05, 0.06], [0.05, 0.3], [0.0, 0.3]], STEEL, 16)
	_racket(Vector3(-3.0, 1.26, 0.4), 0.0, Color(0.15, 0.3, 0.6), true)
	for i in 8: f.lathe("gloss", T(-5.8, 1.2 + 0.32 * (i / 4), -2.6 + 0.5 * (i % 4)) * Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3.ZERO), [[0.12, 0.0], [0.12, 0.08], [0.03, 0.08]], GOODS[i], 14)
	look(-3.0, 1.2, 0.4, "Pluck the strings", ["Ping. B flat. You could swear you've seen that color somewhere.", "Ping. Somewhere, a tennis player looks up."])
	var of := room("office")
	desk(4.0, 2.4, PI)
	chair(4.0, 1.6, 0.2, DARK)
	cabinet(5.6, -3.3, -PI / 2)
	look(4.0, 1.0, 1.9, "Play the messages", ["BEEP. \"Hi, it's about the lesson. I've decided I'm a golfer.\" BEEP. \"It's me again. I'm not a golfer.\"", "BEEP. Eleven seconds of a dog. BEEP. \"Sorry about the dog.\""])
	for rid in ["women", "men"]:
		var q := room(rid)
		washroom(Rect2(q.position, Vector2(q.size.x, 5.0)), rid == "men", q.position.x if rid == "women" else q.end.x)
		locker_row(q.get_center().x, q.end.y - 0.35, PI, 12, Color(0.30, 0.42, 0.34))
		bench(q.get_center().x, q.end.y - 1.7, 0, 2.6)
	var st := room("store")
	for i in 3:
		f.b("paint", Vector3(-4.6 + i * 1.1, 0.6, 14.8), Vector3(0.6, 0.9, 0.6), Color(0.15, 0.32, 0.22))
		f.lathe("metal", T(-4.6 + i * 1.1, 1.05, 14.8), [[0.2, 0.0], [0.36, 0.35]], STEEL, 12)
		for k in 9: f.lathe("cloth", T(-4.6 + i * 1.1 + rng.randf_range(-0.2, 0.2), 1.25, 14.8 + rng.randf_range(-0.2, 0.2)), [[0.0, -0.033], [0.033, 0.0], [0.0, 0.033]], Color(0.80, 0.90, 0.20), 8)
	hard(Vector3(-3.5, 0.7, 14.8), Vector3(3.0, 1.4, 0.7))
	for i in 3: broom(3.0 + i * 0.6, 15.7, [Color(0.9, 0.9, 0.85), Color(0.2, 0.4, 0.7)][i % 2])
	f.tube("cloth", Vector3(2.0, 0.25, 13.2), Vector3(5.4, 0.25, 13.2), 0.22, 0.22, DARK, 10)
	look(-3.5, 1.3, 14.2, "Press a button on the ball machine", ["THUNK. A ball crosses the room, hits a broom, and comes back to your hand. You'll never tell anybody, because nobody would believe it.", "THUNK. That one got you."])


func _racket(at: Vector3, yaw: float, col: Color, lying := false) -> void:
	var t := T(at.x, at.y, at.z, yaw)
	if lying: t = t * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO)
	var ring := []
	for i in 17: ring.append(t * Vector3(sin(TAU * i / 16.0) * 0.13, 0.17 + cos(TAU * i / 16.0) * 0.17, 0))
	f.path("gloss", ring, 0.011, col, 6)
	f.tube("gloss", t * Vector3(0, 0.0, 0), t * Vector3(0, -0.34, 0), 0.014, 0.017, DARK, 7)
	for i in 7:
		f.tube("paint", t * Vector3(-0.12, 0.05 + i * 0.04, 0), t * Vector3(0.12, 0.05 + i * 0.04, 0), 0.002, 0.002, Color(0.92, 0.92, 0.86), 3, false)
		f.tube("paint", t * Vector3(-0.1 + i * 0.033, 0.03, 0), t * Vector3(-0.1 + i * 0.033, 0.31, 0), 0.002, 0.002, Color(0.92, 0.92, 0.86), 3, false)


# ---------------------------------------------------------------- the parks shop, and the board with every key

func _maintenance() -> void:
	var r := room("bay")
	# roll-up door drawn on the inside of the long wall
	for i in 9: f.b("metal", Vector3(-6.0, 0.18 + i * 0.3, -4.24), Vector3(3.6, 0.28, 0.04), Color(0.62, 0.64, 0.63) * (0.95 if i % 2 else 1.03))
	# city pickup
	var o := Vector3(-7.4, 0, -1.6)
	var w := Color(0.92, 0.92, 0.88)
	f.b("gloss", o + Vector3(0, 0.68, 0), Vector3(4.9, 0.55, 1.8), w)
	f.b("gloss", o + Vector3(0.5, 1.2, 0), Vector3(1.6, 0.6, 1.65), w)
	f.b("gloss", o + Vector3(0.5, 1.22, 0), Vector3(1.3, 0.42, 1.68), DARK)
	f.b("paint", o + Vector3(-1.5, 0.98, 0), Vector3(1.8, 0.05, 1.5), DARK)
	for x in [-1.5, 1.55]:
		for z in [-0.85, 0.85]: f.tube("cloth", o + Vector3(x, 0.36, z - 0.1), o + Vector3(x, 0.36, z + 0.1), 0.36, 0.36, Color(0.07, 0.07, 0.07), 16)
	Town.letters(self, "PARKS", o + Vector3(1.6, 0.72, 0.91), 0.0, 0.18, Color(0.10, 0.34, 0.22), 20)
	hard(o + Vector3(0, 0.7, 0), Vector3(4.9, 1.4, 1.8))
	# riding mower
	var q := Vector3(-3.2, 0, 2.6)
	f.b("gloss", q + Vector3(0.3, 0.6, 0), Vector3(0.9, 0.4, 0.6), Color(0.16, 0.42, 0.18))
	f.b("gloss", q + Vector3(0, 0.25, 0), Vector3(1.0, 0.16, 1.2), Color(0.16, 0.42, 0.18))
	f.b("gloss", q + Vector3(-0.45, 0.75, 0), Vector3(0.45, 0.12, 0.5), Color(0.92, 0.78, 0.10))
	f.b("gloss", q + Vector3(-0.68, 0.98, 0), Vector3(0.08, 0.4, 0.5), Color(0.92, 0.78, 0.10))
	for x in [-0.45, 0.6]:
		for z in [-0.42, 0.42]: f.tube("cloth", q + Vector3(x, 0.24, z - 0.08), q + Vector3(x, 0.24, z + 0.08), 0.24, 0.24, Color(0.07, 0.07, 0.07), 14)
	hard(q + Vector3(0, 0.5, 0), Vector3(1.6, 1.0, 1.2))
	for i in 4: f.b("gloss", Vector3(-10.6 + i * 0.4, 0.2, 4.0), Vector3(0.3, 0.38, 0.2), Color(0.82, 0.12, 0.08))
	look(-3.2, 1.0, 2.6, "Sit on the mower", ["You make the noise. You didn't plan to. It's a law.", "Vrrr. You mow the entire north meadow in your mind. It looks great."], 1.9)
	look(-6.0, 1.1, -0.3, "Look in the truck", ["A sun visor stuffed with receipts, a thermos, and a dashboard hula girl who has seen every sprinkler in this park.", "The radio's on. Quietly. To itself."], 1.9)
	# workbench
	counter(2.6, -3.9, 0, 5.4, 0.75, 0.92, Color(0.46, 0.36, 0.26), Color(0.40, 0.31, 0.21))
	f.b("wood", Vector3(2.6, 1.75, -4.22), Vector3(5.2, 1.2, 0.03), Color(0.72, 0.58, 0.40))
	for i in 22:
		var x := 0.25 + (i % 11) * 0.47
		var y := 1.45 + 0.55 * (i / 11)
		rod(Vector3(x, y, -4.18), Vector3(x + rng.randf_range(-0.05, 0.05), y + 0.28, -4.18), 0.014, OAK if i % 3 else Color(0.75, 0.12, 0.10), "gloss")
		f.b("metal", Vector3(x, y + 0.29, -4.17), Vector3(0.12, 0.05, 0.03), STEEL)
	f.b("metal", Vector3(0.6, 1.02, -3.7), Vector3(0.2, 0.18, 0.34), Color(0.20, 0.32, 0.50))
	for i in 3: bucket(4.6 + i * 0.4, -3.0, Color(0.93, 0.92, 0.86), 0.0, Color(0.25, 0.25, 0.26))
	bench(2.4, 1.8, 0.2, 1.8, Color(0.26, 0.40, 0.28))
	for q2 in [["NO FISHING", 0.4], ["PLEASE STAY\nOFF THE ICE", 1.9], ["DUCKS →", 3.4]]:
		f.b("wood", Vector3(q2[1], 1.3, 4.22), Vector3(1.3, 0.6, 0.05), Color(0.34, 0.24, 0.15))
		Town.letters(self, q2[0], Vector3(q2[1], 1.3, 4.18), PI, 0.13, Color(0.95, 0.85, 0.50), 16)
	look(2.4, 0.8, 1.8, "Look at the broken bench", ["A bench in for repairs. Carved into it: J + R, then J + T, then just J, very neatly. Good for J.", "Somebody has written on a tag: SAT ON BY THE WHOLE TUBA SECTION."], 1.9)
	look(4.9, 0.8, -3.0, "Look in the buckets", ["Sprinkler heads, sprinkler heads, sprinkler heads, one harmonica reed, sprinkler heads."])
	# office with the key board
	var of := room("office")
	desk(8.4, -3.7, 0)
	chair(8.4, -2.8, PI, DARK)
	locker_row(10.9, -1.8, -PI / 2, 4, Color(0.42, 0.45, 0.42))
	f.b("paint", Vector3(9.4, 1.6, 4.22), Vector3(1.7, 1.2, 0.02), Color(0.82, 0.86, 0.74))
	for i in 9: f.b("paint", Vector3(8.7 + rng.randf() * 1.4, 1.1 + rng.randf(), 4.20), Vector3(rng.randf_range(0.2, 0.7), 0.012, 0.004), Color(0.15, 0.35, 0.75), 0.0)
	look(9.4, 1.5, 3.8, "Study the map", ["Every sprinkler line in the park, in blue. A red X by the north lawn says ??? and a date. A second X says STILL ???", "Somebody has drawn a little ferris wheel where the ferris wheel is, and given it a face."])
	f.b("wood", Vector3(7.0, 1.55, -4.20), Vector3(1.0, 0.9, 0.05), OAK)
	var ks := MB.new()
	for i in 24:
		var kx := 6.62 + 0.15 * (i % 6)
		var ky := 1.9 - 0.2 * (i / 6)
		ks.tube("metal", Vector3(kx, ky, -4.16), Vector3(kx, ky - 0.09, -4.16), 0.008, 0.008, Color(0.82, 0.68, 0.28), 5)
		ks.lathe("metal", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(kx, ky, -4.16)), [[0.022, 0.0], [0.022, 0.006], [0.0, 0.006]], Color(0.82, 0.68, 0.28), 8)
	ks.node(self, Vector3.ZERO, false, 25.0)
	Town.letters(self, "PUT THEM BACK.", Vector3(7.0, 2.08, -4.16), 0.0, 0.055, DARK, 10)
	Game.add_interact(self, basis * Vector3(7.0, 1.5, -3.9), 1.7, func() -> String: return "" if Game.keys.has("parks") else "Borrow the big ring of keys", func():
		Game.take_key("parks", "Ring of park keys")
		Game.say("About thirty keys on one ring, each with a paper tag. POOL PUMP. TENNIS. CHASE HOUSE. CAROUSEL. There's one that just says NO.", "", 7.0))
	table(10.6, 3.2, 0, 0.9, 0.6)
	f.lathe("gloss", T(10.6, 0.77, 3.2), [[0.08, 0.0], [0.09, 0.14], [0.06, 0.18]], DARK, 12)
	look(10.4, 1.0, 3.0, "Pour a coffee", ["It pours slowly. It's from Thursday. You look at it, and it looks at you."], 1.3)


func _utility_hut() -> void:
	f.b("metal", Vector3(-2.2, 1.3, -1.35), Vector3(0.9, 1.2, 0.3), Color(0.50, 0.54, 0.50))
	for i in 10: f.b("bulb", Vector3(-2.5 + 0.13 * (i % 5), 1.6 - 0.15 * (i / 5), -1.19), Vector3(0.03, 0.03, 0.01), [Color(0.2, 1.0, 0.3), Color(1.0, 0.3, 0.2)][i % 3 / 2])
	for i in 5:
		rod(Vector3(-0.6 + i * 0.6, 0, -1.2), Vector3(-0.6 + i * 0.6, 0.8, -1.2), 0.05, Color(0.45, 0.50, 0.46))
		f.lathe("metal", T(-0.6 + i * 0.6, 0.8, -1.2), [[0.12, 0.0], [0.12, 0.03], [0.0, 0.04]], Color(0.20, 0.45, 0.25), 10)
	f.lathe("glass", T(2.5, 1.4, -1.3) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[0.13, 0.0], [0.12, 0.12], [0.0, 0.13]], Color.WHITE, 14)
	broom(2.7, 1.2)
	Game.loop_at("hum", self, Vector3(-2, 1, 0), -20, 1.5, 7)
	Game.add_interact(self, basis * Vector3(-2.2, 1.3, -0.9), 1.6, "Press the green button", func():
		Game.play_at("water", global_position + Vector3(0, 1, 0), -4, 1.0, 30)
		Game.say(["Somewhere out on the north lawn: a hiss, and then a lot of screaming, and then laughing. You put your hands behind your back.", "ZONE 6: ON. You don't know where zone 6 is. Somebody is finding out.", "You press it again. The screaming stops. You've made, on balance, a lot of people cooler."].pick_random(), "", 6.0))


# ---------------------------------------------------------------- behind the rides and the stand

func _carousel_shop() -> void:
	# this building is turned, so its long side faces the ride
	f.b("paint", Vector3(-3.4, 1.0, -1.6), Vector3(1.0, 0.9, 0.35), Color(0.28, 0.30, 0.29))
	for i in 3: rod(Vector3(-3.7 + i * 0.3, 1.4, -1.55), Vector3(-3.7 + i * 0.3, 1.75, -1.45), 0.016, STEEL)
	table(-3.6, 1.5, 0, 0.9, 0.6)
	radio(-3.7, 0.76, 1.5, PI)
	bucket(-1.7, 1.5, Color(0.75, 0.15, 0.12), 0.0, Color(0.90, 0.80, 0.45))
	Game.add_interact(self, basis * Vector3(-3.4, 1.4, -1.0), 1.4, "Pull the biggest lever", func():
		Game.play_at("bell", global_position + Vector3(0, 1.5, 0), -2, 0.9, 40)
		Game.say(["DING. It only rings the bell. You're relieved, and a little let down.", "DING DING. A small child outside yells GO! at the top of their lungs."].pick_random(), "", 4.5))
	var hs: Node = (load("res://assets/props/horses.glb") as PackedScene).instantiate()
	var h: MeshInstance3D = hs.find_child("white", true, false).duplicate()
	h.owner = null
	h.position = Vector3(1.6, 0.05, 0.6)
	h.rotation.y = 1.2
	h.visibility_range_end = 40
	add_child(h)
	hs.free()
	hard(Vector3(1.6, 0.7, 0.6), Vector3(1.6, 1.4, 0.7), 0.0)
	counter(1.4, -1.7, 0, 4.6, 0.6, 0.92, Color(0.46, 0.36, 0.26))
	for i in 9: f.lathe("metal", T(-0.4 + i * 0.4, 0.92, -1.75), [[0.07, 0.0], [0.07, 0.13], [0.0, 0.13]], GOODS[i % 8], 10)
	for i in 3: f.lathe("cloth", T(3.95, 1.5 + 0.02 * i, 0.9 - i * 0.4) * Transform3D(Basis(Vector3.BACK, PI / 2), Vector3.ZERO), [[0.18, 0.0], [0.18, 0.05], [0.14, 0.05], [0.14, 0.0]], DARK, 16)
	shelf(3.4, 1.8, PI, 1.2, 1.9, 0.35, "paint", 5)
	look(1.6, 1.2, 0.0, "Pat the spare horse", ["No tail, one ear, fresh primer on the nose. The tag says BACK BY AUGUST. It doesn't say which August.", "Under the old paint there's older paint. Under that there's a red so good you want to meet the person."], 2.0)
	look(2.6, 1.1, -1.4, "Look at the paint cans", ["NOSTRIL PINK. HOOF. OTHER HOOF. TEETH.", "A box of four hundred light bulbs. Each one has been tested by hand. There's a chart."])


func _stand_back() -> void:
	f.b("gloss", Vector3(-1.2, 0.45, -0.9), Vector3(1.5, 0.9, 0.75), Color(0.93, 0.94, 0.94))
	hard(Vector3(-1.2, 0.45, -0.9), Vector3(1.5, 0.9, 0.75))
	shelf(-1.7, 1.1, PI, 0.7, 2.0, 0.4, "box", 4)
	boxes(-0.5, 1.0, 2, 0.25, 3)
	sink(1.75, 0.2, -PI / 2, 0.45, true, false)
	f.b("metal", Vector3(-0.1, 0.25, -1.1), Vector3(0.45, 0.5, 0.45), Color(0.20, 0.24, 0.22))
	board(0.2, 1.6, 1.36, PI, 0.7, 0.6, 7)
	Game.add_interact(self, basis * Vector3(-1.2, 0.9, -0.5), 1.4, "Look in the freezer", func():
		Game.say(["Ice cream bars, stacked like bricks. The cold comes up and holds your face in its hands.", "You could live in here. You'd need a hat.", "At the very bottom, under everything: one bar from 1994. You leave it to history."].pick_random(), "", 4.5))
	look(0.2, 1.5, 1.0, "Read the schedule", ["SUN: ME. SUN (HOT): ME AND SOMEBODY ELSE, PLEASE.", "SYRUP LEVELS. Cherry: fine. Blue: fine. Tiger's blood: DO NOT ASK WHAT'S IN IT, WE DON'T KNOW EITHER."])


# ---------------------------------------------------------------- the aviary's buildings

func _av_ticket() -> void:
	var r := room("shop")
	# plush owls, feathers, postcards, whistles
	for q in [[-3.4, -1.7, 0.0], [-1.2, -1.7, 0.0]]: shelf(q[0], q[1], q[2], 1.9, 1.7, 0.4, "", 4)
	for i in 26:
		var x := -4.2 + (i % 13) * 0.29 + (0.35 if i % 13 > 6 else 0.0)
		var y := 0.55 + 0.4 * (i / 13)
		f.lathe("cloth", T(x, y, -1.62), [[0.05, 0.0], [0.08, 0.07], [0.075, 0.16], [0.0, 0.22]], [Color(0.55, 0.40, 0.25), Color(0.90, 0.88, 0.82), Color(0.40, 0.42, 0.45)][i % 3], 8)
		for s in [-1.0, 1.0]: f.b("gloss", Vector3(x + s * 0.028, y + 0.15, -1.545), Vector3(0.022, 0.022, 0.01), Color(0.95, 0.75, 0.1))
	f.lathe("metal", T(-0.4, 0, 1.2), [[0.2, 0.0], [0.03, 0.04], [0.03, 1.5]], STEEL, 8)
	for i in 20: f.b("paint", Vector3(-0.4 + sin(i * 0.63 * 2) * 0.17, 0.7 + 0.2 * (i / 5), 1.2 + cos(i * 0.63 * 2) * 0.17), Vector3(0.14, 0.1, 0.01), GOODS[i % 8], i * 1.26)
	f.lathe("gloss", T(0.6, 0, -1.4), [[0.12, 0.0], [0.09, 0.6], [0.14, 0.62]], Color(0.20, 0.35, 0.50), 10)
	for i in 9: f.tube("cloth", Vector3(0.6 + rng.randf_range(-0.05, 0.05), 0.4, -1.4), Vector3(0.6 + rng.randf_range(-0.35, 0.35), 1.7, -1.4 + rng.randf_range(-0.1, 0.25)), 0.006, 0.02, Color(0.15, 0.42, 0.34), 5)
	counter(0.3, 0.0, 0, 1.6, 0.5, 0.95, Color(0.32, 0.45, 0.36))
	for s in [["Buy a plush owl ($6)", 6.0, "Plush owl", -3.4, -1.3, ["It hoots if you squeeze it. It also hoots if you don't."]], ["Buy a bird whistle ($2)", 2.0, "Bird whistle", 0.3, 0.5, ["Fill it with water and blow. Every real bird in the building goes quiet, out of pity."]], ["Buy a bag of duck feed ($0.50)", 0.5, "", -1.2, -1.3, ["A paper bag of cracked corn. Press F to toss some to anything with feathers."]]]:
		Game.add_interact(self, basis * Vector3(s[3], 1.1, s[4]), 1.3, s[0], func():
			if s[2] != "" and s[2] in Game.finds:
				Game.say("One is enough. It's looking at you.", "", 3.0)
				return
			if not Game.spend(s[1]): return
			if s[2] != "": Game.finds.append(s[2])
			else: Game.bag.popcorn += 12
			Game.play_at("coin", global_position)
			Game.money_changed.emit()
			Game.say(s[5][0], "", 5.0))
	look(-4.3, 1.1, 1.2, "Sign the guest book", ["The last entry says: \"THE EMU KNOWS.\" You sign under it, a little smaller.", "\"Came for the bathroom. Stayed for the stork.\" There's no stork. Now you're worried about them."])
	table(-4.3, 1.4, 0, 0.7, 0.5)
	# booth with the window onto the entrance
	var o := room("booth")
	sign_("TRIPPY AVIARY\nADULTS 3.00   KIDS 1.50\nOPEN 9 TO 6", 3.1, 2.47, 2.2, 0, 0.13, Color(0.98, 0.94, 0.80), Color(0.14, 0.32, 0.26), 2.9, 40)
	counter(3.2, 1.6, 0, 2.6, 0.5, 0.95, Color(0.32, 0.45, 0.36))
	f.b("metal", Vector3(2.4, 1.05, 1.6), Vector3(0.35, 0.16, 0.25), Color(0.18, 0.30, 0.22))
	f.lathe("paint", T(1.62, 1.8, -1.2) * Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3.ZERO), [[0.18, 0.0], [0.17, 0.03], [0.0, 0.03]], Color(0.95, 0.94, 0.88), 18)
	look(2.0, 1.5, -1.2, "Read the show clock", ["NEXT SHOW: the hands point to 12 and 2, both of which have already happened today.", "Somebody has written on it: BIRDS DO NOT KNOW IT'S SUNDAY."])
	var n := person("dreadgirl", "stand2", 3.1, 0.9, 0.0, "Ticket seller")
	n.alias_look = "the ticket seller"
	Game.staff.ticket = n
	# the window itself is an interact on the outside
	Game.add_interact(self, basis * Vector3(3.2, 1.2, 2.5), 2.2, func() -> String: return "" if Game.keys.has("ticket") else "Buy an aviary ticket ($3)", func():
		if not Game.spend(3.0): return
		Game.take_key("ticket", "Aviary ticket stub")
		Game.play_at("coin", global_position)
		Game.say("One adult. Gate's on your left. Keep your fingers out of the hornbills and your sandwich away from everybody.", "Ticket seller", 6.0))


func _av_office() -> void:
	var r := room("front")
	desk(-5.6, -3.9, 0); desk(-2.6, -3.9, 0)
	chair(-5.6, -3.0, PI, DARK); chair(-2.6, -3.0, PI, DARK)
	cabinet(-7.3, 0.4, PI / 2); board(-0.16, 1.6, -3.6, -PI / 2, 1.0, 0.8, 12)
	boxes(-1.6, 0.1, 4, 0.6, 3)
	look(-5.6, 1.0, -3.4, "Answer the phone", ["\"Hi, there's an owl in my garage.\" You tell them to be cool. \"It IS being cool. That's the problem.\"", "\"Is this the airport?\" In a way, you say."])
	look(-0.6, 1.5, -3.6, "Read the notice board", ["VOLUNTEERS: The pelicans have figured out the latch. Please be smarter than the pelicans.", "TO WHOEVER TAUGHT THE PARROT THAT WORD: we have a school group Tuesday.", "NEED: towels, newspapers, phone books (old ones). The big hornbills have finished the Yellow Pages."])
	# four fish tanks built into the wall when this was an aquarium
	for i in 4:
		var x := 1.2 + i * 1.75
		b.b("stone", Vector3(x, 1.15, -4.2), Vector3(1.6, 1.5, 0.5), Color(0.40, 0.46, 0.44))
		g.b("glass", Vector3(x, 1.25, -3.94), Vector3(1.35, 0.95, 0.02), Color.WHITE)
		f.b("paint", Vector3(x, 1.25, -4.0), Vector3(1.35, 0.95, 0.02), Color(0.10, 0.20, 0.22))
		for k in 5: f.b("cloth", Vector3(x - 0.5 + k * 0.25, 0.98, -3.97), Vector3(0.18, 0.3 + 0.08 * (k % 3), 0.02), GOODS[(i + k) % 8] * 0.7)
	f.b("paint", Vector3(6.9, 0.55, 0.2), Vector3(1.0, 1.1, 0.7), Color(0.78, 0.76, 0.68))
	hard(Vector3(6.9, 0.55, 0.2), Vector3(1.0, 1.1, 0.7))
	look(3.8, 1.3, -3.4, "Look in a fish tank", ["This building was an aquarium once. Now the trout tank holds envelopes, and the other trout tank holds the envelopes that didn't fit.", "Scratched low on the glass, at kid height, a long time ago: HI FISH."], 2.0)
	look(6.9, 1.2, -0.2, "Use the copier", ["Out comes a perfect gray picture of your hand. You look at it for longer than you meant to.", "PC LOAD LETTER. You've never known what that means. Nobody has."])
	var k := room("kitchen")
	counter(k.get_center().x - 1.2, k.end.y - 0.4, PI, 4.0, 0.6)
	sink(-4.6, k.end.y - 0.45, PI, 0.7, true, false)
	fridge(-1.6, k.end.y - 0.5, PI)
	table(-5.6, 2.2, 0.0, 1.1, 0.7)
	sign_("NOT FOOD", -1.6, 1.45, k.end.y - 0.89, PI, 0.09, Color(0.7, 0.1, 0.08), Color(0.95, 0.93, 0.85), 0.6, 10)
	look(-1.6, 1.2, k.end.y - 1.0, "Open the freezer", ["It is, as promised, not food. It's food for somebody, though. You close it gently.", "You knew what it was. You opened it again. That's on you."])
	var be := room("bed")
	for i in 2:
		bed(1.0 + i * 2.2, 3.4, 0.0, [Color(0.35, 0.50, 0.35), Color(0.60, 0.30, 0.30)][i])
		f.b("wood", Vector3(0.0 + i * 3.4, 1.55, 3.4), Vector3(0.95, 0.12, 2.0), OAK)
		f.b("cloth", Vector3(0.0 + i * 3.4, 1.68, 3.4), Vector3(0.9, 0.16, 1.95), Color(0.85, 0.84, 0.78))
		for x in [-0.45, 0.45]: f.b("wood", Vector3(x + i * 3.4, 0.9, 2.42), Vector3(0.07, 1.8, 0.07), OAK)
	look(1.7, 0.9, 3.6, "Look at the field guide", ["Every bird has a check mark but one. Beside it: \"SOON.\"", "Tucked in the back: a feather, a bus schedule, and a postcard that starts \"Dear Mom, I know you said a real job.\""])
	toilet(7.2, 3.9, -PI / 2)
	f.b("gloss", Vector3(7.25, 0.28, 3.4), Vector3(0.8, 0.56, 1.7), PORCELAIN)
	hard(Vector3(7.25, 0.28, 3.4), Vector3(0.8, 0.56, 1.7))
	for i in 5: f.b("cloth", Vector3(7.25, 0.6 + i * 0.07, 3.2), Vector3(0.6 - i * 0.05, 0.07, 0.6), [Color(0.85, 0.84, 0.80), Color(0.55, 0.68, 0.75)][i % 2], 0.2 * i)
	look(7.0, 0.8, 2.9, "Look at the towels", ["A pile of towels exactly as big as a swan. There's a note: OCCUPIED (SOMETIMES)."])
	person("mom", "stand2", -4.2, -1.6, 0.6, "Aviary volunteer").alias_look = "the volunteer"


func _av_feed() -> void:
	# a long steel table with a tray for every exhibit
	counter(-3.4, -4.1, 0, 7.6, 0.7, 0.92, Color(0.62, 0.64, 0.64), STEEL)
	table(-3.6, -0.6, 0, 4.4, 1.1, 0.9, STEEL, STEEL)
	var stuff := [Color(0.90, 0.50, 0.15), Color(0.85, 0.20, 0.15), Color(0.55, 0.70, 0.25), Color(0.95, 0.90, 0.70), Color(0.45, 0.25, 0.45)]
	for i in 12:
		var q := Vector3(-5.4 + (i % 6) * 0.72, 0.93, -0.88 + 0.55 * (i / 6))
		f.b("metal", q, Vector3(0.6, 0.03, 0.42), Color(0.75, 0.77, 0.78))
		for k in 14: f.b("cloth", q + Vector3(rng.randf_range(-0.25, 0.25), 0.03, rng.randf_range(-0.16, 0.16)), Vector3(0.05, 0.035, 0.04), stuff[(i + k % 3) % 5], rng.randf() * 3)
	for i in 4: bucket(-7.4 + i * 0.45, 3.9, [Color(0.93, 0.92, 0.86), Color(0.30, 0.45, 0.65)][i % 2], 0.0, Color(0.60, 0.66, 0.70))
	fridge(-0.6, 4.2, PI, 1.9, 0.9, STEEL * 1.2); fridge(0.6, 4.2, PI, 1.9, 0.9)
	sink(-6.6, -4.05, 0, 0.9, true, false)
	shelf(1.75, -0.3, -PI / 2, 2.2, 2.0, 0.4, "feed", 4)
	f.b("gloss", Vector3(-3.6, 1.65, 4.5), Vector3(2.6, 1.3, 0.03), Color(0.95, 0.96, 0.96))
	Town.letters(self, "HORNBILLS  papaya, egg, grapes (no seeds, they spit)\nFLAMINGOS  pellets + the orange stuff\nPELICANS  fish. just fish.\nCONDOR  you don't want to know\nLORIES  nectar 10, 12, 3\nEMU  whatever he hasn't stolen", Vector3(-3.6, 1.65, 4.47), PI, 0.085, Color(0.12, 0.20, 0.50), 16)
	look(-3.6, 1.1, -0.2, "Look at the trays", ["Fruit cut into cubes, by size of beak. The hornbills eat better than you do. Everybody in this building eats better than you do.", "One tray is labeled FUSSY. It has a single perfect blueberry on it.", "Puppy chow soaked in yogurt and egg. You're told it's very good. You're told this by a jay."], 2.0)
	look(-3.6, 1.6, 4.0, "Read the whole board", ["At the bottom, small: IF YOU HEAR LAUGHING IT'S THE KOOKABURRA. IF IT'S STILL LAUGHING, CHECK THE GATE."])
	# keys by the door
	f.b("wood", Vector3(-7.86, 1.6, -1.7), Vector3(0.04, 0.4, 0.8), OAK)
	for i in 5: f.tube("metal", Vector3(-7.8, 1.65, -2.0 + i * 0.15), Vector3(-7.8, 1.52, -2.0 + i * 0.15), 0.009, 0.009, Color(0.82, 0.68, 0.28), 5)
	Game.add_interact(self, basis * Vector3(-7.5, 1.6, -1.7), 1.5, func() -> String: return "" if Game.keys.has("aviary") else "Borrow the keepers' keys", func():
		Game.take_key("aviary", "Keepers' keys")
		Game.take_key("mill", "Old mill key")
		Game.say("A ring of keepers' keys, and one enormous iron one on a string: MILL. Nobody stops you. You're carrying yourself like a person with fish.", "", 7.0))
	# incubators and the brooder
	for i in 3:
		var q := Vector3(3.2 + i * 1.6, 0, -4.1)
		f.b("paint", q + Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 0.65), Color(0.80, 0.82, 0.80))
		f.b("gloss", q + Vector3(0, 1.2, 0), Vector3(1.2, 0.6, 0.65), Color(0.92, 0.92, 0.88))
		f.b("bulb", q + Vector3(0, 1.2, 0.33), Vector3(0.9, 0.36, 0.01), Color(1.0, 0.72, 0.35))
		for k in 6: f.lathe("gloss", T(q.x - 0.35 + k * 0.14, 1.06, 0.345 + q.z), [[0.0, 0.0], [0.035, 0.03], [0.03, 0.06], [0.0, 0.085]], Color(0.95, 0.93, 0.85), 8)
		hard(q + Vector3(0, 0.75, 0), Vector3(1.2, 1.5, 0.65))
	Game.loop_at("hum", self, Vector3(5, 1, -3.5), -22, 1.5, 7)
	look(4.8, 1.3, -3.4, "Look at the eggs", ["Six eggs in orange light. One of them moves. You both pretend it didn't.", "The log says TURN EVERY FOUR HOURS. The last entry says TURNED, with a little sun drawn next to it."])
	for i in 2:
		f.b("wood", Vector3(4.0 + i * 2.2, 0.45, 3.9), Vector3(1.8, 0.9, 1.0), Color(0.72, 0.60, 0.42))
		f.lathe("bulb", T(4.0 + i * 2.2, 1.35, 3.9), [[0.0, 0.0], [0.07, 0.05], [0.05, 0.1]], Color(1.0, 0.35, 0.20), 10)
		f.lathe("metal", T(4.0 + i * 2.2, 1.38, 3.9), [[0.16, 0.0], [0.05, 0.14]], STEEL, 12)
		hard(Vector3(4.0 + i * 2.2, 0.45, 3.9), Vector3(1.8, 0.9, 1.0))
		for k in 7: f.lathe("cloth", T(3.4 + i * 2.2 + k * 0.2, 0.9, 3.7 + 0.12 * (k % 3)), [[0.0, 0.0], [0.045, 0.03], [0.03, 0.075], [0.035, 0.10], [0.0, 0.125]], Color(0.90, 0.78, 0.45), 8)
	var red := OmniLight3D.new()
	red.position = Vector3(5.1, 1.3, 3.6)
	red.light_color = Color(1.0, 0.4, 0.2)
	red.light_energy = 0.5
	red.omni_range = 3.0
	add_child(red)
	f.tube("cloth", Vector3(5.1, 0.95, 4.2), Vector3(5.1, 1.35, 4.2), 0.09, 0.05, Color(0.45, 0.40, 0.42), 10)
	look(5.1, 1.1, 3.2, "Look at the chicks", ["Fourteen pheasant chicks, all asleep on a feather duster. The feather duster has never been so important.", "One wakes up, looks at you, decides you're also a feather duster, and goes back to sleep."], 1.9)
	var kp := person("poly", "stand2", -3.0, 0.6, PI, "Head of the kitchen")
	kp.alias_look = "the keeper with the knife and the melon"


func _av_birdhouse() -> void:
	# a warm dark walk with glass on one side and a painted jungle on the other
	for r in ["ex1", "ex2", "ex3"]:
		var q := room(r)
		b.b("cloth", Vector3(q.get_center().x, 0.02, q.get_center().y), Vector3(q.size.x - 0.2, 0.06, q.size.y - 0.2), Color(0.45, 0.34, 0.22))
		b.b("paint", Vector3(q.get_center().x, 1.6, q.position.y + 0.1), Vector3(q.size.x - 0.2, 3.0, 0.03), Color(0.22, 0.40, 0.26))
		for i in 16:
			var x := q.position.x + 0.4 + rng.randf() * (q.size.x - 0.8)
			f.box("cloth", T(x, rng.randf_range(0.6, 2.8), q.position.y + 0.13) * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.9, 0.9)), Vector3.ZERO), Vector3(0.12, rng.randf_range(0.5, 1.1), 0.01), Color(0.16, 0.34, 0.16) * rng.randf_range(0.7, 1.5))
		f.tube("wood", Vector3(q.position.x + 0.6, 1.25, q.get_center().y), Vector3(q.end.x - 0.6, 1.4, q.get_center().y + 0.4), 0.05, 0.06, Color(0.42, 0.30, 0.20), 8)
		f.tube("wood", Vector3(q.get_center().x + 1.0, 0, q.position.y + 0.8), Vector3(q.get_center().x + 1.0, 1.9, q.position.y + 0.8), 0.34, 0.28, Color(0.40, 0.29, 0.20), 12)
		f.lathe("cloth", T(q.get_center().x + 1.0, 1.35, q.position.y + 1.09) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[0.14, 0.0], [0.0, 0.02]], Color(0.05, 0.04, 0.03), 12)
	for q in [["HORNBILLS\nof the big forests", -7.0], ["The female walls herself into a hollow tree\nwith mud. He feeds her through a slot\nfor three months. They're both fine with it.", 2.0], ["KEEPER TALK\nnot on Sundays", 9.0]]: sign_(q[0], q[1], 1.55, 3.84, PI, 0.075, Color(0.96, 0.93, 0.80), Color(0.16, 0.30, 0.22), 1.9, 14)
	for i in 5: bench(-9.0 + i * 4.4, 3.5, 0, 1.6)
	var s := room("service")
	shelf(-9.0, s.position.y + 0.4, 0, 2.4, 2.0, 0.4, "feed", 4)
	for i in 3: rod(Vector3(-4.0 + i * 0.4, 0.2, s.position.y + 0.25), Vector3(-4.0 + i * 0.4, 2.0, s.position.y + 0.2), 0.015, OAK, "wood")
	for i in 3: f.lathe("cloth", T(-4.0 + i * 0.4, 1.9, s.position.y + 0.3) * Transform3D(Basis(Vector3.RIGHT, 0.4), Vector3.ZERO), [[0.2, 0.0], [0.18, 0.02], [0.08, -0.35]], Color(0.85, 0.86, 0.80), 12)
	f.b("gloss", Vector3(11.0, 0.06, -3.0), Vector3(0.8, 0.12, 0.7), Color(0.25, 0.45, 0.60))
	look(-9.0, 1.2, s.position.y + 0.9, "Look along the shelf", ["Papaya, papaya, papaya, and a hard hat with a dent in it the exact shape of a beak.", "A clipboard: WHO BIT WHOM. It's mostly one name."])


func _av_health() -> void:
	table(-3.6, 0, 0, 1.8, 0.8, 0.92, STEEL, STEEL)
	f.lathe("bulb", T(-3.6, 2.0, 0), [[0.0, 0.0], [0.16, 0.02], [0.14, 0.08]], Color(1, 1, 0.95), 14)
	rod(Vector3(-3.6, 2.08, 0), Vector3(-3.6, H, 0), 0.02, STEEL)
	counter(-4.0, -3.5, 0, 6.0, 0.65, 0.92, Color(0.75, 0.80, 0.78))
	cabinet(-7.1, 2.6, PI / 2, 0.8, 1.9, Color(0.90, 0.91, 0.90), 2)
	f.lathe("metal", T(-5.4, 0.94, -3.5), [[0.12, 0.0], [0.03, 0.05], [0.03, 0.3], [0.09, 0.32]], STEEL, 10)
	for i in 6: f.lathe("metal", T(-2.6 + i * 0.12, 0.94, -3.4), [[0.012 + i * 0.006, 0.0], [0.012 + i * 0.006, 0.02]], GOODS[i], 10)
	for i in 4: f.b("cloth", Vector3(-0.7, 0.96 + i * 0.06, -3.5), Vector3(0.4, 0.06, 0.3), [Color(0.85, 0.85, 0.80), Color(0.60, 0.72, 0.80)][i % 2])
	look(-5.4, 1.3, -3.2, "Look at the scale", ["A scale with a perch instead of a plate. You weigh your finger. Your finger is a finch.", "A chart: HOW HEAVY IS MY PATIENT. It goes from NICKEL to TODDLER."])
	look(-2.6, 1.1, -3.1, "Look at the leg bands", ["Leg bands in every size, from drinking straw to napkin ring. Every bird here has a number and, on a different list, a name.", "One tiny band is still open. You hope they're all right, whoever they are."])
	for i in 4:
		var x := 1.4 + i * 1.6
		for s in [-0.75, 0.75]: b.quad("wire", Vector3(x + s, 2.3, -3.8), Vector3(x + s, 2.3, -0.6), Vector3(x + s, 0, -0.6), Vector3(x + s, 0, -3.8), Color.WHITE, Vector2(28, 20))
		b.quad("wire", Vector3(x - 0.75, 2.3, -0.6), Vector3(x + 0.75, 2.3, -0.6), Vector3(x + 0.75, 0, -0.6), Vector3(x - 0.75, 0, -0.6), Color.WHITE, Vector2(13, 20))
		f.tube("wood", Vector3(x - 0.7, 1.3, -2.0), Vector3(x + 0.7, 1.3, -2.0), 0.025, 0.025, OAK, 7)
		if i % 2: f.b("cloth", Vector3(x, 1.4, -0.57), Vector3(1.5, 1.8, 0.02), Color(0.80, 0.80, 0.76))
	hard(Vector3(3.8, 1.2, -2.2), Vector3(6.4, 2.4, 3.2))
	f.b("gloss", Vector3(0.7, 0.05, 0.0), Vector3(0.8, 0.1, 0.7), Color(0.25, 0.45, 0.60))
	look(3.0, 1.2, -0.2, "Peek behind the sheet", ["Dark. A rustle. One yellow eye, and then, politely, no eye.", "The card says NEW ARRIVAL. THIRTY DAYS QUIET. You could use thirty days quiet."], 1.8)
	person("jogger", "stand2", -3.6, 1.1, PI, "Bird doctor").alias_look = "the woman in the lab coat pocketing a sunflower seed"


func _av_store() -> void:
	for i in 3:
		for k in 5: sack(-6.4 + i * 1.1, -2.6, PI / 2, [Color(0.82, 0.78, 0.62), Color(0.70, 0.60, 0.42), Color(0.55, 0.62, 0.48)][i], k * 0.17)
	hard(Vector3(-5.3, 0.5, -2.6), Vector3(3.2, 1.0, 0.9))
	for i in 6:
		f.b("cloth", Vector3(-1.4 + (i % 3) * 1.05, 0.24 + 0.48 * (i / 3), -2.8), Vector3(1.0, 0.46, 0.6), Color(0.82, 0.70, 0.36))
		f.b("cloth", Vector3(-1.4 + (i % 3) * 1.05, 0.24 + 0.48 * (i / 3), -2.8), Vector3(0.02, 0.475, 0.615), Color(0.65, 0.35, 0.15))
	hard(Vector3(-0.4, 0.5, -2.8), Vector3(3.2, 1.0, 0.6))
	for q in [["SEALS\nFED DAILY", -5.0, Color(0.16, 0.36, 0.55)], ["MONKEY\nISLAND", -2.6, Color(0.55, 0.30, 0.14)], ["DEER →", -0.2, Color(0.20, 0.38, 0.24)]]:
		f.box("paint", T(q[1], 0.75, 3.35) * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3.ZERO), Vector3(1.7, 1.2, 0.04), q[2])
		Town.letters(self, q[0], Vector3(q[1], 0.8, 3.30), PI, 0.2, Color(0.96, 0.90, 0.70), 16, "shrikhand-400")
	# props from the bird show
	f.lathe("paint", T(3.4, 0.9, 2.6) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[0.55, 0.0], [0.6, 0.03], [0.55, 0.06]], Color(0.85, 0.15, 0.12), 22)
	f.b("paint", Vector3(4.8, 0.45, 2.8), Vector3(1.0, 0.9, 0.7), Color(0.95, 0.78, 0.15))
	Town.letters(self, "APPLAUSE", Vector3(4.8, 0.6, 2.44), PI, 0.15, Color(0.6, 0.1, 0.1), 14, "shrikhand-400")
	shelf(6.6, -3.4, 0, 2.0, 2.0, 0.4, "box", 4)
	look(-2.6, 1.0, 2.8, "Look at the old signs", ["SEALS. MONKEYS. DEER. A whole zoo, stacked against a wall, still pointing at itself.", "On the back of MONKEY ISLAND, in grease pencil: THEY KNOW HOW TO SWIM. DO NOT TELL THE BOARD."], 2.2)
	look(4.8, 0.9, 2.2, "Press the applause sign", ["It lights up. There's nobody here. You clap a little, to be nice."])


func _av_shed() -> void:
	for i in 5:
		f.tube("metal", Vector3(-8.4 + i * 0.75, 0, -3.6), Vector3(-8.4 + i * 0.75, 1.5, -3.6), 0.3, 0.3, Color(0.62, 0.64, 0.63), 14)
		f.lathe("paint", T(-8.4 + i * 0.75, 1.501, -3.6), [[0.12, 0.0], [0.0, 0.001]], DARK, 10)
	hard(Vector3(-6.9, 0.75, -3.6), Vector3(3.8, 1.5, 0.7))
	drum(-2.6, -3.7, Color(0.20, 0.45, 0.30), 1.3, 0.16); drum(-2.2, -3.7, Color(0.65, 0.20, 0.15), 1.3, 0.16)
	for i in 2:
		var o := Vector3(0.6 + i * 1.6, 0, 3.0)
		f.b("metal", o + Vector3(0, 0.55, 0), Vector3(0.7, 0.28, 0.95), Color(0.24, 0.42, 0.30))
		f.tube("cloth", o + Vector3(-0.05, 0.2, -0.6), o + Vector3(0.05, 0.2, -0.6), 0.2, 0.2, DARK, 14)
		for s in [-0.28, 0.28]: rod(o + Vector3(s, 0.4, -0.4), o + Vector3(s, 0.75, 1.1), 0.02, OAK, "wood")
		hard(o + Vector3(0, 0.5, 0.2), Vector3(0.7, 0.9, 1.7))
	for i in 12: f.tube("wood", Vector3(4.0 + rng.randf() * 3.0, 0.1 + 0.07 * i, -3.9), Vector3(4.0 + rng.randf() * 4.5, 0.1 + 0.07 * i, -3.2), 0.05, 0.035, Color(0.44, 0.33, 0.23) * rng.randf_range(0.8, 1.2), 7)
	hard(Vector3(6.0, 0.45, -3.6), Vector3(4.6, 0.9, 0.9))
	hooks(-6.0, 1.9, 4.12, PI, 3.2, 4, [Color(0.28, 0.36, 0.26), Color(0.40, 0.36, 0.24)], 1.3)
	# a tin trunk with a very serious lock
	f.b("metal", Vector3(-3.6, 0.30, 0.6), Vector3(1.15, 0.52, 0.62), Color(0.24, 0.33, 0.30))
	f.b("metal", Vector3(-3.6, 0.59, 0.6), Vector3(1.19, 0.08, 0.66), Color(0.27, 0.37, 0.33))
	for s in [-0.42, 0.42]: f.b("metal", Vector3(-3.6 + s, 0.34, 0.6), Vector3(0.05, 0.62, 0.68), Color(0.52, 0.42, 0.24))
	f.b("gloss", Vector3(-3.6, 0.44, 0.94), Vector3(0.16, 0.18, 0.06), Color(0.78, 0.58, 0.20))
	hard(Vector3(-3.6, 0.32, 0.6), Vector3(1.2, 0.64, 0.68))
	Game.add_interact(self, basis * Vector3(-3.6, 0.8, 0.8), 1.9, func() -> String: return LongSunday.me.trunk_label(), func(): LongSunday.me.trunk())
	look(-6.0, 1.3, 3.6, "Try on the waders", ["One leg in. There's something in the other leg. You take your leg out.", "It's a frog. The frog was here first."], 1.9)
	look(6.0, 1.0, -2.9, "Look at the branches", ["Perches, sorted by foot. BIG FOOT. LITTLE FOOT. SWINGY.", "One has been chewed to a point. Somebody's planning something."], 2.0)
