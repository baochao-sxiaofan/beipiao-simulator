@tool
extends "res://street/shops/fittings.gd"

func fit_out() -> void:
	match id:
		"conv_shunxin": convenience()
		"roastery_wangji": roast()
		"clothes_jinyan": apparel()

func convenience() -> void:
	var green := material("Pine","#14483c",5)
	var gold := lit("Amber","#e5a43c",8,0.,1.15)
	shell("#15604f","#dedfd5",green,porcelain,material("ShopTile","#bcb7aa",1),.49)
	for y in [2.671,3.53]:
		box(0,y,.209,width-.04,.076,.029,gold)
		box(0,y+.055,.207,width-.04,.019,.025,face)
	letters(-.28,3.093,.688,925,1.17)
	box(2.473,3.10,.218,1.41,.582,.036,gold,.016)
	caption("24H",2.47,3.126,.243,.435,"#163e38")
	# Three strokes of the store's awning symbol.
	for i in 3:
		box(-2.968+.199*i,3.19,.229,.164,.312,.049,gold if i==1 else face,.012,Basis(Vector3.BACK,-.28))
	box(-2.79,2.971,.232,.539,.117,.047,face)
	blade("24H",1.,true)
	entry(1.82,1.25)
	window(-edge,-.91,.326)
	window(.91,edge,.326)
	for x in [-2.313,2.313]:
		box(x,.873,-.054,2.698,.118,.012,panel)
		caption("顺心便利    24H    天天营业",x,.871,-.043,.065)
	# Cold cabinets along the back and two low snack gondolas.
	for i in 4:
		var x := -1.397+i*1.427
		host.model_batch("drinks_case",origin+Vector3(x,.221,-4.48),Basis.IDENTITY,27.,false)
		box(x,2.111,-4.192,1.34,.167,.039,panel)
		caption(["乳品酸奶","果汁茶饮","碳酸饮料","冰镇啤酒"][i],x,2.113,-4.168,.1)
		box(x,2.012,-4.169,1.316,.017,.027,lamp)
	for z in [-2.7,-1.13]:
		var x := 2.423
		host.model_batch("shelf",origin+Vector3(x,.221,z),Basis.from_scale(Vector3(.951,.599,1.)),24.,false)
		for i in 4:
			var y := .365+i*.275
			box(x,y,z+.278,1.819,.038,.016,green)
			for k in 5:
				box(x-.741+k*.364,y,z+.29,.104,.031,.011,gold if k%3==0 else paper)
	# Side checkout and hot snack roller.
	host.model_batch("shelf",origin+Vector3(-2.875,.22,-3.993),Basis.from_scale(Vector3(.775,.948,1)),24.,false)
	origin.z -= .91
	box(-2.8,.623,-.931,1.619,.802,.61,panel)
	box(-2.8,1.047,-.931,1.683,.056,.679,porcelain,.009)
	register_pos(-2.602,1.075,-.89)
	box(-3.228,1.154,-.841,.574,.155,.382,steel,.015)
	for i in 5:
		var z := -.972+i*.065
		rod(Vector3(-3.47,1.243,z),Vector3(-2.986,1.243,z),.026,steel)
		if i>0:
			rod(Vector3(-3.432,1.272,z-.03),Vector3(-3.122,1.272,z-.03),.043,material("Sausage","#a54825"))
	box(-3.228,1.378,-.65,.574,.293,.009,GLASS)
	box(-3.228,1.542,-.83,.59,.041,.396,green)
	for x in [-3.496,-2.96]:
		cyl(x,1.377,-.668,.023,.298,steel)
	box(-3.228,1.519,-.674,.51,.016,.018,gold)
	origin.z += .91
	print_frame(15,3.15,1.682,-.137,.719,1.146,"冰咖啡   第 2 杯半价")
	for x in [2.91,3.387]:
		cyl(x,2.379,-.137,.009,.263,steel)
	for x in [-2.72,.707,2.512]:
		box(x,2.481,-2.764,.166,.044,2.65,lamp)
	box(1.81,2.12,-.596,1.512,.331,.035,panel)
	caption("鲜食便当   •   日用百货",1.81,2.12,-.572,.112)
	for x in [1.147,2.49]:
		cyl(x,2.38,-.595,.011,.25,steel)
	# A stack of small hand baskets just inside the entrance.
	for i in 6:
		box(1.245,.353+i*.062,-.37,.393,.206,.331,green,.018)
		box(1.245,.45+i*.062,-.37,.411,.018,.348,gold)
		for j in 5:
			box(1.101+j*.071,.33+i*.062,-.199,.039,.025,.009,dark)

func roast() -> void:
	shell("#843126","#e8c07e",walnut,material("RoastPlaster","#d8bd8f",0),material("RoastFloor","#b49b7a",1))
	for y in [2.655,3.531]:
		box(0,y,.211,width,.047,.026,oak)
		box(0,y,.226,width-.049,.012,.009,brass)
	letters(.06,3.09,.725,0,1.057)
	for side: float in [-1,1]:
		box(side*2.332,3.083,.226,.477,.573,.052,brass,.015)
		box(side*2.332,3.083,.254,.447,.539,.013,panel)
		caption("现炒\n现卖" if side<0 else "五香\n原味",side*2.332,3.085,.269,.158,"#f4d59d")
	# A full-width open stall. The only moving closure sits in the outer guides.
	host._entry_step(origin.x-.612,origin.x+.612,origin.z,.223)
	var canvas := material("RoastCanvas","#852f22",6)
	var flax := material("Flax","#d7b574",6)
	box(0,2.424,-.207,edge*2,.156,.336,dark)
	for i in 3:
		box(0,2.382+i*.044,-.027,edge*2,.031,.038,steel)
	for side: float in [-1,1]:
		box(side*(edge-.031),1.333,.037,.061,2.25,.109,steel)
		box(side*(edge-.031),1.333,.092,.029,2.25,.019,dark)
		rod(Vector3(side*2.584,2.208,.039),Vector3(side*2.584,2.424,.552),.022,dark)
	# Faded fabric sunshade with a hem, stitched panels and a shallow scalloped edge.
	var slope := Basis(Vector3.RIGHT,.238)
	box(0,2.511,.309,5.436,.029,.727,canvas,0.,slope)
	for i in 13:
		box((i-6)*.445,2.53,.309,.009,.007,.724,flax,0.,slope)
	for i in 12:
		var cx := (i-5.5)*.445
		box(cx,2.381,.657,.442,.12,.026,canvas)
		oval(Vector3(cx,2.326,.656),Vector3(.444,.119,.027),canvas)
		box(cx,2.349,.673,.435,.009,.004,flax)

	var rng := RandomNumberGenerator.new()
	rng.seed = 1296
	# Low divided bins at the front, raised baskets at the back. The two
	# counters leave an uninterrupted path down the middle to the stockroom.
	var goods := [
		["五香瓜子","#524032","#827263"],["椒盐花生","#b88146","#d6af76"],
		["糖炒板栗","#753415","#a94e1f"],["奶油瓜子","#ac935f","#d1b882"],
		["开心果","#ceb487","#e1ce9e"],["核桃仁","#a96632","#c08853"]]
	for side: float in [-1,1]:
		var x := side*1.593
		box(x,.552,-.791,2.057,.657,1.148,walnut)
		box(x,.56,-.198,2.03,.522,.038,canvas)
		for y in [.293,.826]:
			box(x,y,-.175,2.054,.029,.037,brass)
		box(x,.883,-.789,2.078,.058,1.199,steel,.009)
		box(x,1.011,-1.041,2.034,.199,.596,oak)
		for i in 3:
			var idx := i if side<0 else i+3
			var cx := x+(i-1)*.663
			var a := material("Roast%d"%idx,goods[idx][1],6)
			var b := material("RoastLight%d"%idx,goods[idx][2],6)
			box(cx,.571,-.165,.555,.375,.028,walnut)
			box(cx,.571,-.141,.508,.33,.021,flax)
			caption(goods[idx][0],cx,.591,-.125,.113,"#552619",Brush)
			box(cx,.472,-.127,.332,.009,.006,canvas)
			for dx in [-.241,.241]:
				rod(Vector3(cx+dx,.701,-.131),Vector3(cx+dx,.701,-.12),.016,brass)
			# Thin stainless tray lips, timber dividers and a mound of mixed kernels.
			box(cx,.948,-.247,.65,.083,.032,steel)
			for dx in [-.322,.322]:
				box(cx+dx,.978,-.49,.019,.129,.5,oak)
			var seed := idx in [0,3]
			var grain := Vector3(.019,.019,.039) if seed else Vector3(.038,.032,.05)
			_roast_heap(cx,.977,-.497,.615,.45,grain,a,b,rng,false)
			if idx==2:
				_scale(cx)
			else:
				cyl(cx,1.193,-1.052,.562,.174,oak)
				for y in [1.127,1.165,1.251,1.281]:
					cyl(cx,y,-1.052,.571,.014,walnut if y<1.28 else brass)
				_roast_heap(cx,1.273,-1.052,.523,.513,grain,b,a,rng,true)
			if idx in [1,4]:
				var angle := Basis(Vector3.BACK,-side*.52)
				var spoon := Vector3(cx,1.089,-.46)
				oval(spoon,Vector3(.133,.097,.167),steel)
				rod(spoon,spoon+angle*Vector3.UP*.22,.028,steel)
				rod(spoon+angle*Vector3.UP*.161,spoon+angle*Vector3.UP*.296,.044,walnut)
		for dx in [-.637,.596]:
			pendant(x+dx,-.886,2.068,canvas)

	_roast_kitchen()
	# Folded kraft bags, stacked stock cartons and the packing counter.
	box(1.669,.645,-2.639,1.844,.846,.738,walnut)
	box(1.669,1.099,-2.639,1.889,.067,.803,steel)
	var bag := material("KraftBag","#bc8e53",6)
	for row in 2:
		for i in 6:
			var x := .948+i*.281
			var y := 1.133+row*.696
			var z := -2.459-row*.371
			var h := rng.randf_range(.274,.374)
			box(x,y+h*.5,z,.219,h,.16,bag,.017)
			box(x,y+h,z,.212,.052,.047,oak)
			box(x,y+h*.44,z+.081,.166,.132,.006,panel)
			caption("王记",x,y+h*.44,z+.089,.069,IVORY,Brush)
	for x in [.79,2.533]:
		box(x,1.477,-2.846,.038,.771,.325,walnut)
	box(1.67,1.803,-2.846,1.83,.052,.383,oak)
	for i in 3:
		box(1.315+i*.427,.435,-3.924,.409,.43,.54,bag)
		box(1.315+i*.427,.62,-3.648,.082,.069,.011,flax)
	print_frame(11,.039,1.639,-4.894,1.415,1.663,"现 炒 糖 板 栗")
	box(.03,2.218,-1.971,1.481,.24,.052,walnut)
	caption("营业时间  "+host._active_shop.hours_text,.03,2.217,-1.938,.104)
	for x in [-.596,.657]:
		cyl(x,2.418,-1.971,.012,.237,steel)

func _roast_heap(x: float,y: float,z: float,w: float,d: float,grain: Vector3,
		base: String,highlight: String,rng: RandomNumberGenerator,basket: bool) -> void:
	# Fill the tray to its corners. Concentric rings of kernels settle
	# into a low uneven mound, tapering into the rim of a round basket.
	if basket:
		cyl(x,y,z,d,.038,base)
	else:
		box(x,y-.018,z,w,.055,d,base)
	var peak := rng.randf_range(.093,.151)
	var offset := Vector2(rng.randf_range(-.041,.041),rng.randf_range(-.029,.029))
	var core := CylinderMesh.new()
	core.top_radius = .035
	core.bottom_radius = .5
	core.height = 1.
	core.radial_segments = 16
	core.rings = 0
	host.mesh_batch(core,"BulkCore",origin+Vector3(x+offset.x*.5,y+peak*.46,z+offset.y*.5),
		base,Basis.from_scale(Vector3(w*.95,peak*.92,d*.95)))
	var rings := 13 if grain.x<.025 else 9
	for ring in rings+1:
		var count := maxi(1,roundi(TAU*ring))
		for i in count:
			var angle := (i+rng.randf_range(-.32,.32))*TAU/count+ring*.118
			var r := (ring+rng.randf_range(-.24,.24))/(rings+.25)
			var run := Vector2(cos(angle),sin(angle))
			if not basket:
				run /= maxf(absf(run.x),absf(run.y))
			var uv := run*Vector2(w-.028,d-.028)*r*.5+offset*(1.-r)
			var level := peak*pow(1.-r,1.13)+rng.randf_range(-.008,.009)
			var p := Vector3(x+uv.x,y+level+.016,z+uv.y)
			oval(p,grain*rng.randf_range(.89,1.17),base if rng.randf()<.63 else highlight,rng.randf()*PI)

func _scale(x: float) -> void:
	# Stainless weighing tray, raised customer display and keypad.
	box(x,1.188,-1.053,.496,.151,.405,porcelain,.019)
	box(x,1.282,-1.053,.524,.049,.399,steel,.009)
	cyl(x-.203,1.407,-1.244,.031,.518,steel)
	box(x-.071,1.673,-1.234,.437,.177,.07,porcelain,.014)
	box(x-.071,1.673,-1.194,.395,.119,.014,dark)
	caption("0.000  kg",x-.071,1.674,-1.183,.072,"#afcd83")
	for i in 6:
		box(x-.121+i*.052,1.191,-.847,.041,.033,.009,dark)

func _roast_kitchen() -> void:
	var iron := material("SeasonedIron","#363330",5)
	box(-1.639,.711,-2.772,1.776,.981,1.192,steel,.024)
	box(-1.639,1.219,-2.772,1.84,.062,1.225,iron)
	for x in [-2.06,-1.205]:
		box(x,.702,-2.158,.763,.773,.035,iron)
		for i in 5:
			box(x,.487+i*.066,-2.131,.592,.027,.022,steel)
		rod(Vector3(x,.976,-2.158),Vector3(x,.976,-2.087),.084,steel)
	# Wide iron roasting pan with radial stirring paddles under the flue.
	for i in 4:
		cyl(-1.645,1.271+i*.045,-2.772,.988+i*.06,.062,iron)
	cyl(-1.645,1.461,-2.772,1.193,.036,steel)
	cyl(-1.645,1.476,-2.772,1.134,.021,iron)
	cyl(-1.645,1.562,-2.772,.119,.181,steel)
	for side: float in [-1,1]:
		var tip := Vector3(-1.645+side*.431,1.587,-2.772+side*.202)
		rod(Vector3(-1.645,1.587,-2.772),tip,.04,steel)
		rod(tip,tip-Vector3.UP*.101,.073,walnut)
	rod(Vector3(-1.924,1.483,-2.75),Vector3(-2.214,1.948,-2.49),.036,oak)
	cyl(-1.645,2.42,-2.772,.392,.28,steel)
	var hood := CylinderMesh.new()
	hood.top_radius = .233
	hood.bottom_radius = .914
	hood.height = .319
	hood.radial_segments = 4
	hood.rings = 0
	host.mesh_batch(hood,"RoastHood",origin+Vector3(-1.645,2.165,-2.772),steel,
		Basis(Vector3.UP,PI*.25).scaled(Vector3(1.384,1.,.954)))
	box(-1.645,2.008,-2.772,1.83,.081,1.284,steel)
	box(-1.645,1.96,-2.216,1.53,.016,.073,lamp)

func apparel() -> void:
	var bronze := material("Bronze","#84613d",9)
	var linen := material("LinenPlaster","#d5c7b2",0)
	shell("#c7baa5","#45352d",bronze,linen,material("PaleOak","#b59776",5),.95,.19)
	letters(0,3.183,.563,520,1.247)
	caption("J I N Y A N    •    C O L L E C T I O N",0,2.784,.209,.111,"#493221")
	for x in [-1.986,1.986]:
		box(x,3.086,.207,.733,.018,.015,bronze)
	entry(1.43,.14)
	for x in [-1.46,0.,1.46]:
		box(x,3.621,.395,.035,.031,.449,bronze)
		box(x,3.586,.598,.29,.078,.121,bronze,.012,Basis(Vector3.RIGHT,.36))
		box(x,3.548,.569,.246,.016,.091,lamp)
		var wash: SpotLight3D = host.storefront_wash(host.section,origin+Vector3(x,3.524,.574),
			Vector3(0,-.54,-.392),Color("#ffebcb"),1.46)
		wash.spot_angle = 65
		host._active_shop.lights.append({"light":wash,"energy":.34})
	for side: float in [-1,1]:
		var x := side*1.615
		window(minf(side*edge,side*.727),maxf(side*edge,side*.727),.363)
		box(x,.323,-.642,1.697,.203,1.043,linen)
		box(x,.323,-.114,1.693,.092,.027,bronze)
		box(x,.428,-.661,1.69,.01,.968,porcelain)
		host._display_mannequin(origin+Vector3(x-side*.171,.429,-.611),0 if side<0 else 1)
		host._clothes_rail(origin.x+side*2.042,origin.z-4.544,origin.z-1.37,1 if side<0 else 3)
		box(x,2.485,-.692,1.62,.041,.052,dark)
		for dx in [-.523,0.,.523]:
			cyl(x+dx,2.386,-.692,.101,.161,bronze)
			cyl(x+dx,2.303,-.692,.083,.008,lamp)
		var spotlight: SpotLight3D = host.storefront_wash(host.section,origin+Vector3(x,2.269,-.25),
			Vector3(-side*.17,-1.,-.45),Color("#ffe8cf"),2.88)
		spotlight.spot_angle = 32
		host._active_shop.lights.append({"light":spotlight,"day":1.18,"energy":1.86})
	# Linen curtain in a recessed fitting booth with a brass header.
	box(.957,1.34,-4.485,1.088,2.23,.96,walnut)
	for i in 16:
		cyl(.484+i*.063,1.249,-3.928,.091,1.95,material("Drape","#86675e",6))
	box(.957,2.291,-3.898,1.097,.189,.103,bronze)
	caption("试 衣 间",.957,2.291,-3.836,.086)
	print_frame(14,-.697,1.508,-4.887,1.151,1.775,"J I N Y A N")
	box(-.795,.672,-2.901,1.261,.921,.626,linen)
	box(-.795,1.146,-2.901,1.292,.046,.65,bronze)
	register_pos(-.88,1.169,-2.84)
	for i in 3:
		var x := [2.077,2.047,-2.035][i] as float
		var y := [.626,.931,.65][i] as float
		var z := [-.42,-.838,-.535][i] as float
		var leather := [walnut,bronze,dark][i] as String
		if i == 1:
			box(x,.581,z,.413,.308,.401,linen)
		box(x,y-.062,z,.342,.252,.147,leather,.029)
		box(x,y-.016,z+.079,.281,.016,.012,brass)
		for j in 10:
			var a := j*PI/10.
			var p := Vector3(x,y+.044,z)
			rod(p+Vector3(.085*cos(a),.135*sin(a),0),p+Vector3(.085*cos(a+.315),.135*sin(a+.315),0),.014,leather)
	for i in 2:
		var x := -.421+i*.842
		box(x,.812,-1.814,.789,.061,.634,oak)
		for dx in [-.309,.309]:
			box(x+dx,.512,-1.814,.039,.581,.484,bronze)
		for j in 4:
			box(x,.871+j*.066,-1.814,.416,.065,.327,"Merchandise%d"%((j+2*i)%7),.023)
