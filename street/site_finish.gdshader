shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D color_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 tint : source_color;
uniform float span;
uniform float average;
uniform float metal;
uniform float chroma;
uniform float wear;
uniform bool mixer_bands = false;
varying vec3 coord;
varying vec3 axis;
varying float seed;
void vertex(){
	// Object-space metres keep the finish attached to rotating and carried props.
	coord=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	axis=NORMAL;
	seed=fract(float(INSTANCE_ID)*0.618034);
}
void fragment(){
	vec3 a=abs(axis);
	vec2 uv=(a.y>max(a.x,a.z)?coord.xz:(a.x>a.z?coord.zy:coord.xy*vec2(1.,-1.)))/span+vec2(seed,fract(seed*17.));
	vec3 sample_rgb=texture(color_map,uv).rgb;
	vec3 surface=texture(arm,uv).rgb;
	float luma=dot(sample_rgb,vec3(.28,.56,.16));
	float mid=OUTPUT_IS_SRGB ? 1.055*pow(average,1./2.4)-.055 : average;
	vec3 albedo=tint.rgb*mix(vec3(luma),sample_rgb,chroma)/mid;
	if(mixer_bands){
		float band=abs(fract(coord.y/.43+.5)-.5);
		float paint=(1.-smoothstep(.195,.22,band))*step(abs(coord.y),.57);
		albedo=mix(albedo,albedo*vec3(.91,.31,.115),paint);
	}
	float oxidation=smoothstep(.012,.064,sample_rgb.r-sample_rgb.g)*wear;
	albedo=mix(albedo,vec3(.26,.094,.037),oxidation);
	ALBEDO=clamp(albedo*(.89+.16*seed)*mix(.54,1.,surface.r),vec3(.003),vec3(.91));
	ROUGHNESS=clamp(surface.g*.81+.13+oxidation*.35,.29,.98);
	METALLIC=metal*(1.-oxidation);
	// Derive a tangent frame for projected scans, including custom indexed meshes.
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec2 du=dFdx(uv),dv=dFdy(uv);
	vec3 tx=cross(dy,NORMAL),ty=cross(NORMAL,dx);
	vec3 t=tx*du.x+ty*dv.x,b=tx*du.y+ty*dv.y;
	vec2 n=texture(normals,uv).rg*2.-1.;
	NORMAL=normalize(NORMAL+(t*n.x+b*n.y)*inversesqrt(max(1.e-15,max(dot(t,t),dot(b,b))))*.91);
}
