shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform bool city_horizon = false;
uniform float reach_scale = 1.0;
uniform float cutaway_active : hint_range(0.0, 1.0) = 0.0;

float view_depth(float value, mat4 inv_projection) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	float ndc = value * 2.0 - 1.0;
#else
	float ndc = value;
#endif
	return -(inv_projection[2].z * ndc + inv_projection[3].z)
		/ (inv_projection[2].w * ndc + inv_projection[3].w);
}

vec3 view_point(vec2 uv, float depth, mat4 inv_projection) {
	return vec3((uv * 2.0 - 1.0) * vec2(inv_projection[0].x, inv_projection[1].y) * depth, -depth);
}

float district_hash(float n) {
	return fract(sin(n*13.727)*1325.45);
}

// Two distant bands of rooftops occupy only the sky beyond the playable streets.
vec3 rooftops(vec3 sky, vec3 ray) {
	float yaw = atan(ray.x,ray.z) / 6.2831853 + .5;
	float elevation = ray.y;
	float dusk = 1.-smoothstep(.17,.45,sky.r);
	vec3 horizon = sky;
	for(int i=0;i<2;i++){
		float u = yaw * (i==0?103.:68.) + float(i)*7.35;
		float id = floor(u);
		float x = fract(u);
		float seed = district_hash(id+18.);
		float h = (i==0?.073:.035)+seed*(i==0?.131:.085);
		float side = .54+.23*district_hash(id-5.);
		h += .013*step(.26,x)*step(x,.48);
		h += .023*step(.66,x)*step(x,.676)*step(.63,seed);
		if(elevation<h && x<.94){
			vec2 cell=vec2(x*8.,elevation*71.);
			vec2 frame=abs(fract(cell)-.5);
			float windows=step(frame.x,.29)*step(frame.y,.225);
			float lit=step(.76,district_hash(id*17.+floor(cell.x)+floor(cell.y)*7.));
			float tint=.79-seed*.12-.1*step(side,x)-.08*windows;
			vec3 block=sky*vec3(.9,.99,1.09)*tint+vec3(.71,.47,.17)*lit*windows*dusk;
			horizon=mix(sky,block,i==0?.36:.68);
		}
	}
	return mix(sky,horizon,smoothstep(-.12,.026,elevation));
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 base = texture(scene_color, uv).rgb;
	float raw_depth = texture(scene_depth,uv).r;
	float depth = view_depth(raw_depth, INV_PROJECTION_MATRIX);
	if(city_horizon && raw_depth < .000001){
		vec3 ray = normalize(mat3(INV_VIEW_MATRIX)*view_point(uv,1.,INV_PROJECTION_MATRIX));
		if(ray.y < .26 && ray.y > -.12){base = rooftops(base,ray);}
	}
	float near_fade = 1.0 - smoothstep(16.0, 30.0, depth/reach_scale);
	if (near_fade > 0.001) {
		vec2 x = vec2(1.8 / VIEWPORT_SIZE.x, 0.0);
		vec2 y = vec2(0.0, 1.8 / VIEWPORT_SIZE.y);
		float l = view_depth(texture(scene_depth, uv - x).r, INV_PROJECTION_MATRIX);
		float r = view_depth(texture(scene_depth, uv + x).r, INV_PROJECTION_MATRIX);
		float b = view_depth(texture(scene_depth, uv - y).r, INV_PROJECTION_MATRIX);
		float a = view_depth(texture(scene_depth, uv + y).r, INV_PROJECTION_MATRIX);
		vec3 p = view_point(uv, depth, INV_PROJECTION_MATRIX);
		vec3 dx = abs(l-depth) < abs(r-depth) ? p-view_point(uv-x,l,INV_PROJECTION_MATRIX) : view_point(uv+x,r,INV_PROJECTION_MATRIX)-p;
		vec3 dy = abs(b-depth) < abs(a-depth) ? p-view_point(uv-y,b,INV_PROJECTION_MATRIX) : view_point(uv+y,a,INV_PROJECTION_MATRIX)-p;
		vec3 normal = normalize(cross(dx,dy) + vec3(0.0,0.0,0.00000001));
		// Reconstruct nearby occluders from depth. Ignore discontinuities behind the receiver.
		normal *= sign(dot(normal, -p));
		float occ = 0.0;
		float angle = fract(52.982 * fract(dot(FRAGCOORD.xy,vec2(.06711,.005837)))) * 6.283;
		vec2 radius = vec2(INV_PROJECTION_MATRIX[0].x,INV_PROJECTION_MATRIX[1].y) * depth;
		for (int i=0; i<14; i++) {
			float reach = .035 + .84 * pow(float(i)/14.,1.63);
			vec2 tap = uv + vec2(cos(angle),sin(angle))*reach*.5/radius;
			float z = view_depth(texture(scene_depth,tap).r,INV_PROJECTION_MATRIX);
			vec3 offset = view_point(tap,z,INV_PROJECTION_MATRIX) - p;
			float d = max(.001, length(offset));
			float facing = max(0., (dot(normal,offset)-.006)/d-.065);
			occ += facing * (1.-smoothstep(.08,.94,d));
			angle += 2.4;
		}
		base *= 1.-min(.57,occ*.097)*near_fade*(1.-cutaway_active*.72);
	}
	ALBEDO = base;
	ALPHA = 1.0;
}
