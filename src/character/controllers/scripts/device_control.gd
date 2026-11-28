extends PlayerControl

# Room-owned input never reads Godot's global action state. The keyboard is one
# device (-1); each joypad is identified by its runtime device ID (0 or greater).
const KEYBOARD := -1
const ACTIONS := ["move_left", "move_right", "jump", "crouch", "interact_up"]
const DEADZONE := 0.25
var device := KEYBOARD
var held := {}
var stick := Vector2.ZERO
var jump_pending := false

func _physics_process(_delta: float) -> void:
	# Movement (our parent) consumes the edge first. Expire it even when climbing.
	jump_pending = false

func accepts_independent_jump(_event: InputEvent) -> bool:
	# The room routes events through feed_event so device ownership applies.
	return false

func feed_event(event: InputEvent) -> void:
	if event is InputEventKey:
		if device != KEYBOARD or event.echo:
			return
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		var source := "key_%d" % code
		# Jump-only keys can also jump while a shared climb/jump key is held.
		if not held.has(source) and super.accepts_independent_jump(event):
			jump_pending = true
		var actions: Array[String] = []
		for action in ACTIONS:
			if event.is_action(action):
				actions.append(action)
		_set_held(source, actions, event.pressed)
	elif event is InputEventJoypadButton and event.device == device:
		var actions: Array[String] = []
		match event.button_index:
			JOY_BUTTON_DPAD_LEFT: actions.append("move_left")
			JOY_BUTTON_DPAD_RIGHT: actions.append("move_right")
			JOY_BUTTON_DPAD_UP: actions.append("interact_up")
			JOY_BUTTON_DPAD_DOWN: actions.append("crouch")
			JOY_BUTTON_A: actions.append("jump")
		_set_held("button_%d" % event.button_index, actions, event.pressed)
	elif event is InputEventJoypadMotion and event.device == device:
		if event.axis == JOY_AXIS_LEFT_X:
			stick.x = _axis(event.axis_value)
		elif event.axis == JOY_AXIS_LEFT_Y:
			stick.y = _axis(event.axis_value)

func _set_held(source: String, actions: Array[String], pressed: bool) -> void:
	var was_jumping := _pressed("jump")
	if pressed:
		held[source] = actions
	else:
		held.erase(source)
	if not was_jumping and _pressed("jump"):
		jump_pending = true

func _pressed(action: String) -> bool:
	for actions in held.values():
		if action in actions:
			return true
	return false

func _axis(value: float) -> float:
	return 0.0 if absf(value) <= DEADZONE else signf(value) * (absf(value) - DEADZONE) / (1.0 - DEADZONE)

func horizontal() -> float:
	var digital := float(_pressed("move_right")) - float(_pressed("move_left"))
	return digital if not is_zero_approx(digital) else stick.x

func climb_axis() -> float:
	var digital := float(_pressed("crouch")) - float(_pressed("interact_up"))
	return digital if not is_zero_approx(digital) else stick.y

func wants_crouch() -> bool:
	return _pressed("crouch") or stick.y > 0.5

func wants_jump() -> bool:
	var result := jump_pending
	jump_pending = false
	return result

func clear_input() -> void:
	held.clear()
	stick = Vector2.ZERO
	jump_pending = false

func deactivate() -> void:
	clear_input()
