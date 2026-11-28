extends SceneTree
const DeviceControl = preload("res://src/character/controllers/scripts/device_control.gd")
var failed := false
func check(value: bool, message: String) -> void:
	if not value:
		failed = true
		printerr("FAIL: ", message)
func key(control: Node, code: int, pressed: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	control.feed_event(event)
func button(control: Node, device: int, code: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = code
	event.pressed = pressed
	control.feed_event(event)
func axis(control: Node, device: int, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = value
	control.feed_event(event)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var keyboard = DeviceControl.new()
	var pad = DeviceControl.new()
	pad.device = 8
	key(keyboard, KEY_D, true)
	key(keyboard, KEY_RIGHT, true)
	key(keyboard, KEY_D, false)
	check(keyboard.horizontal() == 1.0, "releasing one of two equivalent keys preserves held movement")
	key(keyboard, KEY_RIGHT, false)
	check(keyboard.horizontal() == 0.0, "last equivalent release clears movement")
	key(keyboard, KEY_SPACE, true)
	check(keyboard.wants_jump(), "initial jump edge")
	key(keyboard, KEY_SPACE, true, true)
	check(not keyboard.wants_jump(), "key echo produces no new edge")
	key(keyboard, KEY_UP, true)
	check(not keyboard.wants_jump(), "second mapped jump source does not retrigger held jump")
	key(keyboard, KEY_SPACE, false)
	check(not keyboard.wants_jump(), "releasing one source does not create an edge")
	key(keyboard, KEY_UP, false)
	key(keyboard, KEY_SPACE, true)
	check(keyboard.wants_jump(), "fresh press after all releases produces a jump")
	button(pad, 7, JOY_BUTTON_A, true)
	axis(pad, 7, 1.0)
	key(pad, KEY_D, true)
	check(not pad.wants_jump() and pad.horizontal() == 0.0, "foreign pad and keyboard never control pad owner")
	axis(pad, 8, -1.0)
	button(pad, 8, JOY_BUTTON_DPAD_RIGHT, true)
	check(pad.horizontal() == 1.0, "digital source overrides opposing analog source")
	button(pad, 8, JOY_BUTTON_DPAD_RIGHT, false)
	check(pad.horizontal() == -1.0, "digital release restores still-held analog source")
	button(pad, 8, JOY_BUTTON_A, true)
	pad.clear_input()
	check(pad.horizontal() == 0.0 and not pad.wants_jump(), "clear removes axes and jump edges")
	keyboard.free()
	pad.free()
	if not failed:
		print("PASS: independent adapter multiple-source releases, jump edges/echo, foreign-device rejection, digital/analog precedence and clear")
	quit(1 if failed else 0)
