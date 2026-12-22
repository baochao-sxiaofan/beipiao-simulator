shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform sampler2D leaf_texture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 tint : source_color = vec4(0.55, 0.58, 0.44, 1.0);
uniform float alpha_cutoff : hint_range(0.1, 0.9) = 0.38;
uniform float cutaway : hint_range(0.0, 1.0) = 0.0;
uniform float night_amount : hint_range(0.0, 1.0) = 0.0;

uniform bool close_canopy = false;
varying vec3 world_at;

float cell_hash(vec2 p) {
	vec3 c = fract(vec3(p.xyx) * 0.1031);
	c += dot(c, c.yzx + 33.33);
	return fract((c.x + c.y) * c.z);
}

void vertex() {
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Subtle organic wind sway at outer canopy tips without detaching twigs from branches.
	float tip_sway = smoothstep(0.05, 0.45, length(VERTEX)) * sin(TIME * 1.45 + world_at.x * 0.7 + world_at.z * 0.5);
	VERTEX.x += tip_sway * 0.022;
	VERTEX.z += tip_sway * 0.016;
}

void fragment() {
	vec4 tex = texture(leaf_texture, UV);
	if (tex.a < alpha_cutoff) {
		discard;
	}
	if (close_canopy) {
		// Fade only near leaves between the follow camera and the player.
		vec2 offset = (SCREEN_UV-.5)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.);
		float occlusion = (1.-smoothstep(.155,.365,length(offset)))*(1.-smoothstep(5.4,6.7,length(VERTEX)));
		if (cell_hash(floor(FRAGCOORD.xy)) < occlusion) { discard; }
	}
	if (cutaway > 0.0) {
		vec2 centered = (SCREEN_UV - vec2(0.5)) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y * 0.78, 1.0);
		float reveal = cutaway * (1.0 - smoothstep(0.42, 0.62, length(centered)));
		if (cell_hash(floor(FRAGCOORD.xy)) < reveal) {
			discard;
		}
	}
	// Slight per-leaf warm/olive tonal variation + muted urban foliage palette matching Nobody.
	float crown_light = clamp(COLOR.r, 0.65, 1.20);
	vec3 leaf_rgb = tex.rgb * tint.rgb * 1.65 * crown_light;
	ALBEDO = leaf_rgb * mix(1.0, 0.74, night_amount);
	ROUGHNESS = 0.74;
	SPECULAR = 0.24;
	METALLIC = 0.0;
}

void light() {
	// Soft two-sided leaf translucency wrap so inner tree canopy isn't pitch black.
	float ndotl = dot(NORMAL, LIGHT);
	float wrap = max(0.0, (abs(ndotl) * 0.45 + max(0.0, ndotl) * 0.55 + 0.18) / 1.18);
	float sun_wrap = LIGHT_IS_DIRECTIONAL ? (0.14 + 0.86 * wrap) : wrap;
	float shadow_fill = mix(0.68, 0.38, night_amount);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * sun_wrap * mix(shadow_fill, 1.0, ATTENUATION);
}
