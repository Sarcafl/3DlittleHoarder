extends Node3D

@export var grass_mesh: Mesh
@export var spawn_count: int = 50000

@export_group("Map References")
@export var land_ref: MeshInstance3D
@export var water_ref: MeshInstance3D

@export_group("Texture Sampling")
@export var land_texture: Texture2D
@export var green_threshold: float = 0.3

var multi_mesh_instance: MultiMeshInstance3D
var texture_image: Image
var valid_spawn_pixels: PackedVector2Array = []

func _ready():
	await get_tree().physics_frame
	await get_tree().physics_frame
	generate_grass()

func generate_grass():
	if not land_texture or not land_ref:
		push_error("Missing assignments")
		return
	
	texture_image = land_texture.get_image()
	if not texture_image:
		return
	
	if texture_image.is_compressed():
		texture_image.decompress()
	
	prepare_valid_pixels()
	
	if valid_spawn_pixels.size() == 0:
		push_warning("No valid green pixels found!")
		return

	if multi_mesh_instance:
		multi_mesh_instance.queue_free()

	multi_mesh_instance = MultiMeshInstance3D.new()
	multi_mesh_instance.top_level = true
	multi_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(multi_mesh_instance)
	
	var multi_mesh = MultiMesh.new()
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.mesh = grass_mesh
	multi_mesh.instance_count = spawn_count
	
	multi_mesh_instance.multimesh = multi_mesh
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.new()
	var aabb = land_ref.mesh.get_aabb()
	
	var valid_instance = 0
	var pixel_count = valid_spawn_pixels.size()
	var img_size = Vector2(texture_image.get_width(), texture_image.get_height())
	
	for i in range(spawn_count):
		var random_pixel_index = randi() % pixel_count
		var pixel_pos = valid_spawn_pixels[random_pixel_index]
		
		var jitter_x = randf()
		var jitter_y = randf()
		
		var u = (pixel_pos.x + jitter_x) / img_size.x
		var v = (pixel_pos.y + jitter_y) / img_size.y
		
		var local_x = aabb.position.x + (u * aabb.size.x)
		var local_z = aabb.position.z + (v * aabb.size.z)
		
		var local_start = Vector3(local_x, aabb.position.y + 100, local_z)
		var global_start = land_ref.global_transform * local_start
		var global_end = global_start + (Vector3.DOWN * 200)
		
		query.from = global_start
		query.to = global_end
		
		var result = space_state.intersect_ray(query)
		
		if result:
			if result.collider != land_ref and result.collider.get_parent() != land_ref:
				continue
				
			if water_ref and result.position.y <= water_ref.global_position.y:
				continue
			
			var transform = create_grass_transform(result.position, result.normal)
			multi_mesh.set_instance_transform(valid_instance, transform)
			valid_instance += 1
	
	multi_mesh.visible_instance_count = valid_instance
	print("Generated ", valid_instance, " grass instances.")

func prepare_valid_pixels():
	valid_spawn_pixels.clear()
	var width = texture_image.get_width()
	var height = texture_image.get_height()
	
	for x in range(0, width, 2):
		for y in range(0, height, 2):
			var color = texture_image.get_pixel(x, y)
			if color.g > green_threshold and color.g > color.r and color.g > color.b:
				valid_spawn_pixels.append(Vector2(x, y))

func create_grass_transform(location: Vector3, normal: Vector3) -> Transform3D:
	var transform := Transform3D()
	
	var up: Vector3 = normal.normalized()
	var right := up.cross(Vector3.FORWARD)
	if right.length_squared() < 0.001:
		right = up.cross(Vector3.RIGHT)
	right = right.normalized()
	
	var forward := right.cross(up).normalized()
	
	var random_rot := randf() * TAU
	right = right.rotated(up, random_rot)
	forward = forward.rotated(up, random_rot)
	
	var basis := Basis(right, up, forward)
	var scale := randf_range(0.85, 1.2)
	basis = basis.scaled(Vector3.ONE * scale)
	
	transform.basis = basis
	transform.origin = location
	
	return transform
