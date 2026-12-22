@tool
extends "res://street/street_park.gd"

const R_CORNER := 6.40
const CORNER_CX := Layout.WEST_SCHOOL_LEFT + R_CORNER # -82.80
const CORNER_CZ := Layout.SHOPFRONT_LINE - R_CORNER   # -12.38


func _ready() -> void:
	random.seed = 67413
	bold_font = Typeface.at_weight(850)
	paint = {
		"tile": ink("WdCreamTile", Color("#bbb8ae"), 1, 0.18),
		"cream": ink("WdWarmWall", Color("#c6baa3"), 0, 0.18),
		"cement": ink("WdCorniceConcrete", Color("#a9a294"), 0, 0.20),
		"base": ink("WdGranitePlinth", Color("#908b80"), 10, 0.18),
		"pillar_stone": ink("WdPortalGranite", Color("#bfb7a8"), 10, 0.16),
		"soffit": ink("WdSoffit", Color("#b8b1a3"), 0, 0.15),
		"roof": ink("WdRoofDeck", Color("#878175"), 3, 0.24),
		"dark": ink("WdCharcoal", Color("#323639"), 5, 0.18),
		"frame": ink("WdMullionDark", Color("#465354"), 5, 0.14),
		"aluminum": ink("WdAluminum", Color("#a2a6a3"), 9, 0.16),
		"shutter": ink("WdShutter", Color("#aeaead"), 9, 0.20),
		"gasket": ink("WdGasket", Color("#2b2d2e"), 11),
		"threshold": ink("WdThreshold", Color("#b3aba0"), 10, 0.18),
		"riser": ink("WdRiser", Color("#8d877c"), 10, 0.20),
		"light": ink("WdLightTrim", Color("#cfc7b8"), 0, 0.16),
		"iron": ink("WdIronwork", Color("#434849"), 5, 0.19),
		"glass": ink("WdWindowGlass", Color("#566b70"), 4, 0.16),
		"interior": ink("WdRoomShadow", Color("#64625a"), 0, 0.14),
		"wood": ink("WdOakWood", Color("#9f764c"), 5, 0.22),
		"wood_light": ink("WdLightOak", Color("#bd9c72"), 5, 0.18),
		"silver": ink("WdBrushedSilver", Color("#b2b0a8"), 9, 0.16),
		"brick": ink("WdBrick", Color("#99654e"), 1, 0.22),
		"bulb": ink("WdWarmBulb", Color("#f2dfae"), 0, 0.08),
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
		"band": ink("SchoolBrickTrim",Color("#886050"),15,.25),
		"lit": ink("LectureRoom",Color("#afaa88"),5,.16),
		"shade": ink("ClassroomWindow",Color("#384e57"),4,.16),
		"blind": ink("GreenCurtain",Color("#82958e"),6,.22),
		"fold": ink("CurtainPleat",Color("#687975"),6,.19),
		"road": ink("WdAsphalt", Color("#5e6160"), 3, 0.24),
		"paving": ink("WdPavers", Color("#a39b90"), 2, 0.22),
		"curb": ink("WdCurb", Color("#aaa499"), 10, 0.20),
		"yellow": ink("WdYellow", Color("#cdb068"), 0, 0.20),
		"white": ink("WdWhite", Color("#e2dac8"), 0, 0.18),
		"ebike_fascia": ink("WdEbikeSlateBlue", Color("#436485"), 5, 0.15),
		"repair_blue": ink("WdRepairBlue", Color("#304f77"), 5, 0.15),
		"portal_slate": ink("WdPortalCharcoal", Color("#4a5158"), 5, 0.16),
		"gym_dark": ink("WdGymCharcoal", Color("#303438"), 5, 0.18),
		"gym_floor": ink("WdGymRubber", Color("#383b3e"), 3, 0.22),
		"gym_accent": ink("WdGymOrange", Color("#de7232"), 5, 0.15),
		"book_green": ink("WdBookForestGreen", Color("#265c44"), 5, 0.16),
		"lobby_floor": ink("WdLobbyTravertine", Color("#c9c0ae"), 10, 0.14),
		"showroom_floor": ink("WdShowroomTile", Color("#cec6b6"), 10, 0.14),
		"showroom_wall": ink("WdShowroomWall", Color("#d6cebe"), 0, 0.14),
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
		"trunk": ink("WdTreeBark", Color("#787061"), 16, 0.38),
	}
	register_storefront_sign(materials[wd.warm_glow],Vector2(6.,22.), 1.15)
	register_storefront_sign(materials[wd.cool_glow],Vector2(6.,22.), 0.95)
	register_storefront_sign(materials[wd.lightbox],Vector2(6.,22.), 0.85)
	register_night_glow(wd.lantern, 0.0, 1.25)
	register_night_glow(paint.bulb, 0.0, 1.20)
	register_night_glow(wd.curtain, 0.0, 0.35)
	register_night_glow(wd.showroom_wall, 0.0, 0.20)
	materials[paint.tile].set_shader_parameter("patina_strength", 0.27)
	materials[paint.pillar_stone].set_shader_parameter("patina_strength", 0.58)
	materials[paint.cement].set_shader_parameter("patina_strength", 0.62)

	register_storefront_sign(materials[wd.lit],Vector2(17.,21.6),.97,0.,Color("#ffe6af"))
	_school_road()
	_school_yard()
	_west_intersection_road()
	_vocational_school_l_building()
	_west_street_props()
	_riverside_pocket_park()


func _west_intersection_road() -> void:
	begin_section(self, "WestIntersectionRoad")
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST
	var wr_mid := (wr_w + wr_e) * 0.5
	var corner_r := 5.80
	var c_cx := wr_e + corner_r # -88.00
	var c_cz := -corner_r       # -5.80
	# North-South asphalt road on the west side of the L-shaped vocational school (width stays 9.00m!)
	# The east-west roads and the river deck own the shared intersections.
	for run: Vector2 in [Vector2(Layout.BRANCH_END_NORTH,0.),Vector2(Layout.ROAD_SOUTH_EDGE,Layout.RIVER_NORTH_EDGE),
			Vector2(Layout.RIVER_SOUTH_EDGE,Layout.WENMING_ROAD_NORTH),Vector2(Layout.WENMING_ROAD_SOUTH,Layout.BRANCH_END_SOUTH)]:
		span(wr_w,wr_e,-.14,0.,run.x,run.y,wd.road)
	# Widened East sidewalk along vertical arm of the L (wr_e .. -89.20 = 4.60m wide)
	for run: Vector2 in [Vector2(Layout.BRANCH_END_NORTH, Layout.JIANSHE_ROAD_Z.x), Vector2(Layout.JIANSHE_ROAD_Z.y, c_cz)]:
		span(wr_e, Layout.WEST_SCHOOL_LEFT + 0.10, -0.06, 0.15, run.x, run.y, wd.paving)
		emit_curb_run(run.x, run.y, wr_e, wr_e + 0.22, 0.015, 0.160, -1.0, false, wd.curb)

	# Smooth rounded sidewalk corner tangent to both wr_e (-93.80) and ROAD_NORTH_EDGE (0.0)
	# Stop at SIDEWALK_BACK_EDGE (-6.30) along X >= c_cx so it never overlaps street_furniture.gd north_walk!
	span(wr_e, c_cx, -0.14, 0.00, c_cz, Layout.ROAD_NORTH_EDGE, wd.road)
	span(c_cx, -82.20, -0.06, 0.15, -12.80, Layout.SIDEWALK_BACK_EDGE, wd.paving)
	span(Layout.WEST_SCHOOL_LEFT + 0.10, c_cx, -0.06, 0.15, -12.80, c_cz, wd.paving)
	var corner := SurfaceTool.new()
	corner.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(c_cx, 0.15, c_cz)
	for i in range(28):
		var angle_start := PI * 0.5 * float(i) / 28.0
		var angle_end := PI * 0.5 * float(i + 1) / 28.0
		for vertex: Vector3 in [center,
				center + Vector3(-cos(angle_end), 0, sin(angle_end)) * corner_r,
				center + Vector3(-cos(angle_start), 0, sin(angle_start)) * corner_r]:
			corner.set_normal(Vector3.UP)
			corner.add_vertex(vertex)
	primitive(corner.commit(), Vector3.ZERO, wd.paving)
	var curb_segs := 16
	for i in range(curb_segs):
		var phi := (float(i) + 0.5) * (PI * 0.5) / float(curb_segs)
		var r_mid := corner_r - 0.11
		var cx := c_cx - cos(phi) * r_mid
		var cz := c_cz + sin(phi) * r_mid
		var chord := (PI * 0.5 * corner_r) / float(curb_segs) + 0.03
		var is_warn := i >= 5 and i <= 10
		var cmat: String = (wd.yellow if i % 2 == 0 else paint.dark) if is_warn else wd.curb
		block(Vector3(cx, 0.088, cz), Vector3(chord, 0.144, 0.22), cmat, Basis(Vector3.UP, phi - PI * 0.5))

	# Continue the 4.60 m pavement south of the west road bridge.
	span(wr_e, Layout.RIVERSIDE_PARK.position.x, -0.06, 0.15, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.paving)
	emit_curb_run(Layout.ROAD_SOUTH_EDGE, Layout.RIVER_NORTH_EDGE, wr_e, wr_e + 0.22, 0.015, 0.160, -1.0, false, wd.curb, true, false, Layout.ROAD_SOUTH_EDGE, Layout.RIVER_NORTH_EDGE, wd.yellow, paint.dark)
	emit_curb_run(Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wr_e, wr_e + 0.22, 0.015, 0.160, -1.0, false, wd.curb, false, true, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.yellow, paint.dark)
	# Widened West sidewalk along far-west edge of north-south road (4.80m wide)
	span(wr_w - 4.8, wr_w, -0.06, 0.15, Layout.BRANCH_END_NORTH, Layout.SIDEWALK_BACK_EDGE, wd.paving)
	emit_curb_run(Layout.BRANCH_END_NORTH, Layout.ROAD_NORTH_EDGE, wr_w - 0.22, wr_w, 0.015, 0.160, 1.0, false, wd.curb, false, true, Layout.BRANCH_END_NORTH, Layout.ROAD_NORTH_EDGE, wd.yellow, paint.dark)
	emit_curb_run(Layout.ROAD_SOUTH_EDGE, Layout.RIVER_NORTH_EDGE, wr_w - 0.22, wr_w, 0.015, 0.160, 1.0, false, wd.curb, true, false, Layout.ROAD_SOUTH_EDGE, Layout.RIVER_NORTH_EDGE, wd.yellow, paint.dark)
	emit_curb_run(Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wr_w - 0.22, wr_w, 0.015, 0.160, 1.0, false, wd.curb, false, true, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.yellow, paint.dark)

	var stripe := ink("WestRoadStripe",Color("#cbb067"),0,.26)
	var white := ink("WestRoadPaint",Color("#d8cfba"),0,.26)
	# Dashed yellow centerline along West North-South Road
	for i in range(36):
		var z := -51.0 + float(i) * 3.0
		var in_main := z >= Layout.ROAD_NORTH_EDGE - 3.2 and z <= Layout.ROAD_SOUTH_EDGE + 3.3
		var in_wm := z >= Layout.WENMING_ROAD_NORTH - 3.4 and z <= Layout.WENMING_ROAD_SOUTH + 3.4
		var in_jianshe := z <= Layout.JIANSHE_ROAD_Z.y + 3.0
		if not in_main and not in_wm and not in_jianshe:
			block(Vector3(wr_mid, 0.008, z), Vector3(0.10, 0.015, 1.60), stripe)

	for z: float in [-2.45,Layout.ROAD_SOUTH_EDGE+1.45,Layout.WENMING_ROAD_NORTH-1.45,Layout.WENMING_ROAD_SOUTH+1.45]:
		for i in 13:
			block(Vector3(wr_w+.66+i*.64,.012,z),Vector3(.31,.014,2.14),white)
	for x: float in [wr_w-1.65,wr_e+1.65]:
		for i in 14:
			block(Vector3(x,.012,Layout.WENMING_ROAD_NORTH+.59+i*.65),Vector3(2.35,.014,.31),white)
	for i in 14:
		block(Vector3(wr_w-1.65,.012,.55+i*.6),Vector3(2.35,.014,.31),white)
	span(Layout.ROAD_END_WEST, wr_w - 4.8, -0.06, 0.15, -45.0, Layout.SIDEWALK_BACK_EDGE, wd.paving)
	span(Layout.ROAD_END_WEST, wr_w, -.06, .15, Layout.RIVER_SOUTH_EDGE, Layout.WENMING_ROAD_NORTH, wd.paving)
	finish_section()


func _quarter_cylinder_mesh(radius: float, height: float, segs: int = 24) -> ArrayMesh:
	# Strictly covers the SW quadrant (x in [-radius, 0], z in [0, +radius]) with zero overlap into adjacent bays.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hy := height * 0.5
	var c_top := Vector3(0.0, hy, 0.0)
	var c_bot := Vector3(0.0, -hy, 0.0)
	for i in range(segs):
		var a0 := PI * 0.5 * float(i) / float(segs)
		var a1 := PI * 0.5 * float(i + 1) / float(segs)
		var n0 := Vector3(-cos(a0), 0.0, sin(a0))
		var n1 := Vector3(-cos(a1), 0.0, sin(a1))
		var p0t := Vector3(n0.x * radius, hy, n0.z * radius)
		var p1t := Vector3(n1.x * radius, hy, n1.z * radius)
		var p0b := Vector3(n0.x * radius, -hy, n0.z * radius)
		var p1b := Vector3(n1.x * radius, -hy, n1.z * radius)
		# Top cap (+Y)
		for v: Vector3 in [c_top, p1t, p0t]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
		# Bottom cap (-Y)
		for v: Vector3 in [c_bot, p0b, p1b]:
			st.set_normal(Vector3.DOWN)
			st.add_vertex(v)
		# Curved SW side wall
		st.set_normal(n0); st.add_vertex(p0t)
		st.set_normal(n1); st.add_vertex(p1t)
		st.set_normal(n1); st.add_vertex(p1b)
		st.set_normal(n0); st.add_vertex(p0t)
		st.set_normal(n1); st.add_vertex(p1b)
		st.set_normal(n0); st.add_vertex(p0b)
	return st.commit()


func _vocational_school_l_building() -> void:
	begin_section(self, "VocationalSchoolLComplex")
	var x_left := Layout.WEST_SCHOOL_LEFT   # -89.20
	var x_right := Layout.WEST_SCHOOL_RIGHT
	var z_front := Layout.SHOPFRONT_LINE    # -5.98
	var z_mid_rear := Layout.SCHOOL_REAR
	var x_wing_east := Layout.SCHOOL_WING
	var z_north := -40.00

	# Test the actual south wing. The open courtyard is outside the cutaway volume.
	camera_covers[section] = AABB(Vector3(x_left,F1_TOP,z_mid_rear),
		Vector3(x_right-x_left,PARAPET_TOP-F1_TOP,z_front-z_mid_rear))

	# --- 1. Inner Recessed Structural Core (2F-4F) leaving 0.38m deep window shadowboxes! ---
	span(CORNER_CX, x_right - 0.36, F1_TOP, F4_TOP + 0.12, z_mid_rear, z_front - 0.38, paint.interior)
	span(x_left + 0.38, CORNER_CX, F1_TOP, F4_TOP + 0.12, z_north + 0.35, CORNER_CZ, paint.interior)
	span(CORNER_CX, x_wing_east, F1_TOP, F4_TOP + 0.12, z_north + 0.35, z_mid_rear, paint.interior)
	var core_q := _quarter_cylinder_mesh(R_CORNER - 0.38, F4_TOP + 0.12 - F1_TOP, 24)
	primitive(core_q, Vector3(CORNER_CX, (F1_TOP + F4_TOP + 0.12) * 0.5, CORNER_CZ), paint.interior)

	# Rear & Courtyard Outer Walls + Roof Deck (non-overlapping outer planes)
	span(x_wing_east - 0.35, x_right - 0.36, 0.15, F4_TOP, z_mid_rear, z_mid_rear + 0.35, paint.tile)
	span(x_wing_east - 0.35, x_wing_east, 0.15, PARAPET_TOP - 0.20, z_north + 0.36, z_mid_rear, paint.tile)
	span(x_right - 0.36, x_right, 0.15, PARAPET_TOP - 0.20, z_mid_rear, z_front, paint.tile)
	span(x_left, x_wing_east, 0.15, PARAPET_TOP - 0.45, z_north, z_north + 0.36, paint.tile)
	span(CORNER_CX, x_right - 0.36, F4_TOP, F4_TOP + 0.14, z_mid_rear + 0.35, z_front - 0.38, paint.roof)
	span(x_left + 0.38, x_wing_east - 0.35, F4_TOP, F4_TOP + 0.14, z_north + 0.36, CORNER_CZ, paint.roof)

	var portal := Layout.SCHOOL_ENTRY
	for bay in [[-82.65,portal.x,3.65],[portal.x,portal.y,9.35],
			[portal.y,Layout.GYM_EAST,6.25],[Layout.GYM_EAST,x_right,6.25]]:
		span(bay[0],bay[1],.15,F1_TOP,z_mid_rear+.35,z_front-bay[2],paint.cream)
		solid(bay[0],bay[1],z_mid_rear,z_front-bay[2])
	span(x_left+2.2,x_wing_east-.35,.15,F1_TOP,z_north+.36,z_front-7.02,paint.cream)
	solid(x_left+2.2,x_wing_east,z_north,z_front-7.02)
	_build_curved_corner_upper(z_front)
	_school_elevation(Transform3D(Basis.IDENTITY,Vector3(portal.x,0,z_front)),x_right-portal.x,6,true)
	_school_elevation(Transform3D(Basis(Vector3.UP,PI*.5),Vector3(x_right,0,z_front)),z_front-z_mid_rear,3)
	_school_elevation(Transform3D(Basis(Vector3.UP,PI),Vector3(x_right,0,z_mid_rear)),x_right-x_wing_east,6)
	_school_elevation(Transform3D(Basis(Vector3.UP,PI*.5),Vector3(x_wing_east,0,z_mid_rear)),z_mid_rear-z_north,5)
	_school_elevation(Transform3D(Basis(Vector3.UP,PI),Vector3(x_wing_east,0,z_north)),x_wing_east-x_left,3)
	_build_west_side_wing(x_left,CORNER_CZ,z_north)
	_bay_corner_ebike_showroom(-82.65,z_front)
	_bay_feixun_repair(-82.65,portal.x,z_front)
	_bay_school_portal_lobby(portal.x,portal.y,z_front)
	_bay_lijian_gym(portal.y,Layout.GYM_EAST,z_front)
	_bay_qiming_bookstore(Layout.GYM_EAST,x_right,z_front)
	_school_service_fronts()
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
	for sr: Vector2 in spandrel_ranges:
		_arc_course(CORNER_CX,CORNER_CZ,R_CORNER,sr.y-sr.x,(sr.x+sr.y)*.5,.38,paint.tile)
		span(CORNER_CX,-79.22,sr.x,sr.y,z_front-.38,z_front,paint.tile)
	_arc_course(CORNER_CX,CORNER_CZ,R_CORNER+.17,.22,PARAPET_TOP-.11,.57,paint.cement)
	for level in 4:
		var y := F1_TOP+level*STOREY+(.39 if level==3 else .206)
		_arc_course(CORNER_CX,CORNER_CZ,R_CORNER+.068,.31,y,.084,wd.band)
		span(CORNER_CX,-79.22,y-.155,y+.155,z_front+.006,z_front+.07,wd.band)
	span(CORNER_CX, -79.20, PARAPET_TOP - 0.18, PARAPET_TOP, z_front - 0.38, z_front + 0.17, paint.cement)
	span(CORNER_CX, -79.20, PARAPET_TOP - 0.24, PARAPET_TOP - 0.18, z_front - 0.06, z_front + 0.13, paint.light)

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
			_class_window(Transform3D(Basis(Vector3.UP, yaw), anchor), 1.08, 1.90, k+level*3)

	# 2 Flat Narrow Twin-Pane Windows (#8 and #9) above Feixun Repair (-82.80 .. -79.22)
	span(-82.62, -82.46, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.006, paint.tile)
	span(-81.36, -80.92, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.006, paint.tile)
	span(-79.82, -79.44, F1_TOP, PARAPET_TOP - 0.20, z_front - 0.38, z_front + 0.006, paint.tile)
	for level in range(3):
		var wy0 := F1_TOP + 0.64 + float(level) * STOREY
		_class_window(Transform3D(Basis.IDENTITY, Vector3(-81.91, wy0, z_front)), 1.08, 1.90, level+2)
		_class_window(Transform3D(Basis.IDENTITY, Vector3(-80.37, wy0, z_front)), 1.08, 1.90, level+3)


func _build_west_side_wing(x_left: float, z_curve_end: float, z_north: float) -> void:
	# 5 stepped bays receding north along the side street, with AC outdoor units on piers!
	var bay_zs: Array[float] = [z_curve_end, -17.8, -23.3, -28.8, -34.4, z_north]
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
				_class_window(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x_left, wy0, wz)),
					1.42, 1.90, b+level*3)

		for level in 3:
			block(Vector3(x_left-.046,F1_TOP+level*STOREY+.206,bmid),Vector3(.06,.31,bw),wd.band)
		span(x_left,x_left+.42,.15,.68,bz0,bz1,paint.base)
		span(x_left,x_left+.42,.68,F1_TOP,bz0,bz1,paint.tile)
		_class_window(Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(x_left-.053,1.25,bmid)),bw-1.49,1.76,b,true)
		for i in 16:
			block(Vector3(x_left-.313,2.12,bmid+(bw-1.49)*(i/15.-.5)),Vector3(.026,1.74,.024),paint.iron)
	solid(x_left,Layout.SCHOOL_WING,z_north,z_curve_end-.57)


func _ac_unit_west(x_face: float, y: float, z: float) -> void:
	build_ac_unit(x_face, y, z, paint.light, paint.dark, paint.silver, paint.iron)


# ==============================================================================
# 1F STOREFRONT 1 (Curved SW Corner): 捷达电动自行车专卖 (Reusing Existing E-Bikes!)
# ==============================================================================
func _bay_corner_ebike_showroom(x_end: float, front: float) -> void:
	var dz := front + 4.38
	var rear_z := -11.35 + dz
	# Hollow Showroom Floor & Ceiling strictly bounded inside SW quarter-circle (no coplanar overlap or spill into Feixun!)
	span(CORNER_CX, x_end, 0.15, 0.19, rear_z, front - 0.06, wd.showroom_floor)
	span(-89.12, CORNER_CX, 0.15, 0.19, rear_z, CORNER_CZ, wd.showroom_floor)
	var floor_q := _quarter_cylinder_mesh(R_CORNER - 0.05, 0.04, 28)
	primitive(floor_q, Vector3(CORNER_CX, 0.17, CORNER_CZ), wd.showroom_floor)

	span(CORNER_CX, x_end, 3.04, F1_TOP, rear_z, front - 0.06, paint.soffit)
	span(-89.12, CORNER_CX, 3.04, F1_TOP, rear_z, CORNER_CZ, paint.soffit)
	var ceil_q := _quarter_cylinder_mesh(R_CORNER - 0.05, F1_TOP - 3.04, 28)
	primitive(ceil_q, Vector3(CORNER_CX, (3.04 + F1_TOP) * 0.5, CORNER_CZ), paint.soffit)

	# Bright showroom interior back walls & partition wall
	span(-89.05, x_end, 0.19, 3.04, rear_z - 0.05, rear_z + 0.15, wd.showroom_wall)
	span(x_end - 0.16, x_end, 0.19, 3.04, rear_z, front - 0.06, wd.showroom_wall)
	# Angled rear display wall with built-in wooden helmet shelves (facing SW corner!)
	var hw_pose := Transform3D(Basis(Vector3.UP, -PI * 0.25), Vector3(-86.15, 0.19, -9.85 + dz))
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

	# Helmet display and sales wall behind the demonstration bikes.
	var red := ink("JiedaVermilion",Color("#a63c30"),8,.174)
	var ivory := ink("JiedaIvory",Color("#d5cfc1"),8,.21)
	var shop_hours := Vector2(8.,21.5)
	var brand := storefront_sign_material("JiedaChannelLetters",ivory,shop_hours,1.11)
	var fascia := storefront_sign_material("JiedaFascia",red,shop_hours,.56)
	block(hw_pose*Vector3(.917,1.471,-.089),Vector3(1.994,2.42,.148),red,hw_pose.basis)
	_text3d("捷达",hw_pose*Vector3(.946,1.854,.007),.411,.034,brand,Vector3(0,-PI*.25,0))
	text_front("长 续 航   ·   更 轻 松",hw_pose*Vector3(.946,1.412,.025),.118,Color("#f1e6c6"),-PI*.25,bold_font)
	for i in 3:
		var panel := Vector3(-82.852,1.746,front-1.232-i*1.21)
		block(panel,Vector3(.068,1.638,.924),paint.silver)
		block(panel-Vector3.RIGHT*.04,Vector3(.025,1.58,.876),wd.lightbox)
		text_front(["整车销售","以旧换新","售后维修"][i],panel-Vector3.RIGHT*.071,.167,Color("#a63c30"),-PI*.5,bold_font)
		for j in 4:
			block(panel+Vector3(-.062,-.25-.063*j,0),Vector3(.012,.022,.69-.06*j),paint.silver)
	# Warm Ceiling Downlight Array illuminating the curved showroom
	for dl: Vector3 in [
		Vector3(-87.6, 3.00, -8.4 + dz), Vector3(-86.4, 3.00, -6.8 + dz), Vector3(-84.6, 3.00, -5.6 + dz),
		Vector3(-83.4, 3.00, -5.3 + dz), Vector3(-85.8, 3.00, -8.4 + dz), Vector3(-84.2, 3.00, -7.2 + dz),
	]:
		block(dl, Vector3(0.28, 0.03, 0.28), wd.warm_glow)
	_interior_light(Vector3(-86.4, 2.75, -7.2 + dz), Color("#e8effa"), 1.05, 5.8,shop_hours)
	_interior_light(Vector3(-84.2, 2.75, -5.8 + dz), Color("#e8effa"), 0.95, 5.4,shop_hours)

	# Lush Potted Palm inside the left curved glass window
	_potted_plant(Vector3(-88.25, 0.19, -8.75 + dz), 1.45)

	# 5 Showroom Electric Bicycles & Scooters — directly reusing existing _step_through_ebike & _classic_scooter!
	_step_through_ebike(Vector3(-87.15, 0.19, -7.45 + dz), deg_to_rad(-132.0), Color("#6a7378"))
	_step_through_ebike(Vector3(-83.85, 0.19, -5.45 + dz), deg_to_rad(-114.0), Color("#d8d0be"))
	_step_through_ebike(Vector3(-85.55, 0.19, -7.35 + dz), deg_to_rad(-125.0), Color("#b55744"))
	_classic_scooter(Vector3(-86.45, 0.19, -8.35 + dz), deg_to_rad(-130.0), Color("#5c6b58"))
	_classic_scooter(Vector3(-84.65, 0.19, -6.85 + dz), deg_to_rad(-118.0), Color("#8e9496"))

	_arc_course(CORNER_CX,CORNER_CZ,R_CORNER+.241,1.026,3.533,.326,fascia)
	for y: float in [3.033,4.056]:
		_arc_course(CORNER_CX,CORNER_CZ,R_CORNER+.27,.057,y,.355,paint.silver)
	var name := "捷达电动车"
	for i in name.length():
		var yaw := -PI*.25+(i-2)*.126
		var normal := Basis(Vector3.UP,yaw).z
		_text3d(name[i],Vector3(CORNER_CX,3.56,CORNER_CZ)+normal*(R_CORNER+.31),.653,.102,brand,Vector3(0,yaw,0))
	for side: float in [-1.,1.]:
		var yaw := -PI*.25+side*.545
		var dir := Basis(Vector3.UP,yaw)
		var p := Vector3(CORNER_CX,3.55,CORNER_CZ)+dir.z*(R_CORNER+.278)
		for i in 3:
			block(p+dir.x*(i-1)*.228,Vector3(.16,.16,.065),brand,dir*Basis(Vector3.BACK,PI*.25))
		_add_night_spot(p-Vector3.UP*.586,Basis.looking_at(dir.z*.5-Vector3.UP),Color("#ffe4b9"),2.23,5.6,64.)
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
			var ribbon := Vector3(CORNER_CX,1.369,CORNER_CZ)+b_m.z*(r_g+.024)
			block(ribbon,Vector3(gw-.07,.142,.012),fascia,b_m)
			text_front("捷达电动车",ribbon+b_m.z*.011,.082,Color("#e9e2d3"),phi_m-PI*.5,bold_font)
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
	solid(-89.20, x_end, rear_z - 0.10, rear_z + 0.23)
	solid(x_end - 0.20, x_end + 0.04, rear_z, front)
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
	var fascia := storefront_sign_material("WdRepairSignFace", wd.repair_blue, Vector2(9.,21.),.73)
	block(Vector3(mid, 3.50, sign_z), Vector3(w - 0.02, 0.90, sign_depth), fascia)
	block(Vector3(mid, 3.96, sign_z + 0.02), Vector3(w + 0.02, 0.045, sign_depth + 0.04), paint.silver)
	block(Vector3(mid, 3.04, sign_z + 0.02), Vector3(w + 0.02, 0.045, sign_depth + 0.04), paint.silver)
	for side_s: float in [-1.0, 1.0]:
		block(Vector3(mid + side_s * (w * 0.5), 3.50, sign_z + 0.02), Vector3(0.04, 0.94, sign_depth + 0.04), paint.silver)
	var letters := storefront_sign_material("FeixunChannelLetters",wd.white,Vector2(9.,21.),1.15,0.,Color.TRANSPARENT)
	var yellow := ink("RepairOchre",Color("#d4a63d"),8,.17)
	block(Vector3(mid,3.232,sign_face+.02),Vector3(w-.075,.283,.027),yellow)
	_text3d("飞讯手机电脑维修",Vector3(mid,3.652,sign_face+.05),.352,.056,letters)
	text_front("换屏  ·  贴膜  ·  配件  ·  二手回收",Vector3(mid,3.235,sign_face+.046),.131,Color("#322e27"),0.,bold_font)
	for side: float in [-1.,1.]:
		var pos := Vector3(mid+side*1.194,1.326,front+.011)
		block(pos,Vector3(.377,1.95,.024),wd.white)
		block(pos+Vector3.UP*.941+Vector3.BACK*.023,Vector3(.383,.098,.023),wd.repair_blue)
	block(Vector3(mid,2.742,front-.082),Vector3(w-.095,.411,.035),wd.repair_blue)
	text_front("手机快修    原装电池    数据恢复",Vector3(mid,2.737,front-.052),.134,Color("#ebdfbe"),0.,bold_font)
	# Hollow Lit Repair Workshop Interior
	span(x0, x1, 0.15, 0.19, rear_z, front + 0.06, wd.showroom_floor)
	span(x0, x1, 3.02, F1_TOP, rear_z, front - 0.02, paint.soffit)
	span(x0, x0 + 0.12, 0.19, 3.02, rear_z, front - 0.06, wd.showroom_wall)
	span(x1 - 0.12, x1, 0.19, 3.02, rear_z, front - 0.06, wd.showroom_wall)
	span(x0, x1, 0.19, 3.02, rear_z, rear_z + 0.14, wd.showroom_wall)
	block(Vector3(mid, 2.99, front - 1.10), Vector3(w - 0.65, 0.03, 0.28), wd.cool_glow)
	block(Vector3(mid, 2.99, front - 2.35), Vector3(w - 0.65, 0.03, 0.28), wd.warm_glow)
	_interior_light(Vector3(mid, 2.72, front - 1.55), Color("#e6eff8"), 1.23, 5.0, Vector2(9.,21.))

	# Glass Showcase Counter + Repair Bench PACKED with Used Second-Hand Phones & Laptops!
	var peg := Vector3(mid,2.049,rear_z+.162)
	block(peg,Vector3(2.96,1.207,.04),paint.iron)
	for row in 3:
		for col in 12:
			var p := peg+Vector3((col-5.5)*.237,(row-1)*.355,.06)
			block(p,Vector3(.198,.31,.053),wd.white)
			var pack: String = [wd.repair_blue,yellow,paint.dark,wd.mat_blue,tones.red][(row*3+col)%5]
			rounded_block(p+Vector3(0,-.027,.038),Vector3(.139,.207,.029),.012,pack)
			block(p+Vector3(0,.119,.033),Vector3(.105,.015,.016),paint.iron)
	var cnt_x0 := x0 + 0.22
	var cnt_x1 := x1 - 0.26
	var cnt_cx := (cnt_x0 + cnt_x1) * 0.5
	var cnt_w := cnt_x1 - cnt_x0
	var cnt_z := front - 1.65
	model_batch("repair_showcase", Vector3(cnt_cx, 0.19, cnt_z),
		Basis.from_scale(Vector3(cnt_w / 2.10, 0.86, 1.22)), 39.0, false)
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
	text_front("手\n机\n维\n修\n办\n卡", Vector3(left_fix_cx, 1.48, front + 0.035), 0.193, decal_red, 0.0, bold_font)
	text_front("电\n脑\n回\n收\n入\n网", Vector3(right_fix_cx, 1.48, front + 0.035), 0.193, decal_red, 0.0, bold_font)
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
		build_streetlight(foot, 4.90, 1.14, paint.iron, paint.bulb, 0.0)
		solid(lx - 0.12, lx + 0.12, foot.z - 0.12, foot.z + 0.12)
	finish_section()
