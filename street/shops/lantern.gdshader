shader_type spatial;
uniform vec4 tint : source_color;
uniform float glow = 0.;
uniform float cutaway = 0.;
uniform float cutaway_floor_height = 2.4;
uniform vec4 sign_fill = vec4(0.);
varying vec3 silk;
varying float height;

void vertex() {
	silk = VERTEX;
	height = (MODEL_MATRIX * vec4(VERTEX,1.)).y;
}

void fragment() {
	if (cutaway > .5 && height >= cutaway_floor_height) discard;
	float y = silk.y * 5.;
	float rim = clamp(abs(dot(NORMAL, VIEW)),0.,1.);
	float ribs = cos(62.83185 * y);
	float frame = smoothstep(.66,1.,ribs) * (1.-smoothstep(.045,.12,fwidth(y)));
	float cord = smoothstep(.90,.99,cos(atan(silk.x,silk.z)*12.));
	float transmission = (.92-.29*frame-.13*cord) * (1.-.62*y*y);
	float hot = (.4+.6*rim) * (1.-smoothstep(.0,.98,abs(y)));
	ALBEDO = tint.rgb * transmission;
	ROUGHNESS = .76;
	SPECULAR = .13;
	EMISSION = (tint.rgb * (.5+hot) + vec3(.30,.067,.014)*hot*hot) * transmission * glow;
}
