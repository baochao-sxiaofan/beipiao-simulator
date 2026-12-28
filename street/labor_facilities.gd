@tool
extends "res://street/street_expansion_ground.gd"

var paint: Dictionary
var office_lights: Array[Dictionary] = []
const BRUSH = preload("res://assets/MaShanZheng-Regular.ttf")
const MILK := Color("#f3ebd8")
const NAVY := Color("#20455d")


func _materials() -> void:
	paint.merge({
		"navy":ink("LaborNavy",Color("#204963"),5,.19),
		"teal":ink("LaborTeal",Color("#287878"),5,.19),
		"cream":ink("OfficePlaster",Color("#ddd7c9"),0,.21),
		"oak":ink("OfficeOak",Color("#ac8259"),5,.24),
		"window":ink("OfficeWindow",Color("#456170"),4,.16),
		"shade":ink("OfficeBlind",Color("#838e8a"),6,.22),
		"tile":ink("OfficeTile",Color("#c7c3b7"),10,.24),
		"gold":ink("CivicBrass",Color("#e3b867"),9,.16),
		"rust":ink("LaborBrick",Color("#93584a"),15,.33),
		"glass":ink("OfficeFrontGlass",Color("#63989f"),5,.16),
	})
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.21,.38,.43,.19)
	glass.roughness = .18
	materials[paint.glass] = glass
	_market_finishes()
	register_night_glow(paint.gold,0.,.24)


func _light(p: Vector3, shop: String, color := Color("#ffdfab")) -> void:
	var lamp := add_omni_light(p,color,1.62,5.9)
	office_lights.append({"lamp":lamp,"hours":Layout.shop_hours(shop)})


func _market_finishes() -> void:
	for spec in [
		["brushed","acb3b5",.80,.37],["edge","d2d7d8",.75,.25],
		["abs","25292d",.04,.49],["rubber","121619",0.,.86],
		["enamel","dae1e0",.25,.33],
		["panel","f2f0e9",0.,.69],["sheet","fffcf1",0.,.83],
		["cream_sheet","ffedba",0.,.86],["blue_sheet","dceef4",0.,.81],
		["lcd","123b56",.1,.21],["status","53dcbe",0.,.28],
		["keys","46494c",0.,.56],["receipt","f4f3ef",0.,.78]]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(spec[1])
		mat.metallic = spec[2]
		mat.roughness = spec[3]
		if spec[0] in ["status","lcd"]:
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = .42
		var key := "LaborFinish_" + str(spec[0])
		materials[key] = mat
		paint[spec[0]] = key
	var board := StandardMaterial3D.new()
	board.albedo_texture = preload("res://street/textures/labor/laminate_Color.jpg")
	board.normal_enabled = true
	board.normal_texture = preload("res://street/textures/labor/laminate_NormalGL.jpg")
	board.normal_scale = .125
	board.roughness_texture = preload("res://street/textures/labor/laminate_Roughness.jpg")
	board.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	board.roughness = .76
	board.uv1_triplanar = true
	board.uv1_world_triplanar = true
	board.uv1_scale = Vector3.ONE*.91
	paint.laminate = "LaborLaminate"
	materials[paint.laminate] = board
	var acrylic := StandardMaterial3D.new()
	acrylic.albedo_color = Color("#164762")
	acrylic.roughness = .16
	acrylic.clearcoat_enabled = true
	acrylic.clearcoat = .86
	acrylic.clearcoat_roughness = .08
	paint.acrylic = "LaborAcrylic"
	materials[paint.acrylic] = acrylic
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.albedo_color = Color(.76,.94,.96,.095)
	clear.roughness = .11
	clear.metallic_specular = .85
	paint.clear = "LaborClearAcrylic"
	materials[paint.clear] = clear
	var alloy := materials[paint.brushed] as StandardMaterial3D
	alloy.normal_enabled = true
	alloy.normal_texture = preload("res://street/textures/pbr/brushed_normal.png")
	alloy.normal_scale = .23
	alloy.uv1_triplanar = true
	alloy.uv1_world_triplanar = true
	alloy.uv1_scale = Vector3.ONE*2.
	var foam := materials[paint.panel] as StandardMaterial3D
	foam.roughness = .91
	foam.normal_enabled = true
	foam.normal_texture = preload("res://street/textures/pbr/acrylic_normal.png")
	foam.normal_scale = .16
	foam.uv1_triplanar = true
	foam.uv1_world_triplanar = true
	foam.uv1_scale = Vector3.ONE*3.


func _led_strip(at: Vector3, width: float, mask: Texture2D, outdoor: bool) -> ShaderMaterial:
	var frame := Vector3(width+.162,.564,.148)
	rounded_block(at,frame,.022,paint.abs)
	for side: float in [-1.,1.]:
		block(at+Vector3(0,.225*side,.079),Vector3(width+.054,.029,.019),paint.keys)
		block(at+Vector3((width*.5+.015)*side,0,.079),Vector3(.03,.42,.019),paint.keys)
	var display := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2(width,.42)
	display.mesh = plane
	display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	display.position = at+Vector3(0,0,.077)
	var led := ShaderMaterial.new()
	led.shader = preload("res://street/labor_led.gdshader")
	led.set_shader_parameter("letters",mask)
	led.set_shader_parameter("columns",width*100.)
	led.set_shader_parameter("speed",37. if outdoor else 27.)
	led.set_shader_parameter("diode_color",Color("#ff3511") if outdoor else Color("#ff7622"))
	display.material_override = led
	section.add_child(display)
	return led


func _monitor(p: Vector3) -> void:
	# The staff face the visitors. The keyboard belongs on the staff side.
	rounded_block(p+Vector3(0,.011,0),Vector3(.244,.022,.174),.009,paint.abs)
	block(p+Vector3(0,.132,.022),Vector3(.054,.246,.04),paint.brushed)
	var c := p+Vector3(0,.324,0)
	rounded_block(c,Vector3(.528,.316,.034),.011,paint.abs)
	block(c-Vector3(0,-.006,.018),Vector3(.508,.285,.003),paint.lcd)
	rounded_block(c+Vector3(0,-.025,.024),Vector3(.32,.186,.034),.016,paint.keys)
	for i in 16:
		block(c+Vector3((i-7.5)*.015,.041,.042),Vector3(.007,.03,.002),paint.rubber)
	block(c+Vector3(0,-.054,.042),Vector3(.075,.019,.002),paint.brushed)
	tube(c+Vector3(.076,-.114,.034),p+Vector3(.09,.014,.065),.006,paint.rubber)
	tube(p+Vector3(.09,.014,.065),p+Vector3(.34,.012,-.12),.006,paint.rubber)
	var kb := p+Vector3(0,.012,-.208)
	rounded_block(kb,Vector3(.418,.019,.138),.008,paint.rubber)
	for row in 5:
		for col in 16:
			if row == 0 and col in range(4,10):
				continue
			block(kb+Vector3((col-7.5)*.025,.013,(row-2)*.025),Vector3(.022,.008,.021),paint.keys)
	block(kb+Vector3(-.025,.013,-.05),Vector3(.147,.008,.021),paint.keys)
	rounded_block(kb+Vector3(.286,.009,0),Vector3(.063,.038,.105),.018,paint.abs)
	block(kb+Vector3(.286,.028,.024),Vector3(.006,.006,.02),paint.brushed)


func _pressed_seat() -> Mesh:
	var curve := Curve2D.new()
	curve.bake_interval = .014
	curve.add_point(Vector2(-.222,.436),Vector2.ZERO,Vector2(.009,.051))
	curve.add_point(Vector2(.12,.417),Vector2(-.138,.004),Vector2(.118,-.001))
	curve.add_point(Vector2(.235,.624),Vector2(-.018,-.114),Vector2(.023,.119))
	curve.add_point(Vector2(.296,.864),Vector2(-.03,-.104))
	var path := curve.get_baked_points()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var distance := 0.
	for j in range(path.size()-1):
		var a := path[j]
		var b := path[j+1]
		var step := a.distance_to(b)
		for corner in [0,1,2,2,1,3]:
			var x := .49 if corner%2 else 0.
			var point: Vector2 = b if corner>=2 else a
			surface.set_uv(Vector2(x,distance+(step if corner>=2 else 0.)))
			surface.add_vertex(Vector3(x-.245,point.y,point.x))
		distance += step
	surface.index()
	surface.generate_normals()
	return surface.commit()


func _bench(p: Vector3) -> void:
	if not paint.has("seat"):
		var steel := ShaderMaterial.new()
		steel.shader = preload("res://street/labor_seat.gdshader")
		paint.seat = "LaborPressedSeat"
		materials[paint.seat] = steel
	var shell := _pressed_seat()
	block(p+Vector3.UP*.353,Vector3(6.08,.075,.085),paint.brushed)
	for i in 10:
		var q := p+Vector3.RIGHT*(i-4.5)*.62
		for side: float in [-.254,.254]:
			var a := q+Vector3(side,.452,-.221)
			var b := q+Vector3(side,.417,.133)
			var c := q+Vector3(side,.475,.211)
			var d := q+Vector3(side,.864,.296)
			bar(a,b,.031,paint.edge)
			bar(b,c,.031,paint.edge)
			bar(c,d,.031,paint.edge)
		mesh_batch(shell,"PressedSteel",q,paint.seat)
		tube(q+Vector3(-.25,.45,-.221),q+Vector3(.25,.45,-.221),.025,paint.edge)
		block(q+Vector3.UP*.403,Vector3(.315,.036,.228),paint.abs)
		square_solid(center_rect(Vector2(q.x,q.z),Vector2(.50,.47)))
	for x: float in [-2.82,-1.24,0.,1.24,2.82]:
		var f := p+Vector3.RIGHT*x
		for side: float in [-1.,1.]:
			bar(f+Vector3(0,.35,0),f+Vector3(0,.046,side*.232),.052,paint.brushed)
			block(f+Vector3(0,.021,.232*side),Vector3(.092,.042,.109),paint.rubber)
		bar(f+Vector3(0,.36,0),f+Vector3(0,.636,-.137),.032,paint.edge)
		bar(f+Vector3(0,.636,-.137),f+Vector3(0,.636,.169),.032,paint.edge)
		rounded_block(f+Vector3(0,.652,.016),Vector3(.063,.04,.328),.019,paint.abs)


func _terminal(q: Vector3, i: int) -> void:
	rounded_block(q+Vector3.UP*.042,Vector3(.73,.084,.56),.024,paint.abs)
	rounded_block(q+Vector3(0,.47,-.048),Vector3(.615,.806,.403),.035,paint.enamel)
	block(q+Vector3(0,.441,.156),Vector3(.54,.649,.009),paint.keys)
	block(q+Vector3(0,.441,.163),Vector3(.534,.642,.009),paint.enamel)
	for j in 7:
		block(q+Vector3(0,.19+j*.016,.17),Vector3(.314,.006,.004),paint.keys)
	var tilt := Basis(Vector3.RIGHT,-.22)
	var c := q+Vector3(0,1.207,-.023)
	rounded_block(c,Vector3(.715,.75,.191),.042,paint.enamel,tilt)
	rounded_block(c+tilt*Vector3(0,0,.098),Vector3(.642,.618,.027),.013,paint.abs,tilt)
	block(c+tilt*Vector3(0,0,.113),Vector3(.59,.519,.005),paint.lcd,tilt)
	var title := text_front(["自助取号","岗位查询","简历打印"][i],c+tilt*Vector3(0,.169,.12),.082,MILK)
	title.rotation.x = -.22
	for j in 3:
		var a := c+tilt*Vector3(0,.04-j*.096,.121)
		block(a,Vector3(.46,.076,.005),paint.teal,tilt)
		var label := text_front([["求职登记","职业介绍","就业援助"],["企业直招","日结零工","技能培训"],["读取简历","打印预览","确认打印"]][i][j],a+tilt.z*.005,.043,Color.WHITE)
		label.rotation.x = -.22
	rounded_block(q+Vector3(0,.854,.12),Vector3(.69,.084,.332),.024,paint.brushed)
	block(q+Vector3(.184,.9,.19),Vector3(.178,.014,.116),paint.abs)
	block(q+Vector3(.184,.909,.19),Vector3(.115,.003,.066),paint.teal)
	block(q+Vector3(-.109,.71,.177),Vector3(.26,.064,.039),paint.abs)
	block(q+Vector3(-.109,.713,.199),Vector3(.202,.012,.008),paint.rubber)
	block(q+Vector3(-.109,.722,.204),Vector3(.135,.004,.004),paint.status)
	if i == 0:
		block(q+Vector3(-.109,.681,.226),Vector3(.082,.002,.089),paint.receipt,Basis(Vector3.RIGHT,.77))


func _pot(p: Vector3) -> void:
	build_potted_plant(p,1.37,paint.dark,road.bark,road.grass)
	square_solid(center_rect(Vector2(p.x,p.z),Vector2(.47,.47)))


func _chair(p: Vector3, facing := 1.) -> void:
	rounded_block(p+Vector3.UP*.44,Vector3(.508,.082,.46),.033,paint.blue)
	rounded_block(p+Vector3(0,.715,-.217*facing),Vector3(.514,.417,.073),.032,paint.blue,Basis(Vector3.RIGHT,-.12*facing))
	for side: float in [-.19,.19]:
		for end: float in [-.17,.17]:
			tube(p+Vector3(side,0,end),p+Vector3(side,.435,end),.035,road.silver)
		tube(p+Vector3(side,.4,-.185*facing),p+Vector3(side,.727,-.22*facing),.027,road.silver)
	square_solid(center_rect(Vector2(p.x,p.z),Vector2(.5,.47)))


func _windows(center: Vector3, yaw: float, id: int) -> void:
	var f := Basis(Vector3.UP,yaw)
	var t := Transform3D(f,center)
	block(center,Vector3(2.61,2.11,.1),road.iron,f)
	block(t*Vector3(0,0,.065),Vector3(2.49,1.99,.045),paint.window,f)
	for x: float in [-.84,0.,.84]:
		var h := .29+fposmod(id+4.7*x,1.7)*.67
		block(t*Vector3(x,.981-h*.5,.094),Vector3(.793,h,.018),paint.shade,f)
		for j in floori(h/.109):
			block(t*Vector3(x,.971-j*.109,.107),Vector3(.786,.018,.015),paint.dark,f)
	for x: float in [-1.259,-.416,.416,1.259]:
		block(t*Vector3(x,0,.132),Vector3(.064,2.06,.096),paint.blue,f)
	for y: float in [-1.,.55,1.]:
		block(t*Vector3(0,y,.14),Vector3(2.58,.062,.09),paint.blue,f)
	block(t*Vector3(0,-1.092,.13),Vector3(2.77,.112,.36),paint.dark,f)
	block(t*Vector3(0,1.096,.17),Vector3(2.83,.13,.48),paint.wall,f)


func _office_elevation() -> void:
	for floor_id in 2:
		var y := 6.43+floor_id*3.02
		for i in 8:
			var x := 25.5+3.*i
			if i in [3,4]:
				continue
			_windows(Vector3(x,y,-76.98),0.,floor_id*8+i)
		for i in 9:
			for side: float in [-1.,1.]:
				_windows(Vector3(36.+side*12.,y,-102.5+3*i),side*PI*.5,i+floor_id)
		for z: float in [-104.,-77.]:
			block(Vector3(36.,y+1.39,z),Vector3(24.15,.13,.25),paint.dark)
	for side: float in [-1.,1.]:
		var x := 36.+side*11.98
		for i in 8:
			var z := -101.5+3.1*i
			_windows(Vector3(x,2.87,z),side*PI*.5,i)
		for i in 10:
			block(Vector3(x+side*.084,5.97,-104.+3.*i),Vector3(.26,10.82,.246),paint.wall)
		block(Vector3(36.+side*3.22,8.,-76.71),Vector3(.42,6.53,.68),paint.wall)
	block(Vector3(36.,8.,-76.78),Vector3(6.23,6.27,.48),paint.window)
	for i in 7:
		block(Vector3(33.+i,8.,-76.48),Vector3(.072,6.37,.14),road.iron)
	for i in 6:
		block(Vector3(36.,5.03+i*1.186,-76.48),Vector3(6.09,.066,.153),road.iron)
	block(Vector3(36.,11.54,-76.86),Vector3(24.57,.46,1.25),paint.navy)
	for x: float in [24.12,47.88]:
		block(Vector3(x,11.56,-90.5),Vector3(.32,.56,27.),paint.wall)
	for i in 8:
		block(Vector3(26.2+i*2.8,12.44,-78.),Vector3(.08,2.3,.08),road.iron)
		bar(Vector3(26.2+i*2.8,13.35,-78.),Vector3(26.2+i*2.8,11.4,-79.47),.058,road.iron)
	for h: float in [12.74,13.29]:
		block(Vector3(36.,h,-77.97),Vector3(20.05,.084,.1),road.iron)
	metal_lettering("兴 华 县 人 力 资 源 市 场",Vector3(36.,13.08,-77.83),1.32,road.red)
	block(Vector3(36.,12.51,-96.),Vector3(6.3,2.29,5.4),paint.wall)
	block(Vector3(36.,13.67,-96.),Vector3(6.67,.18,5.74),paint.dark)
	for i in 4:
		block(Vector3(26.4+1.37*i,11.97,-99.),Vector3(1.2,.98,1.14),road.silver)
		for j in 9:
			block(Vector3(26.4+1.37*i,11.61+j*.086,-98.42),Vector3(1.,.038,.04),road.iron)


func _hall_face() -> void:
	for side: float in [-1.,1.]:
		for i in 5:
			var x := 36.+side*(2.+i*2.)
			block(Vector3(x,2.19,-76.938),Vector3(.083,3.12,.13),road.iron)
			var pane := x+side
			block(Vector3(pane,2.16,-76.96),Vector3(1.94,3.02,.045),paint.glass)
			for y: float in [.81,1.66,3.06]:
				block(Vector3(pane,y,-76.90),Vector3(2.,.076,.068),paint.navy)
			block(Vector3(pane,1.48,-76.912),Vector3(2.,.17,.025),paint.teal)
			text_front("兴华就业服务",Vector3(pane,1.48,-76.892),.099,MILK)
		for x: float in [5.98,11.72]:
			var pos := Vector3(36.+side*x,2.49,-76.84)
			block(pos,Vector3(.64,4.66,.48),paint.wall)
			for j in 8:
				block(pos+Vector3(0,-2.+.56*j,.244),Vector3(.632,.014,.016),paint.dark)
			block(pos+Vector3(0,-2.,0),Vector3(.71,.66,.52),paint.dark)
			square_solid(center_rect(Vector2(pos.x,pos.z),Vector2(.67,.48)))
		if side < 0.:
			_pot(Vector3(32.35,.65,-76.79))
		# Parked leaves of the sliding entrance doors.
		for x: float in [2.,3.81]:
			block(Vector3(36.+side*x,1.99,-76.793),Vector3(.088,2.68,.103),road.silver)
		block(Vector3(36.+side*2.91,1.96,-76.811),Vector3(1.77,2.64,.027),paint.glass)
		block(Vector3(36.+side*2.91,1.53,-76.737),Vector3(1.77,.18,.026),paint.red)
		text_front("自动门   请勿倚靠",Vector3(36.+side*2.91,1.53,-76.716),.11,MILK)
	block(Vector3(36.,3.45,-76.91),Vector3(7.71,.28,.31),road.iron)
	block(Vector3(36.,.657,-76.8),Vector3(3.86,.014,.37),paint.red)
	block(Vector3(36.,4.267,-76.825),Vector3(24.33,1.19,.34),paint.navy)
	metal_lettering("兴华县人力资源市场",Vector3(36.,4.363,-76.62),.731,paint.gold)
	text_front("X I N G H U A    ·    就 业 服 务 大 厅",Vector3(36.,3.906,-76.62),.138,MILK)
	for i in 9:
		var x := 30.64+1.34*i
		block(Vector3(x,3.65,-75.75),Vector3(.096,.137,2.63),road.silver)
		if i<8:
			block(Vector3(x+.67,3.67,-75.75),Vector3(1.26,.054,2.54),paint.glass)
		if i%2==0:
			tube(Vector3(x,3.71,-74.73),Vector3(x,4.88,-76.89),.046,road.silver)
	block(Vector3(36.,3.56,-74.46),Vector3(10.96,.304,.18),road.silver)
	_led_strip(Vector3(36.,3.13,-74.46),10.67,preload("res://street/textures/labor/vacancies.png"),true)
	for x: float in [30.,42.]:
		_add_night_lamp(Vector3(x,4.95,-75.27),Color("#ffdeae"),1.5,7.)
	for i in 5:
		block(Vector3(36.,.652-i*.1,-76.72+i*.33),Vector3(8.79,.009,.039),paint.dark)


func _inside() -> void:
	for i in 20:
		block(Vector3(24.6+i*1.2,.652,-90.5),Vector3(.015,.004,26.88),paint.dark)
	for i in 22:
		block(Vector3(36.,.652,-103.1+i*1.2),Vector3(23.33,.004,.014),paint.dark)
	for side: float in [-1.,1.]:
		block(Vector3(36.+side*1.72,.655,-89.),Vector3(.166,.007,23.54),paint.dark)
		for z: float in [-97.,-90.,-83.]:
			var x := 36.+side*9.05
			block(Vector3(x,2.67,z),Vector3(.56,4.13,.56),paint.wall)
			block(Vector3(x,1.,z),Vector3(.61,.7,.61),paint.dark)
			block(Vector3(x,2.89,z),Vector3(.585,.31,.585),paint.teal)
			square_solid(center_rect(Vector2(x,z),Vector2(.61,.61)))
		_pot(Vector3(36.+side*10.86,.65,-79.))
		_pot(Vector3(36.+side*10.86,.65,-98.12))
	# Front information desk with an open central aisle to the windows.
	var p := Vector3(30.,.65,-82.55)
	rounded_block(p+Vector3.UP*.494,Vector3(5.,.984,1.13),.097,paint.laminate)
	block(p+Vector3.UP*.99,Vector3(5.13,.081,1.22),paint.laminate)
	block(p+Vector3(0,.565,.572),Vector3(4.65,.563,.039),paint.acrylic)
	text_front("综 合 咨 询    /    导 办 台",p+Vector3(0,.571,.599),.241,MILK)
	solid(27.43,32.57,-83.15,-81.94)
	for dx: float in [-1.48,1.48]:
		_monitor(p+Vector3(dx,1.035,-.12))
		_chair(p+Vector3(dx,0,-1.13))
	for i in 3:
		var q := Vector3(40.52+i*1.02,.65,-82.39)
		_terminal(q,i)
		square_solid(center_rect(Vector2(q.x,q.z),Vector2(.81,.67)))
	block(Vector3(36.,2.67,-103.59),Vector3(20.9,3.99,.117),paint.navy)
	metal_lettering("就 业 服 务 中 心",Vector3(36.,3.79,-103.51),.59,paint.gold)
	for i in 8:
		var q := Vector3(27.25+i*2.5,.65,-99.4)
		block(q+Vector3(0,.37,.404),Vector3(2.35,.69,.042),paint.laminate)
		block(q+Vector3(0,.38,.442),Vector3(1.15,.42,.04),paint.acrylic)
		text_front("%02d"%(i+1),q+Vector3(0,.38,.468),.287,MILK)
		_monitor(q+Vector3(-.57,.813,-.096))
		_chair(q+Vector3(.03,0,-1.12))
		_chair(q+Vector3(.21,0,1.03),-1.)
		for dx: float in [-1.16,1.16]:
			tube(q+Vector3(dx,.79,.033),q+Vector3(dx,2.2,.033),.038,road.silver)
		block(q+Vector3(0,1.435,.033),Vector3(2.31,.98,.019),paint.glass)
		for h: float in [.945,1.925]:
			block(q+Vector3(0,h,.033),Vector3(2.31,.022,.033),paint.brushed)
		for x: float in [-1.12,1.12]:
			block(q+Vector3(x,1.432,.033),Vector3(.025,.976,.033),paint.edge)
		block(q+Vector3(0,.818,.226),Vector3(.47,.014,.339),paint.abs)
		block(q+Vector3(0,.826,.226),Vector3(.441,.004,.311),paint.brushed)
		block(q+Vector3(.59,.817,.148),Vector3(.26,.009,.189),paint.sheet,Basis(Vector3.UP,.13))
		block(q+Vector3(.59,.866,.287),Vector3(.299,.102,.062),paint.brushed)
		for k in 3:
			block(q+Vector3(.59,.841+k*.026,.32),Vector3(.273,.006,.004),paint.keys)
		for j in 4:
			var spine := q+Vector3(.53+j*.085,.976,-.135)
			var cover: String = paint.teal if j%2 else paint.blue
			block(spine,Vector3(.069,.307,.213),paint.sheet)
			for sign_x: float in [-1.,1.]:
				block(spine+Vector3(.037*sign_x,0,0),Vector3(.004,.322,.225),cover)
			block(spine+Vector3(0,0,.11),Vector3(.076,.324,.006),cover)
			block(spine+Vector3(0,.044,.114),Vector3(.047,.145,.002),paint.sheet)
			for line in 3:
				block(spine+Vector3(0,.091-line*.012,.116),Vector3(.033,.004,.001),paint.keys)
			tube(spine+Vector3(0,-.103,.113),spine+Vector3(0,-.103,.119),.028,paint.edge)
			tube(spine+Vector3(0,-.103,.119),spine+Vector3(0,-.103,.12),.021,paint.abs)
	for row in 3:
		_bench(Vector3(30.53,.65,-94.96+row*2.))


func _job_board() -> void:
	var trades := ["建筑施工","水电安装","工厂普工","物流装卸","家政保洁","餐饮服务"]
	var jobs := ["钢筋工","砌筑工","木工","电工","管道工","电焊工","装配工","质检员","包装工","分拣员","装卸工","送货员","保洁员","护工","钟点工","后厨帮工","面点师","洗碗工"]
	for i in 6:
		var p := Vector3(-6.25+i*4.9,0,-104.)
		for side: float in [-2.34,2.34]:
			var foot := p+Vector3.RIGHT*side
			block(foot+Vector3.UP*1.58,Vector3(.106,2.93,.16),paint.navy)
			block(foot+Vector3.UP*.424,Vector3(.25,.55,.263),paint.dark)
			bar(foot+Vector3.UP*2.34,foot+Vector3(0,2.94,.64),.061,road.silver)
		block(p+Vector3(0,2.99,.17),Vector3(4.88,.128,1.17),paint.navy,Basis(Vector3.RIGHT,.064))
		block(p+Vector3.UP*1.694,Vector3(4.61,1.932,.128),paint.teal)
		block(p+Vector3(0,2.51,.072),Vector3(4.55,.382,.036),paint.red)
		text_front("%02d   /   %s     招 工 信 息"%[i+1,trades[i]],p+Vector3(0,2.51,.1),.202,MILK)
		for j in 12:
			var q := p+Vector3((j%6-2.5)*.733,1.916-.712*floori(j/6.),.094)
			var n := i*12+j
			q += Vector3((n*13%7-3)*.004,(n*17%9-4)*.004,0)
			var stock: String = [paint.sheet,paint.cream_sheet,paint.sheet,paint.blue_sheet,paint.sheet][n%5]
			block(q,Vector3(.653,.633,.002),stock)
			var color := Color("#983626") if n%3 else NAVY
			var trade: String = jobs[i*3+j%3]
			text_front(["急聘 ","诚招 ","招聘 ","急招 "][j/3]+trade,q+Vector3(0,.186,.004),.092,color)
			block(q+Vector3(0,.115,.003),Vector3(.554,.005,.001),paint.navy)
			var shift: String = ["日结  包工作餐","长白班  提供住宿","计件  多劳多得","可兼职  当天上岗"][j%4]
			text_front(shift,q+Vector3(0,.061,.004),.055,NAVY)
			var info := "招聘人数   %02d 人"%[2+(n*7)%15]
			info += "\n"+["现场登记  统一面试","有经验者优先录用","携带本人有效证件"][j%3]
			info += "\n岗位编号   %02d-%02d"%[i+1,j+1]
			text_front(info,q+Vector3(0,-.118,.004),.041,Color("#292d32"))
			for dx: float in [-.24,.24]:
				block(q+Vector3(dx,.292,.004),Vector3(.084,.032,.002),paint.paper,Basis(Vector3.BACK,dx*.65))
		for h: float in [.715,2.683]:
			block(p+Vector3(0,h,.135),Vector3(4.63,.045,.074),paint.brushed)
		for x: float in [-2.29,2.29]:
			block(p+Vector3(x,1.695,.135),Vector3(.038,1.94,.074),paint.edge)
		block(p+Vector3(0,1.517,.135),Vector3(.024,1.575,.074),paint.edge)
		block(p+Vector3(0,1.695,.136),Vector3(4.56,1.928,.006),paint.glass)
		block(p+Vector3(0,2.896,.427),Vector3(3.15,.056,.116),road.bulb)
		_add_night_lamp(p+Vector3(0,2.63,.82),Color("#ffe1ae"),.97,4.65)
	solid(-8.7,20.7,-104.19,-103.81)


func _waiting_roof() -> void:
	var c := Layout.MarketPlan.LABOR_SHELTER
	for x: float in [-4.,0.,4.]:
		for z: float in [-3.55,3.55]:
			var p := world(c+Vector2(x,z))
			if x==0 and z>0: continue
			block(p+Vector3.UP*1.49,Vector3(.131,3.,.131),paint.navy)
			block(p+Vector3.UP*.275,Vector3(.32,.55,.32),paint.stone)
			square_solid(center_rect(c+Vector2(x,z),Vector2(.32,.32)))
			for sign_x: float in [-1.,1.]:
				if x*sign_x<=0:
					bar(p+Vector3.UP*2.14,p+Vector3(.74*sign_x,2.87,0),.074,paint.navy)
	for i in 17:
		var z := c.y-4.+i*.5
		var y := 3.89-.048*(z-c.y)*(z-c.y)
		block(Vector3(c.x,y,z),Vector3(8.71,.092,.557),paint.blue,Basis(Vector3.RIGHT,atan(.096*(z-c.y))))
		if i==16: continue
		for dx: float in [-4.,-2.,0.,2.,4.]:
			bar(Vector3(c.x+dx,y-.093,z),Vector3(c.x+dx,3.797-.048*pow(z+.5-c.y,2.),z+.5),.092,road.silver)
	for side: float in [-1.,1.]:
		block(world(c+Vector2(0,3.55*side),3.06),Vector3(8.39,.19,.214),paint.navy)
		block(world(c+Vector2(0,1.8*side),3.56),Vector3(4.61,.08,.135),road.bulb)
	block(world(c+Vector2(0,4.34),2.91),Vector3(8.58,.56,.152),paint.navy)
	text_front("零 工 候 工 区      /      免 费 休 息",world(c+Vector2(0,4.44),2.91),.288,MILK)
	_add_night_lamp(world(c,3.05),Color("#ffdeae"),2.,8.2)


const ENTRY_BOARDS := [Vector2(23.55,-68.), Vector2(27.25,-68.), Vector2(31.88,-72.9), Vector2(38.75,-72.9)]


func _entry_boards() -> void:
	var titles := ["今日急招", "日结零工", "企业直招", "服务专场"]
	var jobs := ["装卸工","电焊工","搬运工","木工","分拣员","理货员","打包工","配送员",
		"装配工","质检员","机修工","车床工","保洁员","后厨帮工","护工","钟点工"]
	var terms := ["包午餐","持证上岗","就近安排","有经验优先","早班","晚班","当天结算","自带车",
		"长白班","包食宿","五险","双休","半天班","包两餐","住家","时间面议"]
	for i in ENTRY_BOARDS.size():
		var at: Vector2 = ENTRY_BOARDS[i]
		var p := world(at)
		for side: float in [-1.,1.]:
			var leg := p+Vector3.RIGHT*side*1.03
			block(leg+Vector3.UP*1.1,Vector3(.08,2.2,.09),road.iron)
			block(leg+Vector3.UP*.055,Vector3(.19,.11,.56),paint.dark)
		block(p+Vector3.UP*1.48,Vector3(2.2,1.49,.105),paint.navy)
		block(p+Vector3.UP*2.24,Vector3(2.32,.065,.36),road.silver)
		block(p+Vector3(0,2.01,.06),Vector3(2.13,.33,.03),paint.red if i%2==0 else paint.teal)
		text_front(titles[i]+"  ·  招聘公告",p+Vector3(0,2.01,.085),.173,MILK)
		for j in 4:
			var n := i*4+j
			var q := p+Vector3((j%2-.5)*1.03,1.558-.516*floori(j/2.),.069)
			block(q,Vector3(.988,.48,.021),paint.paper if n%3 else paint.cream)
			block(q+Vector3(0,.213,.017),Vector3(.14,.041,.012),paint.gold)
			text_front(jobs[n]+"  %d人"%(2+n*3%7),q+Vector3(0,.075,.017),.112,Color("#973429"))
			text_front(terms[n],q+Vector3(0,-.103,.017),.092,NAVY)
		# Reserve the whole footprint so the projecting feet don't trap a slider.
		square_solid(center_rect(at,Vector2(2.25,.56)))


func _boundary(a: Vector2, b: Vector2) -> void:
	var length := a.distance_to(b)
	var bays := ceili(length / 3.15)
	var pitch := length / bays
	var along := a.direction_to(b)
	var basis := Basis(Vector3.UP, -along.angle())
	var center := world((a+b)*.5)
	block(center+Vector3.UP*.2, Vector3(length,.4,.28),paint.stone,basis)
	block(center+Vector3.UP*.42, Vector3(length,.07,.34),paint.dark,basis)
	for h: float in [.55,1.52,1.68]:
		block(center+Vector3.UP*h,Vector3(length,.048,.064),road.iron,basis)
	for i in bays+1:
		var post := world(a+along*pitch*i)
		block(post+Vector3.UP*.92,Vector3(.29,1.84,.32),paint.wall,basis)
		block(post+Vector3.UP*1.88,Vector3(.36,.09,.39),paint.dark,basis)
		if i == bays:
			break
		var bars := ceili(pitch/.15)
		for j in range(1,bars):
			block(post+Vector3.UP*1.08+basis.x*pitch*j/bars,Vector3(.038,1.26,.042),road.iron,basis)
	square_solid(Rect2(a,b-a).abs().grow(.16))


func _yard() -> void:
	begin_section(self,"MarketBoundary")
	# Keep thin rails in local batches so the far side cannot cull the front fence.
	section.set_meta("local_lighting",true)
	var gate := Layout.MarketPlan.LABOR_GATE
	var x0 := Layout.MarketPlan.LABOR_MARKET.position.x+.18
	var x1 := Layout.MarketPlan.LABOR_MARKET.end.x-.18
	var back := Layout.MarketPlan.LABOR_MARKET.position.y+.2
	_boundary(Vector2(x0,gate.y),Vector2(Layout.MarketPlan.LABOR_STORE_ROW.position.x,gate.y))
	_boundary(Vector2(Layout.MarketPlan.LABOR_STORE_ROW.end.x,gate.y),gate-Vector2(3.68,0))
	_boundary(gate+Vector2(3.68,0),Vector2(x1,gate.y))
	for x: float in [x0,x1]:
		_boundary(Vector2(x,gate.y),Vector2(x,back))
	_boundary(Vector2(x0,back),Vector2(x1,back))
	finish_section()
	begin_section(self,"MarketGate")
	for x: float in [gate.x-3.68,gate.x+3.68]:
		block(Vector3(x,2.24,-63.95),Vector3(.72,4.19,.89),paint.wall)
		block(Vector3(x,.585,-63.95),Vector3(.81,.87,.98),paint.dark)
		for j in 7:
			block(Vector3(x,1.08+j*.456,-63.494),Vector3(.72,.014,.015),paint.dark)
		solid(x-.41,x+.41,-64.45,-63.45)
	upper_cover(Rect2(gate.x-4.6,-64.65,9.2,1.51),2.97,4.77)
	block(Vector3(gate.x,3.84,-63.95),Vector3(8.66,1.13,1.16),paint.navy)
	block(Vector3(gate.x,4.47,-63.95),Vector3(9.12,.17,1.42),road.silver)
	metal_lettering("兴 华 人 力 资 源 市 场",Vector3(gate.x,3.9,-63.327),.65,paint.gold)
	text_front("公 益 招 聘     ·     免 费 求 职",Vector3(gate.x,3.433,-63.347),.148,MILK)
	_add_night_lamp(Vector3(gate.x,4.46,-62.15),Color("#ffda96"),1.77,6.56)
	for x: float in [gate.x-2.5,gate.x-1.25,gate.x+1.25,gate.x+2.5]:
		tube(Vector3(x,.15,-64.),Vector3(x,.89,-64.),.128,road.silver)
		tube(Vector3(x,.7,-64.),Vector3(x,.797,-64.),.135,paint.red)
		solid(x-.083,x+.083,-64.09,-63.91)
	finish_section()
	begin_section(self,"MarketApproach")
	_entry_boards()
	for r: Rect2 in [Rect2(28.9,-65.48,3.19,1.07),Rect2(40.1,-65.48,7.95,1.07),
			Rect2(26.6,-73.32,3.71,2.3),Rect2(43.62,-73.32,3.7,2.3),
			Rect2(1.81,-94.75,1.69,5.57),Rect2(11.52,-89.98,6.87,1.45),
			Rect2(-9.,-107.44,30.,1.87),Rect2(-9.6,-83.62,5.41,1.4)]:
		slab(r,PAVEMENT,.51,paint.stone)
		planted_strip(r.grow(-.094),.535,.64)
		square_solid(r)
	for x: float in [33.89,38.11]:
		span(x-.094,x+.094,.149,.163,-75.27,-61.,paint.dark)
	for i in 13:
		block(Vector3(36.,.158,-74.65+i*1.04),Vector3(4.02,.015,.026),paint.dark)
	for i in 6:
		var x := 3.+i*2.61
		block(Vector3(x,.168,-75.95),Vector3(.082,.014,1.48),road.yellow)
	for i in 3:
		var x := 3.+i*6.
		for side: float in [-1.,1.]:
			block(Vector3(x+2.8*side,.168,-77.8),Vector3(.077,.015,2.69),road.white)
			block(Vector3(x,.168,-77.8+side*1.31),Vector3(5.67,.015,.08),road.white)
		block(Vector3(x,.237,-79.04),Vector3(1.46,.149,.172),road.rubber)
	for i in 15:
		block(Vector3(-7.3+1.82*i,.168,-81.08),Vector3(1.,.018,.115),road.yellow)
	for x: float in [1.21,18.81]:
		build_slatted_bench(Vector3(x,.158,-83.38),PI,paint.cedar,road.iron)
		build_corner_trash_bin(Vector3(x-1.54,.159,-83.45),0.,road.blue,paint.teal,road.iron,road.silver)
	for at: Vector2 in [Vector2(-8.7,-80.4),Vector2(19.91,-81.84),Vector2(46.,-65.68),Vector2(2.,-98.)]:
		street_lamp(at,0.,true)
	street_trees([Vector2(-8.8,-98.),Vector2(2.7,-96.33),Vector2(1.87,-85.58),Vector2(18.87,-86.17),
		Vector2(20.61,-98.),Vector2(29.7,-69.1),Vector2(44.22,-69.6),Vector2(46.74,-74.68),
		Vector2(3.77,-106.32),Vector2(12.91,-106.32),Vector2(-6.11,-106.32)],"Jobs")
	finish_section()


func _shop_fascia(i: int, p: Vector3, title: String, color: String) -> void:
	var raised := i in [0,2,5]
	var base: String = paint.cream if i in [1,2] else color
	var face: String = color if i in [1,2] else road.white
	var letters := storefront_sign_material("JobShopSign%d"%i,face,Layout.shop_hours(title),.46,0.,Color("#ffe5be"))
	var center := p + Vector3(0,3.205,.145)
	block(center-Vector3.BACK*.084,Vector3(4.84,1.054,.18),road.iron)
	if i in [0,3,5]:
		var rows := 5 if i==3 else 15
		for j in rows:
			block(center+Vector3(0,(j+.5)/rows-.5,.031),Vector3(4.76,1./rows-.008,.068),base)
	else:
		block(center,Vector3(4.77,1.,.106),base)
	for side: float in [-1.,1.]:
		block(center+Vector3(0,.51*side,.053),Vector3(4.82,.036,.13),road.silver)
		block(center+Vector3(side*2.389,0,.046),Vector3(.043,1.02,.126),road.silver)
		for j in 7:
			var bolt := center+Vector3((j-3)*.741,side*.454,.067)
			tube(bolt,bolt+Vector3.BACK*.015,.031,road.silver)
		var arm := center+Vector3(1.56*side,.52,0)
		bar(arm,arm+Vector3(0,.19,.52),.036,road.iron)
		block(arm+Vector3(0,.17,.52),Vector3(.35,.084,.149),road.iron,Basis(Vector3.RIGHT,.52))
		block(arm+Vector3(0,.125,.501),Vector3(.307,.021,.123),letters,Basis(Vector3.RIGHT,.52))
	var subtitle: String = ["劳务派遣    ·    企业用工服务","工厂直招    长期工    小时工","彩印   扫描   简历制作","换底   钉掌   配钥匙","牛肉面   盖浇饭   家常炒菜","手机维修    数码配件"][i]
	var logo := center+Vector3(0,.102,.12)
	if raised:
		metal_lettering(" ".join(title.split("")),logo,.52 if i!=2 else .44,letters)
	elif i==1:
		block(center+Vector3(0,-.328,.07),Vector3(4.73,.27,.018),color)
		text_front("众 发 人 力",logo,.555,Color("#a03225"))
	else:
		lightbox_lettering(letters,text_front(title,logo,.618,MILK,0.,BRUSH))
	text_front(subtitle,center+Vector3(0,-.317,.098),.162,NAVY if i==2 else MILK)
	# Exposed conduit and a sagging feed above the separate tenant signs.
	var prev := p+Vector3(-2.45,3.86,.127)
	for j in range(1,11):
		var point := p+Vector3(-2.45+.49*j,3.86-.125*sin(j*PI/10.),.127)
		bar(prev,point,.019,road.rubber)
		prev = point
	block(p+Vector3(2.12,3.8,.121),Vector3(.21,.19,.149),paint.dark)


func _shop_canopy(i: int, p: Vector3, color: String) -> void:
	var depth := 1.06 if i in [1,3,4] else .38
	var cloth := i in [1,3,4]
	for side: float in [-1.,1.]:
		var foot := p+Vector3(side*2.19,2.16,.095)
		bar(foot,foot+Vector3(0,.46-.27*depth,depth),.037,road.iron)
		block(p+Vector3(side*2.32,1.4,.065),Vector3(.176,2.54,.172),paint.tile)
		block(p+Vector3(side*2.24,1.4,.163),Vector3(.045,2.54,.049),road.silver)
	for j in (6 if i==3 else 3):
		block(p+Vector3(0,2.61-j*.066,.158),Vector3(4.48,.061,.051),road.silver)
	for j in 19:
		var key: String = (paint.paper if i==4 and j%2 else color) if cloth else road.silver
		var edge := p+Vector3((j-9)*.246,2.63-depth*.27,.104+depth)
		block(edge+Vector3(0,.135*depth,-.5*depth),Vector3(.246,.029,depth*1.04),key,Basis(Vector3.RIGHT,.264))
		block(edge-Vector3.UP*(.076 if cloth else .025),Vector3(.245,.16 if cloth else .057,.034),key)
	if cloth:
		bar(p+Vector3(-2.35,2.62-depth*.27,.104+depth),p+Vector3(2.35,2.62-depth*.27,.104+depth),.039,road.iron)


func _agency_window(p: Vector3, i: int) -> void:
	var jobs := ["装配工","分拣员","包装工","焊工","仓管员","质检员","理货员","叉车工"]
	for j in 4:
		var q := p+Vector3(-1.5+(j%2-.5)*.6,2.085-floori(j/2.)*.488,.082)
		var angle := .036*sin(j*4.+i)
		block(q,Vector3(.554,.445,.012),paint.paper if j!=i else paint.gold,Basis(Vector3.BACK,angle))
		for sign_x: float in [-1.,1.]:
			block(q+Vector3(.189*sign_x,.201,.011),Vector3(.097,.038,.007),paint.cream,Basis(Vector3.BACK,.18*sign_x))
		text_front("急招 "+jobs[i*4+j],q+Vector3(0,.084,.016),.082,Color("#a03023")).rotation.z=angle
		text_front(["包吃住","日结","长白班","持证上岗"][j],q+Vector3(0,-.047,.016),.067,NAVY)
		text_front("进店登记",q+Vector3(0,-.143,.016),.052,NAVY)
	var board := p+Vector3(1.49,1.81,.084)
	block(board,Vector3(1.09,.89,.025),paint.red if i==0 else paint.navy)
	text_front("厂区直招" if i==0 else "日结专区",board+Vector3(0,.218,.02),.214,MILK)
	text_front("普工  /  技工" if i==0 else "装卸  /  分拣",board+Vector3(0,-.039,.02),.118,MILK)
	text_front("免费登记   当天面试",board+Vector3(0,-.259,.02),.095,Color("#f2d898"))
	for j in 2:
		_chair(p+Vector3(1.1,.24,-.74-j*.81),-1.)
	_monitor(p+Vector3(.23,1.14,-1.82))
	for j in 6:
		block(p+Vector3(-1.57,1.157+.018*j,-1.6),Vector3(.364,.017,.262),paint.paper,Basis(Vector3.UP,.03*j))
	_pot(p+Vector3(-1.94,.24,-.55))
	block(p+Vector3(0,1.94,-5.56),Vector3(3.74,.95,.055),paint.cream)
	text_front("求 职 登 记    ·    岗 位 推 荐",p+Vector3(0,1.94,-5.51),.191,NAVY)


func _row_shop(i: int, title: String, x: float, z: float) -> void:
	var p := Vector3(x,0,z)
	var color := ink("JobShop%d"%i,Color(["#254960","#9c382c","#245362","#634c37","#90352a","#343e48"][i]),6,.34)
	materials[color].set_shader_parameter("patina_strength",.64)
	_shop_fascia(i,p,title,color)
	_shop_canopy(i,p,color)
	for side: float in [-1.,1.]:
		block(p+Vector3(side*2.382,1.51,-2.9),Vector3(.135,2.72,5.82),paint.wall)
		for dx: float in [.02,.773,2.24]:
			block(p+Vector3(side*dx,1.432,.023),Vector3(.057,2.48,.094),road.iron)
		var handle := p+Vector3(side*.11,1.36,.157)
		tube(handle-Vector3.UP*.27,handle+Vector3.UP*.27,.033,road.silver)
		for h: float in [-.205,.205]:
			tube(handle+Vector3.UP*h,handle+Vector3(0,h,-.124),.026,road.silver)
		text_front("推",p+Vector3(side*.26,1.52,.072),.086,MILK)
		block(p+Vector3(side*1.52,.826,.044),Vector3(1.44,.043,.091),road.silver)
		block(p+Vector3(side*1.56,.519,.02),Vector3(1.56,.584,.067),color)
		block(p+Vector3(side*.392,.34,.04),Vector3(.74,.16,.073),road.silver)
	block(p+Vector3(0,1.424,.018),Vector3(4.52,2.41,.016),"ExpansionDisplayGlazing")
	block(p+Vector3(0,1.27,.059),Vector3(4.53,.116,.028),color)
	block(p+Vector3(0,2.579,.04),Vector3(4.56,.123,.121),road.iron)
	block(p+Vector3(0,1.57,-5.69),Vector3(4.82,2.87,.18),paint.cream)
	block(p+Vector3(0,.196,-2.88),Vector3(4.8,.086,5.76),paint.tile)
	block(p+Vector3(0,2.75,-2.84),Vector3(4.8,.177,5.81),paint.wall)
	_light(p+Vector3(0,2.38,-1.26),title)
	block(p+Vector3(0,2.63,-1.78),Vector3(2.04,.06,.22),road.bulb)
	if i<2:
		_agency_window(p,i)
	elif i==2:
		var copier := p+Vector3(1.48,.75,-1.24)
		block(copier,Vector3(.76,.99,.72),paint.cream)
		for j in 3:
			block(copier+Vector3(0,-.28+j*.191,.366),Vector3(.65,.014,.017),paint.dark)
			block(copier+Vector3(0,-.34+j*.191,.377),Vector3(.26,.035,.034),road.iron)
		block(copier+Vector3(0,.38,.35),Vector3(.61,.13,.12),road.iron)
		block(copier+Vector3(0,.523,0),Vector3(.78,.083,.72),paint.dark)
		block(copier+Vector3(.12,.61,0),Vector3(.48,.095,.54),paint.paper)
	elif i==3:
		for j in 3:
			block(p+Vector3(1.43,.62+.36*j,-.71),Vector3(1.32,.046,.51),paint.oak)
			for k in 6:
				var shoe := p+Vector3(.94+.19*k,.707+.36*j,-.71)
				rounded_block(shoe,Vector3(.137,.125,.314),.042,paint.dark if (j+k)%3 else road.rubber)
				rounded_block(shoe+Vector3(0,.063,-.067),Vector3(.132,.117,.168),.04,road.rubber)
	elif i==5:
		block(p+Vector3(1.48,1.44,-.62),Vector3(1.39,1.88,.06),paint.dark)
		for j in 5:
			for k in 6:
				var pack := p+Vector3(.92+.223*k,.87+.298*j,-.56)
				block(pack,Vector3(.17,.255,.046),paint.cream)
				rounded_block(pack+Vector3(0,-.017,.029),Vector3(.121,.191,.021),.009,[paint.navy,paint.red,paint.teal,road.iron][(j+3*k)%4])
	if i==4:
		block(p+Vector3(1.37,.705,-1.94),Vector3(1.52,.92,2.84),road.silver)
		for j in 4:
			var bowl := p+Vector3(1.22,.0,-.92-.55*j)
			for k in 5:
				tube(bowl+Vector3.UP*(1.17+.041*k),bowl+Vector3.UP*(1.21+.041*k),.215,paint.cream)
		text_front("牛肉面   番茄鸡蛋面   肉丝炒饭",p+Vector3(0,2.08,-5.57),.227,Color("#923322"))
		for j in 2:
			var table := p+Vector3(-1.25,1.,-1.39-j*2.04)
			block(table,Vector3(1.36,.079,.81),paint.oak)
			block(table-Vector3.UP*.38,Vector3(.16,.76,.16),road.iron)
			for side: float in [-1.,1.]:
				_chair(table+Vector3(0,-.76,side*.636),-side)
			tube(table,table+Vector3.UP*.23,.107,paint.red)
	else:
		block(p+Vector3(-.63,.682,-1.77),Vector3(2.51,.912,.761),paint.oak)
		_monitor(p+Vector3(-.97,1.14,-1.84))
		_chair(p+Vector3(-.75,.24,-2.81))
	if i<2:
		return
	for j in 2:
		var pos := p+Vector3((1.48 if j else -1.48),1.806,.069)
		var words := [["一寸快照","立等可取","证件照精修","简历打印"],["修鞋配钥匙","皮包保养","换底补鞋","拉链修理"],
			["手工面条","现炒盖饭","早午晚餐","打包带走"],["手机贴膜","数码配件","钢化膜","充电线"]]
		var text_color := MILK if j==0 else Color("#933520")
		block(pos,Vector3(1.04,.76,.015),paint.paper if j else color)
		text_front(words[i-2][j],pos+Vector3(0,.13,.012),.177,text_color)
		block(pos+Vector3(0,-.036,.012),Vector3(.78,.012,.006),color if j else paint.paper)
		text_front(words[i-2][j+2],pos+Vector3(0,-.186,.012),.114,text_color)


func _tent_center(i: int) -> Vector2:
	return Vector2(5.57+i*4.86,-95.25)


func _outdoor_fair() -> void:
	for i in 2:
		var c := _tent_center(i)
		var p := world(c)
		var cloth: String = paint.red if i == 0 else paint.navy
		begin_section(self,"HiringTent%d"%i)
		upper_cover(center_rect(c,Vector2(3.63,2.93)),2.26,3.4)
		for side: float in [-1.,1.]:
			block(p+Vector3(0,2.82,side*.69),Vector3(3.6,.048,1.57),cloth,Basis(Vector3.RIGHT,side*.46))
			block(p+Vector3(0,2.33,side*1.39),Vector3(3.6,.34,.045),cloth)
			for end: float in [-1.,1.]:
				var foot := p+Vector3(1.68*side,0,1.3*end)
				tube(foot,foot+Vector3.UP*2.55,.065,road.silver)
				bar(foot+Vector3.UP*2.49,p+Vector3(1.68*side,3.13,0),.046,road.silver)
				square_solid(center_rect(Vector2(foot.x,foot.z),Vector2(.12,.12)))
		text_front(["家 政 服 务    ·    招 聘 专 区","物 流 企 业    ·    招 聘 专 区"][i],p+Vector3(0,2.33,1.42),.187,MILK)
		block(p+Vector3(0,1.47,-1.28),Vector3(3.34,1.46,.04),paint.cream)
		text_front(["月嫂    护工    保洁","分拣    搬运    配送"][i],p+Vector3(0,1.75,-1.24),.247,NAVY)
		text_front("现场报名     免费登记",p+Vector3(0,1.31,-1.24),.146,NAVY)
		block(p+Vector3(0,.76,.59),Vector3(2.68,.09,.72),paint.oak)
		block(p+Vector3(0,.38,.89),Vector3(2.61,.68,.047),cloth)
		solid(c.x-1.34,c.x+1.34,c.y+.23,c.y+.95)
		for dx: float in [-1.16,1.16]:
			block(p+Vector3(dx,.36,.54),Vector3(.065,.72,.56),road.silver)
			_chair(p+Vector3(.5*dx,0,-.26))
			block(p+Vector3(.63*dx,.84,.62),Vector3(.37,.067,.28),paint.paper,Basis(Vector3.UP,dx*.11))
		finish_section()
