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
		"bulb": ink("WarmInterior", Color("#ebd2a2"), 0, 0.10)
	}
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
	begin_section(self, title)
	var left: float = bays.front()[0]
	var right: float = bays.back()[1]
	var roof_height := FLOOR_LEVEL + STOREY * floors
	camera_covers[section] = AABB(Vector3(left, FLOOR_LEVEL, rear),
		Vector3(right - left, roof_height - FLOOR_LEVEL, front - rear))
	_shell(left, right, rear, front, roof_height, finish, FLOOR_LEVEL)
	_gable_windows(left, rear, front, floors, -1.0)
	_gable_windows(right, rear, front, floors, 1.0)

	for bay in bays:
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


func _shell(left: float, right: float, rear: float, front: float, roof: float, finish: String, base: float) -> void:
	span(left, right, base, roof, rear, front, finish)
	span(left, right, base, base + 0.11, front, front + 0.14, paint.soffit)
	span(left - 0.10, right + 0.10, roof - 0.18, roof + 0.06, rear - 0.10, front + 0.10, paint.light)
	span(left, right, roof + 0.061, roof + 0.078, rear, front, paint.roof)
	span(left, right, roof + 0.06, roof + 0.62, front - 0.16, front + 0.035, finish)
	span(left, right, roof + 0.06, roof + 0.62, rear - 0.035, rear + 0.16, finish)
	for edge in [left, right - 0.16]:
		span(edge, edge + 0.16, roof + 0.06, roof + 0.62, rear, front, finish)
	span(left - 0.02, right + 0.02, roof + 0.62, roof + 0.70, front - 0.22, front + 0.065, paint.cement)
	for story in range(1, roundi((roof - FLOOR_LEVEL) / STOREY) + 1):
		var y := FLOOR_LEVEL + story * STOREY
		span(left, right, y - 0.12, y - 0.035, front - 0.012, front + 0.040, paint.soffit)
	for x in [left + 0.27, right - 0.31]:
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
	span(x - half, x + half, sill, top, front + 0.004, front + 0.055, paint.dark)
	var glass: String = paint.stair if random.randf() < 0.25 else paint.glass
	span(x - half + 0.09, x + half - 0.09, sill + 0.05, top - 0.065, front + 0.055, front + 0.074, glass)
	for fraction in [-0.47, -0.16, 0.16, 0.47]:
		block(Vector3(x + width * float(fraction), (sill + top) * 0.5, front + 0.086),
			Vector3(0.041, top - sill, 0.06), paint.frame)
	block(Vector3(x, top - 0.015, front + 0.100), Vector3(width + 0.11, 0.085, 0.16), paint.soffit)
	block(Vector3(x, sill - 0.033, front + 0.106), Vector3(width + 0.19, 0.087, 0.22), paint.light)
	if balcony:
		var edge := front + 0.66
		span(x - half - 0.12, x + half + 0.13, y + 0.05, y + 0.19, front, edge + 0.07, paint.cement)
		span(x - half - 0.085, x + half + 0.085, y + 0.19, y + 0.40, edge - 0.07, edge + 0.016, paint.base)
		bar(Vector3(x - half - 0.07, y + 1.25, edge), Vector3(x + half + 0.07, y + 1.25, edge), 0.043, paint.iron)
		bar(Vector3(x - half - 0.07, y + 1.89, edge), Vector3(x + half + 0.07, y + 1.89, edge), 0.037, paint.iron)
		var bars := maxi(5, int(width / 0.15))
		for i in range(bars + 1):
			var rail_x := x - half + width * i / bars
			bar(Vector3(rail_x, y + 0.37, edge), Vector3(rail_x, y + 1.92, edge), 0.022, paint.frame)
		for side in [-half, half]:
			bar(Vector3(x + side, y + 1.25, front + 0.06), Vector3(x + side, y + 1.25, edge), 0.033, paint.iron)
		if random.randf() < 0.22:
			for i in range(3):
				block(Vector3(x - 0.63 + i * 0.38, y + 1.31 - i * 0.035, edge - 0.17),
					Vector3(0.29, 0.60 + i * 0.045, 0.028), "Merchandise%d" % random.randi_range(0, 6))
	if random.randf() < 0.46:
		var at := Vector3(x + half * 0.72, y + 0.13, front + 0.35)
		block(at, Vector3(0.67, 0.45, 0.39), paint.silver)
		for i in range(5):
			block(at + Vector3(0, -0.13 + i * 0.058, 0.205), Vector3(0.55, 0.017, 0.022), paint.iron)


func _stair_windows(x: float, front: float, floors: int) -> void:
	span(x - 0.91, x + 0.91, FLOOR_LEVEL, FLOOR_LEVEL + floors * STOREY, front - 0.04, front + 0.07, paint.base)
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
	_inner_residence_block("InnerWestResidences", -44.8, -5.0, -37.20, -26.40, paint.tile, "3号楼", [-34.6, -15.2])
	_inner_residence_block("InnerEastResidences", 5.0, 44.8, -37.20, -26.40, paint.cream, "4号楼", [15.2, 34.6])
	# Clean compound north perimeter wall & iron fence closing the rear gap between 3号楼 and 4号楼
	begin_section(self, "CompoundNorthWall")
	span(-5.0, 5.0, 0.06, 1.55, -37.20, -36.88, paint.cream)
	span(-5.0, 5.0, 1.55, 1.68, -37.26, -36.82, paint.cement)
	for i in range(25):
		var fx := lerpf(-4.8, 4.8, float(i) / 24.0)
		bar(Vector3(fx, 1.68, -37.04), Vector3(fx, 2.55, -37.04), 0.024, paint.iron)
	bar(Vector3(-5.0, 2.52, -37.04), Vector3(5.0, 2.52, -37.04), 0.036, paint.iron)
	solid(-5.0, 5.0, -37.25, -36.85)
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
