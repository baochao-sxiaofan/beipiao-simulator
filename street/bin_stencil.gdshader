shader_type spatial;
uniform sampler2D atlas : source_color,filter_linear_mipmap_anisotropic;
uniform vec2 offset;
uniform sampler2D grit : filter_linear_mipmap,repeat_enable;
void fragment() {
	float ink = texture(atlas,offset+UV*vec2(224.)/vec2(textureSize(atlas,0))).r;
	vec4 stain = texture(grit,UV*.74);
	if (ink<.29 || stain.g>.71) {discard;}
	ALBEDO = vec3(.71,.68,.54)*(.52+.74*stain.a);
	ROUGHNESS = .76;
}
