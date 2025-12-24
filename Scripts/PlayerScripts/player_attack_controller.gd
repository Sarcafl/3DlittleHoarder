extends Node

@export_group("Gun References")
@export var vacuum_area: Area3D
@export var muzzle: Marker3D
@export var camera: Camera3D
@export_group("Inventory")
@export var inventory_reference : Inventory
@export_group("Settings")
@export var attraction_strength: float = 40.0
@export var shoot_force: float = 20.0
@export var absorb_time: float = 0.2
@export var fire_rate: float = 0.5 

var inventory: Array[TrashData] = []
var is_trigger_held: bool = false
var is_reverse_mode: bool = false
var can_shoot: bool = true

func _ready() -> void:
	EventManager.shoot_input.connect(_on_player_shooting)
	EventManager.set_shoot_mode.connect(_on_shoot_mode_changed)

func _physics_process(_delta: float) -> void:
	# Vacuum mode: pull nearby trash toward gun
	if is_trigger_held and vacuum_area and not is_reverse_mode:
		_apply_vacuum_force()

func _on_shoot_mode_changed(is_reverse: bool):
	is_reverse_mode = is_reverse

func _on_player_shooting(is_pressed: bool):
	is_trigger_held = is_pressed
	EventManager.player_shooting_status.emit(is_pressed)
	
	if is_pressed and is_reverse_mode and can_shoot:
		reverse_gun_shoot()

func _apply_vacuum_force() -> void:
	for body in vacuum_area.get_overlapping_bodies():
		if body is TrashObject and not body.freeze:
			var direction = vacuum_area.global_position - body.global_position
			var dist = direction.length()
			
			# Close enough? Absorb it
			if dist < 1.5:
				_absorb_item(body)
			else:
				body.apply_central_force(direction.normalized() * attraction_strength)

func _absorb_item(body: TrashObject) -> void:
	if body.data:
		EventManager.trash_collected.emit(body.data)
	
	body.disable_physics()
	
	# Tween trash into muzzle and shrink it
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(body, "global_position", muzzle.global_position, absorb_time)
	tween.tween_property(body, "scale", Vector3.ONE * 0.01, absorb_time)
	tween.chain().tween_callback(body.queue_free)

func reverse_gun_shoot():
	if not inventory_reference or inventory_reference.is_empty():
		return
	
	var data = inventory_reference.remove_selected_item()
	
	if not data or data.trash_scene_path == "":
		return
	
	var trash_scene = load(data.trash_scene_path)
	if trash_scene:
		var new_trash = trash_scene.instantiate()
		get_tree().current_scene.add_child(new_trash)
		
		new_trash.global_position = muzzle.global_position
		
		if new_trash is RigidBody3D:
			if data.mass_override > 0:
				new_trash.mass = data.mass_override
			
			var player = get_parent()
			if player is CollisionObject3D:
				new_trash.add_collision_exception_with(player)
				if player is CharacterBody3D:
					new_trash.linear_velocity = player.velocity
			
			new_trash.angular_velocity = Vector3(randf(), randf(), randf()) * 10.0
			
			var force_dir = Vector3.FORWARD
			if camera:
				var aim_target = camera.global_position - (camera.global_transform.basis.z * 50.0)
				force_dir = (aim_target - muzzle.global_position).normalized()
			
			new_trash.apply_central_impulse(force_dir * shoot_force)
		
		can_shoot = false
		get_tree().create_timer(fire_rate).timeout.connect(func(): can_shoot = true)
