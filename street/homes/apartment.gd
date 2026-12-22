extends "shell.gd"

const FLOOR_NAMES := ["会客厅与餐厨","家庭卧室","书房与露台"]
var level := 0
var destinations: Dictionary = {}

func build(index:int,storey:int,daytime:bool) -> void:
	mode = index
	level = storey
	day_light = (.42 if mode==0 else 1.) if daytime else .0
	begin_section(self,"Interior")
	match mode:
		0: _basement()
		1: _unfinished()
		2: _shared()
		3: _family()
		4: _penthouse()
		5: _villa()
	size_m = bounds.end
	finish_materials()
	finish_section()

func window(x:float,w:float,sill:=.83,head:=2.44,drape:="ocean",depth:=0.) -> void:
	window_depths[windows.size()] = depth
	windows.append(Vector4(x,w,sill,head))
	var y := (sill+head)*.5
	piece(x,y,depth+.038,w+.132,head-sill+.12,.072,"graphite")
	piece(x,y,depth+.086,w,head-sill,.036,"sky")
	piece(x,y,depth+.113,.048,head-sill,.044,"graphite")
	piece(x,head-.42,depth+.113,w,.041,.04,"graphite")
	piece(x,sill-.041,depth+.083,w+.22,.074,.255,"paper",.012)
	if drape.is_empty(): return
	tube(Vector3(x-w/2-.23,head+.115,depth+.211),Vector3(x+w/2+.23,head+.115,depth+.211),.031,"brass")
	for s:float in [-1.,1.]:
		for j in 7:
			var px := x+s*(w/2+.104-j*.048)
			piece(px,(head+.26)/2,depth+.204+.031*sin(2.7*j),.081,head-.059,.073,drape if j<5 else "linen",.035)

func partition(x:float,z:float,length:float,along_x:bool,door:float,mat:="plaster",h:=.89) -> void:
	# A cut plane keeps the circulation visible. Solid rectangles match the reveals.
	var runs := [Vector2(0,length)] if door<0 else [Vector2(0,door-.51),Vector2(door+.51,length)]
	for seg:Vector2 in runs:
		if seg.y<=seg.x: continue
		var mid := (seg.x+seg.y)*.5
		var px := x+mid if along_x else x
		var pz := z if along_x else z+mid
		var w := seg.y-seg.x if along_x else .142
		var d := .142 if along_x else seg.y-seg.x
		occupy(px,pz,w,d)
		piece(px,h/2,pz,w,h,d,mat)
		piece(px,h+.018,pz,w+.01,.039,d+.01,"graphite" if mode>1 else "stone")
		piece(px,.061,pz,w+.028,.119,d+.028,"walnut" if mode>1 else "stone")
	if door>=0:
		piece(x+door if along_x else x,.015,z if along_x else z+door,1.02 if along_x else .18,.022,.18 if along_x else 1.02,"teak")
		for a:float in [door-.51,door+.51]:
			piece(x+a if along_x else x,h*.56,z if along_x else z+a,.17,1.12*h,.17,"walnut")

func _basement() -> void:
	# The original stair core takes a bite out of the room; entry is through a narrow landing.
	envelope([[0,0,"back"],[4,0,"low"],[4,2.69,"cut"],[2.93,2.69,"low"],
		[2.93,3.97,"cut"],[2.72,3.97,"door"],[1.61,3.97,"side"],[1.61,3.55,"cut"],[0,3.55,"back"]],"stone","raw")
	piece(2,.547,.009,4,1.10,.027,"mint")
	piece(.008,.547,1.775,.027,1.1,3.55,"mint")
	labels = {"起居区":Vector2(1.79,1.67),"门斗":Vector2(2.27,3.47)}
	window(1.38,1.79,1.62,2.19,"")
	for i in 7:
		post(.59+i*.265,.147,1.62,.56,.019,"steel")
	for i in 2:
		var y := 2.19-i*.149
		tube(Vector3(.14,y,3.48),Vector3(.14,y,.08),.082,"rust")
		post(.14,.08,.0,y,.09,"rust")
		for j in 4:
			tube(Vector3(.14,y,.38+j*.813),Vector3(.14,y,.428+j*.813),.108,"graphite")
	bed(.843,.16,1.12,"check","graphite")
	desk(2.91,.427)
	side_wardrobe(3.669,2.078,1.036,1.742,"teak")
	radiator(1.576,1.089)
	calendar(3.564,1.307)
	piece(.69,.239,3.174,.769,.47,.448,"ochre")
	piece(.69,.48,3.174,.115,.014,.449,"sand")
	occupy(.69,3.174,.769,.448)
	post(3.1,.152,.0,2.29,.023,"graphite")
	piece(3.1,1.712,.105,.212,.28,.083,"wool")
	piece(2.93,2.13,.126,1.06,.062,.095,"bulb")
	lamp(2.71,.25,.78)
	destinations = {"书桌":Vector2(2.83,1.59)}

func _unfinished() -> void:
	envelope([[0,0,"back"],[3.72,0,"back"],[3.72,-.53,"back"],[5.6,-.53,"low"],
		[5.6,2.97,"side"],[6.31,2.97,"low"],[6.31,4.67,"cut"],[3.51,4.67,"low"],
		[3.51,5.32,"cut"],[3.19,5.32,"door"],[2.06,5.32,"side"],[2.06,4.65,"cut"],[0,4.65,"back"]],"raw","raw")
	labels = {"睡眠区":Vector2(1.95,1.81),"独卫":Vector2(4.62,1.02),"生活阳台":Vector2(5.32,3.84),"玄关":Vector2(2.67,4.84)}
	piece(5.84,.044,3.573,.74,.082,.86,"stone")
	post(5.84,3.53,.089,.012,.126,"graphite")
	post(6.152,3.227,0,1.511,.059,"steel")
	tube(Vector3(6.152,1.471,3.227),Vector3(5.851,1.471,3.227),.052,"steel")
	piece(6.086,.588,4.43,.292,1.174,.33,"raw")
	destinations["水槽位"] = Vector2(5.53,4.16)
	window(2.2,1.93,.8,2.33,"")
	bed(.93,.232,1.27,"flax","teak")
	partition(3.72,0,2.16,false,-1,"raw",1.46)
	partition(3.72,2.16,1.88,true,.71,"raw")
	washroom(3.8,-.46,1.72,2.52)
	for i in 3:
		post(3.37+i*.092,.118,0,2.85,.048,"steel")
		piece(3.37+i*.092,1.01,.163,.068,.155,.126,"wine")
	for i in 4:
		piece(.18+i*.17,.018,3.88,.14,.034,1.18,"ash",0,.024*i)
	for i in 3:
		post(1.11+i*.31,3.95,.0,.351,.272,"paper")
		post(1.11+i*.31,3.95,.079,.182,.281,"blue")
	occupy(.84,3.88,1.63,1.2)
	desk(4.385,3.579)
	piece(.129,.936,2.583,.158,1.859,.63,"teak",.021)
	for i in 8:
		piece(.223,.968,2.367+i*.055,.042,1.885,.033,"ash")
	occupy(.14,2.583,.25,.63)
	piece(2.69,2.12,.223,.021,1.44,.021,"ink")
	post(2.69,.223,1.39,.092,.14,"bulb")
	destinations.merge({"卫生间":Vector2(4.51,1.42),"工作台":Vector2(3.86,4.241)})

func _shared() -> void:
	envelope([[0,0,"back"],[.447,0,"glass"],[.869,-.628,"glass"],[2.741,-.628,"glass"],
		[3.123,0,"back"],[4.2,0,"low"],[4.2,2.72,"cut"],[3.14,2.72,"low"],
		[3.14,4.431,"cut"],[2.764,4.431,"door"],[1.626,4.431,"cut"],[0,4.431,"back"]],"slats","plaster")
	chest(1.796,-.272,1.865,.459,"ash",3)
	piece(1.8,.524,-.26,1.892,.113,.547,"ocean",.05)
	piece(2.438,.758,-.358,.389,.391,.183,"flax",.07,.17)
	flowers(1.084,-.334,.584,.63)
	labels = {"飘窗":Vector2(1.73,-.305),"卧室":Vector2(1.82,1.983),"衣柜":Vector2(3.627,2.27)}
	bed(.89,.34,1.331,"red","teak")
	aircon(.849)
	calendar(3.738,1.017)
	desk(2.902,.43,true)
	side_wardrobe(3.861,2.106,1.078,1.95,"ash")
	chest(.778,3.77,1.292,.68,"teak")
	book_stack(.923,3.781,.701)
	flowers(.35,3.81,.702,.74)
	flowers(2.817,2.985,0,1.09)
	piece(1.91,.018,2.09,1.641,.023,2.14,"carpet")
	painting(3.701,1.849,.03,.612)
	lamp(1.849,-.278,.587)
	destinations = {"书桌":Vector2(2.9,1.64),"衣柜":Vector2(2.83,2.31)}

func bedroom(x:float,w:float,z:float,d:float,fabric:String,wide:bool,door_at:float) -> void:
	piece(x+w/2,.008,z+d/2,w-.09,.016,d-.079,"oak" if mode==3 else "smoked")
	var bw := 1.72 if wide else 1.27
	var bx := x+.568+bw/2
	bed(bx,z+.365,bw,fabric,"walnut")
	side_wardrobe(x+w-.399,z+(.689 if door_at>=0 else d-1.012),.946,1.974,"ash" if mode==3 else "walnut")
	chest(x+.291,z+.68,.421,.481,"teak",1)
	lamp(x+.284,z+.68,.512)
	piece(bx,.023,z+1.972,bw+.64,.014,1.31,"carpet")
	if door_at>=0: partition(x,z+d,w,true,door_at)
	destinations["卧室%d"%beds.size()] = Vector2(bx,z+2.83)

func _family() -> void:
	# Two bedrooms flank the kitchen. The recessed front door opens onto the table,
	# with the washroom around a corner and a south balcony off the lounge.
	envelope([[0,0,"back"],[3.46,0,"back"],[3.46,.706,"back"],[6.171,.706,"back"],
		[6.171,-.213,"back"],[9.38,-.213,"low"],[9.38,3.69,"cut"],[8.917,3.69,"low"],
		[8.917,7.54,"cut"],[6.697,7.54,"side"],[6.697,6.981,"cut"],[5.083,6.981,"door"],
		[3.979,6.981,"rail"],[3.979,8.53,"rail"],[0,8.53,"rail"],[0,7.278,"back"]],"terra","plaster")
	window(1.53,1.91,1.08,2.46,"sand")
	bedroom(0,3.46,0,3.543,"ocean",true,2.659)
	partition(3.46,0,3.543,false,-1,"plaster",1.349)
	partition(6.171,-.21,3.9,false,-1,"plaster",1.343)
	window(7.691,1.761,1.11,2.48,"ocean",-.213)
	bedroom(6.171,3.209,-.213,3.903,"red",false,.831)
	kitchen(3.54,.732,2.546)
	piece(4.81,.009,1.756,2.55,.018,2.041,"porcelain")
	partition(3.46,2.78,2.711,true,1.266)
	washroom(6.787,4.929,2.05,2.545)
	partition(6.696,4.846,2.135,false,1.377)
	partition(6.696,4.846,2.22,true,-1)
	aircon(5.407)
	radiator(4.719,1.17)
	lounge(1.905,4.489,"ocean")
	flowers(.378,4.129,0,1.47)
	dining(5.265,4.997,1.303,2)
	balcony(.015,7.278,3.932,1.23)
	chest(6.204,6.638,.797,.912,"teak")
	labels = {"主卧":Vector2(1.744,2.399),"次卧":Vector2(7.791,2.201),"厨房":Vector2(4.807,1.868),
		"客厅":Vector2(1.912,6.021),"阳台":Vector2(1.867,7.958),"餐区":Vector2(5.276,4.963),
		"卫生间":Vector2(7.811,6.488),"玄关":Vector2(4.468,6.597)}
	destinations.merge({"厨房":Vector2(4.804,2.026),"卫生间":Vector2(7.612,6.427),"客厅":Vector2(1.78,5.876),"阳台":Vector2(1.855,7.93)})

func _penthouse() -> void:
	# A private master suite faces the two smaller rooms across the central reception.
	envelope([[0,0,"back"],[4.013,0,"glass"],[4.65,-.781,"glass"],[8.374,-.781,"glass"],
		[9.046,0,"back"],[9.046,.746,"back"],[12.613,.746,"low"],[12.613,4.463,"cut"],
		[12.151,4.463,"side"],[12.151,5.29,"low"],[12.816,5.29,"low"],[12.816,9.015,"rail"],
		[12.816,10.38,"rail"],[9.107,10.38,"rail"],[9.107,9.014,"cut"],[6.764,9.014,"low"],
		[6.764,10.326,"cut"],[5.528,10.326,"door"],[4.341,10.326,"cut"],[3.666,10.326,"side"],
		[3.666,9.672,"cut"],[0,9.672,"back"],[0,7.378,"low"],[.51,7.378,"back"],[.51,4.473,"cut"],[0,4.473,"back"]],"marble","plaster")
	window(1.67,2.194,1.127,2.489,"sand")
	bedroom(0,4.013,0,4.473,"linen",true,1.891)
	partition(4.013,0,4.473,false,3.507,"teak",1.432)
	aircon(1.085)
	side_wardrobe(3.637,1.862,1.547,2.041,"walnut")
	washroom(.577,4.554,2.071,2.741)
	partition(2.723,4.473,2.905,false,-1)
	partition(.51,7.378,2.213,true,-1)
	# Second and third bedrooms face opposite aspects and share the small lobby.
	window(10.749,1.894,1.139,2.459,"ocean",.746)
	bedroom(9.046,3.567,.746,3.717,"ocean",false,.92)
	partition(9.046,.746,3.717,false,-1,"plaster",1.313)
	bedroom(9.107,3.709,5.29,3.725,"flax",false,-1)
	partition(9.107,5.29,3.709,true,2.926,"teak",1.185)
	partition(9.107,5.29,3.725,false,-1,"plaster",1.229)
	balcony(9.122,9.015,3.655,1.346)
	partition(6.746,5.928,2.361,true,-1)
	partition(6.746,5.928,3.086,false,1.693)
	washroom(6.818,6.025,2.196,2.914,true)
	bath(8.514,8.038)
	kitchen(.092,7.405,3.425)
	piece(1.843,.012,8.546,3.606,.024,2.199,"porcelain")
	partition(3.669,7.388,2.294,false,1.464,"teak",1.08)
	partition(2.723,7.378,.946,true,-1)
	screen_slats(Vector2(6.599,9.117),Vector2(6.599,10.176),1.428)
	chest(5.985,9.834,.768,1.039,"walnut")
	lounge(6.424,.538,"linen")
	chest(6.526,3.983,2.833,.46,"walnut",4)
	television(6.534,3.975,.48)
	flowers(4.447,.497,0,1.819)
	flowers(8.544,1.341,0,1.483)
	dining(4.787,6.084,2.05,3)
	flowers(3.921,9.884,0,1.31)
	labels = {"主卧":Vector2(1.892,2.534),"主卫":Vector2(1.657,5.976),"客厅":Vector2(6.504,1.936),
		"餐厅":Vector2(4.788,6.136),"次卧":Vector2(10.844,2.876),"客卧":Vector2(10.816,7.636),
		"观景阳台":Vector2(10.921,9.758),"公卫":Vector2(7.839,7.413),"厨房":Vector2(1.763,8.871),"玄关":Vector2(4.982,9.755)}
	destinations.merge({"主卫":Vector2(1.67,6.289),"厨房":Vector2(2.163,8.982),"公卫":Vector2(8.037,7.831),
		"客厅":Vector2(6.353,1.912),"阳台":Vector2(10.793,9.77),"餐厅":Vector2(4.167,7.446)})

func _villa() -> void:
	stairs_up(10.68,.1,level==2)
	destinations["楼梯"] = stairs
	labels["楼梯"] = Vector2(10.68,1.703)
	match level:
		0: _reception()
		1: _suites()
		2: _roof()

func _reception() -> void:
	# Bay lounge, side dining conservatory, music alcove and a recessed entrance porch.
	envelope([[0,.029,"glass"],[.725,-.883,"glass"],[3.494,-.883,"glass"],[4.375,0,"back"],
		[11.5,0,"low"],[11.5,3.38,"low"],[12.214,4.128,"low"],[12.214,5.112,"low"],
		[11.5,5.751,"low"],[11.5,8.398,"cut"],[8.859,8.398,"side"],[8.859,7.337,"cut"],
		[6.537,7.337,"door"],[5.137,7.337,"cut"],[4.294,7.337,"low"],[4.294,8.433,"cut"],
		[.148,8.433,"cut"],[-1.22,7.294,"back"],[-1.22,5.302,"back"],[0,4.512,"back"]],"marble","plaster")
	piano(1.904,5.438)
	wainscot(.07,4.387)
	lounge(2.324,.952,"cognac")
	flowers(.559,.662,0,1.86)
	flowers(4.338,1.831,0,1.67)
	kitchen(5.36,.01,4.322)
	dining(7.296,3.062,2.34,3)
	partition(0,4.64,4.28,true,-1,"walnut")
	chest(2.133,4.942,3.84,.89,"teak",5)
	television(2.15,4.765,.92)
	flowers(.784,4.976,.918,1.)
	book_stack(2.76,4.96,.924)
	partition(8.859,5.751,2.641,true,-1)
	partition(8.859,5.751,2.647,false,1.439)
	washroom(8.959,5.845,2.464,2.513)
	piece(5.8,.015,6.016,2.534,.025,2.173,"kilim")
	piece(1.589,.015,6.765,3.465,.024,2.391,"carpet")
	flowers(-.82,5.829,0,1.75)
	screen_slats(Vector2(4.324,5.63),Vector2(4.324,7.28),1.728)
	chest(7.447,6.874,1.187,.842,"walnut")
	flowers(7.826,6.855,.87,.78)
	piece(11.443,.26,4.644,.86,.46,.932,"teak",.097)
	flowers(11.443,4.644,.5,1.483)
	occupy(11.443,4.644,.851,.934)
	labels.merge({"琴房":Vector2(1.593,6.897),"会客厅":Vector2(2.308,2.15),"厨房":Vector2(7.338,1.134),
		"餐厅":Vector2(7.257,3.29),"门厅":Vector2(5.912,6.285),"客卫":Vector2(10.176,6.994)})
	destinations.merge({"餐厅":Vector2(7.27,4.342),"客厅":Vector2(2.31,2.36),"卫生间":Vector2(9.68,7.17),"琴房":Vector2(1.75,7.036)})

func _suites() -> void:
	# Upstairs retains the stair shaft and wet riser. The west bedroom has a private
	# dressing alcove and the east bedroom opens onto a loggia above the porch.
	envelope([[0,.0,"glass"],[.725,-.883,"glass"],[3.494,-.883,"glass"],[4.375,0,"back"],
		[5.17,0,"back"],[5.17,.637,"back"],[9.718,.637,"back"],[9.718,0,"back"],
		[11.5,0,"low"],[11.5,8.398,"cut"],[8.859,8.398,"rail"],[8.859,8.676,"rail"],[4.34,8.676,"rail"],[4.34,7.335,"cut"],[3.764,7.335,"low"],
		[3.764,8.28,"cut"],[.133,8.28,"cut"],[-.891,7.24,"side"],[-.891,5.723,"back"],[0,5.112,"back"]],"smoked","plaster")
	entry = stairs
	bedroom(0,5.17,0,4.994,"wine",true,1.88)
	partition(5.17,0,4.994,false,3.983,"teak",1.583)
	window(7.221,2.269,1.139,2.459,"ocean",.637)
	bedroom(5.17,4.548,.637,3.81,"ocean",true,2.907)
	partition(9.718,0,4.447,false,-1,"plaster",1.205)
	desk(3.54,.47,true)
	desk(8.342,1.111,true)
	aircon(1.539)
	partition(3.764,4.993,2.342,false,-1,"teak",1.36)
	side_wardrobe(3.383,6.718,2.551,1.932,"walnut")
	chest(1.441,7.875,2.547,.804,"teak",4)
	book_stack(.856,7.831,.831)
	flowers(2.122,7.888,.831,1.04)
	chest(.413,5.409,.69,.894,"ash")
	flowers(.385,5.404,.921,.918)
	piece(1.725,.021,6.308,2.82,.025,1.539,"kilim")
	partition(8.859,5.751,2.641,true,-1)
	partition(8.859,5.751,2.647,false,1.439)
	washroom(8.959,5.845,2.464,2.513,true)
	bath(10.974,7.532)
	balcony(4.355,7.335,4.48,1.323)
	chest(6.68,4.839,2.133,.642,"teak",3)
	lamp(5.9,4.823,.673)
	book_stack(7.244,4.809,.672)
	labels.merge({"主卧":Vector2(2.473,2.611),"衣帽间":Vector2(1.697,6.586),"次卧":Vector2(7.478,2.833),
		"浴室":Vector2(10.157,7.153),"连廊":Vector2(6.71,5.94),"阳台":Vector2(6.419,8.031)})
	destinations.merge({"浴室":Vector2(9.635,7.177),"衣帽间":Vector2(1.617,6.5),"阳台":Vector2(6.678,8.016)})

func _roof() -> void:
	# The top storey steps back to a planted terrace overlooking the entry.
	var deck_points := PackedVector2Array([Vector2(0,5.147),Vector2(5.734,5.147),Vector2(5.734,4.433),
		Vector2(11.5,4.433),Vector2(11.5,6.121),Vector2(10.247,7.319),Vector2(4.078,7.319),
		Vector2(3.195,8.187),Vector2(.882,8.187),Vector2(0,7.319)])
	envelope([[0,0,"back"],[9.6,0,"back"],[11.5,0,"low"],[11.5,4.433,"rail"],
		[11.5,6.121,"rail"],[10.247,7.319,"rail"],[4.078,7.319,"rail"],[3.195,8.187,"rail"],
		[.882,8.187,"rail"],[0,7.319,"rail"],[0,5.147,"back"]],"smoked","plaster")
	entry = stairs
	deck(deck_points,.025,"slats","OutdoorDeck")
	window(4.946,2.981,.81,2.582,"ocean")
	bookcase(1.734,.072,3.14)
	bookcase(8.315,.072,2.736)
	desk(4.959,1.085,true)
	lounge(2.182,1.591,"ocean")
	flowers(6.43,1.13,0,1.65)
	piece(7.79,.018,2.787,2.563,.022,2.21,"kilim")
	piece(7.69,.317,2.815,1.449,.569,.749,"walnut",.033)
	piece(7.69,.606,2.815,1.606,.085,.81,"ash",.038)
	book_stack(7.313,2.924,.654)
	post(8.031,2.891,.658,.139,.099,"blue")
	occupy(7.69,2.815,1.61,.822)
	for s:float in [-1.,1.]:
		piece(7.68,.19,2.815+s*.889,.71,.361,.71,"ocean",.132)
		occupy(7.68,2.815+s*.889,.72,.72)
	partition(0,5.147,5.734,true,4.486,"blue",.774)
	partition(5.734,4.433,.714,false,-1,"blue",.774)
	partition(5.734,4.433,5.766,true,4.513,"blue",.774)
	for i in 5:
		flowers(4.59+1.281*i,6.981,.031,1.23+.39*sin(i*3.42))
	flowers(1.023,7.782,.031,1.837)
	flowers(2.845,7.782,.031,1.391)
	dining(2.19,6.512,1.741,2)
	# Timber terrace bench behind the planters.
	piece(7.414,.348,5.931,3.429,.619,.7,"teak",.053)
	piece(7.414,.687,5.931,3.429,.109,.73,"linen",.046)
	occupy(7.414,5.931,3.429,.70)
	labels.merge({"书房":Vector2(4.484,2.924),"茶室":Vector2(7.862,2.626),"休闲区":Vector2(2.075,3.029),
		"露台":Vector2(2.27,6.609),"屋顶花园":Vector2(7.346,6.188)})
	destinations.merge({"书房":Vector2(4.92,2.566),"露台":Vector2(4.497,6.557),"茶室":Vector2(6.373,2.65)})

func clear_at(pos:Vector2) -> bool:
	const RADIUS := .194
	if not on_floor(pos,RADIUS): return false
	for area in obstruction:
		if area.grow(RADIUS).has_point(pos): return false
	return true
