class_name Player
extends CharacterBody3D

@export var gravity: float = 20.0

func _physics_process(delta: float) -> void:
	# Apply gravity only while airborne; move_and_slide() handles floor detection.
	if not is_on_floor():
		velocity += Vector3.DOWN * gravity * delta
	move_and_slide()