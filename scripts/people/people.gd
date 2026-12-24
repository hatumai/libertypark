class_name People
extends RefCounted
## Loads park-goers once and hands out animated copies.

static var _scenes := {}
static var _lib: AnimationLibrary
static var _info: Dictionary
static var cast: Dictionary


static func library() -> AnimationLibrary:
	if _lib: return _lib
	_info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/humans/anims.json"))
	cast = JSON.parse_string(FileAccess.get_file_as_string("res://assets/humans/cast.json"))
	var n: Node = (load("res://assets/humans/anims.glb") as PackedScene).instantiate()
	var ap: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
	_lib = ap.get_animation_library(ap.get_animation_library_list()[0]).duplicate(true)
	for a in _lib.get_animation_list(): _lib.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	n.free()
	return _lib


static func info(anim: String) -> Dictionary:
	library()
	return _info.clips[anim]


## Returns {"root", "anim": AnimationPlayer, "skel": Skeleton3D}
static func make(who: String) -> Dictionary:
	var lib := library()
	var fresh := not _scenes.has(who)
	if not _scenes.has(who): _scenes[who] = load("res://assets/humans/%s.glb" % who)
	var root: Node3D = (_scenes[who] as PackedScene).instantiate()
	if fresh: _dress(root)
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	skel.motion_scale = float(cast[who].hip) / float(_info.hip)
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.root_node = ap.get_path_to(root)
	ap.add_animation_library("", lib)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for m in root.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = [90.0, 140.0, 220.0][Game.quality]
		m.visibility_range_end_margin = 5.0
		m.lod_bias = [0.35, 0.7, 1.0][Game.quality]
		m.extra_cull_margin = 0.6
	return {"root": root, "anim": ap, "skel": skel}


## Attach a prop to a bone. xf is in the bone's local space (bones rest unrotated).
static func hold(p: Dictionary, bone: String, mesh: Mesh, xf := Transform3D()) -> MeshInstance3D:
	var at := BoneAttachment3D.new()
	at.bone_name = bone
	p.skel.add_child(at)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = xf
	mi.visibility_range_end = 90
	at.add_child(mi)
	return mi


static var _skins: Array[StandardMaterial3D] = []


## Skin that lets some light through, and a soft rim on hair and clothes when the light is behind.
static func _dress(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if m == null: continue
			match m.resource_name:
				"skin":
					m.rim_enabled = true
					m.rim = 0.12
					m.rim_tint = 0.45
					# the red glow of light through ears and fingers; works on every graphics chip
					m.backlight_enabled = true
					m.backlight = Color(0.22, 0.055, 0.03)
					m.roughness = 0.52
					m.albedo_color = Color(0.96, 0.89, 0.85)
					m.subsurf_scatter_strength = 0.28
					m.subsurf_scatter_skin_mode = true
					_skins.append(m)
				"hair", "beard":
					m.rim_enabled = true
					m.rim = 0.5
					m.rim_tint = 0.7
					m.roughness = 0.48
				"eyes", "brows": pass
				_:
					m.rim_enabled = true
					m.rim = 0.35
					m.rim_tint = 0.55
	skin_quality(Game.quality)


## True scattering under the skin needs the full renderer and a little time, so Low goes without.
static func skin_quality(q: int) -> void:
	var on := q >= 1 and RenderingServer.get_current_rendering_method() == "forward_plus"
	for m in _skins: m.subsurf_scatter_enabled = on
	if on: RenderingServer.sub_surface_scattering_set_quality(RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_LOW if q == 1 else RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM)
