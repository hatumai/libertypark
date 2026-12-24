extends SubViewport
## Planar reflection for the pond: the park drawn a second time by a camera mirrored below the water.
## Only runs while the pond is close and in view, at a fraction of the screen size.

const LAYER := 2                  # shaders see this mask and know they are in the mirror
const SCALE := [0.25, 0.4, 0.5]   # of the screen, per quality
const EVERY := [3, 2, 1]          # frames between updates
const REACH := [70.0, 90.0, 140.0]

var water: ShaderMaterial
var env_from: Environment
var cam: Camera3D
var _env: Environment
var _q := 1
var _n := 0
var _on := 0.0
var _box := AABB()


func _ready() -> void:
	own_world_3d = false
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	positional_shadow_atlas_size = 0
	use_hdr_2d = true
	msaa_3d = Viewport.MSAA_DISABLED
	cam = Camera3D.new()
	_env = env_from.duplicate()
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_env.tonemap_exposure = 1.0
	_env.adjustment_enabled = false
	_env.glow_enabled = false
	_env.ssao_enabled = false
	_env.ssil_enabled = false
	_env.ssr_enabled = false
	_env.volumetric_fog_enabled = false
	cam.environment = _env
	cam.cull_mask = LAYER
	add_child(cam)
	cam.current = true
	water.set_shader_parameter("refl_t", get_texture())
	water.set_shader_parameter("refl_srgb", 1.0 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 0.0)
	var lo := Vector2.INF
	var hi := -Vector2.INF
	for p in Game.lake:
		lo = lo.min(p)
		hi = hi.max(p)
	_box = AABB(Vector3(lo.x, Game.water_level - 0.1, lo.y), Vector3(hi.x - lo.x, 0.2, hi.y - lo.y))


## The mirror keeps its own copy of the weather.
func relight(from: Environment) -> void:
	if _env == null: return
	for k in ["ambient_light_energy", "fog_light_color"]: _env.set(k, from.get(k))


## Put everything worth reflecting on the mirror's layer. Grass blades and the water itself stay out,
## and on Low so do people and other small moving things.
func tag(park: Node) -> void:
	var world := park.get_node("World")
	for g: GeometryInstance3D in park.find_children("*", "GeometryInstance3D", true, false):
		if g == world.blades or g.get("material_override") == water or g is Label3D: continue
		var small := not (world.is_ancestor_of(g) or park.get_node("Structures").is_ancestor_of(g) or park.get_node("Rides").is_ancestor_of(g) and not _in_person(g))
		g.set_layer_mask_value(LAYER, not small or _q > 0)


func _in_person(n: Node) -> bool:
	while n:
		if n is NPC: return true
		n = n.get_parent()
	return false


func set_quality(q: int) -> void:
	_q = q
	if Quests.park: tag(Quests.park)


func _process(d: float) -> void:
	var main := get_tree().root.get_camera_3d()
	if main == null: return
	var p := main.global_position
	var near := Vector2(maxf(0.0, maxf(_box.position.x - p.x, p.x - _box.end.x)), maxf(0.0, maxf(_box.position.z - p.z, p.z - _box.end.z))).length()
	var want: bool = near < REACH[_q] and p.y > Game.water_level + 0.05 and _seen(main)
	_on = move_toward(_on, 1.0 if want else 0.0, d * 2.0)
	water.set_shader_parameter("refl_on", _on)
	_n += 1
	if not want or _n % EVERY[_q] != 0: return
	var win := get_tree().root.size
	var s := Vector2i(maxi(64, int(win.x * SCALE[_q])), maxi(36, int(win.y * SCALE[_q])))
	if s != size: size = s
	# mirror the view in the water plane, flipping sideways so it is still a proper camera
	var t := main.global_transform
	var y2 := Game.water_level * 2.0
	var flip := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
	cam.global_transform = Transform3D(Basis(-flip.call(t.basis.x), flip.call(t.basis.y), flip.call(t.basis.z)).orthonormalized(), Vector3(t.origin.x, y2 - t.origin.y, t.origin.z))
	cam.fov = minf(main.fov + 4.0, 120.0)
	cam.keep_aspect = main.keep_aspect
	cam.near = 0.1
	cam.far = [260.0, 420.0, 700.0][_q]
	var view: Projection = Projection(cam.global_transform.affine_inverse())
	water.set_shader_parameter("refl_vp", cam.get_camera_projection() * view)
	render_target_update_mode = SubViewport.UPDATE_ONCE


func _seen(c: Camera3D) -> bool:
	for pl in c.get_frustum():
		# outside if every corner is in front of one side of the view
		var out := true
		for i in 8:
			if not pl.is_point_over(_box.get_endpoint(i)):
				out = false
				break
		if out: return false
	return true
