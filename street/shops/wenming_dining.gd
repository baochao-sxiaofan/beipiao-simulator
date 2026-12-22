@tool
extends "res://street/shops/wenming.gd"

func fit_out() -> void:
	match tenant:
		"huaiyang": restaurant()
		"hotpot": hotpot()
		"diner": diner()

func restaurant() -> void:
	var slate := material("JadeSlate","#263e3c",10)
	var elm := material("SmokedElm","#523528",5)
	var silk := material("TeaSilk","#d1b788",6)
	var stone := material("Travertine","#bcb29d",10)
	var jade := material("Upholstery","#416459",6)
	room(linen,stone,elm)
	frame=elm
	portal(0,1.035,elm,"午市  /  晚市     10:00 – 24:00")
	panel=lit("Jade","#213b38",11,0.,.24)
	face=lit("Gold","#dab677",9,0.,1.661)
	title="淮 阳 楼"
	box(0,3.451,.015,width-.063,1.54,.408,stone)
	box(0,3.456,.237,width-.114,1.31,.095,slate)
	for y in [2.754,4.137]:
		box(0,y,.291,width-.091,.033,.066,brass)
	for s: float in [-1,1]:
		# Set back the outer tables behind screens. The centre stays open to reception.
		for x: float in [2.53,7.332]:
			box(x*s,1.521,.019,.504,2.749,.364,stone)
			box(x*s,1.531,.213,.394,2.684,.042,slate)
			for d: float in [-.163,.163]:
				box(x*s+d,1.531,.245,.022,2.573,.029,brass)
			box(x*s,1.844,.282,.171,.724,.141,bronze,.012)
			box(x*s,1.844,.356,.142,.645,.018,lamp)
			for y in [1.566,2.122]: box(x*s,y,.371,.169,.024,.042,brass)
		pane(4.94*s-2.16,4.94*s+2.16,elm,.58)
		pane(1.695*s-.585,1.695*s+.585,elm,.4)
		for j in 2:
			var x := (3.16+j*3.55)*s
			for i in 6:
				box(x+(i-2.5)*.112,1.654,.028,.036,2.114,.105,elm)
			# Pleated silk drapes inside each upstairs salon.
			for i in 10:
				box(x+(i-4.5)*.068,5.267,-.244+.045*(i%2),.075,1.98,.108,silk,.015)
		for i in 28:
			box((2.86+i*.17)*s,3.45,.306,.034,1.195,.061,elm)
		box(4.984*s,3.448,.36,2.15,.428,.096,slate)
		caption("精 品 淮 扬 菜" if s<0 else "二 楼 雅 间",4.984*s,3.45,.419,.209,"#dfc695")
		# Bronze circular tracery set against warm plaster.
		ring(4.89*s,1.671,.065,.955,.041,brass)
		box(s*1.662,.616,-.566,.501,.752,.493,elm,.022)
		vase(s*1.662,1.001,-.566,2,false)
		footprint(s*1.662,-.566,.501,.493)
		for j in 2:
			var z := -1.751-j*3.17
			banquet(s*4.894,z,elm,jade)
			chandelier(s*4.894,2.434,z,3.291)
			light(s*4.894,2.182,z,"#ffe2b5",1.527,3.59,.52)
		for x: float in [2.32,7.32]:
			box(x*s,1.665,-3.386,.099,2.82,1.84,elm)
		for i in 12:
			box(s*2.32,1.717,-3.333+(i-5.5)*.132,.131,2.88,.031,brass)
		box(s*4.885,1.807,-6.558,3.014,1.994,.068,elm)
		photo(12 if s<0 else 14,s*4.885,1.807,-6.516,2.93,1.91)
		for x in [2.32,7.32]:
			footprint(s*x,-3.386,.141,1.84)
	box(0,3.461,.29,5.102,1.309,.172,elm,.029)
	box(0,3.461,.381,4.956,1.245,.034,brass)
	box(0,3.461,.402,4.908,1.197,.034,panel)
	letters(0,3.465,.923,0,1.087,.425)
	box(1.979,3.348,.451,.243,.438,.066,host.wm.hp_lacquer_red)
	caption("淮\n扬",1.979,3.35,.49,.126,IVORY,Brush)
	box(0,2.73,.389,5.51,.145,1.06,elm)
	box(0,2.641,.793,5.258,.026,.07,lamp)
	light(0,2.386,.513,"#ffdfa6",1.044,3.89,.083)
	# Reception island, backlit landscape and timber moon frame.
	box(0,1.765,-6.521,4.274,2.85,.109,elm)
	photo(13,0,1.79,-6.454,4.079,2.677)
	ring(0,1.79,-6.335,1.263,.079,brass)
	box(0,.74,-4.277,2.741,1.,.781,slate,.044)
	box(0,1.259,-4.277,2.803,.067,.824,linen,.018)
	box(0,.405,-3.882,2.637,.034,.035,brass)
	caption("淮 阳 楼",0,.847,-3.872,.214,"#ddbf85",Brush)
	vase(-.951,1.301,-4.211,0,true)
	till(.675,1.294,-4.309)
	footprint(0,-4.277,2.803,.824)
	globe_lamp(0,2.583,-3.764,.491)
	light(0,2.55,-4.142,"#ffe3b8",1.404,4.257,.55)
	print_frame(10,1.77,1.574,.043,.718,.917,"清炖蟹粉狮子头")
	# Private rooms on the second storey.
	box(0,4.254,-.022,15.26,.19,.33,elm)
	box(0,6.458,-.022,15.26,.417,.339,slate)
	for x: float in [-5.2,0,5.2]:
		host._framed_glass(origin.x+x-2.447,origin.x+x+2.447,4.30,6.26,origin.z-.01,elm)
		host._add_lit_window_panel(tenant,origin+Vector3(x,5.269,-1.576),Vector3(4.93,1.954,.084),
			Color("#d6b484"),Color("#443a33"),.363)
		for h: float in [4.708,6.031]:
			box(x,h,.028,4.918,.05,.081,elm)
		for d: float in [-2.536,-1.174,1.174,2.536]:
			box(x+d,5.29,.041,.128,1.96,.141,elm)
		chandelier(x,5.68,-.736,6.424)
		box(x,4.512,-.668,2.11,.463,.657,elm)
		vase(x+.31,4.752,-.704,0,false)

func ring(x: float,y: float,z: float,r: float,d: float,key: String) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius=r-d*.5
	mesh.outer_radius=r+d*.5
	mesh.rings=64
	mesh.ring_segments=8
	host.primitive(mesh,origin+Vector3(x,y,z),key,Vector3(PI*.5,0,0))

func chandelier(x: float,y: float,z: float,ceiling: float) -> void:
	cyl(x,(ceiling+y)*.5,z,.031,ceiling-y,bronze)
	cyl(x,y,z,.791,.229,lamp)
	for h in [-.124,.124]:
		cyl(x,y+h,z,.815,.03,brass)
	for i in 24:
		var t := i*TAU/24.
		cyl(x+.398*sin(t),y,z+.398*cos(t),.014,.244,brass)
	cyl(x,y-.151,z,.113,.106,bronze)

func banquet(x: float,z: float,elm: String,jade: String) -> void:
	cyl(x,.321,z,.71,.143,elm)
	cyl(x,.63,z,.395,.618,elm)
	cyl(x,.947,z,1.675,.091,walnut)
	cyl(x,.995,z,1.684,.023,brass)
	cyl(x,1.029,z,1.695,.048,porcelain)
	cyl(x,1.07,z,.871,.021,jade)
	cyl(x,1.085,z,.886,.011,GLASS)
	vase(x,1.095,z,2,true)
	footprint(x,z,1.61,1.61)
	for i in 6:
		var a := TAU*i/6.
		var b := Basis(Vector3.UP,a)
		var p := Vector3(x,0,z)+b*Vector3.BACK*1.086
		footprint(p.x,p.z,.469,.514)
		for dx in [-.177,.177]:
			for dz in [-.157,.157]:
				var leg: Vector3 = p+b*Vector3(dx,.45,dz)
				cyl(leg.x,.453,leg.z,.042,.433,elm)
		box(p.x,.694,p.z,.476,.102,.465,jade,.037,b)
		var back := p+b*Vector3(0,.924,.218)
		box(back.x,back.y,back.z,.454,.478,.067,elm,.027,b)
		box(back.x,back.y,back.z,.399,.394,.081,jade,.025,b)
		var setting := Vector3(x,0,z)+b*Vector3.BACK*.637
		cyl(setting.x,1.065,setting.z,.256,.029,linen)
		cyl(setting.x,1.084,setting.z,.231,.02,porcelain)
		cyl(setting.x,1.124,setting.z,.128,.071,porcelain)
		var cup := setting+b*Vector3(.17,0,-.076)
		cyl(cup.x,1.096,cup.z,.078,.087,porcelain)
		for u: float in [-.153,-.172]:
			var stick := setting+b*Vector3(u,0,0)
			box(stick.x,1.067,stick.z,.008,.01,.236,elm,0.,b)

func hotpot() -> void:
	var wood: String = host.wm.hotpot_wood
	frame=wood
	hotpot_seating()
	title="重庆桥洞火锅"
	panel=lit("Board","#60231b",5,0.,.372)
	face=lit("Lettering","#e3c48b",9,0.,1.73)
	# Suspended timber plaque above the gate canopy.
	box(-2.6,4.018,.254,5.276,1.273,.32,wood,.042)
	box(-2.6,4.018,.427,5.098,1.147,.047,brass,.017)
	box(-2.6,4.018,.46,5.036,1.081,.047,panel)
	letters(-2.6,4.097,.701,0,1.05,.489)
	caption("川 渝 老 灶     ·     营 业 至 凌 晨 两 点",-2.6,3.643,.493,.134,"#f5d9a1")
	for s: float in [-1,1]:
		for y: float in [3.593,4.442]:
			rod(Vector3(-2.6+s*2.402,y,.489),Vector3(-2.6+s*2.402,y,.52),.073,brass)
		for j in 2:
			var x := -2.6+s*(1.513+j*.816)
			host._add_hotpot_lantern(origin+Vector3(x,2.515,1.013),Vector3(1.34,1.079,1.34),3.38 if j else 3.055)
		var cx := -2.6+s*1.313
		box(cx,1.413,.171,.304,1.876,.059,panel)
		caption("牛\n油\n红\n汤" if s<0 else "手\n切\n鲜\n肉",cx,1.40,.211,.198,"#f4d294",Brush)
	for b: int in [0,2,3]:
		var x := (b-1.5)*5.2
		for i in 4:
			var delta := (i-1.5)*1.133
			host._add_hotpot_lantern(origin+Vector3(x+delta,2.302,.711),Vector3(1.216,.953,1.216),3.04 if i in [0,3] else 2.811)
		box(x,3.404,.086,5.186,.616,.153,wood)
		for j in 19:
			box(x+(j-9)*.263,3.442,.19,.055,.546,.058,host.wm.hp_wood_dark)
		box(x,3.441,.235,2.658,.463,.086,panel)
		caption({0:"山 城 老 灶",2:"鲜 切 黄 牛 肉",3:"九 宫 格 红 锅"}[b],x,3.438,.287,.288,"#f7d598",Brush)
	# Brick dado, framed menu photographs and a working-height cashier station.
	box(0,1.814,-6.623,20.025,3.139,.101,material("GreyBrick","#766a5a",15))
	for i in 8:
		var x := -8.992+i*2.557
		box(x,1.835,-6.543,.146,3.148,.112,wood)
		if i in [0,1,5,6]:
			print_frame(8+i%2,x+1.25,1.86,-6.44,1.617,1.751,"招牌牛油锅" if i%2==0 else "鲜切牛肉")
	for y in [.438,1.,2.908]:
		box(0,y,-6.512,20.1,.097,.083,wood)
	for x: float in [-9.84,-5.2,0.,5.2,9.84]:
		box(x,3.183,-3.394,.137,.222,6.642,wood)
	for pos: Vector2 in Layout.HOTPOT_TABLES:
		var x := pos.x-origin.x
		var z := pos.y-origin.z
		cyl(x,2.873,z,.027,.991,bronze)
		cyl(x,2.373,z,.557,.245,lamp)
		for y in [2.243,2.511]: cyl(x,y,z,.601,.044,wood)
		for i in 14:
			cyl(x+.279*cos(i*TAU/14),2.373,z+.279*sin(i*TAU/14),.013,.241,wood)
	box(-3.01,.718,-5.107,2.845,.957,.744,wood,.019)
	for i in 24:
		box(-4.312+i*.113,.726,-4.725,.049,.82,.053,host.wm.hp_timber_warm)
	box(-3.01,1.234,-5.107,2.96,.089,.805,linen,.012)
	footprint(-3.01,-5.107,2.96,.805)
	till(-3.83,1.288,-5.061)
	vase(-2.18,1.283,-5.077,0,true)
	box(-3.02,.784,-4.663,.921,.32,.065,panel)
	caption("迎 宾 台",-3.02,.784,-4.622,.176,IVORY,Brush)
	for x: float in [-7.8,2.6,7.8]:
		light(x,2.206,-2.391,"#ffd2a1",1.758,4.7,.56)
	light(-2.6,2.38,.55,"#ffbe84",1.481,3.941,.14)
	light(-1.73,2.637,-4.749,"#ffdcab",1.751,4.674,.64)
	# Shallow light pools just below the lanterns.
	for x: float in [-7.8,2.6,7.8]:
		light(x,2.219,.976,"#ff9564",1.158,3.586,.072)

func diner() -> void:
	var wood: String = host.wm.diner_wood
	var cedar: String = host.wm.diner_pine
	var trim: String = host.wm.diner_dark
	# Sightline through the sliding lattice. Retain the existing door-only interaction.
	box(0,1.681,-6.63,width-.49,2.92,.204,wood)
	box(0,2.936,-3.288,width-.49,.196,6.548,trim)
	for x: float in [-2.327,2.327]:
		box(x,1.661,-3.31,.156,2.849,6.582,cedar)
	box(0,.721,-2.758,4.14,.97,.64,trim)
	box(0,1.227,-2.758,4.217,.092,.751,cedar,.018)
	for i in 5:
		var x := (i-2)*.808
		cyl(x,.526,-1.957,.093,.574,trim)
		host._cylinder(origin+Vector3(x,.821,-1.957),.203,.095,wood)
		cyl(x,1.321,-2.68,.101,.114,porcelain)
		cyl(x+.171,1.294,-2.694,.156,.024,bronze)
		if i%2==0: globe_lamp(x,2.136,-2.689,.258,2.85)
	box(0,.689,-5.471,4.36,.91,.751,steel)
	box(0,1.361,-5.451,1.609,.342,.609,bronze,.018)
	for i in 9:
		box((i-4)*.16,1.544,-5.465,.027,.026,.571,steel)
	for x: float in [-.602,0,.602]:
		rod(Vector3(x,1.285,-5.134),Vector3(x,1.285,-5.098),.079,steel)
		cyl(x,1.645,-5.462,.365,.183,steel)
		cyl(x,1.744,-5.462,.382,.017,porcelain)
		cyl(x,1.775,-5.462,.055,.046,bronze)
	box(0,2.421,-5.559,1.912,.473,.842,steel,.044)
	for s: float in [-1,1]:
		for j in 3:
			box(1.58*s,1.285+j*.408,-6.272,1.167,.05,.451,trim)
			for k in 6:
				var x := s*1.58+(k-2.5)*.175
				cyl(x,1.417+j*.408,-6.182,.098,.231,host.wm.florist_green if k%2 else walnut)
				cyl(x,1.552+j*.408,-6.182,.044,.103,bronze)
				cyl(x,1.399+j*.408,-6.182,.101,.103,paper)
	box(1.62,1.406,.082,.654,.812,.038,trim)
	photo(11,1.62,1.38,.11,.614,.554)
	caption("豚骨拉面  ¥28",1.62,1.729,.112,.073)
	for k in 6:
		var x := -1.598+k*.623
		box(x,2.531,-3.5,.524,.444,.037,cedar,.007)
		for d in [-.165,.165]:
			cyl(x+d,2.807,-3.503,.013,.185,bronze)
		caption(["拉面","烧鸟","小串","清酒","寿喜锅","鸡腿饭"][k],x,2.519,-3.477,.111,INK,Brush)
	for i in 3:
		var x := -1.631+1.653*i
		box(x,4.165,.631,.136,.021,.105,lamp)
		globe_lamp(x,5.545,-.64,.295,6.534)
	light(.1,2.383,-2.426,"#ffcd91",1.581,3.66,.47)
	light(-.1,2.167,-4.63,"#ffebbe",1.2,3.481,.42)
	light(-.56,2.355,.695,"#ffcc90",.934,3.126,.08)
	light(1.786,2.323,.477,"#ffbe7e",.635,2.757,.035)


func hotpot_seating() -> void:
	# Dark tile joints run continuously beneath the islands and the cashier aisle.
	var grout := material("Grout","#45403b",10)
	for j in 25:
		box((j-12)*.8,.241,-3.32,.008,.004,6.427,grout)
	for j in 8:
		box(0,.241,-.57-j*.8,20.09,.004,.008,grout)
	# Framed calligraphy sits above the outer booths, between timber pilasters.
	var brick := material("SideBrick","#796655",15)
	for side: float in [-1,1]:
		var yaw := -side*PI*.5
		box(side*10.034,1.786,-3.37,.082,3.135,6.394,brick)
		for z: float in [-.385,-3.425,-6.442]:
			box(side*9.941,1.813,z,.142,3.171,.132,walnut)
			box(side*9.846,2.119,z,.142,.536,.203,lamp,.022)
			for dy: float in [-.272,.272]: box(side*9.846,2.119+dy,z,.193,.041,.247,bronze)
		for i in 2:
			var z := -1.874-i*3.07
			box(side*9.956,2.146,z,.089,.827,2.028,walnut,.017)
			box(side*9.906,2.146,z,.019,.725,1.921,brass)
			box(side*9.892,2.146,z,.021,.694,1.897,host.wm.hp_lacquer_red)
			caption(["山 城 味 道","麻 辣 鲜 香","手 切 黄 牛","老 灶 慢 熬"][i+int(side>0)*2],side*9.874,2.156,z,.264,"#e9c995",Brush,yaw)
	var leather := material("OxbloodLeather","#82362b",11)
	var piping := material("SaddlePiping","#aa5f40",11)
	var wood: String = host.wm.hp_wood_dark
	for i in Layout.HOTPOT_TABLES.size():
		var p := Layout.HOTPOT_TABLES[i]-Vector2(origin.x,origin.z)
		# Small service numbers, with a brass foot and a red enamel face.
		var tag := p+Vector2(.547,-.382)
		box(tag.x,1.016,tag.y,.162,.018,.077,brass,.006)
		box(tag.x,1.101,tag.y,.159,.168,.021,wood,.009)
		box(tag.x,1.103,tag.y+.012,.142,.146,.008,host.wm.hp_lacquer_red)
		caption("%02d"%(i+1),tag.x,1.106,tag.y+.018,.079,"#f1d49e")
		if i>=Layout.HOTPOT_BOOTHS: continue
		for side: float in [-1,1]:
			var z := p.y+side*.928
			box(p.x,.41,z,1.78,.34,.515,wood)
			box(p.x,.55,z-side*.259,1.73,.018,.014,brass)
			box(p.x,.912,z+side*.293,1.874,1.343,.085,wood,.022)
			box(p.x,1.59,z+side*.293,1.935,.057,.119,walnut,.015)
			box(p.x,1.529,z+side*.293,1.87,.014,.097,brass)
			# Recessed panel on the aisle side of each sofa back.
			box(p.x,1.034,z+side*.338,1.694,.796,.021,walnut)
			for dx: float in [-.864,0.,.864]:
				box(p.x+dx,1.035,z+side*.351,.031,.84,.024,wood)
			for y: float in [.62,1.45]:
				box(p.x,y,z+side*.352,1.756,.032,.023,wood)
			for u: float in [-.446,.446]:
				box(p.x+u,.635,z,.893,.136,.536,leather,.047)
				box(p.x+u,.635,z-side*.267,.839,.008,.008,piping)
			for k in 8:
				var x := p.x+(k-3.5)*.222
				box(x,1.065,z+side*.195,.222,.795,.137,leather,.04,Basis(Vector3.RIGHT,side*.084))
				box(x,1.11,z+side*.128,.021,.021,.019,piping,.008)
	# Offset short side screens towards one bank so the aisle on the other side stays clear.
	for i: int in [0,2,4,6,8,10]:
		var p := Layout.HOTPOT_TABLES[i].lerp(Layout.HOTPOT_TABLES[i+1],.5)
		if i<8: p.x += .386 if i<4 else -.386
		hotpot_screen(p,1.482,PI*.5)
	for i: int in [8,9]:
		hotpot_screen(Layout.HOTPOT_TABLES[i].lerp(Layout.HOTPOT_TABLES[i+2],.5),1.576,0.)
	for i: int in [9,11]:
		hotpot_screen(Layout.HOTPOT_TABLES[i]+Vector2(1.42,0),1.601,PI*.5)

func hotpot_screen(pos: Vector2,length: float,yaw: float) -> void:
	var b := Basis(Vector3.UP,yaw)
	var at := Vector3(pos.x,0.,pos.y)
	var wood: String = host.wm.hp_wood_dark
	var warm: String = host.wm.hp_timber_warm
	host.block(at+Vector3.UP*.717,Vector3(length,.954,.066),wood,b)
	host.block(at+Vector3.UP*.755,Vector3(length-.17,.723,.079),warm,b)
	for side: float in [-1,1]:
		host.block(at+b.x*side*length*.5+Vector3.UP*.947,Vector3(.085,1.414,.094),wood,b)
		host.block(at+b.x*side*length*.5+Vector3.UP*1.608,Vector3(.09,.028,.10),brass,b)
	for y: float in [1.182,1.605]:
		host.block(at+Vector3.UP*y,Vector3(length+.136,.055,.111),wood,b)
		host.block(at+Vector3.UP*(y-.016),Vector3(length-.086,.012,.115),brass,b)
	for j in 7:
		var base := at+b.x*((j-3)*(length-.08)/7.)
		host.block(base+Vector3.UP*.755,Vector3(.024,.73,.091),wood,b)
		for side: float in [-1,1]:
			host.block(base+b.x*.066*side+Vector3.UP*1.387,Vector3(.024,.38,.035),warm,b)
		host.block(base+Vector3.UP*1.387,Vector3(.142,.023,.035),warm,b)
