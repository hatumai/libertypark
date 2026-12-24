class_name NPC
extends Node3D
## One park-goer. Either stays put doing something, or walks the park's real paths.

var who := ""
var uid := ""                     # the same in every game, so a saved game can find this person again
var p: Dictionary
var act := "stand"
var speed := 0.0
var rate := 1.0
var beat_locked := false
var route: Array[Vector3] = []
var route_i := 0
var scripts: Array[String] = []   # "question|answer" conversations, dealt by Talk
var asked := {}
var greeting := ""
var person := ""                   # first name
var look := ""                     # how you would point them out before you know the name
var met := false
var alias := ""                   # fixed name and look for people who belong to a quest
var alias_look := ""
var busy := false                 # in a conversation
var title := ""
var _was := ""
var _gesture := 0.0
var frozen := false
var _shadow := true
var home_yaw := 0.0
var _acc := 0.0


func setup(who_: String, act_: String, xf: Transform3D, title_ := "") -> NPC:
	who = who_
	act = act_
	transform = xf
	home_yaw = rotation.y
	uid = "%s@%s:%d,%d" % [who, get_parent().name if not String(get_parent().name).begins_with("@") else "", roundi(position.x), roundi(position.z)]
	title = title_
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
	if busy: _attend(d)
	elif route.size() > 1: _walk(d)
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


func riding() -> bool:
	return not get_parent() is Node3D or not get_parent().has_method("put")


func label() -> String:
	if busy or Game.talk.npc: return ""
	return "Talk to " + (person if met else look)


func talk() -> void:
	Game.talk.open(self)


## Stop what we are doing, if it is the kind of thing you can stop.
func listen() -> void:
	busy = true
	met = true
	_was = act
	home_yaw = rotation.y
	if riding(): return
	if act == "bike": p.anim.speed_scale = 0.0
	elif route.size() > 1 or act in ["stand", "stand2", "nod", "clap", "talk", "talk2", "hacky", "frisbee"]: play("talk", 0.35)


func done() -> void:
	busy = false
	_gesture = 0.0
	if riding(): return
	if act != _was: play(_was, 0.35)
	if route.size() > 1: p.anim.speed_scale = rate if _was != "bike" else 1.0
	else: create_tween().tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, home_yaw), 0.8)


## Clap or dance for a few seconds in the middle of a conversation.
func react(a: String, secs: float) -> void:
	if riding() or act.begins_with("sit") or act in ["bench", "lie", "bike", "didge", "guitar"] or act.begins_with("drum"): return
	play(a, 0.3)
	_gesture = secs


func _attend(d: float) -> void:
	if _gesture > 0.0:
		_gesture -= d
		if _gesture <= 0.0: play("talk", 0.3)
	if riding() or _was in ["bench", "lie", "sitcross", "sitback", "sitground", "didge", "guitar", "bike"] or _was.begins_with("drum"): return
	var c: Vector3 = Game.player.global_position
	rotation.y = lerp_angle(rotation.y, atan2(c.x - global_position.x, c.z - global_position.z), minf(1.0, d * 5.0))
