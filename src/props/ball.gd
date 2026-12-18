class_name Ball
extends RigidBody3D

# Named mass_kg because a script member cannot reuse the native RigidBody3D "mass" name.
@export var mass_kg: float = 1.0
@export var bounce: float = 0.8

func _ready() -> void:
	add_to_group("grabbable")
	mass = mass_kg
	var material := PhysicsMaterial.new()
	material.bounce = bounce
	physics_material_override = material