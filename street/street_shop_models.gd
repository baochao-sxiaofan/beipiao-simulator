@tool
extends "res://street/street_apparel.gd"

const TeaStore = preload("res://street/mixue_store.gd")
const ChickenStore = preload("res://street/wallace_store.gd")
const BrushSign = preload("res://assets/MaShanZheng-Regular.ttf")
const StreetLayout = preload("res://street/street_layout.gd")
const StreetTextures = preload("res://street/street_textures.gd")
const ShopAssets = preload("res://street/street_model_library.gd")
const Diner = preload("res://street/shops/diner.gd")
const Retail = preload("res://street/shops/retail.gd")
const Services = preload("res://street/shops/services.gd")
const FLOOR_LEVEL := 3.64

const SIGN_STYLES := {
	"wm_hotpot": {
		"mode": "layered", "w_scale": 1.0, "h": 0.86, "depth": 0.30, "z_push": 0.08, "spots": true,
		"cove_col": "#ffd268", "title": "重庆桥洞火锅", "title_h": 0.44, "sub": "老灶红汤 · 营业至 02:00",
		"sub_bg": "#471a15", "sub_ink": "#f6e7c8", "cap": "#fff0ce", "side": "#3b1713",
		"badge": "seal_hotpot", "brush": true, "glow": 1.50,
		"blade": "blade_hotpot", "blade_h": 1.92, "blade_w": 0.60, "blade_side": -1.0, "blade_y": 4.46,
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
		"cove_col": "#ffcf6a", "title": "淮阳楼", "title_h": 0.48, "cap": "#f4dfad", "side": "#26282a",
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


func _shop(x0: float, x1: float, front: float, rear: float, name_text: String, shop_type: String) -> void:
	var sched: Dictionary = StreetLayout.SHOP_SCHEDULES[name_text]
	_active_shop = {
		"name": name_text, "sign_id": sched.sign_id, "hours_text": sched.hours,
		"open_hour": sched.open, "close_hour": sched.close,
		"staff_name": sched.staff, "lights": [],
	}
	const interior_depth := 5.10
	for pier in [Vector2(x0, x0 + 0.19), Vector2(x1 - 0.21, x1)]:
		span(pier.x, pier.y, 0.0, FLOOR_LEVEL, rear, front + 0.026, paint.cement)
		span(pier.x + 0.008, pier.y - 0.008, 0.33, FLOOR_LEVEL, front - 0.05, front + 0.056, paint.tile)
		span(pier.x + 0.005, pier.y - 0.005, 0.15, 0.323, front - 0.058, front + 0.067, paint.base)
	span(x0 + 0.17, x1 - 0.19, 0.0, FLOOR_LEVEL, rear, front - interior_depth, paint.interior)
	span(x0, x1, 2.57, FLOOR_LEVEL, front - 0.50, front + 0.065, paint.soffit)
	span(x0 + 0.24, x1 - 0.22, 0.035, 0.18, front - interior_depth + 0.01, front + 0.12, paint.cement)
	match shop_type:
		"tea": TeaStore.new().build(self,x0,x1,front)
		"chicken": ChickenStore.new().build(self,x0,x1,front)
		"food", "banmian": Diner.new().build(self,x0,x1,front)
		"barber", "parcels", "realty": Services.new().build(self,x0,x1,front)
		"roastery", "convenience", "clothes": Retail.new().build(self,x0,x1,front)
		_: push_error("Missing storefront for " + name_text)
	var plaque := Vector3(x0+.112,1.97,front+(.19 if shop_type=="tea" else .095))
	block(plaque,Vector3(.195,.143,.033),paint.dark)
	text_front("%03d" % (101 + roundi(x0+47.0)),plaque+Vector3(0,0,.02),.067,Color("#fff2d1")).visibility_range_end=15
	solid(x0 + 0.04, x1 - 0.02, rear, front + 0.12)
	shop_schedules.append(_active_shop)
	_active_shop = {}


func _textured_signboard(center: Vector3, width: float, height: float, depth: float, trim_key: String,
		sign_id: String, add_spots: bool = true, hours: Vector2 = Vector2.ZERO) -> void:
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
	var fill_color := Color(String(cfg.get("cove_col", "#ffe4b9")))
	if mode == "lightbox":
		register_storefront_sign(face_mat, hours, 0.88, 0.0, fill_color)
	else:
		register_storefront_sign(face_mat, hours, 0.62, 0.0, fill_color)
	var quad := QuadMesh.new()
	quad.size = Vector2(width - rim * 2.0, eff_h - rim * 2.0)
	var face_inst := primitive(quad, Vector3(adj_center.x, adj_center.y, face_z - 0.008), sign_key)
	face_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if mode != "lightbox":
		_build_dimensional_sign_layer(adj_center, width, eff_h, face_z, trim_key, sign_id, cfg, hours, fill_color)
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
		trim_key: String, sign_id: String, cfg: Dictionary, hours: Vector2, fill_color: Color) -> void:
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
		register_storefront_sign(materials[slat_key], hours, 0.62, 0.0, fill_color)
		var count := clampi(int((width - 0.18) / 0.22), 8, 22)
		for si in range(count):
			var sx := lerpf(center.x - width * 0.46, center.x + width * 0.46, float(si) / float(maxi(1, count - 1)))
			block(Vector3(sx, center.y, face_z + 0.004), Vector3(0.042, height - 0.10, 0.016), slat_key)
		face_pad = face_z + 0.014

	# Optional protruding 3D sculpted brand medallion on left side (Photo 2)
	if badge == "comb":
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
		var cap_col := Color(String(cfg.get("cap", "#f7f1e3"))).lerp(Color("#dcd3c1"), 0.16)
		var return_key := "ChanReturn_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		var cap_key := "ChanCap_%s_%d" % [sign_id, roundi(center.x * 10.0)]
		ink(return_key, return_col, 9, 0.16)
		ink(cap_key, cap_col, 8, 0.14)
		(materials[cap_key] as ShaderMaterial).set_shader_parameter("patina_strength", 0.58)
		register_storefront_sign(materials[cap_key], hours, float(cfg.get("glow", 1.35)), 0.0)
		var m_ret := TextMesh.new()
		m_ret.text = title_txt
		m_ret.font = font
		m_ret.font_size = 72
		m_ret.pixel_size = t_h / 72.0
		m_ret.depth = 0.048
		primitive(m_ret, Vector3(center.x + x_shift, title_y, face_pad + 0.024), return_key)
		var m_cap := TextMesh.new()
		m_cap.text = title_txt
		m_cap.font = font
		m_cap.font_size = 72
		m_cap.pixel_size = t_h / 72.0
		m_cap.depth = 0.016
		primitive(m_cap, Vector3(center.x + x_shift, title_y, face_pad + 0.052), cap_key)

	# Protruding 3D sub-banner lightbox (Photo 2 FORMOSA CHANG style) or flat sub-text using sharp 3D TextMesh
	if cfg.has("sub"):
		if not sign_fonts.has("small"):
			sign_fonts["small"] = Typeface.at_weight(720)
		var sub_font: Font = sign_fonts["small"]
		var sub_txt := String(cfg.sub)
		if cfg.has("sub_bg"):
			var sub_bg_col := Color(String(cfg.sub_bg))
			var sub_ink_col := Color(String(cfg.get("sub_ink", "#f4eedc"))).lerp(Color("#dcd3c1"), 0.14)
			var sub_bg_k := "SignSubBox_%s_%d" % [sign_id, roundi(center.x * 10.0)]
			var sub_ink_k := "SignSubInk_%s_%d" % [sign_id, roundi(center.x * 10.0)]
			ink(sub_bg_k, sub_bg_col, 8, 0.12)
			ink(sub_ink_k, sub_ink_col, 8, 0.12)
			(materials[sub_ink_k] as ShaderMaterial).set_shader_parameter("patina_strength", 0.52)
			register_storefront_sign(materials[sub_bg_k], hours, 0.50, 0.0, fill_color)
			register_storefront_sign(materials[sub_ink_k], hours, 1.15, 0.0)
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
			var dark_txt := Color(String(cfg.cap)).lerp(Color("#dcd3c1"), 0.18)
			var sub_flat_k := "SignSubFlat_%s_%d" % [sign_id, roundi(center.x * 10.0)]
			ink(sub_flat_k, dark_txt, 8, 0.14)
			(materials[sub_flat_k] as ShaderMaterial).set_shader_parameter("patina_strength", 0.56)
			register_storefront_sign(materials[sub_flat_k], hours, 0.75, 0.0)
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
		register_storefront_sign(materials[m_key], hours, 0.50, 0.0, fill_color)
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
	register_storefront_sign(face_mat, hours, 0.95, 0.0, Color("#ffe4b9"))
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
		for linfo in entry.lights:
			var light := linfo.light as Light3D
			if is_instance_valid(light):
				var energy := lerpf(float(linfo.get("day", 0.0)), float(linfo.energy), night_open)
				light.visible = is_open and (night_open > 0.01 or linfo.has("day"))
				light.light_energy = energy if is_open else 0.0
		var staff_name := String(entry.get("staff_name", ""))
		if entry.has("shutter"):
			entry.shutter.visible = not is_open
		if not staff_name.is_empty() and clerks_by_name.has(staff_name):
			var clerk := clerks_by_name[staff_name] as Node3D
			if is_instance_valid(clerk) and clerk != active_talker:
				clerk.visible = is_open


func _framed_glass(x0: float, x1: float, bottom: float, top: float, z: float, frame: String) -> void:
	var y := (bottom + top) * 0.5
	var height := top - bottom
	var mid := (x0 + x1) * 0.5
	var width := x1 - x0
	span(x0 + 0.04, x1 - 0.04, bottom + 0.037, top - 0.037, z - 0.023, z - 0.013, "GlazedStorefront")
	var machined := primitive(ShopAssets.part("window", "Detail_PowderCoat"), Vector3(mid, y, z - 0.009), frame)
	machined.scale = Vector3(width / 1.255, height / 1.545, 1.0)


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


func _cylinder(at: Vector3, radius: float, height: float, key: String) -> void:
	var form := CylinderMesh.new()
	form.top_radius = radius
	form.bottom_radius = radius
	form.height = height
	form.radial_segments = 12
	primitive(form, at, key)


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


func _recess_lining(left: float, right: float, top: float, front: float, deep: float, key: String) -> void:
	span(left, left + 0.10, 0.18, top, deep, front, key)
	span(right - 0.10, right, 0.18, top, deep, front, key)
	span(left, right, top - 0.08, top, deep, front, paint.soffit)
	span(left, right, 0.15, 0.189, deep, front + 0.075, paint.cement)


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


func _snow_king(at: Vector3, red: String, white: String, gold: String, size: float) -> void:
	var dark := ink("SnowMarkOutline", Color("#412523"), 5, 0.08)
	var depth := 0.054
	_disk(at + Vector3(0, -0.123 * size, -0.001), 0.169 * size, dark, depth)
	_disk(at + Vector3(0, -0.118 * size, 0.012), 0.158 * size, white, depth)
	_disk(at + Vector3(0, 0.101 * size, -0.001), 0.149 * size, dark, depth)
	_disk(at + Vector3(0, 0.104 * size, 0.013), 0.137 * size, white, depth)
	# Raised enamel trim and a warmer metallic edge on the existing sign badge.
	rounded_block(at+Vector3(0,-.004*size,.048),Vector3(.277,.037,.023)*size,.011,red)
	bar(at+Vector3(-.112,-.019,.042)*size,at+Vector3(-.169,-.176,.042)*size,.034*size,red)
	_disk(at+Vector3(-.072,-.005,.063)*size,.023*size,gold)
	for x in [-0.052, 0.048]:
		_disk(at + Vector3(x * size, 0.129 * size, 0.046), 0.018 * size, dark)
	_disk(at + Vector3(0.0, 0.095 * size, 0.046), 0.019 * size, dark)
	var smile: Array[Vector2] = [Vector2(-.054,.077), Vector2(-.037,.052), Vector2(0,.043), Vector2(.037,.052), Vector2(.054,.077)]
	for i in range(1,smile.size()):
		var a := smile[i-1]
		var b := smile[i]
		bar(at+Vector3(a.x,a.y,.038)*size,at+Vector3(b.x,b.y,.038)*size,.013*size,dark)
	block(at + Vector3(0, 0.251 * size, 0.014), Vector3(0.116, 0.054, 0.032) * size, gold)
	for x in [-0.049, 0.0, 0.049]:
		_disk(at + Vector3(x * size, 0.284 * size + (0.02 * size if x == 0.0 else 0.0), 0.016),
			0.022 * size, gold)
	bar(at + Vector3(-0.201, -0.229, 0.01) * size, at + Vector3(-0.201, 0.198, 0.01) * size,
		0.022 * size, gold)
	_disk(at + Vector3(-0.201 * size, 0.221 * size, 0.037), 0.055 * size, white)
	_disk(at + Vector3(-0.195 * size, 0.255 * size, 0.042), 0.037 * size, white)


func _disk(at: Vector3, radius: float, key: String, thickness: float = 0.020) -> void:
	var circle := CylinderMesh.new()
	circle.top_radius = radius
	circle.bottom_radius = radius
	circle.height = thickness
	circle.radial_segments = 36
	primitive(circle, at, key, Vector3(PI / 2.0, 0, 0))


func _dining_table(at: Vector3, width: float) -> void:
	ShopAssets.place(section, "table",
		Transform3D(Basis.IDENTITY.scaled(Vector3(width / 1.33, 0.96, 0.67)), at))
	for side in [-1.0, 1.0]:
		var seat := Basis(Vector3.UP, PI if side < 0.0 else 0.0).scaled_local(Vector3(0.73, 0.94, 0.69))
		ShopAssets.place(section, "chair", Transform3D(seat, at + Vector3(0.05, 0, 0.49 * side)))


func _parcel_rack(base: Vector3, width: float, steel: String, shelf: String, cardboard: Array[String],
		labels: Array[String], aisle: String) -> void:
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
		text_front(aisle + str(level + 1), tier + Vector3(-width * 0.43, -0.022, 0.254), 0.027, Color("#5b554c"))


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
