@tool
extends "res://street/street_shop_models.gd"

const Layout = preload("res://street/street_layout.gd")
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
		"hotpot_stone": ink("WmHotpotArchStone", Color("#8c867c"), 10, 0.26),
		"hotpot_wood": ink("WmHotpotTimber", Color("#634937"), 5, 0.24),
		"warm_glow": ink("WmWarmInteriorGlow", Color("#dfba7f"), 0, 0.10),
		"cool_glow": ink("WmCoolFluorescent", Color("#dce8ec"), 0, 0.08),
		"flower_sign": ink("WmFlowerSage", Color("#809583"), 8, 0.20),
		"bakery_sign": ink("WmBakeryBeige", Color("#b89f7d"), 8, 0.20),
		"hunan_stone": ink("WmHunanSlate", Color("#474a4d"), 10, 0.24),
		"hunan_wood": ink("WmHunanTimber", Color("#5c4435"), 5, 0.24),
		"vivo_blue": ink("WmVivoBlue", Color("#3f6f97"), 8, 0.18),
		"oppo_green": ink("WmOppoGreen", Color("#4c825d"), 8, 0.18),
		"phone_white": ink("WmPhoneWhite", Color("#dbd7cd"), 0, 0.14),
		"stock_rack": ink("WmStockRackSteel", Color("#7d8284"), 9, 0.20),
		"cardboard": ink("WmStockCarton", Color("#a98d68"), 11, 0.22),
		"coffee_sign": ink("WmCoffeeCream", Color("#b9a180"), 8, 0.20),
		"coffee_trim": ink("WmCoffeeEspresso", Color("#564134"), 5, 0.22),
		"diner_wood": ink("WmDinerCedar", Color("#7a5940"), 5, 0.26),
		"diner_noren": ink("WmDinerNoren", Color("#d7cfc0"), 6, 0.22),
		"lantern": ink("WmLanternGlow", Color("#e8c179"), 8, 0.10),
		"foliage_a": ink("WmFoliageA", Color("#54664a"), 12, 0.26),
		"foliage_b": ink("WmFoliageB", Color("#627255"), 12, 0.26),
		"bark": ink("WmTreeBark", Color("#787061"), 5, 0.36),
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
	materials[wm.warm_glow].set_shader_parameter("glow", 0.65)
	materials[wm.cool_glow].set_shader_parameter("glow", 0.72)
	materials[wm.lantern].set_shader_parameter("glow", 0.90)
	materials[paint.bulb].set_shader_parameter("glow", 0.75)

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
	if at.y >= Layout.RIVER_NORTH_EDGE - 0.15 and at.y <= 50.40:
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


func _wenming_street_ground() -> void:
	begin_section(self, "WenmingRoadGround")
	var east_link := Layout.JUNCTION_WEST
	var walk_east := Layout.JUNCTION_WEST - 2.42
	var west_end := Layout.ROAD_END_WEST
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST
	# South riverbank promenade behind the 14-bay shops + West & East side plazas connecting to Wenming Road
	span(wr_e, walk_east, -0.06, 0.15, Layout.RIVER_SOUTH_EDGE, SHOP_REAR + 0.10, wm.promenade)
	span(-41.0, ROW_X0 + 0.05, -0.06, 0.15, SHOP_REAR, Layout.WENMING_ROAD_NORTH, wm.paving)
	span(ROW_X1 - 0.05, walk_east, -0.06, 0.15, SHOP_REAR, Layout.WENMING_ROAD_NORTH, wm.paving)
	# Widened 6.5m paved north sidewalk of Wenming Road (z = 30.35 .. 36.85), split at West North-South Road
	span(west_end, wr_w, -0.06, 0.15, SHOP_FRONT - 0.05, Layout.WENMING_ROAD_NORTH, wm.paving)
	span(wr_e, walk_east, -0.06, 0.15, SHOP_FRONT - 0.05, Layout.WENMING_ROAD_NORTH, wm.paving)
	span(west_end, wr_w, 0.015, 0.158, Layout.WENMING_ROAD_NORTH - 0.22, Layout.WENMING_ROAD_NORTH, wm.curb)
	span(wr_e, walk_east, 0.015, 0.158, Layout.WENMING_ROAD_NORTH - 0.22, Layout.WENMING_ROAD_NORTH, wm.curb)
	# Wenming Road asphalt carriageway (z = 36.85 .. 46.45) connecting straight into Xinghua Road & West Road
	span(west_end, east_link, -0.14, 0.00, Layout.WENMING_ROAD_NORTH, Layout.WENMING_ROAD_SOUTH, wm.road)
	# South sidewalk of Wenming Road (z = 46.45 .. 50.30)
	span(west_end, wr_w, -0.06, 0.15, Layout.WENMING_ROAD_SOUTH, 50.30, wm.paving)
	span(wr_e, walk_east, -0.06, 0.15, Layout.WENMING_ROAD_SOUTH, 50.30, wm.paving)
	span(west_end, wr_w, 0.015, 0.158, Layout.WENMING_ROAD_SOUTH, Layout.WENMING_ROAD_SOUTH + 0.22, wm.curb)
	span(wr_e, walk_east, 0.015, 0.158, Layout.WENMING_ROAD_SOUTH, Layout.WENMING_ROAD_SOUTH + 0.22, wm.curb)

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
	# Low decorative south boundary wall/hedge along z = 49.85 to frame the street cleanly
	span(-72.0, walk_east - 1.0, 0.15, 0.58, 49.65, 50.10, wm.stone_wall)
	span(-72.0, walk_east - 1.0, 0.58, 0.92, 49.72, 50.04, wm.foliage_a)
	solid(-72.0, walk_east - 1.0, 49.60, 50.15)
	finish_section()


func _wenming_commercial_row() -> void:
	begin_section(self, "WenmingRoadNorthShops")
	# Register cutaway cover so FollowCamera reveals the player smoothly when walking along the south riverbank
	camera_covers[section] = AABB(
		Vector3(ROW_X0 - 0.35, 0.15, SHOP_REAR - 0.35),
		Vector3(ROW_X1 - ROW_X0 + 0.70, ROOF_TOP + 0.45, SHOP_FRONT - SHOP_REAR + 0.90)
	)

	# Structural shell: rear wall, end gables, floor slab between 1F & 2F, solid 2F roof slab & parapet
	span(ROW_X0, ROW_X1, 0.15, F2_TOP, SHOP_REAR, SHOP_REAR + 0.32, paint.cream)
	span(ROW_X0, ROW_X0 + 0.30, 0.15, F2_TOP, SHOP_REAR, SHOP_FRONT, paint.cream)
	span(ROW_X1 - 0.30, ROW_X1, 0.15, F2_TOP, SHOP_REAR, SHOP_FRONT, paint.cream)
	span(ROW_X0, ROW_X1, F1_TOP - 0.16, F1_TOP + 0.08, SHOP_REAR, SHOP_FRONT + 0.05, paint.cement)
	# Solid continuous concrete roof across ALL 14 bays (including above vivo/OPPO stockroom)
	span(ROW_X0 - 0.08, ROW_X1 + 0.08, F2_TOP - 0.10, F2_TOP + 0.14, SHOP_REAR - 0.08, SHOP_FRONT + 0.08, paint.roof)
	# Parapet walls around the flat roof
	span(ROW_X0 - 0.08, ROW_X1 + 0.08, F2_TOP + 0.14, ROOF_TOP, SHOP_REAR - 0.08, SHOP_REAR + 0.24, paint.cement)
	span(ROW_X0 - 0.08, ROW_X1 + 0.08, F2_TOP + 0.14, ROOF_TOP, SHOP_FRONT - 0.24, SHOP_FRONT + 0.08, paint.cement)
	span(ROW_X0 - 0.08, ROW_X0 + 0.24, F2_TOP + 0.14, ROOF_TOP, SHOP_REAR, SHOP_FRONT, paint.cement)
	span(ROW_X1 - 0.24, ROW_X1 + 0.08, F2_TOP + 0.14, ROOF_TOP, SHOP_REAR, SHOP_FRONT, paint.cement)
	span(ROW_X0 - 0.12, ROW_X1 + 0.12, ROOF_TOP, ROOF_TOP + 0.08, SHOP_REAR - 0.12, SHOP_FRONT + 0.12, wm.curb)

	# Signature continuous pitched grey-tile eave cornice along the entire 2F frontage (matching concept art)
	var eave_pitch := Basis(Vector3.RIGHT, 0.42)
	var row_mid := (ROW_X0 + ROW_X1) * 0.5
	var row_w := ROW_X1 - ROW_X0 + 0.64
	block(Vector3(row_mid, F2_TOP - 0.02, SHOP_FRONT + 0.34), Vector3(row_w, 0.10, 0.72), wm.eave_tile, eave_pitch)
	var tile_ribs := int(row_w / 0.28)
	for i in range(tile_ribs + 1):
		var rx := lerpf(ROW_X0 - 0.26, ROW_X1 + 0.26, float(i) / float(tile_ribs))
		block(Vector3(rx, F2_TOP + 0.03, SHOP_FRONT + 0.34), Vector3(0.042, 0.048, 0.70), wm.eave_tile, eave_pitch)
	# Subtle rooftop skylights & kitchen exhaust housings
	for sx: float in [_bx(2) + 0.4, _bx(12) + 2.2]:
		block(Vector3(sx, F2_TOP + 0.24, SHOP_REAR + 2.2), Vector3(1.85, 0.22, 1.35), paint.cement)
		block(Vector3(sx, F2_TOP + 0.36, SHOP_REAR + 2.2), Vector3(1.55, 0.05, 1.05), paint.glass)
	for hx: float in [_bx(1) + 2.0, _bx(8) + 2.6]:
		block(Vector3(hx, F2_TOP + 0.36, SHOP_REAR + 1.8), Vector3(1.55, 0.48, 1.10), paint.silver)

	# Structural bay dividing piers & interior partition walls between tenants
	for b in range(15):
		var px := _bx(b)
		if b in [0, 4, 5, 7, 10, 12, 13, 14]:
			span(px - 0.18, px + 0.18, 0.15, F1_TOP, SHOP_REAR + 0.30, SHOP_FRONT + 0.06, paint.tile)
		if b in [0, 7, 10, 12, 13, 14]:
			span(px - 0.18, px + 0.18, F1_TOP, F2_TOP, SHOP_REAR + 0.30, SHOP_FRONT + 0.06, paint.tile)

	# Rear river-facing facade detailing (so walking the riverbank behind the shops looks authentic)
	span(ROW_X0 - 0.04, ROW_X1 + 0.04, 0.15, 0.85, SHOP_REAR - 0.04, SHOP_REAR + 0.04, wm.stone_wall)
	for b in range(14):
		var cx := _bx(b) + BAY_W * 0.5
		block(Vector3(cx, 5.15, SHOP_REAR - 0.02), Vector3(2.50, 1.35, 0.08), paint.frame)
		block(Vector3(cx, 5.15, SHOP_REAR - 0.05), Vector3(2.30, 1.18, 0.04), paint.glass)
		block(Vector3(cx, 1.95, SHOP_REAR - 0.02), Vector3(1.80, 0.92, 0.08), paint.frame)
		block(Vector3(cx, 1.95, SHOP_REAR - 0.05), Vector3(1.62, 0.78, 0.04), paint.glass)

	# === STRICT 14-BAY TENANT LAYOUT (ALL SIGNBOARDS ON FLOOR 1 ONLY) ===
	# 1. 正宗川渝桥洞火锅: 1F bays 0..4 (4 bays) + 2F bays 0..7 (7 bays, spanning over florist & bakery!)
	_shop_hotpot(_bx(0), _bx(4), _bx(7))
	# 2. 听风花语: 1F bay 4..5 (1 bay)
	_shop_florist(_bx(4), _bx(5))
	# 3. Bread Show: 1F bays 5..7 (2 bays)
	_shop_bakery(_bx(5), _bx(7))
	# 4. 淮扬楼: 1F bays 7..10 (3 bays) + 2F bays 7..10 (3 bays) = 6 bays total!
	_shop_huaiyang(_bx(7), _bx(10))
	# 5. vivo OPPO: 1F bays 10..12 (2 bays) + 2F bays 10..12 (2 bays lit stockroom, NO 2F sign!)
	_shop_phone_store(_bx(10), _bx(12))
	# 6. Lucky coffee: 1F bay 12..13 (1 bay) + 2F bay 12..13 (1 bay)
	_shop_coffee(_bx(12), _bx(13))
	# 7. 深夜食堂: 1F bay 13..14 (1 bay) + 2F bay 13..14 (1 bay)
	_shop_late_diner(_bx(13), _bx(14))

	solid(ROW_X0 - 0.05, ROW_X1 + 0.05, SHOP_REAR - 0.05, SHOP_FRONT + 0.14)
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
		"choreo": 1.0,
		"door_prog": 1.0,
		"light_prog": 1.0,
	}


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
	mat.set_shader_parameter("tint", lit_color)
	mat.set_shader_parameter("glow", lit_glow)
	inst.material_override = mat
	dynamic_root.add_child(inst)
	(shops[shop_id].lit_mats as Array).append(mat)
	(shops[shop_id].lit_colors as Array).append(lit_color)
	(shops[shop_id].dark_colors as Array).append(dark_color)
	(shops[shop_id].lit_glows as Array).append(lit_glow)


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
	var lit_col := Color("#e8c179")
	var dark_col := Color("#5b5143")
	mat.set_shader_parameter("tint", lit_col)
	mat.set_shader_parameter("glow", 0.90)
	inst.material_override = mat
	dynamic_root.add_child(inst)
	(shops[shop_id].lit_mats as Array).append(mat)
	(shops[shop_id].lit_colors as Array).append(lit_col)
	(shops[shop_id].dark_colors as Array).append(dark_col)
	(shops[shop_id].lit_glows as Array).append(0.90)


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


func update_schedules(hour: float, delta: float, clerks_by_name: Dictionary, active_talker: Node, snap: bool = false) -> void:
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

		# Smooth interior light & window/lantern glow animation
		var eased_light := smoothstep(0.0, 1.0, light_prog)
		var lights: Array = st.lights
		var energies: Array = st.light_energies
		for i in range(lights.size()):
			(lights[i] as OmniLight3D).light_energy = float(energies[i]) * eased_light
		var lit_mats: Array = st.lit_mats
		var lit_cols: Array = st.lit_colors
		var dark_cols: Array = st.dark_colors
		var lit_glows: Array = st.lit_glows
		for i in range(lit_mats.size()):
			var mat := lit_mats[i] as ShaderMaterial
			mat.set_shader_parameter("tint", (dark_cols[i] as Color).lerp(lit_cols[i] as Color, eased_light))
			mat.set_shader_parameter("glow", float(lit_glows[i]) * eased_light)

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


func _shop_hotpot(x0: float, x1_f1: float, x1_f2: float) -> void:
	var f1_mid := (x0 + x1_f1) * 0.5
	var f1_w := x1_f1 - x0 - 0.36
	var entry_mid := x0 + BAY_W * 1.5
	_register_shop("hotpot", 10.0, 2.0, "WenmingHotpotStaff", true,
		Vector3(entry_mid, 0.24, SHOP_FRONT - 1.65),
		Vector3(entry_mid, 0.24, SHOP_FRONT - 0.22),
		Vector3(entry_mid, 0.15, SHOP_FRONT + 0.55), 0.0)
	# Larger, prominent 1st-floor signboard for 正宗川渝桥洞火锅
	var sign_z := _sign_cabinet(Vector3(f1_mid, 3.24, SHOP_FRONT + 0.14), f1_w, 0.92, 0.24, wm.hotpot_wood, wm.hotpot_sign)
	_sign_text("正宗川渝桥洞火锅", Vector3(f1_mid, 3.24, sign_z + 0.018), 0.70, Color("#f4e8cd"), "heavy", true)

	# 1F: 4 stone bridge-arch ("桥洞") bays with warm glowing hotpot dining interior
	span(x0 + 0.18, x1_f1 - 0.18, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, wm.hotpot_stone)
	span(x0 + 0.18, x1_f1 - 0.18, 0.24, 2.80, SHOP_REAR + 0.32, SHOP_FRONT - 4.80, wm.hotpot_wood)
	for b in range(4):
		var bx0 := x0 + float(b) * BAY_W
		var bx1 := bx0 + BAY_W
		var mid := (bx0 + bx1) * 0.5
		# Dressed stone piers framing each arched bay
		span(bx0 + 0.14, bx0 + 0.82, 0.15, 2.82, SHOP_FRONT - 0.55, SHOP_FRONT + 0.12, wm.hotpot_stone)
		span(bx1 - 0.82, bx1 - 0.14, 0.15, 2.82, SHOP_FRONT - 0.55, SHOP_FRONT + 0.12, wm.hotpot_stone)
		span(bx0 + 0.14, bx1 - 0.14, 2.48, 2.82, SHOP_FRONT - 0.55, SHOP_FRONT + 0.12, wm.hotpot_stone)
		# Curved stone arch voussoirs spanning the opening (characteristic "桥洞" cave arch!)
		var arch_r := 1.78
		var arch_cy := 1.15
		for seg in range(9):
			var a := lerpf(0.24, PI - 0.24, float(seg) / 8.0)
			var vx := mid + cos(a) * arch_r
			var vy := minf(2.60, arch_cy + sin(a) * 1.48)
			block(Vector3(vx, vy, SHOP_FRONT - 0.18), Vector3(0.48, 0.34, 0.62), wm.hotpot_stone,
				Basis(Vector3.BACK, a - PI * 0.5))
		if b == 1:
			# Main entrance arch: animated double glass doors swinging open/closed!
			var door_l := mid - 0.92
			var door_r := mid + 0.92
			_framed_glass(bx0 + 0.82, door_l, 0.26, 2.48, SHOP_FRONT - 0.42, wm.hotpot_wood)
			_framed_glass(door_r, bx1 - 0.82, 0.26, 2.48, SHOP_FRONT - 0.42, wm.hotpot_wood)
			_add_hinged_door("hotpot", Vector3(door_l, 0.26, SHOP_FRONT - 0.42), 0.90, 0.26, 2.46, wm.hotpot_wood, -1.32, false)
			_add_hinged_door("hotpot", Vector3(door_r, 0.26, SHOP_FRONT - 0.42), 0.90, 0.26, 2.46, wm.hotpot_wood, 1.32, true)
		else:
			_framed_glass(bx0 + 0.82, bx1 - 0.82, 0.26, 2.48, SHOP_FRONT - 0.42, wm.hotpot_wood)
		block(Vector3(mid, 0.78, SHOP_FRONT - 2.05), Vector3(1.45, 0.08, 1.10), paint.wood)
		block(Vector3(mid, 0.46, SHOP_FRONT - 2.05), Vector3(0.55, 0.58, 0.55), wm.hotpot_wood)
		for side_x: float in [-0.92, 0.92]:
			block(Vector3(mid + side_x, 0.46, SHOP_FRONT - 2.05), Vector3(0.32, 0.44, 0.96), wm.hotpot_wood)
		_cylinder(Vector3(mid, 0.88, SHOP_FRONT - 2.05), 0.24, 0.11, paint.silver)
		_add_shop_light("hotpot", Vector3(mid, 2.18, SHOP_FRONT - 1.35), Color("#f2d5a4"), 0.72, 4.2)
	_entry_step(x0 + BAY_W + 1.0, x0 + BAY_W * 2.0 - 1.0, SHOP_FRONT, 0.255)

	# 2F: 7 continuous warm-lit hotpot dining bays (bays 0..7, stretching over florist & bakery! NO 2F sign!)
	span(x0 + 0.18, x1_f2 - 0.18, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.18, SHOP_FRONT + 0.06, paint.tile)
	span(x0 + 0.18, x1_f2 - 0.18, 6.26, F2_TOP, SHOP_FRONT - 0.18, SHOP_FRONT + 0.06, wm.hotpot_wood)
	for b in range(7):
		var bx0 := x0 + float(b) * BAY_W + 0.18
		var bx1 := x0 + float(b + 1) * BAY_W - 0.18
		var mid := (bx0 + bx1) * 0.5
		_add_lit_window_panel("hotpot", Vector3(mid, 5.28, SHOP_FRONT - 1.36), Vector3(bx1 - bx0 - 0.10, 1.92, 0.12),
			Color("#dfba7f"), Color("#3e3a34"), 0.65)
		_framed_glass(bx0, bx1, 4.30, 6.26, SHOP_FRONT - 0.02, wm.hotpot_wood)
		for m in range(1, 5):
			var mx := lerpf(bx0, bx1, float(m) / 5.0)
			block(Vector3(mx, 5.28, SHOP_FRONT + 0.02), Vector3(0.055, 1.94, 0.08), wm.hotpot_wood)
		block(Vector3(mid, 4.72, SHOP_FRONT + 0.02), Vector3(bx1 - bx0, 0.06, 0.08), wm.hotpot_wood)
		if b % 2 == 0:
			_add_shop_light("hotpot", Vector3(mid, 5.45, SHOP_FRONT - 0.65), Color("#f2d5a4"), 0.58, 4.8)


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
	# Smaller tasteful 1F signboard above the awning
	var sign_z := _sign_cabinet(Vector3(mid, 3.22, SHOP_FRONT + 0.10), width - 0.14, 0.62, 0.18, wm.florist_green, wm.flower_sign)
	_sign_text("听风花语", Vector3(mid, 3.22, sign_z + 0.015), 0.34, Color("#f2efe4"), "fashion", true)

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
	for sx: float in [door_r + 0.72, right - 0.72]:
		primitive(spot_mesh, Vector3(sx, 2.44, SHOP_FRONT + 0.58), wm.warm_glow)
		_add_shop_light("florist", Vector3(sx, 2.25, SHOP_FRONT + 0.65), Color("#ffdfa8"), 1.05, 3.2)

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
	_add_shop_light("florist", Vector3(mid, 2.30, SHOP_FRONT - 1.15), Color("#f6e0b8"), 0.62, 3.6)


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
	# Smaller, refined warm-beige 1F signboard (Bread Show)
	var sign_z := _sign_cabinet(Vector3(mid, 3.16, SHOP_FRONT + 0.10), right - left - 0.20, 0.68, 0.18, wm.coffee_trim, wm.bakery_sign)
	_sign_text("Bread Show", Vector3(mid, 3.16, sign_z + 0.015), 0.38, Color("#4a3629"), "fashion", true)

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
	for x: float in [left + 2.4, right - 2.4]:
		_add_shop_light("bakery", Vector3(x, 2.25, SHOP_FRONT - 1.15), Color("#f6e0b8"), 0.68, 4.0)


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
	var sign_z := _sign_cabinet(Vector3(mid, 3.20, SHOP_FRONT + 0.12), width - 0.24, 0.80, 0.22, wm.hunan_wood, wm.hunan_stone)
	_sign_text("淮扬楼", Vector3(mid, 3.20, sign_z + 0.018), 0.54, Color("#f0e2c2"), "heavy", true)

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
		_add_shop_light("huaiyang", Vector3(cx, 2.25, SHOP_FRONT - 1.35), Color("#f2d5a4"), 0.58, 4.4)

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
		_add_shop_light("huaiyang", Vector3(cx, 5.38, SHOP_FRONT - 0.55), Color("#f2d5a4"), 0.62, 4.4)


func _shop_phone_store(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var half_w := (right - left) * 0.5 - 0.08
	_register_shop("phone", 10.0, 22.0, "WenmingPhoneClerk", false,
		Vector3(mid + 1.35, 0.24, SHOP_FRONT - 2.30),
		Vector3(mid, 0.24, SHOP_FRONT - 0.14),
		Vector3(mid + 1.35, 0.24, SHOP_FRONT - 2.30), -0.15)
	# 1F dual-brand signboard ONLY: vivo (muted blue) + OPPO (muted green)
	var vivo_z := _sign_cabinet(Vector3(mid - half_w * 0.5 - 0.02, 3.20, SHOP_FRONT + 0.12), half_w, 0.78, 0.20, paint.aluminum, wm.vivo_blue)
	var oppo_z := _sign_cabinet(Vector3(mid + half_w * 0.5 + 0.02, 3.20, SHOP_FRONT + 0.12), half_w, 0.78, 0.20, paint.aluminum, wm.oppo_green)
	_sign_text("vivo", Vector3(mid - half_w * 0.5 - 0.02, 3.20, vivo_z + 0.016), 0.44, Color("#f2f4f5"), "heavy", true)
	_sign_text("OPPO", Vector3(mid + half_w * 0.5 + 0.02, 3.20, oppo_z + 0.016), 0.42, Color("#f2f4f5"), "heavy", true)

	# 1F: Bright modern white smartphone flagship interior with animated double glass doors
	span(left, right, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, wm.phone_white)
	span(left, right, 0.24, 2.82, SHOP_REAR + 0.32, SHOP_REAR + 0.52, wm.phone_white)
	var door_a := mid - 0.78
	var door_b := mid + 0.78
	_framed_glass(left + 0.04, door_a, 0.25, 2.78, SHOP_FRONT + 0.02, paint.aluminum)
	_add_hinged_door("phone", Vector3(door_a, 0.25, SHOP_FRONT - 0.14), mid - door_a, 0.25, 2.74, paint.aluminum, -1.36, false)
	_add_hinged_door("phone", Vector3(door_b, 0.25, SHOP_FRONT - 0.14), door_b - mid, 0.25, 2.74, paint.aluminum, 1.36, true)
	_framed_glass(door_b, right - 0.04, 0.25, 2.78, SHOP_FRONT + 0.02, paint.aluminum)
	_entry_step(door_a - 0.06, door_b + 0.06, SHOP_FRONT, 0.255)
	for tx: float in [left + 2.35, right - 2.35]:
		block(Vector3(tx, 0.58, SHOP_FRONT - 1.65), Vector3(1.85, 0.68, 0.78), wm.phone_white)
		block(Vector3(tx, 0.94, SHOP_FRONT - 1.65), Vector3(1.90, 0.04, 0.82), paint.light)
		for p in range(5):
			var px := lerpf(tx - 0.68, tx + 0.68, float(p) / 4.0)
			block(Vector3(px, 1.00, SHOP_FRONT - 1.65), Vector3(0.09, 0.09, 0.16), paint.iron, Basis(Vector3.RIGHT, 0.35))
		_add_shop_light("phone", Vector3(tx, 2.35, SHOP_FRONT - 1.35), Color("#e3f0f6"), 0.85, 4.6)

	# 2F: Lit stockroom (开着灯但不营业，类似库房), stays lit even after 1F closes!
	span(left, right, F1_TOP + 0.08, 4.18, SHOP_FRONT - 0.16, SHOP_FRONT + 0.05, paint.tile)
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
		var stock_light := OmniLight3D.new()
		stock_light.position = Vector3(cx, 5.75, SHOP_FRONT - 1.25)
		stock_light.light_color = Color("#e2f1f8")
		stock_light.light_energy = 1.05
		stock_light.omni_range = 5.2
		section.add_child(stock_light)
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


func _shop_coffee(x0: float, x1: float) -> void:
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	var door_r := left + 1.38
	_register_shop("coffee", 10.0, 24.0, "WenmingBarista", false,
		Vector3(mid + 0.55, 0.24, SHOP_FRONT - 3.05),
		Vector3(left + 0.72, 0.24, SHOP_FRONT - 0.14),
		Vector3(mid + 0.55, 0.24, SHOP_FRONT - 3.05), 0.0)
	# 1F signboard ONLY: Lucky coffee
	var sign_z := _sign_cabinet(Vector3(mid, 3.18, SHOP_FRONT + 0.10), right - left - 0.14, 0.74, 0.18, wm.coffee_trim, wm.coffee_sign)
	_sign_text("Lucky coffee", Vector3(mid, 3.18, sign_z + 0.016), 0.36, Color("#3f2d22"), "fashion", true)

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
	_add_shop_light("coffee", Vector3(mid, 2.28, SHOP_FRONT - 1.15), Color("#f6e0b8"), 0.68, 3.8)

	# 2F cozy cafe seating bay (NO 2F signboard!)
	span(left, right, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, paint.tile)
	span(left, right, 6.26, F2_TOP, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, wm.coffee_trim)
	_add_lit_window_panel("coffee", Vector3(mid, 5.28, SHOP_FRONT - 1.36), Vector3(right - left - 0.14, 1.92, 0.12),
		Color("#dfba7f"), Color("#3c3934"), 0.62)
	_framed_glass(left + 0.04, right - 0.04, 4.30, 6.26, SHOP_FRONT - 0.02, wm.coffee_trim)
	block(Vector3(mid, 5.28, SHOP_FRONT + 0.02), Vector3(0.055, 1.94, 0.07), wm.coffee_trim)
	_add_shop_light("coffee", Vector3(mid, 5.42, SHOP_FRONT - 0.65), Color("#f6e0b8"), 0.55, 3.8)


func _shop_late_diner(x0: float, x1: float) -> void:
	# 深夜食堂 (12:00 - 02:00): NO door clerk, OPAQUE SOLID WOOD DOOR (no door-opening animation!),
	# smooth interior window & hanging paper lantern light animation indicates open / closed!
	var left := x0 + 0.18
	var right := x1 - 0.18
	var mid := (left + right) * 0.5
	_register_shop("diner", 12.0, 2.0, "", false,
		Vector3(mid, 0.24, SHOP_FRONT - 1.5),
		Vector3(mid, 0.24, SHOP_FRONT),
		Vector3(mid, 0.24, SHOP_FRONT), 0.0)
	# 1F signboard ONLY: 深夜食堂
	var sign_z := _sign_cabinet(Vector3(mid, 3.18, SHOP_FRONT + 0.10), right - left - 0.14, 0.74, 0.18, wm.hotpot_wood, wm.coffee_sign)
	_sign_text("深夜食堂", Vector3(mid, 3.18, sign_z + 0.016), 0.40, Color("#3a281d"), "heavy", true)

	# 1F vertical cedar wood slat facade + OPAQUE solid wooden sliding doors (NOT transparent!)
	span(left, right, 0.15, 0.24, SHOP_REAR + 0.32, SHOP_FRONT + 0.05, paint.cement)
	span(left, right, 0.24, 2.76, SHOP_FRONT - 0.16, SHOP_FRONT - 0.04, wm.hotpot_wood)
	var door_a := mid - 0.92
	var door_b := mid + 0.92
	for side_span: Vector2 in [Vector2(left + 0.04, door_a - 0.06), Vector2(door_b + 0.06, right - 0.04)]:
		var count := maxi(4, int((side_span.y - side_span.x) / 0.14))
		for i in range(count):
			var sx := lerpf(side_span.x + 0.05, side_span.y - 0.05, float(i) / float(maxi(1, count - 1)))
			block(Vector3(sx, 1.50, SHOP_FRONT + 0.04), Vector3(0.068, 2.52, 0.07), wm.diner_wood)
	_recess_lining(door_a, door_b, 2.68, SHOP_FRONT + 0.04, SHOP_FRONT - 0.35, wm.hotpot_wood)
	# Solid opaque double cedar wood door panels (no glass!) + vertical wooden door pulls
	span(door_a + 0.06, mid - 0.015, 0.26, 2.52, SHOP_FRONT - 0.20, SHOP_FRONT - 0.10, wm.diner_wood)
	span(mid + 0.015, door_b - 0.06, 0.26, 2.52, SHOP_FRONT - 0.20, SHOP_FRONT - 0.10, wm.diner_wood)
	block(Vector3(mid, 1.39, SHOP_FRONT - 0.12), Vector3(0.025, 2.26, 0.06), wm.hotpot_wood)
	for off: float in [-0.14, 0.14]:
		block(Vector3(mid + off, 1.24, SHOP_FRONT - 0.06), Vector3(0.045, 0.38, 0.045), wm.hotpot_wood)
	_entry_step(door_a - 0.06, door_b + 0.06, SHOP_FRONT, 0.255)
	# Short cream noren fabric curtain panels hanging across doorway top
	for p in range(4):
		var nx := lerpf(door_a + 0.26, door_b - 0.26, float(p) / 3.0)
		block(Vector3(nx, 2.16, SHOP_FRONT + 0.05), Vector3(0.38, 0.56, 0.022), wm.diner_noren)
	bar(Vector3(door_a - 0.04, 2.46, SHOP_FRONT + 0.05), Vector3(door_b + 0.04, 2.46, SHOP_FRONT + 0.05), 0.022, wm.hotpot_wood)
	# Animated warm glowing hanging paper lantern beside the doorway (lights ON at 12:00, OFF at 02:00)
	var lantern_at := Vector3(door_b + 0.36, 2.18, SHOP_FRONT + 0.22)
	bar(Vector3(lantern_at.x, 2.42, SHOP_FRONT + 0.02), Vector3(lantern_at.x, 2.42, lantern_at.z), 0.022, wm.hotpot_wood)
	_add_lit_lantern("diner", lantern_at, 0.14, 0.38)
	_add_shop_light("diner", lantern_at + Vector3(0, -0.12, 0.22), Color("#ffd28a"), 0.92, 3.6)

	# 2F wooden-mullion dining window: smooth warm window-lighting animation signals open / closed!
	span(left, right, F1_TOP + 0.08, 4.30, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, paint.tile)
	span(left, right, 6.26, F2_TOP, SHOP_FRONT - 0.16, SHOP_FRONT + 0.06, wm.hotpot_wood)
	_add_lit_window_panel("diner", Vector3(mid, 5.28, SHOP_FRONT - 1.36), Vector3(right - left - 0.14, 1.92, 0.12),
		Color("#e5bc78"), Color("#32302c"), 0.78)
	_framed_glass(left + 0.04, right - 0.04, 4.30, 6.26, SHOP_FRONT - 0.02, wm.diner_wood)
	for m in range(1, 5):
		var mx := lerpf(left + 0.04, right - 0.04, float(m) / 5.0)
		block(Vector3(mx, 5.28, SHOP_FRONT + 0.02), Vector3(0.052, 1.94, 0.07), wm.diner_wood)
	_add_shop_light("diner", Vector3(mid, 5.42, SHOP_FRONT - 0.65), Color("#ffd28a"), 0.78, 4.4)


func _wenming_street_props() -> void:
	begin_section(self, "WenmingRoadProps")
	# Street trees in granite tree-pits using the same crisp hand-inked leaf-spray foliage as 商贸街
	var leaf_keys: Array[String] = [
		ink("WmLeaf0", Color("#525f49"), 12),
		ink("WmLeaf1", Color("#59654c"), 12),
		ink("WmLeaf2", Color("#626c53"), 12),
		ink("WmLeaf3", Color("#727951"), 12),
		ink("WmLeaf4", Color("#485844"), 12),
	]
	var foliage: Dictionary = {}
	for lk: String in leaf_keys:
		foliage[lk] = []
	var tree_xs: Array[float] = [-36.2, -13.2, 18.0, 40.4]
	for tx: float in tree_xs:
		_street_tree(Vector2(tx, 35.85), 4.45, leaf_keys, foliage)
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
	# Neat stone-rimmed rectangular flower planters along the widened Wenming Road curb
	var planter_xs: Array[float] = [-24.0, -3.0, 10.2, 28.4]
	for px: float in planter_xs:
		var pz := 35.98
		block(Vector3(px, 0.35, pz), Vector3(2.35, 0.40, 0.72), wm.curb)
		block(Vector3(px, 0.58, pz), Vector3(2.14, 0.24, 0.54), wm.foliage_a)
		for k in range(5):
			var kx := px - 0.76 + float(k) * 0.38
			block(Vector3(kx, 0.70, pz + sin(float(k) * 1.7) * 0.08), Vector3(0.32, 0.22, 0.30),
				wm.foliage_b if k % 2 == 0 else wm.foliage_a)
		solid(px - 1.22, px + 1.22, pz - 0.40, pz + 0.40)

	# Three parked cars neatly inside the curbside marked roadside parking bays (on the road!)
	var park_z := Layout.WENMING_ROAD_NORTH + 1.22
	_parked_sedan(Vector3(-26.2, 0.018, park_z), Color("#636a70"), 0.0)
	_parked_sedan(Vector3(11.3, 0.018, park_z), Color("#aca596"), PI)
	_parked_sedan(Vector3(33.8, 0.018, park_z), Color("#596671"), 0.0)

	# Modern dark-steel Wenming Road streetlamps along the south curb
	for lx: float in [-32.0, -10.0, 12.0, 34.0]:
		var base := Vector3(lx, 0.15, Layout.WENMING_ROAD_SOUTH + 0.30)
		bar(base, base + Vector3(0, 4.95, 0), 0.09, paint.iron)
		bar(base + Vector3(0, 4.90, 0), base + Vector3(0, 5.18, -1.20), 0.065, paint.iron)
		block(base + Vector3(0, 5.18, -1.24), Vector3(0.30, 0.09, 0.48), paint.bulb)
		solid(lx - 0.10, lx + 0.10, base.z - 0.10, base.z + 0.10)

	# Wenming Road blue street nameplate post near the east intersection
	var pole := Vector3(46.8, 0.15, Layout.WENMING_ROAD_NORTH - 0.60)
	tube(pole, pole + Vector3.UP * 3.10, 0.075, paint.silver)
	beveled_panel(pole + Vector3(0, 2.86, 0.06), Vector3(1.18, 0.34, 0.06), 0.015, wm.vivo_blue)
	text_front("文明路", pole + Vector3(0, 2.86, 0.105), 0.21, Color("#eee8d8"))
	solid(pole.x - 0.08, pole.x + 0.08, pole.z - 0.08, pole.z + 0.08)
	finish_section()


func _parked_sedan(at: Vector3, color: Color, yaw: float) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var tone := ink("WmCar" + color.to_html(false), color, 5, 0.16)
	block(at + frame * Vector3(0, 0.60, 0), Vector3(4.14, 0.62, 1.69), tone, frame)
	block(at + frame * Vector3(0, 0.39, 0), Vector3(4.22, 0.12, 1.72), paint.iron, frame)
	block(at + frame * Vector3(-0.22, 1.00, 0), Vector3(2.59, 0.35, 1.57), wm.car_glass, frame)
	block(at + frame * Vector3(-0.31, 1.33, 0), Vector3(1.62, 0.095, 1.43), tone, frame)
	for end_i: int in [-1, 1]:
		var x := -0.25 + 1.03 * float(end_i)
		block(at + frame * Vector3(x, 1.17, 0), Vector3(0.58, 0.06, 1.49), wm.car_glass,
			frame * Basis(Vector3.BACK, -0.57 * float(end_i)))
		for z: float in [-0.84, 0.84]:
			bar(at + frame * Vector3(x, 0.84, z), at + frame * Vector3(x - 0.29 * float(end_i), 1.32, z * 0.85), 0.055, tone)
	for z: float in [-0.84, 0.84]:
		block(at + frame * Vector3(-0.33, 1.11, z), Vector3(0.067, 0.39, 0.042), tone, frame)
		block(at + frame * Vector3(1.19, 0.89, z * 1.13), Vector3(0.23, 0.12, 0.11), tone, frame)
		for wx: float in [-1.34, 1.40]:
			var tire := CylinderMesh.new()
			tire.height = 0.19
			tire.top_radius = 0.31
			tire.bottom_radius = 0.31
			tire.radial_segments = 14
			var wheel := primitive(tire, at + frame * Vector3(wx, 0.32, z), wm.rubber, Vector3(PI * 0.5, yaw, 0))
			var hub := tire.duplicate() as CylinderMesh
			hub.top_radius = 0.20
			hub.bottom_radius = 0.20
			hub.height = 0.035
			primitive(hub, at + frame * Vector3(wx, 0.32, z * 1.12), paint.silver, wheel.rotation)
		block(at + frame * Vector3(2.075, 0.65, z * 0.74), Vector3(0.031, 0.15, 0.26), wm.white, frame)
		block(at + frame * Vector3(-2.075, 0.65, z * 0.74), Vector3(0.031, 0.14, 0.24), wm.car_red, frame)
	solid(at.x - 2.12, at.x + 2.12, at.z - 0.90, at.z + 0.90)


func _leaf_spray() -> ArrayMesh:
	var spray := SurfaceTool.new()
	spray.begin(Mesh.PRIMITIVE_TRIANGLES)
	spray.set_smooth_group(-1)
	var lr := RandomNumberGenerator.new()
	lr.seed = 2287
	for i in range(34):
		var orientation := Basis.from_euler(Vector3(lr.randf_range(-1.2, 1.2),
			lr.randf_range(0.0, TAU), lr.randf_range(-1.2, 1.2)))
		var center := orientation * Vector3(lr.randf_range(0.04, 0.40), 0, 0)
		var length := lr.randf_range(0.11, 0.21)
		var root := center + orientation * Vector3(-length * 0.52, 0, 0)
		var tip := center + orientation * Vector3(length * 0.55, length * 0.10, 0)
		var fold := center + orientation * Vector3(0.005, length * 0.12, 0)
		for side: float in [-1.0, 1.0]:
			var edge := center + orientation * Vector3(-length * 0.12, 0, length * 0.32 * side)
			for point: Vector3 in [root, edge, fold, fold, edge, tip, fold, edge, root, tip, edge, fold]:
				spray.set_uv(Vector2(0.70 if point == edge else 0.24, 0))
				spray.add_vertex(point)
	spray.generate_normals()
	return spray.commit()


func _street_tree(at: Vector2, height: float, leaves: Array[String], foliage: Dictionary) -> void:
	span(at.x - 0.62, at.x + 0.62, 0.149, 0.162, at.y - 0.62, at.y + 0.62, wm.riverbed)
	for side: float in [-1.0, 1.0]:
		block(Vector3(at.x + side * 0.62, 0.172, at.y), Vector3(0.05, 0.03, 1.28), wm.curb)
		block(Vector3(at.x, 0.172, at.y + side * 0.62), Vector3(1.24, 0.03, 0.05), wm.curb)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.067
	trunk.bottom_radius = 0.130
	trunk.height = height * 0.74
	trunk.radial_segments = 12
	primitive(trunk, Vector3(at.x, 0.16 + trunk.height * 0.5, at.y), wm.bark, Vector3(0, 0, 0.032))
	for i in range(38):
		var theta := random.randf_range(0.0, TAU)
		var radius := random.randf_range(0.17, 1.03)
		var top := Vector3(at.x + cos(theta) * radius, height + random.randf_range(-1.17, -0.12),
			at.y + sin(theta) * radius)
		if i < 7:
			var low := Vector3(at.x, height * 0.61, at.y)
			var middle := low.lerp(top, 0.65) + Vector3(0.06, -0.19, 0.08)
			bar(low, middle, 0.063, wm.bark)
			bar(middle, top, 0.041, wm.bark)
		var size := random.randf_range(0.75, 1.22)
		var frame := Basis.from_euler(Vector3(theta, radius, theta * 0.35))
		var dimensions := Vector3(size, size * random.randf_range(0.66, 1.07), size * random.randf_range(0.76, 1.23))
		(foliage[leaves[i % leaves.size()]] as Array).append(Transform3D(frame.scaled_local(dimensions), top))
	solid(at.x - 0.18, at.x + 0.18, at.y - 0.18, at.y + 0.18)
