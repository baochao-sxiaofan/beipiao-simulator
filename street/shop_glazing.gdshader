shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, specular_disabled;

uniform float cutaway : hint_range(0.0, 1.0) = 0.0;

uniform float clear_display : hint_range(0.0, 1.0) = 0.0;
uniform float interior_light : hint_range(0.0, 1.0) = 0.0;
uniform vec4 interior_tint : source_color = vec4(1.0, 0.74, 0.46, 1.0);

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(1.0 - facing, 3.2);
	vec3 sky_reflect = mix(vec3(0.36, 0.42, 0.46), vec3(0.76, 0.81, 0.85), clamp(NORMAL.y * 0.5 + 0.5, 0.0, 1.0));
	ALBEDO = mix(vec3(0.22, 0.28, 0.30), sky_reflect, fresnel);
	// Keep the pane transparent at the oblique angles seen along a storefront row.
	float reflection = mix(0.42, 0.26, clear_display) * fresnel;
	float smudge = 0.006 * sin(UV.y * 141.0 + UV.x * 7.0) * clear_display;
	ALPHA = (mix(0.055, 0.039, clear_display) + reflection + smudge) * (1.0 - cutaway);
	ALBEDO += interior_tint.rgb * interior_light * (1.0 - fresnel) * 0.26;
	EMISSION = interior_tint.rgb * interior_light * 0.08;
}
