shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform vec4 team_color : source_color = vec4(0.22, 0.74, 0.97, 1.0);
uniform vec4 ice_color : source_color = vec4(0.65, 0.95, 1.0, 1.0);
uniform float freeze_amount : hint_range(0.0, 1.0) = 0.0;
uniform float integrity_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float shroud_fade : hint_range(0.0, 1.0) = 0.0;
uniform float thaw_progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, 2.8);

	// Procedural crystalline facet pattern when frozen
	float crystal = abs(sin(VERTEX.x * 18.0 + VERTEX.y * 12.0) * cos(VERTEX.z * 16.0));
	crystal = smoothstep(0.25, 0.85, crystal);

	vec3 base_hull = mix(vec3(0.05, 0.08, 0.14), team_color.rgb * 0.38, integrity_ratio * 0.55);
	vec3 thaw_tint = mix(ice_color.rgb, vec3(1.0, 0.82, 0.45), thaw_progress * 0.45);
	vec3 frozen_hull = mix(vec3(0.08, 0.30, 0.39), thaw_tint, crystal * 0.68);

	ALBEDO = mix(base_hull, frozen_hull, freeze_amount);
	METALLIC = mix(0.78, 0.15, freeze_amount);
	ROUGHNESS = mix(0.26, 0.08, freeze_amount);

	vec3 rim_glow = mix(team_color.rgb, thaw_tint, freeze_amount) * rim * (1.2 + freeze_amount * 1.45);
	float ghost_flicker = mix(1.0, 0.25 + 0.18 * sin(TIME * 9.0 + VERTEX.x * 6.0), shroud_fade);
	EMISSION = (rim_glow + team_color.rgb * 0.18 * (1.0 - freeze_amount)) * ghost_flicker;
	ALPHA = mix(1.0, 0.28, shroud_fade);
}
