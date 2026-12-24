class_name GLColors
## Models that carry their colours in their points (boats, animals, instruments) store them in linear light.
## The OpenGL renderer reads them as already encoded and shows them too dark, so give those a material that converts.

static var _made := {}


static func fix(root: Node) -> void:
	if RenderingServer.get_current_rendering_method() != "gl_compatibility": return
	for g: GeometryInstance3D in root.find_children("*", "GeometryInstance3D", true, false):
		if _wrong(g.material_override): g.material_override = _swap(g.material_override)
		var mesh: Mesh = null
		if g is MeshInstance3D: mesh = g.mesh
		elif g is MultiMeshInstance3D and g.multimesh: mesh = g.multimesh.mesh
		if mesh == null: continue
		for i in mesh.get_surface_count():
			var m := mesh.surface_get_material(i)
			if _wrong(m): mesh.surface_set_material(i, _swap(m))
			if g is MeshInstance3D and _wrong(g.get_surface_override_material(i)):
				g.set_surface_override_material(i, _swap(g.get_surface_override_material(i)))


static func _wrong(m: Material) -> bool:
	return m is StandardMaterial3D and m.vertex_color_use_as_albedo and not m.vertex_color_is_srgb and m.albedo_texture == null


static func _swap(m: StandardMaterial3D) -> ShaderMaterial:
	if _made.has(m): return _made[m]
	var modes := PackedStringArray()
	if m.cull_mode == BaseMaterial3D.CULL_DISABLED: modes.append("cull_disabled")
	if m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED: modes.append("unshaded")
	var sh := Shader.new()
	sh.code = "shader_type spatial;\n" + ("render_mode %s;\n" % ", ".join(modes) if modes else "") + """#include "res://shaders/space.gdshaderinc"
uniform vec3 tint; uniform float rough; uniform float metal;
void fragment(){ ALBEDO=cout(COLOR.rgb*tint); ROUGHNESS=rough; METALLIC=metal; }
"""
	var s := ShaderMaterial.new()
	s.shader = sh
	var c := m.albedo_color.srgb_to_linear()
	s.set_shader_parameter("tint", Vector3(c.r, c.g, c.b))
	s.set_shader_parameter("rough", m.roughness)
	s.set_shader_parameter("metal", m.metallic)
	_made[m] = s
	return s
