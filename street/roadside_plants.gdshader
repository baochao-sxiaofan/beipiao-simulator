shader_type spatial;
render_mode cull_disabled;
varying vec3 position;
void vertex() {
	position = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	// Ambient occlusion inside the bushes is painted into each folded leaf.
	vec3 rgb = COLOR.rgb;
	if (!OUTPUT_IS_SRGB) {
		rgb = pow(rgb,vec3(2.2));
	}
	ALBEDO = rgb*(.93+.085*sin(position.x*3.5+position.z*1.7));
	ROUGHNESS = .79;
	SPECULAR = .16;
}
void light() {
	float wrap = .26+.74*abs(dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += LIGHT_COLOR/PI * wrap * ATTENUATION;
}
