@tool
extends "res://street/street_apparel.gd"

const BrushSign = preload("res://assets/MaShanZheng-Regular.ttf")
const StreetLayout = preload("res://street/street_layout.gd")
const StreetTextures = preload("res://street/street_textures.gd")
const REFERENCE_STOREFRONTS := ["roastery", "barber", "clothes", "realty", "tea", "chicken", "banmian", "parcels"]
const FLOOR_LEVEL := 3.64

const SIGN_STYLES := {
	"barber_chunlan": {
		"mode": "cove", "w_scale": 1.0, "h": 0.88, "depth": 0.28, "z_push": 0.05, "spots": false,
		"cove_col": "#ffd878", "title": "春兰理发", "title_h": 0.44, "sub": "HAIR STUDIO · 洗剪吹",
		"cap": "#f4efe4", "side": "#2b2d30", "badge": "comb", "brush": false, "glow": 1.35,
	},
	"realty_anju": {
		"mode": "lightbox", "w_scale": 1.0, "h": 0.86, "depth": 0.19, "z_push": 0.0, "spots": true,
		"blade": "blade_anju", "blade_h": 1.68, "blade_w": 0.56, "blade_side": 1.0, "blade_y": 3.58,
	},
	"roastery_wangji": {
		"mode": "slatted", "w_scale": 1.0, "h": 0.98, "depth": 0.27, "z_push": 0.04, "spots": true,
		"title": "王记炒货铺", "title_h": 0.44, "cap": "#f6ead2", "side": "#471c18", "badge": "seal",
		"brush": true, "glow": 1.25, "slat_col": "#692821", "minis": ["糖炒板栗", "五香瓜子", "椒盐花生", "十年老店"],
		"mini_bg": "#d6b06c", "mini_ink": "#421e18",
	},
	"tea_mixue": {
		"mode": "layered", "w_scale": 1.0, "h": 0.98, "depth": 0.31, "z_push": 0.07, "spots": false,
		"cove_col": "#ffe6a8", "title": "蜜雪冰城", "title_h": 0.46, "sub": "MIXUE · 冰淇淋与茶",
		"sub_bg": "#941c22", "sub_ink": "#faf4e8", "cap": "#fffaf0", "side": "#6d181e",
		"badge": "snow", "brush": false, "glow": 1.55,
		"blade": "blade_mixue", "blade_h": 1.72, "blade_w": 0.56, "blade_side": 1.0, "blade_y": 3.60,
	},
	"conv_shunxin": {
		"mode": "lightbox", "w_scale": 1.0, "h": 0.84, "depth": 0.18, "z_push": -0.02, "spots": false,
		"blade": "blade_shunxin", "blade_h": 0.58, "blade_w": 0.56, "blade_side": 1.0, "blade_y": 3.16, "square_blade": true,
	},
	"banmian_anhui": {
		"mode": "slatted", "w_scale": 1.0, "h": 1.00, "depth": 0.29, "z_push": 0.06, "spots": false,
		"cove_col": "#ffd26e", "title": "安徽牛肉板面", "title_h": 0.40, "cap": "#f8ecd4", "side": "#3e1714",
		"badge": "", "brush": true, "glow": 1.40, "slat_col": "#782b24", "minis": ["宽面", "细面", "凉菜", "卤蛋"],
		"mini_bg": "#365f44", "mini_ink": "#f2ebd8",
		"blade": "blade_banmian", "blade_h": 1.88, "blade_w": 0.58, "blade_side": 1.0, "blade_y": 3.66,
	},
	"food_dumpling": {
		"mode": "layered", "w_scale": 1.0, "h": 0.94, "depth": 0.25, "z_push": 0.02, "spots": true,
		"title": "老街水饺", "title_h": 0.43, "sub": "手工现包 · 韭菜水饺",
		"sub_bg": "#593b22", "sub_ink": "#f5ebd4", "cap": "#f7edd6", "side": "#472f1b",
		"badge": "", "brush": true, "glow": 1.25,
	},
	"clothes_jinyan": {
		"mode": "cove", "w_scale": 1.0, "h": 0.86, "depth": 0.27, "z_push": 0.05, "spots": false,
		"cove_col": "#ffdf92", "title": "金燕服饰", "title_h": 0.43, "sub": "BOUTIQUE · 男女装",
		"cap": "#f5ecdc", "side": "#3c2e2a", "badge": "", "brush": false, "glow": 1.35,
	},
	"chicken_wallace": {
		"mode": "layered", "w_scale": 1.0, "h": 0.98, "depth": 0.30, "z_push": 0.07, "spots": false,
		"cove_col": "#ffdf8c", "title": "华莱士", "title_h": 0.46, "sub": "WALLACE · 脆鸡汉堡",
		"sub_bg": "#7b221c", "sub_ink": "#f6eddc", "cap": "#fff7eb", "side": "#631c18",
		"badge": "W", "brush": false, "glow": 1.50,
		"blade": "blade_wallace", "blade_h": 1.72, "blade_w": 0.56, "blade_side": 1.0, "blade_y": 3.60,
	},
	"barber_ajun": {
		"mode": "lightbox", "w_scale": 1.0, "h": 0.84, "depth": 0.19, "z_push": -0.02, "spots": true,
	},
	"parcels_cainiao": {
		"mode": "lightbox", "w_scale": 1.0, "h": 0.86, "depth": 0.21, "z_push": 0.01, "spots": false,
	},
	"rice_liji": {
		"mode": "slatted", "w_scale": 1.0, "h": 0.98, "depth": 0.28, "z_push": 0.05, "spots": false,
		"cove_col": "#ffd26a", "title": "李记盖浇饭", "title_h": 0.42, "cap": "#f8edd6", "side": "#4d2316",
		"badge": "", "brush": true, "glow": 1.40, "slat_col": "#80402a", "minis": ["鱼香肉丝", "辣椒炒肉", "番茄炒蛋", "免费续饭"],
		"mini_bg": "#c98b3a", "mini_ink": "#2f1b10",
		"blade": "blade_liji", "blade_h": 1.88, "blade_w": 0.58, "blade_side": 1.0, "blade_y": 3.66,
	},
	"wm_hotpot": {
		"mode": "layered", "w_scale": 1.0, "h": 1.04, "depth": 0.30, "z_push": 0.08, "spots": true,
		"cove_col": "#ffd268", "title": "正宗川渝桥洞火锅", "title_h": 0.44, "sub": "老灶红汤 · 营业至 02:00",
		"sub_bg": "#471a15", "sub_ink": "#f6e7c8", "cap": "#fff0ce", "side": "#3b1713",
		"badge": "seal_hotpot", "brush": true, "glow": 1.50,
		"blade": "blade_hotpot", "blade_h": 1.92, "blade_w": 0.60, "blade_side": -1.0, "blade_y": 3.72,
	},
	"wm_florist": {
		"mode": "cove", "w_scale": 1.0, "h": 0.86, "depth": 0.28, "z_push": 0.05, "spots": false,
		"cove_col": "#ffe08e", "title": "听风花语", "title_h": 0.40, "sub": "FLEURS · 鲜花绿植",
		"cap": "#2d5141", "side": "#1e362c", "badge": "", "brush": false, "glow": 1.15,
	},
	"wm_bakery": {
		"mode": "cove", "w_scale": 1.0, "h": 0.88, "depth": 0.29, "z_push": 0.07, "spots": false,
		"cove_col": "#ffd876", "title": "Bread Show", "title_h": 0.42, "sub": "现烤欧包 · 手作蛋糕",
		"cap": "#493023", "side": "#2c1c14", "badge": "", "brush": false, "glow": 1.20,
	},
	"wm_huaiyang": {
		"mode": "slatted", "w_scale": 1.0, "h": 0.96, "depth": 0.27, "z_push": 0.04, "spots": true,
		"cove_col": "#ffcf6a", "title": "淮扬楼", "title_h": 0.48, "cap": "#f4dfad", "side": "#26282a",
		"badge": "", "brush": true, "glow": 1.40, "slat_col": "#34393c", "minis": ["清炖狮子头", "大煮干丝", "扬州炒饭", "2F雅座"],
		"mini_bg": "#4b3828", "mini_ink": "#f2dfb4",
		"blade": "blade_huaiyang", "blade_h": 1.88, "blade_w": 0.58, "blade_side": 1.0, "blade_y": 3.70,
	},
	"wm_vivo": {"mode": "lightbox", "w_scale": 1.0, "h": 0.80, "depth": 0.20, "z_push": 0.0, "spots": true},
	"wm_oppo": {"mode": "lightbox", "w_scale": 1.0, "h": 0.80, "depth": 0.20, "z_push": 0.0, "spots": true},
	"wm_coffee": {
		"mode": "cove", "w_scale": 1.0, "h": 0.86, "depth": 0.28, "z_push": 0.06, "spots": false,
		"cove_col": "#ffd772", "title": "Lucky coffee", "title_h": 0.40, "sub": "现磨拿铁 · 生椰拿铁",
		"cap": "#463024", "side": "#2b1d15", "badge": "", "brush": false, "glow": 1.20,
		"blade": "blade_coffee", "blade_h": 0.56, "blade_w": 0.56, "blade_side": -1.0, "blade_y": 3.16, "square_blade": true,
	},
	"wm_diner": {
		"mode": "layered", "w_scale": 1.0, "h": 0.90, "depth": 0.24, "z_push": 0.02, "spots": true,
		"title": "深夜食堂", "title_h": 0.42, "sub": "铁板小串 · 关东煮",
		"sub_bg": "#3c2619", "sub_ink": "#f2dfb8", "cap": "#ffe8ba", "side": "#301e14",
		"badge": "", "brush": true, "glow": 1.35,
		"blade": "blade_diner", "blade_h": 1.88, "blade_w": 0.58, "blade_side": 1.0, "blade_y": 3.68,
	},
}

var random := RandomNumberGenerator.new()
var sign_fonts: Dictionary = {}
var entry_treads: Dictionary[Rect2, float] = {}
var shop_schedules: Array[Dictionary] = []
var _active_shop: Dictionary = {}


func _shop(x0: float, x1: float, front: float, rear: float, name_text: String, shop_type: String, color: Color) -> void:
	var sched: Dictionary = StreetLayout.SHOP_SCHEDULES.get(name_text, {})
	if not sched.is_empty():
		var bulb_key := "ShopBulb_%s_%d" % [String(sched.sign_id), roundi(x0 * 10.0)]
		ink(bulb_key, Color("#ebd2a2"), 0, 0.10)
		(materials[bulb_key] as ShaderMaterial).set_shader_parameter("glow", 0.0)
		_active_shop = {
			"name": name_text,
			"sign_id": String(sched.sign_id),
			"open_hour": float(sched.open),
			"close_hour": float(sched.close),
			"staff_name": String(sched.get("staff", "")),
			"bulb_key": bulb_key,
			"lights": [],
			"glows": [{"key": bulb_key, "day": 0.0, "glow": 0.94}],
		}
	else:
		_active_shop = {}
	var fascia := ink("Fascia_%s" % str(color.to_html(false)), color, 11)
	var has_reference := shop_type in REFERENCE_STOREFRONTS
	var interior_depth := 5.10 if has_reference else 2.75
	for pier in [Vector2(x0, x0 + 0.19), Vector2(x1 - 0.21, x1)]:
		span(pier.x, pier.y, 0.0, FLOOR_LEVEL, rear, front + 0.026, paint.cement)
		span(pier.x + 0.008, pier.y - 0.008, 0.33, FLOOR_LEVEL, front - 0.05, front + 0.056, paint.tile)
		span(pier.x + 0.005, pier.y - 0.005, 0.15, 0.323, front - 0.058, front + 0.067, paint.base)
	span(x0 + 0.17, x1 - 0.19, 0.0, FLOOR_LEVEL, rear, front - interior_depth, paint.interior)
	span(x0, x1, 2.57, FLOOR_LEVEL, front - 0.50, front + 0.065, paint.soffit)
	span(x0 + 0.24, x1 - 0.22, 0.035, 0.18, front - interior_depth + 0.01, front + 0.12, paint.cement)
	if has_reference:
		_reference_shop(x0, x1, front, name_text, shop_type, fascia)
	else:
		_basic_shop(x0, x1, front, name_text, shop_type, fascia)
	solid(x0 + 0.04, x1 - 0.02, rear, front + 0.12)
	if not _active_shop.is_empty():
		shop_schedules.append(_active_shop)
		_active_shop = {}


func _shop_bulb_key() -> String:
	if not _active_shop.is_empty():
		return String(_active_shop.bulb_key)
	return String(paint.bulb)


func _shop_lamp(at: Vector3, color: Color, energy: float, omni_range: float) -> void:
	var warm_col := color.lerp(Color("#ffca58"), 0.55)
	if _active_shop.is_empty():
		_add_night_lamp(at, warm_col, energy * 1.15, omni_range)
		return
	var light := add_omni_light(at, warm_col, 0.0, omni_range)
	light.omni_attenuation = 1.05
	light.visible = false
	(_active_shop.lights as Array).append({"light": light, "energy": energy * 0.98})


func _register_shop_glow(key: String, night_glow: float, day_glow: float = 0.0) -> void:
	if _active_shop.is_empty():
		register_night_glow(key, day_glow, night_glow)
		return
	if materials.has(key):
		(materials[key] as ShaderMaterial).set_shader_parameter("glow", day_glow)
	(_active_shop.glows as Array).append({"key": key, "day": day_glow, "glow": night_glow})


func _textured_signboard(center: Vector3, width: float, height: float, depth: float, trim_key: String,
		sign_id: String, add_spots: bool = true, hours: Vector2 = Vector2.ZERO) -> void:
	if not _active_shop.is_empty():
		hours = Vector2(_active_shop.open_hour, _active_shop.close_hour)
	var cfg: Dictionary = SIGN_STYLES.get(sign_id, {})
	var mode := String(cfg.get("mode", "lightbox"))
	var eff_h := float(cfg.get("h", height))
	var eff_d := float(cfg.get("depth", depth))
	var adj_center := Vector3(center.x, center.y + (eff_h - height) * 0.35, center.z + float(cfg.get("z_push", 0.0)))
	var frame_dark := ink("SignChassisDark", Color("#2a2d2f"), 9)
	var steel := ink("SignBracketSteel", Color("#3a3d3f"), 9)
	var face_z := adj_center.z + eff_d * 0.5
	var rim := 0.042
	var flange_d := 0.058
	# Structural dark steel chassis box + side wall mounting plates + varied projection depth
	block(adj_center - Vector3(0.0, 0.0, 0.015), Vector3(width - 0.02, eff_h - 0.02, eff_d - 0.03), frame_dark)
	for side_x in [-1.0, 1.0]:
		var x := adj_center.x + float(side_x) * (width * 0.5 - 0.18)
		block(Vector3(x, adj_center.y, adj_center.z - eff_d * 0.55 - 0.04), Vector3(0.11, eff_h - 0.18, 0.12), paint.iron)
		rounded_block(Vector3(adj_center.x + float(side_x) * (width * 0.5 - rim * 0.5), adj_center.y, face_z - 0.015),
			Vector3(rim, eff_h, flange_d), 0.012, trim_key)
	for side_y in [-1.0, 1.0]:
		rounded_block(Vector3(adj_center.x, adj_center.y + float(side_y) * (eff_h * 0.5 - rim * 0.5), face_z - 0.015),
			Vector3(width, rim, flange_d), 0.012, trim_key)
	# Top rain-flashing aluminum drip cap overhanging the signboard cabinet
	var has_cove := cfg.has("cove_col")
	var cap_overhang := eff_d + (0.19 if has_cove else 0.09)
	rounded_block(Vector3(adj_center.x, adj_center.y + eff_h * 0.5 + 0.018, adj_center.z + (0.065 if has_cove else 0.025)),
		Vector3(width + 0.06, 0.032 if has_cove else 0.022, cap_overhang), 0.010, paint.aluminum, Basis(Vector3.RIGHT, 0.04))
	var sign_key := "SignFace_%s_%d" % [sign_id, roundi(center.x * 10.0)]
	var face_mat := _sign_face_material(sign_key, sign_id)
	if mode == "lightbox":
		register_storefront_sign(face_mat, hours, 0.88)
	var quad := QuadMesh.new()
	quad.size = Vector2(width - rim * 2.0, eff_h - rim * 2.0)
	var face_inst := primitive(quad, Vector3(adj_center.x, adj_center.y, face_z - 0.008), sign_key)
	face_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if mode != "lightbox":
		_build_dimensional_sign_layer(adj_center, width, eff_h, face_z, trim_key, sign_id, cfg, hours)
	if cfg.has("blade"):
		var blade_x := adj_center.x + float(cfg.get("blade_side", 1.0)) * (width * 0.5 + 0.04)
		var wall_front_z := center.z - 0.08
		_vertical_truss_blade(Vector3(blade_x, float(cfg.get("blade_y", 3.62)), wall_front_z),
			float(cfg.get("blade_w", 0.56)), float(cfg.get("blade_h", 1.72)),
			String(cfg.blade), bool(cfg.get("square_blade", false)), steel, hours)

	var use_spots := bool(cfg.get("spots", add_spots))
	if use_spots and add_spots:
		var lens := ink("SignSpotLens", Color("#b6aa95"), 8, 0.10)
		var spot_count := 3 if width >= 4.2 else 2
		for si in range(spot_count):
			var sx := lerpf(adj_center.x - width * 0.34, adj_center.x + width * 0.34,
				float(si) / maxf(1.0, float(spot_count - 1)))
			var top_anchor := Vector3(sx, adj_center.y + eff_h * 0.5 + 0.015, adj_center.z + eff_d * 0.25)
			var arm_tip := Vector3(sx, adj_center.y + eff_h * 0.5 + 0.14, face_z + 0.24)
			bar(top_anchor, Vector3(sx, adj_center.y + eff_h * 0.5 + 0.14, face_z + 0.12), 0.014, steel)
			bar(Vector3(sx, adj_center.y + eff_h * 0.5 + 0.14, face_z + 0.12), arm_tip, 0.014, steel)
			block(arm_tip + Vector3(0.0, -0.025, 0.02), Vector3(0.095, 0.05, 0.075), steel, Basis(Vector3.RIGHT, 0.48))
			block(arm_tip + Vector3(0.0, -0.042, 0.005), Vector3(0.076, 0.016, 0.055), lens,
				Basis(Vector3.RIGHT, 0.48))


func _sign_face_material(key: String, sign_id: String) -> ShaderMaterial:
	ink(key, Color.WHITE, 11, 0.03)
	var mat := materials[key] as ShaderMaterial
	var texture := StreetTextures.sign_texture(sign_id)
	if texture != null:
		mat.set_shader_parameter("use_sign_texture", true)
		mat.set_shader_parameter("sign_albedo_tex", texture)
	mat.set_shader_parameter("patina_strength", 0.24)
	return mat


func _build_dimensional_sign_layer(center: Vector3, width: float, height: float, face_z: float,
		trim_key: String, sign_id: String, cfg: Dictionary, hours: Vector2) -> void:
	var mode := String(cfg.get("mode", "cove"))
	var badge := String(cfg.get("badge", ""))
	var x_shift := 0.28 if not badge.is_empty() else 0.0
	var title_y := center.y + (0.12 if cfg.has("sub") or cfg.has("minis") else 0.02)
	var face_pad := face_z

	# Optional vertical corrugated metal/wood slat strips across slatted shopboards (Field Photo 5)
	if mode == "slatted":
		var slat_col := Color(String(cfg.get("slat_col", "#524a42")))
		var slat_key := "SignSlats_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		ink(slat_key, slat_col, 9, 0.14)
		var count := clampi(int((width - 0.18) / 0.22), 8, 22)
		for si in range(count):
			var sx := lerpf(center.x - width * 0.46, center.x + width * 0.46, float(si) / float(maxi(1, count - 1)))
			block(Vector3(sx, center.y, face_z + 0.004), Vector3(0.042, height - 0.10, 0.016), slat_key)
		face_pad = face_z + 0.014

	# Optional protruding 3D sculpted brand medallion on left side (Photo 2)
	if badge == "snow":
		var white_k := ink("Snow3DCap", Color("#f7f2e8"), 8)
		_snow_king(Vector3(center.x - width * 0.37, center.y + 0.02, face_pad + 0.042), trim_key, white_k, 1.05)
	elif badge == "W":
		var w_bg := ink("Wallace3DBadge", Color("#f5ede0"), 8)
		rounded_block(Vector3(center.x - width * 0.38, center.y + 0.02, face_pad + 0.030),
			Vector3(0.56, 0.56, 0.065), 0.045, w_bg)
		_sign_text("W", Vector3(center.x - width * 0.38, center.y + 0.02, face_pad + 0.072), 0.46, Color("#a1322a"), "heavy", true, hours)
	elif badge == "comb":
		var comb_m := ink("Salon3DComb", Color("#d8ccb4"), 8)
		var bar_pos := Vector3(center.x - width * 0.36, center.y + 0.10, face_pad + 0.026)
		rounded_block(bar_pos, Vector3(0.36, 0.048, 0.045), 0.012, comb_m)
		for ti in range(7):
			var tx := -0.14 + float(ti) * 0.046
			var tl := lerpf(0.11, 0.25, float(ti) / 6.0)
			block(bar_pos + Vector3(tx, -tl * 0.5 - 0.02, 0.0), Vector3(0.022, tl, 0.036), comb_m)
	elif badge == "seal" or badge == "seal_hotpot":
		var seal_bg := ink("Sign3DSeal_%s" % badge, Color("#b7362e"), 8)
		rounded_block(Vector3(center.x - width * 0.38, center.y + 0.03, face_pad + 0.028),
			Vector3(0.46, 0.46, 0.056), 0.028, seal_bg)
		_sign_text("现炒" if badge == "seal" else "老灶", Vector3(center.x - width * 0.38, center.y + 0.03, face_pad + 0.064),
			0.17, Color("#f5ead4"), "brush")

	# Dual-layer 3D extruded channel letters: metallic dark return housing + bright illuminated acrylic front cap
	var title_txt := String(cfg.get("title", ""))
	if not title_txt.is_empty():
		var t_h := minf(float(cfg.get("title_h", 0.44)), (width - x_shift - 0.55) / maxf(1.0, float(title_txt.length()) * 0.92))
		var style_k := "brush" if bool(cfg.get("brush", false)) else ("fashion" if mode == "cove" else "heavy")
		if not sign_fonts.has(style_k):
			match style_k:
				"brush": sign_fonts[style_k] = BrushSign
				"fashion": sign_fonts[style_k] = Typeface.at_weight(590)
				"small": sign_fonts[style_k] = Typeface.at_weight(650)
				_: sign_fonts[style_k] = Typeface.at_weight(875)
		var font: Font = sign_fonts[style_k]
		var return_col := Color(String(cfg.get("side", "#2b2b2b")))
		var cap_col := Color(String(cfg.get("cap", "#f7f1e3")))
		var return_key := "ChanReturn_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		var cap_key := "ChanCap_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		ink(return_key, return_col, 9, 0.14)
		ink(cap_key, cap_col, 8, 0.06)
		register_storefront_sign(materials[cap_key], hours, float(cfg.get("glow", 1.35)))
		var m_ret := TextMesh.new()
		m_ret.text = title_txt
		m_ret.font = font
		m_ret.font_size = 72
		m_ret.pixel_size = t_h / 72.0
		m_ret.depth = 0.064
		primitive(m_ret, Vector3(center.x + x_shift, title_y, face_pad + 0.032), return_key)
		var m_cap := TextMesh.new()
		m_cap.text = title_txt
		m_cap.font = font
		m_cap.font_size = 72
		m_cap.pixel_size = (t_h * 0.985) / 72.0
		m_cap.depth = 0.020
		primitive(m_cap, Vector3(center.x + x_shift, title_y, face_pad + 0.072), cap_key)

	# Protruding 3D sub-banner lightbox (Photo 2 FORMOSA CHANG style) or flat sub-text using sharp 3D TextMesh
	if cfg.has("sub"):
		if not sign_fonts.has("small"):
			sign_fonts["small"] = Typeface.at_weight(720)
		var sub_font: Font = sign_fonts["small"]
		var sub_txt := String(cfg.sub)
		if cfg.has("sub_bg"):
			var sub_bg_col := Color(String(cfg.sub_bg))
			var sub_ink_col := Color(String(cfg.get("sub_ink", "#f4eedc")))
			var sub_bg_k := "SignSubBox_%s_%d" % [sign_id, roundi(center.x * 10.0)]
			var sub_ink_k := "SignSubInk_%s_%d" % [sign_id, roundi(center.x * 10.0)]
			ink(sub_bg_k, sub_bg_col, 8, 0.08)
			ink(sub_ink_k, sub_ink_col, 8, 0.06)
			register_storefront_sign(materials[sub_ink_k], hours, 1.15)
			var box_w := clampf(width - 0.95, 2.2, width * 0.72)
			var sub_y := center.y - height * 0.255
			rounded_block(Vector3(center.x + x_shift * 0.45, sub_y, face_pad + 0.042),
				Vector3(box_w, 0.23, 0.086), 0.016, sub_bg_k)
			var m_sub := TextMesh.new()
			m_sub.text = sub_txt
			m_sub.font = sub_font
			m_sub.font_size = 54
			m_sub.pixel_size = minf(0.135, (box_w - 0.36) / maxf(4.0, float(sub_txt.length()) * 0.85)) / 54.0
			m_sub.depth = 0.014
			primitive(m_sub, Vector3(center.x + x_shift * 0.45, sub_y, face_pad + 0.094), sub_ink_k)
		else:
			var dark_txt := Color(String(cfg.cap))
			var sub_flat_k := "SignSubFlat_%s_%d" % [sign_id, roundi(center.x * 10.0)]
			ink(sub_flat_k, dark_txt, 8, 0.08)
			register_storefront_sign(materials[sub_flat_k], hours, 0.75)
			var m_sub_f := TextMesh.new()
			m_sub_f.text = sub_txt
			m_sub_f.font = sub_font
			m_sub_f.font_size = 54
			m_sub_f.pixel_size = 0.135 / 54.0
			m_sub_f.depth = 0.014
			primitive(m_sub_f, Vector3(center.x + x_shift, center.y - height * 0.25, face_pad + 0.018), sub_flat_k)

	# 4 individual small square framed menu plaques across lower slatted board (Field Photo 5)
	if cfg.has("minis"):
		if not sign_fonts.has("small"):
			sign_fonts["small"] = Typeface.at_weight(720)
		var mini_font: Font = sign_fonts["small"]
		var minis: Array = cfg.minis
		var m_bg := Color(String(cfg.get("mini_bg", "#3e694a")))
		var m_ink := Color(String(cfg.get("mini_ink", "#f2ebd8")))
		var m_key := "SignMiniPlaque_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		var m_ink_k := "SignMiniInk_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		ink(m_key, m_bg, 8, 0.10)
		ink(m_ink_k, m_ink, 8, 0.06)
		register_storefront_sign(materials[m_ink_k], hours, 0.85)
		var slot_span := minf(width - 0.90, 3.60)
		for mi in range(minis.size()):
			var mx := lerpf(center.x - slot_span * 0.36 + x_shift * 0.4, center.x + slot_span * 0.42,
				float(mi) / float(maxi(1, minis.size() - 1)))
			var my := center.y - height * 0.27
			rounded_block(Vector3(mx, my, face_pad + 0.026), Vector3(0.74, 0.22, 0.052), 0.012, trim_key)
			rounded_block(Vector3(mx, my, face_pad + 0.042), Vector3(0.67, 0.165, 0.028), 0.008, m_key)
			var m_mini := TextMesh.new()
			m_mini.text = String(minis[mi])
			m_mini.font = mini_font
			m_mini.font_size = 48
			m_mini.pixel_size = 0.105 / 48.0
			m_mini.depth = 0.010
			primitive(m_mini, Vector3(mx, my, face_pad + 0.064), m_ink_k)


func _vertical_truss_blade(wall_anchor: Vector3, blade_w: float, blade_h: float, blade_id: String,
		is_square: bool, steel_key: String, hours: Vector2) -> void:
	var out_center_z := wall_anchor.z + 0.20 + blade_w * 0.5
	var box_at := Vector3(wall_anchor.x, wall_anchor.y, out_center_z)
	var box_thick := 0.13
	# Welded dark steel ladder-truss mounting frame bolted into party pier + top diagonal stay rod
	for y_off: float in [-blade_h * 0.40, blade_h * 0.40]:
		bar(Vector3(wall_anchor.x, wall_anchor.y + y_off, wall_anchor.z),
			Vector3(wall_anchor.x, wall_anchor.y + y_off, out_center_z + blade_w * 0.5), 0.032, steel_key)
	bar(Vector3(wall_anchor.x, wall_anchor.y + blade_h * 0.38, out_center_z + blade_w * 0.35),
		Vector3(wall_anchor.x, wall_anchor.y + blade_h * 0.56, wall_anchor.z + 0.02), 0.024, steel_key)
	for rung in range(5):
		var ry := lerpf(wall_anchor.y - blade_h * 0.42, wall_anchor.y + blade_h * 0.42, float(rung) / 4.0)
		bar(Vector3(wall_anchor.x, ry, wall_anchor.z + 0.08), Vector3(wall_anchor.x, ry, wall_anchor.z + 0.18), 0.018, steel_key)
	# Aluminum-trimmed vertical lightbox casing + glowing double-sided faces (facing East +X and West -X)
	rounded_block(box_at, Vector3(box_thick, blade_h, blade_w), 0.018, paint.aluminum)
	rounded_block(box_at, Vector3(box_thick - 0.02, blade_h - 0.06, blade_w - 0.06), 0.014, steel_key)
	var blade_key := "BladeFace_%s_%d" % [blade_id, roundi(wall_anchor.x * 10.0)]
	var face_mat := _sign_face_material(blade_key, blade_id)
	register_storefront_sign(face_mat, hours, 0.95)
	var face_q := QuadMesh.new()
	face_q.size = Vector2(blade_w - 0.055, blade_h - 0.055)
	for dir_x: float in [-1.0, 1.0]:
		var inst := primitive(face_q, box_at + Vector3(dir_x * (box_thick * 0.5 + 0.002), 0.0, 0.0), blade_key,
			Vector3(0.0, PI * 0.5 if dir_x > 0.0 else -PI * 0.5, 0.0))
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if is_square:
		rounded_block(box_at + Vector3(0.0, blade_h * 0.5 + 0.012, 0.0), Vector3(box_thick + 0.02, 0.020, blade_w + 0.03),
			0.006, paint.aluminum)


func update_shop_schedules(hour: float, night_amount: float, clerks_by_name: Dictionary = {},
		active_talker: Node = null) -> void:
	var h := fposmod(hour, 24.0)
	for entry in shop_schedules:
		var open_h := float(entry.open_hour)
		var close_h := float(entry.close_hour)
		var is_open := false
		if close_h >= 24.0:
			is_open = h >= open_h
		elif close_h > open_h:
			is_open = h >= open_h and h < close_h
		else:
			is_open = h >= open_h or h < close_h
		var night_open := night_amount if is_open else 0.0
		var lights_enabled := night_open > 0.01
		for linfo in entry.lights:
			var light := linfo.light as Light3D
			if is_instance_valid(light):
				light.visible = lights_enabled
				light.light_energy = float(linfo.energy) * night_open
		for ginfo in entry.glows:
			var key := String(ginfo.key)
			if materials.has(key):
				var day_val := float(ginfo.get("day", 0.0)) if is_open else 0.0
				var target_glow := lerpf(day_val, float(ginfo.glow), night_open)
				(materials[key] as ShaderMaterial).set_shader_parameter("glow", target_glow)
		var staff_name := String(entry.get("staff_name", ""))
		if not staff_name.is_empty() and clerks_by_name.has(staff_name):
			var clerk := clerks_by_name[staff_name] as Node3D
			if is_instance_valid(clerk) and clerk != active_talker:
				clerk.visible = is_open


func _basic_shop(x0: float, x1: float, front: float, name_text: String, shop_type: String, fascia: String) -> void:
	var x := (x0 + x1) * 0.5
	var width := x1 - x0
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(x, 3.09, front + 0.088), width - 0.34, 0.82, 0.19,
			paint.aluminum, String(_active_shop.sign_id))
	else:
		var part := Vector3(x, 3.08, front + 0.082)
		beveled_panel(part, Vector3(width - 0.36, 0.73, 0.18), 0.014, fascia)
		block(Vector3(x, 2.733, front + 0.152), Vector3(width - 0.36, 0.029, 0.061), paint.aluminum)
		if not name_text.is_empty():
			text_front(name_text, Vector3(x, 3.071, front + 0.178), minf(0.46, (width - 0.55) / maxi(name_text.length(), 1)),
				Color("#f4e9ce"))
	if shop_type == "shutter":
		_roller_head(x0 + 0.24, x1 - 0.24, 2.48, front - 0.15, 2.28)
	else:
		_shop_window_frames(x0, x1, front, shop_type)
		_shop_goods(x0, x1, front, shop_type, fascia)
		if shop_type in ["food", "convenience"]:
			_canopy(x0 + 0.03, x1 - 0.13, front, fascia)


func _shop_window_frames(x0: float, x1: float, front: float, shop_type: String) -> void:
	var left := x0 + 0.24
	var right := x1 - 0.24
	var entry_width := 1.24 if shop_type in ["chicken", "convenience"] else 0.94
	var entry_left := left + (0.18 if shop_type != "clothes" else 0.06)
	var entry_right := entry_left + entry_width
	var doorway := front - 0.17
	var bar_depth := front + 0.025
	var frame: String = paint.aluminum

	# The door sits behind the facade plane with a visible masonry reveal.
	_entry_step(entry_left - 0.06, entry_right + 0.06, front, 0.260)
	span(left, entry_left, 0.18, 2.52, doorway, front + 0.025, paint.base)
	span(entry_right, entry_right + 0.095, 0.18, 2.52, doorway, front + 0.024, paint.base)
	span(entry_left, entry_right, 2.30, 2.56, doorway, front + 0.020, paint.soffit)
	_framed_glass(entry_left, entry_right, 0.263, 2.29, doorway, frame)
	var latch := entry_right - 0.09
	if entry_width > 1.0:
		var divider := (entry_left + entry_right) * 0.5
		block(Vector3(divider, 1.267, doorway), Vector3(0.052, 2.03, 0.096), frame)
		latch = divider - 0.083
	for y in [0.971, 1.196]:
		bar(Vector3(latch, y, doorway + 0.036), Vector3(latch, y, doorway + 0.085), 0.018, paint.silver)
	bar(Vector3(latch, 0.972, doorway + 0.088), Vector3(latch, 1.195, doorway + 0.088), 0.024, paint.silver)

	var display_left := entry_right + 0.10
	var pane_count := maxi(1, ceili((right - display_left) / 1.37))
	var span_width := (right - display_left) / pane_count
	var sill := 0.43 if shop_type in ["clothes", "barber"] else 0.66
	span(display_left, right, 0.18, sill, front - 0.10, front + 0.045, paint.base)
	for i in range(pane_count):
		var pane_left := display_left + span_width * i
		_framed_glass(pane_left, pane_left + span_width, sill, 2.37, bar_depth, frame)
	span(display_left - 0.025, right + 0.030, sill - 0.034, sill + 0.019, front - 0.02, front + 0.12,
		paint.threshold)
	bar(Vector3(left, 2.39, bar_depth), Vector3(right, 2.39, bar_depth), 0.060, paint.frame)
	block(Vector3(x0 + 0.39, 2.49, front - 0.90), Vector3(0.09, 0.07, 1.35), _shop_bulb_key())


func _framed_glass(x0: float, x1: float, bottom: float, top: float, z: float, frame: String) -> void:
	var y := (bottom + top) * 0.5
	var height := top - bottom
	var mid := (x0 + x1) * 0.5
	var width := x1 - x0
	span(x0 + 0.04, x1 - 0.04, bottom + 0.037, top - 0.037, z - 0.023, z - 0.013, "GlazedStorefront")
	for side in [-1.0, 1.0]:
		var x := mid + float(side) * (width * 0.5 - 0.016)
		var rail_y := y + float(side) * (height * 0.5 - 0.026)
		block(Vector3(x, y, z - 0.006), Vector3(0.045, height, 0.118), frame)
		block(Vector3(x - side * 0.025, y, z + 0.018), Vector3(0.020, height - 0.084, 0.045), frame)
		block(Vector3(x - side * 0.036, y, z - 0.007), Vector3(0.011, height - 0.084, 0.018), paint.gasket)
		block(Vector3(mid, rail_y, z - 0.007), Vector3(width - 0.057, 0.052, 0.117), frame)
		block(Vector3(mid, rail_y - side * 0.027, z - 0.005), Vector3(width - 0.072, 0.017, 0.021), paint.gasket)


func _entry_step(left: float, right: float, front: float, top: float) -> void:
	var lower := lerpf(0.15, top, 0.52)
	var lower_edge := front + 0.483
	var upper_edge := front + 0.231
	span(left - 0.067, right + 0.067, 0.145, lower - 0.021, front - 0.09, front + 0.465, paint.riser)
	rounded_span(left - 0.073, right + 0.073, lower - 0.022, lower, front - 0.11, lower_edge, 0.010, paint.threshold)
	span(left, right, lower - 0.008, top - 0.021, front - 0.39, front + 0.211, paint.riser)
	rounded_span(left - 0.008, right + 0.008, top - 0.022, top, front - 0.43, upper_edge, 0.010, paint.threshold)
	entry_treads[Rect2(left - 0.073, upper_edge, right - left + 0.146, lower_edge - upper_edge)] = lower
	for edge in [front + 0.199, front + 0.215]:
		span(left + 0.012, right - 0.012, top, top + 0.001, edge, edge + 0.004, paint.gasket)


func pavement_height(at: Vector2) -> float:
	for tread in entry_treads:
		if tread.has_point(at):
			return entry_treads[tread]
	return 0.15


func _shop_goods(x0: float, x1: float, front: float, shop_type: String, fascia: String) -> void:
	var x := (x0 + x1) / 2.0
	var width := x1 - x0
	var back_z := front - 2.66
	var dado := ink("ShopInteriorDado", Color("#b8b3a6"), 1, 0.18)
	var tag_yellow := ink("ShopShelfPriceTag", Color("#cfa74a"), 8, 0.16)
	var cooler_head := ink("ShopCoolerMarquee_%d" % roundi(x0 * 10.0), Color("#e8eff4"), 8, 0.08)
	_register_shop_glow(cooler_head, 0.92)
	# Interior tiled floor, ceramic lower wainscoting dado & split AC unit on rear wall
	span(x0 + 0.22, x1 - 0.22, 0.16, 0.195, back_z + 0.04, front - 0.06, paint.threshold)
	span(x0 + 0.29, x1 - 0.28, 0.20, 1.26, back_z + 0.05, back_z + 0.08, dado)
	span(x0 + 0.22, x0 + 0.26, 0.20, 1.26, back_z + 0.06, front - 0.18, dado)
	span(x1 - 0.26, x1 - 0.22, 0.20, 1.26, back_z + 0.06, front - 0.18, dado)
	span(x0 + 0.29, x1 - 0.28, 1.26, 2.28, back_z, back_z + 0.06, paint.soffit)
	block(Vector3(x + width * 0.22, 2.16, back_z + 0.14), Vector3(0.76, 0.24, 0.18), paint.light)
	block(Vector3(x + width * 0.22, 2.09, back_z + 0.235), Vector3(0.68, 0.028, 0.02), paint.iron)
	for i in range(3):
		block(Vector3(x, 2.46, front - 0.38 - i * 0.69), Vector3(width - 0.77, 0.045, 0.10), _shop_bulb_key())
	_shop_lamp(Vector3(x, 2.28, front - 0.72), Color("#ffd89b"), 1.80, 6.2)
	# Wall electrical meter box tucked on exterior pier for urban utility authenticity
	block(Vector3(x0 + 0.10, 1.55, front + 0.06), Vector3(0.14, 0.26, 0.07), paint.aluminum)
	bar(Vector3(x0 + 0.10, 1.68, front + 0.07), Vector3(x0 + 0.10, 2.55, front + 0.07), 0.022, paint.iron)
	if shop_type == "convenience":
		# Open-top stacked plastic beverage crates with visible bottle necks outside the storefront pier
		var crate_blue := ink("ShopCrateBlue", Color("#3b5f80"), 5, 0.20)
		var crate_red := ink("ShopCrateRed", Color("#8c3e37"), 5, 0.20)
		var bottle_glass := ink("ShopBottleGreen", Color("#3e5b3f"), 12, 0.10)
		var bottle_cap := ink("ShopBottleAmber", Color("#8d5d32"), 12, 0.12)
		var bottle := CylinderMesh.new()
		bottle.top_radius = 0.013
		bottle.bottom_radius = 0.029
		bottle.height = 0.22
		bottle.radial_segments = 10
		for ci in range(2):
			var cpos := Vector3(x1 - 0.38, 0.18 + float(ci) * 0.25, front + 0.26)
			var ckey := crate_blue if ci == 0 else crate_red
			block(cpos + Vector3(0.0, 0.015, 0.0), Vector3(0.42, 0.03, 0.32), ckey)
			for side_z: float in [-0.145, 0.145]:
				block(cpos + Vector3(0.0, 0.12, side_z), Vector3(0.42, 0.21, 0.025), ckey)
			for side_x: float in [-0.195, 0.195]:
				block(cpos + Vector3(side_x, 0.12, 0.0), Vector3(0.025, 0.21, 0.32), ckey)
			if ci == 1:
				for bx in range(4):
					for bz in range(3):
						var bpos := cpos + Vector3(-0.12 + float(bx) * 0.08, 0.13, -0.075 + float(bz) * 0.075)
						primitive(bottle, bpos, bottle_glass if (bx + bz) % 2 == 0 else bottle_cap)
		for shelf in range(3):
			var y := 0.43 + shelf * 0.54
			block(Vector3(x, y, back_z + 0.34), Vector3(width - 0.74, 0.06, 0.56), paint.wood)
			block(Vector3(x, y - 0.015, back_z + 0.625), Vector3(width - 0.74, 0.024, 0.012), tag_yellow)
			for i in range(int((width - 0.85) / 0.30)):
				block(Vector3(x0 + 0.49 + i * 0.30, y + 0.14, back_z + 0.50), Vector3(0.22, 0.24, 0.20),
					"Merchandise%d" % ((i + shelf * 2) % 7))
		# Beverage chiller cooler with illuminated marquee + stocked drink bottles inside glass doors
		block(Vector3(x1 - 0.60, 0.99, front - 0.74), Vector3(0.64, 1.83, 0.50), paint.stair)
		block(Vector3(x1 - 0.60, 1.84, front - 0.48), Vector3(0.60, 0.13, 0.04), cooler_head)
		_framed_glass(x1 - 0.92, x1 - 0.28, 0.21, 1.76, front - 0.471, paint.silver)
		for i in range(3):
			var sy := 0.55 + i * 0.37
			block(Vector3(x1 - 0.60, sy, front - 0.52), Vector3(0.55, 0.038, 0.18), paint.light)
			for bi in range(4):
				_cylinder(Vector3(x1 - 0.76 + float(bi) * 0.105, sy + 0.11, front - 0.53), 0.032, 0.18,
					bottle_glass if (bi + i) % 2 == 0 else bottle_cap)
		# Front-left checkout counter with POS terminal, tea-egg pot & sausage roller grill
		var cash_x := x0 + 1.05
		block(Vector3(cash_x, 0.56, front - 1.18), Vector3(1.18, 0.80, 0.52), fascia)
		block(Vector3(cash_x, 0.98, front - 1.18), Vector3(1.24, 0.055, 0.58), paint.wood)
		block(Vector3(cash_x - 0.22, 1.16, front - 1.12), Vector3(0.32, 0.24, 0.04), paint.iron)
		block(Vector3(cash_x - 0.22, 1.16, front - 1.095), Vector3(0.28, 0.20, 0.01), cooler_head)
		_cylinder(Vector3(cash_x + 0.18, 1.12, front - 1.12), 0.115, 0.22, paint.silver)
		block(Vector3(cash_x + 0.42, 1.07, front - 1.12), Vector3(0.26, 0.12, 0.22), paint.silver)
		block(Vector3(cash_x + 0.42, 1.135, front - 1.12), Vector3(0.22, 0.025, 0.18), bottle_cap)
		var display := x1 - 1.60
		for shelf in range(3):
			var y := 0.37 + shelf * 0.29
			block(Vector3(display, y, front - 0.52), Vector3(0.94, 0.049, 0.40), paint.silver)
			block(Vector3(display, y - 0.012, front - 0.315), Vector3(0.94, 0.020, 0.010), tag_yellow)
			for i in range(6):
				var material := "Merchandise%d" % ((i + shelf * 2) % 7)
				block(Vector3(display - 0.38 + i * 0.15, y + 0.083, front - 0.40), Vector3(0.11, 0.132, 0.14),
					material)
	else:
		var counter := x0 + width * 0.61
		block(Vector3(counter, 0.60, front - 1.03), Vector3(width * 0.61, 0.92, 0.54), fascia)
		block(Vector3(counter, 1.08, front - 1.03), Vector3(width * 0.63, 0.075, 0.64), paint.light)
		for i in range(6):
			var at := x0 + 0.52 + i * (width - 0.96) / 6.0
			block(Vector3(at, 1.94, back_z + 0.22), Vector3(0.49, 0.51, 0.06), paint.light)
			block(Vector3(at, 1.97, back_z + 0.264), Vector3(0.37, 0.24, 0.012), "Merchandise%d" % (i % 7))
		_counter_equipment(x0, x1, front, shop_type)
		if shop_type == "food":
			# Stainless canopy exhaust hood above the kitchen stockpot
			block(Vector3(x0 + width * 0.85, 2.02, front - 1.08), Vector3(0.76, 0.26, 0.58), paint.silver)
			bar(Vector3(x0 + width * 0.85, 2.15, front - 1.08), Vector3(x0 + width * 0.85, 2.48, front - 1.08), 0.11, paint.silver)
			# Foreground window-side narrow dining bar & condiments with stools
			var bar_cx := x0 + 1.11
			block(Vector3(bar_cx, 0.74, front - 0.48), Vector3(1.56, 0.055, 0.36), paint.wood)
			for lx: float in [bar_cx - 0.68, bar_cx + 0.68]:
				bar(Vector3(lx, 0.19, front - 0.48), Vector3(lx, 0.72, front - 0.48), 0.032, paint.iron)
			_cylinder(Vector3(bar_cx - 0.18, 0.82, front - 0.48), 0.036, 0.11, paint.silver)
			block(Vector3(bar_cx + 0.18, 0.80, front - 0.48), Vector3(0.14, 0.06, 0.09), paint.light)
			for i in range(3):
				var stool_x := x0 + 0.59 + i * 0.52
				block(Vector3(stool_x, 0.49, front - 0.30), Vector3(0.32, 0.058, 0.31), "Merchandise0")
				block(Vector3(stool_x, 0.28, front - 0.30), Vector3(0.18, 0.38, 0.17), paint.wood)


func _barber_station(x: float, front: float, back_z: float) -> void:
	var chair_z := front - 0.96
	var cushion := ink("BarberVinyl", Color("#54514d"), 6, 0.21)
	block(Vector3(x, 1.61, back_z + 0.23), Vector3(0.97, 1.09, 0.05), paint.frame)
	block(Vector3(x, 1.61, back_z + 0.264), Vector3(0.85, 0.98, 0.026), paint.stair)
	block(Vector3(x, 1.05, back_z + 0.35), Vector3(1.14, 0.08, 0.33), paint.wood)
	_cylinder(Vector3(x, 0.218, chair_z), 0.249, 0.086, paint.silver)
	_cylinder(Vector3(x, 0.43, chair_z), 0.082, 0.37, paint.iron)
	block(Vector3(x, 0.66, chair_z), Vector3(0.49, 0.138, 0.47), cushion)
	block(Vector3(x, 0.94, chair_z + 0.20), Vector3(0.46, 0.50, 0.109), cushion, Basis(Vector3.RIGHT, 0.14))
	for side in [-0.26, 0.26]:
		bar(Vector3(x + side, 0.681, chair_z - 0.14), Vector3(x + side, 0.858, chair_z - 0.18),
			0.043, paint.silver)
		block(Vector3(x + side, 0.856, chair_z - 0.039), Vector3(0.084, 0.047, 0.35), cushion)
	bar(Vector3(x, 0.58, chair_z - 0.20), Vector3(x, 0.40, chair_z - 0.43), 0.051, paint.silver)
	block(Vector3(x, 0.398, chair_z - 0.45), Vector3(0.36, 0.043, 0.19), paint.iron)


func _counter_equipment(left: float, right: float, front: float, shop_type: String) -> void:
	var width := right - left
	var counter_left := left + width * 0.303
	var counter_right := left + width * 0.916
	var z := front - 1.003
	var steel := ink("DulledKitchenSteel", Color("#8b8981"), 5, 0.15)
	if shop_type == "food":
		var end := lerpf(counter_left, counter_right, 0.58)
		_framed_glass(counter_left, end, 1.13, 1.57, z + 0.325, paint.silver)
		span(counter_left, end, 1.555, 1.59, z - 0.24, z + 0.325, "GlazedStorefront")
		for i in range(3):
			var x := lerpf(counter_left + 0.16, end - 0.14, i * 0.5)
			block(Vector3(x, 1.17, z + 0.09), Vector3(0.26, 0.041, 0.33), steel)
			for serving in range(3):
				_cylinder(Vector3(x, 1.211, z + 0.020 + serving * 0.072), 0.048, 0.043, "Merchandise2")
		var pot := Vector3(counter_right - 0.27, 1.30, z - 0.08)
		_cylinder(pot, 0.167, 0.38, steel)
		_cylinder(pot + Vector3(0, 0.196, 0), 0.193, 0.037, paint.silver)
		bar(pot + Vector3(-0.08, 0.236, 0), pot + Vector3(0.08, 0.236, 0), 0.035, paint.iron)


func _cylinder(at: Vector3, radius: float, height: float, key: String) -> void:
	var form := CylinderMesh.new()
	form.top_radius = radius
	form.bottom_radius = radius
	form.height = height
	form.radial_segments = 12
	primitive(form, at, key)


func _canopy(x0: float, x1: float, front: float, base: String) -> void:
	var panel_count := int((x1 - x0) / 0.29)
	var stride := (x1 - x0) / maxi(1, panel_count)
	var tilt := Basis(Vector3.RIGHT, 0.21)
	for i in range(panel_count):
		block(Vector3(x0 + (i + 0.5) * stride, 2.51, front + 0.64), Vector3(stride, 0.047, 1.04), base, tilt)
		block(Vector3(x0 + (i + 0.5) * stride, 2.39, front + 1.15), Vector3(stride, 0.16, 0.051), base)
	bar(Vector3(x0, 2.43, front + 1.12), Vector3(x1, 2.43, front + 1.12), 0.043, paint.iron)




func _reference_shop(left: float, right: float, front: float, title: String, kind: String, fascia: String) -> void:
	match kind:
		"roastery": _roastery(left, right, front, title, fascia)
		"barber": _modern_barber(left, right, front, title)
		"clothes": _clothing_shop(left, right, front, title, fascia)
		"realty": _realty_shop(left, right, front, title, fascia)
		"tea": _milk_tea_shop(left, right, front, title)
		"chicken": _chicken_shop(left, right, front, title)
		"banmian": _noodle_shop(left, right, front, title, fascia)
		"parcels": _parcel_station(left, right, front, title, fascia)


func _sign_text(title: String, at: Vector3, height: float, color: Color, style: String = "heavy",
		raised: bool = false, hours: Vector2 = Vector2.ZERO) -> void:
	if not sign_fonts.has(style):
		match style:
			"brush": sign_fonts[style] = BrushSign
			"fashion": sign_fonts[style] = Typeface.at_weight(590)
			"small": sign_fonts[style] = Typeface.at_weight(650)
			_: sign_fonts[style] = Typeface.at_weight(875)
	var face: Font = sign_fonts[style]
	if raised:
		var lettering := TextMesh.new()
		lettering.text = title
		lettering.font = face
		lettering.font_size = 72
		lettering.pixel_size = height / 72.0
		lettering.depth = 0.032
		var key := ink("DimensionalLetters_%s_%d" % [color.to_html(false), roundi(at.x * 10.0)], color, 8)
		primitive(lettering, at, key)
		if hours != Vector2.ZERO:
			register_storefront_sign(materials[key], hours, 0.9)
	else:
		text_front(title, at, height, color, 0.0, face)


func _sign_cabinet(center: Vector3, width: float, height: float, depth: float, trim: String,
		face: String) -> float:
	beveled_panel(center, Vector3(width, height, depth), 0.024, trim)
	var panel := center + Vector3(0, 0, depth * 0.5)
	# A separate acrylic insert seats in the folded returns of the enclosure.
	beveled_panel(panel, Vector3(width - 0.084, height - 0.084, 0.024), 0.007, face)
	register_night_glow(face, 0.0, 0.34)
	for sign_side in [-1.0, 1.0]:
		var x := center.x + float(sign_side) * (width * 0.5 - 0.18)
		block(Vector3(x, center.y, center.z - depth * 0.57), Vector3(0.13, height - 0.19, 0.075), paint.iron)
		block(Vector3(x, center.y - height * 0.5 + 0.018, panel.z - 0.084), Vector3(0.061, 0.012, 0.075), trim)
	return panel.z + 0.012


func _roller_head(left: float, right: float, y: float, z: float, drop: float) -> void:
	var center := (left + right) * 0.5
	var width := right - left
	beveled_panel(Vector3(center, y + 0.114, z), Vector3(width, 0.258, 0.224), 0.027, paint.shutter)
	span(left + 0.022, right - 0.022, y - 0.021, y + 0.005, z - 0.013, z + 0.077, paint.gasket)
	for x in [left + 0.038, right - 0.038]:
		block(Vector3(x, (y + 0.18) * 0.5, z + 0.007), Vector3(0.076, y - 0.16, 0.105), paint.aluminum)
		block(Vector3(x, (y + 0.18) * 0.5, z + 0.062), Vector3(0.026, y - 0.16, 0.013), paint.gasket)
	var slats := roundi(drop / 0.076)
	var slat_width := width - 0.108
	var crown := Basis(Vector3.RIGHT, 0.32)
	for i in range(slats):
		var at := Vector3(center, y - 0.037 - i * 0.076, z + 0.028)
		block(at, Vector3(slat_width, 0.072, 0.026), paint.shutter)
		block(at + Vector3(0, 0.019, 0.013), Vector3(slat_width, 0.035, 0.018), paint.shutter, crown)
		block(at + Vector3(0, -0.032, 0.013), Vector3(slat_width, 0.008, 0.015), paint.aluminum)
	var bottom := y - slats * 0.076
	block(Vector3(center, bottom, z + 0.031), Vector3(slat_width, 0.035, 0.054), paint.aluminum)
	block(Vector3(center, bottom - 0.018, z + 0.039), Vector3(slat_width, 0.011, 0.039), paint.gasket)


func _recess_lining(left: float, right: float, top: float, front: float, deep: float, key: String) -> void:
	span(left, left + 0.10, 0.18, top, deep, front, key)
	span(right - 0.10, right, 0.18, top, deep, front, key)
	span(left, right, top - 0.08, top, deep, front, paint.soffit)
	span(left, right, 0.15, 0.189, deep, front + 0.075, paint.cement)


func _roastery(x0: float, x1: float, front: float, title: String, red: String) -> void:
	var left := x0 + 0.23
	var right := x1 - 0.22
	var center := lerpf(left, right, 0.51)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.14, front + 0.075), right - left, 0.88, 0.21,
			red, String(_active_shop.sign_id))
	else:
		var edge := front + 0.17
		beveled_panel(Vector3((left + right) * 0.5, 3.15, edge - 0.104),
			Vector3(right - left, 0.88, 0.208), 0.015, red)
		block(Vector3(center, 2.71, edge - 0.012), Vector3(right - left + 0.03, 0.048, 0.072), paint.frame)
		_sign_text(title, Vector3(center, 3.135, edge + 0.017), 0.56, Color("#f2e2c6"), "brush")
	_roller_head(left, right, 2.48, front + 0.025, 0.53)
	span(center - 0.16, center + 0.16, 0.18, 2.49, front - 0.25, front + 0.054, red)
	_recess_lining(left, right, 2.50, front + 0.04, front - 0.51, paint.base)
	span(left, right, 0.182, 0.211, front - 4.96, front + 0.06, paint.light)
	_entry_step(center + 0.175, right - 0.04, front, 0.235)
	_roastery_stock(left + 0.23, center - 0.28, front - 0.61)
	_roastery_stock(center + 0.28, right - 0.22, front - 0.47)
	_roastery_stock(right - 1.18, right - 0.45, front - 3.32)
	var aisle := left + 0.275
	for shelf in range(3):
		var y := 0.67 + 0.37 * shelf
		block(Vector3(aisle, y, front - 2.37), Vector3(0.43, 0.06, 2.44), paint.wood)
		for position in range(7):
			var z := front - 1.33 - position * 0.29
			var pack := "Merchandise%d" % ((shelf + position) % 7)
			block(Vector3(aisle, y + 0.14, z), Vector3(0.29, 0.25, 0.22), pack)
	for x in [left + 0.72, center + 0.88, right - 0.43]:
		block(Vector3(x, 2.48, front - 0.87), Vector3(0.05, 0.054, 1.13), _shop_bulb_key())
	# Copper drum chestnut/peanut roaster & exhaust flue tucked in rear-left corner
	var roaster := Vector3(left + 0.95, 0.86, front - 2.95)
	block(roaster - Vector3(0, 0.32, 0), Vector3(0.76, 0.56, 0.58), paint.iron)
	var drum := CylinderMesh.new()
	drum.top_radius = 0.27
	drum.bottom_radius = 0.27
	drum.height = 0.68
	drum.radial_segments = 14
	primitive(drum, roaster + Vector3(0, 0.16, 0), ink("RoasterCopper", Color("#9c6844"), 9, 0.16), Vector3(0, 0, PI * 0.5))
	bar(roaster + Vector3(0.18, 0.36, -0.10), roaster + Vector3(0.18, 1.62, -0.10), 0.085, paint.silver)
	_shop_lamp(Vector3(center, 2.25, front - 0.90), Color("#ffd085"), 1.65, 5.8)
	block(Vector3(right - 0.58, 0.98, front - 0.23), Vector3(0.34, 0.082, 0.29), paint.silver)
	block(Vector3(right - 0.58, 1.038, front - 0.195), Vector3(0.29, 0.040, 0.145), paint.dark)


func _roastery_stock(left: float, right: float, z: float) -> void:
	var wood := ink("RoasteryGrainedWood", Color("#8b6c50"), 5, 0.28)
	var metal := ink("BulkBinEdges", Color("#a49982"), 5, 0.27)
	var width := right - left
	var bins := maxi(2, int(roundf(width / 0.42)))
	var slot := width / bins
	var base_y := 0.83
	block(Vector3((left + right) * 0.5, 0.49, z), Vector3(width, 0.69, 0.58), wood)
	block(Vector3((left + right) * 0.5, base_y, z), Vector3(width + 0.05, 0.066, 0.64), metal)
	for i in range(bins):
		var x := left + slot * (i + 0.5)
		var food := ink("RoastedStock%d" % i, Color(["#73634f", "#9c7751", "#aaa081", "#735b47"][i % 4]), 6, 0.41)
		block(Vector3(x, base_y + 0.06, z), Vector3(slot - 0.025, 0.092, 0.45), food)
		for side in [-1.0, 1.0]:
			var wall_x := x + float(side) * (slot - 0.015) * 0.5
			block(Vector3(wall_x, base_y + 0.12, z), Vector3(0.027, 0.15, 0.51), metal)
		block(Vector3(x, base_y + 0.132, z + 0.246), Vector3(slot - 0.035, 0.071, 0.025), "GlazedStorefront")
		for sample in range(11):
			var seed_at := Vector3(x + random.randf_range(-0.42, 0.42) * slot, base_y + random.randf_range(0.096, 0.122),
				z + random.randf_range(-0.19, 0.19))
			block(seed_at, Vector3(0.043, 0.035, 0.053), food, Basis(Vector3.UP, random.randf_range(0.0, TAU)))
		if i < 4 and z > -6.0:
			block(Vector3(x, base_y + 0.101, z + 0.275), Vector3(0.155, 0.088, 0.016), paint.light)
			_sign_text(["瓜子", "花生", "栗子", "蚕豆"][i], Vector3(x, base_y + 0.103, z + 0.286),
				0.047, Color("#5d4336"), "small")


func _modern_barber(x0: float, x1: float, front: float, title: String) -> void:
	var left := x0 + 0.23
	var right := x1 - 0.22
	var center := (left + right) * 0.5
	var charcoal := ink("SalonCharcoalCladding", Color("#393c3d"), 5, 0.13)
	var black := ink("SalonNarrowBlackFrames", Color("#444648"), 9)
	var white := ink("SalonOpalDiffuser_%d" % roundi(x0 * 10.0), Color("#d7d2c7"), 8)
	_register_shop_glow(white, 0.52)
	var slats := ink("SalonMutedGreenSlats", Color("#596963"), 5, 0.18)
	var ribbon := ink("SalonMonochromeRibbon", Color("#e3dfd4"), 14)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.12, front + 0.095), right - left, 0.85, 0.22,
			charcoal, String(_active_shop.sign_id))
	else:
		var sign_face := ink("SalonMatteSign", Color("#35383a"), 11)
		var sign_x := center + 0.12
		var sign_z := _sign_cabinet(Vector3(sign_x, 3.12, front + 0.146), right - left, 0.85, 0.258,
			charcoal, sign_face)
		_sign_text(title, Vector3(sign_x + 0.30, 3.20, sign_z + 0.016), 0.482, Color("#ece8dd"), "fashion", true)
		_sign_text("HAIR STUDIO", Vector3(sign_x + 0.30, 2.845, sign_z + 0.018), 0.091, Color("#c9c7bc"), "small")
		var mark := Vector3(sign_x - 1.29, 3.15, sign_z + 0.019)
		var brass := ink("SalonLogoWarmMetal", Color("#9f7e5d"), 8)
		bar(mark + Vector3(-0.17, 0.17, 0), mark + Vector3(0.17, 0.17, 0), 0.029, white)
		for i in range(8):
			var tooth_x := -0.144 + i * 0.041
			var length := lerpf(0.094, 0.24, i / 7.0)
			bar(mark + Vector3(tooth_x, 0.171, 0), mark + Vector3(tooth_x, 0.171 - length, 0),
				0.019, white)
		bar(mark + Vector3(-0.17, -0.137, 0.005), mark + Vector3(0.17, -0.137, 0.005), 0.019, brass)

	var door_left := center + 0.05
	var door_right := door_left + 1.05
	var glazing_z := front + 0.023
	span(left, right, 2.49, 2.704, front - 0.08, front + 0.092, charcoal)
	span(left, left + 0.17, 0.147, 2.51, front - 0.15, front + 0.105, charcoal)
	span(right - 0.26, right, 0.147, 2.53, front - 0.15, front + 0.138, charcoal)
	span(door_right, door_right + 0.11, 0.147, 2.49, front - 0.25, front + 0.074, charcoal)
	span(door_left - 0.095, door_left, 0.147, 2.49, front - 0.25, front + 0.074, charcoal)
	var divider := lerpf(left + 0.17, door_left - 0.095, 0.48)
	_framed_glass(left + 0.17, divider, 0.235, 2.44, glazing_z, black)
	_framed_glass(divider, door_left - 0.095, 0.235, 2.44, glazing_z, black)
	_framed_glass(door_right + 0.105, right - 0.235, 0.235, 2.44, glazing_z, black)
	_glass_door_leaf(Vector3(door_right - 0.063, 0.246, front - 0.143), -0.89, -0.85, black)
	_entry_step(door_left - 0.055, door_right + 0.06, front, 0.246)
	span(left, right, 0.185, 0.229, front - 4.96, front + 0.075, paint.threshold)
	block(Vector3(door_left + 0.52, 0.232, front - 0.36), Vector3(0.81, 0.008, 0.49), charcoal)

	var prices := Vector3(lerpf(left + 0.24, door_left, 0.52), 1.39, front - 0.083)
	block(prices, Vector3(0.47, 0.70, 0.039), black)
	block(prices + Vector3(0, 0.0, 0.023), Vector3(0.427, 0.657, 0.016), white)
	block(prices + Vector3(0, 0.248, 0.036), Vector3(0.427, 0.16, 0.007), slats)
	_sign_text("门店价目", prices + Vector3(0, 0.246, 0.043), 0.082, Color("#eee8d9"), "small")
	_sign_text("剪发  30\n洗剪吹  45", prices + Vector3(0, -0.033, 0.043), 0.070, Color("#46554f"), "small")
	for x in [-0.14, 0.14]:
		bar(prices + Vector3(x, 0.34, 0), prices + Vector3(x, 1.035, -0.036), 0.009, black)
	var pole := Vector3(right - 0.116, 1.785, front + 0.191)
	block(pole - Vector3(0, 0, 0.033), Vector3(0.107, 0.64, 0.106), charcoal)
	_cylinder(pole, 0.052, 0.488, ribbon)
	for y in [-0.265, 0.265]:
		_cylinder(pole + Vector3(0, y, 0), 0.062, 0.055, black)

	var wall_z := front - 3.82
	for i in range(floori((right - left - 0.44) / 0.092)):
		block(Vector3(left + 0.26 + i * 0.092, 1.40, wall_z), Vector3(0.055, 2.31, 0.047), slats)
	for i in range(2):
		var station := lerpf(left + 0.82, door_left - 0.24, i * 0.88)
		_barber_station(station, front, wall_z)
		for bi in range(4):
			_cylinder(Vector3(station - 0.34 + float(bi) * 0.16, 1.16, wall_z + 0.35), 0.028, 0.14,
				"Merchandise%d" % ((i + bi) % 7))
		for left_right in [-0.419, 0.419]:
			block(Vector3(station + left_right, 1.65, wall_z + 0.283), Vector3(0.026, 0.92, 0.029), white)
	for x in [center - 0.84, center + 1.02]:
		block(Vector3(x, 2.43, front - 1.54), Vector3(0.063, 0.041, 2.09), white)
	block(Vector3(right - 0.57, 0.42, front - 1.74), Vector3(0.59, 0.32, 0.44), charcoal)
	block(Vector3(right - 0.57, 0.61, front - 1.74), Vector3(0.59, 0.095, 0.40), white)
	# Towel sterilizer cabinet & rear wall AC unit
	block(Vector3(right - 0.58, 1.12, front - 2.65), Vector3(0.46, 0.56, 0.34), white)
	_framed_glass(right - 0.78, right - 0.38, 0.88, 1.36, front - 2.47, charcoal)
	block(Vector3(center, 2.18, wall_z + 0.14), Vector3(0.82, 0.24, 0.18), white)
	_shop_lamp(Vector3(center, 2.25, front - 0.85), Color("#ffe2b4"), 1.55, 5.6)


func _clothing_shop(x0: float, x1: float, front: float, title: String, fascia: String) -> void:
	var left := x0 + 0.24
	var right := x1 - 0.23
	var center := (left + right) * 0.5
	var frame := ink("BoutiqueDarkMetal", Color("#85807a"), 9)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.135, front + 0.075), right - left, 0.87, 0.20,
			frame, String(_active_shop.sign_id))
	else:
		var board := ink("BoutiqueStoneCladding", Color("#b6a391"), 10) if title == "女人魅力" else fascia
		var title_color := Color("#534537") if title == "女人魅力" else Color("#eee0bf")
		beveled_panel(Vector3(center, 3.135, front + 0.052), Vector3(right - left, 0.87, 0.184), 0.018, board)
		_sign_text(title, Vector3(center, 3.19, front + 0.159), 0.48, title_color, "fashion", true)
		if title == "女人魅力":
			_sign_text("女装  ·  服饰", Vector3(center, 2.815, front + 0.153), 0.126, title_color, "small")
	var door_a := center - 0.612
	var door_b := center + 0.612
	var z := front - 0.207
	_recess_lining(door_a, door_b, 2.56, front + 0.023, front - 0.53, frame)
	_framed_glass(door_a + 0.045, center, 0.258, 2.45, z, frame)
	_framed_glass(center, door_b - 0.045, 0.258, 2.45, z, frame)
	for offset in [-0.086, 0.086]:
		bar(Vector3(center + offset, 0.92, z + 0.08), Vector3(center + offset, 1.27, z + 0.08), 0.019, paint.silver)
	span(left, right, 0.20, 0.237, front - 4.99, front + 0.108, paint.light)
	_entry_step(door_a - 0.07, door_b + 0.07, front, 0.259)
	for bay in [Vector2(left, door_a - 0.10), Vector2(door_b + 0.10, right)]:
		span(bay.x, bay.y, 0.24, 0.42, front - 0.48, front + 0.105, frame)
		_framed_glass(bay.x, bay.y, 0.42, 2.53, front + 0.035, frame)
		var mannequin_x: float = (bay.x + bay.y) * 0.5
		block(Vector3(mannequin_x, 0.315, front - 0.48), Vector3(0.55, 0.158, 0.51), paint.cement)
		_display_mannequin(Vector3(mannequin_x, 0.394, front - 0.48),
			0 if mannequin_x < center else 2 if title == "女人魅力" else 1)
	_clothes_rail(left + 0.51, front - 4.45, front - 1.06, 1)
	_clothes_rail(right - 0.51, front - 4.21, front - 1.23, 3)
	for x in [door_a - 0.32, door_b + 0.36]:
		_cylinder(Vector3(x, 2.59, front - 0.29), 0.076, 0.027, _shop_bulb_key())
	_shop_lamp(Vector3(center, 2.27, front - 0.88), Color("#ffdfa8"), 1.50, 5.4)


func _realty_shop(x0: float, x1: float, front: float, title: String, fascia: String) -> void:
	var left := x0 + 0.24
	var right := x1 - 0.23
	var center := (left + right) * 0.5
	var green_trim := ink("RealtyGreenTrim", Color("#2d5344"), 5)
	var green_face := fascia
	var paper := ink("RealtyListingCard", Color("#e7e0ce"), 11, 0.20)
	var tag_red := ink("RealtyTagRed", Color("#a2493d"), 8, 0.22)
	var tag_amber := ink("RealtyTagAmber", Color("#b0833d"), 8, 0.22)
	var screen_glow := ink("RealtyMonitorGlow_%d" % roundi(x0 * 10.0), Color("#c7d9de"), 8, 0.12)
	var plant_leaf := ink("RealtyPlantLeaf", Color("#4e6d4b"), 12, 0.26)
	var desk_top := ink("RealtyDeskLaminate", Color("#c8bea9"), 5, 0.22)
	var chair_dark := ink("RealtyOfficeChair", Color("#3a3e40"), 6, 0.24)
	_register_shop_glow(screen_glow, 0.82, 0.14)

	# Bold real-estate agency fascia cabinet + lower transom trim
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.16, front + 0.085), right - left, 0.86, 0.21,
			green_trim, String(_active_shop.sign_id))
		span(left, right, 2.52, 2.74, front - 0.24, front + 0.14, green_trim)
	else:
		var panel_z := _sign_cabinet(Vector3(center, 3.16, front + 0.12), right - left, 0.86, 0.24, green_trim, green_face)
		span(left, right, 2.52, 2.74, front - 0.24, front + 0.18, green_trim)
		_sign_text(title, Vector3(center, 3.18, panel_z + 0.016), 0.56, Color("#f2ecdc"), "heavy", true)
		_sign_text("二手房买卖  ·  租房  ·  门面转让", Vector3(center, 2.63, front + 0.192), 0.135, Color("#e8dfc8"), "small")

	# Centered double glass door with stainless pull handles & entry step
	var door_a := center - 0.62
	var door_b := center + 0.62
	var door_z := front - 0.20
	_recess_lining(door_a, door_b, 2.54, front + 0.025, front - 0.50, paint.aluminum)
	_framed_glass(door_a + 0.045, center, 0.258, 2.44, door_z, paint.aluminum)
	_framed_glass(center, door_b - 0.045, 0.258, 2.44, door_z, paint.aluminum)
	for offset: float in [-0.088, 0.088]:
		bar(Vector3(center + offset, 0.90, door_z + 0.082), Vector3(center + offset, 1.32, door_z + 0.082), 0.020, paint.silver)
	block(Vector3(center, 1.48, door_z + 0.015), Vector3(1.12, 0.12, 0.010), green_face)
	_sign_text("欢 迎 光 临", Vector3(center, 1.48, door_z + 0.024), 0.068, Color("#f0e9d7"), "small")
	span(left, right, 0.20, 0.238, front - 4.98, front + 0.105, paint.light)
	_entry_step(door_a - 0.07, door_b + 0.07, front, 0.259)

	# Flanking display windows covered with signature hanging A4 property-listing cards
	var left_cards: Array[String] = [
		"兴华两室\n1100/月", "东巷单间\n450/月", "精装一室\n850/月",
		"学区三室\n急售42万", "兴华两室\n31万急售", "南北通透\n拎包入住",
		"单间独卫\n押一付一", "车库出租\n260/月", "临街门面\n面议"
	]
	var right_cards: Array[String] = [
		"商贸街铺\n急转", "东巷门面\n1800/月", "小吃店转\n带设备",
		"兴华顶楼\n28万急售", "步梯三楼\n精装两室", "拎包合租\n500/月",
		"厂房库房\n招租", "代办过户\n按揭贷款", "免费登记\n房源"
	]
	var bays: Array[Vector2] = [Vector2(left, door_a - 0.10), Vector2(door_b + 0.10, right)]
	for bay_idx in range(bays.size()):
		var bay: Vector2 = bays[bay_idx]
		var bay_mid := (bay.x + bay.y) * 0.5
		var bay_w := bay.y - bay.x
		span(bay.x, bay.y, 0.24, 0.40, front - 0.40, front + 0.095, green_trim)
		_framed_glass(bay.x, bay.y, 0.40, 2.52, front + 0.032, paint.aluminum)
		# Top green vinyl window header strip
		block(Vector3(bay_mid, 2.34, front + 0.048), Vector3(bay_w - 0.10, 0.24, 0.010), green_face)
		var band_label := "二手房  ·  出租房" if bay_idx == 0 else "商铺门面  ·  急转"
		_sign_text(band_label, Vector3(bay_mid, 2.34, front + 0.058), 0.105, Color("#f2ebda"), "small")
		# 3x3 cable-hung A4 property listing card grid
		var card_texts: Array[String] = left_cards if bay_idx == 0 else right_cards
		for col in range(3):
			var cx := lerpf(bay.x + 0.40, bay.y - 0.40, float(col) / 2.0)
			bar(Vector3(cx, 0.48, front + 0.044), Vector3(cx, 2.22, front + 0.044), 0.008, paint.silver)
			for row in range(3):
				var cy := 1.94 - row * 0.50
				var card_pos := Vector3(cx, cy, front + 0.050)
				block(card_pos, Vector3(0.56, 0.38, 0.012), paper)
				var hdr_mat: String = green_face if (col + row) % 3 == 0 else (tag_red if (col + row) % 3 == 1 else tag_amber)
				block(card_pos + Vector3(0, 0.145, 0.004), Vector3(0.56, 0.09, 0.008), hdr_mat)
				var card_label: String = card_texts[row * 3 + col]
				_sign_text(card_label, card_pos + Vector3(0, -0.025, 0.012), 0.072, Color("#3e3730"), "small")

	# Sidewalk green A-frame listing standee tucked next to the left pier (clear of walkway)
	var stand_x := left + 0.44
	var stand_z := front + 0.38
	var stand_tilt := Basis(Vector3.RIGHT, -0.14)
	var stand_back := Basis(Vector3.RIGHT, 0.14)
	block(Vector3(stand_x, 0.62, stand_z), Vector3(0.58, 0.92, 0.036), green_trim, stand_tilt)
	block(Vector3(stand_x, 0.62, stand_z - 0.22), Vector3(0.58, 0.92, 0.030), green_trim, stand_back)
	block(Vector3(stand_x, 0.65, stand_z + 0.022), Vector3(0.50, 0.78, 0.010), paper, stand_tilt)
	var stand_text := text_front("精选房源\n单间450起\n两室1100\n门面急转", Vector3(stand_x, 0.66, stand_z + 0.036), 0.084, Color("#2f4f40"))
	stand_text.rotation.x = -0.14

	# Office interior: ceiling LED strips, two agent workstations, wall map board & potted plants
	for x: float in [left + 1.15, center, right - 1.15]:
		block(Vector3(x, 2.48, front - 1.85), Vector3(0.11, 0.045, 2.45), _shop_bulb_key())
	for desk_x: float in [left + 1.18, right - 1.18]:
		var dz := front - 2.28
		block(Vector3(desk_x, 0.76, dz), Vector3(1.42, 0.06, 0.72), desk_top)
		for lx: float in [-0.62, 0.62]:
			block(Vector3(desk_x + lx, 0.49, dz), Vector3(0.06, 0.50, 0.64), paint.iron)
		# Desktop computer monitor + glowing screen + keyboard
		block(Vector3(desk_x - 0.18, 1.04, dz - 0.12), Vector3(0.46, 0.30, 0.036), paint.iron)
		block(Vector3(desk_x - 0.18, 1.04, dz - 0.098), Vector3(0.42, 0.26, 0.008), screen_glow)
		block(Vector3(desk_x - 0.18, 0.84, dz - 0.12), Vector3(0.08, 0.12, 0.06), paint.iron)
		block(Vector3(desk_x - 0.18, 0.80, dz + 0.10), Vector3(0.36, 0.018, 0.13), chair_dark)
		# Document binder stack
		block(Vector3(desk_x + 0.36, 0.85, dz - 0.04), Vector3(0.24, 0.12, 0.30), green_face)
		# Swivel office chair behind desk
		var cz := dz - 0.52
		_cylinder(Vector3(desk_x, 0.38, cz), 0.20, 0.28, paint.iron)
		block(Vector3(desk_x, 0.54, cz), Vector3(0.46, 0.09, 0.44), chair_dark)
		block(Vector3(desk_x, 0.86, cz - 0.19), Vector3(0.44, 0.56, 0.08), chair_dark)
	# Rear wall large community map & listing display board
	var map_pos := Vector3(center, 1.56, front - 4.86)
	block(map_pos, Vector3(3.60, 1.50, 0.055), green_trim)
	block(map_pos + Vector3(0, -0.08, 0.032), Vector3(3.44, 1.18, 0.016), paper)
	block(map_pos + Vector3(0, 0.60, 0.035), Vector3(3.44, 0.22, 0.016), green_face)
	_sign_text("兴华片区房源图  ·  诚信经营", map_pos + Vector3(0, 0.60, 0.052), 0.115, Color("#f2ecdc"), "small")
	# Potted indoor greenery flanking the entrance inside
	for pot_x: float in [door_a - 0.28, door_b + 0.28]:
		var pot_z := front - 0.72
		_cylinder(Vector3(pot_x, 0.42, pot_z), 0.16, 0.36, paint.light)
		_cylinder(Vector3(pot_x, 0.76, pot_z), 0.24, 0.42, plant_leaf)
	_shop_lamp(Vector3(center, 2.25, front - 0.90), Color("#ffe0ad"), 1.55, 5.6)


func _shop_fill(at: Vector3, radius: float, brightness: float) -> void:
	var fill := OmniLight3D.new()
	fill.position = at
	fill.omni_range = radius
	fill.light_color = Color("#ddd7cc")
	fill.light_energy = brightness
	section.add_child(fill)


func _milk_tea_shop(x0: float, x1: float, front: float, title: String) -> void:
	var left := x0 + 0.23
	var right := x1 - 0.21
	var center := (left + right) * 0.5
	var red := ink("TeaRedAluminum", Color("#ad3337"), 5)
	var insert := ink("TeaAcrylicFace", Color("#bd3b40"), 8)
	var white := ink("TeaWhiteLettering", Color("#eeeadc"), 8)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.16, front + 0.095), right - left, 0.86, 0.24,
			red, String(_active_shop.sign_id))
		span(left, right, 2.50, 2.737, front - 0.30, front + 0.15, red)
	else:
		var panel_z := _sign_cabinet(Vector3(center, 3.183, front + 0.151), right - left, 0.849, 0.302, red, insert)
		span(left, right, 2.50, 2.737, front - 0.30, front + 0.227, red)
		_snow_king(Vector3(center - 2.08, 3.177, panel_z + 0.014), red, white)
		_sign_text(title, Vector3(center + 0.31, 3.175, panel_z + 0.015), 0.685, Color("#f3eee3"), "heavy", true)
		_sign_text("冰淇淋  ·  茶饮", Vector3(center + 0.21, 2.628, front + 0.239), 0.127, Color("#ede4d5"), "small")

	var open_left := left + 0.72
	var open_right := right - 1.07
	span(left, open_left, 0.15, 2.52, front - 0.12, front + 0.176, red)
	span(open_right, right, 0.15, 2.52, front - 0.12, front + 0.176, red)
	_recess_lining(open_left, open_right, 2.49, front + 0.132, front - 0.544, paint.aluminum)
	span(open_left, open_right, 0.18, 0.23, front - 5.04, front + 0.104, paint.light)
	_entry_step(open_left + 0.088, open_right - 0.088, front, 0.250)
	for i in range(4):
		_cylinder(Vector3(lerpf(open_left, open_right, (i + 0.5) / 4.0), 2.471, front - 0.032), 0.069, 0.027,
			_shop_bulb_key())
	_shop_lamp(Vector3(center, 2.30, front - 0.65), Color("#ffd8a2"), 1.85, 6.2)
	var counter_left := lerpf(open_left, open_right, 0.43)
	var counter_right := open_right - 0.14
	span(counter_left, counter_right, 0.20, 1.03, front - 1.47, front - 0.62, red)
	span(counter_left - 0.03, counter_right + 0.04, 1.03, 1.085, front - 1.53, front - 0.58, white)
	span(counter_left, counter_right, 0.22, 0.285, front - 0.624, front - 0.598, white)
	_snow_king(Vector3((counter_left + counter_right) * 0.5, 0.685, front - 0.609), red, white, 0.62)
	_tea_counter_display(counter_left, counter_right, front - 0.58, white, red)
	var fridge := open_left + 0.58
	block(Vector3(fridge, 1.17, front - 3.32), Vector3(0.93, 1.91, 0.52), white)
	_framed_glass(fridge - 0.39, fridge + 0.39, 0.32, 2.06, front - 3.043, paint.silver)
	for j in range(4):
		var y := 0.48 + j * 0.35
		block(Vector3(fridge, y, front - 3.018), Vector3(0.73, 0.042, 0.22), white)
		for i in range(4):
			_cylinder(Vector3(fridge - 0.25 + i * 0.165, y + 0.12, front - 3.003), 0.056, 0.21,
				"Merchandise%d" % ((j + i) % 7))
	# Back prep counter with stainless shaker, tea sealer, and cup-dispenser towers
	var prep_z := front - 2.68
	span(counter_left, open_right - 0.18, 0.23, 0.96, prep_z - 0.32, prep_z + 0.24, red)
	span(counter_left - 0.02, open_right - 0.16, 0.96, 1.01, prep_z - 0.34, prep_z + 0.26, white)
	block(Vector3(counter_left + 0.42, 1.24, prep_z), Vector3(0.32, 0.44, 0.30), paint.silver)
	block(Vector3(counter_left + 0.92, 1.19, prep_z), Vector3(0.28, 0.34, 0.28), red)
	for ci in range(3):
		_cylinder(Vector3(open_right - 0.56 + float(ci) * 0.14, 1.18, prep_z), 0.052, 0.34, white)
	for i in range(3):
		var pos := lerpf(open_left, open_right, (i + 0.55) / 3.2)
		_food_poster(Vector3(pos, 2.10, front - 4.97), 0.78, 0.48, ["鲜奶冰淇淋", "冰鲜柠檬水", "珍珠奶茶"][i],
			white, red, false)
	_food_poster(Vector3(right - 0.57, 1.15, front + 0.185), 0.67, 1.06, "冰鲜柠檬水", white, red, false)


func _tea_counter_display(left: float, right: float, front: float, white: String, red: String) -> void:
	var sleeve := ink("StrawPaperWrap", Color("#ded4bf"), 11)
	var dark := ink("TeaRegisterPlastic", Color("#43413f"), 5, 0.16)
	var keys := ink("TeaRegisterKeys", Color("#797674"), 5)
	var screen := ink("TeaRegisterScreen", Color("#67766f"), 8)
	var receipt_x := lerpf(left, right, 0.53)
	var facing_staff := Basis(Vector3.UP, PI)
	var checkout := Transform3D(facing_staff, Vector3(receipt_x, 1.085, front - 0.35))
	block(checkout * Vector3(0, 0.042, 0), Vector3(0.36, 0.084, 0.31), dark, facing_staff)
	block(checkout * Vector3(0, 0.109, 0.069), Vector3(0.33, 0.045, 0.14), dark,
		facing_staff * Basis(Vector3.RIGHT, 0.19))
	for row in range(3):
		for col in range(5):
			block(checkout * Vector3((col - 2) * 0.045, 0.135 - row * 0.007, 0.026 + row * 0.035),
				Vector3(0.034, 0.013, 0.024), red if col == 4 else keys, facing_staff)
	bar(checkout * Vector3(0, 0.09, -0.055), checkout * Vector3(0, 0.253, -0.076), 0.043, dark)
	var display := Vector3(0, 0.264, -0.064)
	beveled_panel(checkout * display, Vector3(0.275, 0.160, 0.057), 0.011, dark, Vector3(0.0, PI, 0.0))
	block(checkout * (display + Vector3(0, 0, 0.031)), Vector3(0.235, 0.121, 0.016), screen, facing_staff)
	text_front("4.00", checkout * (display + Vector3(0.042, -0.003, 0.042)), 0.059, Color("#dcd9c1"), PI)
	for slot in range(4):
		var vent := display + Vector3(0.0, -0.040 + slot * 0.013, -0.031)
		block(checkout * vent, Vector3(0.092, 0.005, 0.005), keys, facing_staff)
	var printer := checkout.translated_local(Vector3(-0.269, 0.081, 0.007))
	block(printer.origin, Vector3(0.145, 0.134, 0.165), dark, facing_staff)
	block(printer * Vector3(0, 0.065, 0.015), Vector3(0.089, 0.009, 0.014), keys, facing_staff)
	block(printer * Vector3(0, 0.089, 0.025), Vector3(0.066, 0.048, 0.007), sleeve,
		facing_staff * Basis(Vector3.RIGHT, -0.29))

	var ad := Vector3(left + 0.312, 1.355, front - 0.235)
	block(Vector3(ad.x, 1.105, ad.z - 0.056), Vector3(0.40, 0.039, 0.224), dark)
	_tea_counter_ad(ad, white, red)
	var tray := Vector3(right - 0.43, 1.085, front - 0.20)
	block(tray + Vector3(0, 0.054, 0), Vector3(0.27, 0.108, 0.18), red)
	block(tray + Vector3(0, 0.114, 0), Vector3(0.255, 0.019, 0.165), white)
	block(tray + Vector3(0, 0.124, 0.0), Vector3(0.128, 0.006, 0.026), dark)
	block(tray + Vector3(0, 0.142, 0.009), Vector3(0.121, 0.041, 0.012), sleeve,
		Basis(Vector3.RIGHT, 0.25))
	block(tray + Vector3(-0.231, 0.092, 0), Vector3(0.136, 0.179, 0.143), red)
	block(tray + Vector3(-0.231, 0.186, 0), Vector3(0.118, 0.011, 0.125), dark)
	for i in range(11):
		var x := -0.273 + (i % 4) * 0.027
		var z := -0.036 + floori(i / 4.0) * 0.032
		bar(tray + Vector3(x, 0.177, z), tray + Vector3(x + sin(float(i)) * 0.022, 0.312 + (i % 3) * 0.026,
			z - 0.023), 0.012, sleeve if i % 3 != 0 else white)


func _tea_counter_ad(at: Vector3, white: String, red: String) -> void:
	var lemon := ink("TeaPrintedLemon", Color("#bc9d62"), 11)
	var fill := ink("TeaPrintedLemonPulp", Color("#ded2a3"), 11)
	var leaf := ink("TeaPrintedLeaf", Color("#767e60"), 11)
	block(at, Vector3(0.365, 0.477, 0.021), white)
	block(at + Vector3(0, 0.142, 0.012), Vector3(0.348, 0.133, 0.011), red)
	_sign_text("冰鲜柠檬水", at + Vector3(0, 0.143, 0.019), 0.062, Color("#eee4ce"), "small")
	_sign_text("现捣鲜柠檬", at + Vector3(0.008, 0.042, 0.013), 0.032, Color("#746349"), "small")
	_disk(at + Vector3(-0.067, -0.073, 0.013), 0.061, lemon, 0.0025)
	_disk(at + Vector3(-0.067, -0.073, 0.016), 0.051, fill, 0.0025)
	for i in range(7):
		var angle := TAU * i / 7.0
		var ray := Vector3(cos(angle), sin(angle), 0) * 0.044
		bar(at + Vector3(-0.067, -0.073, 0.019), at + Vector3(-0.067, -0.073, 0.019) + ray, 0.004, lemon)
	_disk(at + Vector3(-0.025, -0.113, 0.022), 0.036, lemon, 0.003)
	block(at + Vector3(-0.108, -0.050, 0.023), Vector3(0.046, 0.018, 0.005), leaf, Basis(Vector3.BACK, 0.58))
	_sign_text("4 元", at + Vector3(0.088, -0.105, 0.026), 0.092, Color("#a4584d"), "heavy")
	_sign_text("招牌茶饮", at + Vector3(0.002, -0.193, 0.014), 0.035, Color("#736452"), "small")


func _snow_king(at: Vector3, red: String, white: String, size: float = 1.0) -> void:
	var dark := ink("SnowMarkOutline", Color("#493a34"), 5, 0.11)
	_disk(at + Vector3(0, -0.123 * size, -0.001), 0.169 * size, dark)
	_disk(at + Vector3(0, -0.118 * size, 0.012), 0.158 * size, white)
	_disk(at + Vector3(0, 0.101 * size, -0.001), 0.149 * size, dark)
	_disk(at + Vector3(0, 0.104 * size, 0.013), 0.137 * size, white)
	for x in [-0.052, 0.048]:
		_disk(at + Vector3(x * size, 0.129 * size, 0.032), 0.018 * size, dark)
	_disk(at + Vector3(0.013 * size, 0.088 * size, 0.032), 0.025 * size, red)
	_disk(at + Vector3(-0.039 * size, 0.055 * size, 0.038), 0.015 * size, red)
	_disk(at + Vector3(-0.013 * size, 0.044 * size, 0.037), 0.014 * size, red)
	_disk(at + Vector3(0.012 * size, 0.050 * size, 0.037), 0.014 * size, red)
	block(at + Vector3(0, 0.251 * size, 0.014), Vector3(0.116, 0.054, 0.032) * size, white)
	for x in [-0.049, 0.0, 0.049]:
		_disk(at + Vector3(x * size, 0.284 * size + (0.02 * size if x == 0.0 else 0.0), 0.016),
			0.027 * size, white)
	bar(at + Vector3(-0.201, -0.229, 0.01) * size, at + Vector3(-0.201, 0.198, 0.01) * size,
		0.029 * size, red)
	_disk(at + Vector3(-0.201 * size, 0.221 * size, 0.019), 0.055 * size, white)
	_disk(at + Vector3(-0.195 * size, 0.255 * size, 0.023), 0.037 * size, white)


func _disk(at: Vector3, radius: float, key: String, thickness: float = 0.020) -> void:
	var circle := CylinderMesh.new()
	circle.top_radius = radius
	circle.bottom_radius = radius
	circle.height = thickness
	circle.radial_segments = 16
	primitive(circle, at, key, Vector3(PI / 2.0, 0, 0))


func _chicken_shop(x0: float, x1: float, front: float, title: String) -> void:
	var left := x0 + 0.20
	var right := x1 - 0.21
	var center := (left + right) * 0.5
	var red := ink("WallaceRedAluminum", Color("#a74139"), 5)
	var insert := ink("WallaceAcrylicFace", Color("#b74c45"), 8)
	var white := ink("WallaceLetterWhite", Color("#e9e1d2"), 8)
	var charcoal := ink("WallaceWindowFrame", Color("#787a7f"), 9)
	var menu := ink("WallaceYellowPrint", Color("#b99b62"), 6, 0.20)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.10, front + 0.090), right - left, 0.85, 0.22,
			red, String(_active_shop.sign_id))
	else:
		var panel_z := _sign_cabinet(Vector3(center, 3.09, front + 0.124), right - left, 0.84, 0.254, red, insert)
		beveled_panel(Vector3(center - 1.95, 3.099, panel_z + 0.014), Vector3(0.64, 0.63, 0.042), 0.009, white)
		_sign_text("W", Vector3(center - 1.95, 3.093, panel_z + 0.049), 0.53, Color("#a13e36"), "heavy")
		_sign_text(title, Vector3(center - 0.16, 3.195, panel_z + 0.015), 0.54, Color("#f4ebd7"), "heavy", true)
		_sign_text("wallace | Burger & Chicken", Vector3(center - 0.10, 2.788, panel_z + 0.008), 0.126,
			Color("#eee4d1"), "small")
		_sign_text("全鸡\n汉堡", Vector3(center + 1.48, 3.08, panel_z + 0.008), 0.204, Color("#eee2c9"), "heavy")
	var door_left := center - 0.80
	var door_right := center + 0.80
	_recess_lining(door_left, door_right, 2.55, front + 0.018, front - 0.58, charcoal)
	_glass_door_leaf(Vector3(door_left + 0.039, 0.258, front - 0.023), 0.76, 0.94, charcoal)
	_glass_door_leaf(Vector3(door_right - 0.039, 0.258, front - 0.023), -0.76, -0.94, charcoal)
	span(left, right, 0.16, 0.221, front - 4.98, front + 0.12, paint.dark)
	_entry_step(door_left - 0.09, door_right + 0.09, front, 0.258)
	var number := 0
	for window in [Vector2(left, door_left - 0.065), Vector2(door_right + 0.065, right)]:
		var divider: float = (window.x + window.y) * 0.5
		_framed_glass(window.x, divider, 0.24, 2.63, front + 0.017, charcoal)
		_framed_glass(divider, window.y, 0.24, 2.63, front + 0.017, charcoal)
		_food_poster(Vector3(divider, 1.56, front + 0.087), 0.58, 1.40, ["人气套餐", "全鸡配汉堡"][number],
			menu if number == 0 else white, red, true)
		_dining_table(Vector3(divider, 0.23, front - 1.71), 0.74, paint.wood, charcoal)
		number += 1
	span(left + 0.44, right - 0.27, 0.18, 1.05, front - 4.04, front - 3.39, red)
	span(left + 0.38, right - 0.21, 1.05, 1.107, front - 4.09, front - 3.31, white)
	for i in range(4):
		var x := lerpf(left, right, (i + 0.5) / 4.0)
		_food_poster(Vector3(x, 2.10, front - 4.84), 0.79, 0.49, ["炸鸡", "汉堡", "薯条", "套餐"][i], charcoal, menu, true)
	for lx in [center - 1.15, center + 1.15]:
		block(Vector3(lx, 2.48, front - 1.65), Vector3(0.08, 0.042, 1.95), _shop_bulb_key())
	_shop_lamp(Vector3(center, 2.30, front - 0.85), Color("#ffcf84"), 1.80, 6.2)


func _glass_door_leaf(hinge: Vector3, width: float, angle: float, key: String) -> void:
	var turn := Basis(Vector3.UP, angle)
	var mid_x := width * 0.50
	block(hinge + turn * Vector3(mid_x, 1.147, -0.009), Vector3(absf(width) - 0.045, 2.14, 0.012),
		"GlazedStorefront", turn)
	for x in [0.0, width]:
		block(hinge + turn * Vector3(x, 1.126, 0), Vector3(0.054, 2.19, 0.088), key, turn)
		var gasket_x := move_toward(x, mid_x, 0.03)
		block(hinge + turn * Vector3(gasket_x, 1.124, -0.009), Vector3(0.015, 2.15, 0.024), paint.gasket, turn)
	for y in [0.036, 0.31, 2.23]:
		block(hinge + turn * Vector3(mid_x, y, 0), Vector3(absf(width), 0.051, 0.086), key, turn)
	for y in [0.17, 1.94]:
		block(hinge + turn * Vector3(0.004, y, 0.051), Vector3(0.069, 0.093, 0.031), paint.aluminum, turn)
	block(hinge + turn * Vector3(mid_x, 0.167, 0.011), Vector3(absf(width) - 0.040, 0.243, 0.069), key, turn)
	bar(hinge + turn * Vector3(width * 0.81, 0.89, 0.054),
		hinge + turn * Vector3(width * 0.81, 1.23, 0.054), 0.024, paint.silver)


func _noodle_shop(x0: float, x1: float, front: float, title: String, red: String) -> void:
	var left := x0 + 0.19
	var right := x1 - 0.17
	var center := (left + right) * 0.5
	var steel := ink("NoodleCooktopSteel", Color("#a6a29b"), 9)
	var tile := ink("NoodleKitchenTile", Color("#b7ada0"), 1, 0.24)
	var noodle_face := ink("NoodleEnamelSign", Color("#93463b"), 8)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.15, front + 0.075), right - left, 0.85, 0.20,
			red, String(_active_shop.sign_id))
	else:
		var panel_z := _sign_cabinet(Vector3(center, 3.155, front + 0.060), right - left, 0.830, 0.215, red, noodle_face)
		_sign_text(title, Vector3(center, 3.257, panel_z + 0.015), 0.423, Color("#eadfc8"), "heavy", true)
		_sign_text("宽面  ·  细面  ·  凉菜  ·  卤蛋", Vector3(center, 2.905, panel_z + 0.009), 0.126, Color("#e8dcc4"),
			"small")
	_roller_head(left, right, 2.49, front - 0.030, 0.39)
	var entrance_left := right - 1.31
	var prep_right := entrance_left - 0.115
	_recess_lining(entrance_left, right, 2.49, front + 0.046, front - 0.71, paint.base)
	span(left, right, 0.171, 0.216, front - 5.01, front + 0.073, tile)
	_entry_step(entrance_left - 0.036, right - 0.026, front, 0.248)
	span(prep_right, entrance_left + 0.015, 0.18, 2.53, front - 0.11, front + 0.034, paint.base)
	span(left + 0.08, prep_right, 0.20, 0.97, front - 1.18, front - 0.44, tile)
	span(left + 0.06, prep_right + 0.02, 0.97, 1.034, front - 1.25, front - 0.37, steel)
	var stockpot := Vector3(left + 0.44, 1.285, front - 0.82)
	_cylinder(stockpot, 0.240, 0.50, steel)
	_cylinder(stockpot + Vector3(0, 0.248, 0), 0.253, 0.034, paint.silver)
	bar(stockpot + Vector3(-0.08, 0.289, 0), stockpot + Vector3(0.08, 0.289, 0), 0.032, paint.iron)
	# Overhead galvanized kitchen exhaust hood + vertical flue above noodle boiler
	block(Vector3(left + 0.52, 2.16, front - 0.82), Vector3(0.86, 0.26, 0.72), paint.silver)
	bar(Vector3(left + 0.52, 2.29, front - 0.82), Vector3(left + 0.52, 2.55, front - 0.82), 0.11, steel)
	# Stacked porcelain noodle bowls by the prep pass-through
	for bi in range(4):
		_cylinder(Vector3(left + 1.02, 1.06 + float(bi) * 0.045, front - 0.62), 0.095, 0.042, paint.light)
	for i in range(3):
		var at := Vector3(prep_right - 0.25 - i * 0.19, 1.065, front - 0.49)
		_cylinder(at, 0.081, 0.067, paint.light)
		_cylinder(at + Vector3(0, 0.027, 0), 0.085, 0.023, paint.light)
	_food_poster(Vector3(prep_right - 0.24, 1.81, front + 0.02), 0.43, 0.80, "牛肉板面", paint.light, red, false)
	span(left + 0.07, prep_right, 1.725, 1.774, front - 0.33, front + 0.035, paint.frame)
	_dining_table(Vector3(entrance_left + 0.30, 0.22, front - 2.24), 0.63, paint.wood, red)
	_dining_table(Vector3(left + 0.79, 0.22, front - 3.59), 0.63, paint.wood, red)
	var panel_x := left + 0.72
	block(Vector3(panel_x, 1.93, front - 5.005), Vector3(1.12, 0.37, 0.045), red)
	_sign_text("面类  ·  配菜", Vector3(panel_x, 1.93, front - 4.975), 0.158, Color("#e7dcc4"), "small")
	for lx in [left + 0.72, center + 0.65]:
		block(Vector3(lx, 2.46, front - 1.50), Vector3(0.065, 0.040, 1.65), _shop_bulb_key())
	_shop_lamp(Vector3(center, 2.32, front - 0.65), Color("#ffd082"), 1.75, 6.0)
	# Counter QR payment standee + sidewalk chalkboard A-frame menu stand
	var qr_base := Vector3(prep_right - 0.18, 1.12, front - 0.42)
	block(qr_base, Vector3(0.09, 0.15, 0.014), paint.light, Basis(Vector3.RIGHT, -0.20))
	block(qr_base + Vector3(0, 0.02, 0.01), Vector3(0.06, 0.06, 0.008), ink("ShopQRBlue", Color("#2b6fa8"), 8))
	var aframe := Vector3(left + 0.34, 0.46, front + 0.36)
	block(aframe, Vector3(0.46, 0.72, 0.028), paint.wood, Basis(Vector3.RIGHT, -0.14))
	block(aframe + Vector3(0, 0, -0.18), Vector3(0.46, 0.72, 0.024), paint.wood, Basis(Vector3.RIGHT, 0.14))
	block(aframe + Vector3(0, 0.02, 0.018), Vector3(0.39, 0.58, 0.010), paint.dark, Basis(Vector3.RIGHT, -0.14))
	_sign_text("现熬牛油\n板面 10元", aframe + Vector3(0, 0.04, 0.032), 0.068, Color("#ebd8b2"), "small")


func _dining_table(at: Vector3, width: float, top: String, legs: String) -> void:
	block(at + Vector3(0, 0.757, 0), Vector3(width, 0.047, 0.52), top)
	# Tabletop tissue box, chopstick cylinder & chili jar so interior tables read lived-in
	block(at + Vector3(-0.12, 0.815, 0.02), Vector3(0.14, 0.065, 0.09), paint.light)
	_cylinder(at + Vector3(0.10, 0.84, -0.05), 0.036, 0.12, paint.silver)
	_cylinder(at + Vector3(0.18, 0.81, 0.04), 0.030, 0.07, legs)
	for side in [-1.0, 1.0]:
		var x: float = width * 0.34 * side
		for z in [-0.18, 0.18]:
			bar(at + Vector3(x, 0.022, z), at + Vector3(x, 0.741, z), 0.037, paint.silver)
		var seat_z := 0.47 * float(side)
		block(at + Vector3(0.05, 0.457, seat_z), Vector3(0.31, 0.047, 0.28), legs)
		for foot_side in [-1.0, 1.0]:
			bar(at + Vector3(0.05 + foot_side * 0.106, 0.018, seat_z),
				at + Vector3(0.05 + foot_side * 0.102, 0.444, seat_z), 0.031, paint.silver)


func _food_poster(at: Vector3, width: float, height: float, title: String, backing: String, highlight: String,
		burger: bool) -> void:
	block(at, Vector3(width, height, 0.025), backing)
	block(at + Vector3(0, height * 0.317, 0.017), Vector3(width - 0.02, height * 0.265, 0.013), highlight)
	_sign_text(title, at + Vector3(0, height * 0.318, 0.026), minf(width * 0.48 / maxi(title.length(), 2),
		height * 0.16), Color("#eee0cc"), "small")
	var shape_y := -height * 0.11
	var ink_yellow := ink("PrintedFoodOchre", Color("#a77b50"), 6, 0.20)
	if burger:
		for i in range(3):
			var y := shape_y + (i - 1) * height * 0.062
			block(at + Vector3(0, y, 0.017 + i * 0.003), Vector3(width * 0.54, height * 0.07, 0.010),
				ink_yellow if i != 1 else highlight)
	else:
		block(at + Vector3(0, shape_y, 0.017), Vector3(width * 0.24, height * 0.30, 0.012), ink_yellow)
		block(at + Vector3(0, shape_y + height * 0.155, 0.020), Vector3(width * 0.33, height * 0.042, 0.014),
			paint.light)


func _parcel_station(x0: float, x1: float, front: float, title: String, blue: String) -> void:
	var left := x0 + 0.21
	var right := x1 - 0.21
	var center := (left + right) * 0.5
	var steel := ink("ParcelShelfGalvanized", Color("#7a7f7e"), 9, 0.24)
	var enamel := ink("ParcelBluePanel", Color("#42677e"), 5)
	var desk := ink("ParcelCounterLaminate", Color("#aea89b"), 11)
	var label := ink("ParcelRoutingsPaper", Color("#d8d0c0"), 11)
	var cardboard: Array[String] = [
		ink("ParcelKraft", Color("#a38460"), 11, 0.21),
		ink("ParcelOchreKraft", Color("#b09873"), 11, 0.20),
		ink("ParcelGrayMailer", Color("#a6a5a0"), 11, 0.19)
	]
	var tape := ink("ParcelPackingTape", Color("#baaa83"), 8)
	var code := ink("ParcelBarcode", Color("#67635b"), 11)
	if not _active_shop.is_empty():
		_textured_signboard(Vector3(center, 3.12, front + 0.080), right - left, 0.86, 0.21,
			steel, String(_active_shop.sign_id))
	else:
		var panel_z := _sign_cabinet(Vector3(center, 3.12, front + 0.109), right - left, 0.86, 0.23, steel, blue)
		_sign_text(title, Vector3(center + 0.21, 3.204, panel_z + 0.016), 0.55, Color("#eae6d9"), "heavy", true)
		_sign_text("快递代收  ·  寄件", Vector3(center + 0.22, 2.829, panel_z + 0.008), 0.122,
			Color("#ddd8cc"), "small")
		var mark := Vector3(center - 1.78, 3.172, panel_z + 0.013)
		block(mark, Vector3(0.396, 0.365, 0.022), label)
		block(mark + Vector3(0, 0, 0.014), Vector3(0.318, 0.283, 0.007), enamel)
		bar(mark + Vector3(-0.143, 0.048, 0.020), mark + Vector3(0, -0.006, 0.020), 0.022, label)
		bar(mark + Vector3(0, -0.006, 0.020), mark + Vector3(0.143, 0.048, 0.020), 0.022, label)
		bar(mark + Vector3(0, -0.006, 0.020), mark + Vector3(0, -0.135, 0.020), 0.022, label)
	var portal_left := center - 0.99
	var portal_right := center + 0.80
	span(left, right, 2.48, 2.72, front - 0.24, front + 0.06, enamel)
	span(left, left + 0.18, 0.15, 2.51, front - 0.195, front + 0.09, enamel)
	span(right - 0.18, right, 0.15, 2.51, front - 0.195, front + 0.09, enamel)
	_recess_lining(portal_left, portal_right, 2.51, front + 0.039, front - 0.51, steel)
	_entry_step(portal_left + 0.01, portal_right - 0.01, front, 0.252)
	_framed_glass(left + 0.17, portal_left, 0.246, 2.43, front - 0.025, steel)
	_framed_glass(portal_right, right - 0.17, 0.246, 2.43, front - 0.025, steel)
	_glass_door_leaf(Vector3(portal_right - 0.09, 0.257, front - 0.144), -0.80, -1.31, steel)
	span(left, right, 0.17, 0.235, front - 5.03, front + 0.10, paint.threshold)
	var counter := Vector3(portal_right - 0.30, 0.676, front - 2.34)
	block(counter, Vector3(1.21, 0.883, 0.62), enamel)
	block(counter + Vector3(0, 0.455, 0), Vector3(1.28, 0.048, 0.67), desk)
	block(counter + Vector3(0.30, 0.502, 0.089), Vector3(0.205, 0.062, 0.153), paint.iron)
	_sign_text("取件请报取件码", Vector3(center - 0.37, 2.208, front - 0.51), 0.111, Color("#ddd5bc"), "small")

	var labels: Array[String] = [label, tape, code]
	_parcel_rack(Vector3(left + 0.80, 0.152, front + 0.28), 1.18, steel, desk, cardboard, labels)
	_parcel_rack(Vector3(right - 1.46, 0.152, front + 0.28), 1.18, steel, desk, cardboard, labels)
	_parcel_rack(Vector3(center - 1.02, 0.237, front - 3.95), 1.76, steel, desk, cardboard, labels)
	_parcel_rack(Vector3(center + 1.05, 0.237, front - 3.99), 1.76, steel, desk, cardboard, labels)
	solid(left + 0.18, left + 1.42, front + 0.02, front + 0.54)
	solid(right - 2.08, right - 0.84, front + 0.02, front + 0.54)

	# Keep all loose outdoor parcel cardboard boxes tucked flush against the storefront wall
	var pile := Vector3(right - 0.44, 0.151, front + 0.25)
	_parcel_box(pile, Vector3(0.46, 0.346, 0.36), cardboard[0], labels, -0.04)
	_parcel_box(pile + Vector3(-0.02, 0.346, -0.02), Vector3(0.32, 0.244, 0.26), cardboard[1], labels, 0.05)
	_parcel_box(pile + Vector3(0.02, 0.590, -0.02), Vector3(0.24, 0.18, 0.22), cardboard[2], labels, -0.06)
	_parcel_box(Vector3(left + 1.66, 0.151, front + 0.23), Vector3(0.36, 0.243, 0.295), cardboard[1], labels, 0.04)
	_parcel_box(Vector3(left + 1.67, 0.394, front + 0.22), Vector3(0.26, 0.16, 0.23), cardboard[0], labels, -0.05)
	solid(pile.x - 0.25, pile.x + 0.25, front + 0.04, front + 0.48)
	solid(left + 1.46, left + 1.86, front + 0.04, front + 0.44)

	for x in [center - 1.31, center + 1.48]:
		block(Vector3(x, 2.43, front - 1.64), Vector3(0.059, 0.040, 1.74), _shop_bulb_key())
	_shop_lamp(Vector3(center, 2.28, front - 0.95), Color("#ffe4b8"), 1.50, 5.6)


func _parcel_rack(base: Vector3, width: float, steel: String, shelf: String, cardboard: Array[String],
		labels: Array[String]) -> void:
	var interval := (width - 0.17) / 5.0
	for side in [-1.0, 1.0]:
		for z in [-0.214, 0.214]:
			var at := base + Vector3(side * (width * 0.5 - 0.021), 0.826, z)
			block(at, Vector3(0.041, 1.652, 0.043), steel)
	for level in range(4):
		var tier := base + Vector3(0, 0.152 + level * 0.447, 0)
		block(tier, Vector3(width, 0.038, 0.467), shelf)
		block(tier + Vector3(0, -0.027, 0.231), Vector3(width, 0.063, 0.029), steel)
		for i in range(5):
			if (i + level * 2) % 6 == 1:
				continue
			var box_w := interval * (0.78 + ((i + 2 * level) % 3) * 0.045)
			var box_h := 0.101 + ((i * 3 + level) % 5) * 0.038
			var box_d := 0.168 + ((i + level * 3) % 5) * 0.036
			var spot := tier + Vector3((i - 2) * interval, 0.020, -0.032 + ((i + level) % 3) * 0.041)
			var kind := (i * 2 + level) % cardboard.size()
			_parcel_box(spot, Vector3(box_w, box_h, box_d), cardboard[kind], labels,
				0.085 * sin(i * 3.2 + level))
			if (i + level) % 3 == 0:
				_parcel_box(spot + Vector3(0.022, box_h, 0.017), Vector3(box_w * 0.76, 0.062, box_d * 0.86),
					cardboard[2], labels, -0.10)
		block(tier + Vector3(-width * 0.43, -0.023, 0.248), Vector3(0.135, 0.037, 0.009), labels[0])
		text_front("A%d" % (level + 1), tier + Vector3(-width * 0.43, -0.022, 0.254), 0.027, Color("#5b554c"))


func _parcel_box(bottom: Vector3, size: Vector3, kraft: String, labels: Array[String], yaw: float) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw), bottom)
	block(frame * Vector3(0, size.y * 0.5, 0), size, kraft, frame.basis)
	block(frame * Vector3(0, size.y + 0.001, 0), Vector3(0.043, 0.004, size.z - 0.009), labels[1], frame.basis)
	block(frame * Vector3(0, size.y - minf(0.025, size.y * 0.36), size.z * 0.5 + 0.001),
		Vector3(0.042, minf(0.047, size.y * 0.70), 0.004), labels[1], frame.basis)
	var tag := Vector3(size.x * 0.225, size.y + 0.004, size.z * 0.08)
	block(frame * tag, Vector3(size.x * 0.36, 0.004, size.z * 0.40), labels[0], frame.basis)
	for line in range(4):
		block(frame * (tag + Vector3(-size.x * 0.09 + line * size.x * 0.054, 0.003, 0.0)),
			Vector3(0.004, 0.002, size.z * 0.24), labels[2], frame.basis)
