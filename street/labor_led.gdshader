shader_type spatial;
uniform sampler2D letters : repeat_enable, filter_linear_mipmap;
uniform float columns = 812.;
uniform float speed = 36.;
uniform bool powered = true;
uniform vec3 diode_color : source_color = vec3(1.,.19,.045);
void fragment(){
	vec2 pixel = UV * vec2(columns,42.);
	vec2 pitch = fwidth(pixel);
	float zoom = 1. - smoothstep(.44,1.55,max(pitch.x,pitch.y));
	vec2 center = floor(pixel)+.5;
	vec2 cell = fract(pixel)-.5;
	float radius = length(cell);
	float bead = 1.-smoothstep(.244,.363,radius);
	float seam = step(.46,abs(fract(pixel.x/32.)-.5));
	ALBEDO = vec3(.015,.017,.018) * (1.-.25*seam) + vec3(.04)*bead*zoom;
	METALLIC = .21;
	ROUGHNESS = .53 - bead*.24*zoom;
	vec2 size = vec2(textureSize(letters,0));
	vec2 pos = mix(pixel,center,zoom);
	pos.x += floor(TIME*speed);
	float glyph = textureGrad(letters,pos/size,dFdx(pixel)/size,dFdy(pixel)/size).r;
	float light = mix(1.,bead*1.76+.37*exp(-7.*radius*radius),zoom);
	EMISSION = powered ? diode_color * glyph * light * 2.15 : vec3(0.);
}
