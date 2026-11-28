extends CharacterBody3D

const SPEED := 4.2
const MOUSE_SENS := 0.0022
var camera: Camera3D
var mobile_move := Vector2.ZERO
var yaw := 0.0
var pitch := 0.0

func _ready() -> void:
	add_to_group("player")
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.65
	capsule.shape = shape
	capsule.position.y = 0.82
	add_child(capsule)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.55, 0)
	camera.fov = 78
	add_child(camera)
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * MOUSE_SENS
		pitch = clamp(pitch - event.relative.y * MOUSE_SENS, -1.25, 1.25)
		rotation.y = yaw
		camera.rotation.x = pitch
	if event is InputEventKey and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(_delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if mobile_move.length() > 0.1:
		input_dir = mobile_move
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var move := (right * input_dir.x + forward * -input_dir.y).normalized()
	velocity.x = move.x * SPEED
	velocity.z = move.z * SPEED
	if not is_on_floor():
		velocity.y -= 18.0 * _delta
	else:
		velocity.y = -0.2
	move_and_slide()
