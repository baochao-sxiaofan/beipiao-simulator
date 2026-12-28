shader_type spatial;
render_mode cull_disabled;

void fragment() {
	// UV coordinates are metres along the folded sheet.
	vec2 cell = UV / 0.013;
	float fade = 1.0 - smoothstep(0.35, 1.0, max(fwidth(cell.x), fwidth(cell.y)));
	float edge = min(min(UV.x, 0.49 - UV.x), min(UV.y, 0.92 - UV.y));
	float radius = length(fract(cell) - vec2(0.5));
	float pattern = smoothstep(0.012, 0.024, edge);
	if (radius < 0.20 * fade * pattern) {
		discard;
	}
	float bevel = 1.0 - smoothstep(0.19, 0.30, radius);
	ALBEDO = vec3(0.044,0.108,0.172) * (1.0 - pattern * mix(0.13,bevel * 0.76,fade));
	ROUGHNESS = 0.35 + bevel * fade * 0.16;
	METALLIC = 0.48;
}
