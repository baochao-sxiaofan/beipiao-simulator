@tool
extends "res://street/shops/fittings.gd"

const Rooms = preload("res://street/phone/rental.gd").ROOMS
const Pole = preload("res://street/shops/pole.gdshader")

func fit_out() -> void:
	match id:
		"barber_chunlan": salon(true)
		"barber_ajun": salon(false)
		"realty_anju": agency()
		"parcels_cainiao": parcels()

func barber_pole(vintage: bool) -> void:
	var x := edge+.067
	var sleeve := ShaderMaterial.new()
	sleeve.shader = Pole
	sleeve.set_shader_parameter("vintage",vintage)
	var key := id+"Pole"
	host.materials[key] = sleeve
	host.register_storefront_sign(sleeve,hours,1.85,.069)
	cyl(x,1.893,.30,.152,.689,key)
	for y in [1.52,2.266]:
		box(x,y,.201,.066,.051,.225,steel)
		cyl(x,y,.30,.188,.092,steel)
		oval(Vector3(x,y,.30),Vector3(.183,.193,.183),steel)

func chair(x: float,z: float,seat: String) -> void:
	cyl(x,.256,z,.533,.067,steel)
	cyl(x,.413,z,.112,.297,steel)
	cyl(x,.521,z,.207,.092,dark)
	box(x,.683,z,.537,.176,.519,seat,.064)
	box(x,.982,z+.239,.534,.562,.136,seat,.058,Basis(Vector3.RIGHT,.097))
	box(x,1.266,z+.266,.262,.152,.119,seat,.043)
	for side: float in [-1,1]:
		var dx := x+side*.285
		for p in [-.173,.139]:
			cyl(dx,.805,z+p,.029,.269,steel)
		box(dx,.939,z,.089,.061,.458,seat,.026)
		rod(Vector3(dx,.639,z-.142),Vector3(dx,.455,z-.419),.031,steel)
	box(x,.438,z-.441,.528,.039,.191,dark,.011)
	for j in 4:
		box(x,.848+j*.094,z+.303+j*.008,.421,.007,.012,dark)

func salon(vintage: bool) -> void:
	var enamel := material("Seafoam","#729b8c",5)
	var seat := material("Leather" if vintage else "BlackVinyl","#783d2d" if vintage else "#363337",6)
	var trim := enamel if vintage else dark
	var mirror := material("Mirror","#93a6ae",9)
	shell("#38665d" if vintage else "#292c31","#ead7aa" if vintage else "#d8d9d5",
		trim,material("SalonPlaster","#cbbca1",0) if vintage else walnut,
		material("Terrazzo","#bbb7a5",10) if vintage else material("GreyOak","#786d63",5))
	entry(1.44,1.09 if vintage else .26)
	barber_pole(vintage)
	if vintage:
		letters(0,3.077,.758,0,1.09)
		for y in [2.671,3.51]:
			box(0,y,.214,width-.111,.03,.022,brass)
		for x in [-1.923,1.923]:
			rod(Vector3(x,3.084,.206),Vector3(x,3.084,.248),.369,brass)
			rod(Vector3(x,3.084,.248),Vector3(x,3.084,.267),.316,panel)
			caption("洗" if x<0 else "剪",x,3.084,.275,.221)
		box(0,1.024,-4.961,2*edge,1.604,.046,enamel)
	else:
		for i in 77:
			box((i-38)*.059,3.087,.202,.019,.972,.024,dark)
		letters(.233,3.193,.581,745,1.056,.225)
		caption("A J U N    H A I R    S T U D I O",.22,2.786,.227,.124,"#cda76d")
		for y in [2.632,3.55]:
			box(0,y,.225,width-.066,.012,.016,brass)
		# Brass shears with loop handles.
		for side: float in [-1,1]:
			var x := -1.469+side*.106
			rod(Vector3(x,2.969,.248),Vector3(-1.469-side*.206,3.393,.25),.041,brass)
			rod(Vector3(x,2.932,.227),Vector3(x,2.932,.264),.176,brass)
			rod(Vector3(x,2.932,.264),Vector3(x,2.932,.27),.113,dark)
		rod(Vector3(-1.469,3.116,.231),Vector3(-1.469,3.116,.269),.074,face)
	var rail := walnut if vintage else lit("MirrorTrim","#caac75",9,.07,1.21)
	for side: float in [-1,1]:
		window(minf(side*.72,side*edge),maxf(side*.72,side*edge),.431 if vintage else .255)
		var x := side*1.212
		box(x,1.622,-3.772,1.225,1.479,.088,rail,.026)
		box(x,1.622,-3.72,1.119,1.379,.028,mirror)
		# Thin reflected light bands from the salon windows.
		for dx in [-.321,-.222]:
			box(x+dx,1.74,-3.701,.046,.918,.006,steel,0.,Basis(Vector3.BACK,-.31))
		for dx in [-.546,.546]:
			box(x+dx,1.686,-3.696,.022,1.284,.018,lamp)
		box(x,.715,-3.574,1.248,.652,.44,trim)
		box(x,1.066,-3.525,1.313,.058,.535,porcelain)
		for j in 3:
			box(x,.502+.196*j,-3.339,1.182,.179,.038,rail)
			box(x,.502+.196*j,-3.302,.261,.022,.042,steel)
		for j in 6:
			var bx := x-.453+j*.088
			var h := .139+(j%3)*.041
			cyl(bx,1.093+h*.5,-3.432,.065,h,"Merchandise%d"%(j%7))
			cyl(bx,1.118+h,-3.432,.027,.047,dark)
			cyl(bx,1.093+h*.5,-3.432,.066,h*.41,porcelain)
		chair(x,-2.363 if vintage else -2.079,seat)
		box(x,2.481,-2.562,.083,.042,2.24,lamp)
	# The portrait hangs off-centre so the chair and mirror remain visible.
	var px := -1.787 if vintage else 1.777
	print_frame(12 if vintage else 13,px,1.613,-.199,.738,1.13,"烫染造型" if vintage else "A J U N    /    CUT")
	for dx in [-.253,.253]:
		cyl(px+dx,2.323,-.199,.008,.29,steel)
	var tx := -px
	box(tx,1.473,-.156,.67,.951,.041,trim)
	box(tx,1.473,-.13,.634,.912,.011,paper)
	box(tx,1.802,-.119,.631,.26,.012,panel)
	caption("服务价目",tx,1.802,-.106,.112)
	caption("剪 发    15 元\n洗 剪    20 元\n染 发    58 起" if vintage else "精 剪    30 元\n洗剪吹   45 元\n造 型    68 起",tx,1.359,-.114,.079,INK)
	for dx in [-.235,.235]:
		cyl(tx+dx,2.217,-.156,.011,.55,steel)
	# Waiting bench, rolled towels and a porcelain shampoo basin.
	box(tx,.437,-.757,.86,.429,.49,trim,.026)
	box(tx,.677,-.757,.88,.105,.52,seat,.032)
	box(tx,.895,-1.004,.88,.491,.097,seat,.033)
	box(0,.611,-4.314,.598,.762,.625,trim,.043)
	oval(Vector3(0,1.069,-4.223),Vector3(.72,.339,.663),porcelain)
	oval(Vector3(0,1.144,-4.19),Vector3(.583,.24,.511),mirror)
	for i in 4:
		rod(Vector3(.95+i*.156,1.165,-3.621),Vector3(.95+i*.156,1.165,-3.292),.137,porcelain)
	if vintage:
		rod(Vector3(0,2.007,-4.953),Vector3(0,2.007,-4.886),.47,walnut)
		rod(Vector3(0,2.007,-4.886),Vector3(0,2.007,-4.876),.412,porcelain)
		rod(Vector3(0,2.007,-4.87),Vector3(-.068,2.109,-4.87),.021,dark)
		rod(Vector3(0,2.007,-4.87),Vector3(.163,1.946,-4.87),.012,dark)

func listing(i: int,x: float,y: float,sale: bool) -> void:
	var room: Dictionary = Rooms[i]
	var key := "Listing"+str(i)
	if not host.materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = PrintShader
		mat.set_shader_parameter("artwork",room.image)
		host.materials[key] = mat
		host.register_storefront_sign(mat,hours,1.53,.58)
	var sheet := QuadMesh.new()
	sheet.size = Vector2(.358,.268)
	box(x,y,-.138,.949,.425,.03,paper,.009)
	box(x,y+.177,-.118,.925,.048,.007,panel)
	host.primitive(sheet,origin+Vector3(x-.264,y-.023,-.117),key)
	var price := "%.1f万"%(room.sale/10000.) if sale else "%d元/月"%room.price
	caption(room.name.split(" · ")[1],x+.178,y+.063,-.113,.07,INK)
	caption(price,x+.178,y-.084,-.113,.086,"#ae311c")

func agency() -> void:
	var green := material("Jade","#225341",5)
	shell("#187150","#d8dbd0",green,porcelain,material("OfficeTile","#b9b4a8",1),.39)
	letters(-.657,3.079,.652,879,1.099)
	for s: float in [-1,1]:
		rod(Vector3(-2.511,3.416,.247),Vector3(-2.511+s*.336,3.133,.247),.084,face)
		box(-2.511+s*.209,3.013,.245,.069,.364,.067,face)
	box(-2.511,2.834,.245,.476,.066,.069,face)
	box(-2.511,2.966,.245,.127,.232,.064,brass)
	box(1.058,3.084,.218,.014,.535,.016,face)
	caption("二手房  /  租赁",1.991,3.221,.224,.198)
	caption("兴 华 小 区 店",1.991,2.927,.224,.119,"#e1d6ad")
	blade("安\n居\n房\n产",-1.)
	entry(1.621,.173)
	for side: float in [-1,1]:
		window(minf(side*edge,side*.821),maxf(side*edge,side*.821),.372)
		var x := side*1.879
		box(x,2.234,-.137,2.01,.219,.024,panel)
		caption("房 屋 出 租" if side<0 else "二 手 房 出 售",x,2.231,-.118,.136)
		for dx in [-.887,-.111,.111,.887]:
			cyl(x+dx,1.373,-.159,.011,2.108,steel)
		for i in 6:
			listing(i,x+((i%2)-.5)*1.014,1.841-floori(i/2.)*.487,side>0.)
		# Paired agent desks and swivel chairs.
		box(x,.982,-2.089,1.563,.062,.794,oak)
		for dx in [-.684,.684]:
			box(x+dx,.592,-2.089,.073,.746,.72,dark)
		box(x,1.039,-2.14,.343,.046,.221,dark)
		cyl(x,1.186,-2.14,.046,.265,steel)
		box(x,1.341,-2.142,.619,.379,.055,dark,.019)
		box(x,1.341,-2.111,.58,.335,.012,paper)
		box(x,1.032,-1.891,.45,.026,.157,dark)
		for j in 4:
			box(x-.541,1.047+j*.053,-2.144,.267,.047,.364,green if j%2 else porcelain)
		cyl(x,.448,-2.803,.081,.44,steel)
		box(x,.699,-2.803,.523,.105,.492,dark,.048)
		box(x,1.004,-3.026,.519,.619,.081,dark,.038)
		host.build_potted_plant(origin+Vector3(side*1.039,.22,-.963),.947,porcelain,walnut,green)
	box(0,1.574,-4.893,4.12,1.757,.09,green)
	caption("安 居 房 产",0,1.774,-4.841,.36)
	caption("兴华小区店    •    租售服务中心",0,1.315,-4.841,.135)
	for x in [-1.646,0,1.646]:
		box(x,2.476,-2.312,.279,.033,2.963,lamp)

func parcels() -> void:
	var blue := material("StationBlue","#18529a",5)
	var orange := material("StationOrange","#e8852f")
	shell("#1d64ac","#e0e2dd",blue,porcelain,material("DepotFloor","#999996",10),.54)
	letters(-.176,3.086,.653,900,1.085)
	box(0,2.656,.208,width-.035,.072,.012,orange)
	# Folded blue and white parcel mark.
	for side: float in [-1,1]:
		box(-2.162+.193*side,3.077,.237,.061,.378,.054,face)
		for y in [2.891,3.263]:
			rod(Vector3(-2.162,y+.068,.235),Vector3(-2.162+.224*side,y-.024,.235),.071,face)
	rod(Vector3(-2.457,3.328,.246),Vector3(-2.02,3.167,.246),.065,face)
	box(1.556,3.092,.219,.016,.475,.017,face)
	caption("寄件   取件",2.264,3.202,.216,.184)
	caption("兴华小区南门站",2.264,2.937,.216,.125)
	entry(1.852,1.287)
	var kraft: Array[String] = [material("Kraft","#b58a61"),material("Ochre","#ceab75"),material("Mailer","#a9a7a0")]
	var labels: Array[String] = [porcelain,material("PackingTape","#c7b177",8),dark]
	for side: float in [-1,1]:
		var x := side*1.991
		window(minf(.937*side,edge*side),maxf(.937*side,edge*side),.31)
		box(x,2.242,-.14,1.935,.305,.037,panel)
		caption("自 助 取 件" if side<0 else "寄 件 服 务",x,2.242,-.111,.155)
		for j in 2:
			var section := ("A" if side<0 else "B")+str(j+1)
			var z := -.769-j*2.718
			host._parcel_rack(origin+Vector3(x,.22,z),1.872,steel,blue,kraft,labels,section+"-")
			box(x,1.984,z,1.868,.203,.434,blue)
			box(x-.702,1.984,z+.222,.433,.184,.014,orange)
			caption(section,x-.702,1.984,z+.234,.132)
			caption("尾号 0 – 4" if side<0 else "尾号 5 – 9",x+.182,1.984,z+.222,.088)
		box(x,2.475,-2.322,.12,.042,3.406,lamp)
	# Scale, barcode reader arch, status light and packing cartons.
	box(.035,.683,-2.612,1.381,.928,.662,panel)
	box(.035,1.177,-2.612,1.441,.061,.703,porcelain)
	caption("自 助 出 库",.035,.719,-2.274,.155)
	box(-.243,1.234,-2.596,.583,.045,.453,steel)
	box(-.243,1.546,-2.862,.043,.648,.053,dark)
	box(-.243,1.886,-2.728,.071,.061,.341,dark)
	box(-.243,1.847,-2.581,.143,.086,.128,dark,.011)
	box(-.243,1.796,-2.581,.116,.015,.108,lamp)
	register_pos(.271,1.208,-2.577)
	host._parcel_box(origin+Vector3(-.246,1.258,-2.581),Vector3(.36,.216,.278),kraft[1],labels,.128)
	host._parcel_rack(origin+Vector3(.036,.22,-4.437),1.849,steel,blue,kraft,labels,"C-")
