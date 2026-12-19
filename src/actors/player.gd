class_name Player
extends CharacterBody3D

@export var gravity: float = 20.0
@export var mouse_sensitivity: float = 0.0025
@export var max_pitch_degrees: float = 89.0
@export var speed: float = 5.0
@export var accel: float = 30.0
@export var jump_velocity: float = 8.0
@export var grab_range: float = 3.0
@export var hand_distance: float = 1.5
@export var grab_stiffness: float = 100.0
@export var grab_damping: float = 8.0
@export var grab_max_force: float = 300.0
@export var max_distance: float = 3.0
@export var max_throw_speed: float = 12.0

# Physics layer 4 "Held" (bit value 8). While held, a prop is moved to this
# layer with an empty mask so it collides with nothing: grabbing can never
# launch the player or shove the world around.
const HELD_LAYER: int = 8
# Length of the downward ray used to reject props the player stands on.
const SELF_GRAB_RAY_LENGTH: float = 2.5

var _pitch: float = 0.0
var _target: RigidBody3D = null
var _held: RigidBody3D = null
var _held_layer: int = 0
var _held_mask: int = 0
var _highlight_material: StandardMaterial3D
var _anchor_velocity: Vector3 = Vector3.ZERO
var _prev_anchor_position: Vector3 = Vector3.ZERO
var _anchor_tracked: bool = false

@onready var _camera: Camera3D = $Camera3D
@onready var _hand_anchor: Marker3D = $Camera3D/HandAnchor

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_highlight_material = StandardMaterial3D.new()
	_highlight_material.albedo_color = Color(0.35, 1.0, 0.45, 1.0)
	# The anchor is a child of the camera, so it inherits the camera's
	# rotation and stays hand_distance meters in front of the view.
	_hand_anchor.position = Vector3(0.0, 0.0, -hand_distance)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event.is_action_pressed("grab"):
		_toggle_grab()
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event
		rotate_y(-motion.relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, -deg_to_rad(max_pitch_degrees), deg_to_rad(max_pitch_degrees))
		_camera.rotation.x = _pitch

func _notification(what: int) -> void:
	# Free the mouse when the window loses focus (e.g. alt-tab).
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	# Jump impulse while grounded; move_and_slide() sets is_on_floor().
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	# Apply gravity only while airborne; move_and_slide() handles floor detection.
	if not is_on_floor():
		velocity += Vector3.DOWN * gravity * delta
	_update_horizontal_velocity(delta)
	move_and_slide()
	_update_target()
	_apply_grab_force()
	_track_anchor_velocity(delta)

func _update_horizontal_velocity(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var target_velocity: Vector3 = Vector3.ZERO
	if input_dir != Vector2.ZERO:
		# Body-relative movement: the body only yaws, so looking up/down never slows walking.
		var wish_dir: Vector3 = global_basis * Vector3(input_dir.x, 0.0, input_dir.y)
		wish_dir.y = 0.0
		wish_dir = wish_dir.normalized()
		target_velocity = wish_dir * speed
	velocity.x = move_toward(velocity.x, target_velocity.x, accel * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, accel * delta)

func _update_target() -> void:
	if _target != null and not is_instance_valid(_target):
		_target = null
	var new_target := _find_grab_target()
	if new_target == _target:
		return
	_set_highlight(_target, false)
	_target = new_target
	_set_highlight(_target, true)

func _toggle_grab() -> void:
	# Toggle grab: one press picks up the prop under the crosshair, the next
	# press drops it. The held prop is kept even when the crosshair looks away.
	if _held != null and is_instance_valid(_held):
		_throw(_held)
		_end_hold()
	elif _target != null:
		_begin_hold(_target)
	else:
		_held = null

func _begin_hold(body: RigidBody3D) -> void:
	# Take the prop off the physics layers while it is held (see HELD_LAYER);
	# the original layer/mask are saved so they can be restored on release.
	_held = body
	_held_layer = body.collision_layer
	_held_mask = body.collision_mask
	body.collision_layer = HELD_LAYER
	body.collision_mask = 0

func _end_hold() -> void:
	# Put the prop back on its own layers.
	if _held != null and is_instance_valid(_held):
		_held.collision_layer = _held_layer
		_held.collision_mask = _held_mask
	_held = null

func _throw(body: RigidBody3D) -> void:
	# Release throws the prop along the hand anchor's recent velocity,
	# capped by max_throw_speed. Impulse = velocity change * mass.
	var throw_velocity := _anchor_velocity.limit_length(max_throw_speed)
	body.apply_impulse(throw_velocity * body.mass)

func _track_anchor_velocity(delta: float) -> void:
	# Remember how fast the hand anchor moves (mouse look + walking) so the
	# release impulse uses the anchor's recent velocity.
	var anchor_position := _hand_anchor.global_position
	if _anchor_tracked and delta > 0.0:
		_anchor_velocity = (anchor_position - _prev_anchor_position) / delta
	_prev_anchor_position = anchor_position
	_anchor_tracked = true

func _apply_grab_force() -> void:
	# Toggle-carry: while a prop is held, spring it toward the hand anchor.
	# Pressing `grab` again drops it, so no force is applied afterwards.
	if _held != null and not is_instance_valid(_held):
		_held = null
	if _held == null:
		return
	# Safety: the prop is dropped when it drifts beyond max_distance of the anchor.
	if _hand_anchor.global_position.distance_to(_held.global_position) > max_distance:
		_end_hold()
		return
	var force := (_hand_anchor.global_position - _held.global_position) * grab_stiffness - _held.linear_velocity * grab_damping
	_held.apply_force(force.limit_length(grab_max_force))

func _find_grab_target() -> RigidBody3D:
	# Ray from the camera along its forward axis (-Z), limited to grab_range.
	# hit_from_inside defaults to false, so the ray starting inside the player
	# capsule does not hit it; walls are filtered out by the type/group check.
	var ray_from := _camera.global_position
	var params := PhysicsRayQueryParameters3D.create(ray_from, ray_from - _camera.global_basis.z * grab_range)
	params.collision_mask = 4 # Layer 3 "Props" only; do not rely on the query default mask.
	var hit: Dictionary = _camera.get_world_3d().direct_space_state.intersect_ray(params)
	if hit.is_empty():
		return null
	var collider: Object = hit.get("collider")
	if collider is RigidBody3D and collider.is_in_group("grabbable"):
		# No self-grab: a prop directly under the player cannot be grabbed.
		if _is_standing_on(collider as RigidBody3D):
			return null
		return collider
	return null

func _is_standing_on(body: RigidBody3D) -> bool:
	# Downward ray from the player origin, limited to the Props layer: if it
	# hits the body, the player stands on it and grabbing it must not launch
	# the player. Same query API as the targeting ray, so no new dependencies.
	var params := PhysicsRayQueryParameters3D.create(global_position, global_position + Vector3.DOWN * SELF_GRAB_RAY_LENGTH)
	params.collision_mask = 4 # Layer 3 "Props" only.
	var hit: Dictionary = _camera.get_world_3d().direct_space_state.intersect_ray(params)
	return hit.get("collider") == body

func _set_highlight(body: RigidBody3D, highlighted: bool) -> void:
	if body == null:
		return
	for child in body.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).material_override = _highlight_material if highlighted else null
