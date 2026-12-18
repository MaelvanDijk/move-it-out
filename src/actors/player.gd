class_name Player
extends CharacterBody3D

@export var gravity: float = 20.0
@export var mouse_sensitivity: float = 0.0025
@export var max_pitch_degrees: float = 89.0

var _pitch: float = 0.0

@onready var _camera: Camera3D = $Camera3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event
		# Horizontal mouse look rotates the body (yaw); vertical tilts the camera (pitch).
		rotate_y(-motion.relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, -deg_to_rad(max_pitch_degrees), deg_to_rad(max_pitch_degrees))
		_camera.rotation.x = _pitch

func _physics_process(delta: float) -> void:
	# Apply gravity only while airborne; move_and_slide() handles floor detection.
	if not is_on_floor():
		velocity += Vector3.DOWN * gravity * delta
	move_and_slide()