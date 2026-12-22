shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p = world.xz;
	float swell = sin(p.x*8.6 + p.y*3.4 + TIME*.64) + sin(p.y*12.1 - p.x*6.8 - TIME*.71);
	float wave = sin(p.y*46.+swell*2.7+TIME*1.8) * sin(p.x*9.+swell);
	vec2 drift = texture(grain,p*.32+vec2(.013,.018)*TIME).rg-.5;
	float fine = texture(grain,p*vec2(.46,1.34)+drift+TIME*.012).r-.5;
	wave = wave*.36+fine*1.47+drift.x;
	float glint = smoothstep(.47,.82,wave);
	float edge = smoothstep(.25,.5,abs(UV.x-.5));
	vec3 jade = mix(vec3(.255,.411,.38),vec3(.16,.264,.217),edge);
	vec3 col = jade+vec3(.011*swell+.058*wave+.197*glint);
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(.026*swell,0.,.075*wave,0.)).xyz);
	ROUGHNESS = .28;
	SPECULAR = .38;
}
