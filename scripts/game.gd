extends Node
## Shared state: map data, money, bag, interactables, the drum circle's beat clock and quality.

signal message(text: String, who: String, secs: float)
signal money_changed
signal found(what: String)
signal loaded                    # a saved afternoon has been put back
signal rode(what: String)        # finished a ride, took a boat out, had a snow cone

const START_CASH := 20.0
## Drum circle tempo. The recorded loop and every drumming animation use this.
const BPM := 108.0
const BEAT := 60.0 / BPM

## Boat dock, from the pier drawn on the map: shore end, water end, width.
const DOCK := [Vector2(31.0, 187.0), Vector2(41.5, 197.0)]
const DOCK_W := 3.0

enum Quality { LOW, MEDIUM, HIGH }

var quality: int = Quality.MEDIUM
## Walking speed multiplier and mouse look speed, both set in the menu.
var pace := 1.0
var look_speed := 0.0022
var data: Dictionary
var heights: PackedFloat32Array
var gx0 := 0.0
var gz0 := 0.0
var gstep := 2.0
var gnx := 0
var gnz := 0
var water_level := 0.0
## The streets around the park: map data and its own height grid and masks.
var town: Dictionary
var town_h: PackedFloat32Array
var town_a: Image
var town_b: Image
const EDGE := Rect2(-494, -723, 987, 1378)   # you can walk one block out from the park
var mask_a: Image
var mask_b: Image
var cash := START_CASH
var bag := {"popcorn": 0, "snowcone": 0, "tickets": 0, "slush": 0}
var interactables: Array[Dictionary] = []
var player: Node3D
var talk: Node                    # the conversation screen
var keys := {}                    # names of the keys you carry
var staff := {}                   # people inside buildings that other things need to find
var places: Dictionary            # buildings you can walk into and bird exhibits
var rooms: Array[Dictionary] = [] # floors of buildings you can walk into
var finds: Array[String] = []     # little things people have given you
var once := {}                    # things that can only be picked up one time
var extra := {}                   # anything else worth keeping in the saved game
var player_look := "bandtee"
var lake: PackedVector2Array
var islands: Array[PackedVector2Array] = []
var calm := false                 # softer version of the strange part of the afternoon
## 0 = an ordinary Sunday. trip.gd drives this and every world shader reads it.
var trip := 0.0:
	set(v):
		trip = v
		RenderingServer.global_shader_parameter_set("trip", v)

var _t0 := 0.0


func _enter_tree() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		quality = cfg.get_value("video", "quality", Quality.MEDIUM)
		pace = cfg.get_value("play", "pace", 1.0)
		look_speed = cfg.get_value("play", "look_speed", 0.0022)
		calm = cfg.get_value("play", "calm", false)
	elif RenderingServer.get_video_adapter_type() != RenderingDevice.DEVICE_TYPE_DISCRETE_GPU:
		quality = Quality.LOW
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--quality="):
			quality = int(a.get_slice("=", 1))
	load_map()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("video", "quality", quality)
	cfg.set_value("play", "pace", pace)
	cfg.set_value("play", "look_speed", look_speed)
	cfg.set_value("play", "calm", calm)
	cfg.save("user://settings.cfg")


func load_map() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/park.json"))
	heights = FileAccess.get_file_as_bytes("res://assets/data/height.bin").to_float32_array()
	var g: Dictionary = data.grid
	gx0 = g.x0
	gz0 = g.z0
	gnx = int(g.nx)
	gnz = int(g.nz)
	gstep = g.step
	water_level = data.water
	mask_a = (load("res://assets/data/mask_a.png") as Texture2D).get_image()
	mask_b = (load("res://assets/data/mask_b.png") as Texture2D).get_image()
	places = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/places.json"))
	town = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/town.json"))
	town_h = FileAccess.get_file_as_bytes("res://assets/data/town_h.bin").to_float32_array()
	town_a = (load("res://assets/data/town_a.png") as Texture2D).get_image()
	town_b = (load("res://assets/data/town_b.png") as Texture2D).get_image()
	for im in [mask_a, mask_b, town_a, town_b]:
		if im.is_compressed():
			im.decompress()
	for f in data.features:
		if f.kind == "lake":
			lake = pts(f.xz)
			for h in f.holes:
				islands.append(pts(h))


static func pts(a: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q in a:
		p.append(Vector2(q[0], q[1]))
	if p.size() > 1 and p[0].distance_to(p[-1]) < 0.01:
		p.remove_at(p.size() - 1)
	return p


## A key, a ticket or anything else that opens a door.
func take_key(k: String, what: String) -> void:
	if keys.has(k): return
	keys[k] = true
	finds.append(what)
	found.emit(what)


func in_park(x: float, z: float) -> bool:
	return x >= gx0 and z >= gz0 and x <= gx0 + (gnx - 1) * gstep and z <= gz0 + (gnz - 1) * gstep


func h(x: float, z: float) -> float:
	if in_park(x, z): return _height(heights, gx0, gz0, gnx, gnz, x, z)
	return _height(town_h, town.grid.x0, town.grid.z0, int(town.grid.nx), int(town.grid.nz), x, z)


func _height(H: PackedFloat32Array, x0: float, z0: float, nx: int, nz: int, x: float, z: float) -> float:
	var fx := clampf((x - x0) / gstep, 0.0, nx - 1.001)
	var fz := clampf((z - z0) / gstep, 0.0, nz - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	fx -= ix
	fz -= iz
	var i := iz * nx + ix
	# same triangle split as the ground mesh
	var a := H[i]
	var b := H[i + 1]
	var c := H[i + nx]
	var d := H[i + nx + 1]
	if fx + fz < 1.0:
		return a + (b - a) * fx + (c - a) * fz
	return d + (c - d) * (1.0 - fx) + (b - d) * (1.0 - fz)


func at(x: float, z: float, up := 0.0) -> Vector3:
	return Vector3(x, h(x, z) + up, z)


func _mask(im: Image, x: float, z: float) -> Color:
	var px := clampi(int((x - gx0) * 4.0), 0, im.get_width() - 1)
	var pz := clampi(int((z - gz0) * 4.0), 0, im.get_height() - 1)
	return im.get_pixel(px, pz)


func _town_mask(im: Image, x: float, z: float) -> Color:
	var px := clampi(int((x - town.grid.x0) * town.grid.px), 0, im.get_width() - 1)
	var pz := clampi(int((z - town.grid.z0) * town.grid.px), 0, im.get_height() - 1)
	return im.get_pixel(px, pz)


func indoors(p: Vector3) -> bool:
	for r in rooms:
		var q: Vector3 = r.inv * p
		if absf(q.x) < r.half.x and absf(q.z) < r.half.y and q.y > -0.5 and q.y < 7.0: return true
	return false


## asphalt, concrete, dirt, grass or water
func surface(x: float, z: float) -> String:
	var here := in_park(x, z)
	var m := _mask(mask_a, x, z) if here else _town_mask(town_a, x, z)
	if m.a > 0.5: return "water"
	if m.b > 0.5: return "dirt"
	if m.g > 0.5: return "concrete"
	if m.r > 0.5: return "asphalt"
	if (_mask(mask_b, x, z) if here else _town_mask(town_b, x, z)).r > 0.5: return "asphalt"
	return "grass"


## Signed meters from the lake edge: positive = on open water.
func lake_depth(p: Vector2) -> float:
	var d := _edge(lake, p)
	if not Geometry2D.is_point_in_polygon(p, lake): d = -d
	for isl in islands:
		var e := _edge(isl, p)
		if Geometry2D.is_point_in_polygon(p, isl): e = -e
		d = minf(d, e)
	return d


func dock_y() -> float:
	return maxf(water_level + 0.42, h(DOCK[0].x, DOCK[0].y) + 0.03)


func on_dock(p: Vector2, grow := 0.0) -> bool:
	var a: Vector2 = DOCK[0]
	var d: Vector2 = DOCK[1] - a
	var t := (p - a).dot(d.normalized())
	return t > -1.6 - grow and t < d.length() + grow and absf((p - a).dot(d.normalized().orthogonal())) < DOCK_W * 0.5 + grow


## Can a person stand here? (grass, path or dock, not water)
func standable(p: Vector2) -> bool:
	return on_dock(p, -0.15) or surface(p.x, p.y) != "water"


func floor_y(x: float, z: float) -> float:
	return maxf(h(x, z), dock_y()) if on_dock(Vector2(x, z), -0.1) else h(x, z)


func _edge(poly: PackedVector2Array, p: Vector2) -> float:
	var best := 1e9
	for i in poly.size():
		var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		best = minf(best, p.distance_squared_to(q))
	return sqrt(best)


func drop_interacts(node: Node) -> void:
	interactables = interactables.filter(func(i): return i.node != node)


func start_beat() -> void:
	_t0 = Time.get_ticks_usec() / 1e6


## Nudge the beat clock toward the drum recording, which loops every `length` seconds.
func sync_beat(audio_t: float, length: float) -> void:
	var now := Time.get_ticks_usec() / 1e6 - _t0
	var err := wrapf(audio_t - now, -length * 0.5, length * 0.5)
	_t0 -= err if absf(err) > 0.12 else err * 0.03


## Beats since the circle started.
func beat() -> float:
	return (Time.get_ticks_usec() / 1e6 - _t0) / BEAT


func say(text: String, who := "", secs := 4.0) -> void:
	message.emit(text, who, secs)


func spend(amount: float) -> bool:
	if cash + 0.001 < amount:
		say("You check your pocket. $%.2f is not going to cover it." % cash)
		return false
	cash -= amount
	money_changed.emit()
	return true


## node: moves with the prompt. label/action may be Callables so the prompt can change.
func add_interact(node: Node3D, offset: Vector3, radius: float, label: Variant, action: Callable) -> void:
	interactables.append({"node": node, "off": offset, "r": radius, "label": label, "do": action})


func sound(name: String) -> AudioStream:
	return load("res://assets/audio/%s.ogg" % name)


func play_at(name: String, pos: Vector3, db := 0.0, pitch := 1.0, range_m := 40.0) -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = sound(name)
	p.volume_db = db
	p.pitch_scale = pitch
	p.max_distance = range_m
	p.bus = &"World"
	get_tree().current_scene.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()


func loop_at(name: String, parent: Node3D, pos: Vector3, db: float, unit: float, range_m: float) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var s: AudioStreamOggVorbis = sound(name)
	s.loop = true
	p.stream = s
	p.volume_db = db
	p.unit_size = unit
	p.max_distance = range_m
	p.bus = &"World"
	p.position = pos
	parent.add_child(p)
	p.play()
	return p
