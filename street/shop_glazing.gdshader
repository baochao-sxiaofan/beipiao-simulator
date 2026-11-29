shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, specular_disabled;

uniform float cutaway : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(1.0 - facing, 3.2);
	vec3 sky_reflect = mix(vec3(0.36, 0.42, 0.46), vec3(0.76, 0.81, 0.85), clamp(NORMAL.y * 0.5 + 0.5, 0.0, 1.0));
	ALBEDO = mix(vec3(0.22, 0.28, 0.30), sky_reflect, fresnel);
	ALPHA = (0.055 + 0.42 * fresnel) * (1.0 - cutaway);
}
