extends CharacterBody3D

var is_reverse_mode: bool = false

func _physics_process(_delta: float) -> void:
	# Movement input
	var input_dir := Input.get_vector("right", "left", "back", "forward")
	var raw_direction := Vector3(input_dir.x, 0, input_dir.y)
	EventManager.changed_movement_direction.emit(raw_direction)
	
	if Input.is_action_just_pressed("jump"):
		EventManager.jump_pressed.emit()
	
	# Toggle between vacuum and shoot modes
	if Input.is_action_just_pressed("switch_mode"):
		is_reverse_mode = !is_reverse_mode
		EventManager.set_shoot_mode.emit(is_reverse_mode)
	
	# Trigger state (continuous for vacuum, one-shot for reverse)
	if Input.is_action_pressed("shoot"):
		EventManager.shoot_input.emit(true)
	else:
		EventManager.shoot_input.emit(false)
