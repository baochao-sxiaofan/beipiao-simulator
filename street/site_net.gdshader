shader_type spatial;
render_mode cull_disabled,depth_prepass_alpha;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=UV*vec2(1.9,1.75);
	float drape=sin(pos.y*4.+sin(pos.x*4.))+sin(pos.x*19.+pos.y*3.)*.25;
	vec2 grid=abs(fract(p*vec2(92.,66.))-.5);
	float fade=smoothstep(.006,.018,length(fwidth(p)));
	float thread=mix(smoothstep(.14,.37,max(grid.x,grid.y)),.67,fade);
	float seam=1.-smoothstep(.013,.031,min(min(p.x,1.9-p.x),min(p.y,1.75-p.y)));
	ALBEDO=mix(vec3(.023,.19,.116),vec3(.048,.285,.212),.52+.25*drape)*(.59+UV.y*.41);
	ALPHA=min(.97,.43+.48*thread+.29*seam);
	ROUGHNESS=.94;
}
