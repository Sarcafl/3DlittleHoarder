extends Node

@export var animation_tree : AnimationTree

@onready var dust: GPUParticles3D = $"../MeshRoot/CharacterArmature/Skeleton3D/Gun/Dust"
@onready var dust_trail: GPUParticles3D = $"../MeshRoot/CharacterArmature/Skeleton3D/Gun/Dust trail"

func _ready():
	EventManager.player_speed_updated.connect(_on_player_speed_updated)
	EventManager.player_jumped.connect(_on_player_jumped)
	EventManager.player_shooting_status.connect(_on_player_shooting)

func _on_player_speed_updated(speed_percent : float):
	# Blend between walk and run animations
	animation_tree.set("parameters/movement_blend/blend_position", speed_percent)

func _on_player_jumped():
	animation_tree.set("parameters/jumpOneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func _on_player_shooting(is_shooting: bool):
	if is_shooting:
		animation_tree.set("parameters/MovementShoot/blend_amount", 1)
		dust.emitting = true
		dust_trail.emitting = true
	else:
		animation_tree.set("parameters/MovementShoot/blend_amount", 0)
		dust.emitting = false
		dust_trail.emitting = false
