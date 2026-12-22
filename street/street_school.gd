@tool
extends "res://street/street_west_storefronts.gd"

# The carriageway takes a continuous cut through both existing pavements.
func _school_road() -> void:
	begin_section(self,"XuewenRoad")
	var road := Layout.SCHOOL_ROAD
	var link := Layout.SCHOOL_LINK
	var x := road.get_center().x
	var north := Layout.JIANSHE_WALK_SOUTH
	var south := Layout.SIDEWALK_BACK_EDGE
	span(road.position.x,road.end.x,-.15,.002,road.position.y,road.end.y,wd.road)
	span(link.position.x,road.position.x,-.12,.15,north,south,wd.paving)
	span(road.end.x,link.end.x,-.12,.15,north,south,wd.paving)
	# Return the paving around the two ends of the campus, including the apartment side.
	span(Layout.WEST_SCHOOL_LEFT+.1,link.position.x,-.1,.15,north,-39.98,wd.paving)
	solid(Layout.WEST_SCHOOL_LEFT,Layout.SCHOOL_WING,-40.,-39.7)
	span(link.end.x,-44.8,-.1,.15,north,-28.,wd.paving)
	span(link.end.x,-45.5,-.1,.15,-28.,-18.2,wd.paving)
	var iron := ink("XuewenCastIron",Color("#484842"),9,.3)
	for side: float in [-1.,1.]:
		var edge := x+side*road.size.x*.5
		var strip := edge+side*.097
		emit_curb_run(road.position.y,0.,strip-.097,strip+.097,.004,.159,-side,false,wd.curb,true,true,road.position.y,0.,wd.yellow,paint.dark)
		block(Vector3(edge-side*.13,.005,-25),Vector3(.26,.006,49.7),paint.riser)
		for gz: float in [-5.2,-19.76,-38.52,-47.4]:
			var p := Vector3(edge-side*.164,.012,gz)
			block(p,Vector3(.325,.018,.64),iron)
			for i in 10:
				block(p+Vector3(0,.011,i*.057-.257),Vector3(.264,.009,.022),paint.gasket)
		for i in 4:
			block(Vector3(edge-side*.41,.009,-9.4-i*10.3),Vector3(.076,.009,7.1),wd.white)
	for gz: float in [-12.52,-34.64]:
		var p := Vector3(x+.83,.012,gz)
		_cyl(p,.365,.365,.018,iron,28)
		_cyl(p+Vector3.UP*.011,.314,.314,.012,paint.iron,28)
		for i in range(-4,5):
			block(p+Vector3(0,.021,i*.059),Vector3(.582-.013*i*i,.009,.016),paint.dark)
	for z: float in [-2.72,-47.28]:
		for i in 7:
			block(Vector3(x+(i-3)*.674,.009,z),Vector3(.343,.011,1.86),wd.white)
		var offset := -1.51 if z>-10. else 1.51
		block(Vector3(x+signf(offset)*1.12,.01,z+offset),Vector3(2.12,.012,.156),wd.white)
	for z: float in [-13.12,-25.46,-41.5]:
		var lx := road.position.x-.38
		build_streetlight(Vector3(lx,.15,z),5.45,1.37,paint.silver,paint.bulb,-PI*.5)
		solid(lx-.11,lx+.11,z-.11,z+.11)
	var post := Vector3(road.position.x-.46,.15,-1.29)
	tube(post,post+Vector3.UP*3.22,.068,paint.silver)
	solid(post.x-.06,post.x+.06,post.z-.06,post.z+.06)
	for yaw: float in [0.,PI]:
		var p := post+Vector3.UP*2.86+Vector3.BACK*cos(yaw)*.072
		var facing := Vector3(0,yaw,0)
		beveled_panel(p,Vector3(1.44,.52,.052),.014,wd.white,facing)
		beveled_panel(p+Vector3.BACK*cos(yaw)*.03,Vector3(1.385,.47,.024),.009,wd.fit_blue,facing)
		text_front("学 文 路",p+Vector3(0,.064,.052*cos(yaw)),.214,Color("#ebe9de"),yaw,bold_font)
		text_front("XUEWEN LU",p+Vector3(0,-.133,.052*cos(yaw)),.094,Color("#ebe9de"),yaw,bold_font)
	finish_section()


func _school_yard() -> void:
	begin_section(self,"SchoolSportsGround")
	var east := Layout.WEST_SCHOOL_RIGHT
	var west := Layout.SCHOOL_WING
	var z := Layout.SCHOOL_REAR
	span(west,east,-.1,.15,-40.,z,wd.flagstone)
	var court := ink("SchoolPlaySurface",Color("#487572"),3,.32)
	var key := ink("SchoolPaintedKey",Color("#995c49"),3,.32)
	var blue := ink("SchoolHoop",Color("#31695f"),5,.28)
	var center := Vector3(-66.4,.162,-28.9)
	block(center,Vector3(16.38,.022,15.86),court)
	block(center+Vector3(-4.66,.013,0),Vector3(5.81,.008,4.89),key)
	for side: float in [-1.,1.]:
		block(center+Vector3(0,.02,side*7.43),Vector3(15.16,.01,.067),wd.white)
		block(center+Vector3(side*7.55,.02,0),Vector3(.067,.01,14.86),wd.white)
		block(center+Vector3(-4.66,.02,side*2.445),Vector3(5.81,.01,.057),wd.white)
	block(center+Vector3(-1.76,.02,0),Vector3(.057,.01,4.89),wd.white)
	for hoop in [[-1.76,1.8,PI],[-6.,6.75,1.799]]:
		var last := Vector3.ZERO
		for i in 49:
			var a: float = (i/24.-1.)*hoop[2]
			var pt := center+Vector3(hoop[0]+cos(a)*hoop[1],.02,sin(a)*hoop[1])
			if i>0: bar(last,pt,.056,wd.white)
			last=pt
	var base := center-Vector3.RIGHT*8.46
	rounded_block(base+Vector3.UP*.283,Vector3(1.32,.52,1.15),.05,blue)
	bar(base,base+Vector3.UP*3.02,.215,blue)
	bar(base+Vector3.UP*2.93,base+Vector3(2.06,3.39,0),.183,blue)
	for side: float in [-1.,1.]:
		bar(base+Vector3.UP*2.17,base+Vector3(2.02,3.24,.48*side),.073,blue)
	var board := base+Vector3(2.08,3.47,0)
	block(board,Vector3(.075,1.06,1.81),wd.white)
	for side: float in [-1.,1.]:
		block(board+Vector3(.042,-.094,side*.31),Vector3(.015,.476,.044),blue)
		block(board+Vector3(.042,-.094+side*.222,0),Vector3(.015,.044,.65),blue)
	var ring := board+Vector3(.365,-.42,0)
	bar(ring-Vector3.RIGHT*.33,ring-Vector3.RIGHT*.22,.055,wd.gym_accent)
	for i in 16:
		var a := Vector3(cos(i*TAU/16.),0,sin(i*TAU/16.))
		var b := a.rotated(Vector3.UP,-TAU/16.)
		bar(ring+a*.23,ring+b*.23,.026,wd.gym_accent)
		bar(ring+a*.23,ring+b*.14-Vector3.UP*.36,.009,wd.white)
		bar(ring+b*.23,ring+a*.14-Vector3.UP*.36,.009,wd.white)
	solid(base.x-.66,base.x+.66,base.z-.59,base.z+.59)
	for z0: float in [-38.4,-19.45]:
		planted_strip(Rect2(-76.72,z0-.52,19.85,1.04),.199,.55,true)
		solid(-76.72,-56.87,z0-.52,z0+.52)
	for sz: float in [-33.,-25.]:
		build_slatted_bench(Vector3(-56.71,.15,sz),-PI*.5,paint.wood,paint.iron)
	build_streetlight(Vector3(-56.18,.15,-21.),5.8,1.25,paint.silver,paint.bulb,PI*.5)
	for line in [[Vector2(west,-39.94),Vector2(east,-39.94)],[Vector2(east,-39.94),Vector2(east,z)]]:
		var a: Vector2 = line[0]
		var b: Vector2 = line[1]
		var n := ceili(a.distance_to(b)/2.85)
		for i in n+1:
			var pos := a.lerp(b,float(i)/n)
			block(Vector3(pos.x,1.,pos.y),Vector3(.267,1.79,.267),paint.pillar_stone)
			block(Vector3(pos.x,1.93,pos.y),Vector3(.34,.105,.34),paint.base)
		for i in n*17:
			var pos := a.lerp(b,float(i)/(n*17))
			block(Vector3(pos.x,1.14,pos.y),Vector3(.028,1.39,.028),blue)
		for y: float in [.33,.6,1.66]:
			bar(Vector3(a.x,y,a.y),Vector3(b.x,y,b.y),.38 if y<.4 else .046,paint.base if y<.4 else blue)
		solid(a.x-.15,b.x+.15,a.y-.15,b.y+.15)
	finish_section()


# A continuous, splayed reveal leaves room for curtains and the fluorescent fixtures behind the glass.
func _class_window(t: Transform3D, w: float, h: float, index: int, surface := false) -> void:
	var b := t.basis
	var lit := index%7 in [0,2]
	var depth := .145 if surface else -.036
	var frame := t.translated_local(Vector3(0,0,depth))
	var count := 4 if w>2.6 else 2
	var room := frame.translated_local(Vector3(0,h*.5,-.124 if surface else -.245))
	block(room.origin,Vector3(w,h,.043),wd.lit if lit else wd.shade,b)
	if lit:
		block(room*Vector3(0,h*.385,.037),Vector3(w*.74,.04,.075),wd.cool_glow,b)
	for dir: float in [-1.,1.]:
		var folds := 1+posmod(index*5+int(dir)*2,4)
		for k in folds:
			var offset := w*(.462-.066*k)*dir
			block(room*Vector3(offset,-.082,.046+.018*(k%2)),Vector3(w*.075,h-.205,.028),
				wd.blind if k%2 else wd.fold,b)
	for i in count+1:
		block(frame*Vector3((float(i)/count-.5)*(w-.055),h*.5,0),Vector3(.056,h,.102),paint.frame,b)
	for y: float in [.028,h*.737,h-.028]:
		block(frame*Vector3(0,y,0),Vector3(w,.055,.097),paint.frame,b)
	block(frame*Vector3(0,h*.5,-.039),Vector3(w-.04,h-.04,.012),"GlazedStorefront",b)
	block(frame*Vector3(0,-.038,.012),Vector3(w+.12,.083,.261),paint.cement,b)
	block(frame*Vector3(0,h+.052,.048),Vector3(w+.21,.096,.32),paint.light,b)
	if index%4==1:
		var aw := w/count-.049
		var hinge := frame.translated_local(Vector3((w-aw)*.5-.025,h-.03,0)).rotated_local(Vector3.RIGHT,-.52)
		for side: float in [-1.,1.]:
			block(hinge*Vector3(side*aw*.49,-.207,0),Vector3(.032,.421,.037),paint.aluminum,hinge.basis)
		block(hinge*Vector3(0,-.414,0),Vector3(aw,.04,.038),paint.aluminum,hinge.basis)
		block(hinge*Vector3(0,-.20,0),Vector3(aw,.4,.014),"GlazedStorefront",hinge.basis)


func _school_elevation(t: Transform3D, length: float, bays: int, front := false) -> void:
	var step := length/bays
	var w := step-.98
	var b := t.basis
	var bottom := F1_TOP if front else .15
	if front:
		for i in bays+1:
			var x := i*step
			var half := .49 if i>0 and i<bays else .245
			x = clampf(x,half,length-half)
			block(t*Vector3(x,(bottom+PARAPET_TOP)*.5,-.181),Vector3(half*2,PARAPET_TOP-bottom,.398),paint.tile,b)
	else:
		block(t*Vector3(length*.5,.416,.021),Vector3(length,.54,.12),paint.base,b)
	for level in range(0 if front else -1,3):
		var floor_y := F1_TOP+level*STOREY
		if front:
			block(t*Vector3(length*.5,floor_y+.32,-.19),Vector3(length,.64,.38),paint.tile,b)
			block(t*Vector3(length*.5,floor_y+2.83,-.19),Vector3(length,.58,.38),paint.tile,b)
		if level>=0:
			block(t*Vector3(length*.5,floor_y+.206,.039),Vector3(length,.31,.064),wd.band,b)
			block(t*Vector3(length*.5,floor_y-.012,.056),Vector3(length,.107,.168),paint.cement,b)
		for i in bays:
			if level<0 and length<15.: continue
			if level<0 and bays==5 and i==1:
				var door := t.translated_local(Vector3((i+.5)*step,1.46,.106))
				block(door.origin,Vector3(2.83,2.66,.193),paint.frame,b)
				for side: float in [-1.,1.]:
					block(door*Vector3(side*.665,0,.106),Vector3(1.283,2.51,.028),wd.shade,b)
					block(door*Vector3(side*.675,-.964,.131),Vector3(1.34,.55,.036),wd.park_green,b)
					block(door*Vector3(side*.092,-.185,.179),Vector3(.042,.568,.047),paint.silver,b)
				block(door*Vector3(0,1.512,.384),Vector3(3.42,.178,1.115),paint.cement,b)
				block(door*Vector3(0,1.282,.218),Vector3(1.416,.279,.105),wd.park_green,b)
				text_front("实 训 楼",door*Vector3(0,1.281,.281),.189,Color("#ecdcb0"),PI*.5,bold_font)
				continue
			var frame := t.translated_local(Vector3((i+.5)*step,floor_y+.64,0))
			_class_window(frame,w,1.9,i*2+level*9+bays,not front)
			if level<0:
				for k in 14:
					block(frame*Vector3(w*(k/13.-.5),.94,.273),Vector3(.019,1.87,.02),paint.iron,b)
				for y: float in [.28,1.61]:
					block(frame*Vector3(0,y,.277),Vector3(w,.032,.036),paint.iron,b)
	block(t*Vector3(length*.5,F4_TOP+.295,-.158),Vector3(length,.61,.324),paint.tile,b)
	block(t*Vector3(length*.5,F4_TOP+.39,.021),Vector3(length,.37,.07),wd.band,b)
	block(t*Vector3(length*.5,PARAPET_TOP-.106,-.078),Vector3(length+.14,.212,.58),paint.cement,b)
	# The end wall has full-height downpipes flanking the shop return.
	if length<15. and b.z.x>.99:
		return
	for i in range(1,bays,3):
		var p := t*Vector3(step*i,bottom,.115)
		tube(p,p+Vector3.UP*(PARAPET_TOP-bottom-.21),.104,paint.silver)
		for k in 6:
			block(p+Vector3.UP*(.34+1.79*k),Vector3(.142,.044,.136),paint.iron,b)


func _arc_course(cx: float, cz: float, r: float, height: float, y: float, depth: float, key: String) -> void:
	for i in 32:
		var b := Basis(Vector3.UP,(i+.5)*PI/64.-PI*.5)
		var pos := Vector3(cx,y,cz)+b.z*(r-depth*.5)
		block(pos,Vector3(2.*r*tan(PI/128.)+.006,height,depth),key,b)


func _school_service_fronts() -> void:
	# The bookshop returns around the corner. Reading displays face the side street.
	var east := Layout.WEST_SCHOOL_RIGHT
	var oak := ink("SchoolOakTrim",Color("#79543c"),5,.28)
	var trim := ink("SchoolPowderCoated",Color("#2c4944"),5,.18)
	var board := ink("SchoolDisplayPaper",Color("#ddcfab"),6,.24)
	var paper := ink("BookSideLightbox",Color("#d6c6a3"),6,.19)
	register_storefront_sign(materials[paper],Vector2(9.,22.),.73,0.,Color("#ffcc78"))
	var yaw := PI*.5
	var basis := Basis(Vector3.UP,yaw)
	block(Vector3(east+.057,3.449,-9.067),Vector3(.213,1.165,6.163),oak)
	for y: float in [2.944,4.024]:
		block(Vector3(east+.151,y,-9.074),Vector3(.079,.073,6.157),trim)
	_text3d("启 明 书 店",Vector3(east+.207,3.515,-9.),.452,.052,paper,Vector3(0,yaw,0))
	for i in 3:
		var p := Vector3(east,1.699,-7.175-i*1.875)
		block(p+basis.z*.078,Vector3(1.738,1.968,.168),trim,basis)
		block(p+basis.z*.17,Vector3(1.626,1.852,.022),paper,basis)
		block(p+basis.z*.194,Vector3(1.42,1.657,.02),[wd.band,wd.fit_blue,trim][i],basis)
		text_front(["旧城往事","星空来信","四季草木"][i],p+Vector3(.224,.561,0),.239,Color("#f0e5c5"),yaw,Brush)
		text_front(["乡土文学选","少儿科普展","自然读书会"][i],p+Vector3(.222,-.599,0),.104,Color("#eadcc3"),yaw,bold_font)
		if i==0:
			tube(p+Vector3(.206,.131,-.26),p+Vector3(.213,.131,-.26),.41,board)
			for j in 6:
				var h := .31+.21*sin(j*1.41)
				var house := p+Vector3(.224,-.435+h*.5,(j-2.5)*.186)
				block(house,Vector3(.012,h,.164),trim)
				for k in int(h/.076):
					block(house+Vector3(.009,h*.5-.039-k*.076,0),Vector3(.006,.028,.116),board)
		elif i==1:
			var stars := [Vector2(.51,.237),Vector2(.334,.193),Vector2(.179,.082),Vector2(.025,.121),
				Vector2(-.161,.149),Vector2(-.225,.003),Vector2(-.022,-.062),Vector2(.025,.121)]
			var last := Vector3.ZERO
			for point: Vector2 in stars:
				var current := p+Vector3(.224,point.y,point.x)
				tube(current,current+Vector3.RIGHT*.007,.052,board)
				if last!=Vector3.ZERO: bar(last,current,.009,board)
				last = current
			tube(p+Vector3(.214,-.251,-.359),p+Vector3(.222,-.251,-.359),.264,board)
			bar(p+Vector3(.228,-.32,-.56),p+Vector3(.228,-.182,-.148),.018,wd.fit_yellow)
		else:
			for j in 3:
				var stem := p+Vector3(.217,-.43,.32*(j-1))
				var angle := (j-1)*.37
				var dir := Basis(Vector3.RIGHT,angle)
				bar(stem,stem+dir.y*.667,.014,board)
				for k in 5:
					var sign_x := 1. if k%2 else -1.
					var leaf := Basis(Vector3.RIGHT,angle+sign_x*.81)
					rounded_block(stem+dir.y*(k*.112+.102)+leaf.y*.086,Vector3(.014,.176,.077),.006,board if k%2 else wd.fit_yellow,leaf)
		block(p+Vector3(.248,0,0),Vector3(.012,1.83,1.609),"GlazedStorefront")
	for z: float in [-12.321,-17.41]:
		var base := Vector3(east+.125,.323,z)
		tube(base,base+Vector3.UP*13.435,.11,paint.silver)
		tube(base,base+Vector3(.185,-.084,0),.108,paint.silver)
		for j in 7:
			block(base+Vector3.UP*(.38+j*1.95),Vector3(.167,.047,.134),paint.iron)
	var landing := Vector3(east+.068,1.432,-15.319)
	block(landing,Vector3(.165,2.569,2.26),paint.frame)
	for side: float in [-1.,1.]:
		block(landing+Vector3(.096,0,.532*side),Vector3(.051,2.409,1.039),trim)
		block(landing+Vector3(.13,.29,.534*side),Vector3(.033,.858,.522),paint.glass)
		block(landing+Vector3(.167,-.224,.148*side),Vector3(.074,.274,.041),paint.silver)
		for i in 6:
			block(landing+Vector3(.131,-1.+.051*i,.52*side),Vector3(.041,.031,.672),paint.iron)
	block(landing+Vector3(.21,1.371,0),Vector3(.61,.144,2.665),paint.cement)
	block(landing+Vector3(.11,1.723,0),Vector3(.124,.282,1.24),trim)
	text_front("安全出口",landing+Vector3(.184,1.723,0),.156,Color("#d5daca"),yaw,bold_font)
	_add_night_lamp(landing+Vector3(.31,1.17,0),Color("#ffe3b9"),.82,3.1)
	# Small recessed service boxes on the opposite gable of the residential block.
	var wall := Layout.SCHOOL_LINK.end.x
	block(Vector3(wall-.031,.362,-12.11),Vector3(.083,.426,12.08),paint.base)
	for z: float in [-9.12,-15.68]:
		var p := Vector3(wall-.083,1.519,z)
		for side: float in [-1.,1.]:
			tube(p+Vector3(0,-1.287,side*.306),p+Vector3(0,2.023,side*.306),.041,paint.silver)
			rounded_block(p+Vector3(0,0,side*.318),Vector3(.18,1.04,.619),.018,paint.aluminum)
			for j in 5:
				block(p+Vector3(-.099,-.416+j*.032,side*.318),Vector3(.03,.014,.428),paint.iron)
			block(p+Vector3(-.099,.222,side*.318),Vector3(.025,.16,.31),paint.glass)
		block(p+Vector3(-.05,.584,0),Vector3(.298,.062,1.41),paint.silver)
	block(Vector3(wall-.083,3.358,-12.11),Vector3(.134,.152,12.04),paint.silver)
	var plaque := Vector3(wall-.073,2.557,-6.84)
	block(plaque,Vector3(.092,.82,.669),wd.fit_blue)
	text_front("兴华小区",plaque+Vector3(-.056,.243,0),.107,Color("#e0ded1"),-yaw,bold_font)
	text_front("1",plaque+Vector3(-.056,-.08,0),.38,Color("#e0ded1"),-yaw,bold_font)
	# Roof drains and ventilation equipment above the practical classrooms.
	for i in 3:
		var base := Vector3(-84.62,F4_TOP+.14,-19.45-4.6*i)
		block(base+Vector3.UP*.072,Vector3(2.76,.161,1.63),paint.cement)
		block(base+Vector3.UP*.572,Vector3(2.56,.842,1.47),paint.silver)
		for side: float in [-1.,1.]:
			var p := base+Vector3(.59*side,1.013,0)
			tube(p,p+Vector3.UP*.062,.941,paint.frame)
			for j in range(-5,6):
				block(p+Vector3(0,.066,j*.074),Vector3(.912-j*j*.016,.02,.027),paint.aluminum)
		block(base+Vector3(1.735,.478,0),Vector3(1.05,.526,.555),paint.iron)
	block(Vector3(-82.385,F4_TOP+.625,-23.97),Vector3(.62,.499,13.41),paint.aluminum)
