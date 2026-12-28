shader_type spatial;

uniform sampler2D grit : filter_linear_mipmap,repeat_enable;
uniform sampler2D paper : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform vec2 print_origin;
uniform vec3 color : source_color;
uniform bool pole = false;
uniform bool steel = false;
varying vec3 local;
varying vec3 world;
varying vec3 axis;
varying float seed;

void vertex() {
	local = VERTEX;
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis = abs(MODEL_NORMAL_MATRIX*NORMAL);
	seed = fract(dot(MODEL_MATRIX[3].xz,vec2(.417,.263)));
}

void fragment() {
	float y = local.y;
	vec2 p = axis.y>.6 ? world.xz : vec2(axis.x>axis.z ? world.z : world.x,y);
	vec4 spot = texture(grit,p*.83);
	vec4 fine = texture(grit,p*4.);
	float lines = texture(grit,p*vec2(2.,.19)).g;
	float grime = 1.-smoothstep(.1,.49,y+(spot.g-.45)*.27);
	vec3 surface = color;
	if (pole) {
		float u = atan(local.x,local.z)/TAU+.5;
		// Remaining rings of hand-painted warning stripes on the concrete foot.
		float loss = smoothstep(.26,.54,spot.r+.15*(fine.g-.5));
		if (y>.096 && y<.714) {
			surface = mix(surface,mod(y*8.-u*4.,2.)<1. ? vec3(.043,.041,.035) : vec3(.57,.36,.082),loss*.89);
		}
		surface *= .86+.95*(spot.a-.5)+.81*(fine.g-.42);
		if (y>.86 && y<2.18) {
			// Wrap the notices around the pole, staggered at every height.
			float band = (y-.86)*4.54+.36*seed;
			float n = floor(band);
			float a = fract(u*3.+seed*5.+n*.426);
			float b = 1.-fract(band);
			vec2 uv = vec2((a-.5)*1.39+.5,(b-.48)*1.13+.15*(a-.5)*sin(n*2.));
			float id = mod(n+floor(u*3.+seed*5.+n*.426)+floor(seed*10.),4.);
			float r = min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
			vec2 pixel = vec2(784.+id*208.,112.)+(uv-.5)*vec2(190.,215.);
			vec3 ad = texture(paper,print_origin+pixel/vec2(textureSize(paper,0))).rgb;
			float intact = smoothstep(.18,.43,fine.g+.31*spot.a);
			float torn = smoothstep(0.,.04,r-.42*max(.0,.56-spot.g)+.07*(fine.r-.4));
			surface = mix(surface,ad,intact*torn*(.60+.32*sin(2.*id+n)));
		}
	} else if (steel) {
		surface = mix(color,vec3(.137,.053,.018),smoothstep(.56,.78,spot.g+fine.g*.16)*.56);
	} else {
		float chip = smoothstep(.61,.83,texture(grit,p*vec2(.56,6.)).g+.18*spot.a);
		surface = mix(color,vec3(.46,.43,.36),.031+.31*chip+.061*axis.y);
		surface *= .92+.53*(spot.a-.5)+.39*(fine.g-.39);
	}
	surface *= 1.-.44*grime-(.095+.21*grime)*smoothstep(.44,.74,lines);
	ALBEDO = mix(surface,vec3(.132,.088,.048),grime*smoothstep(.34,.72,spot.g)*.62);
	ROUGHNESS = (pole ? .93 : (steel ? .59 : .51))+.2*grime+.16*(fine.g-.45);
	if (!pole && !steel) {
		// Bleached lids, darker rain tracks below the rim and gritty lower panels.
		float chalk = axis.y * smoothstep(.64,.88,y) * (.35+.65*spot.a);
		float runs = smoothstep(.48,.71,lines) * (1.-axis.y) * smoothstep(.22,.73,y);
		ALBEDO = mix(ALBEDO, vec3(.46,.45,.41), .12*chalk) * (1.-.16*runs);
		ROUGHNESS = clamp(ROUGHNESS+.14*chalk-.11*runs,.33,.94);
	}
	METALLIC = steel ? .42 : .0;
	SPECULAR = pole ? .17 : .31;
	NORMAL_MAP = vec3(.5+(fine.g-.46)*.14,.5+(spot.g-.41)*.09,1.);
}
