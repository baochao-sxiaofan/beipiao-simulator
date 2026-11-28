shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

uniform float ink_width : hint_range(0.0, 0.012) = 0.0052;
uniform vec2 garment_fit = vec2(0.0);
uniform vec4 skirt_cut_plane = vec4(0.0);
varying vec3 world_at;

void vertex() {
	float drape = 1.0 - smoothstep(-0.33, 0.095, VERTEX.y);
	VERTEX.z += (garment_fit.x + VERTEX.z * garment_fit.y) * drape;
	VERTEX += NORMAL * ink_width;
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (skirt_cut_plane.y > 0.5 && dot(world_at, skirt_cut_plane.xyz) > skirt_cut_plane.w) {
		discard;
	}
	ALBEDO = vec3(0.076, 0.065, 0.058);
}
