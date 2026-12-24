extends Node3D
## The open pair of bongos at the circle. Hits near the beat build groove; groove wakes up the circle.

const HITS := {"low": ["bongo_low", 0, 1.0], "high": ["bongo_high", 1, 1.0], "slap": ["bongo_slap", 1, 1.0], "bass": ["bongo_bass", 0, 1.0]}
var playing := false
var groove := 0.0
var hush := 0.0               # the evening turns the whole circle down
var best := 0.0
var last := {}               # for the HUD: name, err, time
var marks: Array = []        # recent hits [beat, kind, good]
var hand := [0.0, 0.0]
var full: AudioStreamPlayer3D
var low: AudioStreamPlayer3D
var crowd: Node
var _cheer := 0.0
var _players := {}
var _n := 0
var _said := 0


func build(crowd_: Node) -> void:
	crowd = crowd_
	var c := Vector2(Game.data.pit[0], Game.data.pit[1])
	var p := c + Vector2(sin(3.9), cos(3.9)) * 7.6
	position = Game.at(p.x, p.y)
	rotation.y = atan2(c.x - p.x, c.y - p.y)
	var b := MB.new()
	for i in 2:
		var x := [-0.105, 0.10][i] as float
		var r := [0.108, 0.092][i] as float
		var xf := Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(x * -1.0, 0.08, 0.34))
		b.lathe("wood", xf, [[r * 0.82, 0.0], [r, 0.10], [r * 0.97, 0.18]], Color(0.50, 0.24, 0.11), 22)
		b.lathe("metal", xf, [[r + 0.004, 0.150], [r + 0.009, 0.160], [r + 0.004, 0.172]], Color(0.82, 0.82, 0.82), 22)
		b.lathe("cloth", xf, [[r, 0.176], [r * 0.97, 0.186], [0.0, 0.187]], Color(0.90, 0.84, 0.72), 22)
		for k in 4:
			var a := TAU * k / 4 + 0.4
			b.tube("metal", xf * Vector3(sin(a) * (r + 0.008), 0.05, cos(a) * (r + 0.008)), xf * Vector3(sin(a) * (r + 0.008), 0.17, cos(a) * (r + 0.008)), 0.004, 0.004, Color(0.8, 0.8, 0.8), 5)
	b.b("wood", Vector3(0, 0.18, 0.34), Vector3(0.06, 0.09, 0.05), Color(0.4, 0.2, 0.1))
	b.b("cloth", Vector3(0, 0.03, 0.0), Vector3(0.55, 0.06, 0.45), Color(0.50, 0.20, 0.36))
	b.node(self)
	Game.add_interact(self, Vector3(0, 0.5, 0.2), 2.4, func(): return "" if playing else "Sit down and play the bongos", sit)
	low = Game.loop_at("drums_low", self, Vector3(0, 1, 7.6), 0.0, 9.0, 260.0)
	full = Game.loop_at("drums_full", self, Vector3(0, 1, 7.6), -4.0, 9.0, 260.0)
	Game.start_beat()
	for k in HITS:
		var s := AudioStreamPlayer.new()
		s.stream = Game.sound(HITS[k][0])
		s.bus = &"World"
		s.max_polyphony = 6
		add_child(s)
		_players[k] = s


func sit() -> void:
	playing = true
	groove = 0.12
	marks.clear()
	Game.player.third = false
	Game.player.mount(self, Transform3D(), "bongo", self)
	Game.player.pitch = -0.70
	Game.player.cam.fov = 92
	Game.say("Lock in with the big drum. Left click low, right click high, Space slap, F bass.", "", 6.0)


func leave_label() -> String:
	return "" if Evening.busy() else "Get up"


func leave() -> void:
	if Evening.busy(): return
	playing = false
	Game.player.cam.fov = 70
	Game.player.dismount(global_transform * Vector3(0, 0, -0.9))
	Game.say(["Nice. The seat stays warm for you.", "They were nodding along. Best groove %d%%." % int(best * 100)][int(best > 0.3)])


func hit(kind: String) -> void:
	_players[kind].pitch_scale = randf_range(0.985, 1.015)
	_players[kind].play()
	var h: int = HITS[kind][1]
	if marks.size() and Game.beat() - marks[-1][0] < 0.55 and marks[-1][3] == h: h = 1 - h
	hand[h] = 1.0
	var b := Game.beat()
	var err := (b * 4.0 - roundf(b * 4.0)) / 4.0 * Game.BEAT     # seconds from the nearest sixteenth
	var on8 := absf(b * 2.0 - roundf(b * 2.0)) < 0.22
	var good := absf(err) < 0.042
	groove = clampf(groove + ((0.040 if on8 else 0.028) if good else -0.045), 0.0, 1.0)
	best = maxf(best, groove)
	last = {"kind": kind, "good": good, "err": err, "t": b}
	marks.append([b, kind, good, h])
	if marks.size() > 40: marks.pop_front()
	_n += 1


func _unhandled_input(e: InputEvent) -> void:
	if not playing or not Game.player.active: return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT: hit("low")
		elif e.button_index == MOUSE_BUTTON_RIGHT: hit("high")
	elif e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_LEFT_SHOULDER: hit("low")
		elif e.button_index == JOY_BUTTON_RIGHT_SHOULDER: hit("high")
		elif e.button_index == JOY_BUTTON_A: hit("slap")
		elif e.button_index == JOY_BUTTON_B: hit("bass")
	elif e.is_action_pressed("jump") and not e.is_echo(): hit("slap")
	elif e.is_action_pressed("toss") and not e.is_echo(): hit("bass")


## Drives the arms by hand: rest pose from the bongo clip, plus a tap on each hit.
func pose(body: Dictionary, d: float) -> void:
	var ap: AnimationPlayer = body.anim
	ap.speed_scale = 0.0
	ap.advance(d)
	var sk: Skeleton3D = body.skel
	for i in 2:
		hand[i] = maxf(0.0, hand[i] - d * 7.5)
		var lift := sin(clampf(1.0 - hand[i], 0.0, 1.0) * PI) * float(hand[i] > 0.0)
		var bn := sk.find_bone(["LeftForeArm", "RightForeArm"][i])
		var par := sk.get_bone_global_pose(sk.get_bone_parent(bn)).basis.get_rotation_quaternion()
		var swing := Quaternion(Vector3.RIGHT, -0.45 * lift)
		sk.set_bone_pose_rotation(bn, par.inverse() * swing * par * sk.get_bone_pose_rotation(bn))


func _process(d: float) -> void:
	# keep the shared beat clock on the actual audio
	if full and full.playing:
		var t := full.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
		Game.sync_beat(t, full.stream.get_length())
	if playing:
		if marks.size() and Game.beat() - marks[-1][0] > 3.0: groove = maxf(0.0, groove - d * 0.05)
	else: groove = maxf(0.0, groove - d * 0.03)
	full.volume_db = lerpf(-9.0, 1.0, groove) + hush
	low.volume_db = hush
	_cheer -= d
	if groove > 0.8 and _cheer < 0.0 and not Evening.busy():
		_cheer = 14.0
		Game.play_at("crowd", global_position + global_basis.z * 5, 2.0, 1.1)
		var L := ["Yes! There it is!", "Somebody has been practicing.", "Stay there, stay right there!", "That is church, right there."]
		Game.say(L[_said % L.size()], "Dread drummer", 3.0)
		_said += 1
	for n in crowd.dancers: n.p.anim.speed_scale = 1.0 if n.beat_locked else lerpf(0.9, 1.35, groove)
