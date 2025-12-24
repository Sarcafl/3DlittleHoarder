extends Node

# Input signals - emitted by player input script
signal jump_pressed
signal changed_movement_direction(_movement_direction: Vector3)
signal set_cam_rotation(_cam_rotation : float)
signal set_cam_pitch(value)
signal quit_pressed
signal shoot_input(is_pressed : bool)
signal set_shoot_mode(is_reverse: bool)
# Status signals - emitted by controllers for other systems
signal player_jumped # Emitted only when a physical jump actually happens
signal player_speed_updated(speed_percent : float) # 0.0 to 1.0 for the BlendSpace
signal player_shooting_status(is_shooting : bool)
signal trash_collected(data: TrashData)
signal inventory_updated
