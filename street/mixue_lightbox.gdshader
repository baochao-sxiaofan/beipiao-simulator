shader_type spatial;
render_mode specular_disabled;

// Backlit prints have a weak diffuse response to the sun and prep lights.
// Retain contrast in the pale colours even under the brightest downlight.
uniform sampler2D artwork : source_color, filter_linear_mipmap_anisotropic;
uniform float glow = 0.;
uniform vec4 sign_fill : source_color = vec4(0.);

void fragment(){
	vec3 ink = texture(artwork,UV).rgb;
	float edge = pow(1.-abs(dot(NORMAL,VIEW)),4.);
	ALBEDO = ink * mix(.64,.13,smoothstep(.0,.3,glow));
	EMISSION = ink * glow + vec3(.06,.07,.08)*edge;
	ROUGHNESS = .58;
}
