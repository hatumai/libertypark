extends Node3D
## What you hear where. Each place has its own loop that fades with distance; the ones out of earshot rest.

const PLACES := [
	["playground", Vector2(148, -310), 1.6, 2.0, 8.0, 95.0],
	["playground", Vector2(-50, 137), 1.6, -7.0, 6.0, 70.0],      # families around the rides
	["pool", Vector2(-165, 64), 1.2, 3.0, 9.0, 100.0],
	["tennis", Vector2(-156, -30), 1.2, 6.0, 9.0, 80.0],
	["tennis", Vector2(-153, -110), 1.2, 6.0, 9.0, 80.0],
	["parrots", Vector2(-128, 322), 2.2, 0.0, 6.0, 60.0],
	["parrots", Vector2(-111, 247), 1.8, -4.0, 5.0, 40.0],
	["marsh", Vector2(-73, 259), 1.5, 1.0, 7.0, 65.0],
	["marsh", Vector2(-143, 200), 0.6, 1.0, 8.0, 75.0],
	["marsh", Vector2(-100, 227), 0.6, -2.0, 6.0, 45.0],
	["birds", Vector2(-121, 296), 2.5, -4.0, 6.0, 55.0],
	["sprinkler", Vector2(20, -205), 0.4, 6.0, 5.0, 45.0],
	["sprinkler", Vector2(110, 20), 0.4, 6.0, 5.0, 45.0],
	["crowd", Vector2(-27, 140), 1.5, -9.0, 5.0, 45.0],
	["crowd", Vector2(28, -115), 1.5, -9.0, 5.0, 40.0],
]
var _all := []
var _t := 0.0


func build() -> void:
	for q in PLACES:
		var p := Game.loop_at(q[0], self, Game.at(q[1].x, q[1].y, q[2]), q[3], q[4], q[5])
		# two of the same shouldn't march in step
		p.seek(randf() * p.stream.get_length())
		_all.append(p)


func _process(d: float) -> void:
	_t -= d
	if _t > 0.0: return
	_t = 0.5
	var cam := get_viewport().get_camera_3d()
	if cam == null: return
	for p: AudioStreamPlayer3D in _all: p.stream_paused = p.global_position.distance_to(cam.global_position) > p.max_distance + 6.0
