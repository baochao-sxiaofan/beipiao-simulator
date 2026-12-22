shader_type spatial;

// The cylinder's local UVs wrap once around the illuminated sleeve.
uniform float glow = 0.;
uniform vec4 sign_fill : source_color;
uniform bool vintage = false;

void fragment() {
	float angle = dot(UV,vec2(1.,-2.45)) + TIME * .28 * step(.01,glow);
	float ribbon = fract(angle);
	float stripe = smoothstep(.022,.032,ribbon)*(1.-smoothstep(.214,.224,ribbon));
	float blue = smoothstep(.522,.532,ribbon)*(1.-smoothstep(.714,.724,ribbon));
	vec3 base = vec3(.694,.671,.609);
	vec3 red = vintage ? vec3(.52,.028,.017) : vec3(.032);
	vec3 navy = vintage ? vec3(.03,.14,.47) : vec3(.044);
	ALBEDO = mix(mix(base,red,stripe),navy,blue);
	ROUGHNESS = .26;
	EMISSION = ALBEDO*glow;
}
