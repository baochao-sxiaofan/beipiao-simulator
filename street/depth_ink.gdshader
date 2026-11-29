shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform float cutaway_active : hint_range(0.0, 1.0) = 0.0;

const vec2 DIRECTIONS[8] = vec2[8](
	vec2(1.0, 0.0), vec2(0.7071, 0.7071), vec2(0.0, 1.0), vec2(-0.7071, 0.7071),
	vec2(-1.0, 0.0), vec2(-0.7071, -0.7071), vec2(0.0, -1.0), vec2(0.7071, -0.7071)
);
const vec3 EDGE_COLOR = vec3(0.075, 0.070, 0.064);

float pixel_hash(vec2 p) {
	vec3 cell = fract(vec3(p.xyx) * 0.1031);
	cell += dot(cell, cell.yzx + 33.33);
	return fract((cell.x + cell.y) * cell.z);
}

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
	float above_surface = smoothstep(0.015, 0.15, signed_height);
	float horizon = smoothstep(0.04, 0.52, signed_height / max(0.001, distance));
	return above_surface * horizon * (1.0 - smoothstep(0.28, 1.65, distance));
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 base = texture(scene_color, uv).rgb;
	float depth = texture(scene_depth, uv).r;
	vec3 shaded = base;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	bool is_geometry = depth < 0.99995;
#else
	bool is_geometry = depth > 0.00005;
#endif

	if (is_geometry) {
		vec3 at = view_point(uv, depth, INV_PROJECTION_MATRIX);
		vec3 left = sample_point(uv - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
		vec3 right = sample_point(uv + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
		vec3 below = sample_point(uv - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
		vec3 above = sample_point(uv + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
		vec3 dx = abs(left.z - at.z) < abs(right.z - at.z) ? at - left : right - at;
		vec3 dy = abs(below.z - at.z) < abs(above.z - at.z) ? at - below : above - at;
		vec3 normal_raw = cross(dx, dy);
		vec3 normal = length(normal_raw) > 0.00001 ? normalize(normal_raw) : vec3(0.0, 0.0, 1.0);
		normal *= normal.z < 0.0 ? -1.0 : 1.0;

		// Per-pixel rotational jitter removes ring banding so FastSSAO-style contact shadows look clean.
		float spin = pixel_hash(floor(FRAGCOORD.xy)) * 6.2831853;
		float cs = cos(spin);
		float sn = sin(spin);
		mat2 rot = mat2(vec2(cs, -sn), vec2(sn, cs));

		float ao = 0.0;
		for (int i = 0; i < 8; i++) {
			vec2 dir = (rot * DIRECTIONS[i]) * px;
			vec3 near_s = sample_point(uv + dir * 3.8, INV_PROJECTION_MATRIX);
			vec3 far_s = sample_point(uv + dir * 11.5, INV_PROJECTION_MATRIX);
			ao += max(contact_shadow(at, normal, near_s), contact_shadow(at, normal, far_s) * 0.80);
		}
		ao = clamp(ao * 0.25, 0.0, 0.66);

		float distance_to_actor = length((uv - vec2(0.5)) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y * 0.78, 1.0));
		float cutaway_ring = smoothstep(0.39, 0.44, distance_to_actor)
			* (1.0 - smoothstep(0.59, 0.65, distance_to_actor)) * cutaway_active;
		float continuous_surface = 1.0 - cutaway_ring * 0.965;
		ao *= continuous_surface;

		// Keep crease accent ultra-subtle on near architectural edges so contact AO carries volume naturally.
		float crease = max(abs(left.z + right.z - 2.0 * at.z), abs(below.z + above.z - 2.0 * at.z));
		float edge_threshold = 0.036 + abs(at.z) * 0.006;
		float near_fade = 1.0 - smoothstep(9.0, 20.0, abs(at.z));
		float contour = smoothstep(edge_threshold, edge_threshold * 3.8, crease) * near_fade;

		shaded = base * (1.0 - ao * 0.74);
		shaded = mix(shaded, EDGE_COLOR, contour * continuous_surface * 0.042);
	}

	ALBEDO = shaded;
	ALPHA = 1.0;
}
