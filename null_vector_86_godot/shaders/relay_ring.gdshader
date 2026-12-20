shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 neutral_color : source_color = vec4(0.45, 0.55, 0.68, 0.32);
uniform vec4 cyan_color : source_color = vec4(0.22, 0.74, 0.97, 0.95);
uniform vec4 amber_color : source_color = vec4(0.98, 0.57, 0.24, 0.95);
uniform float capture_progress : hint_range(-1.0, 1.0) = 0.0;
uniform float contested : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float angle = atan(centered.y, centered.x); // -PI..PI
	float norm_ang = (angle + 3.14159265) / 6.2831853; // 0..1
	float frac = abs(capture_progress);

	vec4 active_col = capture_progress >= 0.0 ? cyan_color : amber_color;
	float filled = step(norm_ang, frac);
	float pulse = 0.78 + 0.22 * sin(TIME * 7.0) * contested;

	vec3 col = mix(neutral_color.rgb, active_col.rgb * pulse, filled);
	float alpha = mix(neutral_color.a, active_col.a, filled);
	ALBEDO = col;
	ALPHA = alpha;
}
