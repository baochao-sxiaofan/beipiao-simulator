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
	register_night_glow(paint.gold,0.,.24)


func _light(p: Vector3, shop: String, color := Color("#ffdfab")) -> void:
	var lamp := add_omni_light(p,color,1.62,5.9)
	office_lights.append({"lamp":lamp,"hours":Layout.shop_hours(shop)})


func _monitor(p: Vector3) -> void:
	block(p+Vector3(0,.017,0),Vector3(.28,.032,.18),road.iron)
	block(p+Vector3(0,.13,0),Vector3(.058,.25,.055),road.iron)
	rounded_block(p+Vector3(0,.315,0),Vector3(.516,.328,.056),.017,road.iron)
	block(p+Vector3(0,.316,.031),Vector3(.474,.275,.009),paint.window)
	block(p+Vector3(0,.018,.235),Vector3(.416,.031,.138),road.iron)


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
	block(Vector3(36.,3.117,-74.54),Vector3(10.82,.61,.147),road.iron)
	block(Vector3(36.,3.117,-74.456),Vector3(10.57,.48,.028),paint.red)
	text_front("春 风 行 动    ·    送 岗 位 进 社 区",Vector3(36.,3.117,-74.431),.318,MILK)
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
	rounded_block(p+Vector3.UP*.494,Vector3(5.,.984,1.13),.097,paint.oak)
	block(p+Vector3.UP*.99,Vector3(5.13,.081,1.22),paint.tile)
	block(p+Vector3(0,.565,.572),Vector3(4.65,.563,.039),paint.navy)
	text_front("综 合 咨 询    /    导 办 台",p+Vector3(0,.571,.599),.241,MILK)
	solid(27.43,32.57,-83.15,-81.94)
	for dx: float in [-1.48,1.48]:
		_monitor(p+Vector3(dx,1.035,-.12))
		_chair(p+Vector3(dx,0,-1.13))
	for i in 3:
		var q := Vector3(40.52+i*1.02,.65,-82.39)
		rounded_block(q+Vector3.UP*.78,Vector3(.755,1.56,.573),.058,paint.cream)
		block(q+Vector3(0,1.19,.29),Vector3(.64,.647,.053),paint.navy)
		text_front(["自助取号","岗位查询","简历打印"][i],q+Vector3(0,1.365,.32),.116,MILK)
		for j in 3:
			block(q+Vector3(0,1.218-.088*j,.32),Vector3(.421,.047,.017),paint.teal)
		block(q+Vector3(0,.787,.299),Vector3(.34,.044,.07),road.iron)
		square_solid(center_rect(Vector2(q.x,q.z),Vector2(.81,.67)))
	block(Vector3(36.,2.67,-103.59),Vector3(20.9,3.99,.117),paint.navy)
	metal_lettering("就 业 服 务 中 心",Vector3(36.,3.79,-103.51),.59,paint.gold)
	for i in 8:
		var q := Vector3(27.25+i*2.5,.65,-99.4)
		block(q+Vector3(0,.37,.404),Vector3(2.35,.69,.042),paint.oak)
		block(q+Vector3(0,.38,.442),Vector3(1.15,.42,.04),paint.navy)
		text_front("%02d"%(i+1),q+Vector3(0,.38,.468),.287,MILK)
		_monitor(q+Vector3(-.57,.813,-.057))
		_chair(q+Vector3(.03,0,-1.12))
		_chair(q+Vector3(.21,0,1.03),-1.)
		for dx: float in [-1.16,1.16]:
			tube(q+Vector3(dx,.79,-.27),q+Vector3(dx,2.2,-.27),.038,road.silver)
		block(q+Vector3(0,1.435,-.263),Vector3(2.31,.98,.019),paint.glass)
		for j in 4:
			block(q+Vector3(.53+j*.094,.955,-.117),Vector3(.083,.345,.218),paint.teal if j%2 else paint.blue)
	for row in 3:
		for i in 10:
			_chair(Vector3(27.74+.62*i,.65,-94.96+row*2.),-1.)
		block(Vector3(30.52,.963,-94.96+row*2.),Vector3(6.11,.092,.101),road.silver)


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
			block(q,Vector3(.679,.661,.022),paint.paper if j%4 else paint.cream)
			text_front("急聘 "+jobs[i*3+j%3],q+Vector3(0,.164,.016),.09,Color("#963a28"))
			text_front(["日结  包工作餐","长白班  提供住宿","计件  多劳多得","可兼职  当天上岗"][j%4],q+Vector3(0,.011,.016),.061,NAVY)
			for k in 3:
				block(q+Vector3(-.026,-.104-k*.052,.015),Vector3(.456-.046*((k+j)%3),.016,.009),paint.dark)
			block(q+Vector3(0,.296,.019),Vector3(.127,.049,.016),road.yellow)
		block(p+Vector3(0,2.896,.427),Vector3(3.15,.056,.116),road.bulb)
		_add_night_lamp(p+Vector3(0,2.63,.82),Color("#ffe1ae"),.97,4.65)
	solid(-8.7,20.7,-104.19,-103.81)


func _waiting_roof() -> void:
	var c := Layout.LABOR_SHELTER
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


func _yard() -> void:
	begin_section(self,"MarketApproach")
	# South pedestrian entrance, separated from the van lane and the hall forecourt.
	for x: float in [20.94,28.3]:
		block(Vector3(x,2.24,-63.95),Vector3(.72,4.19,.89),paint.wall)
		block(Vector3(x,.585,-63.95),Vector3(.81,.87,.98),paint.dark)
		for j in 7:
			block(Vector3(x,1.08+j*.456,-63.494),Vector3(.72,.014,.015),paint.dark)
		solid(x-.41,x+.41,-64.45,-63.45)
	upper_cover(Rect2(20.,-64.65,9.2,1.51),2.97,4.77)
	block(Vector3(24.62,3.84,-63.95),Vector3(8.66,1.13,1.16),paint.navy)
	block(Vector3(24.62,4.47,-63.95),Vector3(9.12,.17,1.42),road.silver)
	metal_lettering("兴 华 零 工 广 场",Vector3(24.62,3.9,-63.327),.65,paint.gold)
	text_front("公 益 招 聘     ·     免 费 求 职",Vector3(24.62,3.433,-63.347),.148,MILK)
	_add_night_lamp(Vector3(24.62,4.46,-62.15),Color("#ffda96"),1.77,6.56)
	for x: float in [23.67,24.64,25.61]:
		tube(Vector3(x,.15,-64.),Vector3(x,.89,-64.),.128,road.silver)
		tube(Vector3(x,.7,-64.),Vector3(x,.797,-64.),.135,paint.red)
		solid(x-.083,x+.083,-64.09,-63.91)
	for r: Rect2 in [Rect2(29.1,-64.52,4.52,1.07),Rect2(38.52,-64.52,9.53,1.07),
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


func _row_shop(i: int, title: String, x: float, z: float) -> void:
	var p := Vector3(x,0,z)
	var color := ink("JobShop%d"%i,Color(["#235478","#973e39","#276a76","#7b523a","#9e4028","#394768"][i]),5,.25)
	var sign := storefront_sign_material("JobShopSign%d"%i,color,Layout.shop_hours(title),.28,.0,Color("#f5cf95"))
	block(p+Vector3(0,3.164,.097),Vector3(4.81,.94,.26),sign)
	lightbox_lettering(sign,text_front(title,p+Vector3(0,3.282,.241),.486,MILK,0.,BRUSH if i in [3,4] else null))
	text_front(["普工招聘   长白班   包食宿","劳务派遣   临时用工","复印  照相  简历制作","换底  钉掌  配钥匙","牛肉面   盖浇饭","贴膜  维修  手机配件"][i],p+Vector3(0,2.879,.24),.146,MILK)
	block(p+Vector3(0,2.673,.25),Vector3(4.81,.087,.67),road.silver)
	for side: float in [-1.,1.]:
		block(p+Vector3(side*2.382,1.51,-2.9),Vector3(.135,2.72,5.82),paint.wall)
		for dx: float in [0.,.773,2.24]:
			block(p+Vector3(side*dx,1.432,.023),Vector3(.057,2.48,.094),road.iron)
		block(p+Vector3(side*.11,1.36,.091),Vector3(.029,.51,.049),road.silver)
		block(p+Vector3(side*1.56,.519,.02),Vector3(1.56,.584,.067),color)
		block(p+Vector3(side*.392,.34,.04),Vector3(.74,.16,.073),road.silver)
	block(p+Vector3(0,1.424,.018),Vector3(4.52,2.41,.016),paint.glass)
	block(p+Vector3(0,1.27,.059),Vector3(4.53,.116,.028),color)
	block(p+Vector3(0,2.579,.04),Vector3(4.56,.123,.121),road.iron)
	block(p+Vector3(0,1.57,-5.69),Vector3(4.82,2.87,.18),paint.cream)
	block(p+Vector3(0,.196,-2.88),Vector3(4.8,.086,5.76),paint.tile)
	block(p+Vector3(0,2.75,-2.84),Vector3(4.8,.177,5.81),paint.wall)
	_light(p+Vector3(0,2.38,-1.26),title)
	block(p+Vector3(0,2.63,-1.78),Vector3(2.04,.06,.22),road.bulb)
	for j in 4:
		block(p+Vector3(1.94,.64+j*.426,-2.71),Vector3(.66,.068,3.97),paint.oak)
		for k in 7:
			block(p+Vector3(1.89,.822+j*.426,-1.11-k*.47),Vector3(.443,.29,.339),[paint.red,paint.navy,paint.paper,paint.teal][(j+k+i)%4])
	if i==4:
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
	for j in 2:
		var pos := p+Vector3((1.48 if j else -1.48),1.806,.069)
		var word: String = ["高薪急聘","日结小时工","一寸快照","修鞋配钥匙","手工面条","手机贴膜"][i]
		block(pos,Vector3(.895,.851,.015),paint.paper if j else color)
		text_front(word if not j else ["当天入职","免费登记","立等可取","皮包保养","现炒盖饭","数据线"][i],
			pos+Vector3.BACK*.012,.153,MILK if not j else Color("#933520"))
		for k in 3:
			block(pos+Vector3(0,-.149-k*.06,.012),Vector3(.62-k*.059,.016,.007),color if j else paint.paper)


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
