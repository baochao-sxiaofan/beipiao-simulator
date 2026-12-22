shader_type spatial;
render_mode cull_disabled;

uniform sampler2D prints : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D dirt : filter_linear_mipmap, repeat_enable;
uniform vec4 cell;
uniform float seed;
uniform float aspect;
uniform float glow = 0.;
uniform vec4 sign_fill : source_color;
uniform float cutaway = 0.;
uniform float cutaway_floor_height = 2.05;
uniform bool awning = false;
uniform vec3 stripe : source_color;
varying vec3 pos;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
	if (cutaway > 0. && pos.y >= cutaway_floor_height) {
		vec2 p = (SCREEN_UV - .5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y * .78,1.);
		float threshold = fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
		if (threshold > smoothstep(.45,.71,length(p))) {discard;}
	}
	vec2 p = UV*vec2(aspect,1.);
	vec2 q = p+vec2(seed*.318,seed*.71);
	vec2 margin = min(UV,1.-UV)*vec2(aspect,1.);
	float rim = min(margin.x,margin.y);
	// Radiating folds where the vinyl scrim pulls against the top and bottom rails.
	float pin = p.x*2.42 + (UV.y>.5 ? .26 : .0);
	float line = (fract(pin)-.5)/(margin.y+.21);
	float pull = cos(line*5.4)*exp(-abs(line)*1.8-margin.y*5.);
	float waves = sin(32.*q.x+4.*q.y+sin(11.*q.x-6.*q.y)*2.);
	float crease = pull+.19*waves+.32*sin(p.x*9.+seed+UV.y*3.);
	vec2 uv = UV+vec2(.0014,.005)*crease*smoothstep(.0,.05,rim);
	vec3 print_rgb = texture(prints,cell.xy+uv*cell.zw).rgb;
	if (awning) {
		print_rgb = mod(floor(UV.x*15.),2.)<.5 ? stripe : vec3(.61,.54,.39);
	}
	float grain = texture(dirt,q*2.6).g;
	float bleach = texture(dirt,q*.31).a;
	float runs = texture(dirt,q*vec2(1.47,.072)).g;
	float damp = texture(dirt,q*.87).a;
	float dirt_edge = exp(-rim*14.)*(.28+.69*damp);
	float drips = smoothstep(.41,.71,runs)*exp(-UV.y*3.5);
	float dust = clamp(dirt_edge+drips*.69+.37*smoothstep(.55,.89,damp)+.13*(grain-.5),0.,.91);
	vec3 fade = mix(print_rgb,vec3(.65,.58,.44),.07+.29*bleach);
	vec3 surface = mix(fade,vec3(.107,.072,.044),dust);
	// Fade the fine weave out before it aliases at street scale.
	vec2 thread = cos(p*760.)*(1.-smoothstep(vec2(.001),vec2(.005),fwidth(p)));
	float relief = dot(thread,vec2(.047))+.17*crease+.38*(grain-.5);
	ALBEDO = surface*(1.+relief);
	ROUGHNESS = .66+.23*dust;
	SPECULAR = .28;
	NORMAL_MAP = vec3(.5+.14*pull+.034*waves,.5+.054*thread.y,1.);
	float diffuser = (.56+.22*sin(UV.y*3.14)+.075*cos(p.x*7.))*(1.-dust*.83);
	EMISSION = surface*glow*diffuser*sign_fill.rgb;
}
