extends Node3D
## Builds the park, shows the title screen, then lets you walk in.

var menu: Node
var hud: Node
var player: CharacterBody3D
var title_cam: Camera3D
var _t := 0.0
var _show: Dictionary
var _loading: CanvasLayer


func _ready() -> void:
	for b in ["World", "Music", "UI"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	Controls.setup()
	_splash()
	await get_tree().process_frame
	await get_tree().process_frame
	_build()
	_loading.queue_free()
	for a in OS.get_cmdline_user_args():
		if a in ["--shots", "--play", "--stills", "--count"]:
			add_child(load("res://tools_dev/%s.gd" % a.substr(2)).new())


func _add(path: String, nm: String, parent: Node = self) -> Node:
	var n: Node = load("res://scripts/%s.gd" % path).new()
	n.name = nm
	parent.add_child(n)
	return n


func _build() -> void:
	var t := Time.get_ticks_msec()
	People.library()
	var world := _add("world/world", "World")
	world.build()
	_add("world/structures", "Structures").build()
	_add("world/town", "Town").build()
	_add("world/traffic", "Traffic").build()
	var crowd := _add("people/crowd", "Crowd")
	crowd.build()
	Store.open(self)
	Hall.open_all(self)
	_add("world/aviary", "Aviary").build(crowd)
	_add("people/neighbors", "Neighbors").build(crowd)
	_add("rides/rides", "Rides").build(crowd)
	_add("world/wildlife", "Wildlife").build(crowd)
	_add("people/playground", "Playground").build(crowd)
	_add("world/sounds", "Sounds").build()
	var bongos := _add("player/bongos", "Bongos")
	bongos.build(crowd)
	Game.loop_at("wind", self, Vector3(0, 12, 0), -20, 200, 2000)
	Game.loop_at("crowd", self, Game.at(83, 112, 1.5), -13, 8, 70)
	player = _add("player/player", "Player")
	player.crowd = crowd
	player.bongos = bongos
	var disc := _add("player/discman", "Discman")
	hud = _add("ui/hud", "Hud")
	hud.bongos = bongos
	hud.discman = disc
	_add("ui/talk_ui", "Talk")
	_add("ui/book", "Book")
	_add("ui/club", "Club")
	_add("world/trip", "Trip").build()
	_add("world/evening", "Evening").build()
	Quests.cast(self)
	crowd.give_voices()
	GLColors.fix(self)
	world.mirror.tag(self)
	# start on the promenade north of the rides, drums already audible to the east
	player.global_position = Game.at(9, 90, 0.1)
	player.yaw = PI + 0.98
	title_cam = Camera3D.new()
	title_cam.far = 60000
	title_cam.fov = 52
	add_child(title_cam)
	menu = _add("ui/menu", "Menu")
	menu.world = world
	menu.start.connect(_start)
	menu.carry_on.connect(_carry_on)
	menu.look_changed.connect(_show_look)
	_show_look(Game.player_look)
	title_cam.current = true
	print("built in ms: ", Time.get_ticks_msec() - t)


func _splash() -> void:
	_loading = CanvasLayer.new()
	_loading.layer = 20
	add_child(_loading)
	var r := ColorRect.new()
	r.color = Color8(250, 238, 208)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading.add_child(r)
	# same picture as the engine's startup screen, so one turns into the other
	var l := TextureRect.new()
	l.texture = load("res://assets/splash.png")
	l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading.add_child(l)
	var sub := Label.new()
	sub.text = "Finding parking..."
	sub.add_theme_font_override("font", load("res://assets/fonts/barlow-600.woff2"))
	sub.add_theme_font_size_override("font_size", 24)
	sub.add_theme_color_override("font_color", Color8(28, 36, 84))
	sub.set_anchors_preset(Control.PRESET_FULL_RECT)
	sub.offset_top = 480
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading.add_child(sub)


## The chosen look stands in front of the drum circle on the title screen.
func _show_look(who: String) -> void:
	if _show: _show.root.queue_free()
	_show = People.make(who)
	add_child(_show.root)
	_show.root.position = Game.at(62.5, 100.5)
	_show.root.rotation.y = -2.35
	_show.anim.play("nod")
	Game.player_look = who


func _carry_on() -> void:
	if not Save.read():
		_start()
		return
	Game.player_look = Save.peek().look
	menu.started = true
	_enter()
	Game.say("Right where you left it.", "", 4.0)
	_go()


func _enter() -> void:
	player.wear(Game.player_look)
	_show.root.queue_free()
	_show = {}
	title_cam.queue_free()
	player.cam.current = true
	Save.on = true


func _start() -> void:
	if not menu.started:
		menu.started = true
		Save.new_game()
		_enter()
		Game.say("Follow the drums, or don't. Nobody is in a hurry.", "", 6.0)
		get_tree().create_timer(25.0, false).timeout.connect(func():
			if Quests.active().is_empty() and not Game.talk.npc: Game.say("You could use some extra cash. Maybe somebody has a dollar for the bus?", "", 7.0))
	_go()


func _go() -> void:
	menu.visible = false
	player.active = true
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _pause() -> void:
	player.active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Save.write()
	menu.show_page("pause")
	get_tree().paused = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and menu and menu.started and player.active and not OS.get_cmdline_user_args().has("--play"): _pause()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") and player and player.active:
		_pause()
		get_viewport().set_input_as_handled()


func _process(d: float) -> void:
	_t += d
	if _show and is_instance_valid(title_cam):
		_show.anim.advance(d)
		var p := Game.at(60.6, 98.3, 1.55)
		title_cam.look_at_from_position(p + Vector3(sin(_t * 0.15) * 0.12, sin(_t * 0.2) * 0.05, 0), Game.at(64.5, 101.0, 1.15))
