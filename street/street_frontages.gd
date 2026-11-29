@tool
extends "res://street/street_shop_models.gd"

const Layout = preload("res://street/street_layout.gd")
const Glazing = preload("res://street/shop_glazing.gdshader")
const STOREY := 2.84

func _ready() -> void:
	random.seed = 24239
	paint = {
		"tile": ink("IvoryTile", Color("#c4baaa"), 1, 0.22),
		"cream": ink("CreamRender", Color("#c2b39d"), 0, 0.23),
		"rear": ink("CourtyardTile", Color("#aeb0a4"), 1, 0.22),
		"cement": ink("Concrete", Color("#8d887b"), 0, 0.26),
		"base": ink("StoneSkirting", Color("#8a8275"), 1, 0.20),
		"soffit": ink("Shade", Color("#746f63"), 0, 0.14),
		"roof": ink("Roof", Color("#928979"), 3, 0.26),
		"dark": ink("Recess", Color("#3f433f"), 0, 0.25),
		"frame": ink("WindowFrames", Color("#9b9688"), 5, 0.11),
		"aluminum": ink("ExtrudedAluminum", Color("#9a9c99"), 9),
		"shutter": ink("SatinShutterAluminum", Color("#b2b4b0"), 9),
		"gasket": ink("GlazingGasket", Color("#3e403e"), 11),
		"threshold": ink("HonedGraniteThreshold", Color("#a69f94"), 10),
		"riser": ink("GraniteRiser", Color("#777269"), 10),
		"light": ink("LightTrim", Color("#cbc4b2"), 0, 0.19),
		"iron": ink("Ironwork", Color("#595e58"), 5, 0.21),
		"glass": ink("OldWindowGlass", Color("#536361"), 4, 0.24),
		"stair": ink("StairGlass", Color("#778782"), 4, 0.18),
		"interior": ink("ShopInterior", Color("#53514a"), 0, 0.13),
		"wood": ink("Wood", Color("#9a7354"), 5, 0.24),
		"silver": ink("Appliances", Color("#aaa89b"), 5, 0.21),
		"brick": ink("RoofBrick", Color("#a57259"), 1, 0.23),
		"bulb": ink("WarmInterior", Color("#ebd2a2"), 0, 0.10),
		"curtain_warm": ink("ResWindowCurtainWarm", Color("#b89c74"), 6, 0.22),
		"curtain_cool": ink("ResWindowCurtainCool", Color("#80878a"), 6, 0.22),
		"window_glow": ink("ResLitRoomGlass", Color("#d8b67b"), 0, 0.10),
		"window_glow_cool": ink("ResLitCoolGlass", Color("#9eb4cc"), 0, 0.10),
		"canopy_pc": ink("ResWindowCanopy", Color("#516268"), 8, 0.16),
	}
	register_night_glow(paint.window_glow, 0.0, 1.20)
	register_night_glow(paint.window_glow_cool, 0.0, 0.72)
	register_night_glow(paint.bulb, 0.0, 1.20)
	for pk: String in [paint.tile, paint.cream, paint.rear, paint.cement]:
		materials[pk].set_shader_parameter("patina_strength", 0.42)
	materials[paint.base].set_shader_parameter("patina_strength", 0.38)
	var pane := ShaderMaterial.new()
	pane.shader = Glazing
	pane.render_priority = 2
	materials["GlazedStorefront"] = pane
	for i in range(7):
		ink("Merchandise%d" % i, Color(["#9d6360", "#796f68", "#b58d5f", "#82907c", "#7c8c94", "#c6ada0", "#a7a29b"][i]), 6, 0.23)

	_row("WestResidences", Layout.WEST_BAYS, Layout.SHOPFRONT_LINE, Layout.REAR_WALL_LINE, paint.tile, 5)
	_row("EastResidences", Layout.EAST_BAYS, Layout.SHOPFRONT_LINE, Layout.REAR_WALL_LINE, paint.cream, 5)
	_courtyard_residences()


func _row(title: String, bays: Array, front: float, rear: float, finish: String, floors: int) -> void:
	var split_idx := maxi(1, bays.size() / 2)
	var halves: Array[Array] = [bays.slice(0, split_idx), bays.slice(split_idx)]
	for half_idx in range(2):
		var sub_bays: Array = halves[half_idx]
		if sub_bays.is_empty():
			continue
		var cap_left := half_idx == 0
		var cap_right := half_idx == 1
		begin_section(self, "%s_%s" % [title, "W" if half_idx == 0 else "E"])
		var left: float = sub_bays.front()[0]
		var right: float = sub_bays.back()[1]
		var roof_height := FLOOR_LEVEL + STOREY * floors
		camera_covers[section] = AABB(Vector3(left, FLOOR_LEVEL, rear),
			Vector3(right - left, roof_height - FLOOR_LEVEL, front - rear))
		_shell(left, right, rear, front, roof_height, finish, FLOOR_LEVEL, cap_left, cap_right)
		if cap_left:
			_gable_windows(left, rear, front, floors, -1.0)
		if cap_right:
			_gable_windows(right, rear, front, floors, 1.0)

		for bay in sub_bays:
			var x0: float = bay[0]
			var x1: float = bay[1]
			if bay[3] == "unit":
				_unit(x0, x1, front, rear, bay[2])
				_stair_windows((x0 + x1) * 0.5, front, floors)
			else:
				_shop(x0, x1, front, rear, bay[2], bay[3], Color(bay[4]))
				var bays_above := maxi(1, roundi((x1 - x0) / 2.96))
				var stride := (x1 - x0) / bays_above
				for s in range(bays_above):
					var x := x0 + (s + 0.5) * stride
					for level in range(floors):
						var y := FLOOR_LEVEL + 0.38 + level * STOREY
						_window(x, y, front, minf(stride - 0.27, 2.75), fmod(float(s) + floorf(x / 6.4), 3.0) != 0.0)
		_rooftop_equipment(left, right, rear, front, roof_height, finish, [(left + right) * 0.5])
		finish_section()


func _shell(left: float, right: float, rear: float, front: float, roof: float, finish: String, base: float,
		cap_left: bool = true, cap_right: bool = true) -> void:
	span(left, right, base, roof, rear, front, finish)
	span(left, right, base, base + 0.14, front, front + 0.15, paint.base)
	span(left, right, base, base + 0.06, front - 0.01, front + 0.165, paint.soffit)
	var trim_l := left - 0.10 if cap_left else left
	var trim_r := right + 0.10 if cap_right else right
	span(trim_l, trim_r, roof - 0.18, roof + 0.06, rear - 0.10, front + 0.12, paint.light)
	span(trim_l, trim_r, roof - 0.22, roof - 0.175, front + 0.01, front + 0.055, paint.soffit)
	span(left, right, roof + 0.061, roof + 0.078, rear, front, paint.roof)
	span(left, right, roof + 0.06, roof + 0.62, front - 0.16, front + 0.035, finish)
	span(left, right, roof + 0.06, roof + 0.62, rear - 0.035, rear + 0.16, finish)
	var edges: Array[float] = []
	if cap_left:
		edges.append(left)
	if cap_right:
		edges.append(right - 0.16)
	for edge in edges:
		span(edge, edge + 0.16, roof + 0.06, roof + 0.62, rear, front, finish)
	var cap_l := left - 0.02 if cap_left else left
	var cap_r := right + 0.02 if cap_right else right
	span(cap_l, cap_r, roof + 0.56, roof + 0.62, front - 0.22, front + 0.085, paint.light)
	span(cap_l, cap_r, roof + 0.62, roof + 0.72, front - 0.22, front + 0.095, paint.cement)
	# Attic frieze louver vents along the upper parapet masonry course
	var vent_n := maxi(2, int((right - left) / 4.2))
	for vi in range(vent_n):
		var vx := lerpf(left + 1.8, right - 1.8, (float(vi) + 0.5) / float(vent_n))
		block(Vector3(vx, roof + 0.34, front + 0.038), Vector3(0.46, 0.15, 0.025), paint.dark)
	# Stepped inter-story string courses with overhanging drip cap & shadow reveal
	var story_count := roundi((roof - FLOOR_LEVEL) / STOREY)
	for story in range(1, story_count + 1):
		var y := FLOOR_LEVEL + story * STOREY
		var belt_l := left - (0.045 if cap_left else 0.0)
		var belt_r := right + (0.045 if cap_right else 0.0)
		span(belt_l, belt_r, y - 0.095, y - 0.022, rear - (0.045 if cap_left else 0.0), front + 0.068, paint.light)
		span(left, right, y - 0.135, y - 0.095, front - 0.01, front + 0.035, paint.soffit)
	# Vertical masonry structural pilasters at outer corners & regular facade bay intervals
	var span_w := right - left
	var pilaster_n := maxi(2, roundi(span_w / 6.8))
	for pi in range(pilaster_n + 1):
		if pi == 0 and not cap_left:
			continue
		if pi == pilaster_n and not cap_right:
			continue
		var px := lerpf(left + 0.14, right - 0.14, float(pi) / float(pilaster_n))
		span(px - 0.13, px + 0.13, base, roof + 0.58, front - 0.02, front + 0.048, finish)
		if pi % 2 == 1 and base >= FLOOR_LEVEL - 0.1:
			# Yellow exterior residential gas riser + horizontal trunk telecom cable & clamps
			var gas_mat := ink("FacadeGasPipe", Color("#bfa14a"), 5, 0.20)
			bar(Vector3(px + 0.18, 0.25, front + 0.075), Vector3(px + 0.18, roof - 0.18, front + 0.075), 0.036, gas_mat)
			for si in range(story_count + 1):
				var sy := base + float(si) * STOREY
				block(Vector3(px + 0.18, sy + 0.45, front + 0.065), Vector3(0.085, 0.032, 0.055), paint.iron)
				if si > 0 and si < story_count:
					bar(Vector3(px + 0.18, sy + 0.85, front + 0.075), Vector3(px + 0.62, sy + 0.85, front + 0.055), 0.020, gas_mat)
	# Horizontal black telecom/fiber trunk line & junction box tucked neatly at floor cornice
	if base >= FLOOR_LEVEL - 0.1:
		bar(Vector3(left + 0.15, base - 0.08, front + 0.12), Vector3(right - 0.15, base - 0.08, front + 0.12), 0.024, paint.gasket)
		block(Vector3((left + right) * 0.5, base - 0.20, front + 0.095), Vector3(0.26, 0.34, 0.10), paint.aluminum)
	var drains: Array[float] = []
	if cap_left:
		drains.append(left + 0.27)
	if cap_right:
		drains.append(right - 0.31)
	for x in drains:
		bar(Vector3(x, 0.22, front + 0.10), Vector3(x, roof + 0.26, front + 0.10), 0.095, paint.silver)
		for story in range(6):
			block(Vector3(x, 0.42 + story * 2.85, front + 0.13), Vector3(0.18, 0.047, 0.11), paint.iron)
	for x in [left + 4.7, (left + right) * 0.5, right - 4.1]:
		var z := lerpf(rear + 1.10, front - 1.7, random.randf())
		block(Vector3(x, roof + 0.68, z), Vector3(1.55, 1.2, 2.12), paint.brick)
		block(Vector3(x, roof + 1.29, z), Vector3(1.64, 0.12, 2.24), paint.cement)
		var tank := CylinderMesh.new()
		tank.height = 0.82
		tank.top_radius = 0.43
		tank.bottom_radius = 0.43
		tank.radial_segments = 12
		primitive(tank, Vector3(x + 1.64, roof + 0.53, z + 0.08), paint.silver)
	var rack := Basis(Vector3.RIGHT, 0.58)
	var solar := Vector3(lerpf(left, right, 0.67), roof + 0.46, rear + 3.4)
	block(solar, Vector3(1.47, 0.062, 1.50), paint.glass, rack)
	for i in range(10):
		block(solar + rack * Vector3(-0.65 + i * 0.144, 0.043, 0), Vector3(0.027, 0.039, 1.49),
			paint.frame, rack)
	bar(solar + Vector3(-0.72, -0.37, 0.58), solar + Vector3(-0.72, 0.41, -0.54), 0.049, paint.iron)
	bar(solar + Vector3(0.72, -0.37, 0.58), solar + Vector3(0.72, 0.41, -0.54), 0.049, paint.iron)


func _gable_windows(edge: float, back: float, front: float, floors: int, side: float) -> void:
	for column in [0.28, 0.70]:
		var z := lerpf(back, front, column)
		for level in range(floors):
			var sill := FLOOR_LEVEL + 0.84 + level * STOREY
			block(Vector3(edge + side * 0.034, sill + 0.69, z), Vector3(0.086, 1.46, 1.51), paint.dark)
			block(Vector3(edge + side * 0.081, sill + 0.69, z), Vector3(0.052, 1.31, 1.33), paint.glass)
			block(Vector3(edge + side * 0.114, sill + 0.68, z), Vector3(0.045, 1.33, 0.054), paint.frame)
			block(Vector3(edge + side * 0.118, sill + 0.90, z), Vector3(0.038, 0.047, 1.37), paint.frame)
			block(Vector3(edge + side * 0.120, sill - 0.075, z), Vector3(0.33, 0.11, 1.65), paint.light)
		var drain := edge + side * 0.09
		var drain_z := z + 1.30
		bar(Vector3(drain, 0.20, drain_z), Vector3(drain, FLOOR_LEVEL + floors * STOREY + 0.25, drain_z),
			0.078, paint.silver)


func _window(x: float, y: float, front: float, width: float, balcony: bool) -> void:
	var half := width * 0.5
	var sill := y + (0.20 if balcony else 0.48)
	var top := y + 1.99
	var win_h := top - sill
	var sash_lock := ink("ResWindowLockHardware", Color("#2d3033"), 9, 0.12)
	# Deep window reveal pocket + room glazing (lit or reflective)
	span(x - half, x + half, sill, top, front - 0.04, front + 0.055, paint.dark)
	var room_lit := random.randf() < 0.28
	var lit_mat: String = paint.window_glow if random.randf() < 0.72 else paint.window_glow_cool
	var glass: String = lit_mat if room_lit else (paint.stair if random.randf() < 0.28 else paint.glass)
	span(x - half + 0.075, x + half - 0.075, sill + 0.045, top - 0.055, front + 0.055, front + 0.072, glass)
	# Multi-pleated pleated curtain folds behind glass for realistic lived-in interior depth
	if not room_lit and random.randf() < 0.70:
		var curtain_mat: String = paint.curtain_warm if random.randf() < 0.5 else paint.curtain_cool
		var drape_w := (width - 0.20) * random.randf_range(0.32, 0.54)
		for f_i in range(3):
			var pw := drape_w / 3.0
			var px0 := x - half + 0.095 + float(f_i) * pw
			var pz := front + 0.058 + float(f_i % 2) * 0.006
			span(px0, px0 + pw - 0.012, sill + 0.06, top - 0.07, pz, pz + 0.008, curtain_mat)

	# Outer extruded aluminum perimeter casing & upper transom divider
	var transom_y := top - 0.34
	block(Vector3(x, top - 0.025, front + 0.078), Vector3(width, 0.052, 0.068), paint.frame)
	block(Vector3(x, sill + 0.025, front + 0.078), Vector3(width, 0.052, 0.068), paint.frame)
	for sx: float in [-half + 0.026, half - 0.026]:
		block(Vector3(x + sx, (sill + top) * 0.5, front + 0.078), Vector3(0.052, win_h, 0.068), paint.frame)
	block(Vector3(x, transom_y, front + 0.080), Vector3(width - 0.06, 0.044, 0.066), paint.frame)
	for tdiv in [-0.17, 0.17]:
		block(Vector3(x + width * float(tdiv), (transom_y + top) * 0.5, front + 0.076),
			Vector3(0.032, top - transom_y - 0.05, 0.052), paint.frame)

	# Staggered dual-track sliding window sashes (contrasting anodized aluminum tracks + interlock stiles & lock handle)
	var sash_alu := ink("ResSashAluminum", Color("#bfbbb0"), 9, 0.14)
	var sash_mid_y := (sill + 0.045 + transom_y - 0.02) * 0.5
	var sash_h := (transom_y - 0.02) - (sill + 0.045)
	var left_sash_w := (width - 0.10) * 0.52
	var sash_z_out := front + 0.088
	var sash_z_in := front + 0.070
	for side_idx in range(2):
		var cx := x + ((-0.24 if side_idx == 0 else 0.24) * (width - 0.12))
		var sz := sash_z_out if side_idx == 0 else sash_z_in
		for ry: float in [sill + 0.062, transom_y - 0.040]:
			block(Vector3(cx, ry, sz), Vector3(left_sash_w, 0.032, 0.024), sash_alu)
		for rx: float in [cx - left_sash_w * 0.5 + 0.016, cx + left_sash_w * 0.5 - 0.016]:
			block(Vector3(rx, sash_mid_y, sz), Vector3(0.032, sash_h, 0.024), sash_alu)
		# Slim vertical handle / crescent latch bar on sliding stile
		var h_x := cx + (left_sash_w * 0.5 - 0.038 if side_idx == 0 else -left_sash_w * 0.5 + 0.038)
		block(Vector3(h_x, sash_mid_y, sz + 0.014), Vector3(0.018, 0.13, 0.015), sash_lock)

	# Stepped cast-concrete eyebrow lintel, overhanging granite/stone sill & drip-shadow undercut
	block(Vector3(x, top + 0.010, front + 0.115), Vector3(width + 0.15, 0.095, 0.19), paint.soffit)
	block(Vector3(x, sill - 0.030, front + 0.130), Vector3(width + 0.23, 0.078, 0.26), paint.light)
	block(Vector3(x, sill - 0.078, front + 0.095), Vector3(width + 0.18, 0.028, 0.18), paint.soffit)
	block(Vector3(x, sill - 0.13, front + 0.025), Vector3(width + 0.08, 0.09, 0.02), paint.soffit)

	if balcony:
		var edge := front + 0.66
		span(x - half - 0.12, x + half + 0.13, y + 0.05, y + 0.19, front, edge + 0.07, paint.cement)
		span(x - half - 0.085, x + half + 0.085, y + 0.19, y + 0.40, edge - 0.07, edge + 0.016, paint.base)
		bar(Vector3(x - half - 0.07, y + 1.25, edge), Vector3(x + half + 0.07, y + 1.25, edge), 0.043, paint.iron)
		bar(Vector3(x - half - 0.07, y + 1.89, edge), Vector3(x + half + 0.07, y + 1.89, edge), 0.037, paint.iron)
		var bars := maxi(5, int(width / 0.18))
		for i in range(bars + 1):
			var rail_x := x - half + width * i / bars
			bar(Vector3(rail_x, y + 0.37, edge), Vector3(rail_x, y + 1.92, edge), 0.015, paint.frame)
		for side in [-half, half]:
			bar(Vector3(x + side, y + 1.25, front + 0.06), Vector3(x + side, y + 1.25, edge), 0.033, paint.iron)
		if random.randf() < 0.26:
			for i in range(3):
				block(Vector3(x - 0.63 + i * 0.38, y + 1.31 - i * 0.035, edge - 0.17),
					Vector3(0.29, 0.60 + i * 0.045, 0.028), "Merchandise%d" % random.randi_range(0, 6))
		if random.randf() < 0.28:
			var px := x + (half - 0.32) * (-1.0 if int(roundf(x)) % 2 == 0 else 1.0)
			block(Vector3(px, y + 0.47, edge - 0.14), Vector3(0.19, 0.15, 0.18), paint.brick)
			block(Vector3(px, y + 0.62, edge - 0.14), Vector3(0.24, 0.18, 0.22),
				ink("BalconyPlanterGreen", Color("#4e6d4b"), 12, 0.26))
	else:
		# Classic Chinese residential wrought-iron security cage with horizontal cross-braces & sloped polycarbonate awning
		if random.randf() < 0.44:
			var cage_z := front + 0.38
			var cage_h := top - sill - 0.06
			var mid_cage_y := lerpf(sill, top - 0.05, 0.46)
			for cy: float in [sill, mid_cage_y, top - 0.05]:
				bar(Vector3(x - half - 0.03, cy, cage_z), Vector3(x + half + 0.03, cy, cage_z), 0.018, paint.iron)
			for sx: float in [-half - 0.02, half + 0.02]:
				for hy: float in [sill, top - 0.05]:
					block(Vector3(x + sx, hy, front + 0.06), Vector3(0.05, 0.05, 0.03), paint.iron)
					bar(Vector3(x + sx, hy, front + 0.06), Vector3(x + sx, hy, cage_z), 0.018, paint.iron)
				bar(Vector3(x + sx, mid_cage_y, front + 0.06), Vector3(x + sx, mid_cage_y, cage_z), 0.014, paint.iron)
			var picket_count := maxi(6, int(width / 0.24))
			for ci in range(picket_count + 1):
				var cx := lerpf(x - half, x + half, float(ci) / float(picket_count))
				bar(Vector3(cx, sill, cage_z), Vector3(cx, sill + cage_h, cage_z), 0.013, paint.iron)
			# Bottom flower-pot shelf rails along base of security cage
			for pz_i in range(2):
				var pz := front + 0.16 + float(pz_i) * 0.12
				bar(Vector3(x - half, sill + 0.01, pz), Vector3(x + half, sill + 0.01, pz), 0.012, paint.iron)
		elif random.randf() < 0.34:
			for sx: float in [-half * 0.65, half * 0.65]:
				bar(Vector3(x + sx, sill - 0.04, front + 0.05), Vector3(x + sx, sill - 0.04, front + 0.44), 0.015, paint.silver)
			bar(Vector3(x - half * 0.72, sill - 0.04, front + 0.38), Vector3(x + half * 0.72, sill - 0.04, front + 0.38), 0.012, paint.silver)
		if random.randf() < 0.35:
			block(Vector3(x, top + 0.075, front + 0.36), Vector3(width + 0.20, 0.030, 0.58),
				paint.canopy_pc, Basis(Vector3.RIGHT, 0.24))
	if random.randf() < 0.52:
		if not balcony:
			_ac_outdoor_unit(Vector3(x + half * 0.72, y + 0.16, front))
		elif y > FLOOR_LEVEL + 1.0:
			# Mount cleanly below concrete balcony slab overhang (clear of both slab bottom & lower window head)
			_ac_outdoor_unit(Vector3(x + half * 0.70, y - 0.30, front))


func _ac_outdoor_unit(wall_anchor: Vector3) -> void:
	var ac_case := ink("ResAcSheetCase", Color("#cfc9bc"), 5, 0.16)
	var ac_cavity := ink("ResAcFanChamber", Color("#222528"), 9, 0.12)
	var ac_pipe := ink("ResAcInsulationPipe", Color("#d2cbb8"), 6, 0.20)
	var ac_badge := ink("ResAcBrandBadge", Color("#3b6485"), 8, 0.12)
	var chassis := wall_anchor + Vector3(0.0, 0.0, 0.23)
	# Twin wall-bolted galvanized L-shaped steel mounting brackets + diagonal braces under AC
	for bx: float in [-0.24, 0.24]:
		block(wall_anchor + Vector3(bx, -0.32, 0.015), Vector3(0.036, 0.28, 0.025), paint.iron)
		bar(wall_anchor + Vector3(bx, -0.25, 0.02), chassis + Vector3(bx, -0.25, 0.14), 0.026, paint.iron)
		bar(wall_anchor + Vector3(bx, -0.43, 0.02), chassis + Vector3(bx, -0.25, 0.10), 0.022, paint.iron)
	# Main sheet-metal compressor cabinet + top overhanging rain cover + side terminal cover box (small-radius rounded edges)
	rounded_block(chassis, Vector3(0.72, 0.48, 0.28), 0.026, ac_case)
	rounded_block(chassis + Vector3(0.0, 0.248, 0.006), Vector3(0.74, 0.024, 0.305), 0.009, ac_case)
	rounded_block(chassis + Vector3(0.372, -0.04, 0.01), Vector3(0.032, 0.22, 0.14), 0.011, ac_case)
	rounded_block(chassis + Vector3(0.24, 0.16, 0.144), Vector3(0.13, 0.035, 0.008), 0.003, ac_badge)
	# Recessed circular fan exhaust cavity + central rotor hub + 3 angled blades + shroud ring + grille bars
	var fan_center := chassis + Vector3(-0.11, -0.01, 0.132)
	var cav := CylinderMesh.new()
	cav.top_radius = 0.185
	cav.bottom_radius = 0.185
	cav.height = 0.024
	cav.radial_segments = 16
	primitive(cav, fan_center, ac_cavity, Vector3(PI * 0.5, 0.0, 0.0))
	var hub := CylinderMesh.new()
	hub.top_radius = 0.042
	hub.bottom_radius = 0.042
	hub.height = 0.028
	hub.radial_segments = 10
	primitive(hub, fan_center + Vector3(0.0, 0.0, 0.005), paint.gasket, Vector3(PI * 0.5, 0.0, 0.0))
	for bi in range(3):
		var a := float(bi) * TAU / 3.0 + 0.4
		var b_pos := fan_center + Vector3(cos(a) * 0.095, sin(a) * 0.095, 0.005)
		block(b_pos, Vector3(0.13, 0.055, 0.012), paint.iron, Basis(Vector3.FORWARD, a).rotated(Vector3.RIGHT, 0.30))
	for gi in range(7):
		var gy := -0.145 + float(gi) * 0.048
		var span_x := sqrt(maxf(0.02, 0.185 * 0.185 - gy * gy)) * 2.0
		block(fan_center + Vector3(0.0, gy, 0.016), Vector3(span_x, 0.010, 0.012), paint.iron)
	# Right-side intake louvers
	for li in range(6):
		block(chassis + Vector3(0.23, -0.14 + float(li) * 0.046, 0.143), Vector3(0.14, 0.012, 0.010), paint.iron)
	# Insulated twin copper/foam refrigerant hose looping back into sealed masonry sleeve
	var p0 := chassis + Vector3(0.37, -0.10, -0.02)
	var p1 := wall_anchor + Vector3(0.42, -0.08, 0.08)
	var p2 := wall_anchor + Vector3(0.36, 0.24, 0.03)
	tube(p0, p1, 0.042, ac_pipe)
	tube(p1, p2, 0.042, ac_pipe)
	rounded_block(p2 + Vector3(0.0, 0.0, -0.02), Vector3(0.07, 0.07, 0.04), 0.014, paint.gasket)
	tube(p1, wall_anchor + Vector3(0.44, -0.38, 0.05), 0.018, paint.gasket)


func _stair_windows(x: float, front: float, floors: int) -> void:
	span(x - 0.91, x + 0.91, FLOOR_LEVEL, FLOOR_LEVEL + floors * STOREY, front - 0.04, front + 0.075, paint.base)
	for side: float in [-0.94, 0.94]:
		span(x + side - 0.055, x + side + 0.055, FLOOR_LEVEL, FLOOR_LEVEL + floors * STOREY + 0.12,
			front - 0.02, front + 0.105, paint.light)
	for i in range(floors):
		var y := FLOOR_LEVEL + 0.43 + i * STOREY
		span(x - 0.77, x + 0.77, y, y + 1.62, front + 0.07, front + 0.13, paint.dark)
		span(x - 0.70, x + 0.70, y + 0.06, y + 1.54, front + 0.13, front + 0.16, paint.stair)
		bar(Vector3(x - 0.69, y + 0.15, front + 0.166), Vector3(x + 0.69, y + 1.03, front + 0.166), 0.043, paint.iron)
		block(Vector3(x, y + 0.96, front + 0.17), Vector3(1.40, 0.054, 0.039), paint.frame)
		block(Vector3(x, y + 0.80, front + 0.17), Vector3(0.052, 1.57, 0.046), paint.frame)


func _unit(x0: float, x1: float, front: float, rear: float, unit_name: String) -> void:
	var x := (x0 + x1) * 0.5
	span(x0, x0 + 0.38, 0.0, FLOOR_LEVEL, rear, front + 0.12, paint.tile)
	span(x1 - 0.38, x1, 0.0, FLOOR_LEVEL, rear, front + 0.12, paint.tile)
	span(x0, x1, 2.67, FLOOR_LEVEL, front - 1.5, front + 0.12, paint.base)
	span(x0, x1, 0.0, FLOOR_LEVEL, rear, front - 3.60, paint.dark)
	span(x0 + 0.16, x1 - 0.16, 0.0, 0.15, front - 2.44, front + 0.06, paint.cement)
	for i in range(7):
		var height := 0.16 + 0.156 * (i + 1)
		var lip := front - 1.44 - i * 0.29
		span(x0 + 0.39, x1 - 0.39, 0.13, height, lip - 0.31, lip, paint.soffit)
		block(Vector3(x, height - 0.02, lip + 0.015), Vector3(x1 - x0 - 0.77, 0.036, 0.069), paint.light)
	for s in [-1.0, 1.0]:
		var edge := x + 0.71 * float(s)
		bar(Vector3(edge, 0.85, front - 1.47), Vector3(edge, 1.83, front - 3.26), 0.044, paint.iron)
		for i in range(3):
			var nz := front - 1.48 - i * 0.67
			bar(Vector3(edge, 0.27 + i * 0.30, nz), Vector3(edge, 0.89 + i * 0.34, nz), 0.034, paint.iron)
	# Each leaf is open along a side wall, leaving the separate lobby readable.
	for side in [-1.0, 1.0]:
		var edge := x + float(side) * 0.83
		for i in range(6):
			bar(Vector3(edge, 0.16, front - 0.96 - i * 0.11), Vector3(edge, 2.40, front - 0.96 - i * 0.11),
				0.025, paint.iron)
		bar(Vector3(edge, 2.40, front - 0.87), Vector3(edge, 2.40, front - 1.64), 0.040, paint.iron)
	var plaque := ink("UnitBlue", Color("#39566b"), 5, 0.16)
	block(Vector3(x, 2.91, front + 0.149), Vector3(0.79, 0.27, 0.05), plaque)
	text_front(unit_name, Vector3(x, 2.915, front + 0.179), 0.144, Color("#eee7d7"))
	block(Vector3(x1 - 0.20, 1.20, front + 0.145), Vector3(0.12, 0.24, 0.09), paint.iron)
	_unit_notices(x0, x1, front)
	solid(x0, x0 + 0.38, rear, front + 0.11)
	solid(x1 - 0.38, x1, rear, front + 0.11)
	solid(x0, x1, rear, front - 1.47)


func _unit_notices(left: float, right: float, front: float) -> void:
	span(left, left + 0.622, 0.15, 2.30, front - 0.18, front + 0.119, paint.tile)
	var outside := Transform3D(Basis.IDENTITY, Vector3(left + 0.306, 1.663, front + 0.157))
	_notice_board(outside, "单元公告栏", ["停水通知", "物业值班", "楼道勿堆物"])
	for i in range(3):
		var note := Vector3(right - 0.208, 1.65 + i * 0.224, front + 0.123)
		var title := ["疏通管道", "开锁换锁", "家电维修"][i] as String
		_notice_ad(Transform3D(Basis.IDENTITY, note), title, i)
	var inward_left := Basis(Vector3.UP, PI * 0.5)
	var inside := Transform3D(inward_left, Vector3(left + 0.414, 1.55, front - 0.63))
	_notice_board(inside, "楼道公告栏", ["电表检修", "楼道保洁", "消防通道"])
	var inward_right := Basis(Vector3.UP, -PI * 0.5)
	for i in range(3):
		var note := Vector3(right - 0.391, 1.37 + i * 0.242, front - (0.53 if i != 1 else 0.65))
		var title := ["换纱窗", "修锁配钥匙", "疏通下水"][i] as String
		_notice_ad(Transform3D(inward_right, note), title, 2 - i)
	block(Vector3((left + right) * 0.5, 2.61, front - 0.86), Vector3(0.233, 0.062, 0.095), paint.bulb)
	_add_night_lamp(Vector3((left + right) * 0.5, 2.38, front - 0.85), Color("#ffd28e"), 1.05, 5.2)


func _notice_board(frame: Transform3D, title: String, headings: Array[String]) -> void:
	var canvas := ink("UnitBulletinBlueGray", Color("#536b6a"), 5, 0.23)
	var cork := ink("UnitBulletinCork", Color("#887966"), 10)
	var paper := ink("UnitNoticePaper", Color("#c2b7a2"), 11)
	var colored := ink("UnitAdvertisementPaper", Color("#aa9d80"), 11)
	var tape := ink("UnitPaperTape", Color("#ac9777"), 8)
	var print_ink := ink("UnitNewsprint", Color("#655c4d"), 11)
	var turn := frame.basis.get_euler()
	beveled_panel(frame.origin, Vector3(0.555, 0.765, 0.075), 0.011, canvas, turn)
	block(frame * Vector3(0, -0.067, 0.042), Vector3(0.504, 0.583, 0.019), cork, frame.basis)
	block(frame * Vector3(0, 0.275, 0.044), Vector3(0.508, 0.135, 0.023), canvas, frame.basis)
	text_front(title, frame * Vector3(0, 0.28, 0.059), 0.064, Color("#e8ddc7"), turn.y)
	for i in range(headings.size()):
		var sheet := Vector3(-0.132 + (i % 2) * 0.248, 0.083 - floori(i / 2.0) * 0.232, 0.058)
		block(frame * sheet, Vector3(0.206, 0.201, 0.008), paper if i != 2 else colored, frame.basis)
		block(frame * (sheet + Vector3(0, 0.101, 0.007)), Vector3(0.047, 0.023, 0.007), tape, frame.basis)
		text_front(headings[i], frame * (sheet + Vector3(0, 0.051, 0.007)), 0.032, Color("#51453a"), turn.y)
		for row in range(3):
			block(frame * (sheet + Vector3(-0.011, 0.012 - row * 0.024, 0.006)),
				Vector3(0.124 - row * 0.014, 0.004, 0.003), print_ink, frame.basis)


func _notice_ad(wall: Transform3D, title: String, index: int) -> void:
	var paper := ink("UnitNoticePaper", Color("#c2b7a2"), 11)
	var colored := ink("UnitAdvertisementPaper", Color("#aa9d80"), 11)
	var tape := ink("UnitPaperTape", Color("#ac9777"), 8)
	var print_ink := ink("UnitNewsprint", Color("#655c4d"), 11)
	var roll := [-0.10, 0.08, -0.05][index] as float
	var ad := wall * Transform3D(Basis(Vector3.BACK, roll), Vector3.ZERO)
	block(ad.origin, Vector3(0.264, 0.170, 0.008), colored if index == 1 else paper, ad.basis)
	block(ad * Vector3(0, 0.081, 0.009), Vector3(0.062, 0.021, 0.005), tape, ad.basis)
	var label := text_front(title, ad * Vector3(0, 0.027, 0.008), 0.038, Color("#79604c"))
	label.basis = ad.basis
	for line in [0.0, 0.024]:
		block(ad * Vector3(0.004, -0.020 - line, 0.006), Vector3(0.167, 0.005, 0.003), print_ink, ad.basis)


func _courtyard_residences() -> void:
	# Two symmetrical 5-story inner residential blocks (3号楼西 & 4号楼东) matching the front two blocks,
	# giving 兴华小区 a clean four-building courtyard compound.
	_inner_residence_block("InnerWestResidences", -44.8, -5.0, -38.80, -28.00, paint.tile, "3号楼", [-34.6, -15.2])
	_inner_residence_block("InnerEastResidences", 5.0, 44.8, -38.80, -28.00, paint.cream, "4号楼", [15.2, 34.6])
	# Clean compound north perimeter wall & iron fence closing the rear gap between 3号楼 and 4号楼
	begin_section(self, "CompoundNorthWall")
	span(-5.0, 5.0, 0.06, 1.55, -38.80, -38.48, paint.cream)
	span(-5.0, 5.0, 1.55, 1.68, -38.86, -38.42, paint.cement)
	for i in range(25):
		var fx := lerpf(-4.8, 4.8, float(i) / 24.0)
		bar(Vector3(fx, 1.68, -38.64), Vector3(fx, 2.55, -38.64), 0.024, paint.iron)
	bar(Vector3(-5.0, 2.52, -38.64), Vector3(5.0, 2.52, -38.64), 0.036, paint.iron)
	solid(-5.0, 5.0, -38.85, -38.45)
	finish_section()


func _inner_residence_block(title: String, left: float, right: float, rear: float, front: float,
		finish: String, block_label: String, unit_xs: Array) -> void:
	begin_section(self, title)
	var floors := 5
	var base := 0.07
	var roof := base + STOREY * floors
	camera_covers[section] = AABB(Vector3(left, base, rear), Vector3(right - left, roof - base, front - rear))
	_shell(left, right, rear, front, roof, finish, base)
	_gable_windows(left, rear, front, floors, -1.0)
	_gable_windows(right, rear, front, floors, 1.0)

	# Ground-floor stone plinth trim
	span(left, right, base, base + 0.72, front - 0.02, front + 0.04, paint.base)

	# Apartment window columns across all 5 floors, skipping stairwell columns
	var width := right - left
	var cols := maxi(6, roundi(width / 3.2))
	var stride := width / float(cols)
	for c in range(cols):
		var wx := left + (float(c) + 0.5) * stride
		var near_unit := false
		for ux_var in unit_xs:
			if absf(wx - float(ux_var)) < 1.55:
				near_unit = true
				break
		if near_unit:
			continue
		for level in range(floors):
			var y := base + 0.36 + float(level) * STOREY
			var lit := fmod(float(c) + float(level) * 1.7 + absf(left), 3.0) > 1.1
			_window(wx, y, front, minf(stride - 0.42, 2.35), lit)

	# Unit doorways with rain canopies, stair windows, and building/unit plaques
	for u_idx in range(unit_xs.size()):
		var ux: float = float(unit_xs[u_idx])
		# Recessed dark security door + aluminum frame
		span(ux - 0.88, ux + 0.88, base, base + 2.55, front - 0.35, front + 0.02, paint.dark)
		span(ux - 0.78, ux + 0.78, base + 0.06, base + 2.40, front - 0.16, front - 0.08, paint.aluminum)
		span(ux - 0.62, ux - 0.06, base + 0.95, base + 2.18, front - 0.09, front - 0.06, paint.glass)
		span(ux + 0.06, ux + 0.62, base + 0.95, base + 2.18, front - 0.09, front - 0.06, paint.glass)
		# Concrete doorway canopy + step
		span(ux - 1.25, ux + 1.25, base, base + 0.12, front, front + 0.55, paint.threshold)
		block(Vector3(ux, base + 2.68, front + 0.38), Vector3(2.45, 0.20, 0.82), paint.cement)
		# Unit signboard ("3号楼 1单元", etc.)
		var plaque_mat := ink("InnerUnitPlaque", Color("#37576b"), 5, 0.18)
		block(Vector3(ux, base + 2.94, front + 0.06), Vector3(1.56, 0.34, 0.07), plaque_mat)
		text_front("%s %d单元" % [block_label, u_idx + 1], Vector3(ux, base + 2.94, front + 0.105), 0.175, Color("#eee6d6"))
		# Unit intercom keypad + small unit notice board & yellow gas riser beside doorway
		block(Vector3(ux + 1.02, base + 1.32, front + 0.06), Vector3(0.16, 0.28, 0.06), paint.iron)
		var notice_box := Transform3D(Basis.IDENTITY, Vector3(ux - 1.38, base + 1.56, front + 0.065))
		_notice_board(notice_box, "单元通知", ["物业费", "安全提示", "便民电话"])
		var gas_pipe := ink("CompoundGasPipe", Color("#bfa14a"), 5, 0.20)
		bar(Vector3(ux + 1.44, base + 0.10, front + 0.07), Vector3(ux + 1.44, roof - 0.20, front + 0.07), 0.042, gas_pipe)
		block(Vector3(ux + 1.44, base + 1.45, front + 0.12), Vector3(0.28, 0.36, 0.14), paint.silver)
		_stair_windows(ux, front, floors)

	# Building number sign mounted cleanly on the upper parapet facing the central driveway (no window overlap!)
	var badge_x := right - 2.4 if left < 0.0 else left + 2.4
	var badge_mat := ink("InnerBlockBadge", Color("#3c5566"), 5, 0.18)
	block(Vector3(badge_x, roof + 0.36, front + 0.08), Vector3(2.40, 0.72, 0.08), badge_mat)
	text_front(block_label, Vector3(badge_x, roof + 0.36, front + 0.135), 0.44, Color("#f2eadc"))

	# Authentic old-compound rooftop stairwell bulkheads & solar water heaters
	_rooftop_equipment(left, right, rear, front, roof, finish, unit_xs)

	solid(left, right, rear, front)
	finish_section()


func _rooftop_equipment(left: float, right: float, rear: float, front: float, roof: float,
		finish: String, stair_xs: Array) -> void:
	var tank_white := ink("CompoundSolarTank", Color("#d8d5cc"), 5, 0.16)
	var tube_dark := ink("CompoundSolarTube", Color("#25364a"), 5, 0.14)
	# Rooftop stairwell access bulkheads (楼梯间出屋面)
	for sx_var in stair_xs:
		var sx: float = float(sx_var)
		span(sx - 1.55, sx + 1.55, roof + 0.05, roof + 2.35, rear + 1.4, rear + 5.2, finish)
		span(sx - 1.72, sx + 1.72, roof + 2.35, roof + 2.52, rear + 1.25, rear + 5.35, paint.cement)
		block(Vector3(sx, roof + 1.10, rear + 5.24), Vector3(0.92, 1.95, 0.07), paint.iron)
	# Staggered rooftop solar water heaters (太阳能热水器) facing south
	var count := maxi(3, int((right - left) / 7.5))
	for i in range(count):
		var hx := lerpf(left + 3.2, right - 3.2, float(i) / float(maxi(1, count - 1)))
		var near_stair := false
		for sx_var in stair_xs:
			if absf(hx - float(sx_var)) < 2.2:
				near_stair = true
				break
		if near_stair:
			continue
		var hz := front - 2.4 - (i % 2) * 1.45
		for sx in [-0.72, 0.72]:
			bar(Vector3(hx + sx, roof + 0.08, hz - 0.52), Vector3(hx + sx, roof + 1.18, hz - 0.42), 0.036, paint.iron)
			bar(Vector3(hx + sx, roof + 0.08, hz + 0.56), Vector3(hx + sx, roof + 0.34, hz + 0.56), 0.036, paint.iron)
			bar(Vector3(hx + sx, roof + 1.18, hz - 0.42), Vector3(hx + sx, roof + 0.34, hz + 0.56), 0.036, paint.iron)
		var tank := CylinderMesh.new()
		tank.top_radius = 0.22
		tank.bottom_radius = 0.22
		tank.height = 1.66
		tank.radial_segments = 14
		primitive(tank, Vector3(hx, roof + 1.32, hz - 0.44), tank_white, Vector3(0.0, 0.0, PI * 0.5))
		block(Vector3(hx, roof + 0.76, hz + 0.08), Vector3(1.48, 0.07, 1.32), tube_dark, Basis(Vector3.RIGHT, 0.68))
