@tool
extends "res://street/shops/wenming.gd"

func fit_out() -> void:
	match tenant:
		"phone": showroom()
		"bakery": bakery()
		"coffee": coffee()
		"florist": florist()
		"corner": bookshop()

func florist() -> void:
	var green: String = host.wm.florist_green
	room(linen,material("FlowerTile","#8f8775",1),green)
	shopfront(green,"每日营业   10:00 – 22:00")
	fascia("听风花语","#355a4e","#e5dac1",.56,0,"F L E U R S    ·    鲜 花 花 艺")
	# Piped canvas, shallow falls and hinged stays above a clear centre aisle.
	for i in 17:
		var x := (i-8)*.292
		var cloth: String = host.wm.florist_awning if i%2==0 else material("Sailcloth","#d8cab0",6)
		box(x,2.553,.532,.292,.04,1.036,cloth,0.,Basis(Vector3.RIGHT,.21))
		box(x,2.392,1.037,.291,.123,.033,cloth)
		oval(Vector3(x,2.34,1.037),Vector3(.292,.136,.035),cloth)
	for s: float in [-1,1]:
		rod(Vector3(s*2.29,2.02,.05),Vector3(s*2.29,2.43,1.033),.029,green)
		for j in 2:
			var z := .775-.39*j
			var y := .255+.287*j
			box(s*1.73,y-.049,z,1.22,.097,.391,oak,.012)
			if j: box(s*1.73,.30,z,1.16,.30,.346,walnut)
			for k in 3:
				vase(s*(1.33+k*.41),y,z,k+2*j+int(s)+1,true)
		footprint(s*1.73,.59,1.24,.803)
		box(1.71*s,.59,-.65,1.218,.7,.645,green)
		for k in 3:
			vase(s*(1.31+.4*k),.95,-.55,k+2,true)
		footprint(s*1.71,-.65,1.218,.645)
		for j in 3:
			box(s*2.08,.54+j*.855,-4.27,.49,.055,3.68,oak)
			for k in 7:
				vase(s*2.08,.57+j*.855,-2.74-.502*k,k+j,j!=2)
		footprint(s*2.08,-4.27,.52,3.68)
		globe_lamp(1.59*s,2.051,-.705,.32)
	print_frame(15,0,1.96,-6.56,1.79,1.96,"四 季 花 事")
	box(.2,.73,-4.91,2.49,.98,.69,green,.022)
	box(.2,1.233,-4.91,2.56,.049,.72,oak)
	till(-.45,1.26,-4.91)
	vase(.965,1.26,-4.85,4,true)
	footprint(.2,-4.91,2.56,.72)
	light(0,2.26,.52,"#ffdfbd",1.42,3.29,.14)
	light(0,2.69,-3.25,"#fff0d7",1.36,4.65,.52)

func bakery() -> void:
	var navy := material("NavyEnamel","#192e44",5)
	room(material("BakerWall","#d8cbb8",1),linen,navy)
	shopfront(navy,"OPEN   10:00 – 21:00")
	fascia("BREAD  SHOW","#213955","#e5dcc9",.46,740,"现 烤 面 包     ·     手 作 甜 点")
	side_blade(edge,"现烤\n面包",panel)
	for s: float in [-1,1]:
		# Wheat ears in brass set into the fascia.
		for i in 5:
			var x := 2.41*s
			var y := 2.978+i*.092
			for d: float in [-1,1]:
				rod(Vector3(x,y,.245),Vector3(x+d*.119,y+.107,.245),.046,brass)
			cyl(x,y,.246,.016,.122,brass)
		var cx := s*2.04
		globe_lamp(cx,2.217,-.775,.303)
		light(cx,2.245,-1.2,"#ffe5c1",1.33,3.67,.50)
		# Ventilated oak display plinth, shelf lighting, sliding glass doors.
		box(cx,.494,-.809,1.964,.486,.833,oak,.024)
		footprint(cx,-.809,1.964,.833)
		for i in 20:
			box(cx+(i-9.5)*.091,.464,-.386,.017,.318,.021,walnut)
		for d: float in [-1,1]:
			box(cx+d*.951,1.101,-.817,.024,.793,.824,navy)
		for j in 3:
			var y := .721+j*.266
			box(cx,y,-.821,1.897,.036,.79,porcelain)
			box(cx,y,-.417,1.887,.025,.02,brass)
			box(cx,y+.233,-.514,1.865,.017,.024,lamp)
			for k in 4:
				var x := cx+(k-1.5)*.445
				box(x,y+.026,-.76,.381,.018,.51,walnut,.008)
				if s>0:
					cake(x,y+.038,-.718,k+j)
				else:
					for a in 2:
						loaf(x,y+.038,-.608-.241*a,(j+k)%3)
		box(cx,1.519,-.82,1.961,.054,.865,navy,.009)
		box(cx,1.128,-.40,1.883,.77,.009,GLASS)
		box(cx,1.128,-.389,.024,.77,.017,brass)
		box(cx,.501,-.365,1.276,.215,.031,navy,.009)
		caption("红丝绒切块   ¥22" if s>0 else "黄油可颂   ¥12",cx,.501,-.343,.109)
	for i in 3:
		var x := (i-1)*1.919
		print_frame([4,5,4][i],x,2.27,-6.54,1.48,1.242,["海盐卷    ¥9","红丝绒    ¥22","黄油可颂    ¥12"][i])
		globe_lamp(x,2.305,-3.665,.257)
	for side: float in [-1,1]:
		box(side*2.369,1.398,-6.05,.802,.496,.66,steel,.017)
		box(side*2.369,1.384,-5.709,.717,.318,.035,dark,.01)
		box(side*2.369,1.612,-5.685,.575,.029,.056,steel)
	box(0,.694,-6.046,5.87,.91,.946,walnut)
	footprint(0,-6.046,5.87,.956)
	for s: float in [-1,1]:
		box(s*2.825,1.455,-3.655,.502,2.406,3.101,walnut)
		footprint(s*2.825,-3.655,.502,3.101)
		for j in 4:
			var y := .674+j*.462
			box(s*2.44,y,-3.65,.496,.055,3.06,oak)
			for i in 10:
				loaf(s*2.424,y+.028,-2.355-i*.287,(i+j)%3)
		footprint(s*2.44,-3.65,.496,3.06)
	# Clerk has a clear lane behind the cash desk.
	box(.4,.701,-3.175,2.68,.90,.774,navy,.028)
	box(.4,1.172,-3.175,2.737,.057,.82,linen,.014)
	footprint(.4,-3.175,2.737,.82)
	till(.05,1.201,-3.175)
	for i in 6:
		box(1.31,1.227+.051*i,-3.153,.43,.036,.28,oak,.011)
	caption("收银   /   PICK UP",.4,.798,-2.776,.135)
	light(0,2.659,-4.487,"#ffe2b3",1.58,4.88,.68)

func cake(x: float,y: float,z: float,k: int) -> void:
	var sponge := material("Cocoa","#633825",6) if k%2 else material("RedVelvet","#97372e",6)
	var cream := material("Cream","#f3e3c9",6)
	cyl(x,y+.012,z,.312,.021,brass)
	for i in 4:
		cyl(x,y+.036+i*.032,z,.275,.032,sponge if i%2==0 else cream)
	for i in 7:
		var a := TAU*i/7.
		oval(Vector3(x+.09*cos(a),y+.169,z+.09*sin(a)),Vector3(.045,.055,.042),host.wm.petal_rose if (i+k)%2 else cream)

func loaf(x: float,y: float,z: float,k: int) -> void:
	var toast := material("Toast","#b36829",6)
	var honey := material("Glaze","#da9442",6)
	if k==0:
		for i in range(-3,4):
			var r := .128-absf(i)*.021
			oval(Vector3(x+i*.04,y+r*.46,z+i*i*.008),Vector3(.078,r,r*1.33),toast if i%2 else honey,i*.19)
	elif k==1:
		box(x,y+.062,z,.258,.115,.171,toast,.022)
		for i in 3:
			oval(Vector3(x+(i-1)*.081,y+.118,z),Vector3(.117,.09,.168),honey)
	else:
		oval(Vector3(x,y+.062,z),Vector3(.32,.122,.146),honey)
		for i in 3:
			oval(Vector3(x+(i-1)*.064,y+.116,z),Vector3(.017,.014,.085),linen,.45)

func coffee() -> void:
	var mocha := material("RoastOak","#543932",5)
	room(material("Latte","#c8b49b",0),material("GreyStone","#807970",10),mocha)
	shopfront(mocha,"每日营业   10:00 – 24:00")
	fascia("Lucky coffee","#563a2f","#e4d4b9",.519,710,"E S P R E S S O    B A R")
	side_blade(-edge,"现磨\n咖啡",panel)
	for s: float in [-1,1]:
		var x := 1.67*s
		box(x,1.042,-.42,1.28,.071,.524,walnut,.017)
		for a: float in [-.39,.39]:
			cyl(x+a,.534,-.42,.054,.94,bronze)
			cyl(x+a,.267,-.996,.353,.043,bronze)
			cyl(x+a,.53,-.996,.049,.52,bronze)
			cyl(x+a,.812,-.996,.352,.064,oak)
		cyl(x,1.17,-.38,.116,.18,porcelain)
		cyl(x,1.262,-.38,.122,.018,dark)
		footprint(x,-.698,1.28,1.062)
		globe_lamp(x,2.,-.426,.278)
		light(x,2.15,-1.687,"#ffdfb4",1.08,3.4,.43)
		print_frame(6 if s<0 else 7,s*1.52,2.064,-6.54,1.138,1.238,"冰拿铁  ¥18" if s<0 else "卡布奇诺  ¥20")
	box(0,2.06,-6.528,1.69,1.22,.092,dark)
	for i in 4:
		var item: Array = Products.PEOPLE.WenmingBarista.items[i]
		caption("%s       ¥%d"%[item[0],item[2]],0,2.476-i*.264,-6.469,.144)
	for s: float in [-1,1]:
		vase(s*2.02,1.081,-.482,4,false)
	box(0,.708,-6.12,4.48,.937,.86,walnut)
	footprint(0,-6.12,4.48,.86)
	box(.544,.696,-2.365,2.754,.909,.727,mocha,.017)
	for i in 41:
		box(-.74+i*.064,.693,-1.994,.031,.808,.034,oak)
	box(.544,1.171,-2.365,2.83,.063,.773,linen,.015)
	footprint(.544,-2.365,2.83,.773)
	till(-.419,1.206,-2.33)
	# Twin-group espresso machine, steam wands, grinder and ceramic cups.
	box(1.201,1.419,-2.351,.845,.431,.521,steel,.032)
	box(1.201,1.416,-2.075,.74,.314,.05,mocha,.018)
	caption("Lucky",1.201,1.42,-2.043,.114)
	for i in 4:
		cyl(.94+i*.173,1.701,-2.29,.104,.132,porcelain)
	for x: float in [.706,1.701]:
		rod(Vector3(x,1.317,-2.173),Vector3(x,1.513,-2.394),.021,steel)
	cyl(.419,1.388,-2.395,.168,.364,dark)
	cyl(.419,1.681,-2.395,.231,.223,mocha)
	cyl(.419,1.805,-2.395,.246,.025,dark)
	for i in 9:
		box(-1.89+i*.47,1.341,-6.094,.197,.334,.113,oak if i%2 else mocha,.009)
		box(-1.89+i*.47,1.341,-6.03,.116,.096,.012,paper)
	light(0,2.41,-4.65,"#ffe0b6",1.48,4.192,.53)

func showroom() -> void:
	var white := material("DisplayWhite","#deded9",11)
	room(white,material("IvoryPorcelain","#bfc1c1",1),white)
	# The existing two logo meshes and aluminium surround are mounted by the road.
	var screen := lit("Screen","#658eda",8,.32,1.29)
	for i in 2:
		var x := Layout.WENMING_PHONE_DOOR_X[i]-origin.x
		var s := signf(x)
		var brand: String = host.wm.vivo_pillar_blue if i==0 else host.wm.oppo_pillar_green
		var name := "vivo" if i==0 else "OPPO"
		frame=brand
		portal(x,.853,brand,"体验店    10:00 – 22:00")
		box(x,.247,.102,1.58,.013,.33,host.wm.phone_mat_red)
		for d: float in [-1,1]:
			var end := x+2.41*d
			var start := x+.934*d
			pane(minf(end,start),maxf(end,start),steel,.384)
			box(end,1.48,.005,.187,2.55,.216,brand)
			box((end+start)*.5,.295,.091,1.55,.243,.053,brand)
			caption(name,(end+start)*.5,.298,.124,.137)
		# Large hanging product lightbox in the outside window, low plinth in the inner one.
		var px := x+1.678*s
		print_frame(i*2,px,1.58,-.325,1.174,1.546,Products.PHONE_FEATURED_ITEMS[i][0].trim_suffix(" 手机"))
		for dx: float in [-.419,.419]:
			cyl(px+dx,2.52,-.326,.011,.357,steel)
		print_frame(i*2+1,x,1.955,-6.567,2.046,1.923,name+"   |   影像旗舰")
		for z: float in [-1.57,-4.146]:
			var tx := x-s*1.48 if z> -2. else x
			var w := 1.60 if z> -2. else 2.509
			box(tx,.316,z,w-.234,.141,.662,steel)
			box(tx,.715,z,w-.093,.689,.769,white,.029)
			box(tx,1.075,z,w,.059,.835,oak,.016)
			box(tx,1.026,z+.393,w-.127,.021,.025,lamp)
			caption(name,tx,.701,z+.392,.153,"#475161")
			footprint(tx,z,w,.835)
			for k in 4:
				var u := tx+(k-1.5)*w*.236
				box(u,1.133,z,.113,.054,.13,steel,.01)
				var tilt := Basis(Vector3.RIGHT,-.41)
				box(u,1.211,z,.088,.172,.016,dark,.007,tilt)
				box(u,1.215,z+.009,.079,.156,.004,screen,0.,tilt)
				box(u,1.118,z+.173,.111,.012,.079,paper)
				rod(Vector3(u,1.18,z-.021),Vector3(u+.033,1.106,z-.11),.006,steel)
			box(x,2.926,z,3.992,.067,1.387,steel)
			box(x,2.889,z,3.913,.023,1.315,lamp)
			light(x,2.52,z,"#f2f7ff" if i==0 else "#fff6e8",1.74,4.077,.66)
		for j in 3:
			var z := -2.08-j*1.377
			box(s*4.74,1.35,z,.26,2.13,1.343,brand)
			for k in 4:
				box(s*4.55,.598+k*.443,z,.345,.04,1.30,white)
				for b in 6:
					box(s*4.49,.76+k*.443,z-.51+b*.2,.092,.255,.149,white if (k+b)%3 else oak,.008)
					box(s*4.438,.799+k*.443,z-.51+b*.2,.009,.116,.072,brand)
		footprint(s*4.658,-3.459,.536,4.11)
	box(0,1.71,-.007,.334,3.01,.266,steel)
	box(0,.699,-5.539,2.094,.891,.661,white,.029)
	box(0,1.163,-5.539,2.183,.045,.705,oak)
	footprint(0,-5.539,2.183,.705)
	till(-.46,1.188,-5.5)
	caption("顾 客 服 务",0,.769,-5.20,.145,"#435055")

func bookshop() -> void:
	var green := material("BookGreen","#264542",5)
	room(linen,material("BookFloor","#a38a69",5),green)
	shopfront(green,"每日营业    07:00 – 22:00")
	fascia("桥 畔 书 屋","#244541","#e1cb9e",.524,0,"阅 读   ·   报 刊   ·   自 习")
	for s: float in [-1,1]:
		var x := s*1.598
		box(x,1.018,-.68,1.335,.068,.751,oak,.017)
		for k in 2:
			var tx := x+(k-.5)*.703
			cyl(tx,.637,-.69,.078,.751,bronze)
			cyl(tx,.466,-1.29,.059,.46,bronze)
			cyl(tx,.69,-1.29,.407,.078,walnut)
			box(tx,1.075,-.68,.326,.048,.209,paper)
			globe_lamp(tx,1.946,-.70,.244)
		footprint(x,-.884,1.335,1.23)
		light(x,2.272,-1.425,"#ffebc9",1.31,3.642,.42)
		if s>0: side_blade(edge,"书屋",panel)
	# Book spines vary in width, height, paper stock and band location.
	var stocks := [green,porcelain,oak,host.wm.petal_rose,host.wm.hp_celadon,walnut,host.wm.vivo_groove_blue]
	for i in 5:
		var x := (i-2)*.902
		box(x,1.562,-6.437,.90,2.634,.397,walnut)
		for j in 6:
			var y := .419+j*.397
			box(x,y,-6.18,.90,.051,.25,oak)
			for n in 16:
				var h := .208+.015*((n*17+i*5+j)%9)
				var ink: String = stocks[(i*5+j*4+n+n/4)%7]
				box(x-.402+n*.053,y+.024+h*.5,-6.149,.049,h,.174,ink)
				box(x-.402+n*.053,y+.052+.028*(j%3),-6.057,.039,.016,.01,brass)
	footprint(0,-6.32,4.59,.61)
	for s: float in [-1,1]:
		box(s*1.417,.678,-3.713,1.438,.876,1.807,walnut,.023)
		footprint(s*1.417,-3.713,1.438,1.807)
		for i in 9:
			box(s*1.417+(i%3-1)*.377,1.155,-4.272+.514*(i/3),.32,.079,.433,stocks[i%7])
		print_frame(12 if s<0 else 14,s*1.417,1.481,-3.62,.623,.713,"人 文    /    新 刊")
	light(0,2.614,-4.744,"#ffe7c7",1.8,4.86,.49)
	# Reading gallery behind the upstairs windows.
	for i in 3:
		var x := (i-1)*1.482
		globe_lamp(x,5.796,-.712,.304,6.50)
		box(x,4.58,-.84,1.434,.067,.6,oak)
		for dx: float in [-.57,.57]:
			box(x+dx,4.114,-.84,.048,.905,.49,walnut)
		vase(x+.268,4.614,-.84,2+i,false)
