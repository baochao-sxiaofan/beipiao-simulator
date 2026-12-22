shader_type spatial;
render_mode specular_schlick_ggx;

// The horizon is evaluated from the world-space reflection. No second camera
// or screen reads are needed, including on the Compatibility renderer.
uniform vec4 tint : source_color;
uniform bool glazing = false;

varying float pane_height;

void vertex() {
	pane_height = VERTEX.y;
}

void fragment() {
	vec3 ray = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float skyline = 0.25 + 0.09*sin(6.0*ray.x + 3.0*ray.z) + 0.04*sin(17.0*ray.z);
	float sky = smoothstep(skyline - 0.06, skyline + 0.08, ray.y);
	float sill = smoothstep(-0.45, 0.02, ray.y);
	vec3 horizon = mix(vec3(.16,.15,.13), vec3(.32,.36,.38), sill);
	horizon = mix(horizon, vec3(.76,.83,.90) - .18*ray.y, sky);
	if (glazing) {
		// A shaded dashboard edge, graded glass and a cool upper sun strip.
		float lower = smoothstep(.83, 1.30, pane_height);
		float visor = smoothstep(1.235, 1.375, pane_height);
		float reflection = .095 + .22*edge + .105*sky + .22*lower;
		vec3 interior = mix(vec3(.047,.060,.071), vec3(.075,.124,.143), lower);
		vec3 glass = mix(interior, horizon, reflection);
		ALBEDO = mix(glass, glass*vec3(.62,.77,.84), visor);
		ROUGHNESS = .16;
		METALLIC = .26;
	} else {
		float shoulder = smoothstep(-.08,.02,ray.y) * (1.0-smoothstep(.05,.22,ray.y));
		ALBEDO = mix(tint.rgb * (.82 + .18*sill),horizon,.022 + .123*sky + .19*edge + .088*shoulder);
		ROUGHNESS = .26;
		METALLIC = .24;
	}
	SPECULAR = .46;
}
