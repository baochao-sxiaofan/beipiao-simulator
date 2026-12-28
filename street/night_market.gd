extends "street_geometry.gd"

const Layout = preload("street_layout.gd")
const NPC = preload("street_npc.gd")
const Actor = preload("street_actor.gd")
const X := [23.2,-18.2,-7.45,-3.9,Layout.NIGHT_PITCH.x,8.7,12.3,19.6]
const Z := Layout.NIGHT_ROW_Z
const KINDS := [0,-1,1,2,-1,1,0,2]
const TITLES := ["河畔衣架","空摊位","炭火烤肠","杂货小铺","空摊位","鸡蛋灌饼","平价衣摊","惠民百货"]

var sellers: Array[NPC] = []
var markings: Array[Node3D] = []
var booth: Node3D
var visitor: NPC
var parcel: Node3D
var price_tag: Label3D
var displays := {}
var active := -1
var shirts := {}
var bulb := SphereMesh.new()

func _ready() -> void:
	hide()
	bulb.radial_segments = 10
	bulb.rings = 5
	for entry in [["iron","#443c3a",5],["wood","#a77b54",5],["cream","#ffe5b3",5],
		["indigo","#344778",5],["chili","#c3422b",5],["honey","#e19a32",5],["rust","#a44527",5],
		["clay","#e68462",5],["blue","#6795bd",5],["coal","#282021",5],["silver","#979493",9]]:
		ink(entry[0],Color(entry[1]),entry[2])
	for tone in ["blue","cream","clay","chili","honey","indigo","silver","rust"]:
		var fabric := ink("fabric_"+tone,materials[tone].get_shader_parameter("tint"),6,.24)
		materials[fabric].set_shader_parameter("textile",2 if tone=="indigo" else 1)
	ink("RoadPaint",Color("#d7a959"),5,.29)
	ink("card",Color("#cbb78b"),6,.16)
	ink("sausage",Color("#a34429"),5,.26)
	ink("sear",Color("#582b1d"),6)
	ink("scallion",Color("#52652c"),6)
	ink("batter",Color("#d4a765"),6,.32)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("#ffe59b")
	materials["light"] = glow
	begin_section(self,"FruitStalls")
	for key in Layout.RIVER_STALL_X:
		var x: float = Layout.RIVER_STALL_X[key]
		model_batch("fruit_stall",Vector3(x,.15,Z),Basis.IDENTITY,25,true)
		var sign := "周家果园" if key == "RiverOrchard" else "小林鲜果"
		market_canvas(sign,Vector3(x,2.09,Z-.327),Vector2(1.649,.30),Vector2.ZERO)
		_stall_lamp(Vector3(x-.34,1.91,Z+.56),Color("#ffe2af"),1.02)
		for i in 2:
			var xx := x+1.21+i*.37
			block(Vector3(xx,.31,Z),Vector3(.33,.32,.45),"wood")
			block(Vector3(xx,.476,Z),Vector3(.071,.013,.45),"card")
	finish_section()
	for i in X.size():
		if KINDS[i]<0:
			_empty_pitch(i)
			continue
		_counter(i,KINDS[i])
		var model: int = {0:NPC.Avatar.Model.WOMAN_3, 2:NPC.Avatar.Model.MAN_1,
			3:NPC.Avatar.Model.WOMAN_2, 5:NPC.Avatar.Model.MAN_2,
			6:NPC.Avatar.Model.WOMAN_1, 7:NPC.Avatar.Model.MAN_3}[i]
		var vendor := _person("Vendor%d"%i,model,true)
		vendor.position = Vector3(X[i]+(.58 if i==3 else 0.),.15,Z-(.32 if i==5 else .48))
		sellers.append(vendor)
		vendor.work(i*.8)
	visitor = _person("Customer",NPC.Avatar.Model.MAN_2,false)
	visitor.hide()
	_counter(-1,3)
	booth = section
	booth.hide()
	for tag in ["food","drink","grocery","outfit"]:
		begin_section(booth,"Stock_"+tag)
		displays[tag] = section
		_player_stock(tag)
		finish_section()
	begin_section(self,"Parcel")
	parcel = section
	block(Vector3(0,-.15,0),Vector3(.24,.22,.14),"honey")
	for side in [-1,1]:
		bar(Vector3(side*.073,-.05,0),Vector3(side*.034,.027,0),.014,"cream")
	bar(Vector3(-.034,.027,0),Vector3(.034,.027,0),.014,"cream")
	finish_section()
	parcel.hide()

func _person(title: String, model: int, seller: bool) -> NPC:
	var person := NPC.new()
	person.name = title
	person.role = NPC.Role.FRUIT_SELLER if seller else NPC.Role.PEDESTRIAN
	person.avatar_model = model
	person.outfit = "#b5522b" if seller else "#455575"
	person.trousers = "#383039"
	person.young_woman = model in [NPC.Avatar.Model.WOMAN_1,NPC.Avatar.Model.WOMAN_2,NPC.Avatar.Model.WOMAN_3]
	person.long_hair = person.young_woman
	add_child(person)
	return person

func _empty_pitch(i: int) -> void:
	begin_section(self,"Pitch%d"%i)
	markings.append(section)
	section.position = Vector3(X[i],.15,Z)
	for side in [-1,1]:
		for end in [-1,1]:
			block(Vector3(side*1.1,.018,end*.91),Vector3(.68,.017,.064),"RoadPaint")
			block(Vector3(side*1.41,.018,end*.64),Vector3(.064,.017,.55),"RoadPaint")
	var paint := text_front("空摊位",Vector3(0,.029,.12),.51,Color("#dfb96d"))
	paint.rotation.x = -PI/2
	finish_section()

func _counter(i: int, kind: int) -> void:
	begin_section(self,"Booth%d"%i)
	if i>=0: section.position = Vector3(X[i],.15,Z)
	match i:
		0: # Twin garment rails on castors
			_rail(Vector3(-.68,0,.39),1.12,1.46,4,0)
			_rail(Vector3(.69,0,.31),1.1,1.34,4,1)
			_ticket("短袖 18",Vector3(.68,1.48,.36),.86)
			_clamp_light(-1.27,.27,2.12)
			_stool(Vector3(1,0,-.52))
		6: # Folded stock laid out on a tarpaulin
			block(Vector3(0,.017,.32),Vector3(2.75,.022,1.23),"fabric_indigo")
			for side in [-1,1]:
				block(Vector3(side*1.32,.035,.32),Vector3(.025,.016,1.2),"cream")
			for n in 5:
				for row in 2:
					_folded(Vector3((n-2)*.5,.039,.07+.53*row),2+(n+row)%3,n+row)
			_rail(Vector3(-.85,0,-.26),.92,1.69,3,1)
			_stool(Vector3(.99,0,-.5))
			_clamp_light(1.24,.12,1.87)
			_ticket("夹克 48",Vector3(.99,.39,.87),.76)
		2:
			_charcoal()
		5:
			_snack_cart()
		3:
			_grid_wall()
		7:
			_parasol()
			_folding_table("honey")
			_wares()
			_stool(Vector3(.94,0,-.51))
			_ticket("百货 3元起",Vector3(.38,.66,.81),1.24)
		_:
			_folding_table("rust")
			_clamp_light(-1.28,.1,2.03)
			_crate(Vector3(.9,0,.48),"blue")
			_crate(Vector3(.89,.31,.48),"indigo")
			_stool(Vector3(-.87,0,-.51))
			price_tag = _ticket("",Vector3(0,.62,.807),2.29)
	_stall_lamp(Vector3(-.49 if i!=6 else .85,1.83,.87),
		Color("#ffcd87") if kind==1 else Color("#ffe2af"),[.76,1.18,1.02,1.18][kind])
	finish_section()

func _stall_lamp(at: Vector3, tint: Color, energy: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tint
	lamp.light_energy = energy
	lamp.omni_range = 3.65
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 16.
	section.add_child(lamp)

func _ticket(caption: String, center: Vector3, width: float) -> Label3D:
	rounded_block(center,Vector3(width,.31,.022),.01,"card")
	for side in [-1,1]:
		block(center+Vector3(side*width*.34,.142,.018),Vector3(.04,.074,.024),"coal")
	var sign := text_front(caption,center+Vector3.BACK*.017,.174,Color("#402019"),0,preload("res://assets/MaShanZheng-Regular.ttf"))
	return sign

func _clamp_light(x: float, z: float, h: float) -> void:
	var top := Vector3(x,h,z)
	var end := top+Vector3(-signf(x)*.42,.09,.29)
	tube(Vector3(x,0,z),top,.033,"iron")
	tube(top,end,.029,"iron")
	for k in 3:
		tube(Vector3(x,.39,z),Vector3(x,0,z)+Vector3(.22,0,0).rotated(Vector3.UP,k*TAU/3),.025,"iron")
	tube(end,end-Vector3.UP*.12,.066,"coal")
	tube(end-Vector3.UP*.12,end-Vector3.UP*.17,.226,"cream")
	mesh_batch(bulb,"Bulb",end-Vector3.UP*.18,"light",Basis.IDENTITY.scaled(Vector3(.153,.14,.153)))

func _stool(at: Vector3) -> void:
	rounded_block(at+Vector3.UP*.414,Vector3(.44,.072,.4),.03,"chili")
	for x in [-1,1]:
		for z in [-1,1]:
			bar(at+Vector3(x*.21,0,z*.19),at+Vector3(x*.16,.39,z*.142),.068,"chili")
		bar(at+Vector3(x*.19,.16,-.16),at+Vector3(x*.19,.16,.16),.039,"chili")

func _folded(base: Vector3, count: int, offset: int) -> void:
	for k in count:
		var tone: String = "fabric_"+["blue","cream","clay","chili","honey","silver","indigo"][(offset+2*k)%7]
		var at := base+Vector3(.008*k,.038+k*.068,.01*cos(offset+k))
		var turn := Basis(Vector3.UP,.085*sin(offset+k))
		for layer in [-1,1]:
			rounded_block(at+Vector3(0,layer*.016,0),Vector3(.414,.035,.438),.017,tone,turn)
		rounded_block(at+turn*Vector3(0,0,.199),Vector3(.408,.064,.048),.022,tone,turn)
		if k!=count-1: continue
		var neck := at+turn*Vector3(0,.034,-.134)
		mesh_batch(bulb,"Neck",neck,"fabric_indigo",turn*Basis.from_scale(Vector3(.155,.009,.108)))
		for j in 14:
			var a := j*TAU/14.
			var b := (j+1)*TAU/14.
			tube(neck+turn*Vector3(.079*cos(a),.004,.055*sin(a)),
				neck+turn*Vector3(.079*cos(b),.004,.055*sin(b)),.015,tone)
		block(neck+turn*Vector3(0,.006,-.031),Vector3(.043,.005,.022),"card",turn)
		block(at+turn*Vector3(.117,.038,-.065),Vector3(.052,.005,.084),"card",turn*Basis(Vector3.UP,.26))
		if (k+offset)%2==0:
			for x in [-.145,.145]:
				bar(at+turn*Vector3(x,.035,-.21),at+turn*Vector3(x*.8,.035,.19),.009,tone)

func _rail(base: Vector3, width: float, height: float, count: int, offset: int) -> void:
	var top := base+Vector3.UP*height
	for side in [-1,1]:
		var foot := base+Vector3(side*width*.47,.094,0)
		tube(foot,foot+Vector3.UP*height,.039,"silver")
		tube(foot-Vector3.BACK*.26,foot+Vector3.BACK*.26,.04,"silver")
		for z in [-.217,.217]:
			tube(foot+Vector3(-.034,-.05,z),foot+Vector3(.034,-.05,z),.095,"coal")
	tube(top-Vector3.RIGHT*width*.52,top+Vector3.RIGHT*width*.52,.042,"silver")
	# Leave a full shoulder width for a front-facing sample on wide rails.
	for j in count:
		var display := width>1. and j==0
		var start := -.47*width+(.69 if width>1. else .15)
		var slot := j-(1 if width>1. else 0)
		var spacing := (width*.47-.13-start)/maxi(1,count-2 if width>1. else count-1)
		var hook := top+Vector3(-.47*width+.343 if display else start+spacing*slot,0,0)
		var turn := Basis(Vector3.UP,-.095 if display else 1.28+.035*sin(j+offset))
		var cut := (j+offset)%3
		var tone: String = "fabric_"+["clay","blue","cream","indigo","chili","honey","cream"][(j+offset)%7]
		# The hook curls over the rail independently of the hanger's yaw.
		var last := hook-Vector3.UP*.085
		for k in 10:
			var a := k*.47
			var point := hook+Vector3(0,.029*sin(a),.029*cos(a))
			tube(last,point,.008,"silver")
			last = point
		for side in [-1,1]:
			bar(hook-Vector3.UP*.085,hook+turn*Vector3(.20*side,-.164,0),.017,"wood")
		if not shirts.has(cut): shirts[cut] = _shirt(cut)
		mesh_batch(shirts[cut],"Shirt%d"%cut,hook,tone,turn)
		for k in range(8,16):
			tube(hook+turn*_panel(cut,1,0,k/24.,0.),hook+turn*_panel(cut,1,0,(k+1)/24.,0.),.015,tone)
		if cut==2:
			for k in 16:
				var zip := Vector3.BACK*.004
				tube(hook+turn*(_panel(cut,1,0,.5,k/16.)+zip),
					hook+turn*(_panel(cut,1,0,.5,(k+1)/16.)+zip),.009,"iron")
		if display:
			var cord := hook+turn*Vector3(.051,-.14,.047)
			tube(cord,cord+turn*Vector3(.034,-.078,.026),.003,"iron")
			block(hook+turn*Vector3(.09,-.246,.074),Vector3(.047,.075,.004),"card",turn*Basis(Vector3.BACK,.16))

# The two panels share the shoulder and underarm seams. Split each panel
# below the armpit so the cuff and waist can hang at different heights.
func _shirt(cut: int) -> Mesh:
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start := 0
	# Reverse the inner back panel at the neck so the street does not show through.
	for face in [1,-1,0]:
		for part in ([0] if face==0 else [0,-1,1]):
			var cols := 24 if part==0 else 6
			var rows := 16
			var end_row := 4 if face==0 else rows
			for row in end_row+1:
				var v := float(row)/rows
				for col in cols+1:
					var u := float(col)/cols
					var p := _panel(cut,-1 if face==0 else face,part,u,v)
					cloth.set_uv(Vector2(p.x+.5,-p.y))
					cloth.add_vertex(p)
					if row and col:
						var n := start+row*(cols+1)+col
						var above := n-cols-1
						var front: bool = (face!=-1)!=(part==-1)
						for idx in ([above-1,above,n,n,n-1,above-1] if front else [above-1,n,above,above-1,n-1,n]):
							cloth.add_index(idx)
			start += (end_row+1)*(cols+1)
	cloth.generate_normals()
	return cloth.commit()

func _panel(cut: int, face: int, part: int, u: float, v: float) -> Vector3:
	var long := cut==2
	var side := signf(u-.5) if part==0 else float(part)
	var t := absf(2.*u-1.) if part==0 else 1.+.42*u
	var x := .206*t
	var neck := sqrt(maxf(0.,1.-pow(t*3.,2.)))
	var shoulder := .096+.067*t+neck*(.084 if face>0 else .015)
	if part!=0:
		shoulder += (.132 if long else .074)*u*u
	var depth := neck*.041
	var y: float
	var fullness: float
	if v<=.25:
		var f := v*4.
		x = lerpf(x,.197*t,f)
		y = lerpf(shoulder,.344-.069*maxf(t-1.,0.),f)
		fullness = lerpf(depth,.052*sqrt(maxf(0.,1.-t*t)) if part==0 else .034*sin(PI*u),f)
		if part!=0:
			fullness += .024*sin(PI*f)*(1.-u)
		else:
			fullness += .024*sin(PI*f)*t*t
	else:
		var f := (v-.25)/.75
		if part==0:
			x = t*(.197+.027*f-.009*sin(PI*f))
			y = .344+f*(.398+.036*cut+.008*sin(t*7.+side+cut))
			fullness = .052*sqrt(maxf(0.,1.-t*t))
		else:
			x = lerpf(.197*t,.218+(.074 if long else .128)*u,f)
			y = lerpf(.344-.069*(t-1.),(.777 if long else .403)-(.012 if long else .055)*u,f)
			fullness = .034*sin(PI*u)
	var drape := smoothstep(.13,.49,y)
	var fold := sin(x*55.+cut+y*2.)+.42*sin(x*92.-y*4.)
	var z := face*fullness+.016*drape*fold
	return Vector3(side*x,-y,z)

func _folding_table(tone: String) -> void:
	for side in [-1,1]:
		for leg in [-1,1]:
			bar(Vector3(1.1*side,.01,.34+leg*.36),Vector3(1.1*side,.79,.34-leg*.36),.046,"silver")
		bar(Vector3(-1.1,.13,.34+side*.26),Vector3(1.1,.13,.34+side*.26),.029,"iron")
	rounded_block(Vector3(0,.789,.34),Vector3(2.75,.082,.83),.025,"wood")
	# A pinned upper edge and a loose, scalloped hem.
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 72
	for j in steps+1:
		var u := float(j)/steps
		var x := (u-.5)*2.73
		var fold := sin(12*TAU*u+.6*sin(17*u))
		for row in 3:
			var v := row*.5
			cloth.set_uv(Vector2(u,v))
			cloth.add_vertex(Vector3(x,.816-v*(.377+.026*sin(19*u)+.012*fold),
				.759+v*(.014+.025*fold)))
		if j>0:
			for row in 2:
				var n := 3*j+row
				for index in [n-3,n,n-2,n-2,n,n+1]:
					cloth.add_index(index)
	cloth.generate_normals()
	mesh_batch(cloth.commit(),"TableSkirt",Vector3.ZERO,"fabric_"+tone)
	for x in [-1.29,-.64,.64,1.29]:
		block(Vector3(x,.81,.77),Vector3(.056,.065,.034),"iron")

func _crate(at: Vector3, tone: String) -> void:
	block(at+Vector3.UP*.146,Vector3(.617,.262,.442),tone)
	for y in [.038,.27,.307]:
		block(at+Vector3.UP*y,Vector3(.658,.032,.481),tone)
	for k in 7:
		block(at+Vector3(.083*(k-3),.147,.225),Vector3(.056,.155,.009),"coal")

func _grid_wall() -> void:
	for k in 13:
		tube(Vector3(-1.32+k*.12,.1,-.36),Vector3(-1.32+k*.12,1.83,-.36),.015,"silver")
	for k in 15:
		tube(Vector3(-1.32,.15+k*.12,-.36),Vector3(.12,.15+k*.12,-.36),.015,"silver")
	for x in [-1.32,.12]:
		tube(Vector3(x,.023,-.36),Vector3(x,1.91,-.36),.043,"iron")
		tube(Vector3(x,.023,-.79),Vector3(x,.023,.22),.043,"iron")
	for i in 8:
		var at := Vector3(-1.14+(i%4)*.35,1.32-floorf(i/4.)*.56,-.32)
		var tone: String = "fabric_"+["cream","clay","indigo","blue","chili"][(i*2)%5]
		rounded_block(at,Vector3(.303,.47,.062),.027,tone)
		for k in 2: block(at+Vector3(0,-.153+k*.04,.035),Vector3(.299,.016,.01),"cream")
		block(at+Vector3(0,.24,.027),Vector3(.033,.069,.027),"iron")
	for j in 4:
		var at := Vector3((j-1.5)*.672,0,.482)
		var h := 2 if j<2 else 1
		for k in h: _crate(at+Vector3.UP*k*.31,"blue" if (j+k)%2 else "rust")
		for k in 4:
			var foot := at+Vector3((k-1.5)*.145,h*.31,0)
			tube(foot,foot+Vector3.UP*.276,.129,["cream","clay","honey","indigo"][k])
			tube(foot+Vector3.UP*.276,foot+Vector3.UP*.342,.052,"iron")
	_ticket("毛巾 6元",Vector3(-.61,1.76,-.274),1.07)
	_clamp_light(-1.29,.16,2.06)
	_stool(Vector3(.93,0,-.48))

func _parasol() -> void:
	var center := Vector3(-.22,0,-.09)
	var pole := center+Vector3(-.58,0,0)
	tube(pole,pole+Vector3.UP*2.15,.053,"silver")
	tube(pole+Vector3.UP*2.12,center+Vector3.UP*2.64,.051,"silver")
	tube(pole,pole+Vector3.UP*.12,.45,"iron")
	var crown := center+Vector3.UP*2.66
	for k in 12:
		var tone := "fabric_honey" if k%2 else "fabric_cream"
		var a := Vector3(1.62,0,0).rotated(Vector3.UP,TAU*k/12)
		var b := Vector3(1.62,0,0).rotated(Vector3.UP,TAU*(k+1)/12)
		var left := crown+a-Vector3.UP*.53
		var right := crown+b-Vector3.UP*.53
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for point: Vector3 in [crown,left,right,crown,right,left]:
			mesh.surface_set_normal((left-crown).cross(right-crown).normalized())
			mesh.surface_add_vertex(point)
		mesh.surface_end()
		mesh_batch(mesh,"Parasol%d"%k,Vector3.ZERO,tone)
		block((left+right)*.5-Vector3.UP*.07,Vector3(left.distance_to(right),.14,.018),tone,
			Basis(Vector3.UP,atan2(left.z-right.z,right.x-left.x)))
		tube(pole+Vector3.UP*1.97,left.lerp(crown,.31),.017,"iron")
		tube(crown,left,.017,"cream")
		mesh_batch(bulb,"Bulb",left-Vector3.UP*.155,"light",Basis.IDENTITY.scaled(Vector3(.078,.1,.078)))

func _charcoal() -> void:
	for side in [-1,1]:
		for z in [.08,.65]:
			bar(Vector3(side*1.18,.016,z),Vector3(side*1.16,.83,z),.056,"iron")
		block(Vector3(side*.925,.26,.34),Vector3(.62,.07,.52),"iron")
	block(Vector3(0,.79,.34),Vector3(2.61,.08,.79),"silver")
	block(Vector3(-.34,.52,.756),Vector3(1.82,.47,.039),"chili")
	text_front("炭 烤 香 肠",Vector3(-.34,.52,.785),.268,Color("#edd5a3"))
	tube(Vector3(.87,.06,.34),Vector3(.87,.57,.34),.44,"silver")
	tube(Vector3(.87,.57,.34),Vector3(.87,.69,.34),.23,"iron")
	tube(Vector3(-1.34,0,.31),Vector3(-1.34,2.17,.31),.041,"iron")
	tube(Vector3(-1.34,2.12,.31),Vector3(-.62,2.12,.31),.041,"iron")
	tube(Vector3(-.91,2.12,.31),Vector3(-.91,1.92,.31),.017,"iron")
	var lamp := Vector3(-.91,1.756,.31)
	mesh_batch(bulb,"Lantern",lamp,"chili",Basis.IDENTITY.scaled(Vector3(.52,.49,.52)))
	for j in 7:
		var y := (j-3)*.06
		tube(lamp+Vector3.UP*y,lamp+Vector3.UP*(y+.012),.53*sqrt(1-y*y/.061),"rust")
	text_front("烤",lamp+Vector3.BACK*.274,.227,Color("#ebcb90"))
	_grill()

func _cart_canopy() -> void:
	# All four uprights end at the underside of the same roof.
	const EAVE := 2.35
	for side in [-1,1]:
		var x: float = side*1.111
		for z in [-.13,.207]:
			block(Vector3(x,(EAVE+.828)*.5,z),Vector3(.036,EAVE-.828,.036),"silver")
		for z in [-.112,.189]:
			bar(Vector3(x,EAVE-.19,z),Vector3(x,EAVE-.012,z+(.12 if z<0 else -.12)),.023,"silver")
	block(Vector3(0,EAVE+.03,-.22),Vector3(2.50,.06,1.00),"silver")
	block(Vector3(0,EAVE+.068,-.22),Vector3(2.52,.016,1.02),"maroon")
	block(Vector3(0,EAVE-.024,.102),Vector3(1.96,.048,.09),"iron")
	block(Vector3(0,EAVE-.059,.102),Vector3(1.89,.022,.054),"light")

	# The menu leans back toward the roof. Trim, lettering and prices share its frame.
	var frame := Basis(Vector3.RIGHT,-.29)
	var origin := Vector3(0,EAVE+.077,.26)+frame*Vector3.UP*.364
	block(origin,Vector3(2.50,.728,.066),"maroon",frame)
	block(origin+frame*Vector3(0,0,.038),Vector3(2.43,.665,.01),"vermilion",frame)
	block(origin+frame*Vector3(.775,0,.049),Vector3(.82,.614,.012),"menu_paper",frame)
	for side in [-1,1]:
		bar(Vector3(side*1.17,EAVE+.076,-.46),origin+frame*Vector3(side*1.17,.23,-.046),.026,"silver")
		block(origin+frame*Vector3(0,side*.342,.039),Vector3(2.46,.014,.014),"menu_paper",frame)
	var dishes := preload("night_trade.gd").selection(5,1)
	for j in 3:
		var y := .207-j*.207
		var item: Array = dishes[[1,0,2][j]]
		var dish := String(item[0])
		if dish.length()==3: dish = " ".join(dish.split(""))
		text_front(dish,origin+frame*Vector3(-.603,y,.051),.188,Color("#ffdfa1")).rotation.x = -.29
		text_front("%d元"%item[2],origin+frame*Vector3(.164,y,.051),.13,Color("#f4d490")).rotation.x = -.29
	for j in 4:
		var y := .216-.144*j
		var extra: String = ["加鸡蛋","加烤肠","加里脊肉","加培根"][j]
		text_front(extra,origin+frame*Vector3(.65,y,.063),.111,Color("#762617")).rotation.x = -.29
		text_front(["1元","2元","3元","3元"][j],origin+frame*Vector3(1.026,y,.063),.111,Color("#762617")).rotation.x = -.29

func _snack_cart() -> void:
	ink("maroon",Color("#67251d"),5)
	ink("vermilion",Color("#ad271b"),6)
	ink("menu_paper",Color("#dec18a"),6)
	_cart_canopy()
	rounded_block(Vector3(0,.512,.3),Vector3(2.32,.632,.918),.035,"silver")
	for side in [-1,1]:
		var at := Vector3(side*.835,.234,.781)
		tube(at-Vector3.BACK*.052,at+Vector3.BACK*.052,.479,"coal")
		tube(at+Vector3.BACK*.054,at+Vector3.BACK*.069,.377,"silver")
		tube(at+Vector3.BACK*.072,at+Vector3.BACK*.103,.145,"iron")
	for y in [.366,.714]:
		block(Vector3(0,y,.771),Vector3(1.17,.026,.018),"iron")
	for z in [.04,.57]:
		bar(Vector3(-1.11,.59,z),Vector3(-1.428,.84,z),.045,"iron")
	bar(Vector3(-1.428,.84,.04),Vector3(-1.428,.84,.57),.052,"wood")
	block(Vector3(0,.548,.788),Vector3(1.144,.44,.022),"maroon")
	block(Vector3(0,.548,.803),Vector3(1.10,.398,.008),"vermilion")
	text_front("鸡蛋灌饼",Vector3(0,.598,.815),.217,Color("#f8d48b"))
	text_front("现 做 现 卖",Vector3(0,.415,.815),.087,Color("#edd5a3"))
	tube(Vector3(-.578,.82,.313),Vector3(-.578,.918,.313),.806,"coal")
	var pan := Vector3(-.578,.919,.313)
	mesh_batch(bulb,"Crepe",pan,"batter",Basis.IDENTITY.scaled(Vector3(.692,.018,.676)))
	for j in 26:
		var at := pan+Vector3(.055*sqrt(j+1),.009,0).rotated(Vector3.UP,2.4*j)
		block(at,Vector3(.032,.006,.016),"scallion" if j%3 else "rust",Basis(Vector3.UP,j*1.7))
	bar(pan+Vector3(-.19,.021,-.09),pan+Vector3(.02,.021,.07),.022,"wood")
	bar(pan+Vector3(-.085,.027,-.01),pan+Vector3(.12,.065,-.302),.021,"wood")
	# Stainless ingredient pans and a tray of eggs behind the sneeze guard.
	for j in 3:
		var x := .195+j*.343
		var base := Vector3(x,.829,.466)
		rounded_block(base+Vector3.UP*.083,Vector3(.313,.166,.363),.025,"silver")
		block(base+Vector3.UP*.168,Vector3(.29,.009,.332),"coal")
		for k in 5:
			var food := base+Vector3((k-2)*.053,.19+.009*sin(j+k),.0)
			if j==0:
				tube(food-Vector3.BACK*.145,food+Vector3.BACK*.145,.048,"sausage")
			elif j==1:
				rounded_block(food,Vector3(.056,.025,.289),.011,"clay",Basis(Vector3.BACK,.32))
				block(food+Vector3.UP*.013,Vector3(.009,.005,.277),"cream")
			else:
				for row in 3:
					mesh_batch(bulb,"Egg",food+Vector3(0,.018,(row-1)*.097),"card",Basis.IDENTITY.scaled(Vector3(.052,.066,.084)))
		var pot := Vector3(x,.828,.068)
		tube(pot,pot+Vector3.UP*.17,.218,"silver")
		tube(pot+Vector3.UP*.17,pot+Vector3.UP*.176,.191,["rust","scallion","chili"][j])
		tube(pot+Vector3.UP*.17,pot+Vector3(.058,.328,-.054),.015,"wood")
	for side in [-1,1]:
		block(Vector3(1.111*side,1.15,.722),Vector3(.036,.644,.036),"silver")
		bar(Vector3(1.111*side,1.46,.225),Vector3(1.111*side,1.46,.704),.024,"silver")
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.78,.88,1.,.13)
	glass.roughness = .14
	materials["glass"] = glass
	block(Vector3(0,1.138,.722),Vector3(2.186,.62,.017),"glass")
	block(Vector3(0,1.46,.722),Vector3(2.186,.024,.034),"silver")

func _grill() -> void:
	block(Vector3(-.41,.92,.36),Vector3(1.63,.18,.6),"silver")
	block(Vector3(-.41,1.017,.36),Vector3(1.54,.02,.52),"coal")
	for k in 6:
		var z := .13+k*.091
		tube(Vector3(-1.19,1.035,z),Vector3(.37,1.035,z),.017,"iron")
	for j in 10:
		var x := -1.066+j*.146
		var mid := Vector3(x,1.093,.36+.021*sin(j*3.7))
		var turn := Basis(Vector3.UP,.047*sin(j*2.1))
		var half := turn*Vector3.BACK*.176
		tube(mid-half,mid+half,.101,"sausage")
		for side in [-1,1]:
			mesh_batch(bulb,"Tip",mid+half*side,"sausage",Basis.IDENTITY.scaled(Vector3.ONE*.101))
		tube(mid+half,mid+turn*Vector3.BACK*(.408+.03*cos(j)),.014,"wood")
		for k in 4:
			var cut := mid+turn*Vector3(0,.046,(k-1.5)*.081)
			var bias := turn*Vector3(.024,0,.015)
			tube(cut-bias,cut+bias,.01,"sear")
	for j in 3:
		var foot := Vector3(.64+j*.22,.83,.29)
		tube(foot,foot+Vector3.UP*.29,.16,["chili","honey","cream"][j])
		tube(foot+Vector3.UP*.29,foot+Vector3.UP*.36,.055,"iron")
	block(Vector3(.862,.882,.614),Vector3(.65,.104,.19),"wood")
	for j in 6:
		tube(Vector3(.598+j*.103,.936,.614),Vector3(.598+j*.103,1.055,.614),.094,"cream")

func _wares() -> void:
	for j in 7:
		var x := (j-3)*.37
		for level in range(1+j%3):
			var pos := Vector3(x,.938+level*.215,.18)
			block(pos,Vector3(.346,.206,.34),["blue","clay","honey"][j%3])
			block(pos+Vector3(0,0,.174),Vector3(.255,.095,.012),"cream")
		tube(Vector3(x,.83,.58),Vector3(x,1.019,.58),.172,"cream")
		tube(Vector3(x,1.019,.58),Vector3(x,1.025,.58),.144,"iron")
		bar(Vector3(x+.081,.88,.58),Vector3(x+.125,.963,.58),.035,"cream")

func _player_stock(tag: String) -> void:
	# Keep the centre clear for the handoff.
	match tag:
		"outfit":
			_rail(Vector3(.974,0,-.45),.79,1.77,3,0)
		"drink":
			rounded_block(Vector3(.946,.308,-.47),Vector3(.77,.61,.57),.047,"blue")
			rounded_block(Vector3(.946,.637,-.47),Vector3(.8,.1,.6),.037,"cream")
		"grocery":
			_parasol()
		"food":
			_crate(Vector3(-.76,.836,.315),"rust")
	for side in [-1,1]:
		for j in 3:
			var x: float = side*(.55+j*.276)
			for k in 2:
				var foot := Vector3(x,.83+(.31 if side<0 and tag=="food" else 0.),.23+.31*k)
				match tag:
					"drink":
						for h in (2 if k==0 else 1):
							var base := foot+Vector3.UP*h*.24
							tube(base,base+Vector3.UP*.228,.166,"silver")
							tube(base+Vector3.UP*.015,base+Vector3.UP*.21,.171,"honey")
							tube(base+Vector3.UP*.123,base+Vector3.UP*.155,.175,"cream")
							tube(base+Vector3.UP*.228,base+Vector3.UP*.235,.119,"iron")
					"outfit":
						if j==1:
							for h in 4:
								rounded_block(foot+Vector3.UP*(.041+h*.082),Vector3(.694,.076,.31),.029,"fabric_blue" if h%2 else "fabric_indigo")
					_:
						for h in (2 if k==0 else 1):
							var center := foot+Vector3.UP*(.109+h*.218)
							rounded_block(center,Vector3(.264,.21,.29),.014,"chili" if tag=="food" else "blue")
							block(center+Vector3(0,.106,0),Vector3(.04,.004,.282),"card")
							block(center+Vector3(0,0,.146),Vector3(.19,.102,.004),"card")
							for line in 2:
								block(center+Vector3(-.018,.018-.034*line,.15),Vector3(.116-.04*line,.013,.003),"iron")

func nearby(at: Vector2) -> int:
	if not visible or at.y<9.45 or at.y>12.97: return -1
	for i in X.size():
		if absf(at.x-X[i])<1.62: return i
	return -1

func blocks(at: Vector2, radius: float) -> bool:
	if not visible or absf(at.y-Z)>.83+radius: return false
	for x: float in Layout.RIVER_STALL_X.values():
		if absf(at.x-x)<1.02+radius and absf(at.y-Z)<.54+radius: return true
		if x+1.04-radius<at.x and at.x<x+1.75+radius and absf(at.y-Z)<.23+radius: return true
	for i in X.size():
		if KINDS[i]>=0 and absf(at.x-X[i])<1.43+radius: return true
	return false

func animate_sellers(at: Vector2, dt: float, time: float) -> void:
	if not visible: return
	for i in sellers.size():
		var person := sellers[i]
		if absf(person.position.x-at.x)<14 and absf(at.y-Z)<15:
			person.look_toward(at,dt)
			person.work(time+i*.77)

func play(game, pitch: int, sale: Dictionary) -> void:
	var player: Actor = game.actor
	var camera: Camera3D = game.camera
	var pack := player.backpack_root.visible
	var old := player.transform
	var origin := Vector3(X[pitch],.15,Z)
	active = pitch
	for mark in markings: mark.hide()
	booth.position = origin
	for tag in displays:
		displays[tag].visible = sale.item[3]==tag
	booth.show()
	price_tag.text = "%s  ¥%d"%[sale.item[0],sale.price]
	price_tag.pixel_size = .189/66
	player.backpack_root.hide()
	player.position = origin+Vector3(0,0,-.39)
	player.rotation.y = 0
	player.reset_pose()
	visitor.show()
	visitor.reset_pose()
	visitor.rotation.y = -PI/2
	visitor.position = origin+Vector3(2.3,0,1.64)
	var sold: bool = sale.sold>0
	var axes: Array[Vector3] = [Vector3.RIGHT,Vector3.RIGHT]
	var elapsed := 0.
	while elapsed<3.8:
		var dt := get_process_delta_time()
		elapsed += dt
		var t := elapsed/3.8
		animate_sellers(Vector2(origin.x,Z),dt,game.life.elapsed+elapsed)
		var approach := smoothstep(0,.37,t)
		var leave := smoothstep(.68,1,t)
		var before := visitor.position
		visitor.position = origin+Vector3(2.3-2*approach-2.6*leave,0,1.64-.52*approach+.63*leave)
		var step := visitor.position-before
		visitor.animate(Vector2(step.x,step.z),step.length()*Layout.METRES_PER_UNIT/maxf(.001,dt),dt,false)
		visitor.rotation.y = -PI/2-(approach-leave)*PI/2
		var reach := smoothstep(.28,.53,t)-smoothstep(.57,.74,t)
		var handoff := smoothstep(.52,.70,t)
		player.animate(Vector2.ZERO,0,dt)
		player.torso_euler = Vector3(reach*.23,.16*sin(t*TAU),0)
		player.head.rotation = Vector3(.15*reach,.67-.65*approach-.63*leave,0)
		var handle := Vector3(.21,1.11+.18*reach,.09+.3*reach)
		var grips: Array[Vector3] = [Vector3(-.23,.96,.38),player.to_local(to_global(origin+handle))]
		if player.avatar:
			player.avatar.follow(player.body,player.head,player.feet,player.elbows,player.ANKLE_HEIGHT,player.FOREARM,
				false,Actor.Avatar.Hands.UPRIGHT_GRIP,0,.71,player.torso_euler,grips,axes)
		if sold:
			parcel.show()
			var carry := visitor.position+visitor.basis*Vector3(.31,.83,.13)
			parcel.position = (origin+handle).lerp(carry,handoff)
			if reach>.05 and visitor.avatar:
				var hands: Array[Vector3] = [Vector3(-.25,.86,.12),visitor.to_local(parcel.global_position)]
				visitor.avatar.follow(visitor.body,visitor.head,visitor.feet,visitor.elbows,visitor.ANKLE_HEIGHT,visitor.FOREARM,
					false,Actor.Avatar.Hands.UPRIGHT_GRIP,0,.71,visitor.torso_euler,hands,axes)
		var eye := origin+Vector3(-2.9+1.6*t,1.8,4.9)
		camera.look_at_from_position(to_global(eye),to_global(origin+Vector3(0,1.15,.35)),Vector3.UP)
		await get_tree().process_frame
	player.transform = old
	player.backpack_root.visible = pack
	player.reset_pose()
	for node in [booth,parcel,visitor]: node.hide()
	for mark in markings: mark.show()
	active = -1
