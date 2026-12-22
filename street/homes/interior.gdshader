shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 tint : source_color;
uniform int kind;
uniform sampler2D wood : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D patina : repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec2 room;
uniform vec4 windows[4]; // centre, clear width, sill, head
uniform int window_count;
uniform vec4 depths;
uniform float daylight;
varying vec3 point;
varying vec3 axis;
varying vec3 local_point;

float hash(vec2 p){
	vec3 v = fract(p.xyx * vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p){
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
float grid(vec2 p,float w){
	vec2 e=abs(fract(p)-.5);
	vec2 a=smoothstep(vec2(.5-w)-fwidth(p)*.35,vec2(.5-w)+fwidth(p)*.35,e);
	return max(a.x,a.y);
}
void vertex(){
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=MODEL_NORMAL_MATRIX*NORMAL;
	local_point=VERTEX;
}
void fragment(){
	vec3 n=abs(normalize(axis));
	vec2 p=n.y>.6 ? point.xz : (n.x>.6 ? point.zy : point.xy);
	vec3 c=tint.rgb;
	float m=noise(p*.88)*.5+noise(p*4.)*.29+noise(p*19.)*.21;
	float fine=texture(patina,p*.69).b-.45;
	float g=hash(floor(p*162.))-.5;
	ROUGHNESS=.76;
	SPECULAR=.28;
	if(kind==1 || kind==2){ // timber and staggered boards
		vec2 plank=p*vec2(.73,5.7);
		plank.x+=hash(vec2(floor(plank.y)))*5.;
		float variation=hash(floor(plank));
		vec2 uv=p*vec2(.47,1.34);
		if(kind==2){
			uv.y+=variation;
			c*=.88+.23*variation-.28*grid(plank,.004);
		}
		float grain=texture(wood,uv).r;
		c*=.79+grain*.34+.13*fine+.16*(noise(uv*vec2(5,74)+m)-.5);
		ROUGHNESS=.48;
	} else if(kind==3 || kind==4){ // porcelain and bookmatched stone
		vec2 tile=p*(kind==3?3.333:1.12);
		float seam=grid(tile,kind==3?.012:.003);
		float vein=1.-smoothstep(.001,.034,abs(noise(p*vec2(1.2,.67)+m*.65)-.51));
		c*=1.-seam*.31+g*.025+(m-.5)*.09;
		if(kind==4){c*=1.-.205*vein;}
		ROUGHNESS=.23+.52*seam;
		SPECULAR=.53;
	} else if(kind==5 || kind==6){ // plaster, damp cellar render
		float scale=kind==5?.17:.55;
		c*=1.+(m-.5)*scale+fine*scale+g*.047;
		if(kind==6){
			float rim=1.-smoothstep(.0,.89,point.y);
			float bleed=noise(p*vec2(12.,1.4))*.18 + m*.7 + rim*.16;
			if(n.y>.6){bleed=m*.56+rim*.22;}
			c=mix(c,c*vec3(.58,.58,.51),smoothstep(.59,.72,bleed));
		}
	} else if(kind==7 || kind==8){ // linen and woven check
		c*=.98+g*.17+fine*.11+.09*m;
		if(kind==8){
			c*=1.-.27*grid(p*5.3,.082)-.23*grid(p*5.3+.1,.017);
		}
		ROUGHNESS=.95;
	} else if(kind==9){
		METALLIC=.59;
		ROUGHNESS=.32;
	} else if(kind==10){
		EMISSION=c*1.12;
	} else if(kind==11){
		float haze=clamp((point.y-.45)*.51,.0,1.);
		float skyline=step(point.y,1.+hash(vec2(floor(p.x*2.),.2))*.8);
		EMISSION=mix(vec3(.98,.87,.63),vec3(.59,.78,.92),haze)*(.075+daylight*.78)*(1.-.27*skyline);
		c*=.27;
	} else if(kind==12){ // cut-pile rug, double inset border and diamond weave
		vec2 edge=abs(local_point.xz)*2.;
		float d=max(edge.x,edge.y);
		float jacquard=grid(vec2(p.x+p.y,p.x-p.y)*3.4,.037);
		c*=.92+.24*g+.10*jacquard;
		c=mix(c,vec3(.76,.59,.36),.56*(step(.81,d)-step(.84,d)+step(.91,d)-step(.93,d)));
	}
	vec2 edge=min(point.xz,room-point.xz);
	float base=smoothstep(.0,.46,min(edge.x,edge.y));
	float wall=smoothstep(.0,.34,point.y);
	c*=.70+.30*max(base,wall);
	c*=1.-.14*(1.-n.y)*(1.-wall);
	// Analytic sunlight projection from the glazed openings onto all nearby geometry.
	float sun=0.;
	for(int i=0;i<window_count;i++){
		vec4 w=windows[i];
		float reach=point.z-depths[i];
		float x=abs(point.x-reach*.46-w.x);
		float y=point.y+reach*.76;
		float pen=.014+.021*max(.0,reach);
		float beam=smoothstep(-pen,pen,min(w.y*.5-x,min(y-w.z,w.w-y)));
		beam*=smoothstep(.026,.026+pen,x)*smoothstep(.016,.016+pen,abs(w.w-.42-y));
		sun+=beam*step(.0,reach);
	}
	c*=vec3(.89,.93,.94)+daylight*sun*vec3(.33,.23,.12);
	ALBEDO=c;
}
