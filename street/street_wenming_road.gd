@tool
extends "res://street/street_shop_models.gd"

const Layout = preload("res://street/street_layout.gd")
const Interactions = preload("res://street/street_interactions.gd")
const Glazing = preload("res://street/shop_glazing.gdshader")

const F1_TOP := 3.60
const F2_TOP := 6.72
const ROOF_TOP := 7.20
const BAY_W := Layout.WENMING_BAY_WIDTH
const ROW_X0 := Layout.WENMING_ROW_START
const ROW_X1 := Layout.WENMING_ROW_END
const SHOP_REAR := Layout.WENMING_SHOP_REAR
const SHOP_FRONT := Layout.WENMING_SHOP_FRONT

var wm: Dictionary = {}
var dynamic_root: Node3D
var shops: Dictionary = {}


func _ready() -> void:
	random.seed = 48219
	dynamic_root = Node3D.new()
	dynamic_root.name = "WenmingDynamicRig"
	add_child(dynamic_root)
	paint = {
		"tile": ink("WmIvoryTile", Color("#c6bdb0"), 1, 0.22),
		"cream": ink("WmCreamRender", Color("#c7bba7"), 0, 0.22),
		"cement": ink("WmConcrete", Color("#918c81"), 0, 0.25),
		"base": ink("WmStoneSkirting", Color("#7b756b"), 1, 0.20),
		"soffit": ink("WmShade", Color("#6a665d"), 0, 0.16),
		"roof": ink("WmRoof", Color("#8d867a"), 3, 0.26),
		"dark": ink("WmRecess", Color("#3b3e3b"), 0, 0.25),
		"frame": ink("WmWindowFrames", Color("#8a867b"), 5, 0.14),
		"aluminum": ink("WmExtrudedAluminum", Color("#939694"), 9, 0.18),
		"shutter": ink("WmShutterAluminum", Color("#aeb0ac"), 9),
		"gasket": ink("WmGlazingGasket", Color("#3b3d3c"), 11),
		"threshold": ink("WmGraniteThreshold", Color("#a9a297"), 10, 0.20),
		"riser": ink("WmGraniteRiser", Color("#7a756c"), 10, 0.22),
		"light": ink("WmLightTrim", Color("#d2cbb9"), 0, 0.18),
		"iron": ink("WmIronwork", Color("#4e524e"), 5, 0.20),
		"glass": ink("WmWindowGlass", Color("#596866"), 4, 0.18),
		"stair": ink("WmStairGlass", Color("#778782"), 4, 0.18),
		"interior": ink("WmShopInterior", Color("#4f4b43"), 0, 0.16),
		"wood": ink("WmWood", Color("#916d4f"), 5, 0.24),
		"silver": ink("WmSilver", Color("#a9a79d"), 5, 0.20),
		"brick": ink("WmBrick", Color("#8e6c5a"), 1, 0.24),
		"bulb": ink("WmWarmBulb", Color("#ebd4a6"), 0, 0.10),
	}
	var pane := ShaderMaterial.new()
	pane.shader = Glazing
	pane.render_priority = 2
	materials["GlazedStorefront"] = pane

	wm = {
		"road": ink("WmAsphalt", Color("#5e6160"), 3, 0.24),
		"paving": ink("WmSidewalkPavers", Color("#a49c91"), 2, 0.22),
		"promenade": ink("WmRiverPromenade", Color("#9b9489"), 10, 0.24),
		"curb": ink("WmStoneCurb", Color("#aaa499"), 10, 0.20),
		"yellow": ink("WmLineYellow", Color("#c9ad6a"), 0, 0.20),
		"white": ink("WmLineWhite", Color("#d9d1bc"), 0, 0.22),
		"water": ink("WmCanalWater", Color("#547272"), 8, 0.14),
		"water_ripple": ink("WmCanalRipple", Color("#749290"), 8, 0.10),
		"riverbed": ink("WmRiverbed", Color("#374645"), 3, 0.30),
		"stone_wall": ink("WmEmbankmentStone", Color("#8d877b"), 10, 0.28),
		"railing": ink("WmCarvedRailing", Color("#aba59a"), 10, 0.20),
		"eave_tile": ink("WmGreyEaveTile", Color("#65686a"), 10, 0.22),
		"hotpot_sign": ink("WmHotpotSign", Color("#6a4f3d"), 5, 0.22),
		"hotpot_stone": ink("WmHotpotArchStone", Color("#6e6961"), 10, 0.28),
		"hotpot_wood": ink("WmHotpotTimber", Color("#4c2915"), 5, 0.24),
		"hp_timber_warm": ink("WmHpTimberWarm", Color("#a4632b"), 5, 0.24),
		"hp_timber_gold": ink("WmHpTimberGold", Color("#df9e43"), 4, 0.18),
		"hp_lacquer_red": ink("WmHpLacquerRed", Color("#9a241b"), 4, 0.22),
		"hp_roof_tile": ink("WmHpRoofTile", Color("#3f454b"), 8, 0.26),
		"hp_lantern_amber": ink("WmHpLanternAmber", Color("#efaa38"), 0, 0.16),
		"hp_lantern_red": ink("WmHpLanternRed", Color("#cf1e14"), 0, 0.16),
		"hp_broth_red": ink("WmHpBrothRed", Color("#cc2a12"), 0, 0.10),
		"hp_broth_white": ink("WmHpBrothWhite", Color("#efe4ca"), 0, 0.12),
		"hp_meat_marble": ink("WmHpMeatMarble", Color("#cc605b"), 0, 0.20),
		"hp_lettuce_green": ink("WmHpLettuceGreen", Color("#589b3e"), 0, 0.24),
		"hp_pot_copper": ink("WmHpPotCopper", Color("#ca9758"), 0, 0.16),
		"hp_ceramic": ink("WmHpCeramic", Color("#efeae0"), 0, 0.14),
		"hp_celadon": ink("WmHpCeladon", Color("#87a490"), 0, 0.16),
		"hp_wood_dark": ink("WmHpWoodDark", Color("#61391e"), 5, 0.22),
		"hp_condiment_oak": ink("WmHpCondimentOak", Color("#c4a47c"), 5, 0.20),
		"hp_condiment_steel": ink("WmHpCondimentSteel", Color("#afb6bc"), 9, 0.18),
		"warm_glow": ink("WmWarmInteriorGlow", Color("#dfba7f"), 0, 0.10),
		"cool_glow": ink("WmCoolFluorescent", Color("#dce8ec"), 0, 0.08),
		"flower_sign": ink("WmFlowerSage", Color("#809583"), 8, 0.20),
		"bakery_sign": ink("WmBakeryBeige", Color("#b89f7d"), 8, 0.20),
		"hunan_stone": ink("WmHunanSlate", Color("#474a4d"), 10, 0.24),
		"hunan_wood": ink("WmHunanTimber", Color("#5c4435"), 5, 0.24),
		"vivo_blue": ink("WmVivoBlue", Color("#1172cc"), 0, 0.14),
		"oppo_green": ink("WmOppoGreen", Color("#0b8c49"), 0, 0.14),
		"vivo_pillar_blue": ink("WmVivoPillarBlue", Color("#115bb0"), 0, 0.18),
		"vivo_groove_blue": ink("WmVivoGrooveBlue", Color("#0a3c78"), 0, 0.24),
		"oppo_pillar_green": ink("WmOppoPillarGreen", Color("#0d8147"), 0, 0.18),
		"oppo_seam_green": ink("WmOppoSeamGreen", Color("#086333"), 0, 0.24),
		"phone_logo_lit": ink("WmPhoneLogoLit", Color("#f8fbff"), 0, 0.10),
		"phone_led_casing": ink("WmPhoneLedCasing", Color("#17191d"), 0, 0.22),
		"phone_led_screen": ink("WmPhoneLedScreen", Color("#0a0c10"), 0, 0.28),
		"phone_poster_light": ink("WmPhonePosterLight", Color("#e8f1fc"), 0, 0.10),
		"phone_acp_grey": ink("WmPhoneAcpGrey", Color("#8a9199"), 0, 0.20),
		"phone_mat_red": ink("WmPhoneMatRed", Color("#9a2b2a"), 12, 0.42),
		"phone_white": ink("WmPhoneWhite", Color("#dbd7cd"), 0, 0.14),
		"stock_rack": ink("WmStockRackSteel", Color("#7d8284"), 9, 0.20),
		"cardboard": ink("WmStockCarton", Color("#a98d68"), 11, 0.22),
		"coffee_sign": ink("WmCoffeeCream", Color("#b9a180"), 8, 0.20),
		"coffee_trim": ink("WmCoffeeEspresso", Color("#564134"), 5, 0.22),
		"diner_wood": ink("WmDinerCedar", Color("#b47e4e"), 5, 0.24),
		"diner_pine": ink("WmDinerPine", Color("#d4a674"), 5, 0.22),
		"diner_dark": ink("WmDinerDarkTrim", Color("#423328"), 0, 0.20),
		"diner_slat": ink("WmDinerSlat", Color("#e4b784"), 5, 0.22),
		"diner_noren": ink("WmDinerNoren", Color("#e3c9a2"), 6, 0.22),
		"diner_poster_red": ink("WmDinerPosterRed", Color("#c42519"), 0, 0.14),
		"diner_lantern_red": ink("WmDinerLanternRed", Color("#e83310"), 0, 0.14),
		"diner_lantern_amber": ink("WmDinerLanternAmber", Color("#ff8d1a"), 0, 0.12),
		"lantern": ink("WmLanternGlow", Color("#e8c179"), 8, 0.10),
		"foliage_a": ink("WmFoliageA", Color("#54664a"), 12, 0.26),
		"foliage_b": ink("WmFoliageB", Color("#627255"), 12, 0.26),
		"bark": ink("WmTreeBark", Color("#787061"), 16, 0.38),
		"petal_rose": ink("WmFlowerRose", Color("#a94646"), 6, 0.22),
		"petal_pink": ink("WmFlowerPink", Color("#c68690"), 6, 0.22),
		"petal_cream": ink("WmFlowerCream", Color("#dfd7c6"), 6, 0.20),
		"petal_gold": ink("WmFlowerGold", Color("#c8a457"), 6, 0.22),
		"petal_lilac": ink("WmFlowerLilac", Color("#8f7c9b"), 6, 0.22),
		"florist_green": ink("WmFloristDarkGreen", Color("#2d5243"), 5, 0.22),
		"florist_awning": ink("WmFloristRedAwning", Color("#933e3d"), 6, 0.22),
		"florist_vase": ink("WmFloristWhiteVase", Color("#dfd9cb"), 8, 0.18),
		"florist_bucket": ink("WmFloristDarkBucket", Color("#3a4042"), 5, 0.22),
		"florist_kraft": ink("WmFloristKraftWrap", Color("#bfa177"), 11, 0.24),
		"bread_gold": ink("WmBreadCrust", Color("#b7884e"), 6, 0.24),
		"rubber": ink("WmCarRubber", Color("#3c3e3c"), 0, 0.26),
		"car_glass": ink("WmCarGlass", Color("#586866"), 4, 0.16),
		"car_red": ink("WmCarTailRed", Color("#a2473d"), 5, 0.16),
	}
	materials[wm.warm_glow].set_shader_parameter("glow", 0.0)
	materials[wm.cool_glow].set_shader_parameter("glow", 0.0)
	register_night_glow(wm.cool_glow, 0.05, 0.65)
	materials[wm.lantern].set_shader_parameter("glow", 0.0)
	materials[paint.bulb].set_shader_parameter("glow", 0.0)

	_river_and_bridges()
	_wenming_street_ground()
	_wenming_commercial_row()
	_wenming_street_props()


func ground_height(at: Vector2) -> float:
	if at.x >= Layout.DISTRICT_EDGE:
		return 0.0
	if at.x >= Layout.WEST_ROAD_WEST and at.x <= Layout.WEST_ROAD_EAST:
		return 0.018
	if at.y >= Layout.WENMING_ROAD_NORTH and at.y <= Layout.WENMING_ROAD_SOUTH:
		return 0.018
	if at.y >= Layout.RIVER_NORTH_EDGE - 0.15 and at.y <= 56.20:
		for tread: Rect2 in entry_treads:
			if tread.has_point(at):
				return entry_treads[tread]
		return 0.15
	return 0.0


func _bx(bay_index: int) -> float:
	return ROW_X0 + float(bay_index) * BAY_W


func _river_and_bridges() -> void:
	begin_section(self, "WenmingRiverAndBridges")
	var rn := Layout.RIVER_NORTH_EDGE
	var rs := Layout.RIVER_SOUTH_EDGE
	var river_left := Layout.ROAD_END_WEST
	var river_right := Layout.DISTRICT_EDGE
	var wb := Layout.WEST_BRIDGE_X
	var pb := Layout.WEST_PARK_BRIDGE_X
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST

	# Canal bed & calm jade-teal water surface extending smoothly westward past the pocket park
	span(river_left, river_right, -1.65, -1.42, rn, rs, wm.riverbed)
	span(river_left, river_right, -1.04, -0.94, rn + 0.04, rs - 0.04, wm.water)
	for i in range(28):
		var rx := lerpf(river_left + 4.0, 46.0, float(i) / 27.0)
		var rz := lerpf(rn + 0.85, rs - 0.85, fposmod(float(i) * 0.37, 1.0))
		block(Vector3(rx, -0.935, rz), Vector3(2.1 + (i % 3) * 0.8, 0.006, 0.08), wm.water_ripple)

	# Dressed stone embankment retaining walls & coping curbs on both banks (split cleanly at West Road bridge!)
	for emb: Vector2 in [Vector2(river_left, wr_w - 2.6), Vector2(wr_e + 2.6, river_right)]:
		span(emb.x, emb.y, -1.48, 0.155, rn - 0.16, rn + 0.20, wm.stone_wall)
		span(emb.x, emb.y, -1.48, 0.155, rs - 0.20, rs + 0.16, wm.stone_wall)
		span(emb.x, emb.y, 0.155, 0.205, rn - 0.22, rn + 0.24, wm.curb)
		span(emb.x, emb.y, 0.155, 0.205, rs - 0.24, rs + 0.22, wm.curb)

	# Stone water steps descending on the north bank east of the bus stop (as in concept art)
	for step in range(5):
		var sx := -19.2 + float(step) * 0.52
		var sy := 0.02 - float(step) * 0.21
		block(Vector3(sx, sy, rn + 0.34), Vector3(0.56, 0.22, 0.42), wm.stone_wall)

	# Stone arch culvert where the river flows under Xinghua Road at x = 49.5
	span(river_right - 0.35, river_right + 0.72, -1.42, 0.15, rn - 0.18, rs + 0.18, wm.stone_wall)
	span(river_right - 0.42, river_right - 0.02, -0.95, -0.10, rn + 1.15, rs - 1.15, paint.dark)
	_stone_railing_run(river_right + 0.25, river_right + 0.25, rn + 0.10, rs - 0.10, true)

	# Stone culvert & deck where the river passes under the West North-South Road (x = -101 .. -92)
	span(wr_w - 2.6, wr_e + 2.6, -0.22, 0.00, rn - 0.20, rs + 0.20, wm.road)
	span(wr_e, wr_e + 2.6, -0.06, 0.15, rn - 0.20, rs + 0.20, wm.paving)
	span(wr_w - 2.6, wr_w, -0.06, 0.15, rn - 0.20, rs + 0.20, wm.paving)
	for side_x: float in [wr_w - 2.45, wr_e + 2.45]:
		_stone_railing_run(side_x, side_x, rn + 0.10, rs - 0.10, true)

	# Continuous carved stone railings along North and South riverbanks (open at the two footbridges and west road)
	var bank_segments: Array[Vector2] = [
		Vector2(river_left + 2.0, wr_w - 2.6),
		Vector2(wr_e + 2.6, pb.x),
		Vector2(pb.y, wb.x),
		Vector2(wb.y, river_right),
	]
	for seg: Vector2 in bank_segments:
		_stone_railing_run(seg.x, seg.y, rn + 0.02, rn + 0.02, false)
		_stone_railing_run(seg.x, seg.y, rs - 0.02, rs - 0.02, false)
		solid(seg.x, seg.y, rn - 0.14, rs + 0.14)

	# Pedestrian footbridges: one by 川渝火锅店 and one aligned straight with 技工学校大门 into the pocket park!
	_pedestrian_bridge(wb.x, wb.y, rn, rs)
	_pedestrian_bridge(pb.x, pb.y, rn, rs)
	finish_section()


func _stone_railing_run(x0: float, x1: float, z0: float, z1: float, along_z: bool) -> void:
	var length := absf(z1 - z0) if along_z else absf(x1 - x0)
	if length < 0.25:
		return
	var posts := maxi(2, ceili(length / 2.15) + 1)
	if along_z:
		var mid_z := (z0 + z1) * 0.5
		block(Vector3(x0, 0.25, mid_z), Vector3(0.20, 0.16, length), wm.railing)
		block(Vector3(x0, 0.94, mid_z), Vector3(0.22, 0.11, length), wm.curb)
		for i in range(posts):
			var pz := lerpf(z0, z1, float(i) / float(posts - 1))
			block(Vector3(x0, 0.62, pz), Vector3(0.22, 0.88, 0.22), wm.railing)
			block(Vector3(x0, 1.09, pz), Vector3(0.26, 0.08, 0.26), wm.curb)
		var balusters := maxi(4, int(length / 0.34))
		for i in range(1, balusters):
			var bz := lerpf(z0, z1, float(i) / float(balusters))
			block(Vector3(x0, 0.60, bz), Vector3(0.085, 0.58, 0.085), wm.railing)
		solid(x0 - 0.14, x0 + 0.14, minf(z0, z1), maxf(z0, z1))
	else:
		var mid_x := (x0 + x1) * 0.5
		block(Vector3(mid_x, 0.25, z0), Vector3(length, 0.16, 0.20), wm.railing)
		block(Vector3(mid_x, 0.94, z0), Vector3(length, 0.11, 0.22), wm.curb)
		for i in range(posts):
			var px := lerpf(x0, x1, float(i) / float(posts - 1))
			block(Vector3(px, 0.62, z0), Vector3(0.22, 0.88, 0.22), wm.railing)
			block(Vector3(px, 1.09, z0), Vector3(0.26, 0.08, 0.26), wm.curb)
		var balusters := maxi(4, int(length / 0.34))
		for i in range(1, balusters):
			var bx := lerpf(x0, x1, float(i) / float(balusters))
			block(Vector3(bx, 0.60, z0), Vector3(0.085, 0.58, 0.085), wm.railing)


func _pedestrian_bridge(left: float, right: float, rn: float, rs: float) -> void:
	# Flat stone-paved walkable bridge deck at y = 0.15 with stone side parapets & under-arch beams
	span(left - 0.08, right + 0.08, -0.18, 0.15, rn - 0.18, rs + 0.18, wm.promenade)
	for side_x: float in [left, right]:
		block(Vector3(side_x, -0.45, (rn + rs) * 0.5), Vector3(0.26, 0.52, rs - rn - 0.60), wm.stone_wall)
		for pier_z: float in [rn + 0.45, rs - 0.45]:
			block(Vector3(side_x, -0.82, pier_z), Vector3(0.36, 1.32, 0.58), wm.stone_wall)
	_stone_railing_run(left + 0.10, left + 0.10, rn, rs, true)
	_stone_railing_run(right - 0.10, right - 0.10, rn, rs, true)


func _add_wm_slab(chunks: Dictionary, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, key: String) -> void:
	const CHUNK_W := 16.0
	var ci0 := floori(x0 / CHUNK_W)
	var ci1 := ceili(x1 / CHUNK_W) - 1
	for ci in range(ci0, ci1 + 1):
		var sx0 := maxf(x0, float(ci) * CHUNK_W)
		var sx1 := minf(x1, float(ci + 1) * CHUNK_W)
		if sx1 - sx0 <= 0.02:
			continue
		if not chunks.has(ci):
			chunks[ci] = []
		(chunks[ci] as Array).append([sx0, sx1, y0, y1, z0, z1, key])


func _add_wm_curb(curb_chunks: Dictionary, x0: float, x1: float, cmin: float, cmax: float,
		side_sign: float, r_start: bool, r_end: bool, t0: float, t1: float) -> void:
	const CHUNK_W := 16.0
	var ci0 := floori(x0 / CHUNK_W)
	var ci1 := ceili(x1 / CHUNK_W) - 1
	for ci in range(ci0, ci1 + 1):
		var sx0 := maxf(x0, float(ci) * CHUNK_W)
		var sx1 := minf(x1, float(ci + 1) * CHUNK_W)
		if sx1 - sx0 <= 0.02:
			continue
		if not curb_chunks.has(ci):
			curb_chunks[ci] = []
		(curb_chunks[ci] as Array).append([sx0, sx1, cmin, cmax, side_sign, r_start, r_end, t0, t1])


func _wenming_street_ground() -> void:
	var east_link := Layout.JUNCTION_WEST
	var walk_east := Layout.JUNCTION_WEST - 3.80
	var west_end := Layout.ROAD_END_WEST
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST
	# Split promenade, sidewalks, road asphalt & curbs into 16m X-chunks so OpenGL Compatibility never exceeds 8 lights/mesh
	var chunks: Dictionary = {}
	var curb_chunks: Dictionary = {}
	_add_wm_slab(chunks, wr_e, walk_east, -0.06, 0.15, Layout.RIVER_SOUTH_EDGE, SHOP_REAR + 0.10, wm.promenade)
	_add_wm_slab(chunks, -41.0, ROW_X0 + 0.05, -0.06, 0.15, SHOP_REAR, Layout.WENMING_ROAD_NORTH, wm.paving)
	_add_wm_slab(chunks, ROW_X1 - 0.05, walk_east, -0.06, 0.15, SHOP_REAR, Layout.WENMING_ROAD_NORTH, wm.paving)
	_add_wm_slab(chunks, west_end, wr_w, -0.06, 0.15, SHOP_FRONT - 0.05, Layout.WENMING_ROAD_NORTH, wm.paving)
	_add_wm_slab(chunks, wr_e, walk_east, -0.06, 0.15, SHOP_FRONT - 0.05, Layout.WENMING_ROAD_NORTH, wm.paving)
	_add_wm_curb(curb_chunks, west_end, wr_w, Layout.WENMING_ROAD_NORTH - 0.22, Layout.WENMING_ROAD_NORTH, 1.0, false, true, west_end, wr_w)
	_add_wm_curb(curb_chunks, wr_e, walk_east, Layout.WENMING_ROAD_NORTH - 0.22, Layout.WENMING_ROAD_NORTH, 1.0, true, true, wr_e, walk_east)
	_add_wm_slab(chunks, west_end, east_link, -0.14, 0.00, Layout.WENMING_ROAD_NORTH, Layout.WENMING_ROAD_SOUTH, wm.road)
	_add_wm_slab(chunks, west_end, wr_w, -0.06, 0.15, Layout.WENMING_ROAD_SOUTH, 56.10, wm.paving)
	_add_wm_slab(chunks, wr_e, walk_east, -0.06, 0.15, Layout.WENMING_ROAD_SOUTH, 56.10, wm.paving)
	_add_wm_curb(curb_chunks, west_end, wr_w, Layout.WENMING_ROAD_SOUTH, Layout.WENMING_ROAD_SOUTH + 0.22, -1.0, false, true, west_end, wr_w)
	_add_wm_curb(curb_chunks, wr_e, walk_east, Layout.WENMING_ROAD_SOUTH, Layout.WENMING_ROAD_SOUTH + 0.22, -1.0, true, true, wr_e, walk_east)
	for ci in chunks:
		begin_section(self, "WenmingGroundChunk_%d" % int(ci))
		for s in chunks[ci]:
			span(float(s[0]), float(s[1]), float(s[2]), float(s[3]), float(s[4]), float(s[5]), String(s[6]))
		if curb_chunks.has(ci):
			for c in curb_chunks[ci]:
				emit_curb_run(float(c[0]), float(c[1]), float(c[2]), float(c[3]), 0.015, 0.160,
					float(c[4]), true, wm.curb, bool(c[5]), bool(c[6]), float(c[7]), float(c[8]), wm.yellow, paint.dark)
		finish_section()

	begin_section(self, "WenmingRoadMarkings")

	# Road markings: curbside roadside parking bays along north asphalt edge (ON THE ROAD, NOT SIDEWALK!)
	var park_z0 := Layout.WENMING_ROAD_NORTH + 0.16
	var park_z1 := Layout.WENMING_ROAD_NORTH + 2.30
	var bay_centers: Array[float] = [-26.2, -13.6, -1.0, 11.3, 23.6, 33.8]
	for bx: float in bay_centers:
		var bl := bx - 2.75
		var br := bx + 2.75
		# Painted white parallel parking space outline on the asphalt road
		block(Vector3(bx, 0.009, park_z1), Vector3(5.50, 0.012, 0.095), wm.white)
		block(Vector3(bl, 0.009, (park_z0 + park_z1) * 0.5), Vector3(0.095, 0.012, park_z1 - park_z0), wm.white)
		block(Vector3(br, 0.009, (park_z0 + park_z1) * 0.5), Vector3(0.095, 0.012, park_z1 - park_z0), wm.white)
		# Small white parking directional chevron / bar inside each bay
		block(Vector3(bx, 0.008, (park_z0 + park_z1) * 0.5), Vector3(0.52, 0.010, 0.075), wm.white)

	# Dashed yellow centerline shifted cleanly south of the roadside parking strip
	var center_z := (park_z1 + Layout.WENMING_ROAD_SOUTH) * 0.5
	for i in range(42):
		var lx := -70.0 + float(i) * 2.95
		if lx < walk_east - 2.6:
			block(Vector3(lx, 0.008, center_z), Vector3(1.55, 0.014, 0.10), wm.yellow)
	for i in range(14):
		block(Vector3(walk_east - 1.15, 0.013, Layout.WENMING_ROAD_NORTH + 0.56 + float(i) * 0.64),
			Vector3(2.25, 0.016, 0.29), wm.white)
	# Road drain grates along north curb (between parking bays)
	for dx: float in [-32.0, -7.2, 5.2, 17.5, 41.0]:
		block(Vector3(dx, 0.014, Layout.WENMING_ROAD_NORTH + 0.28), Vector3(0.48, 0.022, 0.32), paint.iron)
		for rib in range(6):
			block(Vector3(dx - 0.17 + float(rib) * 0.068, 0.028, Layout.WENMING_ROAD_NORTH + 0.28),
				Vector3(0.024, 0.014, 0.26), paint.silver)
	# Low decorative south boundary wall/hedge framing the widened Wenming south sidewalk cleanly
	span(-72.0, walk_east - 1.0, 0.15, 0.58, 55.45, 55.90, wm.stone_wall)
	span(-72.0, walk_east - 1.0, 0.58, 0.92, 55.52, 55.84, wm.foliage_a)
	solid(-72.0, walk_east - 1.0, 55.40, 55.95)
	finish_section()


func _begin_wm_shop_chunk(label: String, x0: float, x1: float, bays: Array[int]) -> void:
	begin_section(self, label)
	camera_covers[section] = AABB(
		Vector3(x0 - 0.25, 0.15, SHOP_REAR - 0.35),
		Vector3(x1 - x0 + 0.50, ROOF_TOP + 3.60, SHOP_FRONT - SHOP_REAR + 2.20)
	)
	var is_west := absf(x0 - ROW_X0) < 0.05
	var is_east := absf(x1 - ROW_X1) < 0.05
	var roof_l := x0 - (0.08 if is_west else 0.0)
	var roof_r := x1 + (0.08 if is_east else 0.0)
	var curb_l := x0 - (0.12 if is_west else 0.0)
	var curb_r := x1 + (0.12 if is_east else 0.0)
	span(x0, x1, 0.15, F2_TOP, SHOP_REAR, SHOP_REAR + 0.32, paint.cream)
	if is_west:
		span(ROW_X0, ROW_X0 + 0.30, 0.15, F2_TOP, SHOP_REAR, SHOP_FRONT, paint.cream)
		span(ROW_X0 - 0.08, ROW_X0 + 0.24, F2_TOP + 0.14, ROOF_TOP, SHOP_REAR, SHOP_FRONT, paint.cement)
	if is_east:
		span(ROW_X1 - 0.30, ROW_X1, 0.15, F2_TOP, SHOP_REAR, SHOP_FRONT, paint.cream)
		span(ROW_X1 - 0.24, ROW_X1 + 0.08, F2_TOP + 0.14, ROOF_TOP, SHOP_REAR, SHOP_FRONT, paint.cement)
	span(x0, x1, F1_TOP - 0.16, F1_TOP + 0.08, SHOP_REAR, SHOP_FRONT + 0.05, paint.cement)
	span(roof_l, roof_r, F2_TOP - 0.10, F2_TOP + 0.14, SHOP_REAR - 0.08, SHOP_FRONT + 0.08, paint.roof)
	span(roof_l, roof_r, F2_TOP + 0.14, ROOF_TOP, SHOP_REAR - 0.08, SHOP_REAR + 0.24, paint.cement)
	span(roof_l, roof_r, F2_TOP + 0.14, ROOF_TOP, SHOP_FRONT - 0.24, SHOP_FRONT + 0.08, paint.cement)
	span(curb_l, curb_r, ROOF_TOP, ROOF_TOP + 0.08, SHOP_REAR - 0.12, SHOP_FRONT + 0.12, wm.curb)
	if label != "WenmingShops_Hotpot":
		var eave_l := x0 - (0.32 if is_west else 0.0)
		var eave_r := x1 + (0.32 if is_east else 0.0)
		var eave_pitch := Basis(Vector3.RIGHT, 0.42)
		block(Vector3((eave_l + eave_r) * 0.5, F2_TOP - 0.02, SHOP_FRONT + 0.34),
			Vector3(eave_r - eave_l, 0.10, 0.72), wm.eave_tile, eave_pitch)
		var ribs := maxi(2, int((eave_r - eave_l) / 0.28))
		for i in range(ribs + 1):
			var rx := lerpf(eave_l + 0.06, eave_r - 0.06, float(i) / float(ribs))
			block(Vector3(rx, F2_TOP + 0.03, SHOP_FRONT + 0.34), Vector3(0.042, 0.048, 0.70), wm.eave_tile, eave_pitch)
	span(x0, x1, 0.15, 0.85, SHOP_REAR - 0.04, SHOP_REAR + 0.04, wm.stone_wall)
	for b: int in bays:
		var cx := _bx(b) + BAY_W * 0.5
		block(Vector3(cx, 5.15, SHOP_REAR - 0.02), Vector3(2.50, 1.35, 0.08), paint.frame)
		block(Vector3(cx, 5.15, SHOP_REAR - 0.05), Vector3(2.30, 1.18, 0.04), paint.glass)
		block(Vector3(cx, 1.95, SHOP_REAR - 0.02), Vector3(1.80, 0.92, 0.08), paint.frame)
		block(Vector3(cx, 1.95, SHOP_REAR - 0.05), Vector3(1.62, 0.78, 0.04), paint.glass)
	for b in range(bays[0], bays.back() + 2):
		var px := _bx(b)
		if b in [0, 4, 5, 7, 10, 12, 13, 14] and (b != bays[0] or is_west):
			span(px - 0.18, px + 0.18, 0.15, F1_TOP, SHOP_REAR + 0.30, SHOP_FRONT + 0.06, paint.tile)
		if b in [0, 7, 10, 12, 13, 14] and (b != bays[0] or is_west):
			span(px - 0.18, px + 0.18, F1_TOP, F2_TOP, SHOP_REAR + 0.30, SHOP_FRONT + 0.06, paint.tile)


func _wenming_commercial_row() -> void:
	# Chunk commercial shell & tenants into 5 segments so OpenGL Compatibility never exceeds 8 lights per section mesh
	_begin_wm_shop_chunk("WenmingShops_Hotpot", _bx(0), _bx(4), [0, 1, 2, 3])
	block(Vector3(_bx(2) + 0.4, F2_TOP + 0.24, SHOP_REAR + 2.2), Vector3(1.85, 0.22, 1.35), paint.cement)
	block(Vector3(_bx(2) + 0.4, F2_TOP + 0.36, SHOP_REAR + 2.2), Vector3(1.55, 0.05, 1.05), paint.glass)
	block(Vector3(_bx(1) + 2.0, F2_TOP + 0.36, SHOP_REAR + 1.8), Vector3(1.55, 0.48, 1.10), paint.silver)
	_shop_hotpot(_bx(0), _bx(4))
	solid(_bx(0) - 0.05, _bx(4), SHOP_REAR - 0.05, SHOP_FRONT + 0.14)
	finish_section()

	_begin_wm_shop_chunk("WenmingShops_FloristBakery", _bx(4), _bx(7), [4, 5, 6])
	_shop_hotpot_upper_bays(4, 3)
	_shop_florist(_bx(4), _bx(5))
	_shop_bakery(_bx(5), _bx(7))
	solid(_bx(4), _bx(7), SHOP_REAR - 0.05, SHOP_FRONT + 0.14)
	finish_section()

	_begin_wm_shop_chunk("WenmingShops_Huaiyang", _bx(7), _bx(10), [7, 8, 9])
	block(Vector3(_bx(8) + 2.6, F2_TOP + 0.36, SHOP_REAR + 1.8), Vector3(1.55, 0.48, 1.10), paint.silver)
	_shop_huaiyang(_bx(7), _bx(10))
	solid(_bx(7), _bx(10), SHOP_REAR - 0.05, SHOP_FRONT + 0.14)
	finish_section()

	_begin_wm_shop_chunk("WenmingShops_Phone", _bx(10), _bx(12), [10, 11])
	_shop_phone_store(_bx(10), _bx(12))
	solid(_bx(10), _bx(12), SHOP_REAR - 0.05, SHOP_FRONT + 0.14)
	finish_section()

	_begin_wm_shop_chunk("WenmingShops_CoffeeDiner", _bx(12), _bx(14), [12, 13])
	block(Vector3(_bx(12) + 2.2, F2_TOP + 0.24, SHOP_REAR + 2.2), Vector3(1.85, 0.22, 1.35), paint.cement)
	block(Vector3(_bx(12) + 2.2, F2_TOP + 0.36, SHOP_REAR + 2.2), Vector3(1.55, 0.05, 1.05), paint.glass)
	_shop_coffee(_bx(12), _bx(13))
	_shop_late_diner(_bx(13), _bx(14))
	solid(_bx(12), _bx(14) + 0.05, SHOP_REAR - 0.05, SHOP_FRONT + 0.14)
	finish_section()


func _register_shop(shop_id: String, open_h: float, close_h: float, staff_name: String,
		has_outdoor_staff: bool, indoor_pos: Vector3, door_pos: Vector3, outdoor_pos: Vector3,
		outdoor_yaw: float) -> void:
	shops[shop_id] = {
		"open_hour": open_h,
		"close_hour": close_h,
		"staff_name": staff_name,
		"has_outdoor_staff": has_outdoor_staff,
		"indoor_pos": indoor_pos,
		"door_pos": door_pos,
		"outdoor_pos": outdoor_pos,
		"outdoor_yaw": outdoor_yaw,
		"door_pivots": [] as Array[Node3D],
		"door_open_angles": [] as Array[float],
		"lights": [] as Array[OmniLight3D],
		"light_energies": [] as Array[float],
		"lit_mats": [] as Array[ShaderMaterial],
		"lit_colors": [] as Array[Color],
		"dark_colors": [] as Array[Color],
		"lit_glows": [] as Array[float],
		"lit_day_glows": [] as Array[float],
		"lit_labels": [] as Array[Label3D],
		"lit_label_colors": [] as Array[Color],
		"choreo": 1.0,
		"door_prog": 1.0,
		"light_prog": 1.0,
	}


func _wm_signboard(shop_id: String, center: Vector3, width: float, height: float, depth: float,
		trim_key: String, sign_id: String, add_spots: bool = true) -> void:
	var spot_key := "WmSignSpot_%s_%d" % [sign_id, roundi(center.x * 10.0)]
	ink(spot_key, Color("#ebd4a6"), 0, 0.10)
	(materials[spot_key] as ShaderMaterial).set_shader_parameter("glow", 0.0)
	var sign_key := _textured_signboard(center, width, height, depth, trim_key, sign_id, add_spots, false, spot_key)
	_register_wm_mat(shop_id, materials[sign_key] as ShaderMaterial, Color.WHITE, Color.WHITE, 0.90, 0.0)
	_register_wm_mat(shop_id, materials[spot_key] as ShaderMaterial, Color("#ffdfab"), Color("#8d8374"), 0.95, 0.0)
	for extra: Dictionary in _last_sign_extras:
		_register_wm_mat(shop_id, materials[String(extra.key)] as ShaderMaterial, extra.lit, extra.dark, float(extra.glow), 0.0)


func _register_wm_mat(shop_id: String, mat: ShaderMaterial, lit_col: Color, dark_col: Color,
		night_glow: float, day_glow: float = 0.0) -> void:
	mat.set_shader_parameter("tint", lit_col)
	mat.set_shader_parameter("glow", day_glow)
	(shops[shop_id].lit_mats as Array).append(mat)
	(shops[shop_id].lit_colors as Array).append(lit_col)
	(shops[shop_id].dark_colors as Array).append(dark_col)
	(shops[shop_id].lit_glows as Array).append(night_glow)
	(shops[shop_id].lit_day_glows as Array).append(day_glow)


func _wm_ceiling_bulb(shop_id: String, center: Vector3, extent: Vector3, color: Color = Color("#f6dfb2"),
		night_glow: float = 1.05) -> void:
	var m := BoxMesh.new()
	m.size = extent
	var inst := MeshInstance3D.new()
	inst.mesh = m
	inst.position = center
	var mat := (materials[paint.bulb] as ShaderMaterial).duplicate() as ShaderMaterial
	inst.material_override = mat
	dynamic_root.add_child(inst)
	_register_wm_mat(shop_id, mat, color, Color("#56534b"), night_glow, 0.0)


func _add_hinged_door(shop_id: String, hinge_pos: Vector3, leaf_w: float, bottom_y: float, top_y: float,
		frame_mat: String, open_angle: float, hinge_on_right: bool = false) -> void:
	var pivot := Node3D.new()
	pivot.name = "DoorPivot_%s_%d" % [shop_id, (shops[shop_id].door_pivots as Array).size()]
	pivot.position = hinge_pos
	dynamic_root.add_child(pivot)
	var h := top_y - bottom_y
	var dir := -1.0 if hinge_on_right else 1.0
	var mid_x := dir * leaf_w * 0.5
	var mid_y := (bottom_y + top_y) * 0.5 - hinge_pos.y
	# Glass center pane
	var glass := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(leaf_w - 0.10, h - 0.12, 0.016)
	glass.mesh = gm
	glass.position = Vector3(mid_x, mid_y, 0.0)
	glass.material_override = materials["GlazedStorefront"]
	pivot.add_child(glass)
	# Vertical & horizontal perimeter frame rails
	var fm: Material = materials[frame_mat]
	for rail_x: float in [dir * 0.028, dir * (leaf_w - 0.028)]:
		var st := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.056, h, 0.064)
		st.mesh = sm
		st.position = Vector3(rail_x, mid_y, 0.0)
		st.material_override = fm
		pivot.add_child(st)
	for rail_y: float in [bottom_y - hinge_pos.y + 0.04, top_y - hinge_pos.y - 0.03]:
		var hr := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(leaf_w, 0.065, 0.064)
		hr.mesh = hm
		hr.position = Vector3(mid_x, rail_y, 0.0)
		hr.material_override = fm
		pivot.add_child(hr)
	# Pull handle near latch edge
	var handle := MeshInstance3D.new()
	var hnd_m := BoxMesh.new()
	hnd_m.size = Vector3(0.024, 0.36, 0.075)
	handle.mesh = hnd_m
	handle.position = Vector3(dir * (leaf_w - 0.12), 1.12 - hinge_pos.y, 0.045)
	handle.material_override = materials[paint.silver]
	pivot.add_child(handle)
	(shops[shop_id].door_pivots as Array).append(pivot)
	(shops[shop_id].door_open_angles as Array).append(open_angle)


func _add_shop_light(shop_id: String, at: Vector3, color: Color, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = radius
	dynamic_root.add_child(light)
	(shops[shop_id].lights as Array).append(light)
	(shops[shop_id].light_energies as Array).append(energy)


func _add_lit_window_panel(shop_id: String, center: Vector3, extent: Vector3, lit_color: Color,
		dark_color: Color, lit_glow: float) -> void:
	var mesh := BoxMesh.new()
	mesh.size = extent
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = center
	var mat := (materials[wm.warm_glow] as ShaderMaterial).duplicate() as ShaderMaterial
	inst.material_override = mat
	dynamic_root.add_child(inst)
	_register_wm_mat(shop_id, mat, lit_color, dark_color, lit_glow, 0.10)


func _add_lit_lantern(shop_id: String, at: Vector3, radius: float, height: float) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 12
	var inst := MeshInstance3D.new()
	inst.mesh = cyl
	inst.position = at
	var mat := (materials[wm.lantern] as ShaderMaterial).duplicate() as ShaderMaterial
	inst.material_override = mat
	dynamic_root.add_child(inst)
	_register_wm_mat(shop_id, mat, Color("#e8c179"), Color("#5b5143"), 0.95, 0.0)


func is_shop_open(shop_id: String, hour: float) -> bool:
	if not shops.has(shop_id):
		return true
	var st: Dictionary = shops[shop_id]
	var h := fposmod(hour, 24.0)
	var open_h := float(st.open_hour)
	var close_h := float(st.close_hour)
	if close_h >= 24.0:
		return h >= open_h
	if close_h > open_h:
		return h >= open_h and h < close_h
	return h >= open_h or h < close_h


func get_shop_state(shop_id: String) -> Dictionary:
	return shops.get(shop_id, {})


func update_schedules(hour: float, delta: float, clerks_by_name: Dictionary, active_talker: Node,
		snap: bool = false, night_amount: float = 1.0) -> void:
	for shop_id: String in shops:
		var st: Dictionary = shops[shop_id]
		var should_open := is_shop_open(shop_id, hour)
		var target := 1.0 if should_open else 0.0
		var has_outdoor := bool(st.has_outdoor_staff)
		var choreo := float(st.choreo)
		var door_prog := float(st.door_prog)
		var light_prog := float(st.light_prog)
		var prev_choreo := choreo

		if snap:
			choreo = target
			door_prog = target
			light_prog = target
		else:
			var speed := 0.48 if has_outdoor else 0.90
			choreo = move_toward(choreo, target, delta * speed)
			if has_outdoor:
				# 0..0.30 clerk walks to door | 0.30..0.65 door swings | 0.65..1.00 clerk walks out/in
				door_prog = clampf((choreo - 0.30) / 0.35, 0.0, 1.0)
			else:
				door_prog = move_toward(door_prog, target, delta * 1.15)
			light_prog = move_toward(light_prog, target, delta * 0.95)

		st.choreo = choreo
		st.door_prog = door_prog
		st.light_prog = light_prog

		# Smooth eased door leaf swing (深夜食堂 has empty door_pivots -> no door animation!)
		var eased_door := smoothstep(0.0, 1.0, door_prog)
		var pivots: Array = st.door_pivots
		var angles: Array = st.door_open_angles
		for i in range(pivots.size()):
			(pivots[i] as Node3D).rotation.y = float(angles[i]) * eased_door

		# Smooth interior light, signage, & window/lantern animation (lit only when open & evening/night!)
		var eased_light := smoothstep(0.0, 1.0, light_prog)
		var open_night := eased_light * night_amount
		var lights: Array = st.lights
		var energies: Array = st.light_energies
		for i in range(lights.size()):
			var light := lights[i] as OmniLight3D
			var e := float(energies[i]) * open_night
			light.visible = e > 0.01
			light.light_energy = e
		var lit_mats: Array = st.lit_mats
		var lit_cols: Array = st.lit_colors
		var dark_cols: Array = st.dark_colors
		var lit_glows: Array = st.lit_glows
		var lit_days: Array = st.lit_day_glows
		for i in range(lit_mats.size()):
			var mat := lit_mats[i] as ShaderMaterial
			var col := (dark_cols[i] as Color).lerp(lit_cols[i] as Color, eased_light * lerpf(0.35, 1.0, night_amount))
			var g := lerpf(float(lit_days[i]), float(lit_glows[i]), night_amount) * eased_light
			mat.set_shader_parameter("tint", col)
			mat.set_shader_parameter("glow", g)
		var lit_labels: Array = st.get("lit_labels", [])
		var lit_lbl_cols: Array = st.get("lit_label_colors", [])
		for li in range(lit_labels.size()):
			var lbl := lit_labels[li] as Label3D
			lbl.modulate = Color("#242830").lerp(lit_lbl_cols[li] as Color, eased_light)

		# Update clerk position & opening/closing walk choreography
		var staff_name := String(st.staff_name)
		if staff_name.is_empty() or not clerks_by_name.has(staff_name):
			continue
		var clerk: Node3D = clerks_by_name[staff_name]
		if has_outdoor:
			var indoor_pos: Vector3 = st.indoor_pos
			var door_pos: Vector3 = st.door_pos
			var outdoor_pos: Vector3 = st.outdoor_pos
			var outdoor_yaw: float = float(st.outdoor_yaw)
			clerk.visible = choreo > 0.04
			var prev_pos := clerk.position
			var next_pos := outdoor_pos
			if choreo < 0.30:
				next_pos = indoor_pos.lerp(door_pos, choreo / 0.30)
			elif choreo < 0.65:
				next_pos = door_pos
			else:
				next_pos = door_pos.lerp(outdoor_pos, (choreo - 0.65) / 0.35)
			clerk.position = next_pos
			var moving := absf(choreo - prev_choreo) > 0.0001 and (choreo < 0.30 or choreo > 0.65)
			clerk.set_meta("choreo_walking", moving)
			if moving and delta > 0.0001:
				var step_2d := Vector2(next_pos.x - prev_pos.x, next_pos.z - prev_pos.z)
				if step_2d.length_squared() > 0.000001:
					clerk.call("animate", step_2d, step_2d.length() / delta, delta)
			elif clerk != active_talker:
				if choreo >= 0.99:
					clerk.rotation.y = lerp_angle(clerk.rotation.y, outdoor_yaw, minf(1.0, delta * 8.0) if not snap else 1.0)
				else:
					clerk.rotation.y = 0.0 if should_open else PI
		else:
			# Indoor-only clerk (bakery, phone store, coffee shop): visible inside when open, retired when closed
			clerk.visible = light_prog > 0.15


func _add_hotpot_lantern(at: Vector3, scale_v: Vector3, is_red: bool, hang_top_y: float = -1.0,
		has_point_light: bool = false) -> void:
	if hang_top_y > at.y + 0.10:
		bar(Vector3(at.x, at.y + 0.22 * scale_v.y, at.z), Vector3(at.x, hang_top_y, at.z), 0.011, wm.hotpot_wood)
	_add_wm_lit_mesh("hotpot", MeshKit.hotpot_lantern_body_mesh(), at,
		wm.hp_lantern_red if is_red else wm.hp_lantern_amber,
		Color("#ea1a0e") if is_red else Color("#ffba38"),
		Color("#74140d") if is_red else Color("#946a20"),
		1.02 if is_red else 1.28, 0.16, scale_v, false)
	var trim := MeshInstance3D.new()
	trim.mesh = MeshKit.hotpot_lantern_trim_mesh()
	trim.position = at
	trim.scale = scale_v
	trim.material_override = materials[wm.hp_timber_gold if is_red else wm.hotpot_wood]
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	section.add_child(trim)
	if has_point_light:
		_add_shop_light("hotpot", at + Vector3(0.0, -0.22 * scale_v.y, 0.25),
			Color("#ff9d48") if is_red else Color("#ffc966"), 1.65, 6.2)


func _build_hotpot_lattice_window(wx0: float, wx1: float, y0: float, y1: float, z: float,
		glass_z: float, rows_mid_y: float) -> void:
	var wmid := (wx0 + wx1) * 0.5
	var ww := wx1 - wx0
	_framed_glass(wx0, wx1, y0, y1, glass_z, wm.hotpot_wood)
	# Heavy perimeter dark timber architrave + top lintel cove beam
	span(wx0 - 0.04, wx1 + 0.04, y0 - 0.05, y0 + 0.04, z - 0.12, z + 0.06, wm.hotpot_wood)
	span(wx0 - 0.04, wx1 + 0.04, y1 - 0.05, y1 + 0.05, z - 0.12, z + 0.06, wm.hotpot_wood)
	# Classical key-fret / mullion ribs across upper frieze & sides
	span(wx0, wx1, rows_mid_y - 0.028, rows_mid_y + 0.028, z - 0.02, z + 0.04, wm.hotpot_wood)
	var cols := maxi(4, roundi(ww / 0.56))
	for ci in range(1, cols):
		var mx := lerpf(wx0, wx1, float(ci) / float(cols))
		block(Vector3(mx, (rows_mid_y + y1) * 0.5, z + 0.01), Vector3(0.042, y1 - rows_mid_y, 0.05), wm.hotpot_wood)
		if ci == 1 or ci == cols - 1:
			block(Vector3(mx, (y0 + y1) * 0.5, z + 0.01), Vector3(0.052, y1 - y0, 0.06), wm.hotpot_wood)
	# Delicate vertical diamond/step muntins in upper lattice band
	for gi in range(cols):
		var ga := lerpf(wx0, wx1, float(gi) / float(cols))
		var gb := lerpf(wx0, wx1, float(gi + 1) / float(cols))
		var gm := (ga + gb) * 0.5
		var gy := (rows_mid_y + y1) * 0.5
		var gh := y1 - rows_mid_y - 0.10
		block(Vector3(gm, gy, z + 0.015), Vector3(gb - ga - 0.08, 0.032, 0.036), wm.hp_timber_gold)
		block(Vector3(gm, gy, z + 0.015), Vector3(0.032, gh, 0.036), wm.hp_timber_gold)


func _build_hotpot_chair(at: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	# 4 slender solid walnut legs + perimeter under-seat stretchers + rounded upholstered pad
	for lx: float in [-0.17, 0.17]:
		for lz: float in [-0.17, 0.17]:
			block(at + b * Vector3(lx, 0.21, lz), Vector3(0.042, 0.42, 0.042), wm.hp_wood_dark, b)
	for side_z: float in [-0.16, 0.16]:
		block(at + b * Vector3(0.0, 0.14, side_z), Vector3(0.32, 0.028, 0.028), wm.hp_wood_dark, b)
	block(at + b * Vector3(0.0, 0.415, 0.0), Vector3(0.42, 0.042, 0.40), wm.hp_wood_dark, b)
	block(at + b * Vector3(0.0, 0.448, 0.0), Vector3(0.38, 0.026, 0.36), wm.hp_lacquer_red, b)
	# Slatted carved solid-wood backrest facing outward behind seated diner (back edge at -Z locally)
	for lx: float in [-0.17, 0.17]:
		block(at + b * Vector3(lx, 0.65, -0.18), Vector3(0.044, 0.48, 0.042), wm.hp_wood_dark, b)
	block(at + b * Vector3(0.0, 0.87, -0.185), Vector3(0.41, 0.055, 0.044), wm.hp_wood_dark, b)
	block(at + b * Vector3(0.0, 0.70, -0.18), Vector3(0.11, 0.32, 0.022), wm.hp_timber_warm, b)
	for sx: float in [-0.10, 0.10]:
		block(at + b * Vector3(sx, 0.70, -0.18), Vector3(0.028, 0.32, 0.020), wm.hp_timber_gold, b)


func _build_hotpot_table(center: Vector3, table_idx: int) -> void:
	var floor_y := center.y
	var top_y := floor_y + 0.76
	# Solid hardwood dining table with apron skirt, tapered corner legs, stone cooktop & copper ring
	rounded_span(center.x - 0.78, center.x + 0.78, top_y - 0.055, top_y, center.z - 0.52, center.z + 0.52, 0.016, wm.hp_wood_dark)
	span(center.x - 0.70, center.x + 0.70, top_y - 0.125, top_y - 0.055, center.z - 0.44, center.z + 0.44, wm.hotpot_wood)
	for lx: float in [-0.64, 0.64]:
		for lz: float in [-0.38, 0.38]:
			block(Vector3(center.x + lx, floor_y + 0.34, center.z + lz), Vector3(0.068, 0.68, 0.068), wm.hp_wood_dark)
	block(Vector3(center.x, floor_y + 0.18, center.z - 0.38), Vector3(1.24, 0.036, 0.036), wm.hotpot_wood)
	block(Vector3(center.x, floor_y + 0.18, center.z + 0.38), Vector3(1.24, 0.036, 0.036), wm.hotpot_wood)
	# Flush black recessed burner bezel & brushed copper induction collar
	block(Vector3(center.x, top_y + 0.002, center.z), Vector3(0.54, 0.008, 0.54), wm.hotpot_wood)
	_cylinder(Vector3(center.x, top_y + 0.006, center.z), 0.24, 0.008, wm.hp_pot_copper)

	# 4 Wooden Slatted Chairs (N, S, W, E) matched accurately to DINER seated pose offsets
	_build_hotpot_chair(Vector3(center.x, floor_y, center.z - 0.72), 0.0)
	_build_hotpot_chair(Vector3(center.x, floor_y, center.z + 0.72), PI)
	_build_hotpot_chair(Vector3(center.x - 0.96, floor_y, center.z), PI * 0.5)
	_build_hotpot_chair(Vector3(center.x + 0.96, floor_y, center.z), -PI * 0.5)

	# Sculpted Yuanyang divided cauldron + glowing chili & bone broths + chili garnish & wisps of steam
	var pot_inst := MeshInstance3D.new()
	pot_inst.mesh = MeshKit.hotpot_pot_mesh()
	pot_inst.position = Vector3(center.x, top_y + 0.008, center.z)
	pot_inst.rotation.y = 0.22 * float(table_idx % 3 - 1)
	pot_inst.material_override = materials[wm.hp_pot_copper if table_idx % 2 == 0 else paint.silver]
	section.add_child(pot_inst)
	_add_wm_lit_mesh("hotpot", MeshKit.hotpot_broth_half_mesh(true), pot_inst.position, wm.hp_broth_red,
		Color("#eb3b1a"), Color("#8e1c0c"), 0.52, 0.14, Vector3.ONE, false).rotation.y = pot_inst.rotation.y
	_add_wm_lit_mesh("hotpot", MeshKit.hotpot_broth_half_mesh(false), pot_inst.position, wm.hp_broth_white,
		Color("#faf0d4"), Color("#cfc2a4"), 0.28, 0.08, Vector3.ONE, false).rotation.y = pot_inst.rotation.y
	# Fiery Sichuan butter tallow block, dried red chilies, & fresh scallions floating on red broth
	for chi in range(6):
		var ca := lerpf(-1.0, 1.0, float(chi) / 5.0)
		var coff := pot_inst.basis * Vector3(-0.085 - (chi % 2) * 0.045, 0.096, ca * 0.11)
		block(pot_inst.position + coff, Vector3(0.036, 0.012, 0.014), wm.hp_lantern_red, Basis(Vector3.UP, ca * 1.4))
	for gi in range(4):
		var g_off := pot_inst.basis * Vector3(0.09 + (gi % 2) * 0.045, 0.095, lerpf(-0.08, 0.08, float(gi) / 3.0))
		_cylinder(pot_inst.position + g_off, 0.014, 0.008, wm.hp_lettuce_green if gi % 2 == 0 else wm.hp_timber_gold)

	# Culinary spread matching photo: meat roll platters, fresh lettuce, enoki/potatoes, tripe, minced beef
	var platter_spots: Array[Array] = [
		[Vector3(-0.38, 0.0, 0.20), 0], # meat rolls
		[Vector3(0.36, 0.0, -0.18), 0], # meat rolls
		[Vector3(0.39, 0.0, 0.16), 1],  # fresh emerald lettuce
		[Vector3(-0.36, 0.0, -0.18), 1], # crisp greens / bok choy
		[Vector3(-0.08, 0.0, 0.34), 2], # sliced tripe & dark ingredients
		[Vector3(0.14, 0.0, -0.34), 3], # seasoned beef mince & enoki
	]
	for p_spec: Array in platter_spots:
		var rel: Vector3 = p_spec[0]
		var kind: int = p_spec[1]
		var pat := Vector3(center.x + rel.x, top_y, center.z + rel.z)
		var plate := MeshInstance3D.new()
		plate.mesh = MeshKit.hotpot_plate_mesh(0.135 if kind == 0 else 0.122, 0.026)
		plate.position = pat
		plate.material_override = materials[wm.hp_ceramic]
		section.add_child(plate)
		if kind == 0:
			var meat := MeshInstance3D.new()
			meat.mesh = MeshKit.hotpot_meat_rolls_mesh()
			meat.position = pat + Vector3(0.0, 0.008, 0.0)
			meat.rotation.y = 0.45 if rel.x < 0.0 else -0.55
			meat.material_override = materials[wm.hp_meat_marble]
			section.add_child(meat)
		elif kind == 1:
			for li in range(4):
				var la := float(li) * 0.9
				block(pat + Vector3(cos(la) * 0.032, 0.020 + float(li) * 0.006, sin(la) * 0.028),
					Vector3(0.125, 0.012, 0.085), wm.hp_lettuce_green, Basis(Vector3.UP, la + 0.4) * Basis(Vector3.RIGHT, 0.16))
		elif kind == 2:
			for ti in range(5):
				block(pat + Vector3(lerpf(-0.05, 0.05, float(ti) / 4.0), 0.018, (ti % 2 - 0.5) * 0.03),
					Vector3(0.075, 0.014, 0.026), wm.hotpot_wood, Basis(Vector3.UP, float(ti) * 0.6))
		else:
			_cylinder(pat + Vector3(0.0, 0.022, 0.0), 0.068, 0.024, wm.hp_meat_marble)
			_cylinder(pat + Vector3(0.03, 0.030, -0.02), 0.042, 0.016, wm.hp_timber_gold)

	# Foreground wooden serving tray with sculpted celadon wine jug ("青瓷酒壶") + ceramic cup
	var tray_at := Vector3(center.x - 0.56, top_y + 0.014, center.z + 0.28)
	block(tray_at, Vector3(0.24, 0.022, 0.17), wm.hp_timber_warm, Basis(Vector3.UP, 0.12))
	var jug := MeshInstance3D.new()
	jug.mesh = MeshKit.hotpot_wine_jug_mesh()
	jug.position = tray_at + Vector3(-0.045, 0.011, -0.01)
	jug.material_override = materials[wm.hp_celadon]
	section.add_child(jug)
	_cylinder(tray_at + Vector3(-0.045, 0.21, -0.01), 0.013, 0.016, wm.hotpot_wood)
	_cylinder(tray_at + Vector3(0.048, 0.030, 0.02), 0.026, 0.036, wm.hp_ceramic)

	# Bamboo chopstick & ladle caddy bucket + white folded napkin box on table corner
	var caddy_at := Vector3(center.x - 0.58, top_y, center.z - 0.34)
	_cylinder(caddy_at + Vector3(0.0, 0.065, 0.0), 0.042, 0.13, wm.hp_timber_gold)
	for si in range(5):
		var a := float(si) * 1.15
		bar(caddy_at + Vector3(cos(a) * 0.014, 0.08, sin(a) * 0.014),
			caddy_at + Vector3(cos(a) * 0.036, 0.23, sin(a) * 0.036), 0.005, wm.hotpot_wood)
	block(Vector3(center.x - 0.44, top_y + 0.035, center.z - 0.39), Vector3(0.13, 0.07, 0.085), wm.hp_ceramic)

	# 4 Personal dipping sauce bowls ("油碟") & chopstick pairs at place settings
	for dip_at: Vector2 in [Vector2(0.04, -0.39), Vector2(-0.24, 0.38), Vector2(-0.62, 0.0), Vector2(0.62, 0.02)]:
		var dat := Vector3(center.x + dip_at.x, top_y, center.z + dip_at.y)
		var bowl := MeshInstance3D.new()
		bowl.mesh = MeshKit.hotpot_plate_mesh(0.065, 0.030)
		bowl.position = dat
		bowl.material_override = materials[wm.hp_ceramic]
		section.add_child(bowl)
		_cylinder(dat + Vector3(0.0, 0.018, 0.0), 0.045, 0.008, wm.hp_timber_gold)
		block(dat + Vector3(0.085, 0.004, 0.0), Vector3(0.014, 0.006, 0.21), wm.hp_timber_warm)


func _build_hotpot_condiment_bar(x0: float, back_z: float) -> void:
	# Dedicated wall-side self-serve condiment bar ("靠墙小料台") matching Image 3
	var x1 := x0 + 3.60
	var xmid := (x0 + x1) * 0.5
	var front_z := back_z + 0.86
	var zmid := (back_z + front_z) * 0.5
	var floor_y := 0.24
	# Light-oak laminate lower cabinetry: left electronic bay, open display recess (front_z - 0.22..front_z), & right chute pier
	span(x0, x1, floor_y, floor_y + 0.09, back_z, front_z - 0.04, wm.hotpot_wood)
	rounded_span(x0, x1, floor_y + 0.09, floor_y + 0.84, back_z, front_z - 0.22, 0.012, wm.hp_condiment_oak)
	span(x0, x0 + 0.78, floor_y + 0.09, floor_y + 0.84, front_z - 0.22, front_z, wm.hp_condiment_oak)
	span(x1 - 0.44, x1, floor_y + 0.09, floor_y + 0.84, front_z - 0.22, front_z, wm.hp_condiment_oak)
	span(x0 + 0.76, x1 - 0.42, floor_y + 0.09, floor_y + 0.20, front_z - 0.22, front_z, wm.hp_condiment_oak)
	span(x0 + 0.76, x1 - 0.42, floor_y + 0.68, floor_y + 0.84, front_z - 0.22, front_z, wm.hp_condiment_oak)
	# Brushed stainless fascia band + left touchscreen temperature indicator + Haidilao-style badge strip
	span(x0 + 0.02, x1 - 0.02, floor_y + 0.72, floor_y + 0.83, front_z - 0.02, front_z + 0.015, wm.hp_condiment_steel)
	block(Vector3(x0 + 0.28, floor_y + 0.775, front_z + 0.018), Vector3(0.24, 0.09, 0.012), wm.hotpot_stone)
	# 3 Backlit sliding-glass dish compartments stocked with white porcelain dipping bowls
	for bi in range(3):
		var bx0 := lerpf(x0 + 0.78, x1 - 0.44, float(bi) / 3.0) + 0.04
		var bx1 := lerpf(x0 + 0.78, x1 - 0.44, float(bi + 1) / 3.0) - 0.04
		var bcx := (bx0 + bx1) * 0.5
		_add_lit_window_panel("hotpot", Vector3(bcx, floor_y + 0.44, front_z - 0.19),
			Vector3(bx1 - bx0 - 0.06, 0.44, 0.025), Color("#fff5df"), Color("#4a453b"), 1.05)
		span(bx0, bx1, floor_y + 0.20, floor_y + 0.23, front_z - 0.20, front_z - 0.02, wm.hp_condiment_oak)
		span(bx0, bx1, floor_y + 0.42, floor_y + 0.44, front_z - 0.20, front_z - 0.02, wm.hp_condiment_steel)
		for si in range(3):
			var scx := lerpf(bx0 + 0.14, bx1 - 0.14, float(si) / 2.0)
			_cylinder(Vector3(scx, floor_y + 0.32, front_z - 0.10), 0.052, 0.16, wm.hp_ceramic)
			_cylinder(Vector3(scx, floor_y + 0.54, front_z - 0.10), 0.052, 0.15, wm.hp_ceramic)
		_framed_glass(bx0, bx1, floor_y + 0.20, floor_y + 0.68, front_z + 0.008, wm.hp_condiment_steel)
	# Right circular trash chute cutout face
	bar(Vector3(x1 - 0.22, floor_y + 0.56, front_z - 0.008), Vector3(x1 - 0.22, floor_y + 0.56, front_z + 0.015), 0.085, wm.hotpot_wood)

	# Main Stainless Condiment Well Countertop (10 colorful sauce/garnish trays + sauce pump dispensers)
	rounded_span(x0 - 0.03, x1 + 0.03, floor_y + 0.84, floor_y + 0.94, back_z - 0.02, front_z + 0.03, 0.012, wm.hp_condiment_steel)
	var tray_colors: Array[String] = [
		wm.hp_broth_red, wm.hp_timber_gold, wm.hp_lettuce_green, wm.hp_broth_white, wm.hp_meat_marble,
		wm.hp_condiment_oak, wm.hp_lantern_amber, wm.hp_lettuce_green, wm.hp_hp_sauce if wm.has("hp_hp_sauce") else wm.hp_broth_red, wm.hp_ceramic
	]
	for ti in range(9):
		var tx := lerpf(x0 + 0.36, x1 - 0.36, float(ti) / 8.0)
		block(Vector3(tx, floor_y + 0.945, zmid + 0.16), Vector3(0.28, 0.024, 0.34), wm.hp_condiment_steel)
		block(Vector3(tx, floor_y + 0.954, zmid + 0.16), Vector3(0.24, 0.016, 0.29), tray_colors[ti % tray_colors.size()])
	# Elevated rear chilled fruit & topping counter step + pump bottles
	rounded_span(x0 + 0.02, x1 - 0.02, floor_y + 0.94, floor_y + 1.14, back_z, back_z + 0.36, 0.010, wm.hp_condiment_steel)
	for fi in range(5):
		var fx := lerpf(x0 + 0.55, x1 - 0.55, float(fi) / 4.0)
		block(Vector3(fx, floor_y + 1.15, back_z + 0.18), Vector3(0.42, 0.022, 0.26), wm.hp_condiment_steel)
		block(Vector3(fx, floor_y + 1.158, back_z + 0.18), Vector3(0.36, 0.018, 0.21),
			[wm.hp_lantern_red, wm.hp_lettuce_green, wm.hp_lantern_amber, wm.hp_ceramic, wm.hp_meat_marble][fi % 5])
	for pi in range(2):
		var px := x0 + 0.22 + float(pi) * 0.12
		_cylinder(Vector3(px, floor_y + 1.24, back_z + 0.22), 0.036, 0.18, wm.hp_ceramic)
		block(Vector3(px, floor_y + 1.34, back_z + 0.25), Vector3(0.016, 0.020, 0.06), wm.hp_condiment_steel)

	# Graphic back recipe board ("味碟搭配攻略") + horizontal chrome rail + bright overhead lightbox canopy
	span(x0 + 0.04, x1 - 0.04, floor_y + 1.14, floor_y + 1.98, back_z, back_z + 0.08, wm.hp_ceramic)
	span(x0 + 0.04, x1 - 0.04, floor_y + 1.80, floor_y + 1.98, back_z + 0.06, back_z + 0.10, wm.hp_lacquer_red)
	for ri in range(6):
		var rx := lerpf(x0 + 0.42, x1 - 0.42, float(ri) / 5.0)
		bar(Vector3(rx, floor_y + 1.60, back_z + 0.082), Vector3(rx, floor_y + 1.60, back_z + 0.098), 0.095, tray_colors[ri % 6])
	bar(Vector3(x0 + 0.10, floor_y + 1.50, back_z + 0.22), Vector3(x1 - 0.10, floor_y + 1.50, back_z + 0.22), 0.012, paint.silver)
	# Overhead luminous condiment menu fascia canopy
	rounded_span(x0 - 0.04, x1 + 0.04, floor_y + 1.98, floor_y + 2.26, back_z - 0.02, front_z - 0.04, 0.012, wm.hp_condiment_steel)
	var header_m := BoxMesh.new()
	header_m.size = Vector3(3.40, 0.22, 0.04)
	_add_wm_lit_mesh("hotpot", header_m, Vector3(xmid, floor_y + 2.12, front_z - 0.03),
		wm.hp_ceramic, Color("#fffef8"), Color("#d2cec4"), 1.35, 0.25, Vector3.ONE, false)
	_add_wm_lit_label("hotpot", "自助小料台 · 味碟搭配",
		Vector3(xmid, floor_y + 2.12, front_z - 0.005), 0.135, Color("#8b1d14"), 3.1, 780)
	_wm_ceiling_bulb("hotpot", Vector3(xmid, floor_y + 1.96, zmid), Vector3(3.25, 0.035, 0.09), Color("#fff2d4"), 1.65)
	# Left Oak Condiment Trolley Cart as in Image 3
	block(Vector3(x0 - 0.42, floor_y + 0.46, zmid + 0.05), Vector3(0.62, 0.04, 0.56), wm.hp_condiment_oak)
	for lx: float in [-0.26, 0.26]:
		for lz: float in [-0.22, 0.22]:
			bar(Vector3(x0 - 0.42 + lx, floor_y, zmid + 0.05 + lz), Vector3(x0 - 0.42 + lx, floor_y + 0.80, zmid + 0.05 + lz), 0.015, wm.hotpot_wood)
	block(Vector3(x0 - 0.42, floor_y + 0.80, zmid + 0.05), Vector3(0.64, 0.035, 0.58), wm.hp_condiment_oak)
	_cylinder(Vector3(x0 - 0.54, floor_y + 0.90, zmid + 0.05), 0.055, 0.16, wm.hotpot_wood)


func _build_hotpot_interior(_x0: float, _x1_f1: float, entry_mid: float) -> void:
	# Build wall-side self-serve condiment bar along Bay 1-2 rear interior wall
	_build_hotpot_condiment_bar(-24.20, SHOP_REAR + 0.52)
	# 5 Detailed Chongqing dining booths matching Layout.HOTPOT_TABLES (kept clear of entrance aisle)
	for ti in range(Layout.HOTPOT_TABLES.size()):
		var tpos := Layout.HOTPOT_TABLES[ti]
		_build_hotpot_table(Vector3(tpos.x, 0.24, tpos.y), ti)
	# Ceiling warm pendant lantern globes centered over Bay 0, 2, 3 front dining tables + entrance hall
	for cx: float in [-31.40, entry_mid, -21.00, -15.80]:
		_wm_ceiling_bulb("hotpot", Vector3(cx, 2.58, SHOP_FRONT - 1.55), Vector3(1.10, 0.045, 0.14), Color("#ffdc74"), 1.75)


func _shop_hotpot(x0: float, x1_f1: float) -> void:
	var f1_mid := (x0 + x1_f1) * 0.5
	var f1_w := x1_f1 - x0 - 0.36
	var entry_mid := x0 + BAY_W * 1.5
	_register_shop("hotpot", 10.0, 2.0, "WenmingHotpotStaff", true,
		Vector3(entry_mid, 0.24, SHOP_FRONT - 1.65),
		Vector3(entry_mid, 0.24, SHOP_FRONT - 0.22),
		Vector3(entry_mid + 1.30, 0.15, SHOP_FRONT + 0.56), -0.22)

	# 1F floor, timber back/side walls, & continuous dark stone plinth
	span(x0 + 0.18, x1_f1 - 0.18, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, wm.hotpot_stone)
	span(x0 + 0.18, x1_f1 - 0.18, 0.24, 2.82, SHOP_REAR + 0.32, SHOP_REAR + 0.50, wm.hp_timber_warm)
	span(x0 + 0.18, x0 + 0.34, 0.24, 2.82, SHOP_REAR + 0.32, SHOP_FRONT - 0.10, wm.hp_timber_warm)
	span(x1_f1 - 0.34, x1_f1 - 0.18, 0.24, 2.82, SHOP_REAR + 0.32, SHOP_FRONT - 0.10, wm.hp_timber_warm)
	span(x0 - 0.04, x1_f1 + 0.04, 0.15, 0.30, SHOP_FRONT - 0.20, SHOP_FRONT + 0.18, wm.hotpot_stone)

	# Structural bay timber posts resting on drum plinths + carved bracket headers
	for b in range(5):
		var px := x0 + float(b) * BAY_W
		var cl := px - (0.04 if b == 0 else 0.20)
		var cr := px + (0.36 if b == 0 else (0.04 if b == 4 else 0.20))
		span(cl, cr, 0.15, 0.38, SHOP_FRONT - 0.24, SHOP_FRONT + 0.20, wm.hotpot_stone)
		rounded_span(cl + 0.02, cr - 0.02, 0.38, 2.88, SHOP_FRONT - 0.20, SHOP_FRONT + 0.16, 0.018, wm.hotpot_wood)
		block(Vector3((cl + cr) * 0.5, 2.68, SHOP_FRONT + 0.22), Vector3(0.24, 0.20, 0.30), wm.hp_timber_gold)

	# Exterior Bay 1: Traditional honey-plank circular Moon-Gate ("月洞门") pavilion entrance
	var b1_l := x0 + BAY_W + 0.20
	var b1_r := x0 + BAY_W * 2.0 - 0.20
	var gate_mesh := MeshKit.hotpot_moon_gate_frame_mesh(b1_r - b1_l, 2.66, 1.24, 1.00, 0.30)
	var gate_inst := MeshInstance3D.new()
	gate_inst.mesh = gate_mesh
	gate_inst.position = Vector3(entry_mid, 0.22, SHOP_FRONT - 0.04)
	gate_inst.material_override = materials[wm.hp_timber_warm]
	section.add_child(gate_inst)
	var rim_mesh := MeshKit.hotpot_moon_gate_rim_mesh(1.24, 1.00, 0.095, 0.38)
	var rim_inst := MeshInstance3D.new()
	rim_inst.mesh = rim_mesh
	rim_inst.position = Vector3(entry_mid, 0.22, SHOP_FRONT - 0.02)
	rim_inst.material_override = materials[wm.hp_timber_gold]
	section.add_child(rim_inst)
	# Warm glowing ring cove recessed inside Moon Gate + side lattice windows & carved posts
	_add_wm_lit_mesh("hotpot", MeshKit.hotpot_moon_gate_rim_mesh(1.24, 1.02, 0.032, 0.08),
		Vector3(entry_mid, 0.22, SHOP_FRONT - 0.24), paint.bulb, Color("#ffcf68"), Color("#6d5738"), 1.65, 0.12)
	for side_x: float in [-1.72, 1.72]:
		block(Vector3(entry_mid + side_x, 1.46, SHOP_FRONT + 0.16), Vector3(0.20, 2.48, 0.22), wm.hotpot_wood)
		block(Vector3(entry_mid + side_x, 0.32, SHOP_FRONT + 0.16), Vector3(0.28, 0.22, 0.28), wm.hotpot_stone)
	var door_l := entry_mid - 0.86
	var door_r := entry_mid + 0.86
	_add_hinged_door("hotpot", Vector3(door_l, 0.26, SHOP_FRONT - 0.44), 0.85, 0.26, 2.34, wm.hotpot_wood, -1.32, false)
	_add_hinged_door("hotpot", Vector3(door_r, 0.26, SHOP_FRONT - 0.44), 0.85, 0.26, 2.34, wm.hotpot_wood, 1.32, true)
	_entry_step(door_l - 0.12, door_r + 0.12, SHOP_FRONT, 0.255)

	# Side courtyard stone step terrace & carved dark-timber lattice flower planter bordering Moon Gate right wing
	var stair_x0 := b1_r + 0.18
	var stair_x1 := stair_x0 + 1.25
	span(stair_x0, stair_x1, 0.15, 0.34, SHOP_FRONT + 0.16, SHOP_FRONT + 0.44, wm.hotpot_stone)
	span(stair_x0, stair_x0 + 0.55, 0.34, 0.62, SHOP_FRONT + 0.16, SHOP_FRONT + 0.38, wm.hp_lacquer_red)
	span(stair_x0 - 0.02, stair_x0 + 0.57, 0.62, 0.68, SHOP_FRONT + 0.15, SHOP_FRONT + 0.39, wm.hp_timber_gold)
	span(stair_x0 + 0.55, stair_x1, 0.34, 0.52, SHOP_FRONT + 0.18, SHOP_FRONT + 0.42, wm.hotpot_wood)
	build_shrub_mound(Vector3(stair_x0 + 0.90, 0.52, SHOP_FRONT + 0.30), Vector3(0.62, 0.40, 0.36), wm.foliage_a, "", 4199)

	# Bays 0, 2, 3: Honey timber wainscot + open timber key-fret lattice windows showing glowing diners
	for b: int in [0, 2, 3]:
		var bx0 := x0 + float(b) * BAY_W + (0.36 if b == 0 else 0.20)
		var bx1 := x0 + float(b + 1) * BAY_W - (0.36 if b == 3 else 0.20)
		span(bx0, bx1, 0.26, 0.78, SHOP_FRONT - 0.20, SHOP_FRONT + 0.06, wm.hp_timber_warm)
		for wx: float in [bx0 + 0.18, bx1 - 0.18, (bx0 + bx1) * 0.5]:
			block(Vector3(wx, 0.52, SHOP_FRONT + 0.08), Vector3(0.10, 0.46, 0.05), wm.hotpot_wood)
		_build_hotpot_lattice_window(bx0, bx1, 0.78, 2.74, SHOP_FRONT + 0.02, SHOP_FRONT - 0.18, 2.26)

	# 1F Multi-Tier Upturned Chinese Flying Eaves ("重檐翘角飞檐") + soffit timber brackets
	var eave_left_w := 5.60
	var eave_left := MeshInstance3D.new()
	eave_left.mesh = MeshKit.chinese_eave_roof_mesh(eave_left_w, 1.04, 0.42, 0.22, 0.12, true)
	eave_left.position = Vector3(x0 + eave_left_w * 0.5 - 0.34, 2.72, SHOP_FRONT - 0.04)
	eave_left.material_override = materials[wm.hp_roof_tile]
	section.add_child(eave_left)

	# Bay 1 Double-Tier Upturned Moon-Gate Pavilion Eave (lower wing + upper projecting canopy!)
	span(b1_l - 0.08, b1_r + 0.08, 2.74, 3.08, SHOP_FRONT - 0.04, SHOP_FRONT + 0.22, wm.hp_timber_warm)
	span(b1_l - 0.08, b1_r + 0.08, 2.74, 2.86, SHOP_FRONT + 0.20, SHOP_FRONT + 0.28, wm.hp_lacquer_red)
	var gate_eave_low := MeshInstance3D.new()
	gate_eave_low.mesh = MeshKit.chinese_eave_roof_mesh(4.86, 1.18, 0.36, 0.22, 0.11, true)
	gate_eave_low.position = Vector3(entry_mid, 2.52, SHOP_FRONT + 0.14)
	gate_eave_low.material_override = materials[wm.hp_roof_tile]
	section.add_child(gate_eave_low)
	var gate_eave_hi := MeshInstance3D.new()
	gate_eave_hi.mesh = MeshKit.chinese_eave_roof_mesh(4.65, 1.10, 0.42, 0.24, 0.12, true)
	gate_eave_hi.position = Vector3(entry_mid, 2.98, SHOP_FRONT - 0.02)
	gate_eave_hi.material_override = materials[wm.hp_roof_tile]
	section.add_child(gate_eave_hi)
	block(Vector3(entry_mid, 3.42, SHOP_FRONT + 0.08), Vector3(4.56, 0.14, 0.18), wm.hp_lacquer_red)

	var eave_right_w := 10.65
	var eave_right := MeshInstance3D.new()
	eave_right.mesh = MeshKit.chinese_eave_roof_mesh(eave_right_w, 1.02, 0.42, 0.22, 0.12, true)
	eave_right.position = Vector3(x0 + BAY_W * 2.0 + eave_right_w * 0.5 - 0.12, 2.72, SHOP_FRONT - 0.04)
	eave_right.material_override = materials[wm.hp_roof_tile]
	section.add_child(eave_right)
	span(x0 + BAY_W * 2.0 - 0.10, x1_f1 + 0.12, 2.76, 3.04, SHOP_FRONT - 0.06, SHOP_FRONT + 0.20, wm.hp_lacquer_red)

	# Warm glowing under-eave cove tubes washing timber & tiles cleanly at dusk/night
	var cove_tube := BoxMesh.new()
	cove_tube.size = Vector3(19.6, 0.045, 0.08)
	_add_wm_lit_mesh("hotpot", cove_tube, Vector3(f1_mid, 2.66, SHOP_FRONT + 0.34),
		paint.bulb, Color("#ffd168"), Color("#705936"), 1.55, 0.12, Vector3.ONE, false)

	# Signboard cleanly centered over Bays 2-3 crimson frieze (left hanging blade clears Bay 1 upturned eaves!)
	_wm_signboard("hotpot", Vector3(f1_mid + 4.30, 3.68, SHOP_FRONT + 0.16), 8.0, 0.92, 0.24,
		wm.hotpot_wood, "wm_hotpot", true)

	# 1F Eave Festoons: alternating amber & crimson silk lanterns + triple red door lantern clusters
	for i in range(15):
		var lx := lerpf(x0 + 0.35, x1_f1 - 0.45, float(i) / 14.0)
		var is_gate := absf(lx - entry_mid) < 2.25
		var ly := 2.38 if is_gate else 2.52
		var lz := SHOP_FRONT + (1.02 if is_gate else 0.78)
		_add_hotpot_lantern(Vector3(lx, ly, lz), Vector3(0.95, 0.92, 0.95), i % 3 != 1, ly + 0.28)
	for side_dir: float in [-1.0, 1.0]:
		var cx := entry_mid + side_dir * 2.48
		for ti in range(3):
			_add_hotpot_lantern(Vector3(cx, 1.98 + float(ti) * 0.42, SHOP_FRONT + 0.56), Vector3(0.88, 0.95, 0.88), ti != 1)

	# Interior refined tables, culinary spread, & wall-side condiment bar (populated next!)
	_build_hotpot_interior(x0, x1_f1, entry_mid)

	# Interior warm glow lighting (strictly keeping WenmingShops_Hotpot total OmniLight3D <= 6!)
	_add_shop_light("hotpot", Vector3(x0 + BAY_W * 0.60, 2.32, SHOP_FRONT - 1.75), Color("#ffc44a"), 2.45, 9.5)
	_add_shop_light("hotpot", Vector3(entry_mid, 2.38, SHOP_FRONT + 0.45), Color("#ffbe48"), 2.20, 8.5)
	_add_shop_light("hotpot", Vector3(x0 + BAY_W * 2.55, 2.32, SHOP_FRONT - 2.35), Color("#ffc854"), 2.55, 10.5)
	_add_shop_light("hotpot", Vector3(x0 + BAY_W * 3.45, 2.35, SHOP_FRONT - 1.75), Color("#ffc44a"), 2.30, 8.8)

	_shop_hotpot_upper_bays(0, 4)


func _shop_hotpot_upper_bays(start_bay: int, bay_count: int) -> void:
	var x0 := _bx(start_bay)
	var x1 := _bx(start_bay + bay_count)
	var span_l := x0 + (0.18 if start_bay == 0 else 0.0)
	var span_r := x1 - (0.18 if start_bay + bay_count == 7 else 0.0)
	span(span_l, span_r, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.18, SHOP_FRONT + 0.06, wm.hp_timber_warm)
	span(span_l, span_r, 6.26, F2_TOP, SHOP_FRONT - 0.18, SHOP_FRONT + 0.06, wm.hotpot_wood)
	for b in range(start_bay, start_bay + bay_count):
		var bx0 := _bx(b) + 0.18
		var bx1 := _bx(b + 1) - 0.18
		var mid := (bx0 + bx1) * 0.5
		_add_lit_window_panel("hotpot", Vector3(mid, 5.28, SHOP_FRONT - 1.36), Vector3(bx1 - bx0 - 0.10, 1.92, 0.12),
			Color("#ffd168"), Color("#3e3a34"), 1.38)
		_framed_glass(bx0, bx1, 4.30, 6.26, SHOP_FRONT - 0.02, wm.hotpot_wood)
		for m in range(1, 5):
			var mx := lerpf(bx0, bx1, float(m) / 5.0)
			block(Vector3(mx, 5.28, SHOP_FRONT + 0.02), Vector3(0.055, 1.94, 0.08), wm.hotpot_wood)
		block(Vector3(mid, 4.72, SHOP_FRONT + 0.02), Vector3(bx1 - bx0, 0.06, 0.08), wm.hotpot_wood)
		# Greenery planter trough spilling foliage below 2F heritage windows (matching photo!)
		if b in [0, 1]:
			span(bx0 + 0.35, bx1 - 0.35, 4.18, 4.38, SHOP_FRONT + 0.04, SHOP_FRONT + 0.28, wm.hotpot_wood)
			for fi in range(3):
				var fx := lerpf(bx0 + 0.75, bx1 - 0.75, float(fi) / 2.0)
				build_shrub_mound(Vector3(fx, 4.36, SHOP_FRONT + 0.18), Vector3(0.75, 0.42, 0.42), wm.foliage_a, "", 4100 + b * 19 + fi)

	if start_bay == 0:
		# Bay 0 Stepped Heritage Wooden Corner Tower ("重檐吊脚角楼") + Drum Lantern Rack + Curved Hip Roof
		var t_x0 := _bx(0) - 0.06
		var t_x1 := _bx(1) - 0.20
		var t_mid := (t_x0 + t_x1) * 0.5
		rounded_span(t_x0, t_x1, F2_TOP + 0.02, ROOF_TOP + 1.55, SHOP_FRONT - 1.85, SHOP_FRONT + 0.28, 0.02, wm.hp_timber_warm)
		for cx: float in [t_x0 + 0.16, t_x1 - 0.16]:
			block(Vector3(cx, F2_TOP + 0.85, SHOP_FRONT + 0.28), Vector3(0.22, 1.85, 0.24), wm.hotpot_wood)
		_add_lit_window_panel("hotpot", Vector3(t_mid, F2_TOP + 0.92, SHOP_FRONT + 0.20), Vector3(t_x1 - t_x0 - 0.75, 1.15, 0.08),
			Color("#ffd168"), Color("#3e3a34"), 1.35)
		block(Vector3(t_mid, F2_TOP + 0.92, SHOP_FRONT + 0.26), Vector3(t_x1 - t_x0 - 0.65, 0.06, 0.08), wm.hotpot_wood)
		for mx_i in range(4):
			var mx := lerpf(t_x0 + 0.55, t_x1 - 0.55, float(mx_i) / 3.0)
			block(Vector3(mx, F2_TOP + 0.92, SHOP_FRONT + 0.26), Vector3(0.055, 1.25, 0.07), wm.hotpot_wood)
		var tower_hip := MeshInstance3D.new()
		tower_hip.mesh = MeshKit.pavilion_curved_roof_mesh(2.90, 1.45, 0.34)
		tower_hip.position = Vector3(t_mid, ROOF_TOP + 1.48, SHOP_FRONT - 0.75)
		tower_hip.material_override = materials[wm.hp_roof_tile]
		section.add_child(tower_hip)
		# Vertical ladder frame with 3 stacked large glowing drum lanterns on left corner of tower
		var rack_x := _bx(0) + 0.62
		for rx: float in [rack_x - 0.44, rack_x + 0.44]:
			bar(Vector3(rx, 4.10, SHOP_FRONT + 0.52), Vector3(rx, 8.20, SHOP_FRONT + 0.52), 0.032, wm.hotpot_wood)
		for di in range(3):
			var dy := 5.05 + float(di) * 1.15
			var sc := 1.42 if di == 0 else 1.25
			_add_hotpot_lantern(Vector3(rack_x, dy, SHOP_FRONT + 0.52), Vector3(sc * 1.10, sc * 1.32, sc * 1.10), false)
		for ti in range(3):
			_add_hotpot_lantern(Vector3(lerpf(t_x0 + 1.25, t_x1 - 0.35, float(ti) / 2.0), ROOF_TOP + 1.12, SHOP_FRONT + 0.58),
				Vector3(0.95, 1.05, 0.95), true)

		# Continuous 2F Chinese Upturned Flying-Eave Roof across Bays 0..3 + festooned amber lanterns
		var r2_w := _bx(4) - _bx(0) + 0.48
		var r2 := MeshInstance3D.new()
		r2.mesh = MeshKit.chinese_eave_roof_mesh(r2_w, 1.38, 0.54, 0.28, 0.14, true)
		r2.position = Vector3((_bx(0) + _bx(4)) * 0.5, 6.64, SHOP_FRONT - 0.14)
		r2.material_override = materials[wm.hp_roof_tile]
		section.add_child(r2)
		var cove2 := BoxMesh.new()
		cove2.size = Vector3(r2_w - 0.80, 0.05, 0.08)
		_add_wm_lit_mesh("hotpot", cove2, Vector3((_bx(0) + _bx(4)) * 0.5, 6.56, SHOP_FRONT + 0.56),
			paint.bulb, Color("#ffd168"), Color("#705936"), 1.50, 0.10, Vector3.ONE, false)
		for li in range(11):
			var lx := lerpf(_bx(0) + 2.25, _bx(4) - 0.45, float(li) / 10.0)
			_add_hotpot_lantern(Vector3(lx, 6.26, SHOP_FRONT + 0.95), Vector3(0.92, 0.88, 0.92), li % 4 == 0, 6.60)
		# Overhead festive catenary string of amber lanterns with tension cable arching from tower across courtyard facade
		var prev_hook := Vector3(t_x1 - 0.20, 8.15, SHOP_FRONT + 0.45)
		for si in range(7):
			var st := float(si) / 6.0
			var sx := lerpf(t_x1 + 0.25, _bx(3) - 0.25, st)
			var sy := lerpf(7.85, 5.45, st) - sin(st * PI) * 0.48
			var pos := Vector3(sx, sy, SHOP_FRONT + 1.25)
			var hook := pos + Vector3(0.0, 0.23, 0.0)
			bar(prev_hook, hook, 0.008, paint.iron)
			prev_hook = hook
			_add_hotpot_lantern(pos, Vector3(0.86, 0.86, 0.86), false)
		bar(prev_hook, Vector3(_bx(3) + 0.15, 5.45, SHOP_FRONT + 0.10), 0.008, paint.iron)

	var light_xs: Array = [_bx(1), _bx(3)] if start_bay == 0 else [_bx(5) + BAY_W * 0.5]
	for lx_var in light_xs:
		_add_shop_light("hotpot", Vector3(float(lx_var), 5.45, SHOP_FRONT - 0.65), Color("#ffc95a"), 1.85, 8.0)


func _shop_florist(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var width := right - left
	var door_r := left + 1.18
	var door_cx := (left + 0.04 + door_r) * 0.5
	_register_shop("florist", 10.0, 22.0, "WenmingFlorist", true,
		Vector3(door_cx, 0.24, SHOP_FRONT - 1.35),
		Vector3(door_cx, 0.24, SHOP_FRONT + 0.18),
		Vector3(-12.16, 0.15, 31.28), 0.72)
	# Textured signboard above the florist awning (synced to 10:00-22:00 open schedule)
	_wm_signboard("florist", Vector3(mid, 3.22, SHOP_FRONT + 0.10), width - 0.14, 0.72, 0.20,
		wm.florist_green, "wm_florist", true)

	# Deep forest-green glazed framing, animated hinged left glass door & warm open interior flower shelving
	span(left, right, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.06, paint.cement)
	span(left, right, 0.24, 2.78, SHOP_REAR + 0.32, SHOP_REAR + 0.48, wm.florist_green)
	_recess_lining(left, right, 2.76, SHOP_FRONT + 0.05, SHOP_FRONT - 0.38, wm.florist_green)
	_add_hinged_door("florist", Vector3(left + 0.04, 0.25, SHOP_FRONT - 0.10), door_r - (left + 0.04), 0.25, 2.68, wm.florist_green, 1.38, false)
	_framed_glass(door_r + 0.06, right - 0.04, 0.28, 2.68, SHOP_FRONT - 0.08, wm.florist_green)
	_entry_step(left + 0.06, door_r, SHOP_FRONT, 0.255)

	# Sloped burgundy-red awning projecting out over the outdoor flower terrace + warm spotlight globes
	var awn_w := right - (door_r - 0.06)
	var awn_mid := (door_r - 0.06 + right) * 0.5
	var awn_tilt := Basis(Vector3.RIGHT, 0.24)
	block(Vector3(awn_mid, 2.58, SHOP_FRONT + 0.62), Vector3(awn_w, 0.05, 1.24), wm.florist_awning, awn_tilt)
	block(Vector3(awn_mid, 2.38, SHOP_FRONT + 1.22), Vector3(awn_w, 0.20, 0.04), wm.florist_awning)
	text_front("听风花语 · FLEURS", Vector3(awn_mid, 2.38, SHOP_FRONT + 1.255), 0.092, Color("#f4ecdc"))
	for side_x: float in [door_r, right - 0.08]:
		bar(Vector3(side_x, 2.15, SHOP_FRONT + 0.04), Vector3(side_x, 2.42, SHOP_FRONT + 1.18), 0.024, wm.florist_green)
	var spot_mesh := SphereMesh.new()
	spot_mesh.radius = 0.085
	spot_mesh.height = 0.15
	var spot_mat := (materials[paint.bulb] as ShaderMaterial).duplicate() as ShaderMaterial
	_register_wm_mat("florist", spot_mat, Color("#ffe3b0"), Color("#6d6658"), 1.05, 0.0)
	for sx: float in [door_r + 0.72, right - 0.72]:
		var sp := MeshInstance3D.new()
		sp.mesh = spot_mesh
		sp.position = Vector3(sx, 2.44, SHOP_FRONT + 0.58)
		sp.material_override = spot_mat
		dynamic_root.add_child(sp)
	_add_shop_light("florist", Vector3(awn_mid, 2.25, SHOP_FRONT + 0.65), Color("#ffd268"), 1.65, 5.4)

	# Lush potted greenery bush right beside the left glass doorway
	var bush_at := Vector3(left + 0.24, 0.15, SHOP_FRONT + 0.42)
	_cylinder(bush_at + Vector3(0, 0.16, 0), 0.18, 0.32, wm.florist_bucket)
	for k in range(8):
		var a := float(k) * TAU / 8.0
		var r := 0.12 if k % 2 == 0 else 0.20
		block(bush_at + Vector3(cos(a) * r, 0.42 + (k % 3) * 0.10, sin(a) * r),
			Vector3(0.18, 0.22, 0.18), wm.foliage_a if k % 2 == 0 else wm.foliage_b,
			Basis.from_euler(Vector3(0.3, a, 0.25)))

	# Dense 3-tier stepped wooden flower display stand overflowing onto the storefront apron
	var st_l := door_r + 0.14
	var st_r := right - 0.08
	var st_mid := (st_l + st_r) * 0.5
	var st_w := st_r - st_l
	block(Vector3(st_mid, 0.52, SHOP_FRONT + 0.22), Vector3(st_w, 0.74, 0.36), paint.wood)
	block(Vector3(st_mid, 0.33, SHOP_FRONT + 0.60), Vector3(st_w, 0.36, 0.38), wm.florist_green)
	var blooms: Array[String] = [
		wm.petal_rose, wm.petal_cream, wm.petal_pink, wm.petal_gold, wm.petal_lilac, wm.petal_rose, wm.petal_cream
	]
	for i in range(6):
		var fx := lerpf(st_l + 0.26, st_r - 0.26, float(i) / 5.0)
		var fz := SHOP_FRONT + 0.20 + sin(float(i) * 1.9) * 0.04
		_florist_arrangement(Vector3(fx, 0.89, fz), wm.florist_vase, blooms[i % blooms.size()], i, true, false)
	for i in range(7):
		var fx := lerpf(st_l + 0.22, st_r - 0.22, float(i) / 6.0)
		var fz := SHOP_FRONT + 0.60 + cos(float(i) * 2.1) * 0.05
		var is_kraft := (i % 3 == 0)
		_florist_arrangement(Vector3(fx, 0.51, fz), wm.florist_vase, blooms[(i + 2) % blooms.size()], i + 10, false, is_kraft)
	for i in range(7):
		var fx := lerpf(st_l + 0.22, st_r - 0.22, float(i) / 6.0)
		var fz := SHOP_FRONT + 0.98 + sin(float(i) * 2.4) * 0.05
		var is_kraft := (i % 2 == 1)
		_florist_arrangement(Vector3(fx, 0.15, fz), wm.florist_bucket, blooms[(i + 4) % blooms.size()], i + 20, false, is_kraft)

	for sx: float in [left + 1.85, right - 1.25]:
		for tier in range(3):
			block(Vector3(sx, 0.72 + float(tier) * 0.56, SHOP_FRONT - 1.65), Vector3(1.15, 0.04, 0.42), paint.iron)
			_florist_arrangement(Vector3(sx - 0.24, 0.74 + float(tier) * 0.56, SHOP_FRONT - 1.65),
				wm.florist_vase, blooms[(tier + int(sx)) % blooms.size()], tier + 30, false, false)
	solid(st_l - 0.06, st_r + 0.06, SHOP_FRONT + 0.02, SHOP_FRONT + 1.20)
	_wm_ceiling_bulb("florist", Vector3(mid, 2.66, SHOP_FRONT - 1.25), Vector3(2.2, 0.045, 0.12), Color("#ffd96e"), 1.65)
	_add_shop_light("florist", Vector3(mid, 2.30, SHOP_FRONT - 1.15), Color("#ffce64"), 1.75, 6.2)


func _florist_arrangement(base: Vector3, vase_mat: String, bloom_mat: String, seed_i: int, tall: bool, kraft_wrap: bool) -> void:
	var vh := 0.44 if tall else 0.34
	# Tapered fluted florist vase / dark bucket (wider top than base, matching photo)
	var vase := CylinderMesh.new()
	vase.bottom_radius = 0.085
	vase.top_radius = 0.135 if not kraft_wrap else 0.155
	vase.height = vh
	vase.radial_segments = 10
	primitive(vase, base + Vector3(0, vh * 0.5, 0), wm.florist_kraft if kraft_wrap else vase_mat)
	# Optional tilted kraft paper bouquet collar peeking above bucket
	if kraft_wrap:
		var cone := CylinderMesh.new()
		cone.bottom_radius = 0.08
		cone.top_radius = 0.19
		cone.height = 0.26
		cone.radial_segments = 8
		primitive(cone, base + Vector3(0, vh + 0.05, 0.03), wm.florist_kraft, Vector3(0.24, float(seed_i) * 0.5, 0.0))
	# Dense dome of greenery stems & colorful layered flower heads
	var top_y := base.y + vh + (0.08 if kraft_wrap else 0.02)
	for k in range(6):
		var a := float(k) * TAU / 6.0 + float(seed_i) * 0.65
		var r := 0.08 + float(k % 2) * 0.05
		var off := Vector3(cos(a) * r, float(k % 3) * 0.055, sin(a) * r)
		block(Vector3(base.x, top_y, base.z) + off, Vector3(0.11, 0.11, 0.11),
			wm.foliage_a if k % 2 == 0 else wm.foliage_b, Basis.from_euler(Vector3(0.3, a, 0.2)))
		block(Vector3(base.x, top_y + 0.09, base.z) + off * 0.92, Vector3(0.105, 0.095, 0.105),
			bloom_mat if k % 3 != 0 else wm.petal_cream, Basis.from_euler(Vector3(-0.22, a + 0.5, 0.25)))
	if tall:
		# Tall feathery upper flower stalks / dried reeds reaching toward awning
		block(Vector3(base.x, top_y + 0.24, base.z - 0.02), Vector3(0.16, 0.28, 0.14), bloom_mat,
			Basis(Vector3.UP, float(seed_i) * 0.8))


func _shop_bakery(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var door_r := left + 1.55
	_register_shop("bakery", 10.0, 21.0, "WenmingBakeryClerk", false,
		Vector3(mid + 0.6, 0.24, SHOP_FRONT - 1.85),
		Vector3(left + 0.80, 0.24, SHOP_FRONT - 0.14),
		Vector3(mid + 0.6, 0.24, SHOP_FRONT - 1.85), 0.0)
	_wm_signboard("bakery", Vector3(mid, 3.16, SHOP_FRONT + 0.10), right - left - 0.20, 0.76, 0.20,
		wm.coffee_trim, "wm_bakery", true)

	# 2-bay warm wood-framed bakery storefront with animated hinged glass door on left & pastry showcase on right
	span(left, right, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, paint.light)
	_recess_lining(left, right, 2.76, SHOP_FRONT + 0.04, SHOP_FRONT - 0.35, paint.wood)
	_add_hinged_door("bakery", Vector3(left + 0.06, 0.25, SHOP_FRONT - 0.14), door_r - (left + 0.06), 0.25, 2.68, paint.wood, -1.40, false)
	_entry_step(left + 0.08, door_r, SHOP_FRONT, 0.255)

	var win_l := door_r + 0.10
	var win_mid := (win_l + right) * 0.5
	span(win_l, right - 0.04, 0.24, 0.42, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, paint.wood)
	_framed_glass(win_l, win_mid, 0.42, 2.68, SHOP_FRONT + 0.02, paint.wood)
	_framed_glass(win_mid, right - 0.04, 0.42, 2.68, SHOP_FRONT + 0.02, paint.wood)

	# Tiered warm-lit bread & pastry display racks visible right behind the glass
	var case_w := right - win_l - 0.45
	var case_x := (win_l + right) * 0.5
	block(Vector3(case_x, 0.62, SHOP_FRONT - 0.68), Vector3(case_w, 0.72, 0.65), paint.wood)
	for tier in range(3):
		var ty := 1.04 + float(tier) * 0.34
		block(Vector3(case_x, ty, SHOP_FRONT - 0.72 - float(tier) * 0.06), Vector3(case_w - 0.12, 0.04, 0.46), paint.light)
		var count := 9
		for i in range(count):
			var lx := lerpf(case_x - case_w * 0.42, case_x + case_w * 0.42, float(i) / float(count - 1))
			block(Vector3(lx, ty + 0.09, SHOP_FRONT - 0.70 - float(tier) * 0.06),
				Vector3(0.24, 0.13, 0.20), wm.bread_gold if (i + tier) % 2 == 0 else wm.bakery_sign)
	_wm_ceiling_bulb("bakery", Vector3(mid, 2.58, SHOP_FRONT - 1.10), Vector3(right - left - 1.4, 0.045, 0.12), Color("#ffda74"), 1.65)
	_add_shop_light("bakery", Vector3(mid, 2.28, SHOP_FRONT - 1.15), Color("#ffd066"), 1.85, 6.8)


func _shop_huaiyang(x0: float, x1: float) -> void:
	# 淮扬楼: 3 full bays on 1F + 3 full bays on 2F = 6 bays total! ONE signboard on 1F only!
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var width := right - left
	_register_shop("huaiyang", 10.0, 24.0, "WenmingHuaiyangHost", true,
		Vector3(mid, 0.25, SHOP_FRONT - 1.55),
		Vector3(mid, 0.25, SHOP_FRONT - 0.16),
		Vector3(mid + 1.25, 0.15, SHOP_FRONT + 0.55), -0.15)
	_wm_signboard("huaiyang", Vector3(mid, 3.20, SHOP_FRONT + 0.12), minf(width - 0.24, 8.2), 0.84, 0.22,
		wm.hunan_wood, "wm_huaiyang", true)

	# 1F: Dark slate-grey stone framing + traditional Chinese wood latticework + animated double doors
	span(left, right, 0.15, 0.25, SHOP_REAR + 0.32, SHOP_FRONT + 0.06, wm.hunan_stone)
	span(left, right, 0.25, 2.80, SHOP_REAR + 0.32, SHOP_FRONT - 4.90, wm.hunan_wood)
	for px: float in [left + 0.24, x0 + BAY_W, x0 + BAY_W * 2.0, right - 0.24]:
		span(px - 0.24, px + 0.24, 0.15, 2.84, SHOP_FRONT - 0.32, SHOP_FRONT + 0.10, wm.hunan_stone)
	var door_a := mid - 0.88
	var door_b := mid + 0.88
	_recess_lining(door_a, door_b, 2.74, SHOP_FRONT + 0.04, SHOP_FRONT - 0.46, wm.hunan_wood)
	_add_hinged_door("huaiyang", Vector3(door_a + 0.06, 0.26, SHOP_FRONT - 0.18), mid - (door_a + 0.06), 0.26, 2.66, wm.hunan_wood, -1.36, false)
	_add_hinged_door("huaiyang", Vector3(door_b - 0.06, 0.26, SHOP_FRONT - 0.18), (door_b - 0.06) - mid, 0.26, 2.66, wm.hunan_wood, 1.36, true)
	_entry_step(door_a - 0.08, door_b + 0.08, SHOP_FRONT, 0.26)

	var win_spans: Array[Vector2] = [
		Vector2(left + 0.48, x0 + BAY_W - 0.24),
		Vector2(x0 + BAY_W + 0.24, door_a - 0.06),
		Vector2(door_b + 0.06, x0 + BAY_W * 2.0 - 0.24),
		Vector2(x0 + BAY_W * 2.0 + 0.24, right - 0.48),
	]
	for ws: Vector2 in win_spans:
		span(ws.x, ws.y, 0.25, 0.72, SHOP_FRONT - 0.20, SHOP_FRONT + 0.08, wm.hunan_stone)
		_framed_glass(ws.x, ws.y, 0.72, 2.74, SHOP_FRONT - 0.02, wm.hunan_wood)
		var slats := maxi(3, int((ws.y - ws.x) / 0.36))
		for s in range(1, slats):
			var sx := lerpf(ws.x, ws.y, float(s) / float(slats))
			block(Vector3(sx, 1.73, SHOP_FRONT + 0.03), Vector3(0.045, 1.98, 0.06), wm.hunan_wood)
	for b in range(3):
		var cx := x0 + (float(b) + 0.5) * BAY_W
		_cylinder(Vector3(cx, 0.78, SHOP_FRONT - 2.15), 0.72, 0.06, paint.wood)
		_wm_ceiling_bulb("huaiyang", Vector3(cx, 2.52, SHOP_FRONT - 1.40), Vector3(1.4, 0.045, 0.12), Color("#ffd86c"), 1.75)
	for lx: float in [x0 + BAY_W, x0 + BAY_W * 2.0]:
		_add_shop_light("huaiyang", Vector3(lx, 2.25, SHOP_FRONT - 1.35), Color("#ffc958"), 2.05, 7.4)

	# 2F: 3 matching private-room bays with Chinese wood latticework & warm glowing lanterns (NO 2F signboard!)
	span(left, right, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.18, SHOP_FRONT + 0.08, wm.hunan_stone)
	span(left, right, 6.26, F2_TOP, SHOP_FRONT - 0.18, SHOP_FRONT + 0.08, wm.hunan_stone)
	for b in range(3):
		var bx0 := x0 + float(b) * BAY_W + 0.22
		var bx1 := x0 + float(b + 1) * BAY_W - 0.22
		var cx := (bx0 + bx1) * 0.5
		span(bx0 + 0.06, bx1 - 0.06, 4.32, 6.24, SHOP_FRONT - 1.45, SHOP_FRONT - 1.30, wm.hunan_wood)
		_framed_glass(bx0, bx1, 4.30, 6.26, SHOP_FRONT - 0.02, wm.hunan_wood)
		for s in range(1, 7):
			var sx := lerpf(bx0, bx1, float(s) / 7.0)
			block(Vector3(sx, 5.28, SHOP_FRONT + 0.03), Vector3(0.052, 1.94, 0.07), wm.hunan_wood)
		_add_lit_lantern("huaiyang", Vector3(cx, 5.56, SHOP_FRONT - 0.35), 0.18, 0.42)
	_add_shop_light("huaiyang", Vector3(mid, 5.38, SHOP_FRONT - 0.55), Color("#ffc95c"), 1.55, 7.6)


func _add_wm_lit_mesh(shop_id: String, mesh: Mesh, at: Vector3, base_key: String,
		lit_col: Color, dark_col: Color, night_glow: float, day_glow: float = 0.0,
		scale_vec: Vector3 = Vector3.ONE, cast_shadows: bool = true) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = at
	inst.scale = scale_vec
	if not cast_shadows:
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := (materials[base_key] as ShaderMaterial).duplicate() as ShaderMaterial
	inst.material_override = mat
	dynamic_root.add_child(inst)
	_register_wm_mat(shop_id, mat, lit_col, dark_col, night_glow, day_glow)
	return inst


func _add_wm_lit_label(shop_id: String, value: String, at: Vector3, height: float,
		lit_color: Color, max_w: float = 0.0, weight: int = 750) -> Label3D:
	var lbl := text_front(value, at, height, lit_color, 0.0, Typeface.at_weight(weight))
	lbl.shaded = false
	if max_w > 0.0:
		lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		lbl.width = max_w / maxf(lbl.pixel_size, 0.0001)
	(shops[shop_id].lit_labels as Array).append(lbl)
	(shops[shop_id].lit_label_colors as Array).append(lit_color)
	return lbl


func _shop_phone_store(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var door_centers := Layout.WENMING_PHONE_DOOR_X
	_register_shop("phone", 10.0, 22.0, "WenmingPhoneClerk", false,
		Vector3(mid + 1.35, 0.24, SHOP_FRONT - 2.30),
		Vector3(door_centers.y, 0.24, SHOP_FRONT - 0.14),
		Vector3(mid + 1.35, 0.24, SHOP_FRONT - 2.30), -0.15)

	# Two equal brand lightboxes share an aluminum perimeter.
	var sign_x0 := x0 - 0.16
	var sign_x1 := x1 + 0.16
	var sign_y0 := 2.98
	var sign_y1 := 4.14
	var sign_z0 := SHOP_FRONT - 0.02
	var sign_z1 := SHOP_FRONT + 0.42
	var trim := 0.024
	var inner_x0 := sign_x0 + trim
	var inner_x1 := sign_x1 - trim
	var inner_y0 := sign_y0 + trim
	var inner_y1 := sign_y1 - trim
	var sign_yc := (inner_y0 + inner_y1) * 0.5

	rounded_span(sign_x0, sign_x1, sign_y1 - trim, sign_y1 + 0.004, sign_z0, sign_z1 + 0.008, 0.008, paint.silver)
	rounded_span(sign_x0, sign_x1, sign_y0 - 0.002, sign_y0 + trim, sign_z0, sign_z1 + 0.008, 0.008, paint.silver)
	span(sign_x0, inner_x0, sign_y0, sign_y1, sign_z0, sign_z1 + 0.005, paint.silver)
	span(inner_x1, sign_x1, sign_y0, sign_y1, sign_z0, sign_z1 + 0.005, paint.silver)
	span(inner_x0, inner_x1, sign_y0 - 0.004, sign_y0 + 0.006, sign_z0 + 0.24, sign_z1 - 0.02, paint.iron)

	var sign_halves: Array[Vector2] = [Vector2(inner_x0, mid), Vector2(mid, inner_x1)]
	var sign_mats: Array[String] = [wm.vivo_blue, wm.oppo_green]
	var frames: Array[String] = [wm.vivo_groove_blue, wm.oppo_seam_green]
	var panels: Array[String] = [wm.vivo_pillar_blue, wm.oppo_pillar_green]
	var lit_colors: Array[Color] = [Color("#1577d4"), Color("#0d914b")]
	var dark_colors: Array[Color] = [Color("#1060b0"), Color("#097139")]
	var logos: Array[Mesh] = [MeshKit.brand_vivo_logo_mesh(), MeshKit.brand_oppo_logo_mesh()]
	var logo_size := Vector2(2.38, 0.50)
	for i in range(2):
		var half := sign_halves[i]
		var lightbox := BoxMesh.new()
		lightbox.size = Vector3(half.y - half.x, inner_y1 - inner_y0, sign_z1 - sign_z0)
		_add_wm_lit_mesh("phone", lightbox, Vector3((half.x + half.y) * 0.5, sign_yc, (sign_z0 + sign_z1) * 0.5),
			sign_mats[i], lit_colors[i], dark_colors[i], 0.55, 0.05)
		for seam in range(1, 4):
			var seam_x := lerpf(half.x, half.y, float(seam) / 4.0)
			span(seam_x - 0.004, seam_x + 0.004, inner_y0 + 0.005, inner_y1 - 0.005,
				sign_z1 - 0.001, sign_z1 + 0.004, frames[i])

		var logo := logos[i]
		var bounds := logo.get_aabb()
		var center := bounds.get_center()
		var logo_scale := Vector3(logo_size.x / bounds.size.x, logo_size.y / bounds.size.y, 1.0)
		var logo_anchor := Vector3(door_centers[i] - center.x * logo_scale.x,
			sign_yc - center.y * logo_scale.y, sign_z1 - 0.002 - bounds.position.z)
		_add_wm_lit_mesh("phone", logo, logo_anchor, wm.phone_logo_lit,
			Color("#ffffff"), Color("#f2f6fa"), 2.05, 0.22, logo_scale)

	# The shared LED marquee sits between the signs and the two entrances.
	var led_y0 := 2.74
	var led_y1 := 2.98
	var led_front := SHOP_FRONT + 0.30
	span(sign_x0 + 0.02, sign_x1 - 0.02, led_y0, led_y1, SHOP_FRONT + 0.02, led_front, wm.phone_led_casing)
	span(sign_x0 + 0.04, sign_x1 - 0.04, led_y0 + 0.022, led_y1 - 0.022, led_front - 0.005, led_front + 0.006, wm.phone_led_screen)
	_add_wm_lit_label("phone", "2016.02.16 星期二  购 oppo. vivo. 手机送价值298元豪华大礼包!",
		Vector3(mid, (led_y0 + led_y1) * 0.5, led_front + 0.011), 0.145, Color("#fff5d8"), sign_x1 - sign_x0 - 0.45, 760)

	span(left, right, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, wm.phone_white)
	span(left, right, 0.24, 2.82, SHOP_REAR + 0.32, SHOP_REAR + 0.52, wm.phone_white)
	var brands: Array[String] = ["vivo", "OPPO"]
	var edges: Array[Vector2] = [Vector2(x0 - 0.18, mid), Vector2(mid, x1 + 0.18)]
	for i in range(2):
		var half := edges[i]
		var door_mid := door_centers[i]
		var door_l := door_mid - 0.66
		var door_r := door_mid + 0.66
		var left_pier_w := 0.42 if i == 0 else 0.18
		var right_pier_w := 0.18 if i == 0 else 0.42
		var windows: Array[Vector2] = [
			Vector2(half.x + left_pier_w, door_l - 0.16),
			Vector2(door_r + 0.16, half.y - right_pier_w),
		]
		var piers: Array[Vector2] = [
			Vector2(half.x, windows[0].x),
			Vector2(windows[0].y, door_l),
			Vector2(door_r, windows[1].x),
			Vector2(windows[1].y, half.y),
		]
		for pier in piers:
			span(pier.x, pier.y, 0.15, 2.68, SHOP_FRONT - 0.16, SHOP_FRONT + 0.14, panels[i])
			for seam_y: float in [0.66, 1.38, 2.12]:
				span(pier.x + 0.008, pier.y - 0.008, seam_y - 0.005, seam_y + 0.005,
					SHOP_FRONT + 0.136, SHOP_FRONT + 0.144, frames[i])

		var right_hinge := i == 1
		var hinge_x := door_r if right_hinge else door_l
		var open_angle := 1.36 if right_hinge else -1.36
		_add_hinged_door("phone", Vector3(hinge_x, 0.265, SHOP_FRONT - 0.10), door_r - door_l,
			0.265, 2.68, panels[i], open_angle, right_hinge)
		span(half.x, half.y, 2.68, led_y0, SHOP_FRONT - 0.16, SHOP_FRONT + 0.14, panels[i])
		_entry_step(door_l - 0.04, door_r + 0.04, SHOP_FRONT, 0.255)
		rounded_span(door_l + 0.08, door_r - 0.08, 0.255, 0.262, SHOP_FRONT + 0.04, SHOP_FRONT + 0.20, 0.005, wm.phone_mat_red)
		rounded_span(door_l + 0.08, door_r - 0.08, 0.238, 0.250, SHOP_FRONT - 0.48, SHOP_FRONT - 0.08, 0.005, wm.phone_mat_red)

		for window in windows:
			var display_x := (window.x + window.y) * 0.5
			rounded_span(window.x, window.y, 0.15, 0.66, SHOP_FRONT - 0.14, SHOP_FRONT + 0.09, 0.012, panels[i])
			var brand_label := text_front(brands[i], Vector3(display_x, 0.40, SHOP_FRONT + 0.095),
				0.15, Color("#f2f7ff"), 0.0, Typeface.at_weight(750))
			brand_label.shaded = false
			_framed_glass(window.x, window.y, 0.66, 2.68, SHOP_FRONT + 0.02, frames[i])
			span(window.x + 0.02, window.y - 0.02, 2.23, 2.28, SHOP_FRONT - 0.03, SHOP_FRONT + 0.03, frames[i])
			span(window.x + 0.03, window.y - 0.03, 2.27, 2.65, SHOP_FRONT - 0.15, SHOP_FRONT - 0.05, panels[i])

			var poster_w := window.y - window.x - 0.30
			var poster := BoxMesh.new()
			poster.size = Vector3(poster_w, 1.24, 0.06)
			_add_wm_lit_mesh("phone", poster, Vector3(display_x, 1.46, SHOP_FRONT - 0.52),
				sign_mats[i], lit_colors[i], dark_colors[i], 0.72, 0.12)
			var card := BoxMesh.new()
			card.size = Vector3(poster_w * 0.44, 0.94, 0.02)
			_add_wm_lit_mesh("phone", card, Vector3(display_x + poster_w * 0.18, 1.46, SHOP_FRONT - 0.48),
				wm.phone_poster_light, Color("#f4f9ff"), Color("#bdd2ea"), 0.85, 0.15)
			var mock_phone_x := display_x - poster_w * 0.23
			span(mock_phone_x - poster_w * 0.11, mock_phone_x + poster_w * 0.11, 0.96, 1.94,
				SHOP_FRONT - 0.48, SHOP_FRONT - 0.46, wm.phone_led_casing)

	# Both entrances lead to the same showroom, with display tables between them.
	for tx: float in [mid - 1.04, mid + 1.04]:
		block(Vector3(tx, 0.58, SHOP_FRONT - 1.65), Vector3(1.85, 0.68, 0.78), wm.phone_white)
		block(Vector3(tx, 0.94, SHOP_FRONT - 1.65), Vector3(1.90, 0.04, 0.82), paint.light)
		for p in range(5):
			var px := lerpf(tx - 0.68, tx + 0.68, float(p) / 4.0)
			block(Vector3(px, 1.00, SHOP_FRONT - 1.65), Vector3(0.09, 0.09, 0.16), paint.iron, Basis(Vector3.RIGHT, 0.35))
		_wm_ceiling_bulb("phone", Vector3(tx, 2.66, SHOP_FRONT - 1.45), Vector3(1.85, 0.045, 0.12), Color("#ffe9a6"), 1.65)
	_wm_ceiling_bulb("phone", Vector3(mid, 2.66, SHOP_FRONT - 1.45), Vector3(1.40, 0.045, 0.12), Color("#ffe9a6"), 1.65)
	_add_shop_light("phone", Vector3(mid, 2.35, SHOP_FRONT - 1.35), Color("#ffdf94"), 2.15, 7.6)

	_phone_promo_board(Vector3(x0 + 0.62, 0.76, SHOP_FRONT + 0.54), 0.30, panels[0],
		Color("#105fae"), Interactions.PHONE_FEATURED_ITEMS[0])
	_phone_promo_board(Vector3(x1 - 0.62, 0.76, SHOP_FRONT + 0.54), -0.30, panels[1],
		Color("#096335"), Interactions.PHONE_FEATURED_ITEMS[1])

	# 2F: Lit stockroom (开着灯但不营业，类似库房), stays lit above canopy top cleanly!
	span(left, right, F1_TOP + 0.08, 4.18, SHOP_FRONT - 0.16, SHOP_FRONT + 0.05, wm.phone_acp_grey)
	span(left, right, 6.26, F2_TOP, SHOP_FRONT - 0.16, SHOP_FRONT + 0.05, paint.tile)
	span(left + 0.06, right - 0.06, 4.18, 6.26, SHOP_REAR + 0.32, SHOP_REAR + 0.48, wm.phone_white)
	span(left + 0.06, right - 0.06, 4.10, 4.20, SHOP_REAR + 0.32, SHOP_FRONT - 0.05, paint.cement)
	for b in range(2):
		var bx0 := x0 + float(b) * BAY_W + 0.18
		var bx1 := x0 + float(b + 1) * BAY_W - 0.18
		var cx := (bx0 + bx1) * 0.5
		_framed_glass(bx0, cx, 4.18, 6.26, SHOP_FRONT - 0.02, paint.aluminum)
		_framed_glass(cx, bx1, 4.18, 6.26, SHOP_FRONT - 0.02, paint.aluminum)
		block(Vector3(cx, 6.14, SHOP_FRONT - 1.25), Vector3(2.80, 0.05, 0.12), wm.cool_glow)
	_add_night_lamp(Vector3(mid, 5.75, SHOP_FRONT - 1.25), Color("#e2f1f8"), 0.95, 6.4)
	for rack_x: float in [left + 1.65, mid + 0.25, right - 1.55]:
		var rz := SHOP_FRONT - 1.95
		for sx: float in [-0.72, 0.72]:
			bar(Vector3(rack_x + sx, 4.20, rz - 0.28), Vector3(rack_x + sx, 6.02, rz - 0.28), 0.036, wm.stock_rack)
			bar(Vector3(rack_x + sx, 4.20, rz + 0.28), Vector3(rack_x + sx, 6.02, rz + 0.28), 0.036, wm.stock_rack)
		for tier in range(3):
			var ty := 4.46 + float(tier) * 0.56
			block(Vector3(rack_x, ty, rz), Vector3(1.52, 0.04, 0.62), wm.stock_rack)
			for c in range(3):
				var cx := rack_x - 0.46 + float(c) * 0.46
				var ch := 0.28 + ((c + tier) % 2) * 0.10
				block(Vector3(cx, ty + ch * 0.5 + 0.02, rz), Vector3(0.38, ch, 0.44), wm.cardboard)
	var pile_x := left + 1.45
	var pile_z := SHOP_FRONT - 0.78
	block(Vector3(pile_x, 4.44, pile_z), Vector3(0.58, 0.48, 0.52), wm.cardboard)
	block(Vector3(pile_x + 0.62, 4.40, pile_z + 0.06), Vector3(0.52, 0.40, 0.46), wm.cardboard)
	block(Vector3(pile_x + 0.06, 4.86, pile_z - 0.02), Vector3(0.46, 0.36, 0.44), wm.cardboard)
	block(Vector3(pile_x + 0.58, 4.78, pile_z + 0.04), Vector3(0.42, 0.36, 0.40), wm.cardboard)


func _phone_promo_board(at: Vector3, yaw: float, frame: String, brand_color: Color, item: Array) -> void:
	var orientation := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -0.14)
	block(at, Vector3(0.82, 1.20, 0.03), frame, orientation)
	block(at + orientation * Vector3(0.0, 0.0, 0.022), Vector3(0.74, 1.10, 0.015), wm.phone_poster_light, orientation)
	for leg_x: float in [-0.28, 0.28]:
		var top := at + orientation * Vector3(leg_x, 0.42, -0.025)
		var foot := at + orientation * Vector3(leg_x, -0.58, -0.26)
		bar(Vector3(foot.x, 0.15, foot.z), top, 0.016, paint.aluminum)
	solid(at.x - 0.39, at.x + 0.39, SHOP_FRONT + 0.26, SHOP_FRONT + 0.68)

	var model := String(item[0]).trim_suffix(" 手机")
	var lines: Array[Array] = [
		[model, 0.38, 0.105, brand_color],
		["新款手机\n惊爆价！！！", 0.12, 0.111, brand_color],
		["¥%d" % int(item[2]), -0.17, 0.215, Color("#ae261c")],
		["购机送原装膜和保护壳", -0.40, 0.062, brand_color],
	]
	for line in lines:
		var label := text_front(line[0], at + orientation * Vector3(0.0, line[1], 0.034),
			line[2], line[3], yaw, Typeface.at_weight(800))
		label.basis = orientation
		label.shaded = false


func _shop_coffee(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var door_r := left + 1.38
	_register_shop("coffee", 10.0, 24.0, "WenmingBarista", false,
		Vector3(mid + 0.55, 0.24, SHOP_FRONT - 3.05),
		Vector3(left + 0.72, 0.24, SHOP_FRONT - 0.14),
		Vector3(mid + 0.55, 0.24, SHOP_FRONT - 3.05), 0.0)
	_wm_signboard("coffee", Vector3(mid, 3.18, SHOP_FRONT + 0.10), right - left - 0.14, 0.78, 0.20,
		wm.coffee_trim, "wm_coffee", true)

	# 1F cozy timber & glass boutique cafe with animated hinged glass door
	span(left, right, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, paint.light)
	_recess_lining(left, right, 2.76, SHOP_FRONT + 0.04, SHOP_FRONT - 0.32, wm.coffee_trim)
	_add_hinged_door("coffee", Vector3(left + 0.06, 0.25, SHOP_FRONT - 0.14), door_r - (left + 0.06), 0.25, 2.68, wm.coffee_trim, -1.40, false)
	_framed_glass(door_r + 0.08, right - 0.06, 0.42, 2.68, SHOP_FRONT + 0.02, wm.coffee_trim)
	span(door_r + 0.08, right - 0.06, 0.24, 0.42, SHOP_FRONT - 0.14, SHOP_FRONT + 0.06, wm.coffee_trim)
	_entry_step(left + 0.08, door_r, SHOP_FRONT, 0.255)
	block(Vector3(mid + 0.55, 0.68, SHOP_FRONT - 2.35), Vector3(2.40, 0.88, 0.65), wm.coffee_trim)
	block(Vector3(mid + 0.55, 1.15, SHOP_FRONT - 2.35), Vector3(2.46, 0.06, 0.72), paint.light)
	block(Vector3(mid + 0.20, 1.38, SHOP_FRONT - 2.35), Vector3(0.56, 0.42, 0.42), paint.silver)
	block(Vector3(right - 1.15, 0.76, SHOP_FRONT - 0.95), Vector3(0.82, 0.05, 0.65), paint.wood)
	var board_x := right - 0.40
	var board_z := SHOP_FRONT + 0.34
	block(Vector3(board_x, 0.55, board_z), Vector3(0.46, 0.76, 0.04), wm.coffee_trim, Basis(Vector3.RIGHT, -0.14))
	var menu_lbl := text_front("Lucky\n拿铁/美式\n摩卡/卡布", Vector3(board_x, 0.57, board_z + 0.032), 0.066, Color("#ebe1cc"))
	menu_lbl.rotation.x = -0.14
	solid(board_x - 0.26, board_x + 0.26, SHOP_FRONT + 0.08, SHOP_FRONT + 0.54)
	_wm_ceiling_bulb("coffee", Vector3(mid, 2.60, SHOP_FRONT - 1.15), Vector3(1.85, 0.045, 0.12), Color("#ffda74"), 1.65)
	_add_shop_light("coffee", Vector3(mid, 2.28, SHOP_FRONT - 1.15), Color("#ffcd62"), 1.75, 5.8)

	# 2F cozy cafe seating bay (NO 2F signboard!)
	span(left, right, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, paint.tile)
	span(left, right, 6.26, F2_TOP, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, wm.coffee_trim)
	_add_lit_window_panel("coffee", Vector3(mid, 5.28, SHOP_FRONT - 1.36), Vector3(right - left - 0.14, 1.92, 0.12),
		Color("#ffd168"), Color("#3c3934"), 1.25)
	_framed_glass(left + 0.04, right - 0.04, 4.30, 6.26, SHOP_FRONT - 0.02, wm.coffee_trim)
	block(Vector3(mid, 5.28, SHOP_FRONT + 0.02), Vector3(0.055, 1.94, 0.07), wm.coffee_trim)
	_add_shop_light("coffee", Vector3(mid, 5.42, SHOP_FRONT - 0.65), Color("#ffcd62"), 1.45, 5.4)


func _add_diner_chochin(at: Vector3, scale_v: Vector3, is_red: bool, text_str: String = "") -> void:
	bar(Vector3(at.x, at.y + 0.22 * scale_v.y, at.z), Vector3(at.x, 2.75, at.z), 0.012, wm.diner_dark)
	var lit_c := Color("#ff2a06") if is_red else Color("#ffa022")
	var dark_c := Color("#6a1206") if is_red else Color("#784812")
	_add_wm_lit_mesh("diner", MeshKit.hotpot_lantern_body_mesh(), at,
		wm.diner_lantern_red if is_red else wm.diner_lantern_amber,
		lit_c, dark_c, 1.18 if is_red else 1.45, 0.16, scale_v, false)
	var trim := MeshInstance3D.new()
	trim.mesh = MeshKit.hotpot_lantern_trim_mesh()
	trim.position = at
	trim.scale = scale_v
	trim.material_override = materials[wm.diner_dark]
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	section.add_child(trim)
	if not text_str.is_empty():
		var lbl := text_front(text_str, at + Vector3(0.0, 0.01, 0.212 * scale_v.z), 0.088 * scale_v.y,
			Color("#15110e"), 0.0, Typeface.at_weight(820))
		lbl.line_spacing = -10.0


func _shop_late_diner(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	_register_shop("diner", 12.0, 2.0, "", false,
		Vector3(mid, 0.28, SHOP_FRONT - 1.5),
		Vector3(mid, 0.28, SHOP_FRONT),
		Vector3(mid, 0.28, SHOP_FRONT), 0.0)

	# Pine fascia with raised battens and dimensional lettering.
	var sign_l := x0 - 0.08
	var sign_r := x1 + 0.14
	var sign_mid := (sign_l + sign_r) * 0.5
	rounded_span(sign_l, sign_r, 2.78, 4.10, SHOP_FRONT - 0.04, SHOP_FRONT + 0.42, 0.015, wm.diner_pine)
	rounded_span(sign_l - 0.02, sign_r + 0.02, 4.04, 4.12, SHOP_FRONT - 0.04, SHOP_FRONT + 0.46, 0.010, wm.diner_wood)
	rounded_span(sign_l - 0.02, sign_r + 0.02, 2.75, 2.83, SHOP_FRONT - 0.04, SHOP_FRONT + 0.46, 0.010, wm.diner_wood)
	span(sign_l, sign_r, 2.73, 2.78, SHOP_FRONT + 0.02, SHOP_FRONT + 0.43, wm.diner_wood)
	var slat_n := maxi(28, roundi((sign_r - sign_l) / 0.115))
	for si in range(slat_n + 1):
		var sx := lerpf(sign_l + 0.06, sign_r - 0.06, float(si) / float(slat_n))
		block(Vector3(sx, 3.44, SHOP_FRONT + 0.428), Vector3(0.032, 1.20, 0.024), wm.diner_slat)

	# Sculpted 3D BrushSign channel title "深夜食堂" + smaller crimson secondary chain subtext on right
	var title_tm := TextMesh.new()
	title_tm.text = "深 夜 食 堂"
	title_tm.font = BrushSign
	title_tm.font_size = 72
	title_tm.pixel_size = 0.56 / 72.0
	title_tm.depth = 0.046
	var title_ret := MeshInstance3D.new()
	title_ret.mesh = title_tm
	title_ret.position = Vector3(sign_l + 1.65, 3.46, SHOP_FRONT + 0.452)
	title_ret.material_override = materials[wm.diner_dark]
	section.add_child(title_ret)
	var cap_tm := TextMesh.new()
	cap_tm.text = "深 夜 食 堂"
	cap_tm.font = BrushSign
	cap_tm.font_size = 72
	cap_tm.pixel_size = 0.55 / 72.0
	cap_tm.depth = 0.018
	_add_wm_lit_mesh("diner", cap_tm, Vector3(sign_l + 1.65, 3.46, SHOP_FRONT + 0.478),
		wm.hp_ceramic, Color("#ffe0a3"), Color("#392310"), 1.30, 0.10)

	var sub_tm := TextMesh.new()
	sub_tm.text = "上市连锁品牌"
	sub_tm.font = Typeface.at_weight(750)
	sub_tm.font_size = 48
	sub_tm.pixel_size = 0.155 / 48.0
	sub_tm.depth = 0.020
	_add_wm_lit_mesh("diner", sub_tm, Vector3(sign_r - 1.38, 3.16, SHOP_FRONT + 0.458),
		wm.diner_poster_red, Color("#e8261a"), Color("#6d1812"), 1.05, 0.14)
	# Top canopy floodlights washing down onto slatted signboard
	for sp_x: float in [sign_l + 1.05, sign_mid + 0.10, sign_r - 0.95]:
		bar(Vector3(sp_x, 4.10, SHOP_FRONT + 0.34), Vector3(sp_x, 4.22, SHOP_FRONT + 0.62), 0.016, paint.iron)
		var hood := BoxMesh.new()
		hood.size = Vector3(0.14, 0.05, 0.12)
		_add_wm_lit_mesh("diner", hood, Vector3(sp_x, 4.20, SHOP_FRONT + 0.64),
			paint.bulb, Color("#fff0b8"), Color("#6a5e48"), 1.65, 0.12, Vector3.ONE, false)

	# Pine-clad walls frame the recessed entrance.
	var zone_p0 := x0 + 1.04
	var portal_r := x0 + 3.58
	span(x0, x1 + 0.08, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, paint.cement)
	span(x0, zone_p0 + 0.08, 0.24, 2.78, SHOP_FRONT - 0.22, SHOP_FRONT - 0.02, wm.diner_pine)
	span(portal_r - 0.08, x1 + 0.08, 0.24, 2.78, SHOP_FRONT - 0.22, SHOP_FRONT - 0.02, wm.diner_pine)
	span(zone_p0, portal_r, 0.24, 2.78, SHOP_FRONT - 0.42, SHOP_FRONT - 0.28, wm.diner_wood)
	for wall: Vector2 in [Vector2(x0 + 0.20, zone_p0 - 0.12), Vector2(portal_r + 0.20, x1 + 0.08)]:
		var plank_count := maxi(1, roundi((wall.y - wall.x) / 0.17))
		for plank in range(1, plank_count):
			var seam_x := lerpf(wall.x, wall.y, float(plank) / float(plank_count))
			block(Vector3(seam_x, 1.50, SHOP_FRONT - 0.018), Vector3(0.009, 2.50, 0.012), wm.diner_wood)


	# Cedar posts and menu boards flank the entrance.
	rounded_span(x0 - 0.08, x0 + 0.20, 0.24, 2.76, SHOP_FRONT - 0.10, SHOP_FRONT + 0.14, 0.012, wm.diner_wood)
	rounded_span(zone_p0 - 0.12, zone_p0 + 0.06, 0.24, 2.76, SHOP_FRONT - 0.08, SHOP_FRONT + 0.14, 0.012, wm.diner_wood)
	# Warm wall lantern sconce on far left pier
	var sconce_m := BoxMesh.new()
	sconce_m.size = Vector3(0.10, 0.16, 0.08)
	_add_wm_lit_mesh("diner", sconce_m, Vector3(x0 + 0.06, 2.18, SHOP_FRONT + 0.16),
		paint.bulb, Color("#ffe8a4"), Color("#6a5e48"), 1.75, 0.15, Vector3.ONE, false)
	# Stacked twin chalkboards on left recessed bay
	var cb_x := lerpf(x0 + 0.20, zone_p0 - 0.12, 0.5)
	for cb_y: float in [1.70, 1.00]:
		block(Vector3(cb_x, cb_y, SHOP_FRONT + 0.03), Vector3(0.64, 0.62, 0.04), wm.hotpot_wood)
		block(Vector3(cb_x, cb_y, SHOP_FRONT + 0.055), Vector3(0.56, 0.54, 0.015), wm.diner_dark)
		text_front("烧烤 · 刺身\n豚骨拉面 ¥28" if cb_y > 1.4 else "关东煮 ¥18\n寿喜锅 ¥52",
			Vector3(cb_x, cb_y + 0.06, SHOP_FRONT + 0.068), 0.056, Color("#e8e2d2"), 0.0, Typeface.at_weight(650))
		block(Vector3(cb_x + 0.14, cb_y - 0.14, SHOP_FRONT + 0.066), Vector3(0.18, 0.11, 0.008), wm.hp_meat_marble)

	# Center portal (zone_p0 .. portal_r = 2.54m wide): left warm pine plank wall + right 3x4 cedar grid sliding shoji door
	var door_split := lerpf(zone_p0 + 0.08, portal_r - 0.08, 0.50)
	_recess_lining(zone_p0 + 0.06, portal_r - 0.06, 2.72, SHOP_FRONT + 0.10, SHOP_FRONT - 0.30, wm.diner_wood)
	# Solid vertical honey-pine wall planks (left half)
	span(zone_p0 + 0.06, door_split, 0.28, 2.68, SHOP_FRONT - 0.14, SHOP_FRONT - 0.02, wm.diner_pine)
	for pi in range(8):
		var px := lerpf(zone_p0 + 0.14, door_split - 0.06, float(pi) / 7.0)
		block(Vector3(px, 1.48, SHOP_FRONT - 0.015), Vector3(0.012, 2.38, 0.014), wm.diner_wood)
	var sign_px := lerpf(zone_p0 + 0.06, door_split, 0.72)
	block(Vector3(sign_px, 1.62, SHOP_FRONT + 0.012), Vector3(0.11, 0.34, 0.022), wm.hotpot_wood)
	text_front("营\n业\n中", Vector3(sign_px, 1.62, SHOP_FRONT + 0.026), 0.058, Color("#f2e4c2"), 0.0, Typeface.at_weight(750))
	# Asymmetrical wood-grid sliding door with backlit warm translucent interior panes (right half!)
	var d_inner_l := door_split + 0.02
	var d_inner_r := portal_r - 0.08
	var d_mid := (d_inner_l + d_inner_r) * 0.5
	var d_glass := BoxMesh.new()
	d_glass.size = Vector3(d_inner_r - d_inner_l - 0.08, 2.30, 0.03)
	_add_wm_lit_mesh("diner", d_glass, Vector3(d_mid, 1.46, SHOP_FRONT - 0.09),
		wm.warm_glow, Color("#ffd174"), Color("#3e3120"), 1.35, 0.22, Vector3.ONE, false)
	for gx: float in [d_inner_l + 0.04, lerpf(d_inner_l, d_inner_r, 0.35), lerpf(d_inner_l, d_inner_r, 0.67), d_inner_r - 0.04]:
		block(Vector3(gx, 1.46, SHOP_FRONT - 0.055), Vector3(0.048, 2.36, 0.055), wm.diner_pine)
	for gy: float in [0.34, 0.90, 1.48, 2.04, 2.60]:
		block(Vector3(d_mid, gy, SHOP_FRONT - 0.055), Vector3(d_inner_r - d_inner_l, 0.048, 0.055), wm.diner_pine)
	# Natural linen noren curtain with dark brush lettering.
	var noren_l := zone_p0 + 0.42
	var noren_r := portal_r - 0.18
	bar(Vector3(noren_l - 0.06, 2.54, SHOP_FRONT + 0.04), Vector3(noren_r + 0.06, 2.54, SHOP_FRONT + 0.04), 0.018, wm.diner_wood)
	var noren_chars := ["居", "酒", "屋"]
	for ni in range(3):
		var nx := lerpf(noren_l + 0.24, noren_r - 0.24, float(ni) / 2.0)
		block(Vector3(nx, 2.26, SHOP_FRONT + 0.05), Vector3(0.50, 0.52, 0.020), wm.diner_noren)
		text_front(noren_chars[ni], Vector3(nx, 2.26, SHOP_FRONT + 0.064), 0.17, Color("#53351e"), 0.0, BrushSign)

	# The right bay holds the red poster, menu board, and planters.
	rounded_span(portal_r - 0.04, portal_r + 0.20, 0.24, 2.76, SHOP_FRONT - 0.08, SHOP_FRONT + 0.12, 0.012, wm.diner_wood)
	var post_box := BoxMesh.new()
	post_box.size = Vector3(0.72, 1.42, 0.06)
	_add_wm_lit_mesh("diner", post_box, Vector3(portal_r + 0.62, 1.42, SHOP_FRONT + 0.04),
		wm.diner_poster_red, Color("#dc2e20"), Color("#5c1812"), 1.10, 0.22, Vector3.ONE, false)
	block(Vector3(portal_r + 0.62, 1.12, SHOP_FRONT + 0.075), Vector3(0.56, 0.26, 0.012), wm.hp_ceramic)
	text_front("深夜营业 · 热菜烧烤", Vector3(portal_r + 0.62, 1.72, SHOP_FRONT + 0.075), 0.065, Color("#fff2da"), 0.0, Typeface.at_weight(750))
	# Timber A-frame menu board on the entrance deck.
	var ab_x := portal_r + 0.60
	var ab_rot := Basis(Vector3.UP, -0.22) * Basis(Vector3.RIGHT, -0.18)
	block(Vector3(ab_x, 0.72, SHOP_FRONT + 0.36), Vector3(0.52, 0.80, 0.035), wm.diner_wood, ab_rot)
	var ab_glow := BoxMesh.new()
	ab_glow.size = Vector3(0.44, 0.66, 0.014)
	var ab_inst := _add_wm_lit_mesh("diner", ab_glow, Vector3(ab_x, 0.72, SHOP_FRONT + 0.36) + ab_rot * Vector3(0.0, 0.0, 0.022),
		wm.diner_dark, Color("#563829"), Color("#36281e"), 0.95, 0.15, Vector3.ONE, false)
	ab_inst.basis = ab_rot
	var ab_lbl := _add_wm_lit_label("diner", "招牌必点\n寿喜锅\n炭火烤串",
		Vector3(ab_x, 0.74, SHOP_FRONT + 0.36) + ab_rot * Vector3(0.0, 0.0, 0.034),
		0.075, Color("#fff1d4"), 0.0, 750)
	ab_lbl.rotation.y = -0.22
	ab_lbl.rotation.x = -0.18

	# Hanging green plants & white menu board on far right corner
	for px: float in [x1 - 0.30, x1 - 0.64]:
		primitive(MeshKit.ceramic_pot_mesh(0.15, 0.10, 0.26), Vector3(px, 0.30, SHOP_FRONT + 0.44), wm.hp_ceramic)
		build_shrub_mound(Vector3(px, 0.66, SHOP_FRONT + 0.44), Vector3(0.52, 0.56, 0.48), wm.foliage_a, "", 5210 + roundi(px * 10.0))

	# 3. Festive glowing Izakaya Chochin Lanterns ("灯笼") + warm soffit canopy glow
	_add_diner_chochin(Vector3(cb_x, 2.26, SHOP_FRONT + 0.28), Vector3(1.16, 1.36, 1.16), true, "居\n酒\n屋")
	_add_diner_chochin(Vector3(portal_r + 0.04, 2.26, SHOP_FRONT + 0.28), Vector3(1.06, 1.24, 1.06), true, "居\n酒\n屋")
	for li in range(3):
		var lx := lerpf(portal_r + 0.68, x1 - 0.14, float(li) / 2.0)
		_add_diner_chochin(Vector3(lx, 2.22, SHOP_FRONT + 0.30), Vector3(0.86, 0.98, 0.86), li == 1, "寿\n司" if li == 1 else "")

	var soffit_glow := BoxMesh.new()
	soffit_glow.size = Vector3(sign_r - sign_l - 0.40, 0.03, 0.08)
	_add_wm_lit_mesh("diner", soffit_glow, Vector3(sign_mid, 2.72, SHOP_FRONT + 0.24),
		paint.bulb, Color("#ffd168"), Color("#6b593c"), 1.65, 0.14, Vector3.ONE, false)

	# 4. Full-width wooden entrance step platform ("门口的台阶") spanning portal & right display bay
	var step_l := zone_p0 - 0.10
	var step_r := x1 + 0.02
	span(step_l, step_r, 0.15, 0.23, SHOP_FRONT - 0.08, SHOP_FRONT + 0.56, wm.diner_wood)
	rounded_span(step_l - 0.04, step_r + 0.04, 0.23, 0.30, SHOP_FRONT - 0.14, SHOP_FRONT + 0.64, 0.012, wm.diner_pine)
	for sj in range(3):
		var sz := SHOP_FRONT + 0.12 + float(sj) * 0.17
		span(step_l, step_r, 0.296, 0.303, sz - 0.005, sz + 0.005, wm.diner_wood)
	var step_glow := BoxMesh.new()
	step_glow.size = Vector3(step_r - step_l - 0.20, 0.025, 0.04)
	_add_wm_lit_mesh("diner", step_glow, Vector3((step_l + step_r) * 0.5, 0.215, SHOP_FRONT + 0.58),
		paint.bulb, Color("#ffca5a"), Color("#564834"), 1.35, 0.08, Vector3.ONE, false)
	entry_treads[Rect2(step_l - 0.04, SHOP_FRONT + 0.05, step_r - step_l + 0.08, 0.62)] = 0.30

	# Warm light across the pale timber and entrance.
	_add_shop_light("diner", Vector3(lerpf(zone_p0, portal_r, 0.5), 2.32, SHOP_FRONT + 0.55), Color("#ffc65a"), 1.95, 7.4)
	_add_shop_light("diner", Vector3(portal_r + 0.85, 2.28, SHOP_FRONT + 0.48), Color("#ffa034"), 1.35, 5.6)
	_add_shop_light("diner", Vector3(sign_mid, 3.85, SHOP_FRONT + 0.95), Color("#ffd278"), 1.25, 5.4)

	# 2F wooden-mullion dining window + subtle exterior iron window grille above signboard (matching top of photo!)
	span(left, right, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, wm.diner_pine)
	span(left, right, 6.26, F2_TOP, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, wm.diner_wood)
	_add_lit_window_panel("diner", Vector3(mid, 5.28, SHOP_FRONT - 1.36), Vector3(right - left - 0.14, 1.92, 0.12),
		Color("#ffd168"), Color("#32302c"), 0.80)
	_framed_glass(left + 0.04, right - 0.04, 4.30, 6.26, SHOP_FRONT - 0.02, wm.diner_wood)
	for m in range(1, 5):
		var mx := lerpf(left + 0.04, right - 0.04, float(m) / 5.0)
		block(Vector3(mx, 5.28, SHOP_FRONT + 0.02), Vector3(0.052, 1.94, 0.07), wm.diner_wood)
	# Steel AC balcony cage protruding cleanly on 2F center matching photo top
	block(Vector3(mid - 0.45, 4.32, SHOP_FRONT + 0.24), Vector3(1.15, 0.06, 0.46), paint.cement)
	for gi in range(6):
		var gx := lerpf(mid - 0.96, mid + 0.06, float(gi) / 5.0)
		bar(Vector3(gx, 4.35, SHOP_FRONT + 0.44), Vector3(gx, 5.15, SHOP_FRONT + 0.44), 0.012, paint.iron)
	bar(Vector3(mid - 0.98, 5.15, SHOP_FRONT + 0.44), Vector3(mid + 0.08, 5.15, SHOP_FRONT + 0.44), 0.014, paint.iron)
	_add_shop_light("diner", Vector3(mid, 5.42, SHOP_FRONT - 0.65), Color("#ffc95a"), 1.45, 5.4)


func _wenming_street_props() -> void:
	begin_section(self, "WenmingRoadProps")
	# Street trees in granite tree-pits using the same crisp hand-inked leaf-spray foliage as 商贸街
	var leaf_keys: Array[String] = [
		foliage_card_material("WmLeaf0", Color("#525f49")),
		foliage_card_material("WmLeaf1", Color("#59654c")),
		foliage_card_material("WmLeaf2", Color("#626c53")),
		foliage_card_material("WmLeaf3", Color("#727951")),
		foliage_card_material("WmLeaf4", Color("#485844")),
	]
	var foliage: Dictionary = {}
	for lk: String in leaf_keys:
		foliage[lk] = []
	var tree_xs: Array[float] = [-36.2, -13.2, 18.0, 40.4]
	for tx: float in tree_xs:
		_street_tree(Vector2(tx, Layout.WENMING_ROAD_NORTH - 1.18), 4.45, leaf_keys, foliage)
	var spray := _leaf_spray()
	for lk: String in leaf_keys:
		var masses: Array = foliage[lk]
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.mesh = spray
		mesh.instance_count = masses.size()
		for i in range(masses.size()):
			mesh.set_instance_transform(i, masses[i] as Transform3D)
		var crowns := MultiMeshInstance3D.new()
		crowns.name = "%sCrowns" % lk
		crowns.multimesh = mesh
		crowns.material_override = materials[lk]
		section.add_child(crowns)
	# Neat stone-rimmed rectangular flower planters along the widened Wenming Road curb (small-radius rounded stone rims)
	var planter_xs: Array[float] = [-24.0, -3.0, 10.2, 28.4]
	for px: float in planter_xs:
		var pz := Layout.WENMING_ROAD_NORTH - 1.05
		rounded_block(Vector3(px, 0.35, pz), Vector3(2.35, 0.40, 0.72), 0.028, wm.curb)
		rounded_block(Vector3(px, 0.52, pz), Vector3(2.14, 0.10, 0.54), 0.018, wm.riverbed)
		for k in range(3):
			var kx := px - 0.68 + float(k) * 0.68
			build_shrub_mound(Vector3(kx, 0.55, pz), Vector3(0.86, 0.72, 0.62),
				wm.foliage_b if k % 2 == 0 else wm.foliage_a, wm.petal_pink if k == 1 else "", 3319 + k * 29)
		solid(px - 1.22, px + 1.22, pz - 0.40, pz + 0.40)

	# Three parked cars neatly inside the curbside marked roadside parking bays (on the road!)
	var park_z := Layout.WENMING_ROAD_NORTH + 1.22
	_parked_sedan(Vector3(-26.2, 0.018, park_z), Color("#636a70"), 0.0)
	_parked_sedan(Vector3(11.3, 0.018, park_z), Color("#aca596"), PI)
	_parked_sedan(Vector3(33.8, 0.018, park_z), Color("#596671"), 0.0)

	# Modern dark-steel Wenming Road streetlamps along BOTH North & South curbs
	for lx: float in [-32.5, -18.0, -3.5, 11.0, 25.5, 40.0]:
		var base := Vector3(lx, 0.15, Layout.WENMING_ROAD_SOUTH + 0.30)
		build_streetlight(base, 5.85, 1.28, paint.iron, paint.bulb, 0.0)
		solid(lx - 0.10, lx + 0.10, base.z - 0.10, base.z + 0.10)
	for lx: float in [-28.8, -8.2, 4.0, 22.8, 35.5]:
		var base_n := Vector3(lx, 0.15, Layout.WENMING_ROAD_NORTH - 0.25)
		build_streetlight(base_n, 5.85, 1.28, paint.iron, paint.bulb, PI)
		solid(lx - 0.10, lx + 0.10, base_n.z - 0.10, base_n.z + 0.10)

	# Riverside benches & sorted bins along the Wenming Road promenade
	for bx: float in [-28.0, 2.0, 22.0]:
		build_slatted_bench(Vector3(bx, 0.15, Layout.RIVER_SOUTH_EDGE + 1.10), 0.0, paint.wood, paint.iron)
	for tb_x: float in [-18.5, 16.5]:
		build_corner_trash_bin(Vector3(tb_x, 0.15, Layout.WENMING_ROAD_NORTH - 1.08), 0.0, wm.vivo_blue, wm.foliage_a, paint.dark, paint.silver)

	# Wenming Road blue street nameplate post near the east intersection
	var pole := Vector3(46.8, 0.15, Layout.WENMING_ROAD_NORTH - 0.60)
	tube(pole, pole + Vector3.UP * 3.10, 0.075, paint.silver)
	beveled_panel(pole + Vector3(0, 2.86, 0.06), Vector3(1.18, 0.34, 0.06), 0.015, wm.vivo_blue)
	text_front("文明路", pole + Vector3(0, 2.86, 0.105), 0.21, Color("#eee8d8"))
	solid(pole.x - 0.08, pole.x + 0.08, pole.z - 0.08, pole.z + 0.08)
	finish_section()


func _parked_sedan(at: Vector3, color: Color, yaw: float) -> void:
	build_sedan(at, color, yaw, false, wm.car_glass, paint.iron, paint.dark,
		wm.rubber, paint.silver, wm.white, wm.car_red, wm.vivo_blue)
	solid(at.x - 2.12, at.x + 2.12, at.z - 0.90, at.z + 0.90)


func _leaf_spray() -> ArrayMesh:
	return build_leaf_spray_mesh(2287)


func _street_tree(at: Vector2, height: float, leaves: Array[String], foliage: Dictionary) -> void:
	build_organic_tree(at, height, leaves, foliage, wm.bark, random, 0.16, wm.riverbed, wm.curb)
