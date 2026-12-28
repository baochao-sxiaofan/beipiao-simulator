shader_type canvas_item;
render_mode unshaded;

uniform sampler2D drawn_scene : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float interaction_focus = 0.0;
uniform float night_mix : hint_range(0.0, 1.0) = 0.0;

float paper_hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * 0.1031);
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void fragment() {
	vec3 base = textureLod(drawn_scene, SCREEN_UV, 0.0).rgb;
	vec3 soft = textureLod(drawn_scene, SCREEN_UV, 2.6).rgb;
	vec3 halo = textureLod(drawn_scene, SCREEN_UV, 4.3).rgb;
	// Keep the player sharp on approach. Soften the whole scene once the panel opens.
	float rim = smoothstep(.19, .6, length(SCREEN_UV - .5));
	float blur = smoothstep(.22, 1., interaction_focus);
	base = mix(base, soft, max(rim * interaction_focus, blur));
	base = mix(base, halo, blur * .42);
	float lum = dot(base, vec3(.24,.68,.08));
	// Lift the toe into blue-green shade, keep the warm paper white of shop signs.
	float shade = 1.0-smoothstep(.05,.53,lum);
	float sun = smoothstep(.24,.89,lum);
	float curve = lum + .047*shade - .045*sun + .06*sin((lum-.45)*4.4);
	vec3 grade = curve + (base-lum)*mix(.86,.98,night_mix);
	grade += mix(vec3(.006,.024,.027),vec3(.014,.023,.054),night_mix)*shade;
	grade += vec3(.051,.022,-.043)*sun*(1.-night_mix);
	grade += (soft-base)*.09 + max(soft-.61,vec3(0))*mix(.12,.31,night_mix);
	grade += max(halo-.38,vec3(0))*mix(.055,.22,night_mix);
	vec2 delta = SCREEN_UV-.5;
	grade *= 1.0-.16*smoothstep(.07,.54,dot(delta,delta));
	grade += (paper_hash(floor(FRAGCOORD.xy))-.5)*.016;
	COLOR = vec4(clamp(grade,0.,1.), 1.);
}
