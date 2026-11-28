shader_type canvas_item;
render_mode unshaded;

uniform sampler2D drawn_scene : hint_screen_texture, filter_linear, repeat_disable;

float paper_tooth(vec2 pixel) {
	vec3 p = fract(vec3(pixel.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z) - 0.5;
}

void fragment() {
	vec3 base = texture(drawn_scene, SCREEN_UV).rgb;
	float luma = dot(base, vec3(0.2126, 0.7152, 0.0722));
	vec3 shade_tone = vec3(1.012, 0.994, 0.922);
	vec3 sun_tone = vec3(1.072, 1.026, 0.896);
	vec3 grey_yellow = vec3(luma) * mix(shade_tone, sun_tone, smoothstep(0.18, 0.78, luma));
	vec3 graded = mix(grey_yellow, base * vec3(1.022, 1.004, 0.938), 0.46);
	float grain = paper_tooth(floor(SCREEN_UV / SCREEN_PIXEL_SIZE)) * 0.019;
	COLOR = vec4(graded * 0.90 + vec3(0.022, 0.020, 0.015) + grain, 1.0);
}
