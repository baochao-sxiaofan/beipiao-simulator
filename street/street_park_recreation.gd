@tool
extends "res://street/street_school.gd"

var garden := {}
var park_ball := SphereMesh.new()
var net_panel := QuadMesh.new()


func _recreation_materials() -> void:
	park_ball.radial_segments = 12
	park_ball.rings = 6
	net_panel.size = Vector2.ONE
	garden = {
		"teal": ink("PlayMarine",Color("#268782"),5,.24),
		"gold": ink("PlayHoney",Color("#e6ac41"),5,.2),
		"coral": ink("PlayCoral",Color("#ce6442"),5,.2),
		"blue": ink("PlayBlue",Color("#407d91"),5,.25),
		"chalk": ink("CourtBoundary",Color("#eee6cc"),0,.21),
		"rubber": ink("EPDMSea",Color("#548b87"),3,.43),
		"sand": ink("EPDMSand",Color("#cd9f5c"),3,.43),
		"terra": ink("EPDMClay",Color("#b7654b"),3,.43),
		"court": ink("BadmintonMat",Color("#3b7664"),3,.31),
		"wire": ink("ParkFence",Color("#32554d"),5,.3),
		"cedar": ink("ParkCedarWood",Color("#995c3e"),5,.24),
		"beam": ink("ParkDarkWood",Color("#694238"),5,.27),
	}
	for key: String in ["CourtNet","CourtFence"]:
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://street/park_net.gdshader")
		mat.set_shader_parameter("tint",Color("#213831"))
		mat.set_shader_parameter("pitch",.078 if key=="CourtFence" else .033)
		mat.set_shader_parameter("diamond",key=="CourtFence")
		materials[key] = mat


func _oval(pos: Vector3, size: Vector3, key: String, angles := Vector3.ZERO) -> void:
	mesh_batch(park_ball,"Oval",pos,key,Basis.from_euler(angles).scaled_local(size))


func _net(pos: Vector3, length: float, height: float, yaw: float, fence: bool) -> void:
	mesh_batch(net_panel,"Woven",pos,"CourtFence" if fence else "CourtNet",
		Basis(Vector3.UP,yaw).scaled_local(Vector3(length,height,1)))


func _fence(a: Vector3, b: Vector3, height: float) -> void:
	var bays := ceili(a.distance_to(b)/2.24)
	var yaw := PI*.5 if is_equal_approx(a.x,b.x) else 0.
	for i in bays+1:
		var p := a.lerp(b,float(i)/bays)
		tube(p,p+Vector3.UP*height,.071,garden.wire)
		tube(p,p+Vector3.UP*.11,.14,paint.iron)
		_oval(p+Vector3.UP*height,Vector3(.087,.084,.087),garden.wire)
	for y: float in [.095,height-.045]:
		tube(a+Vector3.UP*y,b+Vector3.UP*y,.043,garden.wire)
	_net((a+b)*.5+Vector3.UP*(height*.5+.025),a.distance_to(b),height-.15,yaw,true)
	solid(minf(a.x,b.x)-.05,maxf(a.x,b.x)+.05,minf(a.z,b.z)-.05,maxf(a.z,b.z)+.05)


func _badminton() -> void:
	var r := Layout.PARK_COURT
	var c := Vector3(r.get_center().x,.19,r.get_center().y)
	block(c-Vector3.UP*.023,Vector3(r.size.x,.046,r.size.y),garden.terra)
	block(c-Vector3.UP*.004,Vector3(13.44,.014,6.14),garden.court)
	for side: float in [-1.,1.]:
		for x: float in [1.98,5.94,6.70]:
			block(c+Vector3(side*x,.006,0),Vector3(.04,.008,6.1),garden.chalk)
		for z: float in [2.59,3.05]:
			block(c+Vector3(0,.006,side*z),Vector3(13.44,.008,.04),garden.chalk)
		block(c+Vector3(4.34*side,.006,0),Vector3(4.72,.008,.04),garden.chalk)
		var post := c+Vector3(0,0,side*3.08)
		tube(post,post+Vector3.UP*1.56,.068,wd.fit_blue)
		tube(post+Vector3.UP*1.46,post+Vector3.UP*1.57,.073,garden.chalk)
		rounded_block(post+Vector3(0,.079,side*.245),Vector3(.37,.156,.6),.035,wd.fit_blue)
		for x: float in [-.152,.152]:
			var hub := post+Vector3(x,.07,side*.504)
			tube(hub-Vector3.RIGHT*.035,hub+Vector3.RIGHT*.035,.128,tones.rubber)
		var end := c+Vector3(8.2*side,0,0)
		var mid := c+Vector3(0,0,side*4.25)
		_fence(end-Vector3.BACK*4.25,end+Vector3.BACK*4.25,2.9)
		_fence(mid-Vector3.RIGHT*8.2,mid+Vector3.RIGHT*(6.15 if side>0 else 8.2),2.28)
		for z: float in [-3.8,3.8]:
			var foot := end+Vector3(0,0,z)
			tube(foot,foot+Vector3.UP*4.68,.108,paint.iron)
			var led := foot+Vector3(-side*.24,4.6,0)
			var basis := Basis(Vector3.BACK,side*-.56)
			block(led,Vector3(.42,.14,.75),paint.iron,basis)
			for k in 3:
				block(led+basis*Vector3(0,-.075,(k-1)*.235),Vector3(.36,.019,.216),wd.cool_glow,basis)
			_interior_light(led+Vector3(-side*.65,-.32,0),Color("#fff0d5"),2.,10.,Vector2(6.,22.))
	# The two pairs of floodlights share the court's opening hours.
	for side: float in [-1.,1.]:
		_interior_light(c+Vector3(side*4.9,4.3,0),Color("#ffefd3"),2.73,10.2,Vector2(17.,22.))
	# Doubles court, low centre tape, portable weighted net posts.
	for i in 8:
		var z := (i-3.5)*.77
		var y := 1.524+.026*pow(z/3.08,2.)
		_net(c+Vector3(0,y-.38,z),.775,.76,PI*.5,false)
		block(c+Vector3(0,y-.021,z),Vector3(.022,.044,.78),garden.chalk)
		tube(c+Vector3(0,y-.76,z-.39),c+Vector3(0,y-.76,z+.39),.013,garden.wire)
	solid(c.x-.12,c.x+.12,c.z-3.64,c.z+3.64)
	var notice := c+Vector3(5.25,1.52,4.3)
	block(notice,Vector3(1.36,.61,.04),wd.book_green)
	text_front("羽 毛 球 场",notice+Vector3(0,.096,.023),.177,Color("#e8e5cf"))
	text_front("开放时间  06:00 — 22:00",notice+Vector3(0,-.137,.023),.082,Color("#d9e2cc"))


func _slide_edge(t: float) -> Vector3:
	return Vector3(0,lerpf(1.41,.23,smoothstep(.03,.90,t)),.52+t*2.81)


func _play_tower(base: Vector3) -> void:
	for side: float in [-1.,1.]:
		for z: float in [-.595,.595]:
			var post := base+Vector3(side*.595,0,z)
			tube(post,post+Vector3.UP*2.88,.107,garden.teal)
			for y: float in [.08,1.36,2.64]:
				tube(post+Vector3.UP*(y-.057),post+Vector3.UP*(y+.057),.152,garden.gold)
		# Gabled slats, overhanging ridge caps and a lookout window.
		var roof := Basis(Vector3.BACK,-side*.66)
		for i in 10:
			var p := base+Vector3(.452*side,3.076,(i-4.5)*.18)
			rounded_block(p,Vector3(1.17,.112,.187),.033,garden.coral,roof)
		for z: float in [-.91,.91]:
			rounded_block(base+Vector3(.452*side,3.08,z),Vector3(1.213,.164,.1),.032,garden.gold,roof)
		var h := base+Vector3(side*.407,1.43,.59)
		tube(h,h+Vector3.UP*.74,.077,garden.gold)
		tube(h+Vector3.UP*.74,h+Vector3(.19*side,.74,0),.077,garden.gold)
		for i in 17:
			var a := base+_slide_edge(i/17.)
			var b := base+_slide_edge((i+1)/17.)
			var dir := b-a
			var frame := Basis(Vector3.RIGHT,-atan2(dir.y,dir.z))
			if side>0:
				block((a+b)*.5-frame.y*.036,Vector3(.744,.074,dir.length()+.009),garden.gold,frame)
			var rail := Vector3(.374*side,.078,0)
			block((a+b)*.5+rail,Vector3(.077,.196,dir.length()+.044),garden.coral,frame)
			tube(a+rail+Vector3.UP*.093,b+rail+Vector3.UP*.093,.084,garden.coral)
		var end := base+_slide_edge(1.)+Vector3(.37*side,0,0)
		tube(end,end-Vector3.UP*.23,.088,garden.teal)
		# Stair flight goes out to the left, the rope wall on the right.
		var low := base+Vector3(-2.14,.04,side*.43)
		var high := base+Vector3(-.56,1.41,side*.43)
		tube(low,high,.117,garden.teal)
		tube(low+Vector3.UP*.65,high+Vector3.UP*.65,.061,garden.gold)
		for i in 8:
			var p := low.lerp(high,i/8.)
			tube(p,p+Vector3.UP*.65,.043,garden.teal)
		tube(base+Vector3(1.67,.04,side*.48),base+Vector3(.57,1.41,side*.48),.083,garden.teal)
	for i in 7:
		rounded_block(base+Vector3(-2.01+i*.213,.156+i*.177,0),Vector3(.264,.08,.875),.021,garden.blue)
	for i in 7:
		var p := base+Vector3(1.67,.04,0).lerp(Vector3(.57,1.41,0),i/6.)
		tube(p-Vector3.BACK*.48,p+Vector3.BACK*.48,.041,garden.gold)
		if i<5:
			var d := Vector3(0,0,(i-2)*.224)
			tube(base+Vector3(1.67,.04,0)+d,base+Vector3(.57,1.41,0)+d,.032,garden.coral)
	for i in 6:
		rounded_block(base+Vector3((i-2.5)*.174,1.91,-.6),Vector3(.148,.99,.103),.04,garden.blue)
	rounded_block(base+Vector3.UP*1.333,Vector3(1.31,.151,1.31),.04,garden.teal)
	tube(base+Vector3(0,2.96,.59),base+Vector3(0,2.96,.64),.448,garden.blue)
	tube(base+Vector3(0,2.96,.63),base+Vector3(0,2.96,.65),.308,wd.lightbox)
	solid(base.x-2.16,base.x+1.73,base.z-.65,base.z+.65)
	solid(base.x-.43,base.x+.43,base.z+.6,base.z+3.36)


func _swings(p: Vector3) -> void:
	for side: float in [-1.,1.]:
		var head := p+Vector3(1.55*side,2.28,0)
		for z: float in [-.87,.87]:
			var foot := p+Vector3(1.55*side,0,z)
			tube(foot,head,.105,garden.teal)
			tube(foot,foot+Vector3.UP*.12,.185,garden.gold)
		_oval(head,Vector3(.235,.23,.23),garden.gold)
		var seat := p+Vector3(side*.68,.46,0)
		rounded_block(seat,Vector3(.54,.086,.268),.034,garden.coral)
		for x: float in [-.243,.243]:
			var point := seat+Vector3.RIGHT*x
			tube(point,point+Vector3.UP*1.82,.022,paint.iron)
			tube(point,point+Vector3.UP*.56,.041,garden.gold)
			tube(point+Vector3.UP*1.74,point+Vector3.UP*1.83,.068,paint.silver)
		solid(seat.x-.306,seat.x+.306,p.z-.19,p.z+.19)
		solid(head.x-.075,head.x+.075,p.z-.9,p.z+.9)
	tube(p+Vector3(-1.72,2.28,0),p+Vector3(1.72,2.28,0),.132,garden.coral)


func _rocker(p: Vector3, key: String) -> void:
	tube(p,p+Vector3.UP*.05,.4,paint.iron)
	var last := p
	for i in 53:
		var phase := TAU*i/12.
		var point := p+Vector3(.109*cos(phase),.049+i*.0078,.109*sin(phase))
		tube(last,point,.045,garden.blue)
		last = point
	rounded_block(p+Vector3.UP*.474,Vector3(.66,.11,.317),.04,garden.gold)
	for side: float in [-1.,1.]:
		var z := side*.175
		_oval(p+Vector3(0,.42,z),Vector3(.84,.35,.081),key)
		_oval(p+Vector3(.26,.645,z),Vector3(.295,.548,.078),key,Vector3(0,0,-.32))
		_oval(p+Vector3(.418,.81,z),Vector3(.48,.26,.079),key)
		_oval(p+Vector3(.31,.939,z),Vector3(.086,.192,.07),key)
		_oval(p+Vector3(.407,.842,z+side*.041),Vector3(.069,.069,.025),paint.dark)
		_oval(p+Vector3(-.368,.595,z),Vector3(.101,.37,.066),key,Vector3(0,0,.55))
	for h: float in [.27,.728]:
		tube(p+Vector3(.218,h,-.32),p+Vector3(.218,h,.32),.046,paint.iron)
	solid(p.x-.435,p.x+.54,p.z-.26,p.z+.26)


func _children_garden() -> void:
	var r := Layout.PARK_PLAY
	var p := Vector3(r.position.x,.19,r.position.y)
	rounded_block(p+Vector3(r.size.x*.5,-.028,r.size.y*.5),Vector3(r.size.x,.056,r.size.y),.024,garden.rubber)
	for patch: Vector3 in [Vector3(2.72,2.34,2.46),Vector3(2.72,4.75,1.52),Vector3(7.,2.13,1.95),Vector3(6.84,5.39,1.25)]:
		_cyl(p+Vector3(patch.x,.003,patch.y),patch.z,patch.z,.005,garden.sand if patch.x<5. else garden.terra,48)
	for i in 9:
		var angle := float(i)*.29-.33
		_cyl(p+Vector3(2.72+cos(angle)*2.67,.009,2.34+sin(angle)*2.67),.128,.128,.006,garden.chalk)
	_play_tower(p+Vector3(2.72,.01,2.30))
	_swings(p+Vector3(7.,.01,2.13))
	_rocker(p+Vector3(6.23,.01,5.55),garden.teal)
	_rocker(p+Vector3(7.65,.01,5.15),garden.coral)
	var notice := p+Vector3(.56,1.035,6.49)
	for dx: float in [-.37,.37]:
		tube(notice+Vector3(dx,-1.04,0),notice+Vector3(dx,.25,0),.045,garden.wire)
	rounded_block(notice,Vector3(1.01,.595,.071),.028,garden.wire)
	text_front("儿 童 乐 园",notice+Vector3(0,.122,.038),.128,Color("#f3d898"))
	text_front("请家长陪同看护\n排队游玩　注意安全",notice+Vector3(0,-.096,.038),.073,Color("#f7edd5"))
	solid(notice.x-.51,notice.x+.51,notice.z-.069,notice.z+.069)
	# Low pickets leave the whole approach open to the main walk.
	for side: float in [.1,r.size.x-.1]:
		var a := p+Vector3(side,0,0)
		for i in 30:
			rounded_block(a+Vector3(0,.38,i*.209),Vector3(.084,.78,.15),.038,garden.cedar if i%5 else garden.gold)
		for y: float in [.18,.6]:
			block(a+Vector3(0,y,3.03),Vector3(.108,.056,6.13),garden.beam)
		solid(a.x-.07,a.x+.07,a.z,a.z+6.1)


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
	for side: float in [-1.,1.]:
		var arm := sw+Vector3(.736*side,0,0)
		tube(arm,arm+Vector3.UP*1.42,.117,wd.fit_blue)
		tube(arm,arm+Vector3.UP*.085,.273,wd.fit_yellow)
		_oval(arm+Vector3.UP*1.42,Vector3(.149,.137,.15),wd.fit_yellow)
		var pivot := arm+Vector3.UP*1.036
		tube(pivot,pivot-Vector3.RIGHT*.192*side,.134,wd.fit_yellow)
		var pedal := sw+Vector3(.342*side,.243,side*.185)
		tube(pivot-Vector3.RIGHT*.173*side,pedal,.071,wd.fit_yellow)
		rounded_block(pedal,Vector3(.285,.083,.476),.039,wd.fit_blue)
		for i in 7:
			block(pedal+Vector3(0,.044,i*.053-.159),Vector3(.217,.014,.018),tones.rubber)
		var hand := arm+Vector3(0,1.31,-.362)
		tube(hand,arm+Vector3.UP*1.37,.061,wd.fit_yellow)
	tube(sw+Vector3(-.74,1.31,-.362),sw+Vector3(.74,1.31,-.362),.056,wd.fit_yellow)
	solid(sw.x-.85,sw.x+.85,sw.z-.51,sw.z+.51)

	var wt := center + Vector3(0.0, 0.02, 0.10)
	tube(wt,wt+Vector3.UP*1.28,.119,wd.fit_blue)
	tube(wt,wt+Vector3.UP*.12,.26,wd.fit_yellow)
	for a_idx in range(3):
		var ang := float(a_idx) * TAU / 3.0
		var dir := Vector3(cos(ang), 0, sin(ang))
		bar(wt + Vector3(0, 1.15, 0), wt + Vector3(0, 1.15, 0) + dir * 0.58, 0.03, wd.fit_yellow)
		tube(wt+Vector3.UP*.042,wt+Vector3.UP*.042+dir*.56,.08,wd.fit_blue)
		tube(wt+dir*.56,wt+dir*.56+Vector3.UP*.099,.245,wd.fit_blue)
		tube(wt+Vector3.UP*1.15+dir*.58,wt+Vector3.UP*1.35+dir*.58,.046,wd.fit_blue)
		var disc := CylinderMesh.new()
		disc.top_radius = 0.24
		disc.bottom_radius = 0.24
		disc.height = 0.05
		disc.radial_segments = 14
		primitive(disc, wt + Vector3(0, 0.08, 0) + dir * 0.56, wd.fit_yellow)
	solid(wt.x - 0.80, wt.x + 0.80, wt.z - 0.80, wt.z + 0.80)

	var tc := center + Vector3(2.3, 0.02, 0.10)
	tube(tc,tc+Vector3.UP*1.42,.106,wd.fit_blue)
	tube(tc,tc+Vector3.UP*.098,.26,wd.fit_yellow)
	for sx: float in [-.34,.34]:
		var hub := tc+Vector3(sx,1.24,.16)
		tube(tc+Vector3.UP*1.37,hub,.074,wd.fit_blue)
		tube(hub,hub+Vector3.BACK*.07,.11,wd.fit_yellow)
		for i in 24:
			var a := TAU*i/24.
			var b := TAU*(i+1)/24.
			var start := hub+Vector3(cos(a)*.285,sin(a)*.285,.031)
			tube(start,hub+Vector3(cos(b)*.285,sin(b)*.285,.031),.047,wd.fit_yellow)
			if i%6==0:
				tube(start,hub+Vector3.BACK*.031,.034,wd.fit_yellow)
			if i==3:
				tube(start,start+Vector3.BACK*.143,.043,wd.fit_blue)
	solid(tc.x - 0.65, tc.x + 0.65, tc.z - 0.35, tc.z + 0.35)

	var hb := center + Vector3(4.0, 0.02, 0.10)
	tube(hb + Vector3(-0.75, 0, 0), hb + Vector3(-0.75, 2.15, 0), 0.084, wd.fit_blue)
	tube(hb + Vector3(0.75, 0, 0), hb + Vector3(0.75, 2.15, 0), 0.084, wd.fit_blue)
	tube(hb + Vector3(-0.75, 2.12, 0), hb + Vector3(0.75, 2.12, 0), 0.032, paint.silver)
	solid(hb.x - 0.85, hb.x + 0.85, hb.z - 0.20, hb.z + 0.20)
