shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform float cutaway_active : hint_range(0.0, 1.0) = 0.0;

const vec2 DIRECTIONS[8] = vec2[8](
	vec2(1, 0), vec2(0.707, 0.707), vec2(0, 1), vec2(-0.707, 0.707),
	vec2(-1, 0), vec2(-0.707, -0.707), vec2(0, -1), vec2(0.707, -0.707)
);
const vec3 EDGE_COLOR = vec3(0.081, 0.074, 0.067);

vec3 view_point(vec2 uv, float depth, mat4 inverse_projection) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, depth) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, depth);
#endif
	vec4 point = inverse_projection * vec4(ndc, 1.0);
	return point.xyz / point.w;
}

vec3 sample_point(vec2 uv, mat4 inverse_projection) {
	return view_point(uv, texture(scene_depth, uv).r, inverse_projection);
}

float contact_shadow(vec3 at, vec3 normal, vec3 sample_at) {
	vec3 delta = sample_at - at;
	float distance = length(delta);
	float signed_height = dot(delta, normal);
	float above_surface = smoothstep(0.018, 0.17, signed_height);
	float horizon = smoothstep(0.03, 0.55, signed_height / max(0.001, distance));
	return above_surface * horizon * (1.0 - smoothstep(0.24, 1.35, distance));
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 base = texture(scene_color, uv).rgb;
	float depth = texture(scene_depth, uv).r;
	vec3 inked = base;
	if (depth > 0.00001) {
		vec3 at = view_point(uv, depth, INV_PROJECTION_MATRIX);
		vec3 left = sample_point(uv - vec2(px.x, 0), INV_PROJECTION_MATRIX);
		vec3 right = sample_point(uv + vec2(px.x, 0), INV_PROJECTION_MATRIX);
		vec3 below = sample_point(uv - vec2(0, px.y), INV_PROJECTION_MATRIX);
		vec3 above = sample_point(uv + vec2(0, px.y), INV_PROJECTION_MATRIX);
		vec3 dx = abs(left.z - at.z) < abs(right.z - at.z) ? at - left : right - at;
		vec3 dy = abs(below.z - at.z) < abs(above.z - at.z) ? at - below : above - at;
		vec3 normal_raw = cross(dx, dy);
		vec3 normal = length(normal_raw) > 0.00001 ? normalize(normal_raw) : vec3(0, 0, 1);
		normal *= normal.z < 0.0 ? -1.0 : 1.0;

		float ao = 0.0;
		for (int i = 0; i < 8; i++) {
			vec2 direction = DIRECTIONS[i] * px;
			vec3 inner = sample_point(uv + direction * 5.8, INV_PROJECTION_MATRIX);
			vec3 outer = sample_point(uv + direction * 13.6, INV_PROJECTION_MATRIX);
			ao += max(contact_shadow(at, normal, inner), contact_shadow(at, normal, outer) * 0.77);
		}
		ao = clamp(ao * 0.17, 0.0, 0.43);
		float distance_to_actor = length((uv - vec2(0.5)) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y * 0.78, 1.0));
		float cutaway_ring = smoothstep(0.39, 0.44, distance_to_actor)
			* (1.0 - smoothstep(0.59, 0.65, distance_to_actor)) * cutaway_active;
		float continuous_surface = 1.0 - cutaway_ring * 0.965;
		ao *= continuous_surface;

		float crease = max(abs(left.z + right.z - 2.0 * at.z), abs(below.z + above.z - 2.0 * at.z));
		float edge_threshold = 0.016 + abs(at.z) * 0.003;
		float contour = smoothstep(edge_threshold, edge_threshold * 4.5, crease);
		inked = base * (1.0 - ao * 0.65);
		inked = mix(inked, EDGE_COLOR, contour * continuous_surface * 0.36);
	}

	ALBEDO = inked;
	ALPHA = 1.0;
}
