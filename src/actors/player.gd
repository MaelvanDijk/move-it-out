class_name Player
extends CharacterBody3D

@export var gravity: float = 20.0
@export var mouse_sensitivity: float = 0.0025
@export var max_pitch_degrees: float = 89.0
@export var speed: float = 5.0
@export var accel: float = 30.0
@export var jump_velocity: float = 8.0

var _pitch: float = 0.0

@onready var _camera: Camera3D = $Camera3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event
		rotate_y(-motion.relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, -deg_to_rad(max_pitch_degrees), deg_to_rad(max_pitch_degrees))
		_camera.rotation.x = _pitch

func _physics_process(delta: float) -> void:
	# Jump impulse while grounded; move_and_slide() sets is_on_floor().
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	# Apply gravity only while airborne; move_and_slide() handles floor detection.
	if not is_on_floor():
		velocity += Vector3.DOWN * gravity * delta
	_update_horizontal_velocity(delta)
	move_and_slide()

func _update_horizontal_velocity(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var target_velocity: Vector3 = Vector3.ZERO
	if input_dir != Vector2.ZERO:
		# Camera-relative movement: project the camera's right/forward axes onto the ground plane.
		var wish_dir: Vector3 = _camera.global_basis * Vector3(input_dir.x, 0.0, input_dir.y)
		wish_dir.y = 0.0
		wish_dir = wish_dir.normalized()
		target_velocity = wish_dir * speed
	velocity.x = move_toward(velocity.x, target_velocity.x, accel * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, accel * delta)
