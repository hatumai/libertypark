class_name Town
extends Node3D
## The blocks around the park as they were laid out in 2000: real streets, footprints and street
## trees from the map, with made-up houses and shop names standing on them.

const NS := {"400 East": -484.5, "500 East": -242.5, "700 East": 230.0, "800 East": 481.0}
const EW := {"800 South": -712.0, "900 South": -472.0, "1300 South": 433.0}
## Half the curb to curb width of each main street.
const HALF := {"400 East": 7.0, "500 East": 7.0, "700 East": 13.5, "800 East": 5.5, "800 South": 8.5, "900 South": 8.5, "1300 South": 7.5}
const TILE := 106.0
const FAR := [190.0, 330.0, 560.0]        # how far the houses keep their porches and windows
const TRIM := Color(0.90, 0.88, 0.82)
const GLASS := Color(0.10, 0.13, 0.15)
const FOUND := Color(0.52, 0.45, 0.39)
## Brick, stucco, siding. The survey of these blocks counts about half brick, the rest siding.
const WALLS := {
	"brick": [Color(0.47, 0.26, 0.20), Color(0.38, 0.20, 0.165), Color(0.53, 0.33, 0.25), Color(0.66, 0.52, 0.38), Color(0.45, 0.30, 0.24)],
	"siding": [Color(0.86, 0.85, 0.80), Color(0.62, 0.70, 0.74), Color(0.80, 0.74, 0.58), Color(0.58, 0.66, 0.54), Color(0.74, 0.62, 0.56)],
}
const ROOFS := [Color(0.27, 0.26, 0.26), Color(0.36, 0.28, 0.23), Color(0.30, 0.32, 0.29), Color(0.42, 0.38, 0.33), Color(0.22, 0.22, 0.24)]
## Drawn size of each kind of house: across the front, front to back. Each is stretched to its real footprint.
const SIZE := {"bungalow": Vector2(9, 14), "prairie": Vector2(10, 13), "cottage": Vector2(10, 11), "minimal": Vector2(11, 9), "victorian": Vector2(8.5, 13), "garage": Vector2(5.5, 6.5)}

var rng := RandomNumberGenerator.new()
var _hi := {}
var _lo := {}
var _tiles_hi: Array[GeometryInstance3D] = []
var _tiles_lo: Array[GeometryInstance3D] = []
var _small: Array[GeometryInstance3D] = []


func build() -> void:
	rng.seed = 801
	_houses()
	_curbs()
	_markings()
	_poles()
	_signs()
	_diamond()
	set_quality(Game.quality)


func set_quality(q: int) -> void:
	for t in _tiles_hi: t.visibility_range_end = FAR[q]
	for t in _tiles_lo: t.visibility_range_begin = FAR[q]
	for t in _small: t.visibility_range_end = [90.0, 150.0, 240.0][q]


# ---------------------------------------------------------------- houses

func _houses() -> void:
	var tiles := {}
	for r in Game.town.buildings:
		tiles.get_or_add(Vector2i(floori(r[0] / TILE), floori(r[1] / TILE)), []).append(r)
	for k in tiles:
		var mid := Vector3((k.x + 0.5) * TILE, 0, (k.y + 0.5) * TILE)
		mid.y = Game.h(mid.x, mid.z)
		var hi := {}
		var lo := {}
		var b := MB.new()
		var body := StaticBody3D.new()
		add_child(body)
		for r in tiles[k]:
			var xf := Transform3D(Basis(Vector3.UP, r[4]), Vector3(r[0], r[8], r[1]) - mid)
			var kind: String = r[6]
			var high := 4.5
			if SIZE.has(kind):
				var s: Vector2 = SIZE[kind]
				var sc := Vector3(r[2] / s.x, 1.0, r[3] / s.y)
				var m := _model(kind, int(r[7]) % 10)
				_add(hi, m[0], xf * Transform3D(Basis().scaled(sc), Vector3.ZERO))
				_add(lo, m[1], xf * Transform3D(Basis().scaled(sc), Vector3.ZERO))
				if kind == "victorian": high = 7.0
			else:
				high = _big(b, r, xf)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(r[2], high, r[3])
			cs.shape = bs
			cs.transform = Transform3D(Basis(Vector3.UP, r[4]), Vector3(r[0], r[8] + high * 0.5 - 0.3, r[1]))
			body.add_child(cs)
		if hi.size(): _tiles_hi.append(_commit(hi, mid, true))
		if lo.size(): _tiles_lo.append(_commit(lo, mid, false))
		if b.st.size(): b.node(self, mid)
	# past the last street, plain shapes are enough
	var out := {}
	for r in Game.town.far:
		var kind: String = r[6] if SIZE.has(r[6]) else "minimal"
		var s: Vector2 = SIZE[kind]
		_add(out, _model(kind, int(r[7]) % 10)[1], Transform3D(Basis(Vector3.UP, r[4]) * Basis().scaled(Vector3(r[2] / s.x, 1.0 if SIZE.has(r[6]) else 1.8, r[3] / s.y)), Vector3(r[0], r[8], r[1])))
	_commit(out, Vector3.ZERO, false)


func _add(to: Dictionary, m: ArrayMesh, xf: Transform3D) -> void:
	for i in m.get_surface_count():
		var mat := m.surface_get_material(i)
		if not to.has(mat):
			to[mat] = SurfaceTool.new()
			to[mat].begin(Mesh.PRIMITIVE_TRIANGLES)
		to[mat].append_from(m, i, xf)


func _commit(st: Dictionary, at: Vector3, shadow: bool) -> MeshInstance3D:
	var m := ArrayMesh.new()
	for mat in st:
		m = st[mat].commit(m)
		m.surface_set_material(m.get_surface_count() - 1, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = at
	if not shadow: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## [close up, from afar]
func _model(kind: String, v: int) -> Array:
	var key := "%s%d" % [kind, v]
	if not _hi.has(key):
		var brick := v % 2 == 0 or kind == "prairie"
		var wall: Color = WALLS["brick" if brick else "siding"][v / 2]
		var mat := "stone" if brick else "paint"
		var roof: Color = ROOFS[(v * 3) % 5]
		var b := MB.new()
		var f := MB.new()
		call("_" + kind, b, f, wall, mat, roof, v)
		_hi[key] = b.mesh()
		_lo[key] = f.mesh()
	return [_hi[key], _lo[key]]


static func T(x: float, y: float, z: float, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))


## Window on a wall that faces `yaw`.
func _win(b: MB, x: float, y: float, z: float, w: float, h: float, yaw := 0.0) -> void:
	var t := T(x, y, z, yaw)
	b.box("paint", t, Vector3(w + 0.2, h + 0.2, 0.08), TRIM)
	b.box("gloss", t * T(0, 0, 0.03), Vector3(w, h, 0.05), GLASS)
	b.box("paint", t * T(0, 0, 0.055), Vector3(w, 0.05, 0.03), TRIM)
	if w > 1.3: b.box("paint", t * T(0, 0, 0.055), Vector3(0.05, h, 0.03), TRIM)


func _door(b: MB, x: float, y: float, z: float, col: Color) -> void:
	b.b("paint", Vector3(x, y + 1.05, z), Vector3(1.2, 2.2, 0.08), TRIM)
	b.b("wood", Vector3(x, y + 1.0, z + 0.03), Vector3(0.95, 2.0, 0.06), col)
	b.b("metal", Vector3(x + 0.36, y + 0.95, z + 0.09), Vector3(0.05, 0.05, 0.05), Color(0.7, 0.6, 0.3))


## Roof with the ridge running front to back (`along` = true) or side to side. `clip` cuts the gable tips off.
func _roof(b: MB, c: Vector3, w: float, d: float, rise: float, over: float, col: Color, wall: Color, mat: String, along: bool, clip := 0.0) -> void:
	var yaw := 0.0 if along else PI / 2
	var span := w if along else d
	var run := d if along else w
	var t := T(c.x, c.y, c.z, yaw)
	var hw := span * 0.5 + over
	var hd := run * 0.5 + over
	var drop := over * rise / (span * 0.5)
	for q in [[1.0, 0.0], [-1.0, 0.12]]:   # top and a thin underside
		for s in [-1.0, 1.0]:
			var a := t * Vector3(0, rise - q[1], -hd + clip * rise)
			var e := t * Vector3(0, rise - q[1], hd - clip * rise)
			var g := t * Vector3(s * hw, -drop - q[1], hd)
			var i := t * Vector3(s * hw, -drop - q[1], -hd)
			if s * q[0] > 0: b.quad("wood", a, i, g, e, col if q[0] > 0 else TRIM * 0.8)
			else: b.quad("wood", e, g, i, a, col if q[0] > 0 else TRIM * 0.8)
	for s in [-1.0, 1.0]:
		var z: float = s * run * 0.5
		var a := t * Vector3(-span * 0.5, 0, z)
		var e := t * Vector3(span * 0.5, 0, z)
		var top := t * Vector3(0, rise, z)
		if clip > 0.0:
			var k := 1.0 - clip
			var l := t * Vector3(-span * 0.5 * clip, rise * k, z)
			var r := t * Vector3(span * 0.5 * clip, rise * k, z)
			if s > 0: b.quad(mat, l, r, e, a, wall)
			else: b.quad(mat, r, l, a, e, wall)
			var tip := t * Vector3(0, rise, s * (hd - clip * rise))
			var l2 := t * Vector3(-span * 0.5 * clip - 0.1, rise * k - 0.05, s * hd)
			var r2 := t * Vector3(span * 0.5 * clip + 0.1, rise * k - 0.05, s * hd)
			if s > 0: b.tri("wood", tip, r2, l2, col)
			else: b.tri("wood", tip, l2, r2, col)
		elif s > 0: b.tri(mat, a, top, e, wall)
		else: b.tri(mat, e, top, a, wall)
		# barge boards
		for q in [-1.0, 1.0]:
			var p0 := t * Vector3(q * hw, -drop - 0.06, s * hd)
			var p1 := t * Vector3(0, rise - 0.06, s * hd)
			if clip == 0.0: b.tube("paint", p0, p1, 0.07, 0.07, TRIM, 4, false)


func _hip(b: MB, c: Vector3, w: float, d: float, rise: float, over: float, col: Color) -> void:
	var hw := w * 0.5 + over
	var hd := d * 0.5 + over
	var r := maxf(0.0, hd - hw)
	var rx := maxf(0.0, hw - hd)
	var a := c + Vector3(-hw, 0, -hd)
	var e := c + Vector3(hw, 0, -hd)
	var f := c + Vector3(hw, 0, hd)
	var g := c + Vector3(-hw, 0, hd)
	var p := c + Vector3(-rx, rise, -r)
	var q := c + Vector3(rx, rise, r)
	if rx > 0.0:
		b.quad("wood", p, q, f, g, col)
		b.quad("wood", q, p, a, e, col)
		b.tri("wood", q, e, f, col)
		b.tri("wood", p, g, a, col)
	else:
		b.quad("wood", p, e, f, q, col)
		b.quad("wood", q, g, a, p, col)
		b.tri("wood", q, f, g, col)
		b.tri("wood", p, a, e, col)
	b.b("paint", c + Vector3(0, -0.06, 0), Vector3(hw * 2, 0.12, hd * 2), TRIM * 0.92)


func _chimney(b: MB, x: float, z: float, y: float, col: Color) -> void:
	b.b("stone", Vector3(x, y * 0.5, z), Vector3(0.75, y, 0.55), col)
	b.b("stone", Vector3(x, y + 0.05, z), Vector3(0.9, 0.14, 0.7), col * 0.8)


func _steps(b: MB, x: float, z: float, top: float) -> void:
	for i in 3: b.b("stone", Vector3(x, top - 0.14 * (i + 1) - 0.3, z + 0.16 + 0.3 * i), Vector3(1.7, 0.6, 0.34), Color(0.62, 0.60, 0.56))


## Low, wide, a deep porch across the front. The most common house here.
func _bungalow(b: MB, f: MB, wall: Color, mat: String, roof: Color, v: int) -> void:
	var y := 0.55
	var body_z := -1.2
	b.b("stone", Vector3(0, y * 0.5 - 0.5, 0), Vector3(9.05, y + 1.0, 14.0), FOUND)
	b.b(mat, Vector3(0, y + 1.4, body_z), Vector3(9, 2.8, 11.6), wall)
	_roof(b, Vector3(0, y + 2.8, body_z), 9, 11.6, 2.3, 0.7, roof, wall if v % 3 else TRIM * 0.95, mat, true, 0.0 if v % 5 else 0.28)
	# porch
	_roof(b, Vector3(-1.0 if v % 4 == 1 else 0.0, y + 2.5, 5.2), 7.0 if v % 4 == 1 else 8.4, 3.4, 1.45, 0.45, roof, TRIM if v % 3 else wall, "paint" if v % 3 else mat, true)
	for x in [-3.7, 3.7] if v % 4 != 1 else [-4.0, 2.0]:
		b.b(mat, Vector3(x, y + 0.55, 6.5), Vector3(0.75, 1.1, 0.75), wall)
		b.b("stone", Vector3(x, y + 1.13, 6.5), Vector3(0.85, 0.08, 0.85), Color(0.7, 0.68, 0.62))
		b.lathe("paint", T(x, y + 1.15, 6.5) * Transform3D(Basis(Vector3.UP, PI / 4), Vector3.ZERO), [[0.30, 0.0], [0.20, 1.35]], TRIM, 4)
	for x in [-2.6, 2.6]: b.b(mat, Vector3(x, y + 0.35, 6.6), Vector3(1.9, 0.7, 0.28), wall)
	_steps(b, 0.0, 6.95, y)
	_door(b, 0.4, y, 4.62, [Color(0.35, 0.16, 0.10), Color(0.14, 0.26, 0.20), Color(0.16, 0.20, 0.36)][v % 3])
	_win(b, -2.4, y + 1.55, 4.63, 2.2, 1.4)
	_win(b, 2.7, y + 1.6, 4.63, 1.5, 1.3)
	for z in [-4.5, -1.2, 2.2]:
		for s in [-1.0, 1.0]: _win(b, s * 4.53, y + 1.65, z, 1.2, 1.15, s * PI / 2)
	_win(b, 0, y + 1.6, -7.03, 1.3, 1.1, PI)
	_win(b, 0, y + 3.65, 4.64, 0.9, 0.7)
	_chimney(b, 4.75, 0.6, 5.6, Color(0.45, 0.24, 0.19))
	f.b(mat, Vector3(0, 1.4, 0), Vector3(9, 3.9, 14), wall)
	_plain(f, 3.35, 9, 14, 2.3, 0.6, roof, wall, mat, true)
	f.b("gloss", Vector3(0, 1.9, 7.02), Vector3(6.6, 1.5, 0.05), GLASS * 1.5)


## Roof without the trimmings, for the distance.
func _plain(b: MB, y: float, w: float, d: float, rise: float, over: float, col: Color, wall: Color, mat: String, along: bool) -> void:
	var t := T(0, y, 0, 0.0 if along else PI / 2)
	var hw := (w if along else d) * 0.5
	var hd := (d if along else w) * 0.5
	var k := (hw + over) / hw
	var a := t * Vector3(0, rise, -hd - over)
	var e := t * Vector3(0, rise, hd + over)
	b.quad("wood", a, t * Vector3(hw * k, rise - rise * k, -hd - over), t * Vector3(hw * k, rise - rise * k, hd + over), e, col)
	b.quad("wood", e, t * Vector3(-hw * k, rise - rise * k, hd + over), t * Vector3(-hw * k, rise - rise * k, -hd - over), a, col)
	b.tri(mat, t * Vector3(-hw, 0, hd), t * Vector3(0, rise, hd), t * Vector3(hw, 0, hd), wall)
	b.tri(mat, t * Vector3(hw, 0, -hd), t * Vector3(0, rise, -hd), t * Vector3(-hw, 0, -hd), wall)


## Flat eaves, low hipped roof, square piers.
func _prairie(b: MB, f: MB, wall: Color, mat: String, roof: Color, v: int) -> void:
	var y := 0.6
	b.b("stone", Vector3(0, y * 0.5 - 0.5, 0), Vector3(10.05, y + 1.0, 13.0), FOUND)
	b.b(mat, Vector3(0, y + 1.5, -1.1), Vector3(10, 3.0, 10.8), wall)
	_hip(b, Vector3(0, y + 3.05, -1.1), 10, 10.8, 1.7, 0.85, roof)
	b.b("paint", Vector3(0, y + 2.75, 5.3), Vector3(10.6, 0.35, 3.3), TRIM)
	b.b("wood", Vector3(0, y + 2.95, 5.3), Vector3(10.7, 0.06, 3.4), roof)
	for x in [-4.6, -1.5, 1.5, 4.6]: b.b(mat, Vector3(x, y + 1.3, 6.2), Vector3(0.62, 2.6, 0.62), wall)
	for x in [-3.05, 3.05]:
		b.b(mat, Vector3(x, y + 0.4, 6.2), Vector3(2.5, 0.8, 0.25), wall)
		b.b("stone", Vector3(x, y + 0.84, 6.2), Vector3(2.6, 0.08, 0.36), Color(0.72, 0.69, 0.62))
	_steps(b, 0.0, 6.45, y)
	_door(b, 0.0, y, 4.32, Color(0.30, 0.15, 0.09))
	for x in [-3.1, 3.1]: _win(b, x, y + 1.6, 4.33, 2.3, 1.4)
	for z in [-4.6, -1.4, 1.9]:
		for s in [-1.0, 1.0]: _win(b, s * 5.03, y + 1.75, z, 1.5, 1.1, s * PI / 2)
	b.b("stone", Vector3(0, y + 0.85, -1.1), Vector3(10.06, 0.14, 10.86), Color(0.70, 0.66, 0.58))
	_chimney(b, -4.4 if v % 4 else 4.4, -2.0, 5.9, wall)
	f.b(mat, Vector3(0, 1.5, 0), Vector3(10, 4.2, 13), wall)
	_hip(f, Vector3(0, 3.65, 0), 10, 13, 1.7, 0.8, roof)
	f.b("gloss", Vector3(0, 2.0, 6.52), Vector3(7.6, 1.5, 0.05), GLASS * 1.5)


## Steep little front gable over an arched door, clipped main gables.
func _cottage(b: MB, f: MB, wall: Color, mat: String, roof: Color, v: int) -> void:
	var y := 0.5
	b.b("stone", Vector3(0, y * 0.5 - 0.5, 0), Vector3(10.05, y + 1.0, 11), FOUND)
	b.b(mat, Vector3(0, y + 1.4, -0.6), Vector3(10, 2.8, 9.8), wall)
	_roof(b, Vector3(0, y + 2.8, -0.6), 10, 9.8, 3.0, 0.35, roof, wall, mat, false, 0.3 if v % 2 else 0.0)
	var x := -2.2 if v % 4 < 2 else 2.2
	b.b(mat, Vector3(x, y + 1.3, 4.7), Vector3(3.0, 2.6, 1.6), wall)
	_roof(b, Vector3(x, y + 2.6, 3.6), 3.0, 3.8, 2.5, 0.25, roof, wall, mat, true)
	_door(b, x, y, 5.52, Color(0.34, 0.17, 0.10))
	b.lathe("paint", T(x, y + 2.1, 5.50) * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO), [[0.0, 0.05], [0.62, 0.05], [0.62, 0.0]], TRIM, 16)
	_steps(b, x, 5.5, y)
	_win(b, -x * 1.05, y + 1.5, 4.33, 2.8, 1.55)
	for z in [-3.6, 0.4]:
		for s in [-1.0, 1.0]: _win(b, s * 5.03, y + 1.65, z, 1.3, 1.2, s * PI / 2)
	for s in [-1.0, 1.0]: _win(b, s * 5.03, y + 3.7, -0.6, 0.8, 0.9, s * PI / 2)
	_chimney(b, -x * 1.6, 4.5, 5.7, wall * 0.9)
	f.b(mat, Vector3(0, 1.3, 0), Vector3(10, 4.0, 11), wall)
	_plain(f, 3.3, 10, 11, 3.0, 0.3, roof, wall, mat, false)
	f.b("gloss", Vector3(1.5, 1.9, 5.52), Vector3(4.0, 1.4, 0.05), GLASS * 1.5)


## The small plain house of the forties, with metal awnings.
func _minimal(b: MB, f: MB, wall: Color, mat: String, roof: Color, v: int) -> void:
	var y := 0.45
	b.b("stone", Vector3(0, y * 0.5 - 0.5, 0), Vector3(11.05, y + 1.0, 9), FOUND)
	b.b(mat, Vector3(0, y + 1.3, 0), Vector3(11, 2.6, 9), wall)
	if v % 3 == 0: _hip(b, Vector3(0, y + 2.65, 0), 11, 9, 1.9, 0.4, roof)
	else: _roof(b, Vector3(0, y + 2.6, 0), 11, 9, 1.9, 0.35, roof, TRIM if v % 2 else wall, "paint" if v % 2 else mat, false)
	_door(b, 0.4, y, 4.52, [Color(0.55, 0.14, 0.12), Color(0.88, 0.87, 0.82), Color(0.16, 0.30, 0.26)][v % 3])
	b.b("stone", Vector3(0.4, y - 0.35, 5.1), Vector3(2.0, 0.7, 1.3), Color(0.64, 0.62, 0.58))
	_steps(b, 0.4, 5.7, y)
	_win(b, -3.1, y + 1.4, 4.53, 2.4, 1.45)
	_win(b, 3.4, y + 1.55, 4.53, 1.5, 1.15)
	var aw: Color = [Color(0.24, 0.42, 0.34), Color(0.62, 0.22, 0.18), Color(0.78, 0.76, 0.70)][v % 3]
	for q in [[-3.1, 2.8, 2.25], [3.4, 1.9, 2.25], [0.4, 1.9, 2.35]]:
		b.quad("gloss", Vector3(q[0] - q[1] * 0.5, y + q[2] + 0.35, 4.55), Vector3(q[0] + q[1] * 0.5, y + q[2] + 0.35, 4.55), Vector3(q[0] + q[1] * 0.5, y + q[2] - 0.1, 5.35), Vector3(q[0] - q[1] * 0.5, y + q[2] - 0.1, 5.35), aw)
	for z in [-2.4, 1.6]:
		for s in [-1.0, 1.0]: _win(b, s * 5.53, y + 1.5, z, 1.3, 1.1, s * PI / 2)
	b.b("stone", Vector3(3.0, y + 2.9, -1.0), Vector3(0.6, 3.4, 0.6), Color(0.44, 0.24, 0.20))
	f.b(mat, Vector3(0, 1.15, 0), Vector3(11, 3.8, 9), wall)
	_plain(f, 3.05, 11, 9, 1.9, 0.35, roof, wall, mat, false)
	f.b("gloss", Vector3(0, 1.85, 4.52), Vector3(8.0, 1.3, 0.05), GLASS * 1.5)


## Two storeys, from before the streetcar.
func _victorian(b: MB, f: MB, wall: Color, mat: String, roof: Color, v: int) -> void:
	var y := 0.6
	b.b("stone", Vector3(0, y * 0.5 - 0.5, 0), Vector3(8.55, y + 1.0, 13), FOUND)
	b.b(mat, Vector3(0, y + 2.9, -0.9), Vector3(8.5, 5.8, 11.2), wall)
	_roof(b, Vector3(0, y + 5.8, -0.9), 8.5, 11.2, 3.3, 0.45, roof, TRIM if v % 2 else wall, "paint" if v % 2 else mat, true)
	_roof(b, Vector3(0, y + 5.8, -1.6), 9.3, 4.6, 2.4, 0.4, roof, wall, mat, false)
	b.b("paint", Vector3(0, y + 2.75, 5.7), Vector3(8.2, 0.28, 2.3), TRIM)
	b.b("wood", Vector3(0, y + 2.92, 5.7), Vector3(8.4, 0.08, 2.5), roof)
	for x in [-3.8, -1.2, 1.2, 3.8]: b.tube("paint", Vector3(x, y, 6.6), Vector3(x, y + 2.65, 6.6), 0.08, 0.08, TRIM, 8)
	for s in [-1.0, 1.0]:
		b.b("paint", Vector3(s * 2.5, y + 0.8, 6.6), Vector3(2.6, 0.07, 0.07), TRIM)
		for i in 9: b.b("paint", Vector3(s * (1.35 + i * 0.29), y + 0.42, 6.6), Vector3(0.04, 0.75, 0.04), TRIM)
	_steps(b, 0.0, 6.6, y)
	_door(b, -1.6, y, 4.73, Color(0.42, 0.12, 0.12))
	_win(b, 1.8, y + 1.55, 4.73, 1.8, 1.7)
	for x in [-2.1, 2.1]: _win(b, x, y + 4.3, 4.73, 1.1, 1.6)
	_win(b, 0, y + 7.0, 4.76, 0.8, 1.0)
	for z in [-4.4, -0.8, 2.6]:
		for s in [-1.0, 1.0]:
			_win(b, s * 4.28, y + 1.6, z, 1.0, 1.6, s * PI / 2)
			_win(b, s * 4.28, y + 4.3, z, 1.0, 1.5, s * PI / 2)
	_chimney(b, 2.6, -4.2, 10.2, Color(0.46, 0.23, 0.18))
	f.b(mat, Vector3(0, 2.9, 0), Vector3(8.5, 7.0, 13), wall)
	_plain(f, 6.4, 8.5, 13, 3.3, 0.45, roof, wall, mat, true)
	f.b("gloss", Vector3(0, 4.9, 6.52), Vector3(5.2, 1.4, 0.05), GLASS * 1.5)


func _garage(b: MB, f: MB, wall: Color, mat: String, roof: Color, v: int) -> void:
	b.b(mat, Vector3(0, 0.95, 0), Vector3(5.5, 2.9, 6.5), wall)
	_plain(b, 2.4, 5.5, 6.5, 1.3, 0.3, roof, wall, mat, true)
	b.b("paint", Vector3(0, 1.05, 3.27), Vector3(3.6, 2.1, 0.06), TRIM * (0.95 if v % 2 else 0.8))
	for i in 3: b.b("paint", Vector3(0, 0.55 + i * 0.52, 3.31), Vector3(3.5, 0.03, 0.02), TRIM * 0.6)
	f.b(mat, Vector3(0, 0.95, 0), Vector3(5.5, 2.9, 6.5), wall)
	_plain(f, 2.4, 5.5, 6.5, 1.3, 0.3, roof, wall, mat, true)


# ---------------------------------------------------------------- one of a kind

const SHOPS := ["LAUNDROMAT", "VACUUM REPAIR", "NINTH SOUTH GROCERY", "USED RECORDS", "PIANO TUNING", "BARBER", "UPHOLSTERY", "TV & VCR REPAIR", "NOODLE HOUSE", "THRIFT", "COFFEE", "BICYCLES", "SHOE REPAIR", "FABRIC & NOTIONS", "ANTIQUES", "TAX & NOTARY", "CHOCOLATES", "TROPICAL FISH", "SIGN PAINTING", "KEYS MADE"]
var _shop := 0


## Shops, apartments and churches, fitted to their own footprints. Returns the height.
func _big(b: MB, r: Array, xf: Transform3D) -> float:
	var w: float = r[2]
	var d: float = r[3]
	var v: int = r[7]
	var wall: Color = WALLS.brick[v % 5]
	match r[6]:
		"church":
			var hh := 6.0
			b.box("stone", xf * T(0, hh * 0.5 - 0.5, 0), Vector3(w, hh + 1.0, d), wall)
			var rise := minf(w * 0.42, 6.0)
			var m := MB.new()
			_roof(m, Vector3(0, hh, 0), w, d, rise, 0.4, ROOFS[v % 5], wall, "stone", true)
			for s in [-1.0, 1.0]:
				for i in int(d / 4.0): _win(m, s * (w * 0.5 + 0.03), 3.2, -d * 0.5 + 2.4 + i * 4.0, 1.1, 2.8, s * PI / 2)
			_win(m, 0, hh + 0.2, d * 0.5 + 0.04, 2.0, 3.0)
			_door(m, 0, 0.1, d * 0.5 + 0.03, Color(0.36, 0.14, 0.09))
			m.b("stone", Vector3(-w * 0.5 + 1.6, 6.0, d * 0.5 - 1.6), Vector3(3.2, 13.0, 3.2), wall)
			m.lathe("wood", T(-w * 0.5 + 1.6, 12.5, d * 0.5 - 1.6) * Transform3D(Basis(Vector3.UP, PI / 4), Vector3.ZERO), [[2.45, 0.0], [0.0, 5.0]], ROOFS[v % 5], 4)
			_merge(b, m, xf)
			return hh + 2.0
		"flats":
			var floors := clampi(int(r[5] / 2.9), 2, 5)
			var hh := floors * 2.9
			b.box("stone", xf * T(0, hh * 0.5 - 0.4, 0), Vector3(w, hh + 0.8, d), wall)
			b.box("paint", xf * T(0, hh + 0.15, 0), Vector3(w + 0.5, 0.35, d + 0.5), TRIM * 0.9)
			var m := MB.new()
			for f in floors:
				for i in int(w / 3.6):
					var x := (i - (int(w / 3.6) - 1) * 0.5) * 3.6
					for s in [0.0, PI]: _win(m, x, f * 2.9 + 1.6, (d * 0.5 + 0.03) * (1.0 if s == 0.0 else -1.0), 1.7, 1.3, s)
					if i % 2 == 0 and f > 0 and w > 12.0:
						m.b("stone", Vector3(x, f * 2.9, d * 0.5 + 0.65), Vector3(2.8, 0.14, 1.3), Color(0.66, 0.64, 0.60))
						for q in 9: m.b("metal", Vector3(x - 1.36 + q * 0.34, f * 2.9 + 0.5, d * 0.5 + 1.27), Vector3(0.03, 0.95, 0.03), Color(0.15, 0.15, 0.15))
						m.b("metal", Vector3(x, f * 2.9 + 1.0, d * 0.5 + 1.27), Vector3(2.8, 0.05, 0.05), Color(0.15, 0.15, 0.15))
				for i in int(d / 4.0):
					for s in [-1.0, 1.0]: _win(m, s * (w * 0.5 + 0.03), f * 2.9 + 1.6, (i - (int(d / 4.0) - 1) * 0.5) * 4.0, 1.4, 1.2, s * PI / 2)
			_door(m, 0, 0.0, d * 0.5 + 0.10, Color(0.20, 0.22, 0.24))
			_merge(b, m, xf)
			return hh
	var hh := 4.4 if v % 3 else 5.2
	b.box("stone", xf * T(0, hh * 0.5 - 0.4, 0), Vector3(w, hh + 0.8, d), wall)
	b.box("stone", xf * T(0, hh + 0.05, 0), Vector3(w + 0.16, 0.22, d + 0.16), Color(0.70, 0.66, 0.58))
	var m := MB.new()
	var bays := maxi(1, int(w / 4.4))
	for i in bays:
		var x := (i - (bays - 1) * 0.5) * (w / bays)
		var ww := w / bays - 0.9
		m.b("paint", Vector3(x, 1.45, d * 0.5 + 0.02), Vector3(ww, 2.5, 0.10), Color(0.24, 0.25, 0.26))
		m.b("gloss", Vector3(x, 1.55, d * 0.5 + 0.06), Vector3(ww - 0.2, 2.1, 0.06), Color(0.13, 0.17, 0.19))
		if i == bays / 2: m.b("gloss", Vector3(x, 1.1, d * 0.5 + 0.10), Vector3(1.05, 2.2, 0.06), Color(0.30, 0.34, 0.35))
	var aw: Color = [Color(0.18, 0.36, 0.28), Color(0.62, 0.16, 0.14), Color(0.17, 0.24, 0.44), Color(0.72, 0.52, 0.18)][v % 4]
	m.quad("cloth", Vector3(-w * 0.46, 3.15, d * 0.5 + 0.05), Vector3(w * 0.46, 3.15, d * 0.5 + 0.05), Vector3(w * 0.46, 2.65, d * 0.5 + 1.3), Vector3(-w * 0.46, 2.65, d * 0.5 + 1.3), aw)
	m.b("cloth", Vector3(0, 2.55, d * 0.5 + 1.3), Vector3(w * 0.92, 0.24, 0.03), aw * 0.9)
	_merge(b, m, xf)
	if w > 5.0 and d > 5.0:
		var at := Vector3(r[0], r[8] + 3.75, r[1]) + Basis(Vector3.UP, r[4]) * Vector3(0, 0, d * 0.5 + 0.05)
		letters(self, SHOPS[_shop % SHOPS.size()], at, r[4], minf(0.55, w / 11.0), Color(0.95, 0.92, 0.82), 110.0)
		_shop += 1
	return hh


func _merge(b: MB, m: MB, xf: Transform3D) -> void:
	for k in m.st: b._s(k).append_from(m.st[k].commit(), 0, xf)


## Painted words. `high` is the height of the letters in metres.
static func letters(parent: Node, text: String, at: Vector3, yaw: float, high: float, col: Color, far := 60.0, font := "barlow-600") -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://assets/fonts/%s.woff2" % font)
	l.font_size = 64
	l.pixel_size = high / 46.0
	l.modulate = col
	l.outline_size = 0
	l.position = at
	l.rotation.y = yaw
	l.visibility_range_end = far
	parent.add_child(l)
	return l


# ---------------------------------------------------------------- the street itself

func _tile(d: Dictionary, x: float, z: float) -> MB:
	return d.get_or_add(Vector2i(floori(x / TILE), floori(z / TILE)), MB.new())


func _curbs() -> void:
	var tiles := {}
	var col := Color(0.60, 0.58, 0.54)
	for c in Game.town.curbs:
		for i in c.size() - 1:
			var a := Vector2(c[i][0], c[i][1])
			var e := Vector2(c[i + 1][0], c[i + 1][1])
			var n := maxi(1, int(a.distance_to(e) / 12.0))
			var b := _tile(tiles, a.x, a.y)
			var o := (e - a).normalized().orthogonal() * 0.08
			for k in n:
				var p := a.lerp(e, float(k) / n)
				var q := a.lerp(e, float(k + 1) / n)
				var y0 := Game.h(p.x, p.y)
				var y1 := Game.h(q.x, q.y)
				var up := 0.13
				b.quad("stone", Vector3(p.x - o.x, y0 + up, p.y - o.y), Vector3(q.x - o.x, y1 + up, q.y - o.y), Vector3(q.x + o.x, y1 + up, q.y + o.y), Vector3(p.x + o.x, y0 + up, p.y + o.y), col)
				for s in [-1.0, 1.0]:
					var g: Vector2 = o * s
					var v := [Vector3(p.x + g.x, y0 + up, p.y + g.y), Vector3(q.x + g.x, y1 + up, q.y + g.y), Vector3(q.x + g.x, y1 - 0.1, q.y + g.y), Vector3(p.x + g.x, y0 - 0.1, p.y + g.y)]
					if s > 0: b.quad("stone", v[0], v[1], v[2], v[3], col)
					else: b.quad("stone", v[1], v[0], v[3], v[2], col)
	for k in tiles: _small.append(tiles[k].node(self, Vector3.ZERO, false, 0.0, false))


## Where the main streets run. Points from north to south or west to east.
static func street(n: String) -> Array[Vector2]:
	if n == "700 East S": return [Vector2(231, -900), Vector2(232, -500), Vector2(226, -455), Vector2(222.4, -414), Vector2(223, 66), Vector2(222.2, 418), Vector2(222, 860)]
	if n == "700 East N": return [Vector2(248, -900), Vector2(247.6, -520), Vector2(244, -472), Vector2(239, -427), Vector2(237, -388), Vector2(237, 421), Vector2(236, 860)]
	if n == "600 East N": return [Vector2(-1.5, -900), Vector2(-1.8, -480)]
	if n == "600 East S": return [Vector2(-1.5, 442), Vector2(-2, 860)]
	if NS.has(n): return [Vector2(NS[n], -900), Vector2(NS[n], 860)]
	return [Vector2(-700, EW[n]), Vector2(700, EW[n])]


func _stripe(tiles: Dictionary, path: Array[Vector2], off: float, col: Color, dash := 0.0, gap := 0.0, wide := 0.11) -> void:
	for i in path.size() - 1:
		var a := path[i]
		var e := path[i + 1]
		var dir := (e - a).normalized()
		var side := Vector2(-dir.y, dir.x)
		var len_ := a.distance_to(e)
		var s := 0.0
		var piece := dash if dash > 0.0 else 10.0
		while s < len_:
			var p := a + dir * s + side * off
			var q := a + dir * minf(s + piece, len_) + side * off
			s += piece + gap
			var m := (p + q) * 0.5
			if absf(m.x) > 527 or m.y < -747 or m.y > 687 or _crossing(m, dir): continue
			_paint(_tile(tiles, m.x, m.y), p, q, wide, col)


func _paint(b: MB, from: Vector2, to: Vector2, wide: float, col: Color) -> void:
	# short pieces, so the paint follows the ground instead of dipping under it
	var o := (to - from).normalized().orthogonal() * wide * 0.5
	var n := maxi(1, ceili(from.distance_to(to) / 2.5))
	for i in n:
		var p := from.lerp(to, float(i) / n)
		var q := from.lerp(to, float(i + 1) / n)
		var y0 := Game.h(p.x, p.y) + 0.025
		var y1 := Game.h(q.x, q.y) + 0.025
		b.quad("paint", Vector3(p.x - o.x, y0, p.y - o.y), Vector3(q.x - o.x, y1, q.y - o.y), Vector3(q.x + o.x, y1, q.y + o.y), Vector3(p.x + o.x, y0, p.y + o.y), col)


## Lines stop short of a crossing.
func _crossing(p: Vector2, dir: Vector2) -> bool:
	for c in Game.town.cross:
		var major: bool = HALF.has(c[0]) and HALF.has(c[1])
		if not major: continue
		var o := p - Vector2(c[2], c[3])
		if absf(dir.y) > 0.5:
			if absf(o.y) < HALF[c[1]] + 5.5 and absf(o.x) < 16.0: return true
		elif absf(o.x) < HALF[c[0]] + 5.5 and absf(o.y) < 10.0: return true
	return false


func _markings() -> void:
	var tiles := {}
	var yel := Color(0.80, 0.58, 0.12)
	var wht := Color(0.82, 0.81, 0.76)
	for n in ["400 East", "500 East", "800 East", "800 South", "900 South", "1300 South"]:
		var p := street(n)
		for o in [-0.14, 0.14]: _stripe(tiles, p, o, yel)
		if n != "800 East":
			for o in [-3.5, 3.5]: _stripe(tiles, p, o, wht, 3.0, 9.0)
	for n in ["700 East S", "700 East N"]:
		for o in [-1.75, 1.75]: _stripe(tiles, street(n), o, wht, 3.0, 9.0)
	for o in [[-5.6, "700 East N"], [5.6, "700 East N"], [5.6, "700 East S"], [-5.6, "700 East S"]]: _stripe(tiles, street(o[1]), o[0], yel if o == [-5.6, "700 East N"] or o == [-5.6, "700 East S"] else wht)
	for c in Game.town.cross:
		if not (HALF.has(c[0]) and HALF.has(c[1])) or absf(c[2]) > 515: continue
		var hx: float = HALF[c[0]]
		var hz: float = HALF[c[1]]
		var o := Vector2(c[2] if c[0] != "700 East" else (239.5 if c[3] < -600 else (236.0 if c[3] < 0 else 229.5)), c[3])
		if c[0] == "700 East" and c[3] < 0: hx += 2.0
		for s in [-1.0, 1.0]:
			var b := _tile(tiles, o.x, o.y)
			# two lines across each arm, a stop bar behind them
			for w in [1.2, 3.6]:
				_paint(b, o + Vector2(-hx, s * (hz + w)), o + Vector2(hx, s * (hz + w)), 0.2, wht)
				_paint(b, o + Vector2(s * (hx + w), -hz), o + Vector2(s * (hx + w), hz), 0.2, wht)
	for k in tiles: _small.append(tiles[k].node(self, Vector3.ZERO, false, 0.0, false))


## Power poles down the middle of the blocks, wires and all, and tall lamps over the main streets.
func _poles() -> void:
	var b := MB.new()
	var tiles := {}
	var grey := Color(0.36, 0.29, 0.23)
	for a in Game.town.alleys:
		var p: Array[Vector2] = []
		for q in a: p.append(Vector2(q[0], q[1]))
		var len_ := 0.0
		for i in p.size() - 1: len_ += p[i].distance_to(p[i + 1])
		if len_ < 70.0 or absf(p[0].x - p[-1].x) > 12.0: continue
		var last := Vector3.INF
		var s := 6.0
		while s < len_:
			var u := s
			var i := 0
			while i < p.size() - 2 and u > p[i].distance_to(p[i + 1]):
				u -= p[i].distance_to(p[i + 1])
				i += 1
			var dir := (p[i + 1] - p[i]).normalized()
			var at := p[i] + dir * u + dir.orthogonal() * 2.3
			s += 36.0
			var o := Game.at(at.x, at.y)
			b = _tile(tiles, at.x, at.y)
			b.tube("wood", o, o + Vector3(0, 9.6, 0), 0.16, 0.11, grey, 7)
			b.b("wood", o + Vector3(0, 9.0, 0), Vector3(2.3, 0.12, 0.10), grey * 0.9)
			if i % 2 == 0: b.tube("metal", o + Vector3(0.3, 7.4, 0), o + Vector3(0.3, 8.3, 0), 0.22, 0.22, Color(0.55, 0.57, 0.58), 9)
			if last != Vector3.INF:
				for w in [-1.05, 0.0, 1.05]:
					var from := last + Vector3(w, 9.1, 0)
					var to := o + Vector3(w, 9.1, 0)
					var prev := from
					for k in range(1, 6):
						var t := k / 5.0
						var q := from.lerp(to, t) - Vector3(0, 4.0 * t * (1.0 - t) * 0.7, 0)
						b.tube("metal", prev, q, 0.012, 0.012, Color(0.08, 0.08, 0.08), 3, false)
						prev = q
			last = o
	for n in HALF:
		var off: float = HALF[n] + 1.0
		var z := -690.0 if NS.has(n) else -470.0
		var i := 0
		while z < (640.0 if NS.has(n) else 480.0):
			var s := 1.0 if i % 2 else -1.0
			var at := Vector2(NS[n] + s * off, z) if NS.has(n) else Vector2(z, EW[n] + s * off)
			if n == "700 East" and z < -390.0: at.x += 9.0 if z < -460 else 5.0
			i += 1
			z += 47.0
			if Game.surface(at.x, at.y) == "asphalt": continue
			var arm := Vector3(-s, 0, 0) if NS.has(n) else Vector3(0, 0, -s)
			var o := Game.at(at.x, at.y)
			b = _tile(tiles, at.x, at.y)
			b.tube("metal", o, o + Vector3(0, 9.0, 0), 0.11, 0.07, Color(0.55, 0.56, 0.56), 8)
			b.tube("metal", o + Vector3(0, 8.9, 0), o + Vector3(0, 9.4, 0) + arm * 2.4, 0.045, 0.04, Color(0.55, 0.56, 0.56), 6)
			b.box("gloss", Transform3D(Basis.looking_at(arm), o + Vector3(0, 9.38, 0) + arm * 2.7), Vector3(0.32, 0.16, 0.75), Color(0.70, 0.70, 0.66))
	for k in tiles: tiles[k].node(self, Vector3.ZERO, false, 300.0, false)


func _signs() -> void:
	var tiles := {}
	var green := Color(0.02, 0.27, 0.15)
	for c in Game.town.cross:
		var p := Vector2(c[2], c[3])
		if not Game.EDGE.grow(8).has_point(p): continue
		var major: bool = HALF.has(c[0]) and HALF.has(c[1])
		var hx: float = HALF.get(c[0], 5.5 if c[0] == "600 East" else 4.5)
		var hz: float = HALF.get(c[1], 4.5)
		# corner posts: southeast and northwest
		for s in ([1.0, -1.0] if major else [1.0]):
			var at: Vector2 = p + Vector2(hx + 1.5, hz + 1.5) * s
			for tries in 8:
				if Game.surface(at.x, at.y) != "asphalt": break
				at += Vector2(0.6, 0.6) * s
			var o := Game.at(at.x, at.y)
			var b := _tile(tiles, at.x, at.y)
			b.tube("metal", o, o + Vector3(0, 3.1, 0), 0.035, 0.035, Color(0.5, 0.52, 0.52), 6)
			for q in [[c[1], 0.0, 3.0], [c[0], PI / 2, 2.72]]:
				var w: float = 0.24 + 0.115 * String(q[0]).length()
				b.box("paint", T(0, q[2], 0, q[1]).translated(o), Vector3(w, 0.24, 0.02), green)
				for f in [0.0, PI]:
					letters(self, String(q[0]).to_upper(), o + Vector3(0, q[2], 0) + Basis(Vector3.UP, q[1] + f) * Vector3(0, 0, 0.014), q[1] + f, 0.13, Color(0.93, 0.93, 0.90), 45.0)
			if not major:
				# the smaller street has the stop sign
				var ns: bool = HALF.has(c[1]) and not HALF.has(c[0]) or c[0] == "600 East"
				var sp := p + (Vector2(-(hx + 1.2), -(hz + 3.4)) if ns else Vector2(hx + 3.4, -(hz + 1.2)))
				if Game.surface(sp.x, sp.y) == "asphalt" or Game.in_park(sp.x, sp.y): continue
				var so := Game.at(sp.x, sp.y)
				b.tube("metal", so, so + Vector3(0, 2.5, 0), 0.03, 0.03, Color(0.5, 0.52, 0.52), 6)
				var yaw := PI if ns else PI / 2
				b.lathe("paint", T(0, 2.2, 0, yaw).translated(so) * Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, PI / 8), Vector3.ZERO), [[0.0, 0.0], [0.40, 0.0], [0.40, 0.055], [0.0, 0.055]], Color(0.68, 0.05, 0.06), 8)
				letters(self, "STOP", so + Vector3(0, 2.2, 0) + Basis(Vector3.UP, yaw) * Vector3(0, 0, 0.07), yaw, 0.22, Color(0.95, 0.94, 0.92), 60.0)
	for k in tiles: _small.append(tiles[k].node(self))


## The ball fields southeast of the park have been there since the thirties.
func _diamond() -> void:
	var b := MB.new()
	var dirt := Color(0.55, 0.38, 0.24)
	var wht := Color(0.92, 0.91, 0.87)
	for q in FIELDS:
		var o: Vector2 = q[0]
		var yaw: float = q[1]
		var at: Callable = func(x: float, z: float, up := 0.02) -> Vector3:
			var v := Vector2(x, z).rotated(-yaw)
			return Game.at(o.x + v.x, o.y + v.y, up)
		# infield skin as a fan that follows the ground, grass square left in the middle
		for i in 10:
			for r in 6:
				var a0 := PI * 0.25 + PI * 0.5 * i / 10.0
				var a1 := PI * 0.25 + PI * 0.5 * (i + 1) / 10.0
				var r0 := 29.0 * r / 6.0
				var r1 := 29.0 * (r + 1) / 6.0
				b.quad("cloth", at.call(cos(a0) * r1, -sin(a0) * r1), at.call(cos(a1) * r1, -sin(a1) * r1) , at.call(cos(a1) * r0, -sin(a1) * r0), at.call(cos(a0) * r0, -sin(a0) * r0), dirt)
		for g in [[13.0, -13.0], [0.0, -26.0], [-13.0, -13.0], [0.0, 0.0]]: b.b("cloth", at.call(g[0], g[1], 0.05), Vector3(0.4, 0.08, 0.4), wht, yaw + PI / 4)
		for s in [-1.0, 1.0]:
			for k in 11:
				var p0: Vector3 = at.call(s * k * 4.0, -k * 4.0, 0.035)
				var p1: Vector3 = at.call(s * (k + 1) * 4.0, -(k + 1) * 4.0, 0.035)
				_paint(b, Vector2(p0.x, p0.z), Vector2(p1.x, p1.z), 0.1, wht)
			# team benches
			var bp: Vector3 = at.call(s * 12.5, -4.5, 0.42)
			b.b("wood", bp, Vector3(5.0, 0.06, 0.35), Color(0.35, 0.42, 0.36), yaw + s * PI / 4)
			for k in [-2.0, 2.0]: b.b("metal", bp + Basis(Vector3.UP, yaw + s * PI / 4) * Vector3(k, -0.22, 0), Vector3(0.08, 0.42, 0.3), Color(0.4, 0.4, 0.4))
		# backstop
		for i in 7:
			var a := PI + PI * (0.12 + 0.76 * i / 6.0)
			var p: Vector3 = at.call(cos(a) * 6.5, -sin(a) * 6.5, 0.0)
			b.tube("metal", p, p + Vector3(0, 5.0, 0), 0.05, 0.05, Color(0.45, 0.47, 0.47), 6)
			if i < 6:
				var a2 := PI + PI * (0.12 + 0.76 * (i + 1) / 6.0)
				var e: Vector3 = at.call(cos(a2) * 6.5, -sin(a2) * 6.5, 0.0)
				var l := p.distance_to(e)
				b.quad("wire", p + Vector3(0, 5, 0), e + Vector3(0, 5, 0), e, p, Color.WHITE, Vector2(l * 4.0, 20.0))
				b.tube("metal", p + Vector3(0, 5, 0), e + Vector3(0, 5, 0), 0.03, 0.03, Color(0.45, 0.47, 0.47), 5)
	b.node(self, Vector3.ZERO, false, 420.0, false)
	letters(self, "BALL FIELDS", Game.at(262, 552, 1.5), -PI / 2, 0.3, Color(0.93, 0.9, 0.8), 70)


## [home plate, which way the batter faces]
const FIELDS := [[Vector2(284, 582), -PI / 4], [Vector2(283, 463), -PI * 0.75], [Vector2(440, 475), PI * 0.75]]
