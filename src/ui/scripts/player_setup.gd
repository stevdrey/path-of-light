extends Node2D

const CHARACTER := preload("res://src/character/character.tscn")
const DEVICE_CONTROL := preload("res://src/character/controllers/scripts/device_control.gd")
const LADDER := preload("res://src/scenes/ladder.tscn")
const KEYBOARD := -1
const NAMES := ["Lila · L", "Sol · S"]
var slots: Array = [null, null]
var roster: Label
var notice: Label
var camera: Camera2D
var returning := false

func _ready() -> void:
	_build_room()
	_build_ui()
	Input.joy_connection_changed.connect(_connection_changed)
	get_viewport().size_changed.connect(_resize)
	_resize()
	_refresh_roster()

func _build_room() -> void:
	var background := Polygon2D.new()
	background.polygon = PackedVector2Array([Vector2.ZERO, Vector2(960, 0), Vector2(960, 540), Vector2(0, 540)])
	background.color = Color("17372e")
	background.z_index = -2
	add_child(background)
	_block(Vector2(480, 500), Vector2(960, 40))
	_block(Vector2(-20, 270), Vector2(40, 540))
	_block(Vector2(980, 270), Vector2(40, 540))
	_block(Vector2(480, -20), Vector2(960, 40))
	var ladder := LADDER.instantiate()
	ladder.segments = 2
	ladder.position = Vector2(480, 480)
	add_child(ladder)
	# Movement places the player's feet at the summit when climbing ends.
	var summit := to_local(Vector2(ladder.global_position.x, ladder.get_top_y()))
	var platform_size := Vector2(180, 20)
	var platform := _block(summit + Vector2(0, platform_size.y / 2.0), platform_size)
	platform.collision_layer = 2
	platform.get_node("CollisionShape2D").one_way_collision = true
	camera = Camera2D.new()
	camera.position = Vector2(480, 270)
	add_child(camera)

func _block(at: Vector2, dimensions: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = at
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	shape.shape = rectangle
	body.add_child(shape)
	var visual := Polygon2D.new()
	var half := dimensions / 2.0
	visual.polygon = PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
	visual.color = Color("789769")
	body.add_child(visual)
	add_child(body)
	return body

func _resize() -> void:
	var view := get_viewport_rect().size
	camera.zoom = Vector2.ONE * minf(view.x / 960.0, view.y / 540.0)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	layer.add_child(margin)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)
	for text in ["PRÁCTICA · DOS JUGADORES", "Entrar: Enter / Start    Salir del puesto: Retroceso / Back", "Si Retroceso controla al jugador, usa Mayús + Retroceso para salir del puesto.", "Teclado: controles de Opciones. Mando: palanca/cruceta, A para saltar.", "Lila y Sol usan figuras provisionales. La práctica no guarda progreso."]:
		var label := _label(text)
		box.add_child(label)
	roster = _label("")
	box.add_child(roster)
	notice = _label("")
	box.add_child(notice)
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var back := Button.new()
	back.text = "VOLVER AL MENÚ (Esc / B)"
	# Space / pad A are gameplay jumps, even after mouse or Tab navigation.
	back.focus_mode = Control.FOCUS_NONE
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(_return_to_menu)
	box.add_child(back)

func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", Color("f4e9cf"))
	return label

func _input(event: InputEvent) -> void:
	if returning:
		return
	var keyboard_cancel := event is InputEventKey and event.is_action_pressed("ui_cancel") and not event.is_echo()
	var controller_cancel := false
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		controller_cancel = _device_connected(event.device) and (_slot_for_device(event.device) >= 0 or slots.count(null) == slots.size())
	if keyboard_cancel or controller_cancel:
		_return_to_menu()
		get_viewport().set_input_as_handled()
		return
	var device := KEYBOARD if event is InputEventKey else event.device
	var join := false
	var leave := false
	if event is InputEventKey and not event.echo:
		# Match bindings by physical key; a key remapped to gameplay stays gameplay
		# once the keyboard owns a slot.
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		var gameplay := _is_gameplay_key(event)
		join = event.pressed and code == KEY_ENTER and (not gameplay or _slot_for_device(KEYBOARD) < 0)
		# Reserve the chord so a remapped Backspace still has a separate leave action.
		leave = event.pressed and code == KEY_BACKSPACE and (event.shift_pressed or not gameplay)
	elif event is InputEventJoypadButton:
		join = event.pressed and event.button_index == JOY_BUTTON_START
		leave = event.pressed and event.button_index == JOY_BUTTON_BACK
	if join or leave:
		# Do not add/remove physics bodies in an input callback.
		if join:
			call_deferred("join_device", device)
		else:
			_neutralize(device)
			call_deferred("leave_device", device)
		get_viewport().set_input_as_handled()
		return
	for slot in slots:
		if slot != null:
			slot.control.feed_event(event)

func _is_gameplay_key(event: InputEvent) -> bool:
	for action in DEVICE_CONTROL.ACTIONS:
		if event.is_action(action):
			return true
	return false

func join_device(device: int) -> bool:
	if not is_inside_tree() or returning or device < KEYBOARD or _slot_for_device(device) >= 0:
		return false
	if device >= 0 and not _device_connected(device):
		return false
	var index := slots.find(null)
	if index < 0:
		notice.text = "Los dos puestos están ocupados. Sal de uno para cambiar de dispositivo."
		return false
	var body: CharacterBody2D = CHARACTER.instantiate()
	body.name = "Player%d" % (index + 1)
	body.position = Vector2(240 + index * 480, 480)
	body.collision_mask = 3
	body.add_to_group("player")
	var control: Node = body.get_node("MovementComponent/PlayerControl")
	control.set_script(DEVICE_CONTROL)
	control.device = device
	# Both slots instantiate exactly the same physics/animation scene. Identity
	# is a temporary marker, not final protagonist artwork or an unlock.
	var marker := Polygon2D.new()
	marker.position.y = -112
	marker.polygon = PackedVector2Array([Vector2(-10, 0), Vector2(0, -14), Vector2(10, 0)]) if index == 0 else PackedVector2Array([Vector2(-9, -14), Vector2(9, -14), Vector2(9, 0), Vector2(-9, 0)])
	marker.color = Color("e6b8f2") if index == 0 else Color("ffd87c")
	body.add_child(marker)
	add_child(body)
	var movement: MovementComponent = body.get_node("MovementComponent")
	movement.use_player_control()
	for other in slots:
		if other != null:
			body.add_collision_exception_with(other.body)
			other.body.add_collision_exception_with(body)
	slots[index] = {"device": device, "body": body, "control": control}
	notice.text = ""
	_refresh_roster()
	return true

func _device_connected(device: int) -> bool:
	return device in Input.get_connected_joypads()

func _slot_for_device(device: int) -> int:
	for index in slots.size():
		if slots[index] != null and slots[index].device == device:
			return index
	return -1

func _neutralize(device: int) -> void:
	var index := _slot_for_device(device)
	if index >= 0:
		slots[index].control.clear_input()
		# Focus loss does not relocate the body: retain its Area2D overlaps.
		slots[index].body.get_node("MovementComponent").clear_input_intent()
		slots[index].body.velocity = Vector2.ZERO

func leave_device(device: int) -> void:
	var index := _slot_for_device(device)
	if index < 0:
		return
	_neutralize(device)
	var body: CharacterBody2D = slots[index].body
	for other in slots:
		if other != null and other.body != body:
			other.body.remove_collision_exception_with(body)
	remove_child(body)
	body.queue_free()
	slots[index] = null
	notice.text = ""
	_refresh_roster()

func _connection_changed(device: int, connected: bool) -> void:
	if not connected:
		_neutralize(device)
		call_deferred("leave_device", device)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		# A missed release after alt-tab must never leave a character moving.
		for slot in slots:
			if slot != null:
				_neutralize(slot.device)

func _refresh_roster() -> void:
	var lines: PackedStringArray = []
	var pads := 0
	for index in slots.size():
		var owner := "Libre"
		if slots[index] != null:
			var device: int = slots[index].device
			# Number pads by slot order; runtime device IDs are not contiguous.
			if device != KEYBOARD:
				pads += 1
			owner = "Teclado" if device == KEYBOARD else "Mando %d" % pads
		lines.append("%s: %s" % [NAMES[index], owner])
	roster.text = "    |    ".join(lines)

func _return_to_menu() -> void:
	if returning:
		return
	returning = true
	for slot in slots:
		if slot != null:
			_neutralize(slot.device)
	call_deferred("_finish_return")

func _finish_return() -> void:
	get_tree().root.set_meta("skip_intro_splash", true)
	get_tree().root.set_meta("focus_practice", true)
	var error := get_tree().change_scene_to_file("res://src/ui/front_end.tscn")
	if error != OK:
		returning = false
		get_tree().root.remove_meta("focus_practice")
		notice.text = "No se pudo abrir el menú. Reintenta."
