extends Node

@export var player : CharacterBody3D

@export_group("Visual References")
@export var mesh_root : Node3D
@export var skeleton : Skeleton3D 
@export var bone_name : String = "Spine" 
@export var bone_axis : Vector3 = Vector3(1, 0, 0) 

@export_group("Movement Settings")
@export var rotation_speed : float = 12.0 
@export var fall_gravity : float = 45.0
@export var jump_gravity : float = 45.0
@export var jump_velocity : float = 8.0
@export var acceleration : float = 8.0
@export var run_speed : float = 7.0 
@export var walk_speed : float = 3.5

var direction : Vector3
var raw_direction : Vector3
var velocity : Vector3 
var cam_rotation : float = 0
var cam_pitch : float = 0 
var player_init_rotation : float

func _ready():
	process_priority = 100 
	player_init_rotation = player.rotation.y
	
	# Hook up event listeners
	EventManager.changed_movement_direction.connect(_on_set_movement_direction)
	EventManager.set_cam_rotation.connect(_on_set_cam_rotation)
	
	# Backward compatibility check for older EventManager versions
	if EventManager.has_signal("set_cam_pitch"):
		EventManager.set_cam_pitch.connect(_on_set_cam_pitch)
	
	EventManager.jump_pressed.connect(_on_jump_pressed)

func _process(delta: float) -> void:
	# Apply camera pitch to spine bone for upper body rotation
	if skeleton:
		var bone_idx = skeleton.find_bone(bone_name)
		if bone_idx != -1:
			var target_pitch = clamp(cam_pitch, deg_to_rad(-60), deg_to_rad(60))
			var pitch_quat = Quaternion.from_euler(bone_axis * target_pitch)
			var current_quat = skeleton.get_bone_pose_rotation(bone_idx)
			var final_quat = current_quat * pitch_quat
			skeleton.set_bone_pose_rotation(bone_idx, final_quat)

func _physics_process(delta):
	# Speed selection
	var current_speed = walk_speed
	if Input.is_action_pressed("sprint"):
		current_speed = run_speed
	
	# Convert input direction to world space
	direction = raw_direction.rotated(Vector3.UP, cam_rotation + player_init_rotation)
	
	if direction.length() > 0:
		velocity.x = current_speed * direction.normalized().x
		velocity.z = current_speed * direction.normalized().z
	else:
		velocity.x = 0
		velocity.z = 0
	
	# Smooth velocity transitions
	player.velocity.x = lerp(player.velocity.x, velocity.x, acceleration * delta)
	player.velocity.z = lerp(player.velocity.z, velocity.z, acceleration * delta)
	
	# Different gravity for jumping vs falling (feels better)
	if not player.is_on_floor():
		if player.velocity.y >= 0:
			player.velocity.y -= jump_gravity * delta
		else:
			player.velocity.y -= fall_gravity * delta
	
	player.move_and_slide()
	
	# Rotation mode switches based on combat state
	var is_aiming = Input.is_action_pressed("shoot")
	
	if is_aiming:
		# When aiming, face camera direction (allows strafing)
		var target_rotation = cam_rotation - player_init_rotation
		mesh_root.rotation.y = lerp_angle(mesh_root.rotation.y, target_rotation, rotation_speed * delta)
	else:
		# When not aiming, face movement direction (better for animations)
		if direction.length() > 0.1:
			var target_rotation = atan2(direction.x, direction.z) - player_init_rotation
			mesh_root.rotation.y = lerp_angle(mesh_root.rotation.y, target_rotation, rotation_speed * delta)
	
	# Emit speed for animation blending
	var horizontal_speed = Vector2(player.velocity.x, player.velocity.z).length()
	var blend_value = clamp(horizontal_speed / run_speed, 0.0, 1.0)
	EventManager.player_speed_updated.emit(blend_value)

# Event callbacks
func _on_set_movement_direction(_movement_direction : Vector3):
	raw_direction = _movement_direction

func _on_set_cam_rotation(_cam_rotation : float):
	cam_rotation = _cam_rotation

func _on_set_cam_pitch(_cam_pitch : float):
	cam_pitch = _cam_pitch

func _on_jump_pressed():
	if player.is_on_floor():
		player.velocity.y = jump_velocity
		EventManager.player_jumped.emit()
