extends CanvasLayer
## Title screen and pause menu.

signal start
signal carry_on
const CREAM := Color(0.98, 0.94, 0.84)
const INK := Color(0.13, 0.10, 0.08)
const POPPY := Color(0.93, 0.40, 0.18)
const LOOKS := [["bandtee", "Band tee"], ["tiered", "Tiered skirt"], ["hippie", "Tie-dye"], ["raver", "Raver"], ["skater", "Skater"], ["drumgirl", "Drummer"], ["dreadman", "Dreads"], ["college", "College"], ["halter", "Halter top"], ["poly", "Aloha shirt"]]
const QUAL := ["Low", "Medium", "High"]

var started := false
var root: Control
var pages := {}
var look := 0
var hud: Node
var world: Node
var _theme: Theme
var _look_label: Label
var _first: Button
var _pockets: Label
var _saved: Button
signal look_changed(who: String)


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_theme = Theme.new()
	_theme.default_font = load("res://assets/fonts/barlow-600.woff2")
	_theme.default_font_size = 22
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var b := StyleBoxFlat.new()
		b.bg_color = {"normal": Color(INK, 0.0), "hover": POPPY, "pressed": POPPY.darkened(0.2), "focus": Color(CREAM, 0.0), "disabled": Color(0, 0, 0, 0)}[st]
		b.set_corner_radius_all(8)
		b.content_margin_left = 14
		b.content_margin_right = 14
		b.content_margin_top = 5
		b.content_margin_bottom = 5
		if st == "focus":
			b.border_color = CREAM
			b.set_border_width_all(2)
		_theme.set_stylebox(st, "Button", b)
	_theme.set_color("font_color", "Button", CREAM)
	_theme.set_color("font_hover_color", "Button", Color.WHITE)
	_theme.set_color("font_color", "Label", CREAM)
	root = Control.new()
	root.theme = _theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var shade := TextureRect.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.10, 0.06, 0.05, 0.82))
	g.gradient.set_color(1, Color(0.10, 0.06, 0.05, 0.0))
	g.fill_to = Vector2(0.62, 0)
	shade.texture = g
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	_main()
	_controls()
	_credits()
	show_page("main")


func _page(id: String, w := 440.0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left = 64
	v.offset_right = 64 + w
	v.offset_top = 40
	v.offset_bottom = -40
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	root.add_child(v)
	pages[id] = v
	return v


func _btn(p: Node, text: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(f)
	p.add_child(b)
	return b


func _label(p: Node, text: String, size: int, font := "", col := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if font: l.add_theme_font_override("font", load("res://assets/fonts/%s.woff2" % font))
	p.add_child(l)
	return l


func _main() -> void:
	for id in ["main", "pause"]:
		var v := _page(id)
		if id == "main":
			v.offset_top = 14
			v.offset_bottom = -14
			v.add_theme_constant_override("separation", 3)
			var logo := TextureRect.new()
			logo.texture = load("res://assets/logo.png")
			logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
			logo.custom_minimum_size.y = 250 if not Save.exists() else 170
			v.add_child(logo)
		else: _label(v, "Paused", 52, "shrikhand-400")
		var sub := _label(v, "Salt Lake City. Sunday, July 16, 2000, a little after five.", 18, "barlow-400", Color(1.0, 0.82, 0.58))
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(_gap(6))
		if id == "main":
			if Save.exists():
				_btn(v, "Carry on", func(): carry_on.emit())
				_label(v, "      " + Save.about(), 15, "barlow-400", Color(1.0, 0.82, 0.58))
			_first = _btn(v, "Walk in" if not Save.exists() else "Start a new afternoon", func(): start.emit())
			if Save.exists(true):
				var old := _btn(v, "Go back to the one before", func():
					Save.swap()
					carry_on.emit())
				old.tooltip_text = Save.about(true)
			var h := HBoxContainer.new()
			v.add_child(h)
			_btn(h, "<", func(): _pick(-1)).tooltip_text = "Previous look"
			_look_label = _label(h, LOOKS[0][1], 22)
			_look_label.custom_minimum_size.x = 170
			_look_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_btn(h, ">", func(): _pick(1)).tooltip_text = "Next look"
		else:
			_pockets = _label(v, "", 17, "barlow-400")
			_pockets.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_btn(v, "Back to the park", func(): start.emit())
			_saved = _btn(v, "Save", func(): _saved.text = "Saved" if Save.write() else "Couldn't save here")
			_saved.tooltip_text = "The game also saves by itself all the time."
		var looks := HBoxContainer.new()
		v.add_child(looks)
		var q: Button
		q = _btn(looks, "", func():
			Game.quality = (Game.quality + 1) % 3
			Game.save_settings()
			world.apply_quality()
			_refresh())
		q.name = "Quality"
		_slider(v, "Volume", 0.0, 1.0, 0.9, func(x): AudioServer.set_bus_volume_db(0, linear_to_db(maxf(x, 0.0001))))
		_slider(v, "Look speed", 0.0006, 0.005, Game.look_speed, func(x):
			Game.look_speed = x
			Game.player.sens = x
			Game.save_settings())
		_slider(v, "Walk speed", 0.5, 1.6, Game.pace, func(x):
			Game.pace = x
			Game.save_settings())
		var cb := _btn(looks, "", func():
			Game.calm = not Game.calm
			Game.save_settings()
			_refresh())
		cb.name = "Calm"
		cb.tooltip_text = "Gentler colors and movement whenever the picture gets strange. Nothing in the game flashes."
		var row0 := HBoxContainer.new()
		v.add_child(row0)
		_btn(row0, "Full screen", func(): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN))
		_btn(row0, "Add your own music", func():
			DirAccess.make_dir_recursive_absolute(Discman.OWN_DIR)
			OS.shell_open(ProjectSettings.globalize_path(Discman.OWN_DIR))).tooltip_text = "Opens a folder. Put mp3, ogg or wav files in it and the Discman plays them first."
		var row := HBoxContainer.new()
		v.add_child(row)
		_btn(row, "Controls", func(): show_page("controls"))
		_btn(row, "Credits and licenses", func(): show_page("credits"))
		_btn(v, "Quit", func():
			Save.write()
			get_tree().quit())
	_refresh()


func _slider(p: Node, text: String, a: float, b: float, v: float, f: Callable) -> void:
	var h := HBoxContainer.new()
	p.add_child(h)
	h.add_child(_gap(6, true))
	_label(h, text, 22).custom_minimum_size.x = 130
	var s := HSlider.new()
	s.min_value = a
	s.max_value = b
	s.step = (b - a) / 100.0
	s.value = v
	s.custom_minimum_size = Vector2(190, 30)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(f)
	h.add_child(s)


func _gap(n: float, wide := false) -> Control:
	var x := Control.new()
	x.custom_minimum_size = Vector2(n, 0) if wide else Vector2(0, n)
	return x


func _refresh() -> void:
	for id in ["main", "pause"]:
		if pages.has(id): (pages[id].find_child("Quality", true, false) as Button).text = "Graphics: " + QUAL[Game.quality]
		if pages.has(id): (pages[id].find_child("Calm", true, false) as Button).text = "Effects: " + ("calmer" if Game.calm else "full")


func _pick(n: int) -> void:
	look = posmod(look + n, LOOKS.size())
	_look_label.text = LOOKS[look][1]
	look_changed.emit(LOOKS[look][0])


func _controls() -> void:
	var v := _page("controls", 640)
	_label(v, "Controls", 52, "shrikhand-400")
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 28)
	g.add_theme_constant_override("v_separation", 5)
	v.add_child(g)
	for r in Controls.HELP:
		_label(g, r[0], 20, "", Color(1.0, 0.82, 0.58))
		_label(g, r[1], 20, "barlow-400")
	v.add_child(_gap(10))
	_btn(v, "Back", _back)


func _credits() -> void:
	var v := _page("credits", 760)
	_label(v, "Credits", 52, "shrikhand-400")
	var s := ScrollContainer.new()
	s.custom_minimum_size.y = 470
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(s)
	var l := _label(s, FileAccess.get_file_as_string("res://CREDITS.txt") + _engine_parts(), 17, "barlow-400")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn(v, "Back", _back)


func _back() -> void:
	show_page("pause" if started else "main")


func show_page(id: String) -> void:
	visible = true
	if id == "pause": _saved.text = "Save"
	if id == "pause": _pockets.text = "In your pockets: " + (", ".join(Game.finds) if Game.finds.size() else "lint. Talk to people.") + "\n" + Quests.log_text()
	for k in pages: pages[k].visible = k == id
	for b in pages[id].find_children("*", "Button", true, false):
		if b.text != "<":
			b.grab_focus()
			break


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"):
		if visible and started:
			if pages.pause.visible: start.emit()
			else: show_page("pause")
			get_viewport().set_input_as_handled()


## Godot's own third-party notices, which have to travel with the game.
func _engine_parts() -> String:
	var t := "\nLIBRARIES INSIDE THE ENGINE\n"
	for c in Engine.get_copyright_info():
		for p in c.parts: t += "%s: %s. License: %s\n" % [c.name, ", ".join(p.copyright), p.license]
	return t
