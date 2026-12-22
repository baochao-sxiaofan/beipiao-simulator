@tool
extends RefCounted
## Wallace (华莱士) fast-food chicken & burger storefront.
## All positions are in metres relative to the bay centre, street-facing edge at z = 0.
const Letters = preload("res://street/wallace_letters.gd")
const Products = preload("res://street/street_interactions.gd").PEOPLE.WallacePromoter
const Photos = preload("res://street/textures/signs/wallace_menu.png")
const Typeface = preload("res://scripts/typeface.gd")
const PHOTO := "WallacePoster"

const MENU_CARDS := [
	[0, Products.items[0][0], Products.items[0][2], "招牌"],
	[1, Products.items[1][0], Products.items[1][2], "必点"],
	[2, Products.items[2][0], Products.items[2][2], "人气"],
	[3, "香辣鸡腿堡", 12, "热卖"],
	[4, "黄金脆薯", 7, "小食"],
	[5, "炸鸡全家桶", 39, "分享"],
]

var shop
var origin: Vector3
var hours: Vector2
var bold := Typeface.at_weight(885)
var red: String
var dark_red: String
var frame: String
var steel: String
var gold_metal: String
var gold_acrylic: String
var floor_tile: String
var wall_tile: String
var wood: String
var white: String
var leds: String
var heat_lamp: String
var print_stock: String
var seat_red: String
var paper_gold: String


func build(host, left: float, right: float, front: float) -> void:
	shop = host
	origin = Vector3((left + right) * 0.5, 0.0, front)
	hours = Vector2(shop._active_shop.open_hour, shop._active_shop.close_hour)
	red = finish("Enamel", "#b52a28", 11, 0.0, 0.24)
	dark_red = finish("Burgundy", "#731b1c", 5)
	frame = finish("Graphite", "#2d2d30", 5)
	steel = finish("BrushedSteel", "#c4c6c2", 9, 0.06, 0.12)
	gold_metal = finish("GoldTrim", "#ecd496", 9, 0.0, 0.0, 0.06)
	gold_acrylic = finish("GoldAcrylic", "#f5cf74", 8, 0.0, 1.72, 0.0)
	white = finish("Quartz", "#ddd6cb", 10, 0.0, 0.06)
	floor_tile = finish("FloorTile", "#d6ccb9", 1, 0.05, 0.18)
	wall_tile = finish("WallTile", "#dfd7c9", 1, 0.06, 0.22)
	wood = finish("OakWood", "#a8764a", 5, 0.0, 0.08, 0.14)
	leds = finish("Downlights", "#fff0d6", 8, 0.12, 1.45, 0.08)
	heat_lamp = finish("HeatLamp", "#ffb652", 8, 0.28, 1.55, 0.06)
	print_stock = finish("Print", "#f6ede0", 11, 0.14, 1.15, 0.08)
	seat_red = finish("SeatFabric", "#ad2f2d", 6, 0.0, 0.0, 0.14)
	paper_gold = finish("FryGold", "#deb352", 6, 0.0, 0.0, 0.12)

	var poster_mat := ShaderMaterial.new()
	poster_mat.shader = preload("res://street/mixue_lightbox.gdshader")
	poster_mat.set_shader_parameter("artwork", Photos)
	shop.materials[PHOTO] = poster_mat
	shop.register_storefront_sign(poster_mat, hours, 1.80, 0.56)

	shop._entry_step(origin.x - 0.90, origin.x + 0.90, front, 0.252)
	marquee(right - left - 0.28)
	blade_sign()
	frontage()
	dining_area()
	counter_area()
	menu_board()
	kitchen_area()
	shutter()

	# Balanced warm interior lighting placed forward of the rear menu rail to avoid glare.
	for x in [-1.45, 1.45]:
		var dining_light: OmniLight3D = shop.add_omni_light(origin + Vector3(x, 2.34, -1.62), Color("#fff0d4"), 0.0, 3.85)
		dining_light.omni_attenuation = 1.12
		shop._active_shop.lights.append({"light": dining_light, "energy": 0.98, "day": 0.34})
	var counter_light: OmniLight3D = shop.add_omni_light(origin + Vector3(0.0, 2.28, -3.15), Color("#ffe9c4"), 0.0, 2.95)
	counter_light.omni_attenuation = 1.20
	shop._active_shop.lights.append({"light": counter_light, "energy": 0.62, "day": 0.22})
	var wash: SpotLight3D = shop.storefront_wash(shop.section, origin + Vector3(0.0, 2.53, 0.32),
		Vector3(0.0, -1.0, 0.42), Color("#ffe0b8"), 4.35)
	shop._active_shop.lights.append({"light": wash, "energy": 1.58})


func finish(key: String, tint: String, surface: int, day := 0.0, night := 0.0, patina := 0.10) -> String:
	var id: String = shop.ink("Wallace" + key, Color(tint), surface, 0.04)
	var mat: ShaderMaterial = shop.materials[id]
	mat.set_shader_parameter("patina_strength", patina)
	if patina == 0.0:
		mat.set_shader_parameter("use_detail_texture", false)
	if night > 0.0 or day > 0.0:
		shop.register_storefront_sign(mat, hours, night, day)
	return id


func box(x: float, y: float, z: float, w: float, h: float, d: float, key: String, r := 0.0,
		basis: Basis = Basis.IDENTITY) -> void:
	var pos := origin + Vector3(x, y, z)
	if r > 0.0:
		shop.rounded_block(pos, Vector3(w, h, d), r, key, basis)
	else:
		shop.block(pos, Vector3(w, h, d), key, basis)


func rod(a: Vector3, b: Vector3, diameter: float, key: String) -> void:
	shop.tube(origin + a, origin + b, diameter, key)


func caption(copy: String, x: float, y: float, z: float, size: float, ink := "#f2e8d8",
		lit_face := false, yaw := 0.0) -> void:
	var label: Label3D = shop.text_front(copy, origin + Vector3(x, y, z), size, Color(ink), yaw, bold)
	label.visibility_range_end = 26.0 if size > 0.09 else 14.0
	if lit_face:
		label.shaded = false
	else:
		shop.lightbox_lettering(print_stock, label)


func marquee(w: float) -> void:
	# Powder-coated crimson aluminum composite fascia with crisp recessed seams,
	# champagne-gold trim rails, brushed steel rain flashing, and multi-material 3D channel letters.
	var panel := finish("CrimsonPanel", "#ad3431", 11, 0.0, 0.27, 0.0)
	var opal := finish("OpalAcrylic", "#c8c8c6", 8, 0.0, 1.68, 0.0)
	var cream_opal := finish("CreamOpal", "#cac9c5", 8, 0.0, 1.58, 0.0)
	var red_acrylic := finish("RedAcrylic", "#d4262a", 8, 0.0, 0.68, 0.0)
	var champagne := finish("ChampagneReturn", "#dfd5c3", 9, 0.0, 0.0, 0.0)
	var gold_ret := finish("GoldReturn", "#c29c52", 9, 0.0, 0.0, 0.0)

	# Outer cabinet & flush fascia panel
	box(0.0, 3.09, 0.083, w, 1.062, 0.18, dark_red, 0.013)
	box(0.0, 3.095, 0.174, w - 0.028, 1.036, 0.036, panel, 0.009)
	# Top brushed aluminum flashing drip cap + standing seams
	box(0.0, 3.635, 0.093, w + 0.04, 0.024, 0.268, steel)
	for i in range(-2, 3):
		box(i * w / 5.0, 3.638, 0.097, 0.014, 0.028, 0.252, steel)
	# Vertical ACP panel joints + slim champagne-gold architectural accent rails
	for x in [-2.12, 2.12]:
		box(x, 3.095, 0.193, 0.005, 1.016, 0.003, dark_red)
	box(0.0, 3.575, 0.195, w - 0.16, 0.014, 0.008, gold_metal)
	box(0.0, 2.615, 0.195, w - 0.16, 0.018, 0.010, gold_metal)

	# Sculpted 3D "W" emblem plaque on the left
	var emblem_mesh := Letters.build_emblem(0.68)
	emblem_mesh.surface_set_material(0, shop.materials[cream_opal])
	emblem_mesh.surface_set_material(1, shop.materials[gold_metal])
	emblem_mesh.surface_set_material(2, shop.materials[red_acrylic])
	var emblem := MeshInstance3D.new()
	emblem.mesh = emblem_mesh
	emblem.name = "WallaceEmblem"
	emblem.position = origin + Vector3(-1.42, 3.10, 0.192)
	shop.section.add_child(emblem)

	# Sculpted 3D "华莱士" channel letters (opal acrylic blister cap + brushed champagne bezel/return)
	var title_mesh := Letters.build_title()
	title_mesh.surface_set_material(0, shop.materials[opal])
	title_mesh.surface_set_material(1, shop.materials[champagne])
	var title_node := MeshInstance3D.new()
	title_node.mesh = title_mesh
	title_node.name = "WallaceChannelLetters"
	title_node.position = origin + Vector3(0.42, 3.225, 0.192)
	shop.section.add_child(title_node)

	# 3D extruded gold "WALLACE" wordmark below the hero characters
	var word_mesh := Letters.build_wordmark()
	word_mesh.surface_set_material(0, shop.materials[gold_acrylic])
	word_mesh.surface_set_material(1, shop.materials[gold_ret])
	var word_node := MeshInstance3D.new()
	word_node.mesh = word_mesh
	word_node.name = "WallaceWordmark"
	word_node.position = origin + Vector3(-0.10, 2.764, 0.192)
	shop.section.add_child(word_node)

	# Centered gold separator dot + crisp 3D extruded "全鸡汉堡" subtitle aligned symmetrically
	box(0.555, 2.764, 0.205, 0.032, 0.032, 0.024, gold_acrylic, 0.009)
	var sub_ret := TextMesh.new()
	sub_ret.text = "全鸡汉堡"
	sub_ret.font = bold
	sub_ret.font_size = 72
	sub_ret.pixel_size = 0.162 / 72.0
	sub_ret.depth = 0.020
	sub_ret.curve_step = 0.5
	var sub_ret_node: MeshInstance3D = shop.primitive(sub_ret, origin + Vector3(1.03, 2.762, 0.202), gold_ret)
	sub_ret_node.name = "Letters_WallaceSubReturn"
	var sub_cap := TextMesh.new()
	sub_cap.text = "全鸡汉堡"
	sub_cap.font = bold
	sub_cap.font_size = 72
	sub_cap.pixel_size = 0.159 / 72.0
	sub_cap.depth = 0.008
	sub_cap.curve_step = 0.5
	var sub_cap_node: MeshInstance3D = shop.primitive(sub_cap, origin + Vector3(1.03, 2.762, 0.215), gold_acrylic)
	sub_cap_node.name = "Letters_WallaceSubCap"

	# Dark aluminum soffit with 7 recessed brushed-steel downlights + continuous warm wash strip
	box(0.0, 2.526, 0.0, w - 0.08, 0.075, 0.406, frame)
	for i in 7:
		var x := (i - 3.0) * 0.84
		rod(Vector3(x, 2.485, 0.107), Vector3(x, 2.503, 0.107), 0.118, steel)
		rod(Vector3(x, 2.481, 0.107), Vector3(x, 2.485, 0.107), 0.088, leds)
	box(0.0, 2.50, 0.204, w - 0.20, 0.015, 0.009, leds)


func blade_sign() -> void:
	# Sleek double-sided protruding backlit W-crest blade sign on the right fascia edge.
	var bx := 3.12
	var by := 3.10
	var bz := 0.56
	for y in [by - 0.28, by + 0.28]:
		box(bx, y, 0.24, 0.042, 0.042, 0.34, frame)
		box(bx, y, 0.09, 0.085, 0.085, 0.025, steel)
	box(bx, by, bz, 0.115, 0.84, 0.54, dark_red, 0.018)
	box(bx, by, bz, 0.125, 0.78, 0.48, "WallaceCreamOpal", 0.012)
	for side: float in [-1.0, 1.0]:
		var sx := bx + side * 0.068
		var yaw := PI * 0.5 if side > 0.0 else -PI * 0.5
		box(sx, by + 0.18, bz, 0.008, 0.28, 0.30, red, 0.004)
		caption("W", sx + side * 0.008, by + 0.18, bz, 0.22, "#f6ecdc", false, yaw)
		caption("华莱士", sx + side * 0.008, by - 0.10, bz, 0.105, "#a62222", false, yaw)
		caption("全鸡汉堡", sx + side * 0.008, by - 0.25, bz, 0.062, "#6c2420", false, yaw)


func frontage() -> void:
	# Red aluminum side piers + brushed steel kickplates + interior shell
	for side in [-1.0, 1.0]:
		box(2.87 * side, 1.32, 0.004, 0.44, 2.36, 0.285, red, 0.014)
		box(2.87 * side, 0.228, 0.012, 0.452, 0.16, 0.298, steel)
		box(2.625 * side, 1.365, 0.042, 0.062, 2.265, 0.205, frame)
		box(2.586 * side, 1.365, 0.118, 0.018, 2.25, 0.034, steel)
		for y in [0.76, 1.95]:
			box(2.87 * side, y, 0.148, 0.436, 0.008, 0.005, dark_red)
		# Interior side walls: lower oak wood wainscot + red dado + warm ceramic tiles
		box(3.06 * side, 0.68, -2.55, 0.085, 0.96, 4.94, wood)
		box(3.03 * side, 1.18, -2.55, 0.045, 0.065, 4.94, red)
		box(3.06 * side, 1.88, -2.55, 0.085, 1.36, 4.94, wall_tile)

	# Floor, ceiling, and rear kitchen wall
	box(0.0, 0.202, -2.47, 6.12, 0.056, 5.10, floor_tile)
	box(0.0, 2.59, -2.58, 6.18, 0.09, 5.10, white)
	box(0.0, 1.40, -5.02, 6.12, 2.40, 0.084, wall_tile)
	# Warm recessed ceiling LED light panels
	for z in [-1.45, -3.20]:
		for x in [-1.65, 0.0, 1.65]:
			box(x, 2.532, z, 1.15, 0.032, 0.22, leds)

	# Central double glass entrance portal (x = -0.80 .. +0.80)
	for x in [-0.81, 0.81]:
		box(x, 1.365, -0.01, 0.068, 2.255, 0.11, frame)
	box(0.0, 2.456, 0.004, 1.68, 0.062, 0.10, frame)
	box(0.0, 2.215, 0.004, 1.56, 0.052, 0.095, frame)
	# Backlit transom sign above entrance doors
	box(0.0, 2.336, 0.008, 1.53, 0.195, 0.038, red)
	box(0.0, 2.244, 0.028, 1.48, 0.009, 0.006, gold_metal)
	caption("营业时间  " + Products.hours_text, 0.0, 2.338, 0.032, 0.084, "#f4ead8")

	# Open double glass doors swung inward to reveal the warm counter and menu
	_door_leaf(-0.77, 0.74, 0.90)
	_door_leaf(0.77, -0.74, -0.90)

	# Recessed crimson vestibule welcome mat (cleanly inside the shutter line)
	box(0.0, 0.233, -0.34, 1.38, 0.012, 0.64, frame)
	box(0.0, 0.240, -0.34, 1.33, 0.008, 0.59, seat_red)
	for z in [-0.60, -0.08]:
		box(0.0, 0.245, z, 1.26, 0.003, 0.012, gold_metal)
	var welcome: Label3D = shop.text_front("欢 迎 光 临", origin + Vector3(0.0, 0.246, -0.34), 0.145, Color("#f7ddb0"), 0.0, bold)
	welcome.rotation.x = -PI * 0.5
	welcome.visibility_range_end = 18.0

	# Left and right wide unobstructed plate-glass storefront windows
	for bay: Vector2 in [Vector2(-2.60, -0.84), Vector2(0.84, 2.60)]:
		var cx := (bay.x + bay.y) * 0.5
		var bw := bay.y - bay.x
		box(cx, 1.35, -0.02, bw, 2.18, 0.010, "GlazedStorefront")
		for y in [0.275, 2.215, 2.456]:
			box(cx, y, 0.004, bw, 0.060, 0.094, frame)
		box(cx, 0.98, 0.006, bw - 0.02, 0.056, 0.022, red)
		caption("W A L L A C E  ·  脆 鸡 汉 堡", cx, 0.98, 0.021, 0.042, "#f3e5cf")

	# Suspended backlit window food posters (hanging cleanly inside wide plate glass)
	_hanging_window_poster(-1.72, 1.50, -0.14, 0.80, 1, MENU_CARDS[1][1], MENU_CARDS[1][2])
	_hanging_window_poster(1.80, 1.54, -0.14, 0.78, 0, "脆皮鸡肉卷餐", MENU_CARDS[0][2])

	# Slim backlit pillar lightboxes on the left & right red piers
	for x in [-2.87, 2.87]:
		box(x, 1.35, 0.168, 0.315, 0.64, 0.044, frame, 0.015)
		box(x, 1.35, 0.193, 0.286, 0.608, 0.013, print_stock)
		caption("华莱士", x, 1.595, 0.205, 0.064, "#c52225")
		picture(3 if x < 0.0 else 5, x, 1.38, 0.204, 0.274, 0.295)
		caption("人气汉堡" if x < 0.0 else "外卖自提", x, 1.14, 0.205, 0.060, "#b01e22")


func _door_leaf(hinge_x: float, width: float, angle: float) -> void:
	var turn := Basis(Vector3.UP, angle)
	var mid := width * 0.5
	var hinge := Vector3(hinge_x, 0.258, -0.022)
	var glass_pos := hinge + turn * Vector3(mid, 0.98, -0.008)
	box(glass_pos.x, glass_pos.y, glass_pos.z, absf(width) - 0.05, 1.84, 0.010, "GlazedStorefront", 0.0, turn)
	for lx in [0.0, width]:
		var p := hinge + turn * Vector3(lx, 0.98, 0.0)
		box(p.x, p.y, p.z, 0.052, 1.94, 0.076, frame, 0.0, turn)
	for ly in [0.038, 0.24, 1.93]:
		var p := hinge + turn * Vector3(mid, ly, 0.0)
		box(p.x, p.y, p.z, absf(width), 0.052, 0.076, frame, 0.0, turn)
	var kick := hinge + turn * Vector3(mid, 0.14, 0.008)
	box(kick.x, kick.y, kick.z, absf(width) - 0.04, 0.18, 0.058, steel, 0.0, turn)
	var band := hinge + turn * Vector3(mid, 0.72, 0.010)
	box(band.x, band.y, band.z, absf(width) - 0.05, 0.054, 0.016, red, 0.0, turn)
	# Brushed steel pull handle
	var hx := width * 0.82
	var h_bot := hinge + turn * Vector3(hx, 0.68, 0.052)
	var h_top := hinge + turn * Vector3(hx, 1.24, 0.052)
	rod(h_bot, h_top, 0.024, steel)
	for hy in [0.74, 1.18]:
		rod(hinge + turn * Vector3(hx, hy, -0.03), hinge + turn * Vector3(hx, hy, 0.052), 0.016, steel)


func _hanging_window_poster(x: float, y: float, z: float, w: float, index: int, title: String, price: int) -> void:
	var h := w * 1.28
	# Twin thin steel suspension cables to soffit
	for dx in [-w * 0.38, w * 0.38]:
		rod(Vector3(x + dx, y + h * 0.5, z), Vector3(x + dx, 2.52, z), 0.008, steel)
	box(x, y, z, w + 0.032, h + 0.032, 0.034, frame, 0.010)
	box(x, y, z + 0.019, w, h, 0.010, print_stock)
	picture(index, x, y - w * 0.135, z + 0.027, w, w)
	box(x, y + w * 0.495, z + 0.028, w, w * 0.285, 0.008, red)
	box(x, y + w * 0.354, z + 0.031, w, 0.012, 0.006, gold_metal)
	caption(title, x - w * 0.14, y + w * 0.505, z + 0.036, w * 0.090, "#f8efe2")
	caption("¥%d" % price, x + w * 0.345, y + w * 0.508, z + 0.036, w * 0.148, "#ffe08c")


func picture(index: int, x: float, y: float, z: float, w: float, h: float) -> void:
	var base := Vector2(index % 3, floori(index / 3.0))
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for uv in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN]:
		var mapped: Vector2 = (uv - Vector2(0.5, 0.5)) * Vector2(minf(1.0, w / h), minf(1.0, h / w))
		mesh.set_uv((base + mapped * 0.975 + Vector2(0.5, 0.5)) / Vector2(3.0, 2.0))
		mesh.set_normal(Vector3.BACK)
		mesh.add_vertex(Vector3((uv.x - 0.5) * w, (0.5 - uv.y) * h, 0.0))
	var inst: MeshInstance3D = shop.primitive(mesh.commit(), origin + Vector3(x, y, z), PHOTO)
	inst.name = "WallacePoster%d" % index
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func dining_area() -> void:
	# Left & right warm fast-food dining booths visible through storefront glass
	for side: float in [-1.0, 1.0]:
		var tx := 1.84 * side
		var tz := -1.58
		# Pedestal dining table with warm oak top
		box(tx, 0.25, tz, 0.44, 0.035, 0.44, frame, 0.010)
		rod(Vector3(tx, 0.26, tz), Vector3(tx, 0.94, tz), 0.068, frame)
		box(tx, 0.955, tz, 0.82, 0.044, 0.72, wood, 0.012)
		# Fast-food serving tray with burger, fries carton & cola cup
		box(tx, 0.985, tz, 0.38, 0.014, 0.27, frame, 0.006)
		box(tx - 0.09, 1.03, tz + 0.02, 0.11, 0.072, 0.11, paper_gold, 0.018)
		box(tx + 0.06, 1.045, tz - 0.02, 0.085, 0.105, 0.042, red, 0.006)
		box(tx + 0.06, 1.11, tz - 0.02, 0.072, 0.045, 0.032, paper_gold)
		_cola_cup(tx + 0.13, 0.992, tz + 0.06)
		# Two crimson fast-food chairs facing the table
		for cz: float in [tz - 0.50, tz + 0.50]:
			var face_dir := 1.0 if cz < tz else -1.0
			for lx in [-0.17, 0.17]:
				for lz in [-0.16, 0.16]:
					rod(Vector3(tx + lx, 0.23, cz + lz), Vector3(tx + lx, 0.65, cz + lz), 0.022, frame)
			box(tx, 0.66, cz, 0.40, 0.045, 0.38, seat_red, 0.010)
			box(tx, 0.90, cz - face_dir * 0.17, 0.40, 0.34, 0.042, seat_red, 0.010)


func counter_area() -> void:
	# Main fast-food service counter at z = -3.05 (clearly visible through the open double doors)
	var cw := 4.86
	box(0.0, 0.64, -3.14, cw, 0.80, 0.64, frame)
	box(0.0, 0.28, -2.81, cw, 0.12, 0.045, steel)
	box(0.0, 0.68, -2.82, cw, 0.68, 0.042, wood)
	# Vertical warm oak slats across counter front
	for i in 68:
		box(-2.36 + i * 0.070, 0.68, -2.792, 0.032, 0.66, 0.018, wood)
	# Quartz countertop + under-counter warm LED strip
	box(0.0, 1.055, -3.08, cw + 0.08, 0.056, 0.78, white, 0.012)
	box(0.0, 1.018, -2.76, cw - 0.06, 0.016, 0.034, leds)
	# Central crimson brand plaque on counter front
	box(0.0, 0.68, -2.768, 1.92, 0.42, 0.058, red, 0.020)
	box(0.0, 0.87, -2.736, 1.84, 0.010, 0.006, gold_metal)
	box(0.0, 0.49, -2.736, 1.84, 0.010, 0.006, gold_metal)
	caption("华 莱 士", 0.0, 0.74, -2.732, 0.22, "#f7eee0")
	caption("W A L L A C E   ·   点 餐 取 餐", 0.0, 0.56, -2.732, 0.062, "#f3d591")

	# Two sleek POS cash registers with customer order screens
	for rx in [-0.72, 0.76]:
		box(rx, 1.125, -3.05, 0.34, 0.085, 0.28, frame, 0.010)
		rod(Vector3(rx, 1.16, -3.09), Vector3(rx, 1.32, -3.11), 0.040, frame)
		box(rx, 1.34, -3.08, 0.32, 0.22, 0.038, frame, 0.008)
		box(rx, 1.41, -3.058, 0.28, 0.046, 0.008, red)
		box(rx, 1.315, -3.058, 0.28, 0.125, 0.008, print_stock)

	# Center countertop mini promo standee (香辣鸡块小食 ¥10)
	box(0.02, 1.095, -2.92, 0.34, 0.022, 0.17, frame)
	box(0.02, 1.29, -2.88, 0.31, 0.38, 0.028, frame, 0.008)
	box(0.02, 1.29, -2.864, 0.29, 0.36, 0.008, print_stock)
	picture(2, 0.02, 1.255, -2.856, 0.28, 0.26)
	box(0.02, 1.43, -2.855, 0.28, 0.085, 0.006, red)
	caption("香辣鸡块 ¥10", 0.02, 1.43, -2.848, 0.040, "#f7eedd")

	# Pickup tray on left with red-and-white Wallace chicken bucket & cola cup
	box(-1.58, 1.095, -2.95, 0.52, 0.024, 0.34, steel, 0.008)
	_chicken_bucket(-1.66, 1.107, -2.95)
	_cola_cup(-1.43, 1.107, -2.93)

	# Pickup display bolted to the pass beside the right-hand till.
	box(1.844, 1.499, -3.343, .038, .841, .028, steel)
	box(1.844, 1.621, -3.294, .859, .421, .072, frame, .012)
	box(1.844, 1.621, -3.25, .812, .377, .02, dark_red)
	caption("取 餐 号", 1.844, 1.726, -3.236, .092)
	caption("062    065", 1.844, 1.551, -3.236, .141, "#ffdc76")

	# Napkin dispenser & straw caddy on right
	box(1.56, 1.14, -2.94, 0.24, 0.11, 0.16, red, 0.008)
	box(1.56, 1.20, -2.94, 0.22, 0.016, 0.14, white)
	box(1.82, 1.17, -2.95, 0.13, 0.17, 0.13, red, 0.008)
	for i in 8:
		var sx := 1.78 + (i % 4) * 0.025
		var sz := -2.97 + floori(i / 4.0) * 0.036
		rod(Vector3(sx, 1.24, sz), Vector3(sx + sin(float(i)) * 0.015, 1.38, sz), 0.010, white)


func menu_board() -> void:
	# 6 overhead backlit fast-food menu lightboxes cleanly suspended behind the counter
	box(0.0, 2.45, -3.74, 4.30, 0.068, 0.095, steel)
	for i in MENU_CARDS.size():
		var card: Array = MENU_CARDS[i]
		var x := (i - 2.5) * 0.675
		box(x, 2.16, -3.72, 0.655, 0.525, 0.068, frame, 0.012)
		box(x, 2.16, -3.681, 0.632, 0.498, 0.016, print_stock)
		picture(int(card[0]), x - 0.092, 2.21, -3.668, 0.435, 0.388)
		box(x + 0.222, 2.21, -3.670, 0.175, 0.386, 0.009, red)
		caption(String(card[3]), x + 0.222, 2.33, -3.660, 0.052, "#ffe194")
		caption(str(card[2]), x + 0.222, 2.195, -3.660, 0.122, "#f8f0e4")
		caption("元", x + 0.222, 2.075, -3.660, 0.052, "#f8f0e4")
		caption(String(card[1]), x, 1.965, -3.666, 0.066, "#4d1715")
		box(x, 2.47, -3.74, 0.038, 0.15, 0.042, frame)


func kitchen_area() -> void:
	# Back stainless prep bench & backsplash
	box(0.0, 0.63, -4.55, 5.20, 0.80, 0.74, steel)
	box(0.0, 1.055, -4.53, 5.28, 0.048, 0.82, steel)
	box(0.0, 1.15, -4.90, 5.28, 0.18, 0.06, steel)

	# Stainless overhead exhaust hood with warm kitchen work light
	box(-0.55, 2.26, -4.58, 3.10, 0.36, 0.78, steel, 0.016)
	box(-0.55, 2.065, -4.42, 2.86, 0.024, 0.12, leds)

	# Central open-front heated burger & fried chicken warming chute (保温滑道)
	box(0.0, 1.38, -4.64, 1.56, 0.58, 0.06, steel)
	box(0.0, 1.66, -4.40, 1.58, 0.065, 0.56, steel, 0.014)
	for sx in [-0.76, 0.76]:
		box(sx, 1.38, -4.40, 0.045, 0.56, 0.54, steel)
	box(0.0, 1.615, -4.34, 1.44, 0.035, 0.16, heat_lamp)
	box(0.0, 1.12, -4.38, 1.48, 0.045, 0.48, frame)
	for i in 5:
		var bx := -0.56 + i * 0.28
		box(bx, 1.21, -4.32, 0.19, 0.115, 0.24, paper_gold, 0.014)
		box(bx, 1.23, -4.19, 0.16, 0.048, 0.02, red)

	# Left open-front fry warming station & stacked Wallace chicken buckets
	box(-1.62, 1.36, -4.66, 0.96, 0.54, 0.06, steel)
	box(-1.62, 1.62, -4.44, 0.98, 0.055, 0.50, steel, 0.012)
	box(-1.62, 1.58, -4.36, 0.86, 0.032, 0.14, heat_lamp)
	box(-1.62, 1.14, -4.42, 0.84, 0.09, 0.36, paper_gold, 0.012)
	for i in 4:
		_chicken_bucket(-2.30 + (i % 2) * 0.22, 1.08 + floori(i / 2.0) * 0.19, -4.44)

	# Right multi-valve soda fountain machine
	box(1.75, 1.52, -4.44, 0.82, 0.88, 0.56, frame, 0.018)
	box(1.75, 1.76, -4.15, 0.74, 0.32, 0.035, red, 0.008)
	caption("ICE COLA", 1.75, 1.76, -4.128, 0.082, "#f8efe2")
	box(1.75, 1.12, -4.22, 0.74, 0.055, 0.28, steel)
	for i in 4:
		var vx := 1.48 + i * 0.18
		rod(Vector3(vx, 1.38, -4.20), Vector3(vx, 1.52, -4.20), 0.036, steel)


func _chicken_bucket(x: float, y: float, z: float) -> void:
	var form := CylinderMesh.new()
	form.top_radius = 0.088
	form.bottom_radius = 0.068
	form.height = 0.175
	form.radial_segments = 20
	shop.mesh_batch(form, "WallaceBucket", origin + Vector3(x, y + 0.088, z), white)
	rod(Vector3(x, y + 0.075, z), Vector3(x, y + 0.155, z), 0.170, red)
	rod(Vector3(x, y + 0.165, z), Vector3(x, y + 0.205, z), 0.155, paper_gold)


func _cola_cup(x: float, y: float, z: float) -> void:
	var form := CylinderMesh.new()
	form.top_radius = 0.048
	form.bottom_radius = 0.035
	form.height = 0.145
	form.radial_segments = 18
	shop.mesh_batch(form, "WallaceCup", origin + Vector3(x, y + 0.073, z), red)
	rod(Vector3(x, y + 0.145, z), Vector3(x, y + 0.155, z), 0.104, white)
	rod(Vector3(x, y + 0.152, z), Vector3(x + 0.015, y + 0.215, z), 0.008, white)


func shutter() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(5.26, 0.067, 0.044)
	var rows := MultiMesh.new()
	rows.mesh = mesh
	rows.transform_format = MultiMesh.TRANSFORM_3D
	rows.instance_count = 33
	for i in rows.instance_count:
		rows.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, 0.14), Vector3(0.0, 0.274 + 0.068 * i, 0.156)))
	var screen := MultiMeshInstance3D.new()
	screen.name = "WallaceShutter"
	screen.position = origin
	screen.multimesh = rows
	screen.material_override = shop.materials[steel]
	screen.visible = false
	shop.section.add_child(screen)
	shop._active_shop.shutter = screen
