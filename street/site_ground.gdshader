shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D soil_color_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D soil_normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D soil_arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rut_color_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rut_normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rut_arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fill_color_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fill_normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fill_arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D road_color_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D road_normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D road_arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 origin;
varying vec2 yard;

float hash(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.1031,.11369,.13787));
	q+=dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 s=floor(p),u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(s),hash(s+vec2(1,0)),u.x),mix(hash(s+vec2(0,1)),hash(s+1.),u.x),u.y);
}
void vertex(){yard=(MODEL_MATRIX*vec4(VERTEX,1.)).xz-origin;}
float pad(vec2 p,vec2 size,float falloff){
	return 1.-smoothstep(.0,falloff,length(max(abs(p)-size,vec2(0.))));
}
void fragment(){
	vec2 p=yard;
	float n=noise(p*.9)*.46+noise(p*4.3)*.27+noise(p*14.)*.17+noise(p*53.)*.1-.5;
	float road=pad(p-vec2(9.,2.05),vec2(2.73,10.53),.14);
	float curve=p.y-5.+.038*pow(abs(p.x+3.),2.);
	float tire=abs(abs(curve)-.87);
	float tracks=(1.-smoothstep(.13,.59,tire+n*.63))*smoothstep(-11.,-6.,p.x)*(1.-smoothstep(5.,8.,p.x));
	float mud=clamp(tracks*.62+smoothstep(.115,.43,n+.13*noise(p*.42))*.54,0.,1.);
	float fill=clamp(pad(p-vec2(-5.42,3.15),vec2(6.5,4.26),2.8)+.8*n+.63*noise(p*.37)-.21,0.,1.);
	vec2 a=mat2(vec2(.26,.13),vec2(-.13,.26))*p;
	vec2 b=vec2(p.x,curve)*.32;
	vec2 c=p*.43;
	vec2 d=p*.29;
	vec4 w=vec4((1.-fill)*(1.-mud),mud,(1.-mud)*fill,0.)*(1.-road)+vec4(0.,0.,0.,road);
	vec3 base=texture(soil_color_map,a).rgb*w.x*vec3(.73,.88,1.05)+texture(rut_color_map,b).rgb*w.y*1.63+
		texture(fill_color_map,c).rgb*w.z+texture(road_color_map,d).rgb*w.w*.97;
	vec3 arm=texture(soil_arm,a).rgb*w.x+texture(rut_arm,b).rgb*w.y+texture(fill_arm,c).rgb*w.z+texture(road_arm,d).rgb*w.w;
	vec2 bump=texture(soil_normals,a).rg*w.x+texture(rut_normals,b).rg*w.y+texture(fill_normals,c).rg*w.z+texture(road_normals,d).rg*w.w;
	float tire_pair=abs(abs(abs(p.x-9.+.095*sin(p.y))-.99)-.106);
	float lane=1.-smoothstep(.04,.31,tire_pair+.21*n);
	float seam=min(abs(fract((p.y-8.39)/4.22+.5)-.5)*4.22,abs(p.x-9.));
	float groove=1.-smoothstep(.008,.022,seam);
	vec2 path=abs(p-vec2(-5.42,3.15))-vec2(6.23,4.);
	float wheel=abs(length(max(path,vec2(0.)))+min(max(path.x,path.y),0.)+.041*sin((p.x+p.y)*2.1));
	float trail=1.-smoothstep(.018,.14,wheel+.06*n);
	float spill=min(length((p-vec2(-11.67,-1.37))*vec2(.7,1.)),length(p-vec2(2.56,-.91)));
	float wet=1.-smoothstep(.46,.97,spill+n*1.32);
	float pool=max(1.-smoothstep(.34,.42,spill+1.34*n),smoothstep(.21,.25,n)*tracks);
	base*=1.+n*.55-.19*trail*w.z-road*(.18*lane+.38*groove);
	base=mix(base,vec3(.126,.119,.105)*(.93+n),wet*.72);
	float ao=pad(p-vec2(-11.66,7.75),vec2(1.12,.2),.39)+pad(p-vec2(1.54,7.15),vec2(.41,.71),.42);
	ao+=pad(p-vec2(-12.21,-2.18),vec2(.86,.7),.76)+pad(p-vec2(2.86,-.85),vec2(.52,.42),.46);
	ao+=pad(p-vec2(-.15,-6.),vec2(5.5,2.16),1.62)+pad(p-vec2(13.35,.57),vec2(.9,5.28),.6);
	ALBEDO=base*(.47+.53*arm.r)*(1.-.49*pool)*(1.-.51*min(ao,1.));
	ROUGHNESS=mix(clamp(arm.g,.54,.96),.16,pool);
	NORMAL_MAP=vec3(bump,1.);
	NORMAL_MAP_DEPTH=mix(1.11,.06,pool);
}
