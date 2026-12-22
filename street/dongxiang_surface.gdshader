shader_type spatial;

uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform vec3 dye : source_color = vec3(1.);
uniform int panel = 0;
uniform float cutaway = 0.;
uniform float cutaway_floor_height = 2.05;
varying vec3 pos;
varying vec3 facing;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	facing = abs(normalize(MODEL_NORMAL_MATRIX*NORMAL));
}

void fragment() {
	if (cutaway > 0. && pos.y >= cutaway_floor_height) {
		vec2 p = (SCREEN_UV - .5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y * .78,1.);
		float threshold = fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
		if (threshold > smoothstep(.45,.71,length(p))) {discard;}
	}
	bool ground = facing.y > .6;
	vec2 plane = ground ? pos.xz : vec2(facing.x>.6 ? pos.z : pos.x, -pos.y);
	// Mirror the photographs at their own boundaries. Use unwrapped gradients at seams.
	vec2 size = panel==2 ? vec2(1.17,1.19) : (panel==3 ? vec2(2.1) : vec2(4.23,3.72));
	vec2 tile = plane/size;
	vec2 uv = .5*vec2(float(panel%2),float(panel/2))+.008+.484*abs(mod(tile,2.)-1.);
	vec3 base = textureGrad(atlas,uv,.48*dFdx(tile),.48*dFdy(tile)).rgb;
	float low = texture(grain,plane*.105).r;
	float wash = texture(grain,plane*vec2(.62,.105)).g;
	float chips = texture(grain,plane*1.8).r;
	float damp = ground ? 0. : 1.-smoothstep(.16,1.05,pos.y+.51*(wash-.5));
	if (panel==0 && ground) {
		vec2 joint = abs(fract(plane/vec2(2.92,3.55)+.1)-.5)*3.2;
		float pixel = max(.003,length(fwidth(plane)));
		base *= 1.-.46*(1.-smoothstep(.003,pixel+.005,min(joint.x,joint.y)))*min(1.,.022/pixel);
	}
	base *= (1.+.47*(low-.5)+.33*(chips-.5)+.37*(wash-.5))*(1.-damp*.34);
	ALBEDO = base*dye;
	ROUGHNESS = panel==3 ? .59 : .91;
	METALLIC = panel==3 ? .23 : 0.;
	SPECULAR = .26;
}
