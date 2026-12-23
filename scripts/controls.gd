class_name Controls
extends RefCounted
## Keyboard, mouse and gamepad bindings in one place.

const KEYS := {
	"forward": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
	"jog": [KEY_SHIFT], "jump": [KEY_SPACE], "use": [KEY_E], "toss": [KEY_F], "view": [KEY_V], "camcorder": [KEY_C],
	"discman": [KEY_Q], "track": [KEY_R], "pause": [KEY_ESCAPE], "photo": [KEY_P],
}
const PAD := {
	"use": JOY_BUTTON_X, "jump": JOY_BUTTON_A, "jog": JOY_BUTTON_LEFT_STICK, "toss": JOY_BUTTON_B, "view": JOY_BUTTON_Y,
	"camcorder": JOY_BUTTON_DPAD_UP, "discman": JOY_BUTTON_DPAD_DOWN, "track": JOY_BUTTON_DPAD_RIGHT, "pause": JOY_BUTTON_START,
}
const AXES := {"forward": [JOY_AXIS_LEFT_Y, -1], "back": [JOY_AXIS_LEFT_Y, 1], "left": [JOY_AXIS_LEFT_X, -1], "right": [JOY_AXIS_LEFT_X, 1]}
const HELP := [
	["W A S D", "Walk, pedal, steer"], ["Mouse", "Look around"], ["Shift", "Jog"], ["Space", "Jump"],
	["E", "Use, talk, get on, get off"], ["F", "Toss popcorn"], ["Q", "Discman on / off"], ["R", "Next track"],
	["V", "First or third person"], ["C", "Camcorder"], ["P", "Save a photo"], ["Esc", "Pause"],
	["At the bongos", "Left click low, right click high, Space slap, F bass"],
]


static func setup() -> void:
	for a in KEYS:
		if not InputMap.has_action(a): InputMap.add_action(a, 0.25)
		for k in KEYS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
	for a in PAD:
		var e := InputEventJoypadButton.new()
		e.button_index = PAD[a]
		InputMap.action_add_event(a, e)
	for a in AXES:
		var e := InputEventJoypadMotion.new()
		e.axis = AXES[a][0]
		e.axis_value = AXES[a][1]
		InputMap.action_add_event(a, e)
