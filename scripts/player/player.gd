extends CharacterBody3D
## You. Walks, jogs, rides things, sits at the bongos. First person by default with a visible body.

const WALK := 2.9
const JOG := 5.8
const EYE := 0.075          # eyes above the head bone
var yaw := 0.0
var pitch := 0.0
var third := false
var cam: Camera3D
var body: Dictionary
var active := false          # false while the title screen is up
var sens := Game.look_speed
var seat: Node3D             # what we are riding
var seat_xf: Transform3D
var ride: Object
var look := 0.0              # head turn while seated
var crowd: Node
var bongos: Node
var near: Dictionary = {}
var near_talk: Dictionary = {}   # someone in earshot while seated on a ride or boat
var chatting := false
var _gest := 0.0
var _was_third := false
var jogging := false
var _anim := ""
var _step := 0.0
var _land := false
var _head := -1
var _neck := -1
var _ease := 1.0
var _from := Transform3D()
var _dist3 := 3.0
var _edge_said := -20000


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.88
	add_child(cs)
	floor_max_angle = deg_to_rad(52)
	floor_snap_length = 0.4
	cam = Camera3D.new()
	cam.near = 0.06
	cam.far = 60000
	cam.fov = 70
	cam.top_level = true
	add_child(cam)
	Game.player = self
	wear(Game.player_look)


func wear(who: String) -> void:
	Game.player_look = who
	if body: body.root.queue_free()
	body = People.make(who)
	add_child(body.root)
	_head = body.skel.find_bone("Head")
	_neck = body.skel.find_bone("Neck")
	_anim = ""
	for m in body.root.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 0
	_headphones()
	_play("stand2")


func _headphones() -> void:
	var b := MB.new()
	var arc := []
	for i in 13:
		var a := lerpf(-1.45, 1.45, i / 12.0)
		arc.append(Vector3(sin(a) * 0.092, 0.075 + cos(a) * 0.125, 0.015))
	b.path("gloss", arc, 0.005, Color(0.08, 0.08, 0.09), 6)
	for s in [-1, 1]:
		b.tube("cloth", Vector3(s * 0.082, 0.085, 0.015), Vector3(s * 0.100, 0.085, 0.015), 0.030, 0.030, Color(0.05, 0.05, 0.05), 12)
		b.tube("gloss", Vector3(s * 0.100, 0.085, 0.015), Vector3(s * 0.108, 0.085, 0.015), 0.024, 0.020, Color(0.75, 0.76, 0.78), 12)
	body.phones = People.hold(body, "Head", b.mesh())
	var d := MB.new()
	d.lathe("gloss", Transform3D(Basis(Vector3.FORWARD, -PI / 2 + 0.1), Vector3.ZERO), [[0.0, -0.014], [0.062, -0.014], [0.068, 0.0], [0.062, 0.014], [0.0, 0.016]], Color(0.20, 0.36, 0.62), 22)
	d.lathe("metal", Transform3D(Basis(Vector3.FORWARD, -PI / 2 + 0.1), Vector3.ZERO), [[0.03, 0.0165], [0.0, 0.0165]], Color(0.8, 0.8, 0.82), 16)
	body.disc = People.hold(body, "Hips", d.mesh(), Transform3D(Basis(), Vector3(0.185, 0.06, 0.02)))
	body.phones.visible = false


func is_mounted() -> bool:
	return seat != null


func mount(node: Node3D, xf: Transform3D, anim: String, owner_: Object) -> void:
	_from = global_transform
	seat = node
	seat_xf = xf
	ride = owner_
	look = 0.0
	pitch = -0.05
	_ease = 0.0
	velocity = Vector3.ZERO
	_play(anim, 1.0, 0.0)


func dismount(at: Vector3) -> void:
	yaw = atan2(cam.global_basis.z.x, cam.global_basis.z.z)
	seat = null
	ride = null
	rotation = Vector3.ZERO
	global_position = at + Vector3(0, 0.06, 0)
	scale = Vector3.ONE
	_play("stand2")


func _play(a: String, sp := 1.0, blend := 0.22) -> void:
	var ap: AnimationPlayer = body.anim
	ap.speed_scale = sp
	if a == _anim: return
	_anim = a
	ap.play(a, blend)


func _unhandled_input(e: InputEvent) -> void:
	if not active: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_turn(-e.relative.x * sens, -e.relative.y * sens)
	elif e.is_action_pressed("use"): use()
	elif e.is_action_pressed("talk") and not (bongos and bongos.playing):
		if seat and near_talk: near_talk.do.call()
		elif not seat and near and near.node is NPC: near.do.call()
	elif e.is_action_pressed("view") and not (bongos and bongos.playing): third = not third
	elif e.is_action_pressed("toss") and not (bongos and bongos.playing): _toss()


func _turn(dx: float, dy: float) -> void:
	if seat: look = clampf(look + dx, -2.6, 2.6)
	else: yaw += dx
	pitch = clampf(pitch + dy, -1.35, 1.35)


func label_of(i: Dictionary) -> String:
	return i.label.call() if i.label is Callable else i.label


func use() -> void:
	if seat:
		if ride and ride.has_method("leave"): ride.leave()
	elif near: near.do.call()


## Do a move where you stand, seen from outside, then carry on.
func gesture(a: String, secs: float) -> void:
	if seat: return
	if _gest <= 0.0: _was_third = third
	third = true
	_gest = secs
	_play(a, 1.0, 0.3)


func _toss() -> void:
	if Game.bag.popcorn <= 0:
		if Game.bag.slush > 0:
			Game.bag.slush -= 1
			Game.money_changed.emit()
			Game.say(["Too fast. Your whole forehead goes white and quiet for a second. Worth it.", "Cherry, all the way down to your shoes.", "The straw makes the noise that means it's over."].pick_random())
			return
		if Game.bag.snowcone > 0:
			Game.bag.snowcone -= 1
			Game.money_changed.emit()
			Game.say("Cold, red, gone in four bites.")
		else: Game.say("Nothing to toss. The stand by the rides sells popcorn.")
		return
	Game.bag.popcorn -= 1
	Game.money_changed.emit()
	var f := -cam.global_basis.z
	f.y = 0
	get_parent().get_node("Wildlife").toss(cam.global_position + Vector3(0, -0.25, 0), f.normalized() * 3.4 + Vector3(0, 2.2, 0))


func _find_near() -> void:
	near = {}
	near_talk = {}
	if chatting: return
	var best := 1e9
	var f := -cam.global_basis.z
	for i in Game.interactables:
		if not is_instance_valid(i.node): continue
		if seat and not i.node is NPC: continue
		var p: Vector3 = i.node.global_position + i.off
		var d := p - (global_position + Vector3(0, 1.1, 0))
		var flat := Vector2(d.x, d.z).length()
		if flat > i.r or absf(d.y) > (3.6 if seat else 2.6): continue
		var facing := Vector2(d.x, d.z).normalized().dot(Vector2(f.x, f.z).normalized())
		if flat > 0.9 and facing < 0.35: continue
		if label_of(i) == "": continue
		var score := flat - facing * 1.2 + (0.7 if i.node is NPC else 0.0)
		if score < best:
			best = score
			if seat: near_talk = i
			else: near = i


func _physics_process(d: float) -> void:
	if not active: return
	if seat: return
	var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if pad.length() > 0.18: _turn(-pad.x * d * 2.6, -pad.y * d * 2.0)
	var v := Input.get_vector("left", "right", "forward", "back") if not chatting else Vector2.ZERO
	if _gest > 0.0:
		_gest -= d
		if _gest <= 0.0 or v.length() > 0.3:
			_gest = 0.0
			third = _was_third
	jogging = Input.is_action_pressed("jog") and v.y < 0.1 and v.length() > 0.3
	var b := Basis(Vector3.UP, yaw)
	var want := b * Vector3(v.x, 0, v.y) * (JOG if jogging else WALK) * Game.pace
	velocity.x = move_toward(velocity.x, want.x, d * 14.0)
	velocity.z = move_toward(velocity.z, want.z, d * 14.0)
	if is_on_floor():
		if Input.is_action_just_pressed("jump") and not chatting: velocity.y = 3.6
	else: velocity.y -= 9.8 * d
	_people_push(d)
	var old := global_position
	move_and_slide()
	# the pond and pool are for boats, ducks and swimmers
	if not Game.standable(Vector2(global_position.x, global_position.z)):
		if Game.standable(Vector2(global_position.x, old.z)): global_position.z = old.z
		elif Game.standable(Vector2(old.x, global_position.z)): global_position.x = old.x
		else:
			global_position.x = old.x
			global_position.z = old.z
	if active and not Game.EDGE.has_point(Vector2(global_position.x, global_position.z)):
		var e := Game.EDGE
		global_position.x = clampf(global_position.x, e.position.x, e.end.x)
		global_position.z = clampf(global_position.z, e.position.y, e.end.y)
		if Time.get_ticks_msec() > _edge_said + 20000:
			_edge_said = Time.get_ticks_msec()
			Game.say("That's far enough. Everything you want today is back at the park.", "", 5.0)
	var fy := Game.floor_y(global_position.x, global_position.z)
	if global_position.y < fy - 0.5: global_position.y = fy + 0.05
	var sp := Vector2(global_position.x - old.x, global_position.z - old.z).length() / d
	if sp > 0.4 and is_on_floor():
		_step += sp * d
		if _step > (1.75 if jogging else 1.05):
			_step = 0.0
			_foot(jogging)
	if is_on_floor() and not _land: _foot(true)
	_land = is_on_floor()
	if sp > 0.3:
		var a := "jog" if sp > 3.6 or jogging else ("walk2" if sp > 1.45 else "walk")
		_play(a, clampf(sp / float(People.info(a).speed), 0.6, 2.0) * (-1.0 if v.y > 0.4 else 1.0))
		var facing := atan2(velocity.x, velocity.z) + (PI if v.y > 0.4 else 0.0) if third else yaw + PI
		body.root.rotation.y = lerp_angle(body.root.rotation.y, facing, minf(1.0, d * 9.0))
	elif _gest <= 0.0:
		_play("stand2")
		if not third: body.root.rotation.y = lerp_angle(body.root.rotation.y, yaw + PI, minf(1.0, d * 6.0))


func _foot(hard: bool) -> void:
	var s := "grass" if not Game.indoors(global_position) and Game.surface(global_position.x, global_position.z) in ["grass", "dirt"] and not Game.on_dock(Vector2(global_position.x, global_position.z)) else "hard"
	Game.play_at("step_%s%d" % [s, randi() % 4], global_position, -13 if hard else -18, randf_range(0.92, 1.08), 12)


func _people_push(d: float) -> void:
	if crowd == null: return
	for n in crowd.npcs:
		var away: Vector3 = global_position - n.global_position
		if absf(away.y) > 1.5: continue
		away.y = 0
		var l := away.length()
		if l < 0.55 and l > 0.001: velocity += away / l * (0.55 - l) * 160.0 * d


func _process(d: float) -> void:
	if seat:
		var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if active and pad.length() > 0.18: _turn(-pad.x * d * 2.6, -pad.y * d * 2.0)
		_ease = minf(1.0, _ease + d * 1.6)
		var t := seat.global_transform.orthonormalized() * seat_xf
		var k := smoothstep(0.0, 1.0, _ease)
		global_transform = _from.interpolate_with(t, k) if k < 1.0 else t
		body.root.rotation.y = 0.0
		if ride is PaddleBoat: body.anim.speed_scale = clampf(absf(ride.speed) * 0.9, 0.0, 2.0)
		elif ride is Ride and _anim == "bike": body.anim.speed_scale = 0.0
	if bongos and bongos.playing: bongos.pose(body, d)
	else: body.anim.advance(d)
	if active:
		_camera(d)
		_find_near()


func _camera(d: float) -> void:
	var skel: Skeleton3D = body.skel
	skel.set_bone_pose_scale(_neck, Vector3.ONE)
	var head: Transform3D = skel.global_transform * skel.get_bone_global_pose(_head)
	var up := global_basis.y if seat else Vector3.UP
	var f := (body.root as Node3D).global_basis.z
	var eye := head.origin + up * EYE + f * 0.10
	var rot := Basis(Vector3.UP, yaw)
	if bongos and bongos.playing: eye = global_transform * Vector3(0, 0.93, 0.21)
	if seat: rot = global_basis.orthonormalized() * Basis(Vector3.UP, PI + look)
	rot = rot * Basis(Vector3.RIGHT, pitch)
	if third:
		skel.set_bone_pose_scale(_neck, Vector3.ONE)
		var c := global_position + up * (1.45 if not seat else 1.35)
		var back := rot * Vector3(0.35, 0.25, 1).normalized()
		var want := 2.9 if not seat else 3.6
		var q := PhysicsRayQueryParameters3D.create(c, c + back * (want + 0.2))
		q.exclude = [get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if hit and not seat: want = maxf(0.6, c.distance_to(hit.position) - 0.2)
		_dist3 = lerpf(_dist3, want, 1.0 if want < _dist3 else minf(1.0, d * 4.0))
		var p := c + back * _dist3
		p.y = maxf(p.y, Game.h(p.x, p.z) + 0.25)
		cam.global_transform = Transform3D(rot, p)
	else:
		# hide our own head, keep the rest so you can look down at your shoes
		skel.set_bone_pose_scale(_neck, Vector3.ONE * 0.001)
		var e := eye
		if not seat:
			# steadier than the raw animation, still a little bounce
			var base := global_position + Vector3(0, float(People.cast[Game.player_look].h) * 0.925, 0) + f * 0.12
			e = base.lerp(eye, 0.22)
		var old := cam.global_position
		if not seat and old.distance_to(e) < 0.6: e.y = lerpf(old.y, e.y, minf(1.0, d * 16.0))
		cam.global_transform = Transform3D(rot, e)
	cam.h_offset = lerpf(cam.h_offset, 0.42 if chatting and not third and not seat else 0.0, minf(1.0, d * 5.0))
	if body.phones: body.phones.visible = third and Discman.is_on()
	if body.disc: body.disc.visible = third
