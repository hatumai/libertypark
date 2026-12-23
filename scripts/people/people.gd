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
	if not _scenes.has(who): _scenes[who] = load("res://assets/humans/%s.glb" % who)
	var root: Node3D = (_scenes[who] as PackedScene).instantiate()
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
