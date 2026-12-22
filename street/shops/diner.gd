@tool
extends "res://street/shops/fittings.gd"

const Layout = preload("res://street/street_layout.gd")
const People = preload("res://street/street_interactions.gd").PEOPLE
var items: Array
var first_photo: int
var tile: String
var oil: String
var chili: String
var green: String

func fit_out() -> void:
	items = People[host._active_shop.staff_name].items
	tile = material("KitchenTile","#d7cbb5",1)
	oil = material("Broth","#842b11",12)
	chili = material("Pepper","#ba3b17")
	green = material("SpringOnion","#57813a")
	match id:
		"banmian_anhui": noodle()
		"food_dumpling": dumpling()
		"rice_liji": rice()
	kitchen()
	var prep: OmniLight3D = host.add_omni_light(origin+Vector3(0,2.151,-2.346),Color("#ffedda"),0.,2.359)
	host._active_shop.lights.append({"light":prep,"energy":.84,"day":.58})
	# Build every service fixture in one local frame behind the window seating.
	origin.z -= Layout.DINER_PASS_DEPTH
	match id:
		"banmian_anhui": noodle_pass()
		"food_dumpling": dumpling_pass()
		"rice_liji": rice_pass()
	origin.z += Layout.DINER_PASS_DEPTH

func menu_board(x: float,y: float,z: float,w: float) -> void:
	var pitch := w/items.size()
	var h := minf(.65,pitch*1.08)
	box(x,y,z,w+.04,h+.04,.085,dark,.01)
	for i in items.size():
		var cx := x+pitch*(i-(items.size()-1)*.5)
		var label := "%s  ¥%d"%[items[i][0],items[i][2]]
		box(cx,y,z+.043,pitch-.014,h,.008,paper)
		photo(first_photo+i,cx,y+h*.113,z+.05,pitch-.038,h*.736)
		caption(label,cx,y-.377*h,z+.053,minf(.086,(pitch-.048)/(label.length()-.85)),"#6e2114")
	for dx: float in [-w*.39,w*.39]:
		cyl(x+dx,(2.54+y)*.5,z-.016,.023,2.54-y,dark)

func counter(x: float,w: float,key: String,top: String) -> void:
	box(x,.625,-.503,w,.81,.621,key)
	box(x,.277,-.181,w,.115,.034,steel)
	box(x,1.037,-.488,w+.033,.068,.703,top,.014)
	box(x,.965,-.177,w,.033,.044,dark)
	box(x,.962,-.149,w-.05,.014,.009,lamp)

func bowls(x: float,z: float,n: int) -> void:
	var bowl := CylinderMesh.new()
	bowl.top_radius = .107
	bowl.bottom_radius = .059
	bowl.height = .069
	bowl.radial_segments = 18
	bowl.rings = 0
	for i in n:
		var y := 1.106+.031*i
		host.mesh_batch(bowl,"ChinaBowl",origin+Vector3(x,y,z),porcelain)
		cyl(x,y+.027,z,.211,.007,material("BlueRim","#34557b"))

func stockpot(x: float,y: float,z: float,d: float) -> void:
	cyl(x,y+d*.38,z,d,.76*d,steel)
	cyl(x,y+d*.755,z,d+.021,.024,steel)
	cyl(x,y+d*.79,z,d-.024,.007,oil)
	for side: float in [-1,1]:
		rod(Vector3(x+side*d*.44,y+.55*d,z),Vector3(x+side*(d*.5+.072),y+.55*d,z),.031,dark)
	for i in 9:
		var pos := Vector3(x+cos(i*2.4)*d*.26,y+d*.8,z+sin(i*2.4)*d*.28)
		oval(pos,Vector3(.029,.018,.052),chili if i%3 else green,i*1.1)
	rod(Vector3(x,y+d*.74,z),Vector3(x+.126,y+d*1.34,z-.06),.02,walnut)

func meal(x: float,z: float,w := .88) -> void:
	host._dining_table(origin+Vector3(x,.22,z),w)
	host.model_batch("lunch_tray",origin+Vector3(x-.069,.998,z),Basis.IDENTITY,20.,false)
	cyl(x+w*.36,1.058,z-.15,.078,.121,dark)
	for i in 6:
		cyl(x+w*.36+cos(i)*.024,1.164,z-.15+sin(i)*.023,.008,.18,oak)

func kitchen() -> void:
	# Tiled cookline, louvred hood and steel flue behind the pass.
	var w := minf(width-.85,3.39)
	box(0,.62,-4.49,w,.79,.77,steel)
	box(0,1.028,-4.49,w+.059,.054,.8,dark)
	for i in 4:
		var x := (i-1.5)*w/4.
		box(x,.64,-4.095,w/4.-.016,.64,.026,steel)
		box(x,.88,-4.066,.18,.019,.047,dark)
	box(0,2.14,-4.51,w,.263,.81,steel)
	box(0,2.38,-4.63,w*.78,.25,.55,steel)
	for i in 5:
		box(0,2.056+i*.035,-4.098,w*.89,.015,.017,dark)
	box(0,1.987,-4.211,w*.86,.025,.06,lamp)
	stockpot(-.27*w,1.055,-4.34,.39)
	for i in 5:
		var x := w*.09+i*.118
		cyl(x,1.155,-4.31,.088,.20,[oil,walnut,oak][i%3])
		cyl(x,1.278,-4.31,.038,.046,chili)
	if width>4.:
		for side: float in [-1,1]:
			box(side*(edge-.44),1.28,-4.57,.69,2.09,.67,steel,.02)
			for y in [1.08,1.23,2.19]:
				box(side*(edge-.44),y,-4.23,.66,.018,.018,dark)
			box(side*(edge-.66),1.63,-4.19,.032,.42,.064,dark)

func noodle() -> void:
	first_photo = 0
	shell("#942820","#f2d79d",material("Maroon","#55281d"),tile,tile)
	letters(-.036,3.178,.505,890,.94)
	for y in [2.64,3.55]:
		box(0,y,.206,width-.14,.017,.012,brass)
	caption("手 工 宽 面   •   牛 肉 老 卤",0,2.79,.208,.123)
	blade("牛\n肉\n板\n面",1.)
	entry(1.45,1.39)
	for side: float in [-1,1]:
		window(minf(side*edge,side*.725),maxf(side*edge,side*.725),.414)
		box(side*1.098,.845,-.054,.68,.127,.014,panel)
		caption("宽 面  •  细 面" if side<0 else "加 肉  •  加 蛋",side*1.098,.846,-.043,.074)
	meal(-1.056,-1.121,.674)
	pendant(-1.056,-1.179,2.173,frame)
	print_frame(1,1.109,1.696,-.204,.565,.811,"大碗牛肉板面 ¥%d"%items[1][2])
	for x in [.93,1.29]:
		cyl(x,2.302,-.204,.011,.403,steel)
	menu_board(0,2.179,-3.89,2.69)

func noodle_pass() -> void:
	counter(-.646,1.656,tile,steel)
	stockpot(-1.138,1.071,-.478,.421)
	bowls(-.786,-.37,5)
	box(-.302,1.106,-.352,.491,.067,.288,steel,.012)
	for i in 8:
		oval(Vector3(-.47+i%4*.108,1.138,-.28-floori(i/4.)*.109),Vector3(.084,.067,.067),walnut,i)
	caption("卤蛋  ¥%d"%items[3][2],-.31,.77,-.183,.085,INK)
	box(-.664,.599,-.174,1.51,.45,.044,frame)
	photo(1,-1.17,.597,-.148,.438,.42)
	caption("%s  ¥%d"%[items[1][0],items[1][2]],-.449,.676,-.145,.093)
	caption("加肉加蛋  ¥%d"%items[2][2],-.449,.524,-.145,.09,"#edbb71")
	# Side-mounted exhaust over the boiler, clear of the owner's face.
	box(-1.205,2.19,-.608,.55,.21,.62,steel)
	cyl(-1.205,2.397,-.608,.258,.25,steel)
	for i in 4:
		box(-1.205,2.126+i*.038,-.287,.451,.014,.026,dark)

func dumpling() -> void:
	first_photo = 4
	shell("#335349","#e6d7b3",walnut,material("LimePlaster","#d0bd99",0),tile)
	letters(.02,3.086,.754,0,1.06,.229)
	for y in [2.65,3.53]:
		box(0,y,.208,width-.073,.058,.048,walnut)
		box(0,y,.236,width-.16,.011,.008,brass)
	for side: float in [-1,1]:
		box(side*2.04,3.098,.226,.392,.558,.042,material("Cinnabar","#983626"),.018)
		caption("手\n工" if side<0 else "现\n包",side*2.04,3.095,.253,.19,IVORY,Brush)
	entry(1.68,1.16)
	window(-edge,-.84,.37)
	window(.84,edge,.43)
	meal(-1.536,-1.083,.825)
	meal(-1.934,-2.98)
	meal(2.031,-1.321)
	menu_board(.38,2.19,-3.907,2.68)
	print_frame(4,2.10,1.689,-.201,.754,.932,"猪肉大葱  ¥%d"%items[0][2])
	for x in [1.82,2.38]:
		cyl(x,2.339,-.201,.009,.356,steel)
	pendant(-1.94,-2.98,2.04,walnut)
	pendant(-1.536,-1.083,2.158,walnut)

func dumpling_pass() -> void:
	counter(.337,2.127,material("JadeTile","#315952",1),oak)
	box(.345,.628,-.164,1.76,.453,.061,walnut,.018)
	caption("明 档 现 包",.345,.63,-.126,.233,IVORY,Brush)
	# Flour board, rolling pin, green filling and individual pleated dumplings.
	box(.33,1.094,-.423,1.02,.046,.435,oak,.007)
	rod(Vector3(-.122,1.144,-.47),Vector3(.264,1.144,-.53),.049,walnut)
	for i in 15:
		var p := Vector3(.31+i%5*.102,1.148,-.291-floori(i/5.)*.107)
		oval(p,Vector3(.094,.062,.061),porcelain,.1)
		for j in 4:
			oval(p+Vector3((j-1.5)*.016,.025,.008),Vector3(.018,.028,.014),porcelain)
	cyl(1.09,1.135,-.52,.349,.128,steel)
	cyl(1.09,1.201,-.52,.321,.014,green)
	for i in 4:
		cyl(-.459,1.121+.104*i,-.484,.369,.101,oak)
		cyl(-.459,1.158+.104*i,-.484,.378,.016,walnut)
	# Half-height glass sneeze guard and timber pass.
	for x in [-.72,1.421]:
		box(x,1.361,-.11,.065,2.35,.103,walnut)
	box(.35,1.309,-.138,2.072,.46,.01,GLASS)
	box(.35,1.534,-.138,2.132,.024,.041,brass)

func rice() -> void:
	first_photo = 8
	shell("#77331d","#f2deb8",material("WokIron","#403027",5),tile,material("DinerFloor","#958979",1))
	for i in 81:
		box((i-40)*.082,3.095,.209,.041,.98,.027,material("RoseWood","#894123",5))
	letters(-.37,3.078,.706,0,1.08,.234)
	box(2.264,3.086,.239,.645,.63,.036,frame,.019)
	caption("大火\n现炒",2.264,3.08,.263,.215,"#fac478",Brush)
	blade("盖\n浇\n饭",1.)
	entry(1.87,1.13)
	window(.935,edge,.36)
	window(-edge,-.935,.35)
	for x in [-2.39,-1.831]:
		pendant(x,-.656,2.074,frame)
	box(-2.308,.985,-.439,1.58,.054,.46,oak,.009)
	for x in [-2.84,-2.28,-1.75]:
		cyl(x,.537,-.955,.067,.627,dark)
		cyl(x,.262,-.955,.36,.054,dark)
		cyl(x,.847,-.955,.36,.063,walnut)
	host.model_batch("lunch_tray",origin+Vector3(-2.414,1.015,-.46),Basis.IDENTITY,20.,false)
	meal(-2.379,-2.909,1.053)
	meal(2.417,-2.829,1.053)
	for side: float in [-1,1]:
		box(side*2.106,.811,-.048,2.24,.129,.013,panel)
		caption("小 炒 盖 饭   •   米 饭 免 费 续" if side<0 else "堂 食   •   打 包   •   外 带",side*2.106,.812,-.037,.091)
	meal(1.814,-1.105,.94)
	menu_board(0,2.189,-3.834,3.22)
	print_frame(8,2.677,1.63,-.177,.768,1.026,"辣椒炒肉盖饭 ¥%d"%items[0][2])
	for x in [2.444,2.91]:
		cyl(x,2.322,-.177,.012,.358,steel)

func rice_pass() -> void:
	counter(.033,3.043,walnut,steel)
	for x in [-1.476,1.578]:
		box(x,1.39,-.098,.078,2.312,.118,frame)
	# Heated pass and ingredient pans, with the cashier near the entrance.
	box(-.436,1.511,-.398,1.976,.057,.553,steel)
	box(-.436,1.304,-.146,1.956,.404,.012,GLASS)
	box(-.436,1.476,-.162,1.865,.022,.023,lit("Warmer","#ffba59",8,.41,2.09))
	for x in [-1.397,.512]:
		cyl(x,1.289,-.162,.035,.441,steel)
	for i in 5:
		var x := -1.20+i*.375
		box(x,1.117,-.396,.359,.091,.379,steel,.02)
		box(x,1.162,-.394,.315,.014,.333,[oil,green,oak,chili,walnut][i])
		for j in 19:
			oval(Vector3(x+.118*sin(j*4.),1.175,-.39+.132*cos(j*1.74)),Vector3(.057,.043,.044),
				[green,oil,oak,chili][(i+j%2)%4],j)
	bowls(.772,-.452,6)
	register_pos(1.137,1.071,-.426)
	for i in 3:
		var x := -.968+i*.988
		photo(8+i,x-.238,.635,-.182,.483,.499)
		box(x+.219,.636,-.174,.443,.49,.025,paper)
		caption("%s\n¥%d"%[String(items[i][0]).trim_suffix("盖饭"),items[i][2]],x+.22,.642,-.154,.083,"#82281b")
