shader_type spatial;
render_mode blend_add, depth_draw_never, unshaded, cull_disabled;

uniform vec4 beam_color : source_color = vec4(0.58, 0.64, 0.72, 1.0);
uniform float overclocked : hint_range(0.0, 1.0) = 0.0;
uniform float scroll_speed : hint_range(0.2, 6.0) = 1.8;
uniform float flow_dir : hint_range(-1.0, 1.0) = 1.0;

void fragment() {
	float pulse = sin(UV.y * 26.0 - TIME * scroll_speed * flow_dir * (1.0 + overclocked * 3.2)) * 0.5 + 0.5;
	pulse = smoothstep(0.38, 1.0, pulse);

	float core = 1.0 - abs(UV.x - 0.5) * 2.0;
	float intensity = mix(0.26, 1.55, overclocked);

	ALBEDO = beam_color.rgb * (0.65 + pulse * 0.95) * intensity;
	ALPHA = clamp((0.18 + pulse * 0.58) * core * (0.55 + overclocked * 0.65), 0.0, 0.96);
}
