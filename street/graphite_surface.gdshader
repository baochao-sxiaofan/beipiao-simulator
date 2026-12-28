shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 tint : source_color = vec4(0.75, 0.70, 0.61, 1.0);
uniform sampler2D patina_texture : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_texture : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_detail_texture = false;
uniform float detail_uv_scale = 0.42;
uniform float detail_strength : hint_range(0.0, 1.0) = 0.36;
uniform int finish = 0; // 0:plaster, 1:ceramic, 2:paving, 3:asphalt, 4:glass, 5:paint, 6:fabric, 7:barber, 8:acrylic, 9:aluminum, 10:granite, 11:sign, 12:leaves, 13:skin, 14:curb_warn, 15:brick, 16:bark
uniform float grain = 0.14;
uniform float patina_strength : hint_range(0.0, 1.0) = 0.30;
uniform int textile = 0; // plain, canvas, denim, knit, stripes
uniform float rust : hint_range(0.0, 1.0) = 0.0;
uniform float diffuser_wear : hint_range(0.0, 1.0) = 0.0;
uniform float glow : hint_range(0.0, 2.5) = 0.0;
uniform bool use_sign_texture = false;
uniform sampler2D sign_albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform bool use_sign_emission_mask = false;
uniform sampler2D sign_emission_tex : filter_linear_mipmap_anisotropic;
uniform vec4 sign_fill : source_color = vec4(0.0);
uniform bool local_patina = false;
uniform bool vertex_tone = false;
uniform bool weathered_paving = false;
uniform int street_surface = 0; // asphalt, road paint, poured slab, facade, residential glazing
uniform int architectural_profile = 0;
uniform sampler2D architecture_base : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D architecture_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D architecture_orm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool garment_weave = false;
uniform bool avatar_albedo_enabled = false;
uniform sampler2D avatar_albedo : source_color, filter_linear_mipmap_anisotropic;
uniform bool avatar_clip_alpha = false;
uniform vec4 avatar_shirt : source_color = vec4(0.52, 0.50, 0.47, 1.0);
uniform vec4 avatar_trousers : source_color = vec4(0.47, 0.46, 0.44, 1.0);
uniform float avatar_age : hint_range(0.0, 1.0) = 0.0;
uniform vec2 garment_fit = vec2(0.0);
uniform vec4 skirt_cut_plane = vec4(0.0);
uniform float shadow_hatching : hint_range(0.0, 1.0) = 0.0;
uniform float cutaway : hint_range(0.0, 1.0) = 0.0;
uniform float cutaway_floor_height = 2.05;
uniform float hide_skin = 0.0;
varying vec3 world_at;
varying vec3 world_normal;
varying vec3 surface_at;
varying vec3 surface_normal;
varying float matte_specular;
varying vec3 brush_axis_view;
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

vec3 apply_bump(vec3 normal, mat4 view_mat, vec2 slope, float strength) {
	vec3 world_facing = abs(normalize(world_normal));
	vec3 bump = world_facing.y > 0.5 ? vec3(slope.x, 0.0, slope.y) :
		(world_facing.x > 0.5 ? vec3(0.0, slope.y, slope.x) : vec3(slope, 0.0));
	return normalize(normal + mat3(view_mat) * (bump * strength));
}

void vertex() {
	if (garment_fit != vec2(0.0)) {
		float drape = 1.0 - smoothstep(-0.33, 0.095, VERTEX.y);
		VERTEX.z += (garment_fit.x + VERTEX.z * garment_fit.y) * drape;
	}
	world_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	vec3 brush_axis = abs(world_normal.x) > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	brush_axis_view = mat3(VIEW_MATRIX) * brush_axis;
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
	if (cutaway > 0.0 && world_at.y >= cutaway_floor_height) {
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
	if (use_sign_texture) {
		color = texture(sign_albedo_tex, UV).rgb * tint.rgb;
	}
	if (avatar_albedo_enabled) {
		vec4 base = texture(avatar_albedo, UV);
		if (avatar_clip_alpha && base.a < 0.35) {
			discard;
		}
		float gray = dot(base.rgb, vec3(0.2126, 0.7152, 0.0722));
		color = mix(base.rgb, vec3(gray), 0.22);
		float clothing_y = world_at.y - MODEL_MATRIX[3].y;
		float skin = smoothstep(0.055, 0.145, base.r - base.b) *
			smoothstep(0.085, 0.32, gray);
		if (hide_skin > 0.5 && skin > 0.35) {
			discard;
		}
		float clothing = (1.0 - skin) * (1.0 - smoothstep(1.32, 1.45, clothing_y));
		vec3 dye = mix(avatar_trousers.rgb, avatar_shirt.rgb, smoothstep(0.87, 1.07, clothing_y));
		color *= mix(vec3(1.0), dye * 0.73 + vec3(0.76), clothing * 0.70);
		if (avatar_age > 0.0) {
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

	float roughness = 0.84;
	float metallic = 0.0;
	float grout = 0.0;
	float specular = 0.42;
	float pigment = 0.22;
	bool pbr_ground = architectural_profile == 1 || architectural_profile == 6;
	float micro_n = noise(surface * 52.0);
	float fine = (micro_n - 0.5) * (1.0 - smoothstep(0.35, 1.45, length(fwidth(surface * 52.0))));
	float macro_n = noise(surface * 0.65);

	if (architectural_profile == 6) {
		float road_macro = noise(surface * 0.17);
		float wheel_band = smoothstep(0.36, 0.72, noise(surface * vec2(0.14, 0.62)));
		float oil_patch = smoothstep(0.60, 0.84, noise(surface * 0.42 + vec2(3.1, 7.4)));
		color *= 0.90 + road_macro * 0.14 - wheel_band * 0.065 - oil_patch * 0.085;
		roughness = mix(0.88, 0.58, wheel_band * 0.65 + oil_patch * 0.35);
		specular = mix(0.24, 0.44, wheel_band * 0.60 + oil_patch * 0.40);
		pigment = 0.08;
	} else if (architectural_profile == 2 && (finish == 15 || finish == 2)) {
		// Use the high-res 16x8 masonry PBR brick courses directly without a second conflicting procedural grid.
		float wall_macro = noise(surface * 0.32);
		float warm_shift = noise(surface * 0.78 + vec2(5.2, 1.7)) - 0.5;
		color *= (0.91 + wall_macro * 0.15) * (vec3(1.0) + vec3(0.045, 0.010, -0.040) * warm_shift);
		roughness = 0.86;
		specular = 0.28;
		pigment = 0.24;
	} else if (finish == 1 || finish == 2 || finish == 15) {
		vec2 scale = finish == 15 ? vec2(4.55, 12.85) : (finish == 1 ? vec2(6.25, 9.09) : vec2(1.80, 2.86));
		vec2 grid = surface * scale;
		vec2 pixel = clamp(fwidth(grid) * 0.40, vec2(0.003), vec2(0.18));
		if (finish == 2 || finish == 15) {
			grid.x += 0.5 * mod(floor(grid.y), 2.0);
		}
		vec2 cell = fract(grid);
		vec2 edge = min(cell, 1.0 - cell);
		float joint_width = finish == 1 ? 0.012 : 0.010;
		vec2 edges = 1.0 - smoothstep(vec2(joint_width) - pixel * 0.22,
			vec2(joint_width) + pixel, edge);
		float joint_resolved = 1.0 - smoothstep(0.22, 0.56, max(fwidth(grid.x), fwidth(grid.y)));
		float joint = max(edges.x, edges.y) * joint_resolved;
		float variation = hash_cell(floor(grid)) - 0.5;
		float warm_var = hash_cell(floor(grid) + vec2(37.0, 91.0)) - 0.5;
		color *= 1.0 + variation * (finish == 15 ? 0.22 : (finish == 1 ? 0.11 : 0.19)) + fine * 0.05;
		if (finish == 2) {
			// Subtle warm/cool weathered concrete paver variation + dusty joint edges & foot-traffic mottling
			float walk_wear = noise(surface * 0.24 + vec2(4.1, 2.3));
			float joint_halo = (1.0 - smoothstep(joint_width, joint_width + 0.075, min(edge.x, edge.y))) * joint_resolved;
			color *= vec3(1.0) + vec3(0.036, 0.016, -0.032) * warm_var;
			color *= (0.94 + walk_wear * 0.11) * (1.0 - joint_halo * 0.065);
		}
		color *= 1.0 - joint * (finish == 1 ? 0.18 : 0.26);
		if (finish == 2) {
			grout = joint;
		}
		if (finish == 1) {
			roughness = mix(0.36, 0.90, joint);
			specular = mix(0.56, 0.20, joint);
			pigment = 0.14;
		} else if (finish == 2) {
			roughness = mix(0.76 + variation * 0.09, 0.96, joint);
			specular = 0.30;
			pigment = 0.18;
		} else {
			color = mix(color, vec3(0.36, 0.32, 0.28), joint * 0.26);
			roughness = 0.90;
			specular = 0.26;
			pigment = 0.32;
		}
		vec2 bevel = smoothstep(vec2(joint_width), vec2(joint_width) + pixel, edge)
			* (1.0 - smoothstep(vec2(joint_width) + pixel,
				vec2(joint_width + 0.045) + pixel, edge));
		vec2 slope = (step(0.5, cell) * 2.0 - 1.0) * bevel * joint_resolved;
		if (architectural_profile == 0 || architectural_profile == 1) {
			NORMAL = apply_bump(NORMAL, VIEW_MATRIX, slope, finish == 1 ? 0.14 : 0.13);
		}
	} else if (finish == 3) {
		float macro_patch = noise(surface * 0.22);
		float damp_track = smoothstep(0.42, 0.72, noise(surface * vec2(0.18, 0.55)));
		float aggregate = (noise(surface * 22.0) - 0.5) * 0.09;
		float is_dark_tarmac = 1.0 - smoothstep(0.15, 0.27, dot(tint.rgb, vec3(0.2126, 0.7152, 0.0722)));
		color *= 0.92 + macro_patch * 0.14 + fine * 0.22 + aggregate;
		color *= mix(1.0, 0.87, damp_track * 0.45 * is_dark_tarmac);
		roughness = mix(0.92, 0.56, damp_track * 0.75 * is_dark_tarmac);
		specular = mix(0.30, 0.56, damp_track * is_dark_tarmac);
		pigment = 0.24;
		if (architectural_profile == 0) {
			NORMAL = apply_bump(NORMAL, VIEW_MATRIX, vec2(fine, aggregate * 4.0), 0.045);
		}
	} else if (finish == 4) {
		float reflection_band = noise(surface * 0.60) * 0.14 + (noise(surface * 2.4) - 0.5) * 0.08;
		color *= 0.90 + reflection_band;
		roughness = 0.12;
		metallic = 0.22;
		specular = 0.82;
		pigment = 0.06;
	} else if (finish == 5) {
		color *= 1.0 + fine * grain * 0.20 + (macro_n - 0.5) * 0.04;
		roughness = 0.46;
		specular = 0.48;
		pigment = 0.14;
	} else if (finish == 6) {
		color *= 1.0 + fine * grain * 0.65;
		roughness = 0.88;
		specular = 0.22;
		pigment = 0.14 + grain * 0.16;
	} else if (finish == 7) {
		float spiral = fract(UV.x + UV.y * 3.15);
		color = spiral < 0.24 ? vec3(0.62, 0.20, 0.16) :
			(spiral < 0.50 || spiral > 0.74 ? vec3(0.72, 0.67, 0.57) : vec3(0.23, 0.32, 0.39));
		roughness = 0.24;
		specular = 0.65;
		pigment = 0.08;
	} else if (finish == 8) {
		color *= 1.0 + fine * 0.065 + (macro_n - 0.5) * 0.06;
		roughness = 0.38;
		specular = 0.50;
		pigment = 0.18;
	} else if (finish == 9) {
		float brushing = noise(surface * vec2(6.0, 155.0)) - 0.5;
		brushing *= 1.0 - smoothstep(0.23, 1.7, fwidth(surface.y * 155.0));
		color *= 1.0 + brushing * 0.09;
		roughness = 0.32 + brushing * 0.12;
		metallic = 0.64;
		specular = 0.68;
		pigment = 0.10;
	} else if (finish == 10) {
		float mineral = (noise(surface * 36.0) - 0.5) * 0.09;
		color *= 1.0 + fine * 0.16 + mineral;
		roughness = 0.40;
		specular = 0.54;
		pigment = 0.14;
		if (pbr_ground) {
			pigment = 0.0;
		} else if (weathered_paving) {
			vec2 grit_uv = surface * 48.0;
			float resolved = 1.0 - smoothstep(0.34, 1.12, length(fwidth(grit_uv)));
			vec2 slope = vec2(noise(grit_uv + vec2(0.3, 0.0)), noise(grit_uv + vec2(0.0, 0.3))) - 0.5;
			float wear = smoothstep(0.40, 0.72, noise(surface * 0.20));
			color *= 0.96 + resolved * mineral * 1.45 + wear * 0.048;
			roughness = mix(0.83, 0.58, wear) + fine * 0.038 * resolved;
			specular = 0.27;
			if (architectural_profile == 0) {
				NORMAL = apply_bump(NORMAL, VIEW_MATRIX, slope * resolved, 0.042);
			}
		}
	} else if (finish == 11) {
		roughness = use_sign_texture ? 0.42 : 0.56;
		specular = use_sign_texture ? 0.50 : 0.38;
		pigment = use_sign_texture ? 0.03 : 0.08;
	} else if (finish == 12) {
		color *= 0.88 + UV.x * 0.18 + (macro_n - 0.5) * 0.08;
		roughness = 0.68;
		specular = 0.30;
		pigment = 0.06;
	} else if (finish == 13) {
		roughness = 0.60;
		specular = 0.34;
		pigment = 0.04;
	} else if (finish == 14) {
		float ribbon = fract(UV.x - UV.y * 2.5);
		color = mix(vec3(0.15, 0.151, 0.145), tint.rgb, smoothstep(0.31, 0.36, ribbon)
			* (1.0 - smoothstep(0.69, 0.73, ribbon)));
		roughness = 0.62;
		specular = 0.36;
		pigment = 0.05;
	} else if (finish == 16) {
		vec2 bark_uv = UV.x > 0.001 || UV.y > 0.001 ? UV : vec2(surface.x * 0.75, surface.y * 0.38);
		vec4 bark = texture(detail_texture, bark_uv);
		color *= 0.76 + bark.r * 0.56;
		color = mix(color, color * vec3(0.72, 0.68, 0.60), bark.g * 0.45);
		roughness = clamp(bark.b, 0.68, 0.96);
		specular = 0.22;
		pigment = 0.28;
		if (use_detail_texture && architectural_profile == 0) {
			NORMAL = apply_bump(NORMAL, VIEW_MATRIX, vec2(bark.g - 0.5, (bark.r - 0.5) * 0.5), 0.14);
		}
	} else {
		color *= 1.0 + fine * grain * 0.42 + (macro_n - 0.5) * grain * 0.25;
		roughness = 0.86;
		specular = 0.32;
	}

	// Real procedural PBR detail texture sampling (albedo mottling, micro-bump & wear roughness).
	if (use_detail_texture && architectural_profile == 0 && finish != 4 && finish != 7 && finish != 11 && finish != 13 && finish != 14 && finish != 16) {
		vec4 dtex = texture(detail_texture, surface * detail_uv_scale);
		vec4 dmacro = texture(detail_texture, surface * (detail_uv_scale * 0.27) + vec2(0.17, 0.31));
		float grime_mod = (0.76 + dtex.r * 0.48) * (0.88 + dmacro.a * 0.24);
		color *= mix(1.0, grime_mod, detail_strength);
		roughness = clamp(mix(roughness, dtex.b, detail_strength * 0.48), 0.12, 0.98);
		if (finish == 0 || finish == 1 || finish == 2 || finish == 3 || finish == 10 || finish == 15) {
			NORMAL = apply_bump(NORMAL, VIEW_MATRIX, vec2(dtex.g - 0.5, dmacro.g - 0.5), detail_strength * 0.22);
		}
	}

	// Ground-contact dampness & subtle urban weathering along exterior masonry bases.
	if (!local_patina && (finish == 0 || finish == 1 || finish == 2 || finish == 15) && glow < 0.05) {
		float curb_grime = (1.0 - smoothstep(0.12, 1.05, world_at.y)) * smoothstep(-0.05, 0.16, world_at.y);
		float streak = noise(vec2(surface.x * 1.8, surface.y * 0.45));
		color *= 1.0 - curb_grime * (0.028 + streak * 0.065);
	}

	vec2 brush_scale = facing.y > 0.5 ? vec2(0.242, 0.211) : vec2(0.29, 0.145);
	brush_scale *= local_patina ? 10.8 : (finish == 3 ? 1.63 : (finish == 8 ? 2.4 : 1.0));
	pigment *= patina_strength * (garment_weave ? 0.16 : (vertex_tone ? 0.50 : 1.0));
	vec3 brush = texture(patina_texture, surface * brush_scale).rgb;
	float wash = smoothstep(0.25, 0.66, dot(brush, vec3(0.68, 0.24, 0.08)));
	float dry_grain = (brush.b - 0.42) * pigment * 0.18;
	float patina_mix = pbr_ground ? 0.0 : 0.38;
	color *= 1.0 + (-pigment * (wash * 0.46 + 0.06) + dry_grain) * patina_mix;
	float paper = hash_cell(floor(FRAGCOORD.xy)) - 0.5;
	float paper_weight = (1.0 - facing.y) * (1.0 - smoothstep(0.15, 0.60,
		dot(color, vec3(0.2126, 0.7152, 0.0722))));
	color *= 1.0 + paper * paper_weight * 0.024;

	fabric_sheen = 0.0;
	if (garment_weave) {
		float yarn = yarn_relief(UV, textile);
		float thread_bundles = yarn_relief(UV * 0.43, textile);
		float yarn_tone = noise(UV * vec2(101.0, 113.0)) - 0.5;
		float dye_tone = noise(UV * vec2(25.0, 40.0)) - 0.5;
		float wear = textile == 2 ? 1.0 - smoothstep(0.018, 0.065, abs(surface_at.x)) : 0.0;
		color *= 0.982 + yarn * 0.044 + thread_bundles * 0.032 + yarn_tone * 0.057 + dye_tone * 0.046 + wear * 0.058;
		roughness = 0.90 + yarn_tone * 0.06;
		specular = 0.18;
		fabric_sheen = textile == 3 ? 0.040 : 0.025;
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

	if (architectural_profile != 0) {
		float prof_scale = architectural_profile == 1 ? 0.68 : (
			architectural_profile == 6 ? 0.58 : (
			architectural_profile == 2 ? 0.82 : (
			architectural_profile == 5 ? 1.45 : 1.0)));
		vec2 tile_uv = surface * prof_scale;
		if (architectural_profile == 3) {
			tile_uv *= vec2(0.96, 0.64);
		}
		vec3 relief = texture(architecture_normal, tile_uv).xyz * 2.0 - 1.0;
		vec3 orm = texture(architecture_orm, tile_uv).rgb;
		float base_value = texture(architecture_base, tile_uv).r;
		if (architectural_profile == 5) {
			color *= mix(0.76, 1.01, base_value) * mix(1.0, orm.r, 0.72);
		} else if (architectural_profile == 6) {
			color *= mix(0.72, 1.08, base_value) * mix(1.0, orm.r, 0.72);
		} else if (architectural_profile == 2) {
			color *= mix(0.76, 1.12, base_value) * mix(1.0, orm.r, 0.80);
		} else if (architectural_profile == 1) {
			color *= mix(0.84, 1.10, base_value) * mix(1.0, orm.r, 0.62);
		} else {
			color *= mix(0.90, 1.17, base_value) * mix(1.0, orm.r, 0.49);
		}
		roughness = architectural_profile == 6
			? clamp(mix(roughness, orm.g, 0.65), 0.46, 0.97)
			: max(0.11, mix(orm.g, 0.97, grout * 0.82));
		metallic = orm.b;
		bool ground_finish = architectural_profile == 1 || architectural_profile == 6;
		float footprint = max(length(dFdx(tile_uv)), length(dFdy(tile_uv)));
		float sampling = ground_finish ? 1.0 - smoothstep(0.055, 0.28, footprint)
			: 1.0 - smoothstep(0.10, 0.40, footprint);
		float bump_strength = architectural_profile == 6 ? 0.34 : (
			architectural_profile == 1 ? 0.26 : (
			architectural_profile == 2 ? 0.52 : 0.38));
		NORMAL = apply_bump(NORMAL, VIEW_MATRIX, relief.xy * sampling, bump_strength);
		specular = architectural_profile == 6 ? mix(specular, 0.30, 0.5) : (
			architectural_profile == 1 ? 0.26 : (
			architectural_profile == 2 ? 0.28 : (
			architectural_profile == 5 ? 0.46 : 0.56)));
		if (architectural_profile == 4) {
			ANISOTROPY = 0.52;
			ANISOTROPY_FLOW = vec2(1.0, 0.0);
		}
		if (architectural_profile == 5) {
			CLEARCOAT = 0.26;
			CLEARCOAT_ROUGHNESS = 0.38;
		}
	}

	// World projection keeps wear continuous across the streamed street sections.
	if (street_surface == 1 || street_surface == 2) {
		vec2 p = world_at.xz;
		float grit = noise(p*22.0)*.52 + noise(p*6.)*.30 + micro_n*.18;
		float lane = abs(p.y-4.45);
		if (p.y>39. && p.y<52.) {lane=abs(p.y-45.85);}
		else if (p.y<0. || p.y>9.) {
			lane=abs(p.x-(p.x<0.?-98.3:(p.x>88.?92.5:57.05)));
		}
		float gutter = smoothstep(3.67,4.38,lane)*(1.-smoothstep(4.5,5.,lane));
		float track = 1.-smoothstep(.12,.51,abs(abs(lane-2.21)-.82 + .105*noise(p*.72)));
		float dirt = noise(p*.83)*.52 + noise(p*2.6)*.26 + grit*.22;
		if (street_surface == 1) {
			color *= .935 + .19*(grit-.5) + .15*(dirt-.5) - .087*track - .16*gutter;
			color += vec3(.024,.018,.009) * smoothstep(.51,.79,dirt) * (.26+gutter);
			roughness = clamp(.82-.19*track-.34*gutter+.3*(grit-.5),.36,.98);
		} else {
			float erosion = smoothstep(.63,.83,grit*.8+dirt*.2+track*.074);
			color *= .95 - .27*erosion - .064*track;
		}
	} else if (street_surface == 3 || (finish == 2 && facing.y>.6)) {
		float dust = noise(surface*.51)*.51 + noise(surface*2.6)*.34 + noise(surface*13.)*.15;
		color *= .945 + (dust-.5)*.23;
		color *= mix(vec3(1.),vec3(.89,.85,.8),smoothstep(.58,.77,dust));
		if (street_surface == 3) {
			vec2 seam = abs(fract(surface/3.15)-.5);
			color *= 1.-.17*(1.-smoothstep(.001,.006,min(seam.x,seam.y)));
		}
	} else if (street_surface == 4 && facing.y < .4) {
		float trail = noise(surface*vec2(7.,.47))*.35 + noise(surface*vec2(1.6,.28))*.65;
		float rain = smoothstep(.41,.83,trail+noise(surface*14.)*.09);
		float salt = smoothstep(.58,.75,macro_n*.5 + trail*.36 + micro_n*.14);
		float rising = (1.-smoothstep(.13,1.54,world_at.y))*smoothstep(.23,.6,trail);
		color *= vec3(.99,.99,.98) - rain*vec3(.115,.109,.09) - rising*vec3(.35,.32,.27);
		color = mix(color,vec3(.29,.26,.22),salt*.19);
	} else if (street_surface == 5 && facing.y < .4) {
		float fold = sin(surface.x*32.)*.07+sin(surface.x*19.)*.045;
		float reflection = smoothstep(.0,.85,fract((surface.y-.57)/2.84));
		color *= .62 + reflection*.38 + fold;
		color += vec3(.042,.062,.076)*reflection;
	}
	// Use the wall plane, not the glyph UVs. Rain tracks should continue
	// across strokes, with a little more road dust along the lower strokes.
	if (diffuser_wear > 0.0) {
		vec2 p = world_at.xy;
		float film = noise(p * vec2(5.7, 3.6));
		float runoff = noise(p * vec2(56.0, 5.2) + film * .91);
		float sediment = 1.0 - smoothstep(2.78, 3.39, p.y + (film - .5) * .18);
		float streak = smoothstep(.59, .83, runoff) * (.36 + .64 * film);
		float dust = diffuser_wear * (.08 + .22 * sediment + .19 * streak + .15 * wash);
		color *= vec3(1.) - dust * vec3(.74, .81, .92);
		roughness = mix(roughness, .71 + .14 * film, diffuser_wear);
		specular = mix(specular, .19, diffuser_wear);
	}
	matte_specular = specular;
	float value = dot(color, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(value), color, 0.96);
	vec3 emission = ALBEDO * glow;
	if (use_sign_texture) {
		float lum = dot(ALBEDO, vec3(0.2126, 0.7152, 0.0722));
		float boost = mix(2.35, 0.85, smoothstep(0.04, 0.65, lum));
		emission *= boost;
	}
	if (sign_fill.a > 0.0) {
		// A broad wash keeps dark backing visible and limits contrast on printed lightboxes.
		vec3 wash = (ALBEDO * 0.52 + vec3(0.10)) * mix(vec3(1.0), sign_fill.rgb, 0.42);
		emission = mix(emission, wash * glow, sign_fill.a);
	}
	if (use_sign_emission_mask) {
		emission *= texture(sign_emission_tex, UV).r;
	}
	// Light-box luminance is deliberately bounded; separate practical lights carry the spill.
	EMISSION = sign_fill.a > 0.0 || use_sign_emission_mask ? emission / (vec3(1.0) + emission * 0.58) : emission;
	METALLIC = metallic;
	ROUGHNESS = roughness;
	SPECULAR = specular;
}

void light() {
	float facing_light = dot(NORMAL, LIGHT);
	float wrap_term = max(0.0, (facing_light + 0.06) / 1.06);
	float direct = max(0.0, facing_light) * ATTENUATION;
	vec3 energy = LIGHT_COLOR / PI;
	float bounced = 0.0;
	if (LIGHT_IS_DIRECTIONAL) {
		// Subtle dusty sky wrap only on directional light so interiors & alcoves keep realistic contrast.
		bounced = 0.042 * wrap_term * (0.60 + 0.40 * clamp(NORMAL.y * 0.5 + 0.5, 0.0, 1.0));
	}
	DIFFUSE_LIGHT += (direct + bounced) * energy;

	vec3 half_vec = normalize(LIGHT + VIEW);
	float ndoth = max(0.0, dot(NORMAL, half_vec));
	float shininess = mix(240.0, 10.0, ROUGHNESS);
	float highlight = pow(ndoth, shininess) * mix(1.0, 0.18, ROUGHNESS);
	if (architectural_profile == 4) {
		float along = dot(brush_axis_view, half_vec - NORMAL);
		highlight *= exp(-10.0 * along * along);
	} else if (architectural_profile == 5) {
		highlight += pow(ndoth, 112.0) * 0.22;
	}
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 f0 = mix(vec3(0.04 * matte_specular), ALBEDO * 0.65, METALLIC);
	vec3 reflection = f0 + (vec3(0.18) - f0) * fresnel * (1.0 - ROUGHNESS * 0.75);
	SPECULAR_LIGHT += energy * reflection * highlight * direct * SPECULAR_AMOUNT;
	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	SPECULAR_LIGHT += energy * ALBEDO * grazing * fabric_sheen * direct;
}
