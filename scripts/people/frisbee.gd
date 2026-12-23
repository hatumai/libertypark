extends MeshInstance3D
var a := Vector3.ZERO
var b := Vector3.ZERO
var _t := 0.0

func _ready() -> void:
	var m := MB.new()
	m.lathe("gloss", Transform3D(), [[0.13, 0.0], [0.135, 0.015], [0.11, 0.028], [0.0, 0.03]], Color(0.95, 0.85, 0.25), 18)
	mesh = m.mesh()

func _process(d: float) -> void:
	_t = fmod(_t + d, 9.8)
	var back := _t > 4.9
	var f := clampf((fmod(_t, 4.9) - 1.6) / 2.1, 0.0, 1.0)
	var p := (b if back else a).lerp(a if back else b, f)
	p.y += 4.0 * f * (1.0 - f) * 0.9
	p.x += sin(f * PI) * (1.4 if back else -1.4) * 0.2
	p.z += sin(f * PI) * (1.4 if back else -1.4)
	global_position = p
	rotation = Vector3(0.18 * sin(f * PI), _t * 22.0, 0)
	visible = f > 0.0 and f < 1.0
