class_name MB
extends RefCounted
## Tiny mesh builder. Batches primitives by material key, so a whole area is a handful of draws.

const MATS := {
	"paint": {"rough": 0.74, "metal": 0.0, "grain": 0.10, "det": "paint", "scale": 0.8, "bump": 0.55, "rough_var": 0.35},
	"wood": {"rough": 0.80, "metal": 0.0, "grain": 0.30, "det": "wood", "scale": 1.1, "bump": 0.42, "rough_var": 0.45},
	"stone": {"rough": 0.88, "metal": 0.0, "grain": 0.28, "det": "stone", "scale": 0.7, "bump": 0.55, "rough_var": 0.35, "brick": 1.0},
	"metal": {"rough": 0.38, "metal": 0.75, "grain": 0.08, "det": "paint", "scale": 1.6, "bump": 0.25, "rough_var": 0.55, "rim": 0.0},
	"gloss": {"rough": 0.22, "metal": 0.0, "grain": 0.03, "det": "paint", "scale": 0.9, "bump": 0.10, "rough_var": 0.22, "rim": 0.2},
	"cloth": {"rough": 1.0, "metal": 0.0, "grain": 0.12, "det": "cloth", "scale": 3.0, "bump": 0.40, "rough_var": 0.2, "rim": 0.35},
}
static var _cache := {}
var st := {}


static func mat(key: String) -> Material:
	if _cache.has(key):
		return _cache[key]
	var m: Material
	if key == "glass":
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.62, 0.74, 0.76, 0.34)
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.roughness = 0.08
		g.metallic = 0.3
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		m = g
	elif key == "wire":
		var g := StandardMaterial3D.new()
		g.albedo_texture = _wire_tex()
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		g.alpha_scissor_threshold = 0.3
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		g.roughness = 0.6
		g.metallic = 0.4
		m = g
	elif key == "net":
		# fine dark mesh for bird cages, thin enough to look through
		var g := StandardMaterial3D.new()
		g.albedo_texture = _net_tex()
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		g.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		g.roughness = 0.8
		m = g
	elif key == "bulb":
		var g := StandardMaterial3D.new()
		g.vertex_color_use_as_albedo = true
		g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m = g
	else:
		var s := ShaderMaterial.new()
		s.shader = load("res://shaders/prop.gdshader")
		s.set_shader_parameter("noise_tex", load("res://assets/tex/noise.png"))
		s.set_shader_parameter("mask_a", load("res://assets/data/mask_a.png"))
		s.set_shader_parameter("map_rect", Vector4(Game.gx0, Game.gz0, (Game.gnx - 1) * Game.gstep, (Game.gnz - 1) * Game.gstep))
		for k in MATS[key]:
			s.set_shader_parameter(k, MATS[key][k] if k != "det" else load("res://assets/tex/d_%s.png" % MATS[key][k]))
		m = s
	_cache[key] = m
	return m


static func _net_tex() -> Texture2D:
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	im.fill(Color(0.13, 0.16, 0.14, 0))
	for i in 64:
		for w in 2:
			im.set_pixel(i, (i + w) % 64, Color(0.13, 0.16, 0.14, 0.8))
			im.set_pixel(i, (63 - i + w) % 64, Color(0.13, 0.16, 0.14, 0.8))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


static func _wire_tex() -> Texture2D:
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	im.fill(Color(0.62, 0.64, 0.63, 0))
	for i in 64:
		for w in 5:
			im.set_pixel(i, (i + w) % 64, Color(0.62, 0.64, 0.63))
			im.set_pixel(i, (63 - i + w) % 64, Color(0.62, 0.64, 0.63))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _s(key: String) -> SurfaceTool:
	if not st.has(key):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		st[key] = s
	return st[key]


func tri(key: String, a: Vector3, b: Vector3, c: Vector3, col: Color, na := Vector3.ZERO, nb := Vector3.ZERO, nc := Vector3.ZERO, ua := Vector2.ZERO, ub := Vector2.ZERO, uc := Vector2.ZERO) -> void:
	var s := _s(key)
	if na == Vector3.ZERO:
		na = (c - a).cross(b - a).normalized()
		nb = na
		nc = na
	s.set_color(col)
	s.set_normal(na); s.set_uv(ua); s.add_vertex(a)
	s.set_normal(nb); s.set_uv(ub); s.add_vertex(b)
	s.set_normal(nc); s.set_uv(uc); s.add_vertex(c)


## corners clockwise seen from the front
func quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, uv := Vector2.ONE) -> void:
	var n := (c - a).cross(b - a).normalized()
	tri(key, a, b, c, col, n, n, n, Vector2(0, 0), Vector2(uv.x, 0), uv)
	tri(key, a, c, d, col, n, n, n, Vector2(0, 0), uv, Vector2(0, uv.y))


func box(key: String, xf: Transform3D, size: Vector3, col: Color) -> void:
	var e := size * 0.5
	var p: Array[Vector3] = []
	for i in 8:
		p.append(xf * Vector3(e.x * (1 if i & 1 else -1), e.y * (1 if i & 2 else -1), e.z * (1 if i & 4 else -1)))
	quad(key, p[6], p[7], p[5], p[4], col)
	quad(key, p[3], p[2], p[0], p[1], col)
	quad(key, p[2], p[6], p[4], p[0], col)
	quad(key, p[7], p[3], p[1], p[5], col)
	quad(key, p[2], p[3], p[7], p[6], col)
	quad(key, p[4], p[5], p[1], p[0], col)


func b(key: String, c: Vector3, size: Vector3, col: Color, yaw := 0.0) -> void:
	box(key, Transform3D(Basis(Vector3.UP, yaw), c), size, col)


func tube(key: String, a: Vector3, c: Vector3, r0: float, r1: float, col: Color, n := 8, caps := true) -> void:
	var d := (c - a).normalized()
	var u := d.cross(Vector3(0.31, 0.2, 0.93)).normalized()
	var v := d.cross(u)
	for i in n:
		var t0 := TAU * i / n
		var t1 := TAU * (i + 1) / n
		var n0 := u * cos(t0) + v * sin(t0)
		var n1 := u * cos(t1) + v * sin(t1)
		tri(key, a + n0 * r0, c + n0 * r1, c + n1 * r1, col, n0, n0, n1)
		tri(key, a + n0 * r0, c + n1 * r1, a + n1 * r0, col, n0, n1, n1)
		if caps:
			tri(key, a, a + n0 * r0, a + n1 * r0, col)
			tri(key, c, c + n1 * r1, c + n0 * r1, col)


func path(key: String, p: Array, r: float, col: Color, n := 6) -> void:
	for i in p.size() - 1:
		tube(key, p[i], p[i + 1], r, r, col, n, false)


## profile: [radius, height, color?] from bottom to top
func lathe(key: String, xf: Transform3D, prof: Array, col: Color, n := 18, a0 := 0.0, a1 := TAU) -> void:
	for i in prof.size() - 1:
		var p0: Array = prof[i]
		var p1: Array = prof[i + 1]
		var c: Color = p0[2] if p0.size() > 2 else col
		var sl := Vector2(p1[1] - p0[1], p0[0] - p1[0]).normalized()
		for j in n:
			var t0 := a0 + (a1 - a0) * j / n
			var t1 := a0 + (a1 - a0) * (j + 1) / n
			var d0 := Vector3(sin(t0), 0, cos(t0))
			var d1 := Vector3(sin(t1), 0, cos(t1))
			var n0 := xf.basis * (d0 * sl.x + Vector3.UP * sl.y)
			var n1 := xf.basis * (d1 * sl.x + Vector3.UP * sl.y)
			var a: Vector3 = xf * (d0 * p0[0] + Vector3.UP * p0[1])
			var q: Vector3 = xf * (d1 * p0[0] + Vector3.UP * p0[1])
			var e: Vector3 = xf * (d0 * p1[0] + Vector3.UP * p1[1])
			var f: Vector3 = xf * (d1 * p1[0] + Vector3.UP * p1[1])
			tri(key, a, e, f, c, n0, n0, n1, Vector2(float(j) / n, 0), Vector2(float(j) / n, 1), Vector2(float(j + 1) / n, 1))
			tri(key, a, f, q, c, n0, n1, n1, Vector2(float(j) / n, 0), Vector2(float(j + 1) / n, 1), Vector2(float(j + 1) / n, 0))


## vertical walls around a polygon, optional flat top
func prism(key: String, poly: PackedVector2Array, y0: float, y1: float, col: Color, top := true, top_col := Color(-1, 0, 0)) -> void:
	var cw := Geometry2D.is_polygon_clockwise(poly)
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		if not cw:
			var t := p
			p = q
			q = t
		quad(key, Vector3(p.x, y1, p.y), Vector3(q.x, y1, q.y), Vector3(q.x, y0, q.y), Vector3(p.x, y0, p.y), col, Vector2(p.distance_to(q), y1 - y0))
	if top:
		flat(key, poly, y1, col if top_col.r < 0 else top_col)


func flat(key: String, poly: PackedVector2Array, y: float, col: Color) -> void:
	var ix := Geometry2D.triangulate_polygon(poly)
	for i in range(0, ix.size(), 3):
		var a := poly[ix[i]]
		var q := poly[ix[i + 1]]
		var c := poly[ix[i + 2]]
		if (q - a).cross(c - a) < 0.0:
			var t := q
			q = c
			c = t
		tri(key, Vector3(a.x, y, a.y), Vector3(q.x, y, q.y), Vector3(c.x, y, c.y), col, Vector3.UP, Vector3.UP, Vector3.UP)


func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	for k in st:
		m = st[k].commit(m)
		m.surface_set_material(m.get_surface_count() - 1, mat(k))
	return m


func node(parent: Node, pos := Vector3.ZERO, collide := false, far := 0.0, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh()
	mi.position = pos
	if far > 0.0:
		mi.visibility_range_end = far
		mi.visibility_range_end_margin = far * 0.08
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var tm := mi.mesh.create_trimesh_shape()
		tm.backface_collision = true
		cs.shape = tm
		sb.add_child(cs)
		mi.add_child(sb)
	return mi


static func solid(parent: Node, pos: Vector3, size: Vector3, yaw := 0.0) -> void:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	sb.position = pos
	sb.rotation.y = yaw
	parent.add_child(sb)
