extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func frames(count: int) -> void:
	for i in count:
		await physics_frame
func button(pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = JOY_BUTTON_DPAD_UP
	event.pressed = pressed
	Input.parse_input_event(event)
func run() -> void:
	var room = load("res://src/ui/player_setup.tscn").instantiate()
	room.set_script(load("res://src/tests/scripts/player_setup_probe.gd"))
	root.add_child(room)
	current_scene = room
	room.join_device(0)
	var body: CharacterBody2D = room.slots[0].body
	var movement: MovementComponent = body.get_node("MovementComponent")
	body.position = Vector2(480, 480)
	await frames(8)
	print("BEFORE_FOCUS contacts=",movement.ladder_contacts," floor=",body.is_on_floor()," position=",body.position)
	button(true)
	await frames(8)
	button(false)
	print("PRECONDITION climbing=",movement.climbing," contacts=",movement.ladder_contacts," position=",body.position)
	room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await frames(30)
	print("AFTER_FOCUS contacts=",movement.ladder_contacts," floor=",body.is_on_floor()," position=",body.position)
	button(true)
	await frames(8)
	print("RETRY_CLIMB climbing=",movement.climbing," contacts=",movement.ladder_contacts," position=",body.position)
	var broken := not movement.climbing and movement.ladder_contacts == 0
	button(false)
	room.free()
	current_scene=null
	quit(1 if broken else 0)
