class_name NPC
extends Node3D
## One park-goer. Either stays put doing something, or walks the park's real paths.

var who := ""
var p: Dictionary
var act := "stand"
var speed := 0.0
var rate := 1.0
var beat_locked := false
var route: Array[Vector3] = []
var route_i := 0
var lines: Array = []
var title := ""
var hail_t := 0.0
var frozen := false
var _shadow := true
var home_yaw := 0.0
var _acc := 0.0
var _line := 0


func setup(who_: String, act_: String, xf: Transform3D, title_ := "", lines_: Array = []) -> NPC:
	who = who_
	act = act_
	transform = xf
	home_yaw = rotation.y
	title = title_
	lines = lines_
	p = People.make(who)
	add_child(p.root)
	play(act)
	return self


func play(a: String, blend := 0.0) -> void:
	act = a
	var i := People.info(a)
	speed = i.get("speed", 0.0)
	beat_locked = not i.has("speed")
	var ap: AnimationPlayer = p.anim
	ap.play(a, blend)
	if beat_locked:
		ap.speed_scale = 1.0
		ap.seek(fmod(Game.beat() * Game.BEAT, float(i.len)), true)
	else:
		ap.seek(randf() * float(i.len), true)
	ap.advance(0)


func walk(r: Array[Vector3], a := "walk") -> void:
	route = r
	route_i = 1
	play(a)
	p.anim.speed_scale = rate
	p.anim.advance(randf())


## Called by the crowd manager; skips work for people far from the camera.
func tick(d: float, cam: Vector3, frame: int) -> void:
	var dist := global_position.distance_to(cam)
	if route.size() > 1: _walk(d)
	if (frame & 15) == 0:
		var near: bool = dist < [16.0, 40.0, 100.0][Game.quality]
		if near != _shadow:
			_shadow = near
			for m in p.root.find_children("*", "MeshInstance3D", true, false):
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if near else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if frozen: return
	_acc += d
	var every := 1 if dist < 22.0 else (2 if dist < 45.0 else 5)
	if dist > 170.0 or (dist > 12.0 and not get_viewport().get_camera_3d().is_position_in_frustum(global_position + Vector3(0, 1, 0)) and dist > 25.0): return
	if frame % every == 0:
		p.anim.advance(_acc)
		_acc = 0.0


func _walk(d: float) -> void:
	if hail_t > 0.0:
		hail_t -= d
		if hail_t <= 0.0:
			play("walk", 0.3)
			p.anim.speed_scale = rate
		return
	var t := route[route_i]
	var to := Vector2(t.x - position.x, t.z - position.z)
	var step := speed * rate * scale.x * float(People.cast[who].hip) / 0.94 * d
	if to.length() < maxf(0.5, step):
		route_i += 1
		if route_i >= route.size(): route_i = 0
	else:
		var dir := to.normalized()
		position.x += dir.x * step
		position.z += dir.y * step
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.y), minf(1.0, d * 4.0))
	position.y = Game.h(position.x, position.z)


func talk() -> void:
	if lines.is_empty(): return
	Game.say(lines[_line % lines.size()], title, 5.5)
	_line += 1
	if route.size() > 1:
		if hail_t <= 0.0: play("talk", 0.3)
		hail_t = 5.0
		var c := Game.player.global_position
		rotation.y = atan2(c.x - global_position.x, c.z - global_position.z)
