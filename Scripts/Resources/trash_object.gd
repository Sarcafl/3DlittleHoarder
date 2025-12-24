class_name TrashObject
extends RigidBody3D

@export var data: TrashData

func disable_physics() -> void:
	freeze = true
	collision_layer = 0
	collision_mask = 0
