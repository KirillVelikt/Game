extends CharacterBody3D

const WALK_SPEED := 4.4
const MOUSE_SENSITIVITY := 0.0021
const LOOK_SENSITIVITY := 0.004
var camera: Camera3D
var yaw := 0.0
var pitch := 0.0
var mobile_keys: Dictionary = {}
var touch_look_id := -1
var bob_time := 0.0
var base_camera_height := 1.58

func _ready() -> void:
	_setup_inputs()
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.7
	capsule.shape = shape
	capsule.position.y = 0.85
	add_child(capsule)
	camera = Camera3D.new()
	camera.position = Vector3(0, base_camera_height, 0)
	camera.fov = 78
	add_child(camera)
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _setup_inputs() -> void:
	_bind_key("move_forward", KEY_W)
	_bind_key("move_forward", KEY_UP)
	_bind_key("move_back", KEY_S)
	_bind_key("move_back", KEY_DOWN)
	_bind_key("move_left", KEY_A)
	_bind_key("move_left", KEY_LEFT)
	_bind_key("move_right", KEY_D)
	_bind_key("sprint", KEY_SHIFT)
	_bind_key("move_right", KEY_RIGHT)

func _bind_key(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action, ev)

func set_mobile_key(label: String, pressed: bool) -> void:
	mobile_keys[label] = pressed

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative.x * MOUSE_SENSITIVITY, event.relative.y * MOUSE_SENSITIVITY)
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
			touch_look_id = event.index
		elif not event.pressed and event.index == touch_look_id:
			touch_look_id = -1
	if event is InputEventScreenDrag and event.index == touch_look_id:
		_look(event.relative.x * LOOK_SENSITIVITY, event.relative.y * LOOK_SENSITIVITY)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _look(dx: float, dy: float) -> void:
	yaw -= dx
	pitch = clamp(pitch - dy, -1.22, 1.22)
	rotation.y = yaw
	camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var x := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var z := Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	if mobile_keys.get("◀", false): x -= 1.0
	if mobile_keys.get("▶", false): x += 1.0
	if mobile_keys.get("▲", false): z -= 1.0
	if mobile_keys.get("▼", false): z += 1.0
	var input_dir := Vector2(x, z).limit_length(1.0)
	var direction := (global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var move_speed := WALK_SPEED * (1.55 if Input.is_action_pressed("sprint") or mobile_keys.get("БЕГ", false) else 1.0)
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = -0.15
	move_and_slide()
	if input_dir.length() > 0.1 and is_on_floor():
		bob_time += delta * 9.0
		camera.position.y = base_camera_height + sin(bob_time) * 0.025
	else:
		camera.position.y = lerp(camera.position.y, base_camera_height, delta * 6.0)
