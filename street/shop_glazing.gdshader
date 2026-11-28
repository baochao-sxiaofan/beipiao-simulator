shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, specular_disabled;

uniform float cutaway : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float reflection = pow(1.0 - facing, 3.0);
	ALBEDO = mix(vec3(0.27, 0.34, 0.35), vec3(0.72, 0.77, 0.80), reflection);
	ALPHA = (0.085 + 0.36 * reflection) * (1.0 - cutaway);
}
