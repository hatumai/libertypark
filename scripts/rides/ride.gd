class_name Ride
extends Node3D
## Shared behaviour for the spinning rides: they run by themselves all afternoon,
## stop when you want on, give you a full ride, then let you off.

enum { RUN, STOPPING, BOARD, RIDE, ENDING }

var ride_name := "ride"
var price := 2.0
var cruise := 0.3          # radians per second
var ride_time := 75.0
var seat_anim := "bench"
var angle := 0.0
var omega := 0.0
var state := RUN
var clock := 0.0
var seats: Array[Node3D] = []
var free_seats: Array[int] = []
var gate := Vector3.ZERO   # where you board and get off, in park coordinates
var seat_off := Transform3D()
var music: AudioStreamPlayer3D
var _seat := -1
var _mounted := false


func finish_setup(label: String) -> void:
	omega = cruise
	var g := Node3D.new()
	add_child(g)
	g.global_position = gate
	Game.add_interact(g, Vector3(0, 1.1, 0), 3.0, func():
		if Game.player.is_mounted() or state != RUN: return ""
		return "%s ($%d)" % [label, int(price)], _ask)


func _ask() -> void:
	if state != RUN or not Game.spend(price): return
	Game.play_at("coin", gate)
	Game.say("Hang on, let me bring it around.", "Ride operator")
	state = STOPPING


## The angle error (radians, signed, wrapped) before the player's seat is at the boarding spot.
func board_error() -> float:
	return 0.0


## The free seat that will reach the boarding spot soonest, with room to brake.
func pick_seat() -> int:
	var best := -1
	var least := 99.0
	for i in free_seats:
		_seat = i
		var left := wrapf(board_error(), 0.35, TAU + 0.35)
		if left < least:
			least = left
			best = i
	return best


func pose(_d: float) -> void:
	pass


func _process(d: float) -> void:
	clock += d
	match state:
		RUN: omega = move_toward(omega, cruise, d * cruise * 0.4)
		STOPPING:
			if _seat < 0: _seat = pick_seat()
			_glide(d)
			if absf(omega) < 0.004 and absf(board_error()) < 0.02:
				omega = 0.0
				state = BOARD
				clock = 0.0
		BOARD:
			omega = 0.0
			if not _mounted:
				Game.player.mount(seats[_seat], seat_off, seat_anim, self)
				_mounted = true
				Game.say(on_board(), "Ride operator", 4.0)
			if clock > 2.5:
				state = RIDE
				clock = 0.0
		RIDE:
			omega = move_toward(omega, cruise, d * cruise * 0.35)
			if clock > ride_time: end_ride()
		ENDING:
			_glide(d)
			if absf(omega) < 0.004 and absf(board_error()) < 0.02:
				omega = 0.0
				if _mounted:
					Game.player.dismount(gate)
					Game.rode.emit(ride_name)
				_mounted = false
				_seat = -1
				state = RUN
				clock = 0.0
	angle = wrapf(angle + omega * d, 0.0, TAU)
	pose(d)


func _glide(d: float) -> void:
	# slow down into the boarding spot without ever reversing
	var left := wrapf(board_error(), 0.0, TAU)
	if left > TAU - 0.03: left = 0.0
	omega = minf(move_toward(omega, cruise, d * cruise * 0.5), left * 0.7 + 0.002)
	if left < 0.012: omega = 0.0


func on_board() -> String:
	return "Keep your hands inside. Here we go."


func end_ride() -> void:
	if state == RIDE: state = ENDING


## Player pressed the leave key while seated.
func leave() -> void:
	if state == RIDE:
		Game.say("All right, next time around.", "Ride operator")
		end_ride()


func leave_label() -> String:
	return "Ask to get off" if state == RIDE else ""


func bulbs(b: MB, a: Vector3, c: Vector3, n: int) -> void:
	for i in n:
		var p := a.lerp(c, (i + 0.5) / n)
		b.b("bulb", p, Vector3(0.05, 0.05, 0.05), [Color(1.0, 0.93, 0.75), Color(1.0, 0.75, 0.45)][i % 2])
