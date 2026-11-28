shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 tint : source_color = vec4(0.75, 0.70, 0.61, 1.0);
uniform sampler2D patina_texture : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int finish = 0; // plaster, ceramic, paving, asphalt, glass, paint, fabric, barber glass, acrylic, aluminum, granite, printed sign, leaves, skin
uniform float grain = 0.14;
uniform float patina_strength : hint_range(0.0, 1.0) = 1.0;
uniform int textile = 0; // plain, canvas, denim, knit, stripes
uniform float rust : hint_range(0.0, 1.0) = 0.0;
uniform float glow : hint_range(0.0, 1.0) = 0.0;
uniform bool local_patina = false;
uniform bool vertex_tone = false;
uniform bool garment_weave = false;
uniform bool avatar_albedo_enabled = false;
uniform sampler2D avatar_albedo : source_color, filter_linear_mipmap_anisotropic;
uniform bool avatar_clip_alpha = false;
uniform vec4 avatar_shirt : source_color = vec4(0.52, 0.50, 0.47, 1.0);
uniform vec4 avatar_trousers : source_color = vec4(0.47, 0.46, 0.44, 1.0);
uniform float avatar_age : hint_range(0.0, 1.0) = 0.0;
uniform vec2 garment_fit = vec2(0.0);
uniform vec4 skirt_cut_plane = vec4(0.0);
uniform float shadow_hatching : hint_range(0.0, 1.0) = 1.0;
uniform float cutaway : hint_range(0.0, 1.0) = 0.0;
varying vec3 world_at;
varying vec3 world_normal;
varying vec3 surface_at;
varying vec3 surface_normal;
varying float pencil_strokes;
varying float matte_specular;
varying float fabric_sheen;

float hash_cell(vec2 p) {
	vec3 cell = fract(vec3(p.xyx) * 0.1031);
	cell += dot(cell, cell.yzx + 33.33);
	return fract((cell.x + cell.y) * cell.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash_cell(i), hash_cell(i + vec2(1.0, 0.0)), f.x),
		mix(hash_cell(i + vec2(0.0, 1.0)), hash_cell(i + vec2(1.0)), f.x), f.y);
}

float pencil_line(float phase, float width) {
	float stroke = abs(fract(phase) - 0.5);
	float pixel = clamp(fwidth(phase) * 0.43, 0.013, 0.145);
	float resolved = 1.0 - smoothstep(0.27, 0.68, fwidth(phase));
	return (1.0 - smoothstep(width, width + pixel, stroke)) * resolved;
}

float woven_rib(float phase) {
	float footprint = fwidth(phase);
	float rib = 1.0 - smoothstep(0.10, 0.34 + min(footprint * 0.26, 0.10), abs(fract(phase) - 0.5));
	return rib * (1.0 - smoothstep(0.24, 0.97, footprint));
}

float yarn_relief(vec2 cloth, int weave) {
	if (weave == 2) {
		vec2 thread = cloth * vec2(364.0, 296.0);
		float warp = woven_rib(thread.x);
		float pick = woven_rib(thread.y);
		float twill = woven_rib((thread.x - thread.y * 0.75) / 3.0);
		return mix(pick, warp, 0.69) * 0.76 + twill * 0.24;
	}
	if (weave == 3) {
		vec2 stitch = cloth * vec2(302.0, 220.0);
		float loop = sin(stitch.y * 6.2832) * 0.18;
		return woven_rib(stitch.x + loop) * (0.70 + 0.30 * woven_rib(stitch.y));
	}
	vec2 thread = cloth * vec2(400.0, 347.0);
	float warp = woven_rib(thread.x + 0.07 * sin(thread.y * 3.1416));
	float weft = woven_rib(thread.y + 0.08 * sin(thread.x * 3.1416));
	return 0.56 * max(warp, weft) + 0.44 * min(warp, weft);
}

void vertex() {
	if (garment_fit != vec2(0.0)) {
		float drape = 1.0 - smoothstep(-0.33, 0.095, VERTEX.y);
		VERTEX.z += (garment_fit.x + VERTEX.z * garment_fit.y) * drape;
	}
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	surface_at = world_at;
	surface_normal = world_normal;
	if (local_patina) {
		surface_at = VERTEX * vec3(length(MODEL_MATRIX[0].xyz),
			length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
		surface_normal = NORMAL;
	}
}

void fragment() {
	if (skirt_cut_plane.y > 0.5 && dot(world_at, skirt_cut_plane.xyz) > skirt_cut_plane.w) {
		discard;
	}
	if (cutaway > 0.0) {
		vec2 centered = (SCREEN_UV - vec2(0.5)) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y * 0.78, 1.0);
		float reveal = cutaway * (1.0 - smoothstep(0.42, 0.62, length(centered)));
		if (hash_cell(floor(FRAGCOORD.xy)) < reveal) {
			discard;
		}
	}

	vec3 facing = abs(normalize(surface_normal));
	vec2 surface = facing.y > 0.5 ? surface_at.xz :
		(facing.x > 0.5 ? surface_at.zy : surface_at.xy);
	vec3 color = tint.rgb;
	if (avatar_albedo_enabled) {
		vec4 base = texture(avatar_albedo, UV);
		if (avatar_clip_alpha && base.a < 0.35) {
			discard;
		}
		float gray = dot(base.rgb, vec3(0.2126, 0.7152, 0.0722));
		color = mix(base.rgb, vec3(gray), 0.35);
		float clothing_y = world_at.y - MODEL_MATRIX[3].y;
		float skin = smoothstep(0.055, 0.145, base.r - base.b) *
			smoothstep(0.085, 0.32, gray);
		float clothing = (1.0 - skin) * (1.0 - smoothstep(1.32, 1.45, clothing_y));
		vec3 dye = mix(avatar_trousers.rgb, avatar_shirt.rgb, smoothstep(0.87, 1.07, clothing_y));
		color *= mix(vec3(1.0), dye * 0.73 + vec3(0.76), clothing * 0.70);
		if (avatar_age > 0.0) {
			// The imported mesh marks scalp and facial regions in its second UV channel.
			float hair = UV2.x * (1.0 - smoothstep(0.10, 0.25, gray));
			vec3 grey_hair = mix(vec3(0.35, 0.338, 0.316), vec3(0.68, 0.662, 0.623),
				smoothstep(0.009, 0.094, gray) * 0.76 + noise(UV * vec2(250.0, 98.0)) * 0.24);
			color = mix(color, grey_hair, hair * avatar_age);
			float crease = pencil_line(UV.y * 263.0 + sin(UV.x * 123.0) * 1.3, 0.084);
			color *= 1.0 - UV2.y * crease * skin * avatar_age * 0.41;
		}
	}
	if (vertex_tone) {
		color *= COLOR.rgb;
	}
	float roughness = 0.77;
	float metallic = 0.0;
	float specular = 0.38;
	float pigment = 0.32;
	float fine = (noise(surface * 76.0) - 0.5)
		* (1.0 - smoothstep(0.30, 1.35, length(fwidth(surface * 76.0))));

	if (finish == 1 || finish == 2 || finish == 15) {
		vec2 scale = finish == 15 ? vec2(4.55, 12.85) : (finish == 1 ? vec2(6.25, 9.09) : vec2(2.5, 2.5));
		vec2 grid = surface * scale;
		vec2 pixel = clamp(fwidth(grid) * 0.42, vec2(0.004), vec2(0.20));
		if (finish == 2 || finish == 15) {
			grid.x += 0.5 * mod(floor(grid.y), 2.0);
		}
		vec2 cell = fract(grid);
		vec2 edge = min(cell, 1.0 - cell);
		float joint_width = finish == 1 ? 0.017 : 0.018;
		vec2 edges = 1.0 - smoothstep(vec2(joint_width) - pixel * 0.24,
			vec2(joint_width) + pixel, edge);
		float joint = max(edges.x, edges.y);
		float variation = hash_cell(floor(grid)) - 0.5;
		color *= 1.0 + variation * (finish == 15 ? 0.19 : (finish == 1 ? 0.077 : 0.12)) + fine * 0.055;
		color *= 1.0 - joint * (finish == 1 ? 0.22 : 0.31);
		roughness = mix(finish == 1 ? 0.58 : 0.80, 0.93, joint);
		pigment = finish == 1 ? 0.18 : 0.24;
		if (finish == 15) {
			color = mix(color, vec3(0.39, 0.34, 0.30), joint * 0.22);
			roughness = 0.91;
			pigment = 0.37;
		}

		vec2 bevel = smoothstep(vec2(joint_width), vec2(joint_width) + pixel, edge)
			* (1.0 - smoothstep(vec2(joint_width) + pixel,
				vec2(joint_width + 0.035) + pixel, edge));
		vec2 slope = (step(0.5, cell) * 2.0 - 1.0) * bevel * 0.13;
		vec3 world_facing = abs(normalize(world_normal));
		vec3 tile_bump = world_facing.y > 0.5 ? vec3(slope.x, 0.0, slope.y) :
			(world_facing.x > 0.5 ? vec3(0.0, slope.y, slope.x) : vec3(slope, 0.0));
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * tile_bump);
	} else if (finish == 3) {
		color *= 1.0 + fine * 0.33 + (noise(surface * 8.8) - 0.5) * 0.10
			+ (noise(surface * 0.41) - 0.5) * 0.11;
		roughness = 0.93;
		pigment = 0.32;
	} else if (finish == 4) {
		color *= 0.90 + noise(surface * 2.3) * 0.12;
		roughness = 0.40;
		specular = 0.33;
		pigment = 0.16;
	} else if (finish == 5) {
		color *= 1.0 + fine * grain * 0.22;
		roughness = 0.74;
		pigment = 0.19;
	} else if (finish == 6) {
		color *= 1.0 + fine * grain;
		roughness = 0.96;
		pigment = 0.20 + grain * 0.23;
	} else if (finish == 7) {
		float spiral = fract(UV.x + UV.y * 3.15);
		color = spiral < 0.24 ? vec3(0.62, 0.20, 0.16) :
			(spiral < 0.50 || spiral > 0.74 ? vec3(0.72, 0.67, 0.57) : vec3(0.23, 0.32, 0.39));
		roughness = 0.57;
		pigment = 0.12;
	} else if (finish == 8) {
		roughness = 0.61;
		specular = 0.30;
		pigment = 0.074;
	} else if (finish == 9) {
		float brushing = noise(surface * vec2(6.0, 155.0)) - 0.5;
		brushing *= 1.0 - smoothstep(0.23, 1.7, fwidth(surface.y * 155.0));
		color *= 1.0 + brushing * 0.10;
		roughness = 0.60 + brushing * 0.14;
		metallic = 0.30;
		specular = 0.37;
		pigment = 0.16;
	} else if (finish == 10) {
		color *= 1.0 + fine * 0.22 + (noise(surface * 25.0) - 0.5) * 0.08;
		roughness = 0.63;
		pigment = 0.19;
	} else if (finish == 11) {
		roughness = 0.63;
		specular = 0.30;
		pigment = 0.10;
	} else if (finish == 12) {
		color *= 0.96 + UV.x * 0.08;
		roughness = 0.88;
		specular = 0.24;
		pigment = 0.16;
	} else if (finish == 13) {
		roughness = 0.89;
		specular = 0.24;
		pigment = 0.085;
	} else if (finish == 14) {
		float ribbon = fract(UV.x - UV.y * 2.5);
		color = mix(vec3(0.15, 0.151, 0.145), tint.rgb, smoothstep(0.31, 0.36, ribbon)
			* (1.0 - smoothstep(0.69, 0.73, ribbon)));
		roughness = 0.73;
		pigment = 0.055;
	} else {
		color *= 1.0 + fine * grain * 0.54 + (noise(surface * 2.1) - 0.5) * grain * 0.24;
	}

	vec2 brush_scale = facing.y > 0.5 ? vec2(0.242, 0.211) : vec2(0.29, 0.145);
	brush_scale *= local_patina ? 10.8 : (finish == 3 ? 1.63 : 1.0);
	pigment *= patina_strength * (garment_weave ? 0.16 : (vertex_tone ? 0.63 : 1.0));
	vec3 brush = texture(patina_texture, surface * brush_scale).rgb;
	float wash = smoothstep(0.25, 0.66, dot(brush, vec3(0.68, 0.24, 0.08)));
	float dry_grain = (brush.b - 0.42) * pigment * 0.24;
	color *= 1.0 - pigment * (wash * 0.65 + 0.12) + dry_grain;
	fabric_sheen = 0.0;
	if (garment_weave) {
		float yarn = yarn_relief(UV, textile);
		float thread_bundles = yarn_relief(UV * 0.43, textile);
		float yarn_tone = noise(UV * vec2(101.0, 113.0)) - 0.5;
		float dye_tone = noise(UV * vec2(25.0, 40.0)) - 0.5;
		float wear = textile == 2 ? 1.0 - smoothstep(0.018, 0.065, abs(surface_at.x)) : 0.0;
		color *= 0.982 + yarn * 0.044 + thread_bundles * 0.032 + yarn_tone * 0.057 + dye_tone * 0.046 + wear * 0.058;
		roughness = 0.91 + yarn_tone * 0.063;
		specular = 0.14;
		fabric_sheen = textile == 3 ? 0.035 : 0.022;
		// Convert small yarn-height changes into view-space fiber normals.
		vec3 horizontal = dFdx(VERTEX);
		vec3 vertical = dFdy(VERTEX);
		vec3 tangent_u = cross(vertical, NORMAL);
		vec3 tangent_v = cross(NORMAL, horizontal);
		float area = dot(horizontal, tangent_u);
		if (abs(area) > 0.0000001) {
			vec3 bump = (tangent_u * dFdx(yarn) + tangent_v * dFdy(yarn)) / area;
			NORMAL = normalize(NORMAL - bump * 0.00024);
		}
	} else if (textile == 1) {
		float thread = woven_rib(surface.x * 230.0) * woven_rib(surface.y * 184.0);
		color *= 0.96 + thread * 0.19;
	} else if (textile == 2) {
		float twill = woven_rib(surface.x * 210.0 - surface.y * 130.0);
		float fade = 1.0 - smoothstep(0.032, 0.083, abs(surface_at.x));
		color = mix(color, color * vec3(1.14, 1.16, 1.19), fade * 0.54);
		color *= 0.96 + twill * 0.14;
	} else if (textile == 3) {
		float knit = woven_rib(surface.x * 96.0 + 0.12 * sin(surface.y * 289.0));
		color *= 0.93 + knit * 0.21;
	} else if (textile == 4) {
		float stripe = woven_rib((surface.y + sin(surface.x * 20.0) * 0.005) * 23.0);
		color = mix(color, color * vec3(0.55, 0.56, 0.59), stripe * 0.72);
		color *= 0.96 + woven_rib(surface.x * 155.0) * 0.12;
	}
	if (rust > 0.0) {
		float corrosion = noise(surface * 14.8) * 0.67 + noise(surface * 62.0) * 0.23 + brush.b * 0.10;
		float chips = smoothstep(0.71 - rust * 0.27, 0.78 - rust * 0.22, corrosion);
		vec3 oxide = mix(vec3(0.23, 0.14, 0.10), vec3(0.42, 0.28, 0.18), brush.b);
		color = mix(color, oxide, chips * 0.85);
		roughness = mix(roughness, 0.96, chips);
		metallic = mix(metallic, 0.0, chips);
	}
	float diagonal = dot(surface, vec2(8.65, 10.55)) + sin(surface.y * 21.0 + surface.x * 8.0) * 0.09;
	float crosswise = dot(surface, vec2(-10.19, 8.12)) + sin(surface.x * 20.0 - surface.y * 7.0) * 0.08;
	float tooth = mix(0.67, 1.0, hash_cell(floor(surface * vec2(49.0, 56.0))));
	float lines = pencil_line(diagonal, 0.072) * 0.47 + pencil_line(crosswise, 0.052) * 0.34;
	pencil_strokes = lines * tooth * (finish == 8 || finish == 13 || garment_weave ? 0.58 : 1.0);
	matte_specular = specular;
	float value = dot(color, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(value), color, 0.90);
	EMISSION = ALBEDO * glow;
	METALLIC = metallic;
	ROUGHNESS = roughness;
	SPECULAR = specular;
}

void light() {
	float facing_light = dot(NORMAL, LIGHT);
	float direct = max(0.0, facing_light) * ATTENUATION;
	vec3 energy = LIGHT_COLOR / PI;
	float bounced = 0.0;
	if (LIGHT_IS_DIRECTIONAL) {
		float cast_shadow = 1.0 - smoothstep(0.20, 0.91, ATTENUATION);
		float form_shadow = 1.0 - smoothstep(-0.08, 0.15, facing_light);
		float shadow = max(cast_shadow, form_shadow);
		// Reserve a little direction-independent fill so graphite can darken the shaded surface.
		bounced = 0.49 * (1.0 - shadow * pencil_strokes * shadow_hatching);
	}
	DIFFUSE_LIGHT += (direct + bounced) * energy;
	float highlight = pow(max(0.0, dot(NORMAL, normalize(LIGHT + VIEW))), mix(40.0, 7.0, ROUGHNESS));
	vec3 reflection = mix(vec3(0.055 * matte_specular), ALBEDO * 0.24, METALLIC);
	SPECULAR_LIGHT += energy * reflection * highlight * direct * SPECULAR_AMOUNT;
	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	SPECULAR_LIGHT += energy * ALBEDO * grazing * fabric_sheen * direct;
}
