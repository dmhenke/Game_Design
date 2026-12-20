shader_type spatial;
render_mode blend_add, depth_draw_never, unshaded, cull_disabled;

uniform vec4 shield_color : source_color = vec4(0.22, 0.74, 0.97, 1.0);
uniform float shield_ratio : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float grid_x = smoothstep(0.86, 0.98, abs(sin(UV.x * 28.0)));
	float grid_y = smoothstep(0.86, 0.98, abs(sin(UV.y * 14.0 + TIME * 1.2)));
	float hex = clamp(grid_x + grid_y, 0.0, 1.0);

	float edge = smoothstep(0.0, 0.14, UV.x) * smoothstep(1.0, 0.86, UV.x);
	float sweep = sin(UV.y * 10.0 - TIME * 2.6) * 0.5 + 0.5;

	ALBEDO = shield_color.rgb * (0.8 + hex * 0.9 + sweep * 0.4);
	ALPHA = clamp((0.14 + hex * 0.38 + sweep * 0.15) * edge * shield_ratio, 0.0, 0.88);
}
