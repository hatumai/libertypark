extends MeshInstance3D
## Footbag that hops around the ring on the beat.
var center := Vector3.ZERO

func _ready() -> void:
	var b := MB.new()
	b.lathe("cloth", Transform3D(), [[0.0, -0.028], [0.025, -0.018], [0.031, 0.0], [0.025, 0.018], [0.0, 0.028]], Color(0.75, 0.2, 0.15), 8)
	mesh = b.mesh()

func _process(_d: float) -> void:
	var t := Game.beat() / 2.0
	var i := int(t)
	var f := t - i
	var a := TAU * (i % 4) / 4.0 + 0.3
	var c := TAU * ((i + 1) % 4) / 4.0 + 0.3
	var p := Vector3(sin(a), 0, cos(a)).lerp(Vector3(sin(c), 0, cos(c)), f) * 1.1
	global_position = center + p + Vector3(0, 0.5 + 5.2 * f * (1.0 - f), 0)
