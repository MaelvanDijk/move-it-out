class_name Vase
extends RigidBody3D

# Emitted when the vase breaks (behavior implemented in task 5.x).
signal broken

func _ready() -> void:
	add_to_group("grabbable")