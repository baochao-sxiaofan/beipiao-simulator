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
	register_night_glow(paint.window_glow, 0.0, .87)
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


func _row(title: String, bays: Array, front: float, rear: float, _finish: String, _floors: int) -> void:
	# Keep the light list of each MultiMesh local to one bay in Compatibility.
	for bay: Array in bays:
		begin_section(self, "%s_%d" % [title, roundi(bay[0]*100)])
		if bay[3] == "unit":
			_unit(bay[0], bay[1], front, rear, ("1号楼 " if bay[0] < 0 else "2号楼 ") + bay[2].replace(" ", ""))
		else:
			_shop(bay[0], bay[1], front, rear, bay[2], bay[3])
		finish_section()
	var center := (float(bays.front()[0]) + float(bays.back()[1])) * 0.5
	var id := "xinghua_1" if center < 0.0 else "xinghua_2"
	var residence := ShopAssets.place(self, id, Transform3D(Basis.IDENTITY, Vector3(center, FLOOR_LEVEL, front)))
	_fit_residence_detail(residence)


func _fit_residence_detail(building: Node3D) -> void:
	var new_glass := not materials.has("LandingWindow")
	var finishes := {
		"XinghuaCeramicTile": ink("ResidentialTile",Color("#b8ae98"),1,.32),
		"XinghuaWeatheredPlaster": ink("ResidentialPlaster",Color("#bd9e7c"),0,.32),
		"XinghuaWindowGlass": paint.glass,
		"XinghuaBalconyTile": ink("JadeBalconyTile",Color("#76857a"),1,.29),
		"XinghuaLandingGlass": ink("LandingWindow",Color("#556763"),4,.24),
		"XinghuaPrecastSills": paint.light,
		"XinghuaCurtain": ink("WindowFabric",Color("#917861"),4),
		"XinghuaWarmWindows": paint.window_glow
	}
	if new_glass:
		register_night_glow(finishes.XinghuaLandingGlass,0.,.4)
	materials[paint.window_glow].set_shader_parameter("street_surface",5)
	for mesh: MeshInstance3D in building.find_children("*", "MeshInstance3D", true, false):
		for idx in mesh.mesh.get_surface_count():
			var key := mesh.mesh.surface_get_material(idx).resource_name
			if finishes.has(key):
				var finish: ShaderMaterial = materials[finishes[key]]
				mesh.set_surface_override_material(idx,finish)
		if String(mesh.name).begins_with("Detail"):
			mesh.visibility_range_end = 40.0
			mesh.visibility_range_end_margin = 5.0
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _unit(x0: float, x1: float, front: float, rear: float, unit_name: String) -> void:
	var x := (x0 + x1) * 0.5
	span(x0, x0 + 0.38, 0.0, FLOOR_LEVEL, rear, front + 0.12, paint.tile)
	span(x1 - 0.38, x1, 0.0, FLOOR_LEVEL, rear, front + 0.12, paint.tile)
	span(x0 + 0.38, x1 - 0.38, 2.67, FLOOR_LEVEL, front - 1.5, front + 0.12, paint.base)
	span(x0 + 0.38, x1 - 0.38, 0.0, FLOOR_LEVEL, rear + 0.02, front - 3.60, paint.dark)
	span(x0 + 0.38, x1 - 0.38, 0.0, 0.15, front - 2.44, front + 0.06, paint.cement)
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
	_entry_canopy(x,front+.12,2.67,unit_name)
	# Recessed, open steel security doors with a glazed fanlight over the landing.
	for side: float in [-1.,1.]:
		var edge := x+side*.788
		block(Vector3(edge,1.405,front-.17),Vector3(.084,2.50,.14),paint.iron)
		block(Vector3(edge, .46,front-.578),Vector3(.049,.59,.81),paint.iron)
		for j in 6:
			tube(Vector3(edge,.75,front-.25-j*.136),Vector3(edge,2.294,front-.25-j*.136),.021,paint.frame)
		for h: float in [.76,1.19,2.29]:
			block(Vector3(edge,h,front-.578),Vector3(.059,.046,.81),paint.iron)
	block(Vector3(x,2.475,front-.193),Vector3(1.58,.337,.064),paint.stair)
	block(Vector3(x,2.31,front-.153),Vector3(1.58,.065,.085),paint.iron)
	for i in 7:
		block(Vector3(x-.63+i*.21,2.485,front-.14),Vector3(.027,.32,.042),paint.iron)
	_unit_notices(x0, x1, front)
	solid(x0, x0 + 0.622, rear, front + 0.12)
	solid(x1 - 0.5, x1, rear, front + 0.12)
	solid(x0, x1, rear, front - 1.47)


func _entry_canopy(x: float, z: float, y: float, title: String) -> void:
	var enamel := ink("UnitBlue",Color("#294c62"),5,.24)
	var canopy := ink("AgedDoorHood",Color("#415d58"),5,.23)
	rounded_block(Vector3(x,y+.069,z+.419),Vector3(2.53,.14,1.06),.021,paint.cement)
	block(Vector3(x,y+.145,z+.43),Vector3(2.58,.045,1.08),canopy)
	block(Vector3(x,y+.06,z+.95),Vector3(2.57,.173,.044),canopy)
	for side: float in [-1.,1.]:
		var px := x+side*1.055
		bar(Vector3(px,y-.388,z),Vector3(px,y-.013,z+.72),.047,paint.iron)
		block(Vector3(px,y-.025,z+.46),Vector3(.07,.052,.88),paint.iron)
	# Porcelain plaque, rolled edge, pair of fasteners and a card reader.
	var face := Vector3(x,y+.066,z+.99)
	beveled_panel(face,Vector3(1.51,.346,.043),.016,paint.light)
	beveled_panel(face+Vector3.BACK*.023,Vector3(1.48,.318,.027),.012,enamel)
	text_front(title,face+Vector3.BACK*.04,.192,Color("#e4e0cf"))
	for dx: float in [-.685,.685]:
		tube(face+Vector3(dx,0,.034),face+Vector3(dx,0,.049),.028,paint.silver)
	var panel := Vector3(x+1.035,1.31,z+.042)
	beveled_panel(panel,Vector3(.189,.354,.083),.016,paint.iron)
	block(panel+Vector3(0,.076,.044),Vector3(.145,.12,.012),paint.gasket)
	for row in 4:
		for col in 3:
			block(panel+Vector3((col-1)*.039,-.019-row*.033,.046),Vector3(.028,.019,.014),paint.silver)
	block(Vector3(x,y-.03,z+.55),Vector3(.39,.046,.131),paint.bulb)
	_add_night_lamp(Vector3(x,y-.29,z+.76),Color("#ffdb9e"),1.12,4.45)


func _inner_entry(x: float, z: float, title: String) -> void:
	_entry_canopy(x,z,2.32,title)
	var green := ink("UnitEnamelSteel",Color("#385650"),5,.24)
	for side: float in [-1.,1.]:
		var cx := x+side*.394
		block(Vector3(cx,1.206,z-.137),Vector3(.779,2.206,.075),green)
		block(Vector3(cx,1.657,z-.093),Vector3(.652,1.065,.025),paint.stair)
		for i in 6:
			var dx := cx-.29+i*.116
			block(Vector3(dx,1.66,z-.065),Vector3(.018,1.105,.021),green)
		for y: float in [.22,1.09,1.35,1.94,2.211]:
			block(Vector3(cx,y,z-.065),Vector3(.69,.041,.031),green)
		for i in 4:
			block(Vector3(cx,.359+i*.051,z-.082),Vector3(.52,.026,.042),paint.dark)
		var hx := x+side*.087
		tube(Vector3(hx,.951,z),Vector3(hx,1.265,z),.031,paint.aluminum)
		for h: float in [.951,1.265]:
			tube(Vector3(hx,h,z-.113),Vector3(hx,h,z),.031,paint.aluminum)
	block(Vector3(x,.114,z+.066),Vector3(1.84,.094,.553),paint.threshold)
	_notice_board(Transform3D(Basis.IDENTITY,Vector3(x-1.19,1.56,z+.133)),
		"单元通知",["物业费","安全提示","便民电话"])
	for i in 3:
		_notice_ad(Transform3D(Basis.IDENTITY,Vector3(x+1.148,1.62+i*.196,z+.088)),"修锁配钥匙" if i==1 else "疏通管道",i)


func _unit_notices(left: float, right: float, front: float) -> void:
	span(left + 0.38, left + 0.622, 0.15, 2.30, front - 0.18, front + 0.119, paint.tile)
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
	_inner_residence_block("InnerWestResidences", -44.8, -5.0, -38.80, -28.00, paint.tile, "3号楼", Layout.INNER_UNITS.slice(0,2))
	_inner_residence_block("InnerEastResidences", 5.0, 44.8, -38.80, -28.00, paint.cream, "4号楼", Layout.INNER_UNITS.slice(2))
	# A through route to the labor market between the two rear blocks.
	begin_section(self, "CompoundNorthGate")
	var link := Layout.NORTH_PASSAGE
	span(link.position.x, link.end.x, -0.09, 0.07, Layout.NORTH_EXPANSION.end.y, -40.1, paint.cement)
	for side: float in [-1.0, 1.0]:
		var x := side * 2.35
		var a := minf(x, 5.0 * side)
		var b := maxf(x, 5.0 * side)
		span(a, b, 0.06, 1.02, -38.8, -38.48, paint.cream)
		span(a, b, 1.02, 1.12, -38.86, -38.42, paint.cement)
		for i in range(9):
			var fx := lerpf(a,b,i/8.0)
			bar(Vector3(fx,1.12,-38.64),Vector3(fx,2.16,-38.64),.023,paint.iron)
		span(a, b, 2.08, 2.13, -38.68, -38.60, paint.iron)
		block(Vector3(x,1.38,-38.64),Vector3(.31,2.65,.42),paint.tile)
		block(Vector3(x,2.78,-38.64),Vector3(.32,.21,.32),paint.bulb)
		block(Vector3(x,2.934,-38.64),Vector3(.435,.108,.486),paint.iron)
		for dx: float in [-.136,.136]:
			block(Vector3(x+dx,2.774,-38.468),Vector3(.028,.24,.026),paint.iron)
		_add_night_lamp(Vector3(x,2.541,-38.13),Color("#ffdb98"),1.28,5.2)
		beveled_panel(Vector3(x,1.69,-38.409),Vector3(.252,.56,.049),.016,paint.dark)
		text_front("北\n门",Vector3(x,1.69,-38.376),.162,Color("#e8d8b9"))
		# Stainless kick plates and bars on the open swing gates.
		var hinge := x-side*.18
		block(Vector3(hinge,.38,-39.56),Vector3(.074,.49,1.87),paint.iron)
		for i in 11:
			block(Vector3(hinge,1.357,-38.68-i*.173),Vector3(.028,1.52,.027),paint.iron)
		for y: float in [.768,1.947]:
			block(Vector3(hinge,y,-39.56),Vector3(.057,.046,1.87),paint.iron)
		solid(hinge-.044,hinge+.044,-40.5,-38.62)
		solid(a-.13,b+.13,-38.87,-38.4)
		span(x-.13, x+.13, -.12,.54, Layout.NORTH_EXPANSION.end.y,-38.8,paint.base)
		for i in range(3):
			model_batch("flowerbox", Vector3(x,.54,-40.2-i*2.4), Basis(Vector3.UP,PI*.5),24,false)
		var sign := Vector3(side*3.46,1.64,-38.54)
		block(sign,Vector3(1.76,.43,.065),paint.dark)
		text_front("建设北路  ↑" if side<0 else "零工广场  ↗",sign+Vector3(0,0,.04),.195,Color("#ffebbd"))
	finish_section()


func _inner_residence_block(title: String, left: float, right: float, rear: float, front: float,
		_finish: String, block_label: String, unit_xs: Array) -> void:
	begin_section(self, title)
	const BASE := 0.07
	var roof := BASE + STOREY * 5.0
	var model_name := "xinghua_3" if left < 0.0 else "xinghua_4"
	var model := ShopAssets.place(section, model_name,
		Transform3D(Basis.IDENTITY, Vector3((left + right) * 0.5, BASE, front)))
	_fit_residence_detail(model)
	var plaque := ink("InnerUnitPlaque", Color("#37576b"), 5, 0.18)
	for i in unit_xs.size():
		var x: float = unit_xs[i]
		_inner_entry(x,front,"%s %d单元" % [block_label,i+1])
	var badge := right - 2.4 if left < 0.0 else left + 2.4
	beveled_panel(Vector3(badge, roof + 0.27, front + 0.048), Vector3(2.20, 0.46, 0.065), 0.020, plaque)
	text_front(block_label, Vector3(badge, roof + 0.27, front + 0.085), 0.37, Color("#f2eadc"))
	solid(left, right, rear, front)
	finish_section()
