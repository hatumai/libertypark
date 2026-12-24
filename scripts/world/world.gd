extends Node3D
## Ground, water, sky, skyline, trees and the grass that follows the player.

const TREE_LOD0 := [24.0, 38.0, 60.0]
const TREE_FAR := [260.0, 420.0, 800.0]
const SHADOW_DIST := [42.0, 95.0, 150.0]
const LEAF := {
	"cottonwoodA": ["cottonwood", "willow", Color(1.0, 1.0, 1.0)], "cottonwoodB": ["cottonwood", "willow", Color(0.92, 1.0, 0.95)],
	"planeA": ["ash", "oak", Color(1.0, 1.0, 0.9)], "planeB": ["oak", "oak", Color(0.95, 0.95, 0.9)], "planeC": ["oak", "willow", Color(1.1, 1.05, 0.9)],
	"small": ["ash", "oak", Color(0.9, 0.85, 0.7)], "pineA": ["pine", "pine", Color(0.8, 0.9, 0.85)], "pineB": ["pine", "pine", Color(0.85, 0.95, 0.9)], "bush": ["ash", "oak", Color(0.8, 0.9, 0.8)],
}
var rect := Vector4()
var town_rect := Vector4()
var noise: Texture2D
var sun: DirectionalLight3D
var env: Environment
var blades: MultiMeshInstance3D
var blade_mat: ShaderMaterial
var tree_xf := []  # [Transform3D, kind] for squirrels to use
var sun_dir := Vector3.ZERO
var moon_dir := Vector3.UP
var dusk := 0.0
var mirror: Node
var _blade_maps := []
var _blade_i := 0
var _trees_lod0: Array[MeshInstance3D] = []
var _trees_lod1: Array[MeshInstance3D] = []


func build() -> void:
	noise = load("res://assets/tex/noise.png")
	RenderingServer.global_shader_parameter_set("water_y", Game.water_level)
	rect = Vector4(Game.gx0, Game.gz0, (Game.gnx - 1) * Game.gstep, (Game.gnz - 1) * Game.gstep)
	_sky()
	_ground()
	_water()
	_skyline()
	_trees()
	_blades()
	apply_quality()


func _sky() -> void:
	# A July Sunday a little after five: sun in the west, still warm.
	var az := deg_to_rad(262.0)
	var el := deg_to_rad(35.0)
	sun_dir = Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el))
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.look_at_from_position(sun_dir * 10.0, Vector3.ZERO)
	sun.light_color = Color(1.0, 0.875, 0.70)
	sun.light_energy = 2.35
	sun.light_angular_distance = 0.6
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 2.0
	sun.shadow_blur = 1.0
	env = Environment.new()
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/sky.gdshader")
	sm.set_shader_parameter("noise_t", noise)
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.86
	env.tonemap_white = 6.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.74, 0.72)
	env.fog_light_energy = 0.9
	env.fog_sun_scatter = 0.22
	env.fog_density = 0.00075
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.35
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.0
	env.adjustment_saturation = 1.04
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.04
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _ground() -> void:
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/ground.gdshader")
	var tex := {"mask_a": "data/mask_a.png", "mask_b": "data/mask_b.png", "grass_t": "tex/grass.jpg", "asph_t": "tex/asphalt.jpg", "conc_t": "tex/concrete.jpg", "dirt_t": "tex/dirt.jpg", "noise_t": "tex/noise.png"}
	for k in tex:
		sm.set_shader_parameter(k, load("res://assets/" + tex[k]))
	for q in [["norms", "_n.jpg"], ["maps", "_m.png"]]:
		var layers: Array[Image] = []
		for k in ["grass", "asphalt", "concrete", "dirt"]: layers.append((load("res://assets/tex/%s%s" % [k, q[1]]) as Texture2D).get_image())
		var arr := Texture2DArray.new()
		if arr.create_from_images(layers) != OK: push_error("ground maps differ in size or format")
		sm.set_shader_parameter(q[0], arr)
	sm.set_shader_parameter("map_rect", rect)
	sm.set_shader_parameter("shade_from", SHADOW_DIST[Game.quality])
	_land(Game.heights, Game.gx0, Game.gz0, Game.gnx, Game.gnz, 25, sm)
	# the streets around it: same material with a coarser map, and a hole where the park is
	var g: Dictionary = Game.town.grid
	var tm := sm.duplicate() as ShaderMaterial
	tm.set_shader_parameter("mask_a", load("res://assets/data/town_a.png"))
	tm.set_shader_parameter("mask_b", load("res://assets/data/town_b.png"))
	town_rect = Vector4(g.x0, g.z0, (g.nx - 1) * 2.0, (g.nz - 1) * 2.0)
	tm.set_shader_parameter("map_rect", town_rect)
	_land(Game.town_h, g.x0, g.z0, int(g.nx), int(g.nz), 53, tm, true)
	_skirt(g, tm)


## Everything past the last street: level for a while, then sloping off to the foot of the mountains.
func _skirt(g: Dictionary, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := int(g.nx)
	var nz := int(g.nz)
	var ring: Array[Vector2i] = []
	for i in nx: ring.append(Vector2i(i, 0))
	for i in range(1, nz): ring.append(Vector2i(nx - 1, i))
	for i in range(nx - 2, -1, -1): ring.append(Vector2i(i, nz - 1))
	for i in range(nz - 2, 0, -1): ring.append(Vector2i(0, i))
	var rows := [[], [], []]
	for q in ring:
		var x: float = g.x0 + q.x * 2.0
		var z: float = g.z0 + q.y * 2.0
		var y: float = Game.town_h[q.y * nx + q.x]
		var c := Vector2(x / 530.0, (z + 30.0) / 720.0)
		var o := Vector2(signf(c.x) if absf(c.x) > 0.998 else c.x, signf(c.y) if absf(c.y) > 0.998 else c.y)
		rows[0].append(Vector3(x, y, z))
		rows[1].append(Vector3(o.x * 930.0, y, o.y * 1120.0 - 30.0))
		var f := o.normalized() * 1900.0
		rows[2].append(Vector3(f.x, 4.0 + f.x * 0.012, f.y))
	for r in 2:
		for i in ring.size():
			var j := (i + 1) % ring.size()
			for v in [rows[r][i], rows[r + 1][i], rows[r + 1][j], rows[r][i], rows[r + 1][j], rows[r][j]]:
				st.set_normal(Vector3.UP)
				st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _land(H: PackedFloat32Array, x0: float, z0: float, W: int, D: int, c: int, mat: Material, hole := false) -> void:
	for cz in range(0, D - 1, c):
		for cx in range(0, W - 1, c):
			_chunk(H, x0, z0, W, D, cx, cz, mini(c, W - 1 - cx), mini(c, D - 1 - cz), mat, hole)
	# physics uses the very same grid
	var hs := HeightMapShape3D.new()
	hs.map_width = W
	hs.map_depth = D
	var hm := PackedFloat32Array(H)
	for i in hm.size(): hm[i] /= Game.gstep
	if hole:
		# under the park the town's copy of the ground must not poke through floors that were dug level
		for i in hm.size():
			var x := x0 + (i % W) * Game.gstep
			var z := z0 + (i / W) * Game.gstep
			if x > Game.gx0 + 2.0 and z > Game.gz0 + 2.0 and x < Game.gx0 + (Game.gnx - 2) * Game.gstep and z < Game.gz0 + (Game.gnz - 2) * Game.gstep: hm[i] -= 4.0
	hs.map_data = hm
	var cs := CollisionShape3D.new()
	cs.shape = hs
	cs.scale = Vector3.ONE * Game.gstep
	var sb := StaticBody3D.new()
	sb.position = Vector3(x0 + (W - 1) * Game.gstep * 0.5, 0, z0 + (D - 1) * Game.gstep * 0.5)
	sb.add_child(cs)
	add_child(sb)


func _chunk(H: PackedFloat32Array, x0: float, z0: float, W: int, D: int, cx: int, cz: int, nx: int, nz: int, mat: Material, hole: bool) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var ix := PackedInt32Array()
	var px0 := int((Game.gx0 - x0) / 2.0)
	var pz0 := int((Game.gz0 - z0) / 2.0)
	for z in nz + 1:
		for x in nx + 1:
			var gx := cx + x
			var gz := cz + z
			v.append(Vector3(x0 + gx * 2.0, H[gz * W + gx], z0 + gz * 2.0))
			var l := H[gz * W + maxi(gx - 1, 0)]
			var r := H[gz * W + mini(gx + 1, W - 1)]
			var u := H[maxi(gz - 1, 0) * W + gx]
			var d := H[mini(gz + 1, D - 1) * W + gx]
			n.append(Vector3(l - r, 4.0, u - d).normalized())
	for z in nz:
		for x in nx:
			if hole and cx + x >= px0 and cx + x < px0 + Game.gnx - 1 and cz + z >= pz0 and cz + z < pz0 + Game.gnz - 1: continue
			var a := z * (nx + 1) + x
			ix.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	if ix.is_empty(): return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = ix
	var tg := PackedFloat32Array()
	for i in v.size(): tg.append_array([1.0, 0.0, 0.0, -1.0])
	arr[Mesh.ARRAY_TANGENT] = tg
	var uv := PackedVector2Array()
	uv.resize(v.size())
	arr[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _water() -> void:
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/water.gdshader")
	sm.set_shader_parameter("noise_t", noise)
	sm.set_shader_parameter("mask_a", load("res://assets/data/mask_a.png"))
	sm.set_shader_parameter("map_rect", rect)
	for f in Game.data.features:
		if f.layer != "water" or f.type != "polygon" or f.kind == "swimming_pool": continue
		var p := Game.pts(f.xz)
		var y: float = Game.water_level
		if f.kind != "lake":
			y = 1e9
			for q in p: y = minf(y, Game.h(q.x, q.y))
			y = f.get("y", y + 0.02)
		var b := MB.new()
		b.flat("glass", p, 0.0, Color.WHITE)
		var mi := b.node(self, Vector3(0, y, 0), false, 0.0, false)
		mi.material_override = sm
		if f.kind == "lake":
			var lm := sm.duplicate() as ShaderMaterial
			mi.material_override = lm
			mi.layers = 1
			mirror = load("res://scripts/world/mirror.gd").new()
			mirror.name = "Mirror"
			mirror.water = lm
			mirror.env_from = env
			add_child(mirror)
	# In 2000 the pond still had its concrete rim.
	var rim := MB.new()
	for poly: PackedVector2Array in [Game.lake] + Game.islands:
		var out: Array = Geometry2D.offset_polygon(poly, 0.28)
		var inn: Array = Geometry2D.offset_polygon(poly, -0.28)
		if out.is_empty() or inn.is_empty(): continue
		var col := Color(0.62, 0.60, 0.55)
		var o: PackedVector2Array = out[0]
		var y0: float = Game.water_level
		rim.prism("stone", o, y0 - 0.5, y0 + 0.24, col, false)
		rim.prism("stone", inn[0], y0 - 0.6, y0 + 0.24, col, false)
		for i in poly.size():
			var a := poly[i]
			var c := poly[(i + 1) % poly.size()]
			var nn := (c - a).orthogonal().normalized() * 0.3
			rim.quad("stone", Vector3(a.x - nn.x, y0 + 0.24, a.y - nn.y), Vector3(c.x - nn.x, y0 + 0.24, c.y - nn.y), Vector3(c.x + nn.x, y0 + 0.24, c.y + nn.y), Vector3(a.x + nn.x, y0 + 0.24, a.y + nn.y), col)
			for k in 10: # round off the corners so no gap shows
				var p0 := Vector3(a.x + sin(TAU * k / 10) * 0.3, y0 + 0.243, a.y + cos(TAU * k / 10) * 0.3)
				var p1 := Vector3(a.x + sin(TAU * (k + 1) / 10) * 0.3, y0 + 0.243, a.y + cos(TAU * (k + 1) / 10) * 0.3)
				rim.tri("stone", Vector3(a.x, y0 + 0.243, a.y), p1, p0, col, Vector3.UP, Vector3.UP, Vector3.UP)
	rim.node(self, Vector3.ZERO, false, 0.0, false)


func _skyline() -> void:
	var raw := FileAccess.get_file_as_bytes("res://assets/data/mountains.bin").to_float32_array()
	var nr := 90
	var na := 900
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for r in nr:
		for a in na:
			var i := (r * na + a) * 3
			st.add_vertex(Vector3(raw[i], raw[i + 1], raw[i + 2]))
	for r in nr - 1:
		for a in na:
			var b := (a + 1) % na
			for k in [r * na + a, (r + 1) * na + a, (r + 1) * na + b, r * na + a, (r + 1) * na + b, r * na + b]:
				st.add_index(k)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/mountains.gdshader")
	sm.set_shader_parameter("noise_t", noise)
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 1000.0
	# taller than life, so the Wasatch clears the trees the way you remember it
	mi.scale = Vector3(1, 1.75, 1)
	add_child(mi)


func _tree_meshes(kind: String) -> Array:
	var sc: Node = (load("res://assets/trees/%s.glb" % kind) as PackedScene).instantiate()
	var out := []
	var info: Array = LEAF[kind]
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = load("res://assets/trees/bark_%s_color.jpg" % info[1])
	bark.normal_enabled = true
	bark.normal_texture = load("res://assets/trees/bark_%s_normal.jpg" % info[1])
	var bm: Texture2D = load("res://assets/trees/bark_%s_m.png" % info[1])
	bark.roughness = 1.0
	bark.roughness_texture = bm
	bark.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	bark.ao_enabled = true
	bark.ao_texture = bm
	bark.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	bark.ao_light_affect = 0.35
	bark.normal_scale = 1.35
	bark.rim_enabled = true
	bark.rim = 0.15
	bark.rim_tint = 0.6
	bark.vertex_color_use_as_albedo = true
	bark.uv1_scale = Vector3.ONE if kind.begins_with("pine") else Vector3(2.0 if kind.begins_with("cotton") else 1.0, 0.22, 1.0)
	bark.albedo_color = Color(0.86, 0.80, 0.74)
	for lod in 2:
		var src: MeshInstance3D = sc.find_child("LOD%d" % lod, true, false)
		var m: ArrayMesh = src.mesh.duplicate()
		var leaf := ShaderMaterial.new()
		leaf.shader = load("res://shaders/leaf.gdshader")
		leaf.set_shader_parameter("tex", load("res://assets/trees/leaf_%s.png" % info[0]))
		leaf.set_shader_parameter("tint", Vector3(info[2].r, info[2].g, info[2].b))
		leaf.set_shader_parameter("sway", 1.0 if lod == 0 else 0.6)
		m.surface_set_material(0, bark)
		m.surface_set_material(1, leaf)
		out.append(m)
	sc.free()
	return out


func _trees() -> void:
	var meshes := {}
	for k in LEAF: meshes[k] = _tree_meshes(k)
	var far := {}
	var body := StaticBody3D.new()
	add_child(body)
	for t in Game.data.trees + Game.town.trees + Game.town.belt.map(func(q): return q + [1]):
		var kind: String = t[3]
		var xf := Transform3D(Basis(Vector3.UP, t[4]).scaled(Vector3.ONE * float(t[5])), Vector3(t[0], t[1], t[2]))
		if t.size() > 6:
			far.get_or_add(kind, []).append(xf)
			continue
		if Game.in_park(t[0], t[2]): tree_xf.append([xf, kind])
		for lod in 2:
			var mi := MeshInstance3D.new()
			mi.mesh = meshes[kind][lod]
			mi.transform = xf
			mi.layers = 1
			add_child(mi)
			(_trees_lod0 if lod == 0 else _trees_lod1).append(mi)
		var cs := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		var big := kind.begins_with("cotton")
		cy.radius = (0.75 if big else 0.32) * float(t[5])
		cy.height = 4.0
		cs.shape = cy
		cs.position = xf.origin + Vector3(0, 2, 0)
		body.add_child(cs)
	for k in far:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[k][1]
		mm.instance_count = far[k].size()
		for i in far[k].size(): mm.set_instance_transform(i, far[k][i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)


func bush_mesh() -> Mesh:
	return _tree_meshes("bush")[1]


func _blades() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	for i in 7:
		var o := Vector3(r.randf_range(-0.11, 0.11), 0, r.randf_range(-0.11, 0.11))
		var a := r.randf() * TAU
		var side := Vector3(cos(a), 0, sin(a)) * 0.0045
		var bend := Vector3(-sin(a), 0, cos(a)) * r.randf_range(0.012, 0.05)
		var hh := r.randf_range(0.045, 0.095)
		var mid := o + bend * 0.3 + Vector3(0, hh * 0.6, 0)
		var top := o + bend + Vector3(0, hh, 0)
		for q in [[o - side, 0.0], [o + side, 0.0], [mid + side * 0.8, 0.6], [o - side, 0.0], [mid + side * 0.8, 0.6], [mid - side * 0.8, 0.6], [mid - side * 0.8, 0.6], [mid + side * 0.8, 0.6], [top, 1.0]]:
			st.set_uv(Vector2(0, q[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(q[0])
	blade_mat = ShaderMaterial.new()
	blade_mat.shader = load("res://shaders/blades.gdshader")
	var hi := Image.create_from_data(Game.gnx, Game.gnz, false, Image.FORMAT_RF, Game.heights.to_byte_array())
	var g: Dictionary = Game.town.grid
	var ti := Image.create_from_data(int(g.nx), int(g.nz), false, Image.FORMAT_RF, Game.town_h.to_byte_array())
	_blade_maps = [
		{"height_t": ImageTexture.create_from_image(hi), "mask_a": load("res://assets/data/mask_a.png"), "mask_b": load("res://assets/data/mask_b.png"), "map_rect": rect, "grid_n": Vector2(Game.gnx, Game.gnz)},
		{"height_t": ImageTexture.create_from_image(ti), "mask_a": load("res://assets/data/town_a.png"), "mask_b": load("res://assets/data/town_b.png"), "map_rect": town_rect, "grid_n": Vector2(g.nx, g.nz)}]
	blade_mat.set_shader_parameter("noise_t", noise)
	_use_blades(0)
	blades = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = st.commit()
	var n: int = [0, 26000, 62000][Game.quality]
	var span: float = [20.0, 26.0, 36.0][Game.quality]
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(r.randf() * span, 0, r.randf() * span)))
		mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	blade_mat.set_shader_parameter("span", span)
	blades.multimesh = mm
	blades.material_override = blade_mat
	blades.custom_aabb = AABB(Vector3(-600, -50, -900), Vector3(1200, 100, 1800))
	blades.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(blades)


func _use_blades(i: int) -> void:
	_blade_i = i
	for k in _blade_maps[i]: blade_mat.set_shader_parameter(k, _blade_maps[i][k])


func apply_quality() -> void:
	var q := Game.quality
	for m in _trees_lod0:
		m.visibility_range_end = TREE_LOD0[q]
		m.visibility_range_end_margin = 3.0
	for m in _trees_lod1:
		m.visibility_range_begin = TREE_LOD0[q]
		m.visibility_range_begin_margin = 3.0
		m.visibility_range_end = TREE_FAR[q]
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = SHADOW_DIST[q]
	# a wide sun gives edges that soften with distance from whatever casts them; below High a plain blur stands in
	sun.light_angular_distance = 0.5 if q == 2 else 0.0
	sun.shadow_blur = [1.3, 1.7, 1.0][q]
	RenderingServer.global_shader_parameter_set("detail", [0.6, 1.0, 1.0][q])
	People.skin_quality(q)
	if mirror: mirror.set_quality(q)
	var town := get_parent().get_node_or_null("Town")
	if town: town.set_quality(q)
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 8192][q], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q])
	env.ssao_enabled = q >= 1
	env.ssao_radius = 1.1
	env.ssao_intensity = 2.4
	env.ssao_power = 1.6
	env.ssao_detail = 0.7
	env.ssao_light_affect = 0.12
	env.ssil_enabled = q >= 2
	env.ssr_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 2
	env.volumetric_fog_density = 0.0045
	env.volumetric_fog_albedo = Color(1.0, 0.95, 0.86)
	env.volumetric_fog_anisotropy = 0.65
	env.volumetric_fog_length = 90.0
	env.volumetric_fog_ambient_inject = 0.25
	env.volumetric_fog_sky_affect = 0.0
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if q == 2 else Viewport.SCALING_3D_MODE_FSR
	vp.fsr_sharpness = 1.4
	vp.scaling_3d_scale = [0.67, 0.85, 1.0][q]
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_DISABLED][q]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q < 2 else Viewport.SCREEN_SPACE_AA_DISABLED
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# older laptops without Vulkan land here: a simpler renderer
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = [0.75, 1.0, 1.0][q]
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		pass
	vp.mesh_lod_threshold = [3.0, 1.5, 1.0][q]
	set_dusk(dusk)


## What time it is: 0 is ten past five, 1 is the sun going under, 2 is night with the moon up.
## The real sun went down at 8:55 that Sunday, and a full moon came up over the mountains right after.
func set_dusk(k: float) -> void:
	dusk = k
	var day := clampf(k, 0.0, 1.0)
	var S := smoothstep(0.30, 1.0, k)
	var N := smoothstep(1.0, 1.8, k)
	var az := deg_to_rad(lerpf(262.0, 299.0, day))
	var el := deg_to_rad(lerpf(35.0, 0.0, day) - 8.0 * maxf(k - 1.0, 0.0))
	sun_dir = Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el))
	var up := smoothstep(1.35, 2.0, k)
	# a little further south than it really stood, so it clears the trees over the drum circle
	var ma := deg_to_rad(148.0 + 24.0 * up)
	var me := deg_to_rad(lerpf(3.0, 19.0, up))
	moon_dir = Vector3(sin(ma) * cos(me), sin(me), -cos(ma) * cos(me))
	RenderingServer.global_shader_parameter_set("dusk", k)
	RenderingServer.global_shader_parameter_set("sun_at", sun_dir)
	RenderingServer.global_shader_parameter_set("moon_at", moon_dir)
	var gl := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var full := 1.95 if gl else 2.35
	if k < 1.2:
		# a light lying flat on the ground makes shadows without end, so it stops just short of that
		var low := Vector3(sin(az) * cos(maxf(el, 0.045)), sin(maxf(el, 0.045)), -cos(az) * cos(maxf(el, 0.045)))
		sun.look_at_from_position(low * 10.0, Vector3.ZERO)
		sun.light_color = Color(1.0, 0.875, 0.70).lerp(Color(1.0, 0.52, 0.24), S)
		sun.light_energy = full * (1.0 - 0.35 * S) * (1.0 - smoothstep(0.92, 1.08, k))
	else:
		var lift := Vector3(moon_dir.x, maxf(moon_dir.y, 0.30), moon_dir.z).normalized()
		sun.look_at_from_position(lift * 10.0, Vector3.ZERO)
		sun.light_color = Color(0.62, 0.74, 1.0)
		sun.light_energy = 0.55 * smoothstep(1.4, 1.95, k)
	env.ambient_light_energy = lerpf(lerpf(0.95, 1.0, S), 3.7, N)
	env.tonemap_exposure = lerpf(0.86, 1.55, N)
	env.fog_light_color = Color(0.72, 0.74, 0.72).lerp(Color(0.72, 0.46, 0.40), S).lerp(Color(0.035, 0.045, 0.08), N)
	env.volumetric_fog_ambient_inject = lerpf(0.25, 0.05, N)
	env.adjustment_saturation = lerpf(1.04, 1.12, S * (1.0 - N))
	if mirror: mirror.relight(env)


func _process(_d: float) -> void:
	if Game.quality > 0:
		var cam := get_viewport().get_camera_3d()
		if cam:
			var p := cam.global_position
			blade_mat.set_shader_parameter("center", p)
			var i := 0 if Game.in_park(p.x, p.z) else 1
			if i != _blade_i: _use_blades(i)
