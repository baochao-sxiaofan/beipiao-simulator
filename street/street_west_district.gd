@tool
extends "res://street/street_west_storefronts.gd"

const R_CORNER := 6.40
const CORNER_CX := Layout.WEST_SCHOOL_LEFT + R_CORNER # -82.80
const CORNER_CZ := Layout.SHOPFRONT_LINE - R_CORNER   # -10.78


func _ready() -> void:
	random.seed = 67413
	bold_font = Typeface.at_weight(850)
	paint = {
		"tile": ink("WdCreamTile", Color("#efe6d4"), 1, 0.14),
		"cream": ink("WdWarmWall", Color("#e6decb"), 0, 0.15),
		"cement": ink("WdCorniceConcrete", Color("#c8c2b6"), 0, 0.17),
		"base": ink("WdGranitePlinth", Color("#aca79c"), 10, 0.16),
		"pillar_stone": ink("WdPortalGranite", Color("#ded8cb"), 10, 0.14),
		"soffit": ink("WdSoffit", Color("#e2dcd0"), 0, 0.13),
		"roof": ink("WdRoofDeck", Color("#9a9488"), 3, 0.22),
		"dark": ink("WdCharcoal", Color("#323639"), 5, 0.18),
		"frame": ink("WdMullionDark", Color("#343a40"), 5, 0.14),
		"aluminum": ink("WdAluminum", Color("#b4b8b6"), 9, 0.14),
		"shutter": ink("WdShutter", Color("#c0c2be"), 9, 0.18),
		"gasket": ink("WdGasket", Color("#2b2d2e"), 11),
		"threshold": ink("WdThreshold", Color("#cbc4b8"), 10, 0.16),
		"riser": ink("WdRiser", Color("#a29c91"), 10, 0.18),
		"light": ink("WdLightTrim", Color("#ebe5d8"), 0, 0.13),
		"iron": ink("WdIronwork", Color("#434849"), 5, 0.19),
		"glass": ink("WdWindowGlass", Color("#5c747a"), 4, 0.16),
		"interior": ink("WdRoomShadow", Color("#76746c"), 0, 0.14),
		"wood": ink("WdOakWood", Color("#ad8154"), 5, 0.20),
		"wood_light": ink("WdLightOak", Color("#cfac7e"), 5, 0.16),
		"silver": ink("WdBrushedSilver", Color("#c6c5be"), 9, 0.14),
		"brick": ink("WdBrick", Color("#a66e56"), 1, 0.22),
		"bulb": ink("WdWarmBulb", Color("#f5e6be"), 0, 0.08),
	}
	# Populate scooter base tones required by street_scooter.gd
	tones = {
		"rubber": ink("WdScooterRubber", Color("#3a3c3a"), 0, 0.26),
		"hub": ink("WdScooterHub", Color("#a2a4a1"), 9, 0.16),
		"black": ink("WdScooterBlack", Color("#343736"), 5, 0.20),
		"metal": ink("WdScooterMetal", Color("#7c807c"), 9, 0.18),
		"window": ink("WdScooterGlass", Color("#6d7d7a"), 4, 0.16),
		"red": ink("WdScooterRed", Color("#a2483c"), 8, 0.16),
		"paper": ink("WdScooterPlate", Color("#d8d1be"), 0, 0.20),
	}
	var pane := ShaderMaterial.new()
	pane.shader = Glazing
	pane.render_priority = 2
	materials["GlazedStorefront"] = pane

	wd = {
		"road": ink("WdAsphalt", Color("#5e6160"), 3, 0.24),
		"paving": ink("WdPavers", Color("#a39b90"), 2, 0.22),
		"curb": ink("WdCurb", Color("#aaa499"), 10, 0.20),
		"yellow": ink("WdYellow", Color("#cdb068"), 0, 0.20),
		"white": ink("WdWhite", Color("#e2dac8"), 0, 0.18),
		"ebike_fascia": ink("WdEbikeSlateBlue", Color("#436485"), 5, 0.15),
		"repair_blue": ink("WdRepairBlue", Color("#2e69a4"), 5, 0.15),
		"portal_slate": ink("WdPortalCharcoal", Color("#4a5158"), 5, 0.16),
		"gym_dark": ink("WdGymCharcoal", Color("#303438"), 5, 0.18),
		"gym_floor": ink("WdGymRubber", Color("#383b3e"), 3, 0.22),
		"gym_accent": ink("WdGymOrange", Color("#de7232"), 5, 0.15),
		"book_green": ink("WdBookForestGreen", Color("#265c44"), 5, 0.16),
		"lobby_floor": ink("WdLobbyTravertine", Color("#e2dac9"), 10, 0.12),
		"showroom_floor": ink("WdShowroomTile", Color("#e6dfd0"), 10, 0.12),
		"showroom_wall": ink("WdShowroomWall", Color("#f2ece0"), 0, 0.12),
		"curtain": ink("WdSheerCurtain", Color("#eae4d7"), 6, 0.14),
		"lightbox": ink("WdBacklitPoster", Color("#dcf0ff"), 0, 0.05),
		"mat_blue": ink("WdRepairMatBlue", Color("#3d74a3"), 5, 0.16),
		"warm_glow": ink("WdWarmGlow", Color("#fae1ab"), 0, 0.05),
		"cool_glow": ink("WdCoolGlow", Color("#e8f5fa"), 0, 0.05),
		"foliage_bright": ink("WdLobbyPlant", Color("#4f7d3e"), 12, 0.20),
		"pot_terracotta": ink("WdPlanterPot", Color("#a36b48"), 5, 0.20),
		"flower_red": ink("WdDeskFlowerRed", Color("#cf4338"), 6, 0.18),
		"grass": ink("WdParkGrass", Color("#6a7757"), 3, 0.28),
		"hedge": ink("WdParkHedge", Color("#4e6044"), 12, 0.26),
		"flagstone": ink("WdParkFlagstone", Color("#aba396"), 10, 0.22),
		"fitness_mat": ink("WdFitnessMat", Color("#8a584a"), 3, 0.24),
		"fit_yellow": ink("WdFitnessYellow", Color("#c9a246"), 5, 0.18),
		"fit_blue": ink("WdFitnessBlue", Color("#3d6a8c"), 5, 0.18),
		"pingpong_green": ink("WdPingPongGreen", Color("#3b644e"), 5, 0.20),
		"boulder": ink("WdGardenBoulder", Color("#8a8374"), 10, 0.34),
		"pebble_a": ink("WdPebbleGrey", Color("#7b7972"), 10, 0.28),
		"pebble_b": ink("WdPebbleOchre", Color("#9a8b74"), 10, 0.28),
		"flower_pink": ink("WdShrubPink", Color("#b57379"), 6, 0.24),
		"flower_gold": ink("WdShrubGold", Color("#c5a358"), 6, 0.24),
		"pavilion_wood": ink("WdPavilionTimber", Color("#6e4334"), 5, 0.24),
		"pavilion_tile": ink("WdPavilionTile", Color("#565b5e"), 10, 0.22),
		"park_stone": ink("WdParkStone", Color("#9a958b"), 10, 0.22),
		"park_green": ink("WdParkPostGreen", Color("#3e5546"), 5, 0.20),
		"lantern": ink("WdParkLantern", Color("#e5be78"), 8, 0.10),
		"trunk": ink("WdTreeBark", Color("#787061"), 5, 0.38),
	}
	materials[wd.warm_glow].set_shader_parameter("glow", 0.78)
	materials[wd.cool_glow].set_shader_parameter("glow", 0.76)
	materials[wd.lightbox].set_shader_parameter("glow", 0.72)
	materials[wd.lantern].set_shader_parameter("glow", 0.80)
	materials[paint.bulb].set_shader_parameter("glow", 0.78)
	materials[wd.curtain].set_shader_parameter("glow", 0.16)
	materials[wd.showroom_wall].set_shader_parameter("glow", 0.24)
	materials[paint.tile].set_shader_parameter("patina_strength", 0.55)
	materials[paint.pillar_stone].set_shader_parameter("patina_strength", 0.58)
	materials[paint.cement].set_shader_parameter("patina_strength", 0.62)

	_west_intersection_road()
	_vocational_school_l_building()
	_west_street_props()
	_riverside_pocket_park()


func _west_intersection_road() -> void:
	begin_section(self, "WestIntersectionRoad")
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST
	var wr_mid := (wr_w + wr_e) * 0.5
	# North-South asphalt road on the west side of the L-shaped vocational school
	span(wr_w, wr_e, -0.14, 0.00, Layout.BRANCH_END_NORTH, Layout.BRANCH_END_SOUTH, wd.road)
	# East sidewalk along the vertical arm of the L, stopping at z = -4.20 for the rounded corner!
	span(wr_e, Layout.WEST_SCHOOL_LEFT + 0.10, -0.06, 0.15, Layout.BRANCH_END_NORTH, -4.20, wd.paving)
	span(wr_e, wr_e + 0.22, 0.015, 0.158, Layout.BRANCH_END_NORTH, -4.20, wd.curb)

	# Smooth rounded sidewalk corner (center (-87.80, -4.20), radius 4.20m) + asphalt fill outside the curve!
	span(wr_e - 0.05, -87.75, -0.14, 0.00, -4.25, Layout.ROAD_NORTH_EDGE + 0.05, wd.road)
	span(-87.80, -82.20, -0.06, 0.15, -11.20, Layout.ROAD_NORTH_EDGE, wd.paving)
	span(-89.30, -87.80, -0.06, 0.15, -11.20, -4.20, wd.paving)
	var corner_pad := CylinderMesh.new()
	corner_pad.top_radius = 4.20
	corner_pad.bottom_radius = 4.20
	corner_pad.height = 0.21
	corner_pad.radial_segments = 28
	primitive(corner_pad, Vector3(-87.80, 0.045, -4.20), wd.paving)
	# Curved corner curb with yellow-and-black diagonal warning blocks at the apex (matching reference photo!)
	var curb_segs := 14
	for i in range(curb_segs):
		var phi := (float(i) + 0.5) * (PI * 0.5) / float(curb_segs)
		var r_mid := 4.09
		var cx := -87.80 - cos(phi) * r_mid
		var cz := -4.20 + sin(phi) * r_mid
		var chord := (PI * 0.5 * 4.20) / float(curb_segs) + 0.03
		var is_warn := i >= 4 and i <= 9
		var cmat: String = (wd.yellow if i % 2 == 0 else paint.dark) if is_warn else wd.curb
		block(Vector3(cx, 0.088, cz), Vector3(chord, 0.144, 0.22), cmat, Basis(Vector3.UP, phi - PI * 0.5))

	# East sidewalk south of Shangmao Street down past the pocket park to Wenming Road
	span(wr_e, Layout.WEST_SCHOOL_LEFT + 0.06, -0.06, 0.15, Layout.ROAD_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.paving)
	span(wr_e, wr_e + 0.22, 0.015, 0.158, Layout.ROAD_SOUTH_EDGE, Layout.RIVER_NORTH_EDGE, wd.curb)
	span(wr_e, wr_e + 0.22, 0.015, 0.158, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.curb)
	# West sidewalk along the far-west edge of the north-south road
	span(wr_w - 3.6, wr_w, -0.06, 0.15, Layout.BRANCH_END_NORTH, Layout.ROAD_NORTH_EDGE, wd.paving)
	span(wr_w - 0.22, wr_w, 0.015, 0.158, Layout.BRANCH_END_NORTH, Layout.ROAD_NORTH_EDGE, wd.curb)
	span(wr_w - 3.6, wr_w, -0.06, 0.15, Layout.ROAD_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.paving)
	span(wr_w - 0.22, wr_w, 0.015, 0.158, Layout.ROAD_SOUTH_EDGE, Layout.RIVER_NORTH_EDGE, wd.curb)
	span(wr_w - 0.22, wr_w, 0.015, 0.158, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.curb)

	# Dashed yellow centerline along West North-South Road
	for i in range(34):
		var z := -48.0 + float(i) * 3.0
		var in_main := z >= Layout.ROAD_NORTH_EDGE - 3.2 and z <= Layout.ROAD_SOUTH_EDGE + 1.8
		var in_wm := z >= Layout.WENMING_ROAD_NORTH - 1.8 and z <= Layout.WENMING_ROAD_SOUTH + 1.8
		if not in_main and not in_wm:
			block(Vector3(wr_mid, 0.008, z), Vector3(0.10, 0.015, 1.60), wd.yellow)

	# Zebra crosswalks matching the reference photo:
	# 1) Side-street crosswalk on the left (across North-South road)
	for i in range(10):
		var sx := wr_w + 0.75 + float(i) * 0.82
		block(Vector3(sx, 0.012, -2.45), Vector3(0.38, 0.014, 2.30), wd.white)
		block(Vector3(sx, 0.012, Layout.ROAD_SOUTH_EDGE + 1.45), Vector3(0.36, 0.014, 2.15), wd.white)
	# 2) Wide main-street crosswalk across Shangmao Street in front of the school & curved corner
	for i in range(11):
		var sz := Layout.ROAD_NORTH_EDGE + 0.65 + float(i) * 0.76
		block(Vector3(-78.5, 0.012, sz), Vector3(3.40, 0.014, 0.34), wd.white)

	span(Layout.ROAD_END_WEST, wr_w - 3.6, -0.06, 0.15, -42.0, Layout.ROAD_NORTH_EDGE, wd.paving)
	span(Layout.ROAD_END_WEST, wr_w - 3.6, -0.06, 0.15, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.paving)
	finish_section()


func _vocational_school_l_building() -> void:
	# Faithful 3D reproduction of the curved-corner 4-story L-shaped Vocational School Complex:
	# - Quarter-cylinder SW corner: center (-82.80, -10.78), R = 6.40m
	# - South elevation: x = -89.20 .. -50.00, z_front = -4.38
	# - West side-street wing: x = -89.20 .. -78.40, z = -38.40 .. -10.78
	begin_section(self, "VocationalSchoolLComplex")
	var x_left := Layout.WEST_SCHOOL_LEFT   # -89.20
	var x_right := Layout.WEST_SCHOOL_RIGHT # -50.00
	var z_front := Layout.SHOPFRONT_LINE    # -4.38
	var z_mid_rear := -16.20
	var x_wing_east := -78.40
	var z_north := -38.40

	camera_covers[section] = AABB(
		Vector3(x_left, F1_TOP, z_north),
		Vector3(x_right - x_left, PARAPET_TOP - F1_TOP, z_front - z_north)
	)

	# --- 1. Inner Recessed Structural Core (2F-4F) leaving 0.38m deep window shadowboxes! ---
	span(CORNER_CX, x_right - 0.36, F1_TOP, F4_TOP + 0.12, z_mid_rear, z_front - 0.38, paint.interior)
	span(x_left + 0.38, x_wing_east, F1_TOP, F4_TOP + 0.12, z_north + 0.35, CORNER_CZ, paint.interior)
	span(CORNER_CX - 3.0, CORNER_CX + 0.2, F1_TOP, F4_TOP + 0.12, z_mid_rear, CORNER_CZ + 0.2, paint.interior)
	var core_cyl := CylinderMesh.new()
	core_cyl.top_radius = R_CORNER - 0.38
	core_cyl.bottom_radius = R_CORNER - 0.38
	core_cyl.height = F4_TOP + 0.12 - F1_TOP
	core_cyl.radial_segments = 28
	primitive(core_cyl, Vector3(CORNER_CX, (F1_TOP + F4_TOP + 0.12) * 0.5, CORNER_CZ), paint.interior)

	# Rear & Courtyard Outer Walls + Roof Deck
	span(x_wing_east - 0.35, x_right, 0.15, PARAPET_TOP - 0.20, z_mid_rear, z_mid_rear + 0.35, paint.tile)
	span(x_wing_east - 0.35, x_wing_east, 0.15, PARAPET_TOP - 0.20, z_north, z_mid_rear, paint.tile)
	span(x_right - 0.36, x_right, 0.15, PARAPET_TOP - 0.20, z_mid_rear, z_front, paint.tile)
	span(x_left, x_wing_east, 0.15, PARAPET_TOP - 0.45, z_north, z_north + 0.36, paint.tile)
	span(CORNER_CX, x_right, F4_TOP, F4_TOP + 0.14, z_mid_rear, z_front - 0.20, paint.roof)
	span(x_left + 0.20, x_wing_east, F4_TOP, F4_TOP + 0.14, z_north, CORNER_CZ, paint.roof)

	# 1F Solid Rear Backing (leaving deep hollow showrooms for all 5 bays + 9.2m lobby + 6.2m gym & bookstore!)
	span(-82.65, -79.22, 0.15, F1_TOP, z_mid_rear, z_front - 3.65, paint.cream)
	span(-79.22, -64.80, 0.15, F1_TOP, z_mid_rear, z_front - 9.35, paint.cream)
	span(-64.80, -57.50, 0.15, F1_TOP, z_mid_rear, z_front - 6.25, paint.cream)
	span(-57.50, x_right, 0.15, F1_TOP, z_mid_rear, z_front - 6.25, paint.cream)
	span(x_left + 2.20, x_wing_east, 0.15, F1_TOP, z_north, -11.40, paint.cream)

	# --- 2. Curved SW Corner Upper Facade (2F-4F) + 7 Curved + 2 Flat Narrow Twin-Pane Windows ---
	_build_curved_corner_upper(z_front)

	# --- 3. Main Flat South Upper Facade (x = -79.22 .. -50.00): 6 Wide 4-Pane Classroom Windows ---
	_build_flat_south_upper(z_front, x_right)

	# --- 4. Stepped West Side-Street Wing (x = -89.20, z = -10.78 .. -38.40) with AC Units ---
	_build_west_side_wing(x_left, CORNER_CZ, z_north)

	# --- 5. Five Transparent Ground-Floor Storefronts & Showrooms (Left-to-Right) ---
	_bay_corner_ebike_showroom(-82.65, z_front)
	_bay_feixun_repair(-82.65, -79.22, z_front)
	_bay_school_portal_lobby(-79.22, -64.80, z_front)
	_bay_lijian_gym(-64.80, -57.50, z_front)
	_bay_qiming_bookstore(-57.50, x_right, z_front)

	# --- 6. Subtle Set-Back Rear Rooftop Stairhead (invisible from street front, clean from bird's-eye) ---
	span(-73.5, -69.5, F4_TOP + 0.12, F4_TOP + 2.15, z_mid_rear + 0.6, z_mid_rear + 3.8, paint.tile)
	span(-73.7, -69.3, F4_TOP + 2.15, F4_TOP + 2.30, z_mid_rear + 0.45, z_mid_rear + 3.95, paint.cement)

	finish_section()


func _build_curved_corner_upper(z_front: float) -> void:
	var spandrel_ranges := [
		Vector2(F1_TOP, F1_TOP + 0.64),
		Vector2(F1_TOP + 2.54, F2_TOP + 0.64),
		Vector2(F2_TOP + 2.54, F3_TOP + 0.64),
		Vector2(F3_TOP + 2.54, PARAPET_TOP - 0.20),
	]
	# Smooth 28-segment curved horizontal spandrel bands around R_CORNER
	var arc_segs := 28
	for sr: Vector2 in spandrel_ranges:
		var sh := sr.y - sr.x
		var sy := (sr.x + sr.y) * 0.5
		for i in range(arc_segs):
			var phi := (float(i) + 0.5) * (PI * 0.5) / float(arc_segs)
			var r_mid := R_CORNER - 0.19
			var chord := (PI * 0.5 * R_CORNER) / float(arc_segs) + 0.04
			block(Vector3(CORNER_CX - cos(phi) * r_mid, sy, CORNER_CZ + sin(phi) * r_mid),
				Vector3(chord, sh, 0.38), paint.tile, Basis(Vector3.UP, phi - PI * 0.5))
		# Flat continuation from CORNER_CX (-82.80) to Pilaster A (-79.22)
		span(CORNER_CX - 0.05, -79.22, sr.x, sr.y, z_front - 0.38, z_front, paint.tile)

	# Curved projecting light-grey concrete roof cornice + drip molding
	for i in range(arc_segs):
		var phi := (float(i) + 0.5) * (PI * 0.5) / float(arc_segs)
		var b := Basis(Vector3.UP, phi - PI * 0.5)
		var chord := (PI * 0.5 * (R_CORNER + 0.16)) / float(arc_segs) + 0.04
		var r_c := R_CORNER - 0.10
		block(Vector3(CORNER_CX - cos(phi) * r_c, PARAPET_TOP - 0.09, CORNER_CZ + sin(phi) * r_c),
			Vector3(chord, 0.18, 0.54), paint.cement, b)
		block(Vector3(CORNER_CX - cos(phi) * (R_CORNER + 0.04), PARAPET_TOP - 0.21, CORNER_CZ + sin(phi) * (R_CORNER + 0.04)),
			Vector3(chord, 0.06, 0.22), paint.light, b)
	span(CORNER_CX - 0.05, -79.20, PARAPET_TOP - 0.18, PARAPET_TOP, z_front - 0.38, z_front + 0.17, paint.cement)
	span(CORNER_CX - 0.05, -79.20, PARAPET_TOP - 0.24, PARAPET_TOP - 0.18, z_front - 0.06, z_front + 0.13, paint.light)

	# 7 Curved Narrow Twin-Pane Windows + Vertical Cream-Tile Piers along the 90-degree arc
	var n_curve := 7
	var d_phi := (PI * 0.5) / float(n_curve)
	for k in range(n_curve + 1):
		var phi_p := float(k) * d_phi
		var r_p := R_CORNER - 0.185
		block(Vector3(CORNER_CX - cos(phi_p) * r_p, (F1_TOP + PARAPET_TOP - 0.20) * 0.5, CORNER_CZ + sin(phi_p) * r_p),
			Vector3(0.36, PARAPET_TOP - 0.20 - F1_TOP, 0.39), paint.tile, Basis(Vector3.UP, phi_p - PI * 0.5))
	for level in range(3):
		var wy0 := F1_TOP + 0.64 + float(level) * STOREY
		for k in range(n_curve):
			var phi_w := (float(k) + 0.5) * d_phi
			var yaw := phi_w - PI * 0.5
			var anchor := Vector3(CORNER_CX - cos(phi_w) * R_CORNER, wy0, CORNER_CZ + sin(phi_w) * R_CORNER)
			_narrow_twin_window(Transform3D(Basis(Vector3.UP, yaw), anchor), 1.08, 1.90, (k + level) % 3 == 1, k % 2 == 0)

	# 2 Flat Narrow Twin-Pane Windows (#8 and #9) above Feixun Repair (-82.80 .. -79.22)
	span(-82.82, -82.46, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.005, paint.tile)
	span(-81.36, -80.92, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.005, paint.tile)
	span(-79.82, -79.22, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.005, paint.tile)
	for level in range(3):
		var wy0 := F1_TOP + 0.64 + float(level) * STOREY
		_narrow_twin_window(Transform3D(Basis.IDENTITY, Vector3(-81.91, wy0, z_front)), 1.08, 1.90, level == 2, true)
		_narrow_twin_window(Transform3D(Basis.IDENTITY, Vector3(-80.37, wy0, z_front)), 1.08, 1.90, level == 0, false)


func _build_flat_south_upper(z_front: float, x_right: float) -> void:
	var x0 := -79.22
	var spandrel_ranges := [
		Vector2(F1_TOP, F1_TOP + 0.64),
		Vector2(F1_TOP + 2.54, F2_TOP + 0.64),
		Vector2(F2_TOP + 2.54, F3_TOP + 0.64),
		Vector2(F3_TOP + 2.54, PARAPET_TOP - 0.20),
	]
	for sr: Vector2 in spandrel_ranges:
		span(x0, x_right, sr.x, sr.y, z_front - 0.38, z_front, paint.tile)
	# Clean light-grey concrete cornice coping along the entire South Wing
	span(x0, x_right + 0.14, PARAPET_TOP - 0.18, PARAPET_TOP, z_front - 0.38, z_front + 0.17, paint.cement)
	span(x0, x_right + 0.10, PARAPET_TOP - 0.24, PARAPET_TOP - 0.18, z_front - 0.06, z_front + 0.13, paint.light)

	# Raised vertical structural pilasters matching the reference photo (between window groups 3|4 and 4|5)
	for px: float in [-79.22, -64.80, -59.85, x_right - 0.22]:
		span(px - 0.22, px + 0.22, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.055, paint.tile)
	# Subtle inter-floor concrete stringcourse ledges + vertical PVC rainwater downspouts
	for fy: float in [F2_TOP, F3_TOP]:
		span(x0, x_right + 0.04, fy - 0.04, fy + 0.04, z_front - 0.02, z_front + 0.045, paint.cement)
	for dx_pipe: float in [-64.56, x_right - 0.06]:
		tube(Vector3(dx_pipe, 0.25, z_front + 0.085), Vector3(dx_pipe, PARAPET_TOP - 0.22, z_front + 0.085), 0.075, paint.aluminum)
		for cy_clamp: float in [F1_TOP + 0.2, F2_TOP + 0.2, F3_TOP + 0.2, F4_TOP + 0.2]:
			block(Vector3(dx_pipe, cy_clamp, z_front + 0.065), Vector3(0.11, 0.04, 0.09), paint.iron)

	# 6 Wide 4-Pane Classroom Windows per floor + solid wall piers between them
	var win_centers: Array[float] = [-76.72, -72.00, -67.28, -62.32, -57.38, -52.52]
	var win_w := 3.58
	# Fill wall piers between windows cleanly out to z_front
	var pier_edges := [
		Vector2(-79.22, -76.72 - win_w * 0.5),
		Vector2(-76.72 + win_w * 0.5, -72.00 - win_w * 0.5),
		Vector2(-72.00 + win_w * 0.5, -67.28 - win_w * 0.5),
		Vector2(-67.28 + win_w * 0.5, -64.80),
		Vector2(-64.80, -62.32 - win_w * 0.5),
		Vector2(-62.32 + win_w * 0.5, -59.85),
		Vector2(-59.85, -57.38 - win_w * 0.5),
		Vector2(-57.38 + win_w * 0.5, -52.52 - win_w * 0.5),
		Vector2(-52.52 + win_w * 0.5, x_right),
	]
	for pe: Vector2 in pier_edges:
		if pe.y > pe.x:
			span(pe.x, pe.y, F1_TOP + 0.64, F3_TOP + 2.54, z_front - 0.38, z_front, paint.tile)

	for level in range(3):
		var wy0 := F1_TOP + 0.64 + float(level) * STOREY
		for idx in range(win_centers.size()):
			var wx: float = win_centers[idx]
			var lit := (idx + level * 2) % 3 == 0
			_wide_classroom_window_south(wx, wy0, z_front, win_w, 1.90, lit, idx)


func _build_west_side_wing(x_left: float, z_curve_end: float, z_north: float) -> void:
	# 5 stepped bays receding north along the side street (z = -10.78 .. -38.40), with AC outdoor units on piers!
	var bay_zs: Array[float] = [z_curve_end, -16.2, -21.7, -27.2, -32.8, z_north]
	for b in range(bay_zs.size() - 1):
		var bz1: float = bay_zs[b]     # south-most of bay
		var bz0: float = bay_zs[b + 1] # north-most of bay
		var bmid := (bz0 + bz1) * 0.5
		var bw := bz1 - bz0
		# Slight stepped cornice drop on northern bays (authentic perspective detail in reference photo!)
		var top_drop := 0.0 if b == 0 else (0.28 if b < 3 else 0.52)
		var p_top := PARAPET_TOP - top_drop
		# Spandrel bands & pier walls
		span(x_left, x_left + 0.38, F1_TOP, F1_TOP + 0.64, bz0, bz1, paint.tile)
		span(x_left, x_left + 0.38, F1_TOP + 2.54, F2_TOP + 0.64, bz0, bz1, paint.tile)
		span(x_left, x_left + 0.38, F2_TOP + 2.54, F3_TOP + 0.64, bz0, bz1, paint.tile)
		span(x_left, x_left + 0.38, F3_TOP + 2.54, p_top - 0.18, bz0, bz1, paint.tile)
		# Projecting stepped concrete cornice
		span(x_left - 0.16, x_left + 0.38, p_top - 0.18, p_top, bz0 - 0.06, bz1 + 0.06, paint.cement)
		span(x_left - 0.12, x_left + 0.04, p_top - 0.24, p_top - 0.18, bz0 - 0.04, bz1 + 0.04, paint.light)
		# Raised vertical pilaster at bay boundary + white split-AC outdoor units on 2F/3F
		span(x_left - 0.05, x_left + 0.38, 0.15, p_top - 0.18, bz0 - 0.20, bz0 + 0.22, paint.tile)
		if b < 4:
			_ac_unit_west(x_left, F1_TOP + 0.42, bz0 + 0.52)
			if b % 2 == 0:
				_ac_unit_west(x_left, F2_TOP + 0.42, bz0 + 0.52)

		# Paired upper classroom windows per bay
		var w_z1 := bmid + bw * 0.22
		var w_z0 := bmid - bw * 0.22
		span(x_left, x_left + 0.38, F1_TOP + 0.64, F3_TOP + 2.54, bz1 - 0.48, bz1, paint.tile)
		span(x_left, x_left + 0.38, F1_TOP + 0.64, F3_TOP + 2.54, w_z0 + 0.72, w_z1 - 0.72, paint.tile)
		span(x_left, x_left + 0.38, F1_TOP + 0.64, F3_TOP + 2.54, bz0, bz0 + 0.48, paint.tile)
		for level in range(3):
			var wy0 := F1_TOP + 0.64 + float(level) * STOREY
			for wz: float in [w_z1, w_z0]:
				_narrow_twin_window(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x_left, wy0, wz)),
					1.42, 1.90, (b + level) % 3 == 0, true)

		# 1F Side-Street Wall: clean stone plinth + high horizontal dark-framed windows (matching photo left side!)
		span(x_left, x_left + 0.42, 0.15, 0.68, bz0, bz1, paint.base)
		span(x_left, x_left + 0.42, 0.68, F1_TOP, bz0, bz1, paint.tile)
		block(Vector3(x_left - 0.01, 2.38, bmid), Vector3(0.10, 1.24, bw - 1.35), paint.frame)
		block(Vector3(x_left - 0.025, 2.38, bmid), Vector3(0.04, 1.10, bw - 1.50), paint.glass)
		for m in [-0.25, 0.0, 0.25]:
			block(Vector3(x_left - 0.045, 2.38, bmid + m * (bw - 1.45)), Vector3(0.05, 1.14, 0.045), paint.frame)
		block(Vector3(x_left - 0.07, 1.72, bmid), Vector3(0.18, 0.07, bw - 1.25), paint.cement)
	solid(x_left, -78.40, z_north, -11.35)


func _narrow_twin_window(frame: Transform3D, w: float, h: float, lit: bool, curtain_left: bool) -> void:
	var cy := h * 0.5
	# Recessed classroom ceiling glow if lit + soft sheer white curtains inside the 0.38m cavity
	if lit:
		block(frame * Vector3(0, h - 0.06, -0.22), Vector3(w - 0.16, 0.04, 0.18), wd.cool_glow, frame.basis)
	var c_side := -1.0 if curtain_left else 1.0
	block(frame * Vector3(c_side * w * 0.27, cy - 0.04, -0.14), Vector3(w * 0.34, h - 0.16, 0.03), wd.curtain, frame.basis)
	block(frame * Vector3(-c_side * w * 0.36, cy - 0.04, -0.15), Vector3(w * 0.16, h - 0.16, 0.03), wd.curtain, frame.basis)
	# Dark charcoal aluminum outer frame + center vertical mullion + upper horizontal transom (73% height)
	for sx: float in [-1.0, 1.0]:
		block(frame * Vector3(sx * (w * 0.5 - 0.028), cy, -0.04), Vector3(0.056, h, 0.09), paint.frame, frame.basis)
	for sy: float in [0.028, h - 0.028]:
		block(frame * Vector3(0, sy, -0.04), Vector3(w, 0.056, 0.09), paint.frame, frame.basis)
	block(frame * Vector3(0, cy, -0.04), Vector3(0.050, h - 0.06, 0.085), paint.frame, frame.basis)
	block(frame * Vector3(0, h * 0.73, -0.04), Vector3(w - 0.06, 0.048, 0.085), paint.frame, frame.basis)
	# Transparent window glazing + projecting concrete sill
	block(frame * Vector3(0, cy, -0.055), Vector3(w - 0.08, h - 0.08, 0.012), "GlazedStorefront", frame.basis)
	block(frame * Vector3(0, -0.035, 0.035), Vector3(w + 0.10, 0.07, 0.18), paint.cement, frame.basis)


func _wide_classroom_window_south(x: float, y0: float, front: float, w: float, h: float, lit: bool, seed_idx: int) -> void:
	var cy := y0 + h * 0.5
	# Classroom interior light strip & sheer white curtains inside the 0.38m deep window box
	if lit:
		block(Vector3(x - 0.6, y0 + h - 0.06, front - 0.24), Vector3(0.85, 0.04, 0.20), wd.cool_glow)
		block(Vector3(x + 0.7, y0 + h - 0.06, front - 0.24), Vector3(0.85, 0.04, 0.20), wd.cool_glow)
	# Draped white sheer classroom curtains on outer panes and one inner mullion (matching reference!)
	block(Vector3(x - w * 0.41, cy - 0.04, front - 0.14), Vector3(0.54, h - 0.16, 0.03), wd.curtain)
	block(Vector3(x + w * 0.41, cy - 0.04, front - 0.14), Vector3(0.50, h - 0.16, 0.03), wd.curtain)
	if seed_idx % 2 == 0:
		block(Vector3(x - w * 0.08, cy - 0.04, front - 0.16), Vector3(0.38, h - 0.16, 0.03), wd.curtain)
	# Outer dark charcoal frame + 3 vertical mullions (4 panes) + 1 upper transom bar
	for sx: float in [-1.0, 1.0]:
		block(Vector3(x + sx * (w * 0.5 - 0.03), cy, front - 0.04), Vector3(0.06, h, 0.095), paint.frame)
	for sy: float in [y0 + 0.03, y0 + h - 0.03]:
		block(Vector3(x, sy, front - 0.04), Vector3(w, 0.06, 0.095), paint.frame)
	for m: float in [-0.25, 0.0, 0.25]:
		block(Vector3(x + m * w, cy, front - 0.04), Vector3(0.052, h - 0.06, 0.09), paint.frame)
	block(Vector3(x, y0 + h * 0.73, front - 0.04), Vector3(w - 0.06, 0.05, 0.09), paint.frame)
	# Glazing + concrete window sill
	span(x - w * 0.5 + 0.04, x + w * 0.5 - 0.04, y0 + 0.04, y0 + h - 0.04, front - 0.06, front - 0.05, "GlazedStorefront")
	block(Vector3(x, y0 - 0.035, front + 0.04), Vector3(w + 0.14, 0.07, 0.19), paint.cement)


func _ac_unit_west(x_face: float, y: float, z: float) -> void:
	block(Vector3(x_face - 0.21, y + 0.25, z), Vector3(0.30, 0.50, 0.74), paint.light)
	block(Vector3(x_face - 0.37, y + 0.25, z - 0.10), Vector3(0.03, 0.36, 0.36), paint.dark)
	for bz: float in [-0.26, 0.26]:
		bar(Vector3(x_face - 0.02, y, z + bz), Vector3(x_face - 0.34, y, z + bz), 0.02, paint.iron)
		bar(Vector3(x_face - 0.02, y, z + bz), Vector3(x_face - 0.02, y - 0.20, z + bz), 0.02, paint.iron)


# ==============================================================================
# 1F STOREFRONT 1 (Curved SW Corner): 捷达电动自行车专卖 (Reusing Existing E-Bikes!)
# ==============================================================================
func _bay_corner_ebike_showroom(x_end: float, front: float) -> void:
	# Hollow Showroom Floor & Ceiling strictly bounded inside R_CORNER (no square corner overhang!)
	span(CORNER_CX, x_end, 0.15, 0.19, -11.35, front - 0.06, wd.showroom_floor)
	span(-89.12, CORNER_CX, 0.15, 0.19, -11.35, CORNER_CZ, wd.showroom_floor)
	var floor_cyl := CylinderMesh.new()
	floor_cyl.top_radius = R_CORNER - 0.05
	floor_cyl.bottom_radius = R_CORNER - 0.05
	floor_cyl.height = 0.04
	floor_cyl.radial_segments = 32
	primitive(floor_cyl, Vector3(CORNER_CX, 0.17, CORNER_CZ), wd.showroom_floor)

	span(CORNER_CX, x_end, 3.04, F1_TOP, -11.35, front - 0.06, paint.soffit)
	span(-89.12, CORNER_CX, 3.04, F1_TOP, -11.35, CORNER_CZ, paint.soffit)
	var ceil_cyl := CylinderMesh.new()
	ceil_cyl.top_radius = R_CORNER - 0.05
	ceil_cyl.bottom_radius = R_CORNER - 0.05
	ceil_cyl.height = F1_TOP - 3.04
	ceil_cyl.radial_segments = 32
	primitive(ceil_cyl, Vector3(CORNER_CX, (3.04 + F1_TOP) * 0.5, CORNER_CZ), paint.soffit)

	# Bright showroom interior back walls & partition wall
	span(-89.05, x_end, 0.19, 3.04, -11.40, -11.20, wd.showroom_wall)
	span(x_end - 0.16, x_end, 0.19, 3.04, -11.35, front - 0.06, wd.showroom_wall)
	# Angled rear display wall with built-in wooden helmet shelves (facing SW corner!)
	var hw_pose := Transform3D(Basis(Vector3.UP, -PI * 0.25), Vector3(-86.15, 0.19, -9.85))
	block(hw_pose * Vector3(0, 1.42, -0.25), Vector3(4.60, 2.84, 0.24), wd.showroom_wall, hw_pose.basis)
	block(hw_pose * Vector3(-0.95, 1.45, -0.05), Vector3(1.55, 2.25, 0.22), paint.wood_light, hw_pose.basis)
	var helmet_colors := [
		ink("WdHelmetRed", Color("#b24c3d"), 5, 0.14),
		ink("WdHelmetGold", Color("#c99e48"), 5, 0.14),
		ink("WdHelmetCream", Color("#dfd8c6"), 5, 0.14),
		ink("WdHelmetSlate", Color("#475159"), 5, 0.14),
	]
	var h_sphere := SphereMesh.new()
	h_sphere.radius = 0.115
	h_sphere.height = 0.19
	h_sphere.radial_segments = 12
	h_sphere.rings = 6
	for row in range(3):
		var sy := 1.02 + float(row) * 0.44
		block(hw_pose * Vector3(-0.95, sy - 0.09, 0.02), Vector3(1.42, 0.04, 0.24), paint.wood, hw_pose.basis)
		for col in range(3):
			var hx := -1.36 + float(col) * 0.41
			var hmat: String = helmet_colors[(row + col) % helmet_colors.size()]
			primitive(h_sphere, hw_pose * Vector3(hx, sy + 0.02, 0.04), hmat)

	# 2 Illuminated Backlit E-Bike Poster Lightboxes (left wall & right pier, matching photo!)
	for lb_pose: Transform3D in [
		Transform3D(Basis(Vector3.UP, -PI * 0.36), Vector3(-87.75, 1.92, -9.55)),
		Transform3D(Basis(Vector3.UP, -PI * 0.48), Vector3(-83.05, 1.92, -6.15)),
	]:
		block(lb_pose.origin, Vector3(0.92, 1.18, 0.06), paint.silver, lb_pose.basis)
		block(lb_pose * Vector3(0, 0, 0.036), Vector3(0.84, 1.10, 0.015), wd.lightbox, lb_pose.basis)
		# Minimalist e-bike silhouette graphic on lightbox
		for wx: float in [-0.22, 0.22]:
			block(lb_pose * Vector3(wx, -0.18, 0.048), Vector3(0.18, 0.18, 0.008), wd.ebike_fascia, lb_pose.basis)
		bar(lb_pose * Vector3(-0.22, -0.16, 0.05), lb_pose * Vector3(0.05, -0.12, 0.05), 0.024, wd.ebike_fascia)
		bar(lb_pose * Vector3(0.05, -0.12, 0.05), lb_pose * Vector3(0.18, 0.20, 0.05), 0.024, wd.ebike_fascia)

	# Warm Ceiling Downlight Array illuminating the curved showroom
	for dl: Vector3 in [
		Vector3(-87.6, 3.00, -8.4), Vector3(-86.4, 3.00, -6.8), Vector3(-84.6, 3.00, -5.6),
		Vector3(-83.4, 3.00, -5.3), Vector3(-85.8, 3.00, -8.4), Vector3(-84.2, 3.00, -7.2),
	]:
		block(dl, Vector3(0.28, 0.03, 0.28), wd.warm_glow)

	# Lush Potted Palm inside the left curved glass window
	_potted_plant(Vector3(-88.25, 0.19, -8.75), 1.45)

	# 5 Showroom Electric Bicycles & Scooters — directly reusing existing _step_through_ebike & _classic_scooter!
	# Front-left hero slate-grey step-through e-bike with wire basket
	_step_through_ebike(Vector3(-87.15, 0.19, -7.45), deg_to_rad(-132.0), Color("#6a7378"))
	# Front-right hero warm-cream step-through e-bike with wire basket
	_step_through_ebike(Vector3(-83.85, 0.19, -5.45), deg_to_rad(-114.0), Color("#d8d0be"))
	# Mid-row terracotta-red, olive-green, and silver-grey display models visible through the central doors
	_step_through_ebike(Vector3(-85.55, 0.19, -7.35), deg_to_rad(-125.0), Color("#b55744"))
	_classic_scooter(Vector3(-86.45, 0.19, -8.35), deg_to_rad(-130.0), Color("#5c6b58"))
	_classic_scooter(Vector3(-84.65, 0.19, -6.85), deg_to_rad(-118.0), Color("#8e9496"))

	# Curved Slate-Blue Fascia ("捷达电动自行车专卖") + Curved Floor-to-Ceiling Glass Curtain Wall
	var f_segs := 24
	for i in range(f_segs):
		var phi := (float(i) + 0.5) * (PI * 0.5) / float(f_segs)
		var b := Basis(Vector3.UP, phi - PI * 0.5)
		var r_f := R_CORNER + 0.08
		var chord := (PI * 0.5 * (R_CORNER + 0.12)) / float(f_segs) + 0.03
		block(Vector3(CORNER_CX - cos(phi) * r_f, 3.50, CORNER_CZ + sin(phi) * r_f),
			Vector3(chord, 0.88, 0.16), wd.ebike_fascia, b)
		block(Vector3(CORNER_CX - cos(phi) * (r_f + 0.07), 3.95, CORNER_CZ + sin(phi) * (r_f + 0.07)),
			Vector3(chord, 0.04, 0.06), paint.silver, b)
		block(Vector3(CORNER_CX - cos(phi) * (r_f + 0.07), 3.05, CORNER_CZ + sin(phi) * (r_f + 0.07)),
			Vector3(chord, 0.04, 0.06), paint.silver, b)
	# Short flat fascia continuation to x_end (-82.65)
	block(Vector3((CORNER_CX + x_end) * 0.5, 3.50, front + 0.08), Vector3(x_end - CORNER_CX + 0.06, 0.88, 0.16), wd.ebike_fascia)

	# Curved Sign Characters placed tangent along the corner arc
	var sign_chars := ["捷", "达", "电", "动", "自", "行", "车", "专", "卖"]
	for ci in range(sign_chars.size()):
		var phi_c := deg_to_rad(lerpf(23.0, 86.0, float(ci) / float(sign_chars.size() - 1)))
		var r_txt := R_CORNER + 0.175
		var ch: String = sign_chars[ci]
		text_front(ch, Vector3(CORNER_CX - cos(phi_c) * r_txt, 3.50, CORNER_CZ + sin(phi_c) * r_txt),
			0.44, Color("#f5f1e8"), phi_c - PI * 0.5, bold_font)

	# 8-Bay Curved Clear Glass Curtain Wall — bays 3 & 4 are WIDE OPEN folded glass doors!
	var g_bays := 8
	var dg := (PI * 0.5) / float(g_bays)
	for g in range(g_bays):
		var phi0 := float(g) * dg
		var phi1 := float(g + 1) * dg
		var phi_m := (float(g) + 0.5) * dg
		var b_m := Basis(Vector3.UP, phi_m - PI * 0.5)
		var r_g := R_CORNER - 0.04
		var gw := 2.0 * r_g * sin(dg * 0.5) + 0.02
		# Vertical mullion at bay start (skip center divider between open double doors g == 4!)
		if g != 4:
			var b_0 := Basis(Vector3.UP, phi0 - PI * 0.5)
			block(Vector3(CORNER_CX - cos(phi0) * r_g, 1.60, CORNER_CZ + sin(phi0) * r_g),
				Vector3(0.055, 2.90, 0.09), paint.frame, b_0)
		# Transom bar at y = 2.58
		block(Vector3(CORNER_CX - cos(phi_m) * r_g, 2.58, CORNER_CZ + sin(phi_m) * r_g),
			Vector3(gw, 0.048, 0.085), paint.frame, b_m)
		var is_door := g == 3 or g == 4
		if not is_door:
			block(Vector3(CORNER_CX - cos(phi_m) * r_g, 0.22, CORNER_CZ + sin(phi_m) * r_g),
				Vector3(gw, 0.14, 0.11), paint.base, b_m)
			block(Vector3(CORNER_CX - cos(phi_m) * r_g, (0.28 + 3.02) * 0.5, CORNER_CZ + sin(phi_m) * r_g),
				Vector3(gw - 0.04, 3.02 - 0.28, 0.014), "GlazedStorefront", b_m)
			# Tight segmented curved-glass colliders ONLY on closed glass bays (never blocking the curved sidewalk!)
			for sub in [0.25, 0.75]:
				var phi_s := lerpf(phi0, phi1, float(sub))
				var gx := CORNER_CX - cos(phi_s) * r_g
				var gz := CORNER_CZ + sin(phi_s) * r_g
				solid(gx - 0.22, gx + 0.22, gz - 0.22, gz + 0.22)
		else:
			# Upper glass transom stays glazed above the open doorway
			block(Vector3(CORNER_CX - cos(phi_m) * r_g, 2.80, CORNER_CZ + sin(phi_m) * r_g),
				Vector3(gw - 0.04, 0.42, 0.014), "GlazedStorefront", b_m)
			# Folded-open glass door leaf swinging inward at 82 deg on left (g==3) & right (g==4) jambs!
			var hinge_phi := phi0 if g == 3 else phi1
			var hinge_pos := Vector3(CORNER_CX - cos(hinge_phi) * r_g, 0.19, CORNER_CZ + sin(hinge_phi) * r_g)
			var inward_dir := Vector3(cos(hinge_phi), 0.0, -sin(hinge_phi))
			var leaf_w := gw - 0.08
			var leaf_center := hinge_pos + inward_dir * (leaf_w * 0.5) + Vector3(0, 1.18, 0)
			var leaf_yaw := (hinge_phi - PI * 0.5) + (PI * 0.46 if g == 3 else -PI * 0.46)
			var lb := Basis(Vector3.UP, leaf_yaw)
			block(leaf_center, Vector3(leaf_w, 2.34, 0.022), "GlazedStorefront", lb)
			block(leaf_center + Vector3(0, 1.16, 0), Vector3(leaf_w + 0.02, 0.05, 0.055), paint.frame, lb)
			block(leaf_center - Vector3(0, 1.16, 0), Vector3(leaf_w + 0.02, 0.05, 0.055), paint.frame, lb)
			block(hinge_pos + inward_dir * leaf_w + Vector3(0, 1.18, 0), Vector3(0.05, 2.36, 0.055), paint.frame, lb)
			var hp := hinge_pos + inward_dir * (leaf_w - 0.16) + Vector3(0, 1.05, 0)
			bar(hp - Vector3(0, 0.18, 0), hp + Vector3(0, 0.18, 0), 0.018, paint.silver)

	# Outdoor Row of Shiny New Display E-Bikes right outside the open shopfront with "惊爆价XXX!!" promo cards!
	var promo_yellow := ink("WdPromoYellow", Color("#e0be4e"), 0, 0.14)
	var promo_red := ink("WdPromoRed", Color("#b8332a"), 0, 0.14)
	var outdoor_specs := [
		[15.0, Color("#dcd6c8"), true,  "惊爆价\n1599!!"],
		[29.0, Color("#b8483c"), true,  "惊爆价\n1899!!"],
		[67.0, Color("#6e8e7e"), true,  "惊爆价\n2199!!"],
		[79.0, Color("#5a6c7d"), false, "惊爆价\n1688!!"],
		[90.0, Color("#d4c8ae"), true,  "惊爆价\n1299!!"],
	]
	for spec: Array in outdoor_specs:
		var phi_b := deg_to_rad(float(spec[0]))
		var r_out := R_CORNER + 1.15
		var pos_b := Vector3(CORNER_CX - cos(phi_b) * r_out, 0.15, CORNER_CZ + sin(phi_b) * r_out)
		# Point front wheel outward along the radial normal (-cos(phi), 0, +sin(phi))
		# Since scooter +X points along (cos(angle), 0, -sin(angle)), angle = PI - phi_b points along (-cos(phi), 0, -sin(phi)) -> wait:
		# We want (cos(a), -sin(a)) = (-cos(phi), +sin(phi)) => a = -(PI - phi) = phi - PI!
		var bike_yaw := phi_b - PI
		var col_b: Color = spec[1]
		if bool(spec[2]):
			_step_through_ebike(pos_b, bike_yaw, col_b)
		else:
			_classic_scooter(pos_b, bike_yaw, col_b)
		# Bright yellow/red "惊爆价XXX!!" cardboard tag clipped onto the front handlebar/basket!
		var out_dir := Vector3(-cos(phi_b), 0.0, sin(phi_b))
		var card_pos := pos_b + out_dir * 0.62 + Vector3(0, 0.88, 0)
		var card_yaw := phi_b - PI * 0.5
		var card_basis := Basis(Vector3.UP, card_yaw) * Basis(Vector3.RIGHT, -0.18)
		block(card_pos, Vector3(0.36, 0.25, 0.016), promo_red, card_basis)
		block(card_pos + card_basis * Vector3(0, 0, 0.009), Vector3(0.32, 0.21, 0.008), promo_yellow, card_basis)
		var lbl := text_front(String(spec[3]), card_pos + card_basis * Vector3(0, 0.005, 0.018), 0.072, Color("#a31f18"), card_yaw, bold_font)
		lbl.basis = card_basis

	# End mullion at x_end + accurate interior wall colliders (leaving curved sidewalk & open doorway 100% walkable!)
	block(Vector3(x_end - 0.03, 1.60, front - 0.04), Vector3(0.06, 2.90, 0.10), paint.frame)
	solid(-89.20, x_end, -11.45, -11.12)
	solid(x_end - 0.20, x_end + 0.04, -11.35, front)
	# Tight segmented colliders along the angled rear helmet wall (hw_pose)
	for wi in range(7):
		var w_off := lerpf(-2.1, 2.1, float(wi) / 6.0)
		var wp := hw_pose * Vector3(w_off, 0.0, -0.22)
		solid(wp.x - 0.30, wp.x + 0.30, wp.z - 0.30, wp.z + 0.30)


# ==============================================================================
# 1F STOREFRONT 2: 飞讯 / 手机电脑维修 (Protruding Sign, Double Glass Doors, Red Decals, Used Phones/PCs!)
# ==============================================================================
func _bay_feixun_repair(x0: float, x1: float, front: float) -> void:
	var mid := (x0 + x1) * 0.5
	var w := x1 - x0
	var rear_z := front - 3.60
	# Protruding Lightbox Fascia Signboard (sticking noticeably further outward +0.26m!)
	var sign_depth := 0.34
	var sign_z := front + sign_depth * 0.5 + 0.02
	var sign_face := front + sign_depth + 0.02
	block(Vector3(mid, 3.50, sign_z), Vector3(w - 0.02, 0.90, sign_depth), wd.repair_blue)
	block(Vector3(mid, 3.96, sign_z + 0.02), Vector3(w + 0.02, 0.045, sign_depth + 0.04), paint.silver)
	block(Vector3(mid, 3.04, sign_z + 0.02), Vector3(w + 0.02, 0.045, sign_depth + 0.04), paint.silver)
	for side_s: float in [-1.0, 1.0]:
		block(Vector3(mid + side_s * (w * 0.5), 3.50, sign_z + 0.02), Vector3(0.04, 0.94, sign_depth + 0.04), paint.silver)
	text_front("飞 讯", Vector3(mid, 3.67, sign_face + 0.015), 0.32, Color("#f5f2ea"), 0.0, bold_font)
	text_front("手机电脑维修", Vector3(mid, 3.30, sign_face + 0.015), 0.25, Color("#eef0f4"), 0.0, bold_font)

	# Hollow Lit Repair Workshop Interior
	span(x0, x1, 0.15, 0.19, rear_z, front + 0.06, wd.showroom_floor)
	span(x0, x1, 3.02, F1_TOP, rear_z, front - 0.02, paint.soffit)
	span(x0, x0 + 0.12, 0.19, 3.02, rear_z, front - 0.06, wd.showroom_wall)
	span(x1 - 0.12, x1, 0.19, 3.02, rear_z, front - 0.06, wd.showroom_wall)
	span(x0, x1, 0.19, 3.02, rear_z, rear_z + 0.14, wd.showroom_wall)
	block(Vector3(mid, 2.99, front - 1.10), Vector3(w - 0.65, 0.03, 0.28), wd.cool_glow)
	block(Vector3(mid, 2.99, front - 2.35), Vector3(w - 0.65, 0.03, 0.28), wd.warm_glow)

	# Glass Showcase Counter + Repair Bench PACKED with Used Second-Hand Phones & Laptops!
	var cnt_x0 := x0 + 0.22
	var cnt_x1 := x1 - 0.26
	var cnt_cx := (cnt_x0 + cnt_x1) * 0.5
	var cnt_w := cnt_x1 - cnt_x0
	var cnt_z := front - 1.65
	# Lower cabinet base + illuminated glass display tier (y = 0.68 .. 1.02)
	span(cnt_x0, cnt_x1, 0.19, 0.68, cnt_z - 0.34, cnt_z + 0.34, paint.light)
	span(cnt_x0 + 0.04, cnt_x1 - 0.04, 0.68, 0.72, cnt_z - 0.30, cnt_z + 0.30, wd.white)
	block(Vector3(cnt_cx, 1.02, cnt_z), Vector3(cnt_w, 0.022, 0.68), "GlazedStorefront")
	block(Vector3(cnt_cx, 0.85, cnt_z + 0.33), Vector3(cnt_w - 0.04, 0.34, 0.015), "GlazedStorefront")
	for cx_post: float in [cnt_x0 + 0.02, cnt_cx, cnt_x1 - 0.02]:
		bar(Vector3(cx_post, 0.68, cnt_z + 0.33), Vector3(cx_post, 1.02, cnt_z + 0.33), 0.025, paint.aluminum)
		bar(Vector3(cx_post, 0.68, cnt_z - 0.33), Vector3(cx_post, 1.02, cnt_z - 0.33), 0.025, paint.aluminum)
	# Pile of 24+ Used Smartphones neatly arranged & stacked inside the glass showcase counter!
	var phone_bodies := [
		paint.dark, paint.silver,
		ink("WdPhoneRose", Color("#b88a7d"), 9, 0.15),
		ink("WdPhoneBlue", Color("#4e6980"), 9, 0.15),
		wd.white
	]
	for pi in range(18):
		var px := lerpf(cnt_x0 + 0.18, cnt_x0 + 1.58, float(pi % 9) / 8.0)
		var pz := cnt_z + (0.14 if pi < 9 else -0.10) + sin(float(pi) * 2.1) * 0.02
		var p_yaw := sin(float(pi) * 1.7) * 0.18
		var p_mat: String = phone_bodies[pi % phone_bodies.size()]
		var pb := Basis(Vector3.UP, p_yaw)
		block(Vector3(px, 0.735, pz), Vector3(0.085, 0.016, 0.16), p_mat, pb)
		block(Vector3(px, 0.745, pz), Vector3(0.074, 0.005, 0.142), paint.dark, pb)
		# Stack a second old phone on half of them!
		if pi % 3 == 0:
			block(Vector3(px + 0.01, 0.756, pz), Vector3(0.082, 0.015, 0.155), phone_bodies[(pi + 2) % phone_bodies.size()], Basis(Vector3.UP, p_yaw + 0.25))
	# Stacks of Used Laptops & Opened Notebooks on the right half & top of the counter!
	for li in range(3):
		var lx := cnt_cx + 0.30 + float(li) * 0.42
		var lz := cnt_z + (0.04 if li % 2 == 0 else -0.06)
		var lmat: String = paint.silver if li != 1 else paint.dark
		# Closed laptop stack inside/on top of counter
		block(Vector3(lx, 0.75, lz), Vector3(0.32, 0.026, 0.24), lmat, Basis(Vector3.UP, float(li - 1) * 0.14))
		block(Vector3(lx + 0.01, 0.78, lz), Vector3(0.31, 0.024, 0.23), paint.dark, Basis(Vector3.UP, float(li - 1) * 0.22))
		# Open used laptop sitting on top of the glass counter!
		var top_y := 1.045
		block(Vector3(lx, top_y, lz + 0.06), Vector3(0.32, 0.018, 0.22), lmat, Basis(Vector3.UP, -0.12 + float(li) * 0.12))
		block(Vector3(lx, top_y + 0.11, lz - 0.05), Vector3(0.32, 0.21, 0.016), lmat, Basis(Vector3.UP, -0.12 + float(li) * 0.12) * Basis(Vector3.RIGHT, -0.22))
		block(Vector3(lx, top_y + 0.11, lz - 0.04), Vector3(0.28, 0.17, 0.008), wd.cool_glow if li == 1 else paint.dark, Basis(Vector3.UP, -0.12 + float(li) * 0.12) * Basis(Vector3.RIGHT, -0.22))

	# Rear Repair Bench with Stacked Desktop PC Towers, Used LCD Monitors & White Articulated Lamp
	span(x0 + 0.20, x1 - 0.20, 0.19, 0.86, rear_z + 0.16, rear_z + 0.86, paint.wood_light)
	for tower_x: float in [x0 + 0.46, x0 + 0.78]:
		block(Vector3(tower_x, 1.08, rear_z + 0.50), Vector3(0.21, 0.44, 0.42), paint.dark)
		block(Vector3(tower_x, 1.18, rear_z + 0.715), Vector3(0.16, 0.06, 0.012), paint.silver)
	for mon_x: float in [mid - 0.22, mid + 0.42, x1 - 0.56]:
		block(Vector3(mon_x, 1.12, rear_z + 0.46), Vector3(0.46, 0.34, 0.04), paint.dark)
		block(Vector3(mon_x, 0.92, rear_z + 0.46), Vector3(0.12, 0.12, 0.14), paint.iron)
	# Signature white articulated repair lamp on the front-left of counter
	var lamp_base := Vector3(cnt_x0 + 0.20, 1.03, cnt_z - 0.12)
	bar(lamp_base, lamp_base + Vector3(-0.06, 0.38, 0.0), 0.020, wd.white)
	bar(lamp_base + Vector3(-0.06, 0.38, 0.0), lamp_base + Vector3(0.28, 0.56, 0.06), 0.018, wd.white)
	block(lamp_base + Vector3(0.32, 0.52, 0.06), Vector3(0.16, 0.08, 0.11), wd.white, Basis(Vector3.BACK, -0.45))

	# Right Wall Grid of Colorful Packaged Phone Cases
	var case_mats := [
		ink("WdCaseRust", Color("#b86b52"), 5, 0.16),
		ink("WdCaseCream", Color("#e2dac8"), 5, 0.16),
		ink("WdCaseTan", Color("#c49a6c"), 5, 0.16),
		ink("WdCaseBlue", Color("#587a96"), 5, 0.16),
	]
	block(Vector3(x1 - 0.13, 1.62, front - 1.55), Vector3(0.03, 1.36, 1.65), paint.wood_light)
	for r in range(4):
		for c in range(5):
			var cy := 1.12 + float(r) * 0.31
			var cz := front - 0.88 - float(c) * 0.30
			var cmat: String = case_mats[(r + c) % case_mats.size()]
			block(Vector3(x1 - 0.155, cy, cz), Vector3(0.025, 0.22, 0.14), cmat)

	# Centered WIDE-OPEN Double Glass Doors (双开玻璃门敞开) + Fixed Sidelights with Bold Red Vertical Decals!
	var d_x0 := mid - 0.78
	var d_x1 := mid + 0.78
	for mx: float in [x0 + 0.04, d_x0, d_x1, x1 - 0.04]:
		block(Vector3(mx, 1.60, front - 0.04), Vector3(0.052, 2.86, 0.09), paint.frame)
	block(Vector3(mid, 3.00, front - 0.04), Vector3(w - 0.04, 0.055, 0.09), paint.frame)
	block(Vector3(mid, 2.48, front - 0.04), Vector3(w - 0.04, 0.048, 0.085), paint.frame)
	# Transom glass stays continuous above the open double doorway
	span(x0 + 0.06, x1 - 0.06, 2.50, 2.98, front - 0.055, front - 0.042, "GlazedStorefront")
	# Left & Right fixed glass sidelights (non-moving glass!) with stone kickplates
	span(x0 + 0.06, d_x0, 0.19, 0.28, front - 0.10, front + 0.02, paint.base)
	span(d_x1, x1 - 0.06, 0.19, 0.28, front - 0.10, front + 0.02, paint.base)
	span(x0 + 0.06, d_x0 - 0.02, 0.28, 2.48, front - 0.055, front - 0.042, "GlazedStorefront")
	span(d_x1 + 0.02, x1 - 0.06, 0.28, 2.48, front - 0.055, front - 0.042, "GlazedStorefront")
	# Open double glass door leaves swung inward at ~85 deg along d_x0 & d_x1!
	var leaf_w := 0.72
	for side_s: float in [-1.0, 1.0]:
		var hinge_x := d_x0 if side_s < 0.0 else d_x1
		var leaf_x := hinge_x - side_s * 0.04
		var leaf_z := front - 0.08 - leaf_w * 0.5
		block(Vector3(leaf_x, 1.33, leaf_z), Vector3(0.018, 2.24, leaf_w), "GlazedStorefront")
		block(Vector3(leaf_x, 2.44, leaf_z), Vector3(0.048, 0.048, leaf_w + 0.02), paint.frame)
		block(Vector3(leaf_x, 0.22, leaf_z), Vector3(0.048, 0.048, leaf_w + 0.02), paint.frame)
		bar(Vector3(leaf_x, 0.20, front - 0.08 - leaf_w), Vector3(leaf_x, 2.46, front - 0.08 - leaf_w), 0.045, paint.frame)
		var hx := leaf_x - side_s * 0.04
		var hz := front - 0.08 - leaf_w + 0.14
		bar(Vector3(hx, 0.96, hz), Vector3(hx, 1.38, hz), 0.018, paint.silver)
	# Bold Red Vinyl Glass Decals moved cleanly onto the LEFT & RIGHT FIXED SIDELIGHT GLASS!
	var decal_red := Color("#c92a22")
	var left_fix_cx := (x0 + 0.04 + d_x0) * 0.5
	var right_fix_cx := (d_x1 + x1 - 0.04) * 0.5
	text_front("手\n机\n维\n修\n办\n卡", Vector3(left_fix_cx, 1.48, front - 0.012), 0.215, decal_red, 0.0, bold_font)
	text_front("电\n脑\n回\n收\n入\n网", Vector3(right_fix_cx, 1.48, front - 0.012), 0.215, decal_red, 0.0, bold_font)
	# Perimeter & counter collision leaving the open double doors & front floor walkable!
	solid(x0, d_x0, front - 0.14, front + 0.04)
	solid(d_x1, x1, front - 0.14, front + 0.04)
	solid(x0, x0 + 0.16, rear_z, front)
	solid(x1 - 0.16, x1, rear_z, front)
	solid(x0, x1, rear_z, cnt_z + 0.36)


func _west_street_props() -> void:
	begin_section(self, "WestStreetUtilitiesAndProps")
	# Keep south-curb streetlamps far from blocking the main facade sightlines
	for lx: float in [-88.0, -49.5]:
		var foot := Vector3(lx, 0.15, Layout.ROAD_SOUTH_EDGE + 0.24)
		bar(foot, foot + Vector3(0, 4.85, 0), 0.082, paint.iron)
		bar(foot + Vector3(0, 4.85, 0), foot + Vector3(0.0, 5.18, -1.12), 0.060, paint.iron)
		block(foot + Vector3(0.0, 5.18, -1.16), Vector3(0.28, 0.09, 0.45), paint.bulb)
		solid(lx - 0.12, lx + 0.12, foot.z - 0.12, foot.z + 0.12)
	finish_section()


func _street_trash_bin(at: Vector3) -> void:
	block(at + Vector3(-0.22, 0.42, 0), Vector3(0.36, 0.78, 0.34), wd.fit_blue)
	block(at + Vector3(0.22, 0.42, 0), Vector3(0.36, 0.78, 0.34), wd.park_green)
	block(at + Vector3(0, 0.88, 0), Vector3(0.86, 0.08, 0.40), paint.silver)
	solid(at.x - 0.45, at.x + 0.45, at.z - 0.22, at.z + 0.22)


func _riverside_pocket_park() -> void:
	# Authentic Chinese Neighborhood Riverside Pocket Park ("兴华河滨公园"):
	# Directly south of the Vocational School & directly west of 正宗川渝桥洞火锅!
	begin_section(self, "RiversidePocketPark")
	var x0 := Layout.WEST_SCHOOL_LEFT # -89.20
	var x1 := -40.50
	var z0 := Layout.RIVER_SOUTH_EDGE # 21.35
	var z1 := Layout.WENMING_ROAD_NORTH # 36.85
	var cx := -65.0
	var cz := 29.1

	span(x0, x1, -0.06, 0.15, z0, z1, wd.flagstone)

	# Four lawn beds framing the cross-axis flagstone walks & central pavilion plaza
	var lawns: Array[Rect2] = [
		Rect2(x0 + 1.8, z0 + 2.4, 16.5, 4.8),  # NW lawn (chess tables & cobblestone path)
		Rect2(x0 + 1.8, cz + 2.0, 16.5, 4.4),  # SW lawn (shaded chess table & benches)
		Rect2(-57.8, z0 + 2.4, 15.2, 4.8),     # NE lawn (outdoor concrete ping-pong table!)
		Rect2(-57.8, cz + 2.0, 15.2, 4.4),     # SE lawn (community fitness path!)
	]
	for lr: Rect2 in lawns:
		span(lr.position.x, lr.end.x, 0.15, 0.195, lr.position.y, lr.end.y, wd.grass)
		span(lr.position.x - 0.10, lr.end.x + 0.10, 0.15, 0.22, lr.position.y - 0.10, lr.position.y + 0.06, wd.curb)
		span(lr.position.x - 0.10, lr.end.x + 0.10, 0.15, 0.22, lr.end.y - 0.06, lr.end.y + 0.10, wd.curb)
		span(lr.position.x - 0.10, lr.position.x + 0.06, 0.15, 0.22, lr.position.y, lr.end.y, wd.curb)
		span(lr.end.x - 0.06, lr.end.x + 0.10, 0.15, 0.22, lr.position.y, lr.end.y, wd.curb)

	# Central circular stone plaza around the pavilion
	var plaza := CylinderMesh.new()
	plaza.top_radius = 5.20
	plaza.bottom_radius = 5.30
	plaza.height = 0.04
	plaza.radial_segments = 24
	primitive(plaza, Vector3(cx, 0.165, cz), wd.park_stone)

	# Low perimeter boxwood hedges + flowering shrub accents along Wenming Road south edge
	for hx: Vector2 in [Vector2(-87.2, -73.0), Vector2(-60.5, -45.5)]:
		var hmid := (hx.x + hx.y) * 0.5
		var hw := hx.y - hx.x
		span(hx.x, hx.y, 0.15, 0.30, z1 - 1.05, z1 - 0.45, wd.curb)
		block(Vector3(hmid, 0.56, z1 - 0.75), Vector3(hw - 0.20, 0.58, 0.56), wd.hedge)
		solid(hx.x, hx.y, z1 - 1.06, z1 - 0.44)
	# Scattered flowering rose/forsythia clusters tucked along lawn corners
	for fpos: Vector3 in [
		Vector3(-72.2, 0.22, 24.4), Vector3(-57.2, 0.22, 24.4),
		Vector3(-72.2, 0.22, 31.6), Vector3(-57.2, 0.22, 31.6),
		Vector3(-86.5, 0.22, 28.1), Vector3(-43.2, 0.22, 27.6)
	]:
		block(fpos + Vector3(0, 0.22, 0), Vector3(0.95, 0.46, 0.85), wd.hedge)
		for fi in range(6):
			var off := Vector3(sin(float(fi) * 1.9) * 0.34, 0.46 + float(fi % 2) * 0.06, cos(float(fi) * 2.3) * 0.30)
			block(fpos + off, Vector3(0.14, 0.12, 0.14), wd.flower_pink if fi % 2 == 0 else wd.flower_gold)

	_park_carved_boulder(Vector3(-73.8, 0.15, z0 + 1.55))
	_park_bulletin_board(Vector3(-74.6, 0.15, z1 - 1.05))
	_river_chief_sign(Vector3(-60.8, 0.15, z0 + 0.55))
	_park_pavilion(Vector3(cx, 0.15, cz))
	_cobblestone_massage_path(-86.0, -75.0, 24.7)
	_concrete_ping_pong_table(Vector3(-50.2, 0.195, 26.2))
	_park_fitness_zone(Vector3(-50.2, 0.195, 33.2))
	_park_stone_table(Vector3(-79.8, 0.195, 26.8))
	_park_stone_table(Vector3(-76.8, 0.195, 33.2))

	for b_spec in [
		[Vector3(-82.5, 0.15, z0 + 1.25), 0.0],
		[Vector3(-76.2, 0.15, z0 + 1.25), 0.0],
		[Vector3(-55.0, 0.15, z0 + 1.25), 0.0],
		[Vector3(-46.5, 0.15, z0 + 1.25), 0.0],
		[Vector3(-82.0, 0.15, cz), PI],
		[Vector3(-46.8, 0.15, cz - 0.1), PI],
	]:
		_park_bench(b_spec[0], float(b_spec[1]))
	_street_trash_bin(Vector3(-67.2, 0.15, z0 + 1.15))
	_street_trash_bin(Vector3(-58.8, 0.15, z1 - 1.25))
	for lsign: Vector3 in [Vector3(-84.0, 0.195, 28.0), Vector3(-56.2, 0.195, 28.2)]:
		bar(lsign, lsign + Vector3(0, 0.42, 0), 0.018, wd.park_green)
		block(lsign + Vector3(0, 0.44, 0), Vector3(0.42, 0.24, 0.03), wd.park_green, Basis(Vector3.RIGHT, -0.30))
		text_front("爱护花草", lsign + Vector3(0, 0.45, 0.02), 0.075, Color("#eee8d6"))

	for lp: Vector3 in [
		Vector3(-84.5, 0.15, cz), Vector3(-70.8, 0.15, z0 + 1.8),
		Vector3(-59.2, 0.15, z0 + 1.8), Vector3(-61.5, 0.15, z1 - 1.4),
		Vector3(-44.0, 0.15, cz)
	]:
		bar(lp, lp + Vector3(0, 3.35, 0), 0.055, wd.park_green)
		var globe := SphereMesh.new()
		globe.radius = 0.18
		globe.height = 0.36
		globe.radial_segments = 12
		globe.rings = 6
		primitive(globe, lp + Vector3(0, 3.48, 0), paint.bulb)
		solid(lp.x - 0.10, lp.x + 0.10, lp.z - 0.10, lp.z + 0.10)

	var leaves: Array[String] = []
	for i in range(4):
		leaves.append(ink("WdParkLeaf%d" % i, Color(["#4e5f45", "#5a6b4d", "#667456", "#465740"][i]), 12))
	var foliage: Dictionary = {}
	for lf in leaves:
		foliage[lf] = []
	var tree_spots: Array[Vector2] = [
		Vector2(-86.5, 25.8), Vector2(-82.5, 24.4), Vector2(-73.5, 25.6),
		Vector2(-56.2, 24.4), Vector2(-43.6, 25.0), Vector2(-86.2, 33.4),
		Vector2(-80.2, 33.8), Vector2(-71.8, 33.8), Vector2(-56.8, 33.8),
		Vector2(-43.2, 33.2), Vector2(-43.2, 29.0),
	]
	for tp: Vector2 in tree_spots:
		_park_tree(tp, leaves, foliage, random.randf_range(4.2, 5.4))

	var spray := _park_leaf_spray()
	for lf in leaves:
		var masses: Array = foliage[lf]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = spray
		mm.instance_count = masses.size()
		for i in range(masses.size()):
			mm.set_instance_transform(i, masses[i])
		var crowns := MultiMeshInstance3D.new()
		crowns.name = "%sCrowns" % lf
		crowns.multimesh = mm
		crowns.material_override = materials[lf]
		section.add_child(crowns)
	finish_section()


func _park_carved_boulder(at: Vector3) -> void:
	span(at.x - 1.35, at.x + 1.35, at.y, at.y + 0.22, at.z - 0.65, at.z + 0.65, wd.park_stone)
	block(at + Vector3(0.0, 0.82, 0.0), Vector3(2.15, 1.24, 0.78), wd.boulder, Basis(Vector3.UP, 0.08))
	block(at + Vector3(-0.62, 0.68, 0.06), Vector3(1.10, 0.96, 0.84), wd.boulder, Basis(Vector3.BACK, 0.24))
	block(at + Vector3(0.68, 0.62, -0.04), Vector3(1.02, 0.88, 0.80), wd.boulder, Basis(Vector3.BACK, -0.22))
	block(at + Vector3(-0.12, 1.38, -0.02), Vector3(1.25, 0.42, 0.64), wd.boulder, Basis(Vector3.BACK, 0.12))
	text_front("兴华河滨公园", at + Vector3(0.0, 0.88, 0.42), 0.28, Color("#9a2c24"), 0.08)
	text_front("兴华河滨公园", at + Vector3(0.0, 0.88, -0.42), 0.28, Color("#9a2c24"), PI + 0.08)
	solid(at.x - 1.35, at.x + 1.35, at.z - 0.65, at.z + 0.65)


func _park_bulletin_board(at: Vector3) -> void:
	for sx: float in [-1.85, 1.85]:
		bar(at + Vector3(sx, 0, 0), at + Vector3(sx, 2.38, 0), 0.055, wd.park_green)
	block(at + Vector3(0, 1.50, 0), Vector3(3.62, 1.34, 0.14), wd.park_green)
	block(at + Vector3(0, 1.48, -0.08), Vector3(3.40, 1.12, 0.02), paint.light)
	block(at + Vector3(0, 2.08, -0.085), Vector3(3.40, 0.22, 0.025), wd.flower_red)
	text_front("兴 华 社 区 文 明 宣 传 栏", at + Vector3(0, 2.08, -0.105), 0.14, Color("#f7ebd4"), PI)
	for pi in range(3):
		var px := 1.10 - float(pi) * 1.10
		var pt: String = ["文明市民公约\n爱护公共设施\n保持河道清洁", "全民健身提示\n合理使用器材\n注意安全锻炼", "社区便民通知\n每周三义诊\n垃圾分类投放"][pi]
		block(at + Vector3(px, 1.42, -0.095), Vector3(0.96, 0.86, 0.01), wd.white)
		text_front(pt, at + Vector3(px, 1.44, -0.108), 0.085, Color("#3a3d3b"), PI)
	block(at + Vector3(0, 2.38, -0.04), Vector3(4.15, 0.10, 0.82), wd.park_green, Basis(Vector3.RIGHT, -0.12))
	solid(at.x - 1.95, at.x + 1.95, at.z - 0.20, at.z + 0.20)


func _river_chief_sign(at: Vector3) -> void:
	for sx: float in [-0.52, 0.52]:
		bar(at + Vector3(sx, 0, 0), at + Vector3(sx, 1.82, 0), 0.032, paint.silver)
	block(at + Vector3(0, 1.38, 0), Vector3(1.18, 0.88, 0.06), wd.fit_blue)
	block(at + Vector3(0, 1.32, 0.038), Vector3(1.06, 0.66, 0.015), paint.light)
	text_front("河 长 制 公 示 牌", at + Vector3(0, 1.72, 0.042), 0.095, Color("#f2eee4"))
	text_front("兴华河段\n河长：王建国\n爱护河道 严禁排污", at + Vector3(0, 1.34, 0.052), 0.075, Color("#2c3f52"))
	solid(at.x - 0.62, at.x + 0.62, at.z - 0.12, at.z + 0.12)


func _cobblestone_massage_path(x0: float, x1: float, z: float) -> void:
	span(x0, x1, 0.19, 0.23, z - 0.52, z + 0.52, wd.curb)
	span(x0 + 0.10, x1 - 0.10, 0.22, 0.245, z - 0.42, z + 0.42, wd.flagstone)
	var steps := 36
	for i in range(steps):
		var px := lerpf(x0 + 0.24, x1 - 0.24, float(i) / float(steps - 1))
		for row in range(3):
			var pz := z - 0.26 + float(row) * 0.26 + sin(float(i * 3 + row)) * 0.04
			block(Vector3(px, 0.258, pz), Vector3(0.11, 0.036, 0.085),
				wd.pebble_a if (i + row) % 2 == 0 else wd.pebble_b,
				Basis(Vector3.UP, float(i * 1.3 + row)))


func _concrete_ping_pong_table(at: Vector3) -> void:
	span(at.x - 3.6, at.x + 3.6, at.y - 0.02, at.y + 0.015, at.z - 1.85, at.z + 1.85, wd.park_stone)
	for lx: float in [-0.95, 0.95]:
		block(at + Vector3(lx, 0.38, 0), Vector3(0.18, 0.72, 1.18), wd.curb)
	block(at + Vector3(0, 0.78, 0), Vector3(2.74, 0.09, 1.52), wd.pingpong_green)
	block(at + Vector3(0, 0.83, -0.73), Vector3(2.70, 0.01, 0.03), wd.white)
	block(at + Vector3(0, 0.83, 0.73), Vector3(2.70, 0.01, 0.03), wd.white)
	block(at + Vector3(-1.34, 0.83, 0), Vector3(0.03, 0.01, 1.48), wd.white)
	block(at + Vector3(1.34, 0.83, 0), Vector3(0.03, 0.01, 1.48), wd.white)
	block(at + Vector3(0, 0.83, 0), Vector3(2.68, 0.01, 0.02), wd.white)
	for nz: float in [-0.78, 0.78]:
		bar(at + Vector3(0, 0.78, nz), at + Vector3(0, 0.98, nz), 0.016, paint.iron)
	block(at + Vector3(0, 0.90, 0), Vector3(0.02, 0.14, 1.56), paint.silver)
	solid(at.x - 1.48, at.x + 1.48, at.z - 0.86, at.z + 0.86)


func _park_pavilion(at: Vector3) -> void:
	span(at.x - 2.65, at.x + 2.65, at.y, at.y + 0.16, at.z - 2.65, at.z + 2.65, wd.park_stone)
	span(at.x - 2.35, at.x + 2.35, at.y + 0.16, at.y + 0.32, at.z - 2.35, at.z + 2.35, wd.flagstone)
	var col_r := 1.92
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var cx := at.x + sx * col_r
			var cz := at.z + sz * col_r
			block(Vector3(cx, at.y + 0.44, cz), Vector3(0.32, 0.24, 0.32), wd.park_stone)
			var col := CylinderMesh.new()
			col.top_radius = 0.105
			col.bottom_radius = 0.115
			col.height = 2.72
			col.radial_segments = 12
			primitive(col, Vector3(cx, at.y + 1.80, cz), wd.pavilion_wood)
			solid(cx - 0.18, cx + 0.18, cz - 0.18, cz + 0.18)
	for sx: float in [-1.0, 1.0]:
		var bx := at.x + sx * col_r
		block(Vector3(bx, at.y + 0.72, at.z), Vector3(0.46, 0.08, 3.25), paint.wood)
		block(Vector3(bx + sx * 0.18, at.y + 1.08, at.z), Vector3(0.08, 0.56, 3.25), wd.pavilion_wood)
		solid(bx - 0.28, bx + 0.28, at.z - 1.65, at.z + 1.65)
	block(Vector3(at.x, at.y + 3.12, at.z - col_r), Vector3(4.25, 0.20, 0.22), wd.pavilion_wood)
	block(Vector3(at.x, at.y + 3.12, at.z + col_r), Vector3(4.25, 0.20, 0.22), wd.pavilion_wood)
	block(Vector3(at.x - col_r, at.y + 3.12, at.z), Vector3(0.22, 0.20, 4.25), wd.pavilion_wood)
	block(Vector3(at.x + col_r, at.y + 3.12, at.z), Vector3(0.22, 0.20, 4.25), wd.pavilion_wood)
	for sz_s: float in [-1.0, 1.0]:
		var fz := at.z + sz_s * col_r
		block(Vector3(at.x, at.y + 2.74, fz), Vector3(3.65, 0.06, 0.08), wd.pavilion_wood)
		for fi in range(9):
			var fx := lerpf(at.x - 1.65, at.x + 1.65, float(fi) / 8.0)
			block(Vector3(fx, at.y + 2.90, fz), Vector3(0.05, 0.28, 0.06), wd.pavilion_wood)
	for sz_s: float in [-1.0, 1.0]:
		var pz := at.z + sz_s * (col_r + 0.14)
		block(Vector3(at.x, at.y + 2.86, pz), Vector3(1.18, 0.44, 0.06), wd.pavilion_wood)
		text_front("听 风 亭", Vector3(at.x, at.y + 2.86, pz + sz_s * 0.04), 0.22, Color("#e8cf97"), 0.0 if sz_s > 0.0 else PI)
	bar(Vector3(at.x, at.y + 3.30, at.z), Vector3(at.x, at.y + 2.82, at.z), 0.018, paint.iron)
	var lant := CylinderMesh.new()
	lant.top_radius = 0.16
	lant.bottom_radius = 0.14
	lant.height = 0.34
	lant.radial_segments = 10
	primitive(lant, Vector3(at.x, at.y + 2.66, at.z), wd.lantern)
	for tier in range(5):
		var s := 5.75 - float(tier) * 0.96
		var ty := at.y + 3.30 + float(tier) * 0.28
		block(Vector3(at.x, ty, at.z), Vector3(s, 0.24, s), wd.pavilion_tile)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var ridge_top := Vector3(at.x, at.y + 4.55, at.z)
			var corner_tip := Vector3(at.x + sx * 3.05, at.y + 3.38, at.z + sz * 3.05)
			bar(ridge_top, corner_tip, 0.07, wd.pavilion_tile)
			bar(corner_tip, corner_tip + Vector3(sx * 0.24, 0.20, sz * 0.24), 0.06, wd.pavilion_wood)
	var finial := CylinderMesh.new()
	finial.top_radius = 0.04
	finial.bottom_radius = 0.14
	finial.height = 0.56
	finial.radial_segments = 10
	primitive(finial, Vector3(at.x, at.y + 4.84, at.z), wd.pavilion_wood)


func _park_fitness_zone(center: Vector3) -> void:
	span(center.x - 5.2, center.x + 5.2, center.y - 0.02, center.y + 0.02, center.z - 1.85, center.z + 1.85, wd.fitness_mat)
	var sb := center + Vector3(-4.55, 0.02, -1.35)
	for sx: float in [-0.36, 0.36]:
		bar(sb + Vector3(sx, 0, 0), sb + Vector3(sx, 1.65, 0), 0.028, wd.fit_blue)
	block(sb + Vector3(0, 1.28, 0), Vector3(0.86, 0.72, 0.05), wd.fit_blue)
	block(sb + Vector3(0, 1.24, 0.032), Vector3(0.76, 0.54, 0.015), paint.light)
	text_front("全民健身路径", sb + Vector3(0, 1.56, 0.038), 0.085, Color("#f2eee4"))
	text_front("中国体育彩票\n公益金资助\n请规范使用器材", sb + Vector3(0, 1.24, 0.046), 0.068, Color("#2b4056"))
	solid(sb.x - 0.45, sb.x + 0.45, sb.z - 0.12, sb.z + 0.12)

	var sw := center + Vector3(-2.6, 0.02, 0.15)
	bar(sw + Vector3(-0.75, 0, 0), sw + Vector3(-0.75, 1.48, 0), 0.045, wd.fit_blue)
	bar(sw + Vector3(0.75, 0, 0), sw + Vector3(0.75, 1.48, 0), 0.045, wd.fit_blue)
	bar(sw + Vector3(-0.75, 1.46, 0), sw + Vector3(0.75, 1.46, 0), 0.045, wd.fit_yellow)
	for px: float in [-0.35, 0.35]:
		bar(sw + Vector3(px, 1.44, 0), sw + Vector3(px, 0.28, 0.14), 0.026, wd.fit_yellow)
		block(sw + Vector3(px, 0.26, 0.16), Vector3(0.18, 0.05, 0.32), wd.fit_blue)
	solid(sw.x - 0.85, sw.x + 0.85, sw.z - 0.45, sw.z + 0.45)

	var wt := center + Vector3(0.0, 0.02, 0.10)
	bar(wt, wt + Vector3(0, 1.28, 0), 0.055, wd.fit_blue)
	for a_idx in range(3):
		var ang := float(a_idx) * TAU / 3.0
		var dir := Vector3(cos(ang), 0, sin(ang))
		bar(wt + Vector3(0, 1.15, 0), wt + Vector3(0, 1.15, 0) + dir * 0.58, 0.03, wd.fit_yellow)
		var disc := CylinderMesh.new()
		disc.top_radius = 0.24
		disc.bottom_radius = 0.24
		disc.height = 0.05
		disc.radial_segments = 14
		primitive(disc, wt + Vector3(0, 0.08, 0) + dir * 0.56, wd.fit_yellow)
	solid(wt.x - 0.80, wt.x + 0.80, wt.z - 0.80, wt.z + 0.80)

	var tc := center + Vector3(2.3, 0.02, 0.10)
	bar(tc, tc + Vector3(0, 1.42, 0), 0.055, wd.fit_blue)
	for sx: float in [-0.34, 0.34]:
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.28
		wheel.bottom_radius = 0.28
		wheel.height = 0.045
		wheel.radial_segments = 16
		primitive(wheel, tc + Vector3(sx, 1.24, 0.16), wd.fit_yellow, Vector3(PI * 0.5, 0, 0))
	solid(tc.x - 0.65, tc.x + 0.65, tc.z - 0.35, tc.z + 0.35)

	var hb := center + Vector3(4.0, 0.02, 0.10)
	bar(hb + Vector3(-0.75, 0, 0), hb + Vector3(-0.75, 2.15, 0), 0.045, wd.fit_blue)
	bar(hb + Vector3(0.75, 0, 0), hb + Vector3(0.75, 2.15, 0), 0.045, wd.fit_blue)
	bar(hb + Vector3(-0.75, 2.12, 0), hb + Vector3(0.75, 2.12, 0), 0.032, paint.silver)
	solid(hb.x - 0.85, hb.x + 0.85, hb.z - 0.20, hb.z + 0.20)


func _park_stone_table(at: Vector3) -> void:
	var top := CylinderMesh.new()
	top.top_radius = 0.62
	top.bottom_radius = 0.62
	top.height = 0.09
	top.radial_segments = 18
	primitive(top, at + Vector3(0, 0.74, 0), wd.park_stone)
	block(at + Vector3(0, 0.79, 0), Vector3(0.64, 0.008, 0.68), wd.curb)
	for li in range(5):
		var lx := lerpf(-0.28, 0.28, float(li) / 4.0)
		block(at + Vector3(lx, 0.796, 0), Vector3(0.01, 0.004, 0.62), paint.dark)
		block(at + Vector3(0, 0.796, lx), Vector3(0.58, 0.004, 0.01), paint.dark)
	var ped := CylinderMesh.new()
	ped.top_radius = 0.22
	ped.bottom_radius = 0.28
	ped.height = 0.70
	ped.radial_segments = 12
	primitive(ped, at + Vector3(0, 0.35, 0), wd.curb)
	for i in range(4):
		var ang := float(i) * PI * 0.5 + 0.35
		var sp := at + Vector3(cos(ang) * 0.96, 0.22, sin(ang) * 0.96)
		var stool := CylinderMesh.new()
		stool.top_radius = 0.21
		stool.bottom_radius = 0.19
		stool.height = 0.44
		stool.radial_segments = 12
		primitive(stool, sp, wd.park_stone)
	solid(at.x - 1.15, at.x + 1.15, at.z - 1.15, at.z + 1.15)


func _park_bench(at: Vector3, yaw: float) -> void:
	var frame := Basis(Vector3.UP, yaw)
	block(at + frame * Vector3(0, 0.44, 0), Vector3(1.68, 0.07, 0.44), paint.wood, frame)
	block(at + frame * Vector3(0, 0.74, -0.19), Vector3(1.68, 0.36, 0.06), paint.wood, frame)
	for sx: float in [-0.66, 0.66]:
		block(at + frame * Vector3(sx, 0.22, 0), Vector3(0.08, 0.44, 0.42), paint.iron, frame)
	solid(at.x - 0.88, at.x + 0.88, at.z - 0.30, at.z + 0.30)


func _park_tree(at: Vector2, leaves: Array[String], foliage: Dictionary, height: float) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.068
	trunk.bottom_radius = 0.138
	trunk.height = height * 0.72
	trunk.radial_segments = 12
	primitive(trunk, Vector3(at.x, 0.19 + trunk.height * 0.5, at.y), wd.trunk, Vector3(0, 0, 0.03))
	for i in range(36):
		var theta := random.randf_range(0.0, TAU)
		var radius := random.randf_range(0.20, 1.15)
		var top := Vector3(at.x + cos(theta) * radius, height + random.randf_range(-1.25, -0.10),
			at.y + sin(theta) * radius)
		if i < 6:
			var low := Vector3(at.x, height * 0.58, at.y)
			var mid := low.lerp(top, 0.62) + Vector3(0.05, -0.18, 0.06)
			bar(low, mid, 0.060, wd.trunk)
			bar(mid, top, 0.038, wd.trunk)
		var sz := random.randf_range(0.80, 1.28)
		var basis := Basis.from_euler(Vector3(theta, radius, theta * 0.35))
		var dims := Vector3(sz, sz * random.randf_range(0.68, 1.05), sz * random.randf_range(0.76, 1.20))
		foliage[leaves[i % leaves.size()]].append(Transform3D(basis.scaled_local(dims), top))
	solid(at.x - 0.18, at.x + 0.18, at.y - 0.18, at.y + 0.18)


func _park_leaf_spray() -> ArrayMesh:
	var spray := SurfaceTool.new()
	spray.begin(Mesh.PRIMITIVE_TRIANGLES)
	spray.set_smooth_group(-1)
	var lr := RandomNumberGenerator.new()
	lr.seed = 4192
	for i in range(34):
		var orientation := Basis.from_euler(Vector3(lr.randf_range(-1.2, 1.2),
			lr.randf_range(0.0, TAU), lr.randf_range(-1.2, 1.2)))
		var center := orientation * Vector3(lr.randf_range(0.04, 0.40), 0, 0)
		var length := lr.randf_range(0.11, 0.21)
		var root := center + orientation * Vector3(-length * 0.52, 0, 0)
		var tip := center + orientation * Vector3(length * 0.55, length * 0.10, 0)
		var fold := center + orientation * Vector3(0.005, length * 0.12, 0)
		for side in [-1.0, 1.0]:
			var edge := center + orientation * Vector3(-length * 0.12, 0, length * 0.32 * side)
			for point in [root, edge, fold, fold, edge, tip, fold, edge, root, tip, edge, fold]:
				spray.set_uv(Vector2(0.70 if point == edge else 0.24, 0))
				spray.add_vertex(point)
	spray.generate_normals()
	return spray.commit()
