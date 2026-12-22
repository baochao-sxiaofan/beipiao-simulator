@tool
extends "res://street/street_road_props.gd"

const GateBrush = preload("res://assets/MaShanZheng-Regular.ttf")
const GATE_Z := -7.24
const COURT_Y := .071


func _gate() -> void:
	var granite := ink("SpeckledGatePaver",Color("#a69b88"),10,.37)
	var base := ink("HonedStoneBorder",Color("#585753"),10,.27)
	var bronze := ink("GateBronze",Color("#a98b59"),9,.21)
	var slate := ink("GateLintel",Color("#424d4a"),5,.23)
	var lettering := ink("GateGilt",Color("#c3a05e"),9,.15)

	begin_section(self,"XinghuaCompoundEntrance")
	for side: float in [-1.,1.]:
		var x := side*4.37
		block(Vector3(x,2.19,GATE_Z),Vector3(1.09,4.32,1.32),base)
		rounded_block(Vector3(x,.29,GATE_Z),Vector3(1.228,.52,1.47),.024,base)
		for i in 8:
			block(Vector3(x,.78+i*.446,GATE_Z),Vector3(1.13,.434,1.36),granite)
		for h: float in [.58,3.89,4.105]:
			block(Vector3(x,h,GATE_Z),Vector3(1.165,.056,1.401),bronze)
		block(Vector3(x,4.018,GATE_Z),Vector3(1.27,.142,1.54),base)
		solid(x-.605,x+.605,GATE_Z-.74,GATE_Z+.74)
		var plaque := Vector3(x,2.17,GATE_Z+.712)
		beveled_panel(plaque,Vector3(.616,.991,.061),.019,bronze)
		beveled_panel(plaque+Vector3.BACK*.037,Vector3(.578,.948,.03),.012,slate)
		text_front("商贸街" if side<0 else "兴华小区",plaque+Vector3(0,.272,.055),.119,Color("#e7d4a8"))
		text_front("128" if side<0 else "南门",plaque+Vector3(0,-.062,.055),.253,Color("#ebd8a6"))
		text_front("号" if side<0 else "SOUTH",plaque+Vector3(0,-.327,.055),.094,Color("#d5c498"))
		var lamp := Vector3(x,3.183,GATE_Z+.797)
		block(lamp,Vector3(.219,.509,.181),_night_bulb_material())
		for y: float in [-.257,.257]:
			block(lamp+Vector3.UP*y,Vector3(.28,.093,.235),slate)
		for dx: float in [-.099,.099]:
			block(lamp+Vector3(dx,0,.093),Vector3(.021,.454,.026),slate)
		_add_night_lamp(lamp+Vector3(0,-.15,.43),Color("#ffda97"),1.48,4.42)
		_add_night_spot(Vector3(side*1.15,5.23,GATE_Z+1.146),Basis.looking_at(Vector3(0,-1,-.92)),
			Color("#ffde9f"),1.63,2.64,69.)
	_add_night_spot(Vector3(0,3.97,GATE_Z),Basis(Vector3.RIGHT,-PI*.5),Color("#ffe2ad"),1.89,7.5,55.)
	_retractable_gate()
	_guard_room(slate,granite)
	# Entry loop, reflective raised arm and segmented rubber speed cushion.
	var pivot := Vector3(1.82,1.046,-8.16)
	rounded_block(pivot-Vector3.UP*.43,Vector3(.324,1.09,.36),.043,tones.yellow)
	block(pivot,Vector3(.37,.128,.381),tones.black)
	tube(pivot,pivot+Vector3.BACK*.234,.133,tones.hub)
	var axis := Vector3(-.297,.955,0)
	for i in 10:
		bar(pivot+axis*(i*.302)+Vector3.BACK*.205,pivot+axis*((i+1)*.302)+Vector3.BACK*.205,
			.087,tones.paper if i%2==0 else tones.red)
	solid(1.64,2.,-8.36,-7.97)
	for i in 13:
		var at := Vector3(-1.51+i*.245,.091,-7.37)
		rounded_block(at,Vector3(.242,.066,.292),.023,tones.yellow if i%2 else tones.rubber)
		for dz: float in [-.086,.086]:
			tube(at+Vector3(0,.032,dz),at+Vector3(0,.037,dz),.032,tones.hub)
	for i in 2:
		var x := 1.81-i*3.536
		for z: float in [-6.91,-4.43]:
			block(Vector3(x,.075,z),Vector3(.099,.01,1.58),tones.paper)
	# Dedicated pedestrian side to the left of the traffic island.
	for i in 6:
		block(Vector3(-2.405,.076,-6.17+i*.396),Vector3(1.07,.01,.176),tones.paper)
	_lane_drain(0.,-6.276,4.46)
	finish_section()

	begin_section(self,"XinghuaGateLintel")
	camera_covers[section] = AABB(Vector3(-5.,3.48,GATE_Z-1.82),Vector3(10.,2.44,3.27))
	block(Vector3(0,4.727,GATE_Z),Vector3(9.62,1.084,1.324),slate)
	for h: float in [4.205,5.204]:
		block(Vector3(0,h,GATE_Z),Vector3(9.79,.074,1.42),bronze)
	block(Vector3(0,4.129,GATE_Z),Vector3(9.875,.109,1.59),base)
	block(Vector3(0,5.32,GATE_Z),Vector3(9.96,.198,1.785),granite)
	block(Vector3(0,5.446,GATE_Z),Vector3(9.98,.072,1.831),slate)
	for side: float in [-1.,1.]:
		for i in 8:
			block(Vector3(side*(3.73+i*.134),4.701,GATE_Z+.684),Vector3(.047,.871,.072),bronze)
		for h: float in [4.64,4.75]:
			block(Vector3(side*2.881,h,GATE_Z+.686),Vector3(1.22,.016,.026),bronze)
		var center := Vector3(side*2.24,4.021,GATE_Z)
		block(center,Vector3(.447,.035,.247),_night_bulb_material())
	for x: float in [-1.15,1.15]:
		block(Vector3(x,5.299,GATE_Z+.996),Vector3(.563,.103,.414),slate)
		block(Vector3(x,5.24,GATE_Z+1.131),Vector3(.468,.027,.076),_night_bulb_material())
	for i in 4:
		var glyph := TextMesh.new()
		glyph.text = "兴华小区"[i]
		glyph.font = GateBrush
		glyph.font_size = 120
		glyph.pixel_size = .0072
		glyph.depth = .081
		primitive(glyph,Vector3((i-1.5)*1.015,4.738,GATE_Z+.739),lettering)
	text_front("出入平安",Vector3(0,4.748,GATE_Z-.684),.573,Color("#ccae76"),PI,GateBrush)
	finish_section()


func _retractable_gate() -> void:
	# Telescopic stainless-steel leaves parked against the left pillar.
	var z := GATE_Z-.34
	for i in 7:
		var x := -3.75+i*.079
		for dz: float in [-.154,.154]:
			var a := Vector3(x,.242,z+dz)
			tube(a,a+Vector3.UP*1.167,.036,tones.hub)
			if i<5:
				var start := a+Vector3(0,.093,signf(dz)*.024)
				bar(start,start+Vector3(.158,.873,0),.026,tones.metal)
				bar(start+Vector3.UP*.873,start+Vector3(.158,0,.017),.026,tones.metal)
			if i%2==0:
				tube(a+Vector3(0,-.078,-.045),a+Vector3(0,-.078,.045),.183,tones.rubber)
		rounded_block(Vector3(x,1.405,z),Vector3(.059,.055,.35),.017,tones.hub)
	rounded_block(Vector3(-3.087,.802,z),Vector3(.38,1.385,.432),.043,tones.metal)
	block(Vector3(-3.087,1.14,z+.225),Vector3(.312,.34,.028),tones.black)
	text_front("慢行",Vector3(-3.087,1.14,z+.244),.115,Color("#e29657"))
	solid(-3.83,-2.888,z-.227,z+.23)
	for zz: float in [-6.96,-8.3]:
		tube(Vector3(-1.723,.071,zz),Vector3(-1.723,1.02,zz),.093,tones.hub)
		tube(Vector3(-1.723,.734,zz),Vector3(-1.723,.874,zz),.101,tones.red)
	for y: float in [.34,.96]:
		tube(Vector3(-1.723,y,-6.96),Vector3(-1.723,y,-8.3),.068,tones.hub)
	solid(-1.79,-1.65,-8.36,-6.91)


func _guard_room(slate: String, granite: String) -> void:
	var desk := ink("GateDeskWood",Color("#875c3c"),5,.31)
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://street/shop_glazing.gdshader")
	materials.GuardWindow = glass
	var x := 3.417
	var z := -9.593
	rounded_block(Vector3(x,.142,z),Vector3(2.561,.164,2.985),.024,granite)
	block(Vector3(x,.618,z),Vector3(2.364,.809,2.831),tones.cream)
	block(Vector3(x,1.675,z-1.365),Vector3(2.34,1.554,.111),tones.cream)
	block(Vector3(x+1.137,1.691,z),Vector3(.105,1.526,2.74),tones.cream)
	for side in 2:
		var b := Basis(Vector3.UP,-side*PI*.5)
		var f := Transform3D(b,Vector3(x,0,z)+b*Vector3.BACK*(1.4-side*.237))
		var width := 2.362+side*.439
		block(f*Vector3(0,1.65,0),Vector3(width,1.269,.022),"GuardWindow",b)
		for i in 4:
			var xx := width*(i/3.-.5)
			block(f*Vector3(xx,1.658,.015),Vector3(.059,1.353,.064),slate,b)
		for h: float in [1.,1.974,2.292]:
			block(f*Vector3(0,h,.024),Vector3(width,.058,.071),slate,b)
		block(f*Vector3(0,.982,0),Vector3(width+.126,.069,.253),granite,b)
		for i in 6:
			block(f*Vector3(0,2.243-i*.049,-.079),Vector3(width-.095,.02,.063),tones.paper,
				b*Basis(Vector3.RIGHT,.49))
	block(Vector3(x,1.07,z+.99),Vector3(2.257,.092,.67),desk)
	block(Vector3(x+.482,1.248,z+.92),Vector3(.063,.297,.081),tones.black)
	rounded_block(Vector3(x+.482,1.468,z+.92),Vector3(.581,.346,.075),.027,tones.black)
	for i in 3:
		block(Vector3(x-.587,1.13+.031*i,z+1.046),Vector3(.37,.03,.26),tones.paper,Basis(Vector3.UP,i*.13))
	tube(Vector3(x-.893,1.113,z+.949),Vector3(x-.893,1.38,z+.949),.102,tones.hub)
	block(Vector3(x-.46,1.16,z-.55),Vector3(.48,.695,.098),desk)
	block(Vector3(x-.46,.762,z-.342),Vector3(.49,.081,.492),desk)
	for dx: float in [-.2,.2]:
		for dz: float in [-.19,.19]:
			block(Vector3(x-.46+dx,.47,z-.342+dz),Vector3(.042,.51,.042),tones.black)
	# Rear service door with a small wired-glass panel.
	for face: float in [-1.,1.]:
		var at := Vector3(x+.29,1.212,z-1.365+face*.059)
		block(at,Vector3(.933,2.031,.029),slate)
		block(at+Vector3(0,.372,face*.021),Vector3(.758,.886,.029),tones.window)
		for dx: float in [-.25,.0,.25]:
			block(at+Vector3(dx,.372,face*.044),Vector3(.017,.915,.024),slate)
		block(at+Vector3(.33,-.154,face*.051),Vector3(.125,.032,.091),tones.hub)
	block(Vector3(x,.509,z+1.44),Vector3(2.299,.107,.069),slate)
	block(Vector3(x,.524,z+1.499),Vector3(1.79,.332,.078),slate)
	text_front("外来人员请登记",Vector3(x,.524,z+1.542),.182,Color("#e7dec5"))
	block(Vector3(x,2.423,z),Vector3(2.551,.273,3.095),slate)
	block(Vector3(x,2.583,z),Vector3(2.711,.085,3.245),tones.metal)
	text_front("门 卫 室",Vector3(x,2.425,z+1.555),.187,Color("#e6ddc2"))
	block(Vector3(x,2.278,z),Vector3(.791,.042,.117),_night_bulb_material())
	_add_night_lamp(Vector3(x,2.044,z+.32),Color("#ffdeae"),1.18,3.72)
	solid(x-1.263,x+1.263,z-1.483,z+1.483)


func _lane_drain(x: float, z: float, w: float) -> void:
	block(Vector3(x,.075,z),Vector3(w,.02,.195),tones.metal)
	var count := ceili(w/.076)
	for i in count:
		block(Vector3(x+w*((i+.5)/count-.5),.086,z),Vector3(.029,.006,.141),tones.rubber)


func _courtyard_amenities() -> void:
	begin_section(self, "XinghuaCourtyardAmenities")
	var y0 := COURT_Y
	_court_paths()
	_resident_corner()
	var shed_roof := ink("CourtyardShedBlue", Color("#475d70"), 5, 0.19)
	var board_green := ink("CourtyardBoardGreen", Color("#3b5c4d"), 5, 0.18)
	var charge_yellow := ink("ChargerBoxYellow", Color("#c7a246"), 5, 0.18)
	var quilt_a := ink("CourtyardQuiltA", Color("#9e6b62"), 6, 0.28)
	var quilt_b := ink("CourtyardQuiltB", Color("#6b7f8a"), 6, 0.28)
	var quilt_c := ink("CourtyardQuiltC", Color("#b89c6f"), 6, 0.28)
	var lamp_glow := ink("CourtyardLampGlow", Color("#ffd974"), 0, 0.08)
	var wheelie_green := ink("WheelieBinGreen", Color("#3a6a42"), 5, 0.16)
	var wheelie_black := ink("WheelieBinBlack", Color("#2b2e30"), 5, 0.18)
	register_night_glow(lamp_glow, 0.0, 1.55)

	# 1. Covered E-Bike Charging Shed (非机动车充电棚) along west courtyard edge
	var sx0 := -32.6
	var sx1 := -21.8
	var sz0 := -22.0
	var sz1 := -18.9
	var scx := (sx0 + sx1) * 0.5
	var scz := (sz0 + sz1) * 0.5
	# Raised concrete floor pad (small-radius rounded stone curb perimeter)
	rounded_span(sx0 - 0.15, sx1 + 0.15, y0, y0 + 0.06, sz0 - 0.15, sz1 + 0.15, 0.020, tones.curb)
	# Steel posts (front taller than back for rainwater slope)
	for px in [sx0 + 0.22, scx - 1.8, scx + 1.8, sx1 - 0.22]:
		bar(Vector3(px, y0 + 0.06, sz0 + 0.15), Vector3(px, y0 + 2.48, sz0 + 0.15), 0.055, tones.metal)
		bar(Vector3(px, y0 + 0.06, sz1 - 0.15), Vector3(px, y0 + 2.18, sz1 - 0.15), 0.055, tones.metal)
		bar(Vector3(px, y0 + 2.46, sz0 + 0.15), Vector3(px, y0 + 2.16, sz1 - 0.15), 0.048, tones.metal)
	finish_section()
	begin_section(self,"ChargingShed")
	camera_covers[section] = AABB(Vector3(sx0-.28,2.05,sz0-.54),Vector3(11.36,.84,4.03))
	# Sloped corrugated metal roof
	block(Vector3(scx, y0 + 2.36, scz), Vector3(sx1 - sx0 + 0.55, 0.08, sz1 - sz0 + 0.55),
		shed_roof, Basis(Vector3.RIGHT, 0.095))
	for i in 69:
		block(Vector3(sx0-.07+i*.161,y0+2.41,scz),Vector3(.041,.036,3.65),shed_roof,Basis(Vector3.RIGHT,.095))
	for x: float in [sx0+.22,scx-1.8,scx+1.8,sx1-.22]:
		for z: float in [sz0+.15,sz1-.15]:
			block(Vector3(x,.236,z),Vector3(.206,.25,.206),tones.curb)
			solid(x-.103,x+.103,z-.103,z+.103)
		bar(Vector3(x,1.88,sz0+.15),Vector3(x,2.47,sz0+.84),.04,tones.metal)
	for z: float in [sz0+.15,sz1-.15]:
		block(Vector3(scx,2.476-(z-sz0)*.095,z),Vector3(10.89,.123,.079),tones.metal)
	for i in 11:
		block(Vector3(scx+(i-5)*.984,.137,scz),Vector3(.058,.012,2.997),tones.paper)
	for x: float in [scx-3.58,scx+3.58]:
		block(Vector3(x,2.32,scz),Vector3(1.26,.073,.115),lamp_glow)
		_add_night_lamp(Vector3(x,2.14,scz),Color("#ffecc8"),1.1,4.2)
	# Back horizontal rail & 6 yellow/green charging boxes
	span(sx0 + 0.15, sx1 - 0.15, y0 + 0.06, y0 + 1.55, sz1 - 0.10, sz1 - 0.02, tones.metal)
	bar(Vector3(sx0 + 0.25, y0 + 1.12, sz1 - 0.16), Vector3(sx1 - 0.25, y0 + 1.12, sz1 - 0.16), 0.04, tones.black)
	for i in range(6):
		var bx := scx+([-4.5,-3.5,-1.5,.5,2.5,4.5][i] as float)*.984
		rounded_block(Vector3(bx, y0 + 1.14, sz1 - 0.20), Vector3(0.24, 0.30, 0.10), 0.018, charge_yellow)
		rounded_block(Vector3(bx, y0 + 1.14, sz1 - 0.255), Vector3(0.16, 0.10, 0.012), 0.004, tones.black)
		for j in 10:
			var t := TAU*j/10.
			var t1 := TAU*(j+1)/10.
			tube(Vector3(bx+.134*cos(t),.822+.279*sin(t),sz1-.26),
				Vector3(bx+.134*cos(t1),.822+.279*sin(t1),sz1-.26),.018,tones.rubber)
		block(Vector3(bx,.147,sz1-.652),Vector3(.557,.081,.077),tones.metal)
	# Fascia header facing north into the courtyard (-z)
	block(Vector3(scx, y0 + 2.32, sz0 + 0.06), Vector3(4.6, 0.34, 0.07), tones.blue)
	text_front("非机动车充电棚 · 严禁飞线充电", Vector3(scx, y0 + 2.32, sz0 + 0.015), 0.165, Color("#eee8d8"), PI)
	# Parked scooters & bicycle neatly inside the shed
	_step_through_ebike(Vector3(-31.628, y0 + 0.06, -20.45), deg_to_rad(87.0), Color("#7e918a"))
	_classic_scooter(Vector3(-30.644, y0 + 0.06, -20.40), deg_to_rad(94.0), Color("#cfc9bc"))
	_step_through_ebike(Vector3(-26.708, y0 + 0.06, -20.50), deg_to_rad(91.0), Color("#8c7c72"))
	_household_bicycle(Vector3(-24.74, y0 + 0.06, -20.45), deg_to_rad(85.0), Color("#677d70"), true, 0.06)
	_step_through_ebike(Vector3(-28.676,.131,-20.31),deg_to_rad(83.),Color("#8e4641"))
	_household_bicycle(Vector3(-22.772,.131,-20.53),deg_to_rad(93.),Color("#4d545a"),false,.12)
	solid(sx0 - 0.15, sx1 + 0.15, sz1 - 0.28, sz1 + 0.15)

	finish_section()
	begin_section(self,"CourtyardGarden")
	# 2. Compound Property Bulletin Board (兴华小区物业公告栏) facing south toward main entrance
	var bbx := -7.43
	var bbz := -25.89
	for sx in [-1.52, 1.52]:
		bar(Vector3(bbx + sx, y0, bbz), Vector3(bbx + sx, y0 + 2.36, bbz), 0.062, board_green)
	block(Vector3(bbx, y0 + 2.40, bbz), Vector3(3.46, 0.10, 0.72), board_green)
	block(Vector3(bbx, y0 + 2.15, bbz + 0.06), Vector3(3.12, 0.28, 0.08), board_green)
	text_front("兴华小区物业公告栏", Vector3(bbx, y0 + 2.15, bbz + 0.112), 0.155, Color("#f2e8ce"))
	block(Vector3(bbx, y0 + 1.38, bbz), Vector3(2.96, 1.24, 0.12), tones.cream)
	block(Vector3(bbx, y0 + 1.38, bbz + 0.064), Vector3(2.84, 1.12, 0.016), tones.paper)
	for i in range(4):
		var px := bbx - 1.02 + float(i) * 0.68
		block(Vector3(px, y0 + 1.54, bbz + 0.078), Vector3(0.54, 0.44, 0.008), tones.cream if i % 2 == 0 else tones.yellow)
		block(Vector3(px, y0 + 1.06, bbz + 0.078), Vector3(0.54, 0.36, 0.008), tones.cream)
		for row in 2:
			for line in 7:
				var w := .29+.14*absf(sin(i*15+line*.714+row))
				block(Vector3(px-.216+w*.5,1.574-row*.46-line*.032,bbz+.085),
					Vector3(w,.009,.004),tones.metal)
	_add_night_lamp(Vector3(bbx,2.23,bbz+.59),Color("#ffe2ba"),.83,3.6)
	text_front("物业公示", Vector3(bbx - 1.02, y0 + 1.66, bbz + 0.088), 0.068, Color("#4a3d34"))
	text_front("停水通知", Vector3(bbx - 0.34, y0 + 1.66, bbz + 0.088), 0.068, Color("#7c3329"))
	text_front("防诈提醒", Vector3(bbx + 0.34, y0 + 1.66, bbz + 0.088), 0.068, Color("#35526c"))
	text_front("业委会", Vector3(bbx + 1.02, y0 + 1.66, bbz + 0.088), 0.068, Color("#3f5946"))
	solid(bbx - 1.62, bbx + 1.62, bbz - 0.25, bbz + 0.25)

	# 3. Garbage Sorting Pavilion (生活垃圾分类投放点) on east courtyard side
	var gx0 := 20.4
	var gx1 := 25.4
	var gz0 := -21.7
	var gz1 := -19.2
	var gcx := (gx0 + gx1) * 0.5
	var gcz := (gz0 + gz1) * 0.5
	rounded_span(gx0 - 0.12, gx1 + 0.12, y0, y0 + 0.07, gz0 - 0.12, gz1 + 0.12, 0.022, tones.curb)
	for px in [gx0 + 0.16, gx1 - 0.16]:
		for pz in [gz0 + 0.16, gz1 - 0.16]:
			bar(Vector3(px, y0 + 0.07, pz), Vector3(px, y0 + 2.38, pz), 0.055, board_green)
	block(Vector3(gcx, y0 + 2.42, gcz), Vector3(gx1 - gx0 + 0.45, 0.10, gz1 - gz0 + 0.42),
		board_green, Basis(Vector3.RIGHT, 0.06))
	span(gx0 + 0.15, gx1 - 0.15, y0 + 0.07, y0 + 1.65, gz1 - 0.14, gz1 - 0.06, tones.cream)
	rounded_block(Vector3(gcx, y0 + 2.18, gz0 + 0.08), Vector3(4.5, 0.34, 0.08), 0.020, board_green)
	text_front("生活垃圾分类投放点", Vector3(gcx, y0 + 2.18, gz0 + 0.032), 0.175, Color("#f2ead6"), PI)
	for i in 4:
		var bx := lerpf(gx0+.82,gx1-.82,i/3.)
		var label: String = ["厨余垃圾","其他垃圾","可回收物","其他垃圾"][i]
		var paint_key: String = [wheelie_green,wheelie_black,tones.bin_blue,wheelie_black][i]
		build_wheeled_trash_bin(Vector3(bx,y0+.07,gcz+.224),PI,paint_key,paint_key,tones.black,tones.metal,label)
		block(Vector3(bx,1.61,gcz+.982),Vector3(.974,.33,.04),paint_key)
		text_front(label,Vector3(bx,1.61,gcz+.957),.133,Color("#eee7d6"),PI)
	_add_night_lamp(Vector3(gcx,2.104,gcz-.54),Color("#fff0c6"),1.32,4.3)
	solid(gx0 - 0.12, gx1 + 0.12, gz0 - 0.05, gz1 + 0.12)

	# 4. Public Clothes-Drying Racks (公共晾衣架 & 晒被子) in sunny courtyard pockets
	var racks := [Vector2(-18.4, -25.65), Vector2(29.2, -25.65)]
	for r_idx in range(racks.size()):
		var rp: Vector2 = racks[r_idx]
		for sx in [-1.55, 1.55]:
			bar(Vector3(rp.x + sx, y0, rp.y), Vector3(rp.x + sx, y0 + 1.88, rp.y), 0.036, tones.metal)
			bar(Vector3(rp.x + sx, y0 + 1.86, rp.y - 0.34), Vector3(rp.x + sx, y0 + 1.86, rp.y + 0.34), 0.030, tones.metal)
		for dz in [-0.30, 0.0, 0.30]:
			bar(Vector3(rp.x - 1.55, y0 + 1.86, rp.y + dz), Vector3(rp.x + 1.55, y0 + 1.86, rp.y + dz), 0.018, tones.hub)
		# Draped airing quilt + folded garment
		var qmat: String = quilt_a if r_idx == 0 else quilt_b
		_hung_quilt(Vector3(rp.x-.494,y0+1.867,rp.y),1.32,1.06,qmat)
		_hung_quilt(Vector3(rp.x+.792,y0+1.867,rp.y+.30),.724,.76,quilt_c)
		solid(rp.x - 1.62, rp.x + 1.62, rp.y - 0.38, rp.y + 0.38)

	# 5. Wooden Courtyard Benches near shade trees (facing south)
	for bpos in [Vector2(-11.4, -25.8), Vector2(11.4, -25.8)]:
		build_slatted_bench(Vector3(bpos.x, y0, bpos.y), 0.0, tones.wood, tones.black)

	# 6. Courtyard Lamp Posts (庭院路灯)
	for lpos in [Vector2(-5.3, -25.57), Vector2(5.3, -25.57), Vector2(-21.2, -25.2), Vector2(21.2, -25.2),Vector2(-37.,-25.3),Vector2(37.,-25.3)]:
		bar(Vector3(lpos.x, y0, lpos.y), Vector3(lpos.x, y0 + 3.55, lpos.y), 0.055, tones.black)
		rounded_block(Vector3(lpos.x, y0 + 0.20, lpos.y), Vector3(0.24, 0.36, 0.24), 0.026, tones.metal)
		rounded_block(Vector3(lpos.x, y0 + 3.68, lpos.y), Vector3(0.26, 0.34, 0.26), 0.028, lamp_glow)
		rounded_block(Vector3(lpos.x, y0 + 3.88, lpos.y), Vector3(0.38, 0.07, 0.38), 0.018, tones.black)
		for dx: float in [-.108,.108]:
			block(Vector3(lpos.x+dx,3.74,lpos.y+.124),Vector3(.022,.364,.024),tones.black)
		_add_night_lamp(Vector3(lpos.x, y0 + 3.45, lpos.y), Color("#ffd188"), 1.25, 6.1)
		_add_night_spot(Vector3(lpos.x,3.53,lpos.y+.04),Basis.looking_at(Vector3(0,-1,.53)),
			Color("#ffd99b"),1.82,8.,56.)
		solid(lpos.x - 0.16, lpos.x + 0.16, lpos.y - 0.16, lpos.y + 0.16)

	finish_section()


func _courtyard_bed(area: Rect2, height: float) -> void:
	var stone := ink("GardenPaver",Color("#918876"),10,.29)
	var p := area.position
	var q := area.end
	var c := area.get_center()
	block(Vector3(c.x,.128,c.y),Vector3(area.size.x,.131,area.size.y),stone)
	for z in [p.y+.068,q.y-.068]:
		var n := ceili(area.size.x/1.18)
		var length := area.size.x/n
		for i in n:
			block(Vector3(p.x+(i+.5)*length,.235,z),Vector3(length-.009,.099,.148),tones.curb)
	for x in [p.x+.068,q.x-.068]:
		block(Vector3(x,.235,c.y),Vector3(.148,.099,area.size.y-.29),tones.curb)
	planted_strip(area.grow(-.14),.23,height,true)
	solid(p.x,q.x,p.y,q.y)


func _court_paths() -> void:
	# Narrow shared lane. Keep one clear transverse path between the
	# planted aprons on the north and parallel parking against the shops.
	var path := ink("XinghuaPavers",Color("#9f9485"),2,.27)
	var lane := ink("XinghuaAsphalt",Color("#767671"),3,.38)
	var border := ink("XinghuaBorder",Color("#837d72"),10,.3)
	span(-44.99,44.99,.066,.078,-24.96,-21.86,lane)
	span(-2.62,2.62,.057,.08,-37.4,-7.55,lane)
	for side: float in [-1.,1.]:
		var x := side*24.92
		block(Vector3(x,.073,-26.49),Vector3(39.85,.026,3.012),path)
		block(Vector3(x,.079,-24.949),Vector3(39.81,.03,.13),border)
		block(Vector3(side*3.816,.069,-14.95),Vector3(2.382,.024,6.52),path)
		_courtyard_bed(Rect2(side*4.04-.795,-17.93,1.59,5.622),.65)
		_courtyard_bed(Rect2(side*7.47-2.04,-21.77,4.08,3.19),.72)
		for limits: Vector2 in [Vector2(5.36,13.88),Vector2(16.52,24.17),
				Vector2(24.23,33.28),Vector2(35.92,44.29)]:
			var width := limits.y-limits.x
			var left := limits.x if side>0 else -limits.y
			_courtyard_bed(Rect2(left,-27.63,width,1.47),.54 if width>8 else .43)
		for i in 3:
			var z := -13.67-i*1.26
			block(Vector3(side*2.62,.085,z),Vector3(.089,.01,.65),tones.yellow)
		for i in 2:
			var px := side*(12.99+5.36*i)
			for dz: float in [-21.72,-19.12]:
				block(Vector3(px,.081,dz),Vector3(5.32,.013,.073),tones.paper)
			for dx: float in [-2.644,2.644]:
				block(Vector3(px+dx,.081,-20.42),Vector3(.058,.013,2.62),tones.paper)
		# Painted skirting, services and grilles on the blank shop backs.
		block(Vector3(side*25.81,1.805,-18.269),Vector3(41.62,3.6,.131),tones.cream)
		block(Vector3(side*25.81,.341,-18.35),Vector3(41.62,.55,.071),border)
		for h: float in [2.91,3.03]:
			tube(Vector3(side*5.12,h,-18.45),Vector3(side*46.,h,-18.45),.064,tones.metal)
		for i in 8:
			var cx := side*(7.77+i*5.073)
			block(Vector3(cx,2.119,-18.37),Vector3(2.008,.808,.13),tones.black)
			for col in 3:
				block(Vector3(cx-.647+col*.647,2.119,-18.44),Vector3(.603,.701,.022),tones.window)
			for j in 11:
				var xx := cx-.96+j*.192
				tube(Vector3(xx,1.72,-18.466),Vector3(xx,2.52,-18.466),.018,tones.hub)
			tube(Vector3(cx-1.058,2.06,-18.46),Vector3(cx+1.058,2.06,-18.46),.031,tones.hub)
			tube(Vector3(cx+1.49,.27,-18.428),Vector3(cx+1.49,3.62,-18.428),.109,tones.metal)
		solid(minf(5.*side,46.62*side),maxf(5.*side,46.62*side),-18.49,-18.2)
		for z: float in [-12.01,-17.64]:
			tube(Vector3(side*4.81,.18,z),Vector3(side*4.81,3.65,z),.093,tones.hub)
		block(Vector3(side*4.945,1.82,-13.437),Vector3(.122,3.58,9.47),tones.cream)
		block(Vector3(side*4.86,.419,-13.437),Vector3(.079,.694,9.47),border)
		solid(minf(side*4.79,side*5.0),maxf(side*4.79,side*5.0),-18.2,-8.7)
		var sign := Vector3(side*3.93,1.78,-12.91)
		for dx: float in [-.49,.49]:
			tube(sign+Vector3(dx,-1.58,0),sign+Vector3(dx,.351,0),.048,tones.black)
		for i in 2:
			var plate := sign-Vector3.UP*i*.39
			beveled_panel(plate,Vector3(1.56,.36,.062),.025,tones.blue)
			var number := (1 if side<0 else 2)+i*2
			text_front(("←  %d 号楼" if side<0 else "%d 号楼  →") % number,
				plate+Vector3.BACK*.034,.184,Color("#e0d9bd"))
		_add_night_lamp(Vector3(side*3.22,2.46,-12.27),Color("#ffd998"),1.06,5.51)
		_lane_drain(15.2*side,-24.738,1.47)
		_lane_drain(34.6*side,-24.738,1.47)
		# Leave the cross lane open between the end fences.
		var edge := side*44.72
		for zz: float in [-27.86,-25.08,-21.78,-18.59]:
			block(Vector3(edge,1.018,zz),Vector3(.344,1.93,.351),tones.cream)
			block(Vector3(edge,2.025,zz),Vector3(.405,.091,.413),tones.curb)
		for zz: float in [-26.489,-20.194]:
			var span_z := 2.81 if zz< -25 else 3.16
			block(Vector3(edge,.404,zz),Vector3(.22,.682,span_z),border)
			for i in 17:
				block(Vector3(edge,1.283,zz+span_z*((i+.5)/17.-.5)),Vector3(.028,1.111,.028),tones.black)
			for y: float in [.89,1.679]:
				block(Vector3(edge,y,zz),Vector3(.059,.046,span_z),tones.black)
			solid(edge-.176,edge+.176,zz-span_z*.5-.17,zz+span_z*.5+.17)
	for x: float in [-18.,0.,32.]:
		var z := -23.556
		tube(Vector3(x,.077,z),Vector3(x,.089,z),.668,tones.black)
		tube(Vector3(x,.088,z),Vector3(x,.091,z),.613,tones.metal)
		for j in 9:
			var dx := (j-4)*.059
			block(Vector3(x+dx,.093,z),Vector3(.013,.005,.497-3.1*dx*dx),tones.black)


func _resident_corner() -> void:
	var pavers := ink("WarmCourtPavers",Color("#986d59"),2,.33)
	var stone := ink("ChessStonePaver",Color("#827e74"),10,.31)
	var dark := ink("ChessBoardLine",Color("#4f4435"),5,.22)
	var blue := ink("CourtEnamel",Color("#396072"),5,.21)
	for side: float in [-1.,1.]:
		block(Vector3(side*37.9,.072,-20.22),Vector3(9.89,.024,3.244),pavers)
		build_slatted_bench(Vector3(side*34.8,.086,-19.37),PI,tones.wood,tones.black)
		_courtyard_bed(Rect2(side*43.89-.782,-21.75,1.564,3.112),.68)
	for x: float in [-40.116,-36.94]:
		var z := -20.16
		tube(Vector3(x,.09,z),Vector3(x,.764,z),.29,stone)
		rounded_block(Vector3(x,.807,z),Vector3(.91,.095,.91),.031,stone)
		for i in 10:
			block(Vector3(x,.857,z-.36+i*.08),Vector3(.647,.005,.007),dark)
		for i in 9:
			for s: float in [-1.,1.]:
				block(Vector3(x-.32+i*.08,.857,z+s*.2),Vector3(.007,.005,.32),dark)
		for i in 4:
			var stool := Vector3(x+.937*cos(i*PI/2.),.083,z+.937*sin(i*PI/2.))
			tube(stool,stool+Vector3.UP*.402,.212,stone)
			tube(stool+Vector3.UP*.386,stool+Vector3.UP*.462,.366,tones.curb)
			solid(stool.x-.179,stool.x+.179,stool.z-.179,stool.z+.179)
		solid(x-.451,x+.451,z-.451,z+.451)
	# Outdoor table tennis and two shoulder wheels.
	var top := Vector3(37.727,.831,-20.177)
	block(top,Vector3(2.74,.067,1.525),blue)
	for side: float in [-1.,1.]:
		block(top+Vector3(side*1.351,.035,0),Vector3(.022,.004,1.52),tones.paper)
		block(top+Vector3(0,.035,side*.741),Vector3(2.73,.004,.021),tones.paper)
		for dz: float in [-.553,.553]:
			var foot := top+Vector3(side*.887,-.741,dz)
			tube(foot,foot+Vector3.UP*.721,.066,blue)
			bar(foot+Vector3.UP*.147,top+Vector3(side*.33,-.059,dz),.04,blue)
	block(top+Vector3.UP*.035,Vector3(2.74,.006,.012),tones.paper)
	for i in 54:
		block(top+Vector3(0,.114,-.807+i*.03),Vector3(.01,.15,.009),tones.black)
	block(top+Vector3.UP*.195,Vector3(.02,.023,1.653),tones.paper)
	solid(top.x-1.37,top.x+1.37,top.z-.77,top.z+.77)
	for i in 4:
		block(top+Vector3(0,.075+i*.033,0),Vector3(.015,.011,1.644),tones.black)
	for x: float in [38.5,-38.5]:
		block(Vector3(x,3.017,-18.762),Vector3(.483,.091,.43),tones.metal)
		block(Vector3(x,2.968,-18.769),Vector3(.396,.044,.381),_night_bulb_material())
		_add_night_spot(Vector3(x,2.90,-18.809),Basis.looking_at(Vector3(0,-1,-.68)),Color("#ffdfa3"),1.88,6.,62.)
	var pole := Vector3(41.05,.081,-19.98)
	tube(pole,pole+Vector3.UP*1.73,.114,blue)
	for side: float in [-1.,1.]:
		var hub := pole+Vector3(side*.419,1.32,-.225)
		tube(pole+Vector3.UP*1.32,hub,.067,blue)
		for i in 24:
			var a := TAU*i/24.
			var b := TAU*(i+1)/24.
			var start := hub+Vector3(.342*cos(a),.342*sin(a),0)
			tube(start,hub+Vector3(.342*cos(b),.342*sin(b),0),.037,tones.yellow)
			if i%8==0:
				tube(start,hub,.032,blue)
		tube(hub+Vector3.RIGHT*.342,hub+Vector3(.342,0,-.136),.053,tones.rubber)
	solid(40.29,41.83,-20.38,-19.912)


func _hung_quilt(center: Vector3, width: float, height: float, cloth: String) -> void:
	# One continuous fabric strip with a round fold, uneven hem and sewn binding.
	var folds := [Vector2(-height,.059),Vector2(-.37,.044),Vector2(0,.035),
		Vector2(.034,.022),Vector2(.045,0),Vector2(.034,-.022),Vector2(0,-.035),Vector2(-height*.6,-.049)]
	var positions := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in folds.size():
		var fold: Vector2 = folds[j]
		for i in 25:
			var t := i/24.
			var dh := maxf(-fold.x,0.)
			var pt := Vector3(width*(t-.5),fold.x+.021*dh*sin(t*9.4),fold.y+.037*dh*sin(t*26.))
			positions.append(pt)
			uv.append(Vector2(t,j/7.))
			if j==0 and i>0:
				bar(center+positions[i-1],center+pt,.018,tones.cream)
			if i==0 or j==0: continue
			var k := positions.size()-1
			indices.append_array([k-26,k,k-25,k-26,k-1,k])
	for i in positions.size():
		mesh.set_uv(uv[i])
		mesh.add_vertex(positions[i])
	for i in indices:
		mesh.add_index(i)
	mesh.generate_normals()
	primitive(mesh.commit(),center,cloth)
