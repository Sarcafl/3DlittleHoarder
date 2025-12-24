shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec3 top_color : source_color = vec3(0.2, 0.6, 0.1);
uniform vec3 bottom_color : source_color = vec3(0.1, 0.3, 0.05);

// Wind settings
uniform vec2 wind_direction = vec2(1.0, 0.5); 
uniform float wind_speed = 1.0;
uniform float wind_strength = 2.0; 
uniform float noise_scale = 5.0; 

void vertex() {
	NORMAL = vec3(0.0, 1.0, 0.0);
	
	// 1. Get world position for noise
	vec3 world_pos = NODE_POSITION_WORLD;
	
	// 2. Wind Calculation
	float time_offset = TIME * wind_speed;
	// Main large wave
	float wind_wave = sin(world_pos.x * 0.5 + world_pos.z * 0.3 + time_offset);
	// Small jitter wave (stops it looking like a synchronized swim)
	float wind_flutter = sin(world_pos.x * 2.0 + world_pos.z * 2.0 + time_offset * 3.0) * 0.3;
	
	float current_wind = (wind_wave + wind_flutter) * wind_strength;
	
	// 3. Stiffness Mask (Using UV.y)
	// Assuming UV.y = 1 is the bottom (root) and 0 is the top (tip) based on your first script.
	// If the ROOT is moving, swap this to: float sway_mask = UV.y;
	float sway_mask = 1.0 - UV.y;
	
	// Square the mask to make the bottom stiffer (non-linear bend)
	float stiff_mask = sway_mask * sway_mask;
	
	// 4. Apply Movement
	float x_move = wind_direction.x * current_wind * stiff_mask * 0.1;
	float z_move = wind_direction.y * current_wind * stiff_mask * 0.1;
	
	VERTEX.x += x_move;
	VERTEX.z += z_move;
	
	// 5. ANTI-STRETCH COMPENSATOR
	// As we push X/Z out, we pull Y down to simulate rotation.
	// This keeps the blade length roughly consistent.
	float stretch_amount = length(vec2(x_move, z_move));
	VERTEX.y -= stretch_amount * 0.5; 
}

void fragment() {
	ALBEDO = mix(top_color, bottom_color, UV.y);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}