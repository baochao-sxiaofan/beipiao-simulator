@tool
extends "res://street/street_park_river.gd"

const BRIDGE_HALF := 3.15
const BROOK_START := 25.
const BROOK_END := 38.65
const CREEK_LEFT := -64.75
const CREEK_RIGHT := -58.75

func park_ground_height(at: Vector2) -> float:
	if not Layout.RIVERSIDE_PARK.has_point(at):
		return -1.
	if Layout.PARK_DECK.has_point(at):
		return .185
	if at.y<Layout.RIVER_SOUTH_EDGE and at.y>Layout.RIVER_NORTH_EDGE and at.x>Layout.PARK_EAST_BRIDGE.x and at.x<Layout.PARK_EAST_BRIDGE.y:
		return _river_deck_y(at.y)
	if absf(at.y-Layout.PARK_RUN_Z)<.83:
		return .164
	if Layout.PARK_LAWN.has_point(at):
		return .18
	var d := (at-Layout.PARK_BRIDGE).abs()
	if d.x<=BRIDGE_HALF and d.y<1.18:
		return _deck_y(at.x-Layout.PARK_BRIDGE.x)
	var delta := (at-Layout.PARK_PAVILION).abs()
	if maxf(delta.x,delta.y)<2.65:
		return .47 if maxf(delta.x,delta.y)<2.35 else .31
	if Layout.PARK_COURT.has_point(at):
		return .196
	if Layout.PARK_PLAY.has_point(at):
		return .196
	if Layout.PARK_FIT.has_point(at) or Layout.PARK_TABLE.has_point(at):
		return .19
	if at.distance_squared_to(Layout.PARK_PLAZA)<=4.02*4.02:
		return .185
	return .15


func _riverside_pocket_park() -> void:
	_recreation_materials()
	garden.paver = ink("GardenPaver",Color("#aaa192"),2,.28)
	garden.trim = ink("PlazaBorder",Color("#776e61"),10,.28)
	garden.reed = ink("WaterReed",Color("#6a813e"),12,.29)
	garden.lily = ink("WaterLily",Color("#60854b"),12,.25)
	garden.bronze = ink("Bronze",Color("#ab8852"),9,.31)
	garden.light = ink("FrostedPathLamp",Color("#f3dca9"),5,.12)
	register_night_glow(garden.light,0.,1.19)
	# These are garden lights. Keep their pools visible from the two banks.
	var first_light := night_lamps.size()
	var first_section := get_child_count()
	var water := ShaderMaterial.new()
	water.shader = preload("res://street/park_water.gdshader")
	water.set_shader_parameter("grain",Textures.detail_for_finish(0))
	materials["Brook"] = water
	begin_section(self,"RiversidePocketPark")
	_park_ground()
	_garden_bridge()
	_park_front()
	finish_section()
	_north_garden()
	begin_section(self,"WestSportsGarden")
	_badminton()
	_meadow()
	_park_bulletin_board(Vector3(-75.85,.15,39.96))
	finish_section()
	begin_section(self,"PlayGarden")
	_children_garden()
	_add_night_lamp(Vector3(-55.37,2.65,30.44),Color("#ffda95"),1.25,6.52)
	_concrete_ping_pong_table(Vector3(-46.9,.175,37.))
	_park_stone_table(Vector3(-54.45,.15,37.))
	finish_section()
	begin_section(self,"ListeningPavilion")
	var center := Vector3(Layout.PARK_PAVILION.x,.15,Layout.PARK_PAVILION.y)
	camera_covers[section] = AABB(center+Vector3(-3.14,2.11,-3.14),Vector3(6.28,3.12,6.28))
	_park_pavilion(center)
	finish_section()
	begin_section(self,"ParkPlanting")
	_plant_park()
	finish_section()
	# Keep park fixtures within the local light limit of the Compatibility renderer.
	for i in range(first_section,get_child_count()):
		get_child(i).set_meta("local_lighting",true)
	for i in range(first_light,night_lamps.size()):
		night_lamps[i].light.distance_fade_begin = 29.
		night_lamps[i].light.distance_fade_length = 18.


# Pair each bank sample with its neighbours for the paving, water, rocks and collision.
func _banks(z: float) -> Vector2:
	var dz := z-Layout.PARK_BRIDGE.y
	var x := Layout.PARK_BRIDGE.x+.65*sin(.83*dz)+.19*sin(1.46*dz)
	var end := minf(z-BROOK_START,BROOK_END-z)
	var half := (1.45-.27*cos(1.31*dz)+.18*sin(dz*.58))*sqrt(smoothstep(0.,1.45,end))
	return Vector2(x-half,x+half)


func _ribbon(strip: SurfaceTool, a: Vector2, b: Vector2, z: float, next_z: float, y: float) -> void:
	for st: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		var pair := a if st.y==0. else b
		strip.set_normal(Vector3.UP)
		strip.set_uv(st)
		strip.add_vertex(Vector3(pair[int(st.x)],y,lerpf(z,next_z,st.y)))


func _park_ground() -> void:
	var r := Layout.PARK_SOUTH
	span(r.position.x,CREEK_LEFT,-.07,.15,r.position.y,r.end.y,garden.paver)
	span(CREEK_RIGHT,r.end.x,-.07,.15,r.position.y,r.end.y,garden.paver)
	span(CREEK_LEFT,CREEK_RIGHT,-.07,.15,r.position.y,BROOK_START,garden.paver)
	span(CREEK_LEFT,CREEK_RIGHT,-.07,.15,BROOK_END,r.end.y,garden.paver)
	var stream := SurfaceTool.new()
	var bank := SurfaceTool.new()
	stream.begin(Mesh.PRIMITIVE_TRIANGLES)
	bank.begin(Mesh.PRIMITIVE_TRIANGLES)
	const dz := (BROOK_END-BROOK_START)/76.
	for i in 76:
		var z := BROOK_START+i*dz
		var z1 := z+dz
		var a := _banks(z)
		var b := _banks(z1)
		_ribbon(stream,a,b,z,z1,-.026)
		_ribbon(bank,Vector2(CREEK_LEFT,a.x),Vector2(CREEK_LEFT,b.x),z,z1,.15)
		_ribbon(bank,Vector2(a.y,CREEK_RIGHT),Vector2(b.y,CREEK_RIGHT),z,z1,.15)
		if absf((z+z1)*.5-Layout.PARK_BRIDGE.y)<1.13:
			continue
		solid(minf(a.x,b.x)-.27,maxf(a.y,b.y)+.27,z,z1)
		for side in 2:
			var dir := 2.*side-1.
			var p := Vector3(a[side],.066,z)
			var angle := random.randf_range(-.33,.33)
			_oval(p,Vector3(random.randf_range(.52,.88),random.randf_range(.38,.65),.63),
				[wd.boulder,wd.pebble_a,wd.pebble_b][i%3],Vector3(angle,angle*3.,-angle))
			if i%3==side:
				_bank_reeds(p+Vector3(dir*.21,.086,0))
				if absf(z-Layout.PARK_BRIDGE.y)>1.56:
					_plant_clump(p+Vector3(dir*.407,.082,0),random.randf_range(.73,1.11),i%3)
			if (i+side*4)%9==0 and a.y-a.x>1.65:
				_lilies(p-Vector3(dir*.62,.077,0))
	primitive(bank.commit(),Vector3.ZERO,garden.paver)
	primitive(stream.commit(),Vector3.ZERO,"Brook")
	var plaza := Vector3(Layout.PARK_PLAZA.x,.162,Layout.PARK_PLAZA.y)
	_cyl(plaza,4.02,4.02,.046,garden.trim,96)
	_cyl(plaza+Vector3.UP*.014,3.78,3.78,.022,wd.flagstone,96)
	for ring: float in [1.04,1.18,3.43,3.62,3.87]:
		for i in 72:
			var phi := TAU*i/72.
			var axis := Vector3(sin(phi),0,cos(phi))
			block(plaza+axis*ring+Vector3.UP*.026,Vector3(.088*ring,.007,.058 if ring<3.8 else .095),
				garden.bronze if ring==1.18 or ring>3.8 else garden.trim,Basis(Vector3.UP,phi))
	for i in 24:
		var phi := TAU*i/24.
		var axis := Vector3(sin(phi),0,cos(phi))
		block(plaza+axis*2.3+Vector3.UP*.026,Vector3(.018,.006,2.25),garden.trim,Basis(Vector3.UP,phi))
		if i%3==0:
			_oval(plaza+axis*.51+Vector3.UP*.029,Vector3(.268,.011,.89),garden.bronze,Vector3(0,phi,0))
	for z: float in [24.98,39.06]:
		for x: Vector2 in [Vector2(-89.,-72.),Vector2(-58.7,-40.6)]:
			span(x.x,x.y,.149,.155,z-.075,z+.075,garden.trim)
	for z: float in [32.45,34.55]:
		span(-58.58,-40.5,.149,.155,z-.075,z+.075,garden.trim)


func _bank_reeds(at: Vector3) -> void:
	for j in 11:
		var v := Vector3(random.randf_range(-.22,.22),0,random.randf_range(-.21,.21))
		var h := random.randf_range(.27,.71)
		var tip := at+v*1.5+Vector3.UP*h
		var stem := tip-at
		_oval(at+stem*.5,Vector3(.041,h*1.19,.072),garden.reed if j%2 else wd.hedge,
			Vector3(atan2(stem.z,h),0,-atan2(stem.x,h)))
		if j==1:
			tube(at,tip+Vector3.UP*.18,.013,garden.reed)
			tube(tip+Vector3.UP*.08,tip+Vector3.UP*.21,.039,garden.beam)


func _lilies(at: Vector3) -> void:
	for i in 5:
		var p := at+Vector3(cos(i*2.4),.003*i,sin(i*2.4))*.13*sqrt(i)
		_oval(p,Vector3(.21,.025,.175),garden.lily if i%2 else wd.hedge,Vector3(0,i,.043))
	for i in 8:
		var dir := Vector3(sin(i*.785),0,cos(i*.785))
		_oval(at+dir*.038+Vector3.UP*.058,Vector3(.053,.044,.115),wd.flower_pink,Vector3(-.57,i*.785,0))
	_oval(at+Vector3.UP*.08,Vector3(.068,.056,.068),garden.gold)


func _deck_y(dx: float) -> float:
	# The western end lands on the raised stone plaza.
	var t := dx/BRIDGE_HALF
	return .543-(.358 if t<0. else .393)*t*t


func _garden_bridge() -> void:
	var x := Layout.PARK_BRIDGE.x
	var z := Layout.PARK_BRIDGE.y
	for i in 42:
		var dx := -BRIDGE_HALF+(i+.5)*.15
		var tilt := atan((_deck_y(dx+.075)-_deck_y(dx-.075))/.15)
		var frame := Basis(Vector3.BACK,tilt)
		var p := Vector3(x+dx,_deck_y(dx),z)
		block(p-frame.y*.051,Vector3(.144/cos(tilt),.102,2.31),garden.cedar if i%5 else paint.wood,frame)
		for side: float in [-1.,1.]:
			var rib := p+Vector3.BACK*side*1.01
			block(rib-frame.y*.198,Vector3(.16,.204,.184),garden.beam,frame)
			tube(rib-Vector3.UP*.01,rib+Vector3.UP*.005,.036,paint.iron)
	for side: float in [-1.,1.]:
		var edge := z+side*1.067
		solid(x-BRIDGE_HALF,x+BRIDGE_HALF,edge-.086,edge+.086)
		for i in 7:
			var dx := (i-3)*1.05
			var p := Vector3(x+dx,_deck_y(dx),edge)
			block(p+Vector3.UP*.457,Vector3(.128,1.254,.128),garden.beam)
			block(p+Vector3.UP*1.09,Vector3(.174,.059,.174),garden.bronze)
			block(p+Vector3.UP*.08,Vector3(.151,.164,.151),paint.iron)
			if i%2==0:
				block(p+Vector3.UP*1.18,Vector3(.136,.145,.136),garden.light)
				block(p+Vector3.UP*1.268,Vector3(.21,.044,.21),garden.beam)
			if i==6:
				continue
			var delta := Vector3(1.05,_deck_y(dx+1.05)-p.y,0)
			for h: float in [.16,.71,.98]:
				bar(p+Vector3.UP*h,p+Vector3.UP*h+delta,.094 if h>.8 else .065,garden.cedar)
			for sign_x: float in [-1.,1.]:
				bar(p+delta*(.5+.435*sign_x)+Vector3.UP*.16,p+delta*(.5-.435*sign_x)+Vector3.UP*.71,.042,garden.beam)
	for sign_x: float in [-1.,1.]:
		_add_night_lamp(Vector3(x+sign_x*2.14,1.39,z),Color("#ffd393"),.86,4.25)
		block(Vector3(x+sign_x*2.71,.062,z),Vector3(.41,.28,2.18),wd.park_stone)


func _park_front() -> void:
	_park_carved_boulder(Vector3(-70.4,.15,38.42))
	_river_chief_sign(Vector3(-65.48,.15,23.56))
	_street_trash_bin(Vector3(-72.83,.15,37.6))
	_street_trash_bin(Vector3(-42.1,.15,36.1))
	_street_trash_bin(Vector3(-77.,.15,23.69))
	for spot: Vector3 in [Vector3(-83.5,23.6,0),Vector3(-74.5,23.6,0),Vector3(-67.,23.6,0),
			Vector3(-50.6,23.6,0),Vector3(-43.98,23.6,0),Vector3(-55.9,34.92,PI),
			Vector3(-52.8,34.92,PI),Vector3(-74.,37.12,PI*.5),Vector3(-41.31,29.6,-PI*.5)]:
		_park_bench(Vector3(spot.x,.15,spot.y),spot.z)
	for loc: Vector2 in [Vector2(-72.24,25.42),Vector2(-64.86,28.),Vector2(-64.35,38.24),
			Vector2(-88.25,38.09),Vector2(-75.24,35.57),Vector2(-58.48,24.73),
			Vector2(-49.21,32.),Vector2(-41.34,38.34),Vector2(-57.34,38.61)]:
		var p := Vector3(loc.x,.15,loc.y)
		tube(p,p+Vector3.UP*3.16,.093,garden.wire)
		_cyl(p+Vector3.UP*.24,.062,.126,.48,garden.wire)
		for h: float in [.09,.486,2.97]:
			tube(p+Vector3.UP*h,p+Vector3.UP*(h+.045),.155,garden.bronze)
		_cyl(p+Vector3.UP*3.325,.217,.146,.45,garden.light)
		_cyl(p+Vector3.UP*3.619,.047,.343,.156,garden.wire)
		for i in 4:
			var angle := PI*.5*i
			var dir := Vector3(cos(angle),0,sin(angle))
			tube(p+dir*.149+Vector3.UP*3.1,p+dir*.218+Vector3.UP*3.55,.024,garden.wire)
		_add_night_lamp(p+Vector3.UP*3.07,Color("#ffda9b"),2.17,9.3)
		solid(loc.x-.12,loc.x+.12,loc.y-.12,loc.y+.12)
	var post := Vector3(-68.48,.15,36.43)
	tube(post,post+Vector3.UP*2.55,.098,garden.beam)
	for i in 3:
		var tab := post+Vector3(0,2.29-.318*i,.078)
		rounded_block(tab,Vector3(1.73,.296,.066),.026,garden.wire if i!=2 else garden.beam)
		text_front(["←  羽毛球场   健身区","儿童乐园   听风亭  →","↑  兴华河   商贸街"][i],tab+Vector3.BACK*.036,.144,Color("#f6e9ce"))
	solid(post.x-.12,post.x+.12,post.z-.12,post.z+.12)
	_add_night_lamp(Vector3(-70.5,.71,39.55),Color("#ffdb9c"),1.03,3.48)
	for x: float in [-89.85,-60.7,-43.23]:
		var p := Vector3(x,.15,40.58)
		build_streetlight(p,5.85,1.28,paint.iron,paint.bulb,PI)
		solid(x-.1,x+.1,p.z-.1,p.z+.1)


func _plant_park() -> void:
	for bed: Rect2 in [Rect2(-88.9,39.96,10.2,.64),Rect2(-73.51,37.98,4.7,.86),
			Rect2(-64.,40.06,12.2,.54),Rect2(-49.83,40.06,6.93,.54),
			Rect2(-88.75,24.61,14.45,.62),Rect2(-58.5,24.76,9.17,.57),
			Rect2(-47.43,24.66,1.12,.77),Rect2(-44.26,24.6,3.,.83),Rect2(-88.85,35.28,1.49,3.28),
			Rect2(-58.39,35.93,1.42,2.8),Rect2(-42.98,37.,2.05,1.76),
			Rect2(-68.44,25.48,3.32,1.19),Rect2(-72.26,35.42,2.24,.88)]:
		var outer := bed.grow(.099)
		rounded_span(outer.position.x,outer.end.x,.129,.283,outer.position.y,outer.end.y,.04,wd.curb)
		planted_strip(bed,.299,.43,true)
		solid(outer.position.x,outer.end.x,outer.position.y,outer.end.y)
	var foliage := {}
	var leaves: Array[String] = []
	for i in 4:
		var leaf := foliage_card_material("WdParkLeaf%d"%i,Color(["#36563c","#58733d","#708243","#4d6338"][i]))
		materials[leaf].set_shader_parameter("close_canopy",true)
		leaves.append(leaf)
		foliage[leaf] = []
	for p: Vector3 in [Vector3(-88.,5.5,24.86),Vector3(-84.58,6.1,38.56),Vector3(-77.8,5.4,36.71),
			Vector3(-88.17,5.77,9.67),Vector3(-76.4,5.67,9.66),Vector3(-66.3,5.51,9.57),
			Vector3(-54.39,6.5,9.58),Vector3(-45.97,6.33,13.54),Vector3(-73.63,5.35,14.09),Vector3(-81.26,6.6,24.85),Vector3(-74.64,5.9,24.94),
			Vector3(-88.23,6.3,36.21),Vector3(-79.84,5.5,40.18),Vector3(-72.,5.9,38.31),
			Vector3(-66.98,6.1,25.94),Vector3(-59.63,5.8,28.56),Vector3(-64.33,5.3,36.82),
			Vector3(-53.59,6.14,25.06),Vector3(-42.14,5.6,24.96),Vector3(-42.,6.2,37.79),
			Vector3(-57.64,6.,37.63),Vector3(-52.72,5.48,40.42)]:
		build_organic_tree(Vector2(p.x,p.z),p.y,leaves,foliage,wd.trunk,random,.149)
		for j in 4:
			var d := Vector3(cos(j*1.57+p.x),0,sin(j*1.57+p.x))
			var a := Vector3(p.x,p.y*.55,p.z)
			var b := a+d*1.14+Vector3.UP*(p.y*.138)
			tube(a,b,.081,wd.trunk)
			for k in 2:
				var tip := b+d*.45+Vector3.UP*.54+d.cross(Vector3.UP)*(.48-k*.96)
				tube(b,tip,.047,wd.trunk)
				foliage[leaves[(j+k)%4]].append(Transform3D(Basis(Vector3.UP,p.z+k+j).scaled_local(Vector3.ONE*1.42),tip))
	var spray := build_leaf_spray_mesh(4192)
	for key: String in leaves:
		for xf: Transform3D in foliage[key]:
			mesh_batch(spray,"Canopy",xf.origin,key,xf.basis.scaled(Vector3(1.62,1.28,1.62)))
	for spot: Vector2 in [Vector2(-64.,26.92),Vector2(-64.13,28.64),Vector2(-59.66,29.54),
			Vector2(-59.89,26.4),Vector2(-62.99,37.6),Vector2(-63.43,36.55),
			Vector2(-59.65,36.4),Vector2(-60.56,38.41),Vector2(-72.52,38.37),
			Vector2(-68.89,38.48),Vector2(-66.,26.2),Vector2(-57.61,37.08),Vector2(-41.9,37.32)]:
		var p := Vector3(spot.x,.16,spot.y)
		_plant_clump(p,1.34,3 if spot.y>31 else 1)
		for i in 8:
			_oval(p+Vector3(sin(i*2.4)*.32,.53+.05*cos(i),cos(i*2.4)*.32),Vector3(.13,.093,.118),
				wd.flower_pink if spot.y>31 else wd.flower_gold)
		solid(p.x-.39,p.x+.39,p.z-.36,p.z+.36)


func _street_trash_bin(at: Vector3) -> void:
	build_corner_trash_bin(at, 0.0, wd.fit_blue, wd.park_green, paint.dark, paint.silver)


func _park_carved_boulder(at: Vector3) -> void:
	span(at.x - 1.38, at.x + 1.38, at.y, at.y + 0.22, at.z - 0.68, at.z + 0.68, wd.park_stone)
	primitive(MeshKit.sculpted_boulder_mesh(2.45, 1.56, 0.88), at + Vector3(0.0, 0.21, 0.0), wd.boulder)
	text_front("兴华河滨公园", at + Vector3(0.0, 0.96, 0.44), 0.347, Color("#872119"), 0.0,Brush)
	solid(at.x - 1.35, at.x + 1.35, at.z - 0.65, at.z + 0.65)


func _park_bulletin_board(at: Vector3) -> void:
	for sx: float in [-1.85, 1.85]:
		bar(at + Vector3(sx, 0, 0), at + Vector3(sx, 2.38, 0), 0.055, wd.park_green)
	block(at + Vector3(0, 1.50, 0), Vector3(3.62, 1.34, 0.14), wd.park_green)
	block(at + Vector3(0, 1.48, 0.08), Vector3(3.40, 1.12, 0.02), paint.light)
	block(at + Vector3(0, 2.08, 0.085), Vector3(3.40, 0.22, 0.025), wd.flower_red)
	text_front("兴 华 社 区 文 明 宣 传 栏", at + Vector3(0, 2.08, 0.105), 0.14, Color("#f7ebd4"))
	for pi in range(3):
		var px := -1.10 + float(pi) * 1.10
		var pt: String = ["文明市民公约\n爱护公共设施\n保持河道清洁", "全民健身提示\n合理使用器材\n注意安全锻炼", "社区便民通知\n每周三义诊\n垃圾分类投放"][pi]
		block(at + Vector3(px, 1.42, 0.095), Vector3(0.96, 0.86, 0.01), wd.white)
		text_front(pt, at + Vector3(px, 1.44, 0.108), 0.085, Color("#3a3d3b"))
	block(at + Vector3(0, 2.38, 0.04), Vector3(4.15, 0.10, 0.82), wd.park_green, Basis(Vector3.RIGHT, 0.12))
	# Reverse faces the woodland walk.
	block(at+Vector3(0,1.48,-.079),Vector3(3.36,1.08,.027),wd.white)
	text_front("兴华河滨公园   /   游园须知",at+Vector3(0,1.84,-.10),.165,Color("#385140"),PI)
	text_front("文明健身　请勿外放音乐　　儿童游玩须有家长陪同\n临水区域请勿翻越护栏　　请照看好随身物品",at+Vector3(0,1.4,-.10),.102,Color("#524838"),PI)
	solid(at.x - 1.95, at.x + 1.95, at.z - 0.20, at.z + 0.20)


func _river_chief_sign(at: Vector3) -> void:
	for sx: float in [-0.52, 0.52]:
		bar(at + Vector3(sx, 0, 0), at + Vector3(sx, 1.82, 0), 0.032, paint.silver)
	block(at + Vector3(0, 1.38, 0), Vector3(1.18, 0.88, 0.06), wd.fit_blue)
	block(at + Vector3(0, 1.32, 0.038), Vector3(1.06, 0.66, 0.015), paint.light)
	text_front("河 长 制 公 示 牌", at + Vector3(0, 1.72, 0.042), 0.095, Color("#f2eee4"))
	text_front("兴华河段\n河长：王建国\n爱护河道 严禁排污", at + Vector3(0, 1.34, 0.052), 0.075, Color("#2c3f52"))
	solid(at.x - 0.62, at.x + 0.62, at.z - 0.12, at.z + 0.12)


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
	_net(at+Vector3(0,.91,0),1.56,.15,PI*.5,false)
	tube(at+Vector3(0,.98,-.78),at+Vector3(0,.98,.78),.013,garden.chalk)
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
	var plaque_z := at.z + col_r + 0.14
	block(Vector3(at.x, at.y + 2.86, plaque_z), Vector3(1.18, 0.44, 0.06), wd.pavilion_wood)
	text_front("听 风 亭", Vector3(at.x, at.y + 2.86, plaque_z + 0.04), 0.22, Color("#e8cf97"))
	bar(Vector3(at.x, at.y + 3.30, at.z), Vector3(at.x, at.y + 2.82, at.z), 0.018, paint.iron)
	var lant := CylinderMesh.new()
	lant.top_radius = 0.16
	lant.bottom_radius = 0.14
	lant.height = 0.34
	lant.radial_segments = 10
	var silk := storefront_sign_material("ParkLanternSilk",wd.lantern,Vector2(0.,24.),1.13)
	primitive(lant, Vector3(at.x, at.y + 2.66, at.z), silk)
	_add_night_lamp(Vector3(at.x, at.y + 2.55, at.z), Color("#ffd082"), 1.45, 7.6)
	primitive(MeshKit.pavilion_curved_roof_mesh(3.15, 1.56, 0.28), Vector3(at.x, at.y + 3.26, at.z), wd.pavilion_tile)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var ridge_top := Vector3(at.x, at.y + 4.80, at.z)
			var corner_tip := Vector3(at.x + sx * 3.12, at.y + 3.54, at.z + sz * 3.12)
			var last := ridge_top
			for i in range(1,13):
				var t := i/12.
				var point := ridge_top.lerp(corner_tip,t)
				point.y = ridge_top.y+.05-1.225*pow(t,1.52)
				tube(last,point,.138,wd.pavilion_tile)
				last = point
			var bracket := at+Vector3(sx*col_r,2.76,sz*col_r)
			for i in 4:
				block(bracket+Vector3.UP*i*.102,Vector3(.34+i*.127,.096,.34+i*.127),garden.cedar)
	for side in 4:
		var frame := Basis(Vector3.UP,PI*.5*side)
		for i in range(-15,16):
			var u := i/16.
			var edge := at+frame*Vector3(3.15*u,3.248+.335*pow(absf(u),2.4),3.15)
			var last := at+Vector3.UP*4.818
			for k in range(1,9):
				var t := k/8.
				var pt := at.lerp(edge,t)
				pt.y = at.y+4.825-(1.56-.335*pow(absf(u),2.4))*pow(t,1.52)
				tube(last,pt,.065,wd.pavilion_tile)
				last = pt
			tube(edge-frame.z*.22,edge+frame.z*.026,.112,wd.pavilion_tile)
			tube(edge+frame.z*.024,edge+frame.z*.038,.075,paint.riser)
	var finial := CylinderMesh.new()
	finial.top_radius = 0.035
	finial.bottom_radius = 0.13
	finial.height = 0.52
	finial.radial_segments = 12
	primitive(finial, Vector3(at.x, at.y + 5.02, at.z), wd.pavilion_wood)


func _park_stone_table(at: Vector3) -> void:
	var top := CylinderMesh.new()
	top.top_radius = 0.62
	top.bottom_radius = 0.62
	top.height = 0.09
	top.radial_segments = 18
	primitive(top, at + Vector3(0, 0.74, 0), wd.park_stone)
	block(at + Vector3(0, 0.79, 0), Vector3(0.64, 0.008, 0.68), wd.curb)
	for i in 10:
		block(at+Vector3(0,.796,(i-4.5)*.068),Vector3(.55,.004,.004),paint.dark)
		if i<9:
			for side: float in [-1.,1.]:
				block(at+Vector3((i-4)*.068,.796,.17*side),Vector3(.004,.004,.275),paint.dark)
			if i%2==0:
				var p := at+Vector3((i-4)*.068,.798,.238)
				tube(p,p+Vector3.UP*.023,.054,garden.beam)
				tube(p-Vector3.BACK*.476,p-Vector3.BACK*.476+Vector3.UP*.023,.054,wd.white)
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
	build_slatted_bench(at, yaw, paint.wood, paint.iron)
