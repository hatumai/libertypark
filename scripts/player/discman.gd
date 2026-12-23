class_name Discman
extends Node
## Your CD player: muffles the park a little and skips if you jog too long.

const TRACKS := [["track1", "Cottonwood Dub"], ["track2", "Slow Pedal"], ["track3", "Third Eye Sunday"], ["track4", "Boat Dock Summer"]]
static var inst: Discman
var on := false
var track := 0
var pos := 0.0
var shake := 0.0
var skipping := 0
var _p: AudioStreamPlayer
var _skip_t := 0.0
var _duck := 0.0


static func is_on() -> bool:
	return inst != null and inst.on


func _ready() -> void:
	inst = self
	_p = AudioStreamPlayer.new()
	_p.bus = &"Music"
	_p.finished.connect(next)
	add_child(_p)
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 20000
	AudioServer.add_bus_effect(AudioServer.get_bus_index("World"), lp)


func toggle() -> void:
	on = not on
	Game.play_at("click", Game.player.global_position + Vector3(0, 1, 0), -8)
	if on:
		_p.stream = Game.sound(TRACKS[track][0])
		_p.play(pos)
	else:
		pos = _p.get_playback_position()
		_p.stop()


func next() -> void:
	track = (track + 1) % TRACKS.size()
	pos = 0.0
	if on:
		_p.stream = Game.sound(TRACKS[track][0])
		_p.play()


func at() -> float:
	return _p.get_playback_position() if on else pos


func _unhandled_input(e: InputEvent) -> void:
	if not Game.player or not Game.player.active: return
	if e.is_action_pressed("discman"): toggle()
	elif e.is_action_pressed("track"): next()


func _process(d: float) -> void:
	_duck = move_toward(_duck, 1.0 if on else 0.0, d * 2.0)
	var i := AudioServer.get_bus_index("World")
	AudioServer.set_bus_volume_db(i, -11.0 * _duck)
	(AudioServer.get_bus_effect(i, 0) as AudioEffectLowPassFilter).cutoff_hz = lerpf(20000.0, 1500.0, sqrt(_duck))
	if not on: return
	# ten second skip protection, as printed on the lid
	shake = clampf(shake + (d if Game.player.jogging else -d * 2.0), 0.0, 14.0)
	_skip_t -= d
	if shake > 10.0 and skipping == 0 and _skip_t < 0.0: skipping = randi_range(3, 6)
	if skipping > 0 and _skip_t < 0.0:
		skipping -= 1
		_skip_t = 0.17 if skipping > 0 else randf_range(1.5, 4.0)
		_p.seek(maxf(0.0, _p.get_playback_position() - 0.17))
