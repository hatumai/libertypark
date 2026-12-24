class_name PaddleBoat
extends Node3D
## Two-seat paddleboat. Pedal with forward/back, steer with left/right. Or an NPC does it.

var speed := 0.0
var yaw_v := 0.0
var driver := ""          # "" empty, "npc", "you"
var goal := Vector2.ZERO
var paid := false
var all: Array = []
var rng := RandomNumberGenerator.new()
var _t := 0.0
var _splash := 0.0
var _churn := 0.0
var _paddle: AudioStreamPlayer3D


func build(color: String, x: float, z: float, yaw: float, crowd: Node, who := []) -> void:
	var sc: Node = (load("res://assets/props/boats.glb") as PackedScene).instantiate()
	var mi: MeshInstance3D = sc.find_child(color, true, false).duplicate()
	mi.owner = null
	add_child(mi)
	sc.free()
	position = Vector3(x, Game.water_level, z)
	rotation.y = yaw
	rng.seed = hash([x, z, color])
	_t = rng.randf() * 9.0
	if who.size():
		driver = "npc"
		for i in who.size(): crowd.put(self, who[i], "pedal", Transform3D(Basis(), Vector3(-0.36 + 0.72 * i, -0.06, -0.34)))
		_pick()
	else:
		Game.add_interact(self, Vector3(0, 0.6, 0), 3.2, func():
			if Game.player.is_mounted() or driver == "you": return ""
			return "Take the paddleboat back out" if paid else "Rent a paddleboat ($4)", _board)


func _board() -> void:
	if not paid:
		if not Game.spend(4.0): return
		Game.play_at("coin", global_position)
		Game.say("Half hour. Feet do the work. Do not chase the geese, they win.", "Boat dock", 5.0)
	paid = true
	driver = "you"
	Game.player.mount(self, Transform3D(Basis(), Vector3(0.36, -0.06, -0.34)), "pedal", self)
	Game.rode.emit("paddleboat")


func leave_label() -> String:
	return "Step ashore" if _shore() != Vector3.INF else ""


func leave() -> void:
	var s := _shore()
	if s == Vector3.INF:
		Game.say("Too far from shore. Pedal in closer.")
		return
	driver = ""
	speed = 0.0
	Game.player.dismount(s)


func _shore() -> Vector3:
	if Game.lake_depth(Vector2(position.x, position.z)) > 5.0: return Vector3.INF
	var best := Vector3.INF
	for i in 32:
		for r in [1.8, 2.8, 4.0, 5.0]:
			var a := TAU * i / 32.0
			var p := Vector2(position.x + sin(a) * r, position.z + cos(a) * r)
			if Game.standable(p) and (best == Vector3.INF or r < Vector2(best.x - position.x, best.z - position.z).length() - 0.01):
				best = Vector3(p.x, Game.floor_y(p.x, p.y), p.y)
	return best


func _pick() -> void:
	for i in 40:
		var p := Vector2(rng.randf_range(20, 165), rng.randf_range(195, 360))
		if Game.lake_depth(p) > 7.0:
			goal = p
			return


func _process(d: float) -> void:
	_t += d
	var push := 0.0
	var steer := 0.0
	if driver == "you":
		push = Input.get_axis("back", "forward")
		steer = Input.get_axis("right", "left")
	elif driver == "npc":
		var to := goal - Vector2(position.x, position.z)
		if to.length() < 5.0: _pick()
		var e := angle_difference(rotation.y, atan2(to.x, to.y))
		var f := Vector2(position.x, position.z) + Vector2(sin(rotation.y), cos(rotation.y)) * 5.0
		if Game.lake_depth(f) < 2.5: _pick(); steer = 1.0
		else: steer = clampf(e * 1.5, -1, 1)
		push = 0.55
	speed = lerpf(speed, push * (2.1 if push > 0 else 1.0), minf(1.0, d * 0.7))
	yaw_v = lerpf(yaw_v, steer * (0.28 + absf(speed) * 0.20), minf(1.0, d * 1.6))
	rotation.y += yaw_v * d
	var dir := Vector2(sin(rotation.y), cos(rotation.y))
	var next := Vector2(position.x, position.z) + dir * speed * d
	for o in all:
		if o == self: continue
		var away: Vector2 = next - Vector2(o.position.x, o.position.z)
		if away.length() < 2.3 and away.length() > 0.01:
			next += away.normalized() * (2.3 - away.length()) * 0.5
			if driver == "you" and speed > 1.2:
				Game.play_at("splash", global_position, -3, rng.randf_range(0.85, 1.1))
				speed *= 0.3
	if Game.lake_depth(next) > 1.25 and not Game.on_dock(next, 0.9):
		position.x = next.x
		position.z = next.y
	else:
		if absf(speed) > 0.8 and driver == "you": Game.play_at("lap", global_position, 0, 0.8)
		speed *= -0.25
	position.y = Game.water_level + sin(_t * 1.3) * 0.015
	rotation.z = sin(_t * 0.9) * 0.012 + yaw_v * 0.05
	rotation.x = sin(_t * 1.1) * 0.010 - speed * 0.008
	# the paddles: louder and quicker the harder you pedal, trailing off as you glide
	var churn := clampf(maxf(absf(push) * 0.6, 0.0) + absf(speed) * 0.35 + absf(yaw_v) * 0.6, 0.0, 1.0) if driver != "" else 0.0
	_churn = lerpf(_churn, churn, minf(1.0, d * (3.0 if churn > _churn else 1.1)))
	if _paddle == null and _churn > 0.05: _paddle = Game.loop_at("paddle", self, Vector3(0, 0.1, -0.9), -60, 3.0, 45)
	if _paddle:
		_paddle.volume_db = linear_to_db(maxf(_churn, 0.001)) + (0.0 if driver == "you" else -5.0)
		_paddle.pitch_scale = 0.80 + 0.28 * _churn
		_paddle.stream_paused = _churn < 0.03
	_splash -= d
	if driver == "you" and _splash < 0.0 and _churn > 0.15:
		_splash = rng.randf_range(1.6, 4.0)
		Game.play_at("lap", global_position + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)), -9, rng.randf_range(0.85, 1.25), 20)
