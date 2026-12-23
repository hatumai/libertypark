class_name Discman
extends Node
## Your CD player: muffles the park a little and skips if you jog too long.

## The CD that comes with the game: file, title, level in dB.
const CD := [
	["state_street_skank", "State Street Skank", 0.0], ["crate_on_ninth", "Crate on Ninth", 0.0],
	["two_sets_past_midnight", "Two Sets Past Midnight", 0.0], ["cottonwood_letters", "Cottonwood Letters", 0.0],
	["mirrorball_basement", "Mirrorball Basement", 0.0], ["hill_north_of_the_pond", "Hill North of the Pond", 0.0],
	["track1", "Cottonwood Dub", -2.5], ["track2", "Slow Pedal", -2.0], ["track3", "Third Eye Sunday", -2.0], ["track4", "Boat Dock Summer", -1.5]]
## The player's own songs (mp3, ogg, wav) go here and play before the CD above.
const OWN_DIR := "user://my_music"
static var inst: Discman
var on := false
var tracks: Array = []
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
	load_tracks()
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 20000
	AudioServer.add_bus_effect(AudioServer.get_bus_index("World"), lp)


func toggle() -> void:
	on = not on
	Game.play_at("click", Game.player.global_position + Vector3(0, 1, 0), -8)
	if on:
		var now: Array = tracks[track] if not tracks.is_empty() else []
		load_tracks()
		var i := tracks.find(now)
		if i < 0:
			i = 0
			pos = 0.0
		track = i
		_start()
	else:
		pos = _p.get_playback_position()
		_p.stop()


func next() -> void:
	track = (track + 1) % tracks.size()
	pos = 0.0
	if on: _start()


func title() -> String:
	return tracks[track][1]


## Own songs first, in file name order, then the CD. Looked at again each time the Discman is switched on.
func load_tracks() -> void:
	var had_own := not tracks.is_empty() and str(tracks[0][0]).begins_with(OWN_DIR)
	var own := []
	DirAccess.make_dir_recursive_absolute(OWN_DIR)
	var files := Array(DirAccess.get_files_at(OWN_DIR))
	files.sort_custom(func(a, b): return a.naturalnocasecmp_to(b) < 0)
	for f: String in files:
		if f.get_extension().to_lower() in ["mp3", "ogg", "wav"]: own.append([OWN_DIR.path_join(f), f.get_basename().replace("_", " "), 0.0])
	tracks = own + CD
	if not own.is_empty() and not had_own and pos == 0.0: track = 0


func _stream(path: String) -> AudioStream:
	if not path.begins_with(OWN_DIR): return Game.sound(path)
	match path.get_extension().to_lower():
		"mp3": return AudioStreamMP3.load_from_file(path)
		"ogg": return AudioStreamOggVorbis.load_from_file(path)
		"wav": return AudioStreamWAV.load_from_file(path)
	return null


func _start() -> void:
	# a file that will not open is passed over; the CD at the end of the list always plays
	for i in tracks.size():
		var s := _stream(tracks[track][0])
		if s and s.get_length() > 0.0:
			_p.stream = s
			_p.volume_db = tracks[track][2]
			_p.play(pos)
			return
		track = (track + 1) % tracks.size()
		pos = 0.0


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
