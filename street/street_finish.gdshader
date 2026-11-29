shader_type canvas_item;
render_mode unshaded;

uniform sampler2D drawn_scene : hint_screen_texture, filter_linear, repeat_disable;
uniform float night_mix : hint_range(0.0, 1.0) = 0.0;

float paper_tooth(vec2 pixel) {
	vec3 p = fract(vec3(pixel.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z) - 0.5;
}

vec3 aces_filmic(vec3 x) {
	float a = 2.51;
	float b = 0.03;
	float c = 2.43;
	float d = 0.59;
	float e = 0.14;
	return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

void fragment() {
	vec3 base = texture(drawn_scene, SCREEN_UV).rgb;
	// Subdued overcast exposure by day; preserve practical-light headroom without blowing out highlights at night.
	vec3 exposed = base * mix(0.86, 0.90, night_mix);
	vec3 film = aces_filmic(exposed);

	// Muted vintage urban palette by day (~64%); cool desaturated grey-blue atmosphere by night.
	float luma = dot(film, vec3(0.2126, 0.7152, 0.0722));
	vec3 natural = mix(vec3(luma), film, mix(0.64, 0.54, night_mix));

	// Split toning: warm dusty ochre by day; subtle slate-blue shadow veil with warm yellow lamp/shop light pools by night.
	vec3 shadow_tint = mix(vec3(0.84, 0.86, 0.87), vec3(0.68, 0.75, 0.86), night_mix);
	vec3 mid_tint = mix(vec3(1.04, 0.97, 0.82), vec3(0.90, 0.88, 0.84), night_mix);
	vec3 highlight_tint = mix(vec3(1.10, 0.98, 0.78), vec3(1.16, 1.00, 0.72), night_mix);
	vec3 grade_curve = mix(shadow_tint, mid_tint, smoothstep(0.06, 0.42, luma));
	grade_curve = mix(grade_curve, highlight_tint, smoothstep(0.42, 0.84, luma));
	vec3 graded = natural * grade_curve;

	// Avoid black-crushing unlit alleys at night; lift deep darks into readable slate grey-blue without cooling yellow lights.
	graded = mix(graded, smoothstep(vec3(0.0), vec3(1.0), graded), mix(0.14, 0.04, night_mix));
	graded *= mix(vec3(1.02, 0.985, 0.895), vec3(1.02, 0.975, 0.88), night_mix);
	graded += vec3(0.022, 0.030, 0.048) * night_mix * (1.0 - smoothstep(0.0, 0.24, luma));

	// Optical lens vignette + fine organic 35mm grain.
	vec2 centered = SCREEN_UV - vec2(0.5);
	float vignette = 1.0 - dot(centered, centered) * mix(0.28, 0.24, night_mix);
	float grain = paper_tooth(floor(SCREEN_UV / SCREEN_PIXEL_SIZE)) * 0.010;

	COLOR = vec4(clamp(graded * vignette + grain, 0.0, 1.0), 1.0);
}
