shader_type canvas_item;
render_mode unshaded;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise2(vec2 uv) {
	vec2 i = floor(uv);
	vec2 f = fract(uv);
	vec2 w = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), w.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), w.x), w.y);
}

void fragment() {
	vec2 px = UV * vec2(1440.0, 900.0);
	float tooth = hash21(floor(px));
	float fiber = noise2(px * vec2(0.053, 0.19));
	float stain = noise2(px * 0.017) * noise2(px * 0.004);
	float edge = smoothstep(0.45, 0.78, length((UV - 0.5) * vec2(1.15, 1.0)));
	float density = 0.012 + tooth * 0.035 + fiber * 0.019 + stain * 0.045 + edge * 0.110;
	vec3 tint = mix(vec3(0.19, 0.16, 0.11), vec3(0.98, 0.94, 0.81), step(0.70, tooth));
	COLOR = vec4(tint, density);
}
