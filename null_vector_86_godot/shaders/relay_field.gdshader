shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 field_color : source_color = vec4(0.22, 0.74, 0.97, 1.0);
uniform float pulse_speed : hint_range(0.2, 8.0) = 1.6;
uniform float field_intensity : hint_range(0.1, 2.5) = 0.85;
uniform float scan_density : hint_range(2.0, 40.0) = 14.0;
uniform float distortion_amp : hint_range(0.0, 0.25) = 0.04;
uniform float shroud_mode : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world_pos;

void vertex() {
	float wave = sin(TIME * pulse_speed + VERTEX.y * 5.0 + VERTEX.x * 3.0) * distortion_amp;
	VERTEX += NORMAL * wave * 0.25;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float ndotv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.4);

	float scan = sin(v_world_pos.y * scan_density - TIME * pulse_speed * 3.0) * 0.5 + 0.5;
	scan = smoothstep(0.35, 0.95, scan);

	float ring = sin(length(v_world_pos.xz) * 2.2 - TIME * pulse_speed * 2.0) * 0.5 + 0.5;
	float base_alpha = (fresnel * 0.72 + scan * 0.14 + ring * 0.08) * field_intensity;

	// Sensor Shroud uses denser flickering interference bands
	if (shroud_mode > 0.5) {
		float noise = fract(sin(dot(v_world_pos.xz + TIME * 0.7, vec2(12.9898, 78.233))) * 43758.5453);
		base_alpha = clamp(base_alpha + noise * 0.16, 0.0, 0.9);
	}

	ALBEDO = field_color.rgb * (0.9 + fresnel * 0.9);
	ALPHA = clamp(base_alpha * field_color.a, 0.0, 0.85);
}
