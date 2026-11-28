extends SceneTree

const Progress := preload("res://src/scenes/scripts/game_progress.gd")
var room: Node2D

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> bool:
	if not condition:
		printerr("FAIL: ", message)
		quit(1)
	return condition

func settle() -> void:
	for i in 3:
		await process_frame

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func key(code: int, pressed: bool, echo := false, shift := false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	event.echo = echo
	event.shift_pressed = shift
	Input.parse_input_event(event)

func button(device: int, code: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = code
	event.pressed = pressed
	Input.parse_input_event(event)

func axis(device: int, code: int, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = code
	event.axis_value = value
	Input.parse_input_event(event)

func tap_button(device: int, code: int) -> void:
	button(device, code, true)
	await settle()
	button(device, code, false)

func mount_room_fixture() -> Node2D:
	var scene: Node2D = load("res://src/ui/player_setup.tscn").instantiate()
	scene.set_script(load("res://src/tests/scripts/player_setup_probe.gd"))
	root.add_child(scene)
	current_scene = scene
	return scene

func run() -> void:
	# A connection-inventory fixture plus raw events does not prove hardware support.
	await settle()
	Progress.ensure_campaign_loaded()
	Progress.score = 123
	var inventory := Progress.snapshot_inventory()
	var campaign := Progress.completed_levels.duplicate(true)
	var discoveries := Progress.recorded_discoveries.duplicate(true)
	var unlocks := Progress.character_unlocks.duplicate(true)
	room = mount_room_fixture()
	if not check(room.slots == [null, null], "practice starts with two unassigned slots"):
		return
	# Use the real event dispatch path, including deferred scene-safe joins.
	key(KEY_ENTER, true)
	button(0, JOY_BUTTON_START, true)
	await settle()
	key(KEY_ENTER, false)
	button(0, JOY_BUTTON_START, false)
	if not check(room.slots[0] != null and room.slots[1] != null and room.slots[0].device == -1 and room.slots[1].device == 0, "keyboard + controller claim distinct character slots"):
		return
	if not check(not room.join_device(-1) and not room.join_device(1) and not room.join_device(9), "duplicate, full and disconnected device claims rejected"):
		return
	await frames(12)
	var left: CharacterBody2D = room.slots[0].body
	var right: CharacterBody2D = room.slots[1].body
	var left_move: MovementComponent = left.get_node("MovementComponent")
	var right_move: MovementComponent = right.get_node("MovementComponent")
	for property in ["speed", "acceleration", "friction", "jump_velocity", "gravity", "climb_speed", "coyote_time", "jump_buffer_time", "corner_correction_pixels"]:
		if not check(left_move.get(property) == right_move.get(property), "equal ability: " + property):
			return
	key(KEY_D, true)
	await frames(10)
	if not check(left.velocity.x > 150 and is_zero_approx(right.velocity.x), "keyboard movement cannot drive pad character"):
		return
	key(KEY_D, false)
	button(0, JOY_BUTTON_DPAD_LEFT, true)
	await frames(12)
	if not check(right.velocity.x < -150 and is_zero_approx(left.velocity.x), "pad movement cannot drive keyboard character"):
		return
	button(0, JOY_BUTTON_DPAD_LEFT, false)
	# A global action injection is intentionally not a device-owned event.
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	if not check(left.is_on_floor() and right.is_on_floor(), "global action state cannot trigger owned jumps"):
		return
	key(KEY_SPACE, true)
	button(0, JOY_BUTTON_A, true)
	await frames(2)
	if not check(left.velocity.y < -400 and right.velocity.y < -400, "both devices jump through the same movement implementation"):
		return
	await frames(70)
	if not check(left.is_on_floor() and right.is_on_floor(), "held jump does not repeat after landing"):
		return
	key(KEY_SPACE, false)
	button(0, JOY_BUTTON_A, false)
	for climb_key in [KEY_UP, KEY_W]:
		key(climb_key, true)
		await frames(70)
		if not check(left.is_on_floor() and left_move.ladder_contacts == 0, "keyboard player lands on flat ground while holding %s" % OS.get_keycode_string(climb_key)):
			return
		key(KEY_SPACE, true)
		await frames(2)
		if not check(left.velocity.y < -400 and right.is_on_floor(), "Space jumps only the keyboard player while %s remains held" % OS.get_keycode_string(climb_key)):
			return
		await frames(70)
		key(KEY_SPACE, true, true)
		await frames(2)
		if not check(left.is_on_floor(), "Space key echo does not jump while %s remains held" % OS.get_keycode_string(climb_key)):
			return
		key(KEY_SPACE, false)
		key(climb_key, false)
	# Remapping changes only the keyboard adapter, including alternate bindings.
	var settings := root.get_node("GameSettings")
	settings.bind_key("move_right", KEY_E, false)
	key(KEY_D, true)
	await frames(4)
	if not check(is_zero_approx(left.velocity.x), "old remapped key is inactive"):
		return
	key(KEY_D, false)
	key(KEY_E, true)
	await frames(10)
	if not check(left.velocity.x > 150 and is_zero_approx(right.velocity.x), "remapped keyboard remains device isolated"):
		return
	key(KEY_E, false)
	# A room shortcut remapped to gameplay stays gameplay for the owner.
	var left_events := InputMap.action_get_events("move_left")
	settings.bind_key("move_left", KEY_BACKSPACE, false)
	key(KEY_BACKSPACE, true)
	await frames(24)
	key(KEY_BACKSPACE, false)
	if not check(room.slots[0] != null and left.velocity.x < -150 and is_zero_approx(right.velocity.x), "Backspace remapped to move_left moves only the keyboard player"):
		return
	key(KEY_BACKSPACE, true, false, true)
	await settle()
	key(KEY_BACKSPACE, false, false, true)
	if not check(room.slots[0] == null and room.slots[1].body == right, "Shift+Backspace releases only the keyboard slot while the remap is active"):
		return
	button(0, JOY_BUTTON_DPAD_RIGHT, true)
	await frames(10)
	button(0, JOY_BUTTON_DPAD_RIGHT, false)
	if not check(right.velocity.x > 150, "the retained controller player remains controllable"):
		return
	key(KEY_ENTER, true)
	await settle()
	key(KEY_ENTER, false)
	if not check(room.slots[0] != null and room.slots[0].device == -1 and room.slots[1].body == right, "keyboard explicitly rejoins while the remap is active"):
		return
	InputMap.action_erase_events("move_left")
	for event in left_events:
		InputMap.action_add_event("move_left", event)
	var restart_events := InputMap.action_get_events("restart_demo")
	settings.bind_key("restart_demo", KEY_BACKSPACE, false)
	key(KEY_BACKSPACE, true)
	await settle()
	key(KEY_BACKSPACE, false)
	if not check(room.slots[0] == null and room.slots[1].body == right, "a campaign-only Backspace binding does not block keyboard leave"):
		return
	InputMap.action_erase_events("restart_demo")
	for event in restart_events:
		InputMap.action_add_event("restart_demo", event)
	await tap_button(1, JOY_BUTTON_B)
	if not check(current_scene == room and not room.returning, "a connected controller without a slot cannot end occupied practice"):
		return
	for device in [9, 0]:
		# The connection inventory can change before deferred slot removal.
		room.connected.erase(device)
		await tap_button(device, JOY_BUTTON_B)
		if not check(current_scene == room and not room.returning, "a disconnected controller cannot end occupied practice, even with a stale slot"):
			return
	room.connected.append(0)
	button(1, JOY_BUTTON_START, true)
	await settle()
	button(1, JOY_BUTTON_START, false)
	left = room.slots[0].body
	left_move = left.get_node("MovementComponent")
	await frames(12)
	axis(1, JOY_AXIS_LEFT_X, 0.2)
	await frames(4)
	if not check(is_zero_approx(left.velocity.x), "stick deadzone rejects drift"):
		return
	axis(1, JOY_AXIS_LEFT_X, 1.0)
	axis(0, JOY_AXIS_LEFT_X, -1.0)
	await frames(10)
	if not check(left.velocity.x > 150 and right.velocity.x < -150, "two controllers retain independent analog axes"):
		return
	axis(1, JOY_AXIS_LEFT_X, 0.0)
	axis(0, JOY_AXIS_LEFT_X, 0.0)
	button(1, JOY_BUTTON_DPAD_DOWN, true)
	await frames(3)
	if not check(left_move.is_crouching and not right_move.is_crouching, "crouch is per player"):
		return
	button(1, JOY_BUTTON_DPAD_DOWN, false)
	# Physically cross on the floor, away from the ladder/platform.
	left.position = Vector2(150, 480)
	right.position = Vector2(270, 480)
	left.velocity = Vector2.ZERO
	right.velocity = Vector2.ZERO
	axis(1, JOY_AXIS_LEFT_X, 1.0)
	axis(0, JOY_AXIS_LEFT_X, -1.0)
	await frames(24)
	if not check(left.position.x > right.position.x, "players pass through one another while colliding with the floor"):
		return
	axis(1, JOY_AXIS_LEFT_X, 0.0)
	axis(0, JOY_AXIS_LEFT_X, 0.0)
	# Verify the shared ladder registers and moves the owned character only.
	left.position = Vector2(480, 480)
	left.velocity = Vector2.ZERO
	await frames(5)
	button(1, JOY_BUTTON_DPAD_UP, true)
	button(1, JOY_BUTTON_A, true)
	await frames(10)
	if not check(left_move.climbing and left.position.y < 470 and not right_move.climbing, "owned up climbs without moving the other player"):
		return
	button(1, JOY_BUTTON_A, false)
	button(1, JOY_BUTTON_DPAD_UP, false)
	room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	if not check(room.slots[0].control.horizontal() == 0 and room.slots[0].control.climb_axis() == 0 and not room.slots[0].control.wants_jump(), "focus loss neutralizes axes, buttons and jump edges"):
		return
	var focus_y := left.position.y
	await frames(10)
	if not check(left_move.climbing and left.position.y <= focus_y + 0.5, "focus loss keeps the player hanging on the ladder"):
		return
	button(1, JOY_BUTTON_DPAD_UP, true)
	await frames(6)
	if not check(left_move.ladder_contacts > 0 and left_move.climbing and left.position.y < focus_y, "focus loss retains ladder overlaps so fresh up resumes climbing"):
		return
	await frames(70)
	button(1, JOY_BUTTON_DPAD_UP, false)
	button(1, JOY_BUTTON_DPAD_RIGHT, true)
	await frames(18)
	button(1, JOY_BUTTON_DPAD_RIGHT, false)
	if not check(left.position.x > 520.0 and left.position.x < 560.0 and left.is_on_floor() and left.position.y < 360.0, "player climbs from the floor and walks onto the raised platform (position: %s, grounded: %s)" % [left.position, left.is_on_floor()]):
		return
	axis(1, JOY_AXIS_LEFT_X, 1.0)
	axis(0, JOY_AXIS_LEFT_X, -1.0)
	room.connected.erase(1)
	Input.joy_connection_changed.emit(1, false)
	await settle()
	if not check(room.slots[0] == null and room.slots[1].body == right and room.slots[1].control.horizontal() < 0, "disconnect removes only its owner without stealing the other device"):
		return
	room.connected.append(1)
	Input.joy_connection_changed.emit(1, true)
	await settle()
	if not check(room.slots[0] == null, "reconnect requires explicit join"):
		return
	button(1, JOY_BUTTON_START, true)
	await settle()
	button(1, JOY_BUTTON_START, false)
	if not check(room.slots[0].control.horizontal() == 0 and not room.slots[0].control.wants_jump(), "rejoining starts with neutral input"):
		return
	button(0, JOY_BUTTON_BACK, true)
	await settle()
	button(0, JOY_BUTTON_BACK, false)
	if not check(room.slots[1] == null and room.slots[0] != null, "controller leave preserves remaining player"):
		return
	if not check(Progress.snapshot_inventory() == inventory and Progress.completed_levels == campaign and Progress.recorded_discoveries == discoveries and Progress.character_unlocks == unlocks, "practice never changes campaign or attempt records"):
		return
	button(0, JOY_BUTTON_START, true)
	await settle()
	button(0, JOY_BUTTON_START, false)
	if not check(room.slots[0].device == 1 and room.slots[1] != null and room.slots[1].device == 0, "two controller owners are present before returning to the menu"):
		return
	button(0, JOY_BUTTON_B, true)
	for i in 10:
		await settle()
		if current_scene != room:
			break
	button(0, JOY_BUTTON_B, false)
	if not check(current_scene != null and current_scene.scene_file_path == "res://src/ui/front_end.tscn", "controller cancel returns from practice to the solo menu"):
		return
	var menu: Node = current_scene
	var practice_button: Button
	for child in menu.main_panel.get_children():
		if child is Button and child.text == "PRÁCTICA · DOS JUGADORES":
			practice_button = child
	if not check(practice_button != null, "practice is accessible from the main menu"):
		return
	await settle()
	if not check(practice_button.has_focus() and practice_button == menu.practice_button, "returning from practice restores focus to the practice button"):
		return
	button(0, JOY_BUTTON_A, true)
	for i in 10:
		await settle()
		if current_scene != menu:
			break
	button(0, JOY_BUTTON_A, false)
	if not check(current_scene != null and current_scene.scene_file_path == "res://src/ui/player_setup.tscn" and current_scene.slots == [null, null], "controller A on the focused button opens a fresh practice room"):
		return
	key(KEY_ENTER, true)
	await settle()
	key(KEY_ENTER, false)
	if not check(current_scene.slots[0].device == -1, "production connection check permits keyboard join"):
		return
	key(KEY_ESCAPE, true)
	await settle()
	key(KEY_ESCAPE, false)
	if not check(current_scene != null and current_scene.scene_file_path == "res://src/ui/front_end.tscn", "keyboard cancel still returns from practice to the solo menu"):
		return
	for join_first in [false, true]:
		current_scene.free()
		room = mount_room_fixture()
		if join_first:
			await tap_button(0, JOY_BUTTON_START)
			if not check(room.slots[0] != null and room.slots[0].device == 0, "controller joins before leaving the last slot"):
				return
			await tap_button(0, JOY_BUTTON_BACK)
		if not check(room.slots == [null, null], "practice has no owners before controller cancellation"):
			return
		await tap_button(9, JOY_BUTTON_B)
		if not check(current_scene == room and not room.returning, "a disconnected controller cannot cancel an empty room"):
			return
		await tap_button(0, JOY_BUTTON_B)
		if not check(current_scene != null and current_scene.scene_file_path == "res://src/ui/front_end.tscn", "connected B returns to the menu with no owners (previous owner: %s)" % join_first):
			return
	print("PASS: owned input with keyboard + controller and two synthetic controllers; equal abilities, no player collision, safe lifecycle, ladder-to-platform traversal, controller menu entry, keyboard/controller menu return and campaign isolation")
	current_scene.free()
	current_scene = null
	quit(0)
