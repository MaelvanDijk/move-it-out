class_name Box
extends RigidBody3D

# High friction keeps boxes stackable; bounce stays at the PhysicsMaterial default (0).
@export var friction: float = 1.0

func _ready() -> void:
	add_to_group("grabbable")
	var material := PhysicsMaterial.new()
	material.friction = friction
	physics_material_override = material