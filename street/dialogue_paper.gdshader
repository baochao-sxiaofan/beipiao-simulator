shader_type canvas_item;
render_mode unshaded;

uniform vec2 extent = vec2(1008., 492.);

float grain(vec2 p) {
	vec3 q = fract(p.xyx * .1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float pulp(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(grain(i), grain(i+vec2(1,0)), f.x),
		mix(grain(i+vec2(0,1)), grain(i+1.), f.x), f.y);
}

float tear(vec2 p) {
	return 8.*pulp(p*.02) + 3.5*pulp(p*.11) + 1.6*pulp(p*.37) + 1.1*grain(floor(p));
}

void fragment() {
	vec2 p = UV * extent;
	vec2 edges = min(p, extent - p);
	float d = min(edges.x, edges.y);
	float fleck = grain(floor(p));
	vec3 ink = vec3(.047,.046,.044) + .019 * fleck;
	COLOR = vec4(ink, 1.);
	if (d < 30.) {
		float outer = d - tear(p) + 2.;
		float inner = d - 15. - tear(p + 193.);
		// Raised creases break the reflection along each strip of paper.
		float fold = pulp(p*.027) + .3*pulp(p*.089) + .08*pulp(p*.31);
		float ridge = abs(fold-.65);
		float slope = pulp((p+vec2(1.,2.))*.027) - pulp(p*.027);
		float light = .99 + .06*fold - .29*ridge + .11*(fleck-.5) + 2.8*sign(fold-.65)*slope
			+ .17*exp(-ridge*65.) - .13*exp(-abs(ridge-.04)*60.);
		vec3 sheet = mix(vec3(1.,.77,.22),vec3(1.,.92,.68),pulp(p*.012));
		float fiber = min(outer, -inner) - fleck*2.5 - pulp(p*.1)*1.6;
		sheet = mix(vec3(1.,.97,.84), sheet, smoothstep(-.3,1.6,fiber));
		COLOR = vec4(mix(sheet*light, ink, smoothstep(-.55,.5,inner)), smoothstep(-.5,.5,outer));
	}
}
