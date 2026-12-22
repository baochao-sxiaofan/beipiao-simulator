@tool
extends RefCounted
## Open counter shop. All positions are in metres relative to the bay centre,
## street-facing edge at z = 0. Props use the street's existing material batches.
const Letters = preload("res://street/mixue_letters.gd")
const Products = preload("res://street/street_interactions.gd").PEOPLE.MixueClerk
const Photos = preload("res://street/textures/signs/mixue_menu.png")
const Typeface = preload("res://scripts/typeface.gd")
const PHOTO := "MixuePoster"
var shop
var origin: Vector3
var hours: Vector2
var bold := Typeface.at_weight(885)
var red: String
var frame: String
var steel: String
var tile: String
var white: String
var leds: String
var print_stock: String

func build(host, left: float, right: float, front: float) -> void:
	shop = host
	origin = Vector3((left+right)*.5,0,front)
	hours = Vector2(shop._active_shop.open_hour,shop._active_shop.close_hour)
	red = finish("Enamel","#b83639",11,0.,.28)
	white = finish("Quartz","#d3ccc2",10,.0,.07)
	tile = finish("Ceramic","#ddd7ce",1,.07,.25)
	steel = finish("BrushedSteel","#c2c5c3",9,.07,.12)
	frame = finish("Graphite","#302f32",5)
	leds = finish("Downlights","#efe6d7",8,.10,1.42)
	print_stock = finish("Print","#f4ebde",11,.15,1.19)
	var poster_mat := ShaderMaterial.new()
	poster_mat.shader = preload("res://street/mixue_lightbox.gdshader")
	poster_mat.set_shader_parameter("artwork",Photos)
	shop.materials[PHOTO] = poster_mat
	shop.register_storefront_sign(poster_mat,hours,1.86,.59)
	shop._entry_step(left+.54,right-.54,front,.24)
	marquee(right-left-.28)
	frontage()
	prep_area()
	counter()
	menu()
	shutter()
	var fill: OmniLight3D = shop.add_omni_light(origin+Vector3(-.82,1.93,.23),Color("#ffeddd"),0,1.85)
	shop._active_shop.lights.append({"light":fill,"energy":.40,"day":.18})
	for x in [-1.57,1.55]:
		var light: OmniLight3D = shop.add_omni_light(origin+Vector3(x,2.28,-.73),Color("#fff3dd"),0,3.65)
		light.omni_attenuation = 1.18
		shop._active_shop.lights.append({"light":light,"energy":1.02,"day":.38})
	var wash: SpotLight3D = shop.storefront_wash(shop.section,origin+Vector3(0,2.53,.31),
		Vector3(0,-1,.42),Color("#ffe5c9"),4.25)
	shop._active_shop.lights.append({"light":wash,"energy":1.65})

func finish(key: String, tint: String, surface: int, day := 0., night := 0.) -> String:
	var id: String = shop.ink("Mixue"+key,Color(tint),surface,.045)
	var mat: ShaderMaterial = shop.materials[id]
	mat.set_shader_parameter("patina_strength",.12)
	if night > 0.:
		shop.register_storefront_sign(mat,hours,night,day)
	return id

func box(x: float,y: float,z: float,w: float,h: float,d: float,key: String,r := 0.) -> void:
	var pos := origin+Vector3(x,y,z)
	if r > 0:
		shop.rounded_block(pos,Vector3(w,h,d),r,key)
	else:
		shop.block(pos,Vector3(w,h,d),key)

func rod(a: Vector3,b: Vector3,diameter: float,key: String) -> void:
	shop.tube(origin+a,origin+b,diameter,key)

func caption(copy: String,x: float,y: float,z: float,size: float,ink := "#e7ddd1",lit_face := false) -> void:
	var label: Label3D = shop.text_front(copy,origin+Vector3(x,y,z),size,Color(ink),0,bold)
	label.visibility_range_end = 23 if size > .09 else 13
	if lit_face:
		label.shaded = false
	else:
		shop.lightbox_lettering(print_stock,label)

func marquee(w: float) -> void:
	# Daylight is reflected by the powder coat and the opal diffuser.
	# Only the letter faces contain LEDs. The backing catches a little spill.
	var panel := finish("Scarlet","#b73638",11,0.,.34)
	var acrylic := finish("Opal","#d8d6ce",8,0.,1.85)
	var lip := finish("Edge","#852228",5)
	var returns := finish("Returns","#ab9695",9)
	box(0,3.09,.083,w,1.062,.18,lip,.012)
	box(0,3.095,.174,w-.028,1.036,.036,panel,.009)
	box(0,3.635,.093,w+.04,.023,.265,steel)
	for i in range(-2,3):
		box(i*w/5.,3.637,.097,.014,.026,.25,steel)
	for x in [-2.4,2.4]:
		box(x,3.095,.193,.005,1.015,.003,lip)
	var letters := Letters.build()
	letters.surface_set_material(0,shop.materials[acrylic])
	letters.surface_set_material(1,shop.materials[returns])
	var sign := MeshInstance3D.new()
	sign.mesh = letters
	sign.name = "MixueChannelLetters"
	sign.position = origin+Vector3(.399,3.092,.193)
	shop.section.add_child(sign)
	# Reuse the medallion supplied with the street.
	var gold := finish("Gold","#ddb462",8,0.,1.30)
	shop._snow_king(origin+Vector3(-1.48,3.07,.225),red,acrylic,gold,1.36)
	box(0,2.526,0,w-.08,.075,.406,frame)
	for i in 8:
		var x := (i-3.5)*.78
		rod(Vector3(x,2.485,.107),Vector3(x,2.503,.107),.122,steel)
		rod(Vector3(x,2.481,.107),Vector3(x,2.485,.107),.09,leds)
	box(0,2.50,.204,w-.21,.016,.009,leds)

func frontage() -> void:
	for side in [-1.,1.]:
		box(3.085*side,1.32,.004,.484,2.36,.29,red,.015)
		box(3.085*side,.228,.012,.495,.16,.301,steel)
		box(2.817*side,1.365,.042,.065,2.265,.21,frame)
		box(2.776*side,1.365,.119,.019,2.25,.035,steel)
		for y in [.76,1.95]:
			box(3.085*side,y,.15,.479,.008,.005,frame)
		box(side*3.26,1.40,-2.57,.085,2.43,4.92,tile)
	box(0,.202,-2.47,6.50,.056,5.10,tile)
	box(0,2.59,-2.6,6.55,.09,5.10,white)
	box(0,1.39,-5.026,6.49,2.4,.084,tile)
	# Framed side lights and glass staff door. The middle stays open for orders.
	for x in [-1.91,1.54]:
		box(x,1.364,-.01,.068,2.25,.105,frame)
	for bay: Vector2 in [Vector2(-2.79,-1.94),Vector2(1.58,2.785)]:
		var x := (bay.x+bay.y)*.5
		var width := bay.y-bay.x
		box(x,1.35,-.021,width,2.18,.009,"GlazedStorefront")
		for y in [.275,2.179,2.453]:
			box(x,y,.004,width,.061,.094,frame)
		box(x,1.05,.005,width,.065,.025,red)
	box(2.17,.342,0,1.16,.084,.068,steel)
	var mat := finish("EntryMat","#ad1e27",6)
	box(2.139,.155,.862,1.251,.012,.687,frame)
	box(2.139,.163,.862,1.22,.008,.662,mat)
	for z in [.558,1.166]:
		box(2.139,.168,z,1.16,.003,.01,white)
	var welcome: Label3D = shop.text_front("欢 迎 光 临",origin+Vector3(2.139,.169,.856),.161,Color("#f9ddae"),0,bold)
	welcome.rotation.x = -PI*.5
	welcome.visibility_range_end = 18
	for y in [.79,1.48]:
		rod(Vector3(1.734,y,-.07),Vector3(1.734,y,.092),.021,steel)
	rod(Vector3(1.734,.736,.094),Vector3(1.734,1.53,.094),.032,steel)
	box(1.73,1.654,.012,.112,.142,.015,red)
	caption("拉",1.73,1.654,.025,.08)
	box(2.16,2.317,.008,1.13,.203,.04,red)
	caption("营业时间  "+Products.hours_text,2.16,2.317,.032,.085,"#d4cabe",true)
	caption("蜜 雪 冰 城",2.208,1.05,.022,.050)
	poster(-2.358,1.532,.043,.773,0)
	poster(2.247,1.592,.027,.714,5)
	poster(2.252,.698,.029,.415,1)
	box(-2.35,.555,.026,.76,.431,.025,red)
	caption("取餐处",-2.35,.603,.045,.146)
	caption("PICK UP",-2.35,.459,.045,.063)
	for x in [-3.105,3.105]:
		box(x,1.34,.171,.341,.651,.044,frame,.016)
		box(x,1.34,.196,.31,.619,.013,print_stock)
		caption("蜜雪冰城",x,1.592,.208,.064,"#cf1723")
		picture(4 if x < 0 else 2,x,1.376,.207,.299,.31)
		caption("人气推荐" if x<0 else "外卖取餐",x,1.132,.208,.064,"#b41822")

# UV windows exclude the border texels between adjacent product photographs.
func picture(index: int,x: float,y: float,z: float,w: float,h: float) -> void:
	var base := Vector2(index%3,floori(index/3.))
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		var mapped: Vector2 = (uv-Vector2(.5,.5))*Vector2(minf(1.,w/h),minf(1.,h/w))
		mesh.set_uv((base+mapped*.975+Vector2(.5,.5))/Vector2(3,2))
		mesh.set_normal(Vector3.BACK)
		mesh.add_vertex(Vector3((uv.x-.5)*w,(.5-uv.y)*h,0))
	var inst: MeshInstance3D = shop.primitive(mesh.commit(),origin+Vector3(x,y,z),PHOTO)
	inst.name = "TeaPoster%d"%index
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func poster(x: float,y: float,z: float,w: float,index: int) -> void:
	var item: Array = Products.items[index]
	box(x,y,z,w+.03,w*1.325+.03,.037,frame)
	box(x,y,z+.021,w,w*1.325,.01,print_stock)
	picture(index,x,y-w*.154,z+.029,w,w)
	box(x,y+w*.505,z+.03,w,w*.315,.006,red)
	caption(item[0],x-w*.106,y+w*.52,z+.037,w*.109)
	caption("¥%d"%item[2],x+w*.347,y+w*.522,z+.037,w*.157)

func menu() -> void:
	# Keep the rail behind the clerk's head and above the work surface.
	box(-.18,2.43,-.94,3.69,.073,.097,steel)
	for i in 6:
		var x := -.18+(i-2.5)*.585
		var item: Array = Products.items[i]
		box(x,2.213,-.917,.58,.516,.069,frame,.012)
		box(x,2.213,-.877,.559,.489,.017,print_stock)
		picture(i,x-.085,2.263,-.864,.386,.383)
		box(x+.197,2.265,-.866,.158,.381,.009,red)
		caption("招牌" if i == 0 else "热卖" if i == 5 else "人气",x+.196,2.382,-.856,.051)
		caption(str(item[2]),x+.197,2.245,-.856,.123)
		caption("元",x+.196,2.122,-.856,.053)
		caption(item[0],x,2.018,-.863,.074,"#4e1917")
		box(x,2.475,-.94,.04,.16,.043,frame)

func counter() -> void:
	# A shallow hand-off ledge over the recess for the clerk's knees.
	box(-.18,.647,-.294,3.38,.816,.32,white)
	box(-.18,.305,-.116,3.38,.121,.046,steel)
	box(-.18,.694,-.117,3.38,.646,.043,red)
	for i in 71:
		box(-1.826+i*.047,.694,-.086,.024,.627,.016,red)
	box(-.18,1.055,-.239,3.453,.060,.537,white,.012)
	box(-.18,1.016,-.08,3.369,.016,.039,leds)
	box(-.18,.69,-.059,1.88,.432,.064,red,.022)
	caption("蜜雪冰城",-.18,.751,-.022,.235)
	caption("M I X U E    ·    冰 淇 淋 与 茶",-.18,.561,-.022,.067)
	for x in [-1.5,1.14]:
		box(x,.688,-.047,.59,.557,.052,print_stock)
		picture(2 if x < 0 else 4,x,.688,-.014,.572,.54)
	shop._tea_counter_display(origin.x-.716,origin.x+1.514,origin.z+.033,white,red)
	poster(-.27,1.302,-.089,.31,3)
	box(-.27,1.098,-.167,.36,.024,.195,frame)
	box(-1.56,1.1,-.164,.469,.03,.26,steel,.01)
	for x in [-1.67,-1.49]:
		cup(x,1.115,-.178)
	# Order number display and counter locator
	for x in [-1.5,.97]:
		box(x,2.401,.014,.614,.159,.089,red,.026)
		box(x,2.481,.014,.081,.061,.077,steel)
	caption("取 餐",-1.50,2.401,.063,.109,"#d4cabe",true)
	caption("点 单",.97,2.401,.063,.109,"#d4cabe",true)

func cup(x: float,y: float,z: float) -> void:
	var form := CylinderMesh.new()
	form.top_radius = .052
	form.bottom_radius = .037
	form.height = .156
	form.radial_segments = 20
	shop.mesh_batch(form,"PaperCup",origin+Vector3(x,y+.078,z),white)
	rod(Vector3(x,y+.156,z),Vector3(x,y+.167,z),.114,red)
	rod(Vector3(x,y+.165,z),Vector3(x+.018,y+.232,z),.009,red)
	rod(Vector3(x,y+.077,z+.043),Vector3(x,y+.077,z+.049),.047,red)

func prep_area() -> void:
	box(-.47,.631,-2.844,5.32,.80,.79,steel)
	box(-.47,1.056,-2.827,5.406,.05,.89,white)
	for i in 8:
		var x := -2.789+.662*i
		box(x,.661,-2.442,.647,.714,.024,white)
		box(x,.927,-2.407,.371,.032,.043,steel)
	box(-.51,1.107,-3.233,5.409,.17,.078,steel)
	for z in [-1.79,-3.67]:
		box(0,2.52,z,5.72,.041,.179,leds)
	# Backlit supply wall and stacks of printed takeaway cups
	for y in [1.37,1.84,2.31]:
		box(-.35,y,-4.69,5.67,.057,.53,red)
		box(-.35,y-.038,-4.462,5.62,.016,.032,leds)
		for i in 18:
			var x := -3.0+i*.308
			box(x,y-.245,-4.69,.25,.351,.284,"Merchandise%d"%((i/3+int(y*4))%7))
			box(x,y-.222,-4.537,.186,.091,.021,white)
	for i in 5:
		var x := .02+i*.143
		var top := 1.496-(i%3)*.047
		rod(Vector3(x,1.083,-2.671),Vector3(x,top,-2.671),.102,white)
		for j in 5:
			var y := top-.067*j
			rod(Vector3(x,y-.018,-2.671),Vector3(x,y,-2.671),.112,red if j==4 else steel)
	# Insulated tea dispensers with indicator plates, taps and drip tray
	box(-1.014,1.106,-2.66,1.516,.047,.51,frame)
	for i in 4:
		var x := -1.57+i*.361
		rod(Vector3(x,1.13,-2.72),Vector3(x,1.71,-2.72),.301,steel)
		for y in [1.155,1.69]:
			rod(Vector3(x,y-.027,-2.72),Vector3(x,y+.027,-2.72),.315,frame)
		box(x,1.51,-2.57,.166,.105,.022,red)
		caption(["红茶","绿茶","乌龙","四季春"][i],x,1.512,-2.556,.043)
		rod(Vector3(x,1.321,-2.62),Vector3(x,1.321,-2.454),.045,frame)
		rod(Vector3(x,1.278,-2.46),Vector3(x,1.382,-2.46),.031,steel)
	# Soft serve freezer
	box(-2.366,1.532,-2.722,.661,.887,.599,steel,.026)
	box(-2.366,1.591,-2.40,.59,.527,.082,frame,.026)
	box(-2.366,1.77,-2.353,.323,.101,.019,leds)
	caption("MIXUE",-2.366,1.773,-2.338,.071,"#bf1121")
	for i in 3:
		var x := -2.531+i*.165
		rod(Vector3(x,1.382,-2.298),Vector3(x,1.599,-2.189),.042,steel)
		rod(Vector3(x,1.42,-2.387),Vector3(x,1.42,-2.277),.102,steel)
		rod(Vector3(x,1.441,-2.263),Vector3(x,1.655,-2.16),.049,frame)
	box(-2.366,1.13,-2.241,.589,.066,.34,frame)
	# Cup sealer, film rolls and guides
	box(1.078,1.37,-2.68,.378,.578,.305,red,.019)
	box(1.078,1.526,-2.472,.382,.206,.282,steel,.015)
	box(1.078,1.125,-2.462,.378,.072,.414,frame)
	for x in [.982,1.182]:
		rod(Vector3(x,1.705,-2.717),Vector3(x,1.705,-2.466),.176,white)
		rod(Vector3(x,1.705,-2.467),Vector3(x,1.705,-2.452),.068,frame)
	for i in 6:
		var x := 1.484+i*.104
		var key := "Merchandise%d"%(i/2)
		rod(Vector3(x,1.081,-2.67),Vector3(x,1.42,-2.67),.092,key)
		rod(Vector3(x,1.42,-2.67),Vector3(x,1.478,-2.67),.046,white)
		box(x,1.48,-2.636,.023,.031,.121,white)
	# Chilled display case left of pickup
	box(-2.649,1.316,-1.41,1.018,2.137,.749,white,.02)
	box(-2.649,1.303,-1.028,.943,1.71,.04,frame)
	box(-2.649,2.264,-1.022,.921,.179,.051,steel)
	for j in 5:
		var y := .535+j*.316
		box(-2.65,y,-.911,.916,.028,.263,white)
		for i in 7:
			var x := -3.02+i*.123
			var key := "Merchandise%d"%((i/3+2*j)%7)
			rod(Vector3(x,y+.02,-.905),Vector3(x,y+.217,-.905),.099,key)
			rod(Vector3(x,y+.217,-.905),Vector3(x,y+.242,-.905),.054,white)
	box(-2.65,1.296,-.771,.941,1.705,.013,"GlazedStorefront")
	for x in [-3.103,-2.193]:
		box(x,1.31,-.784,.021,1.716,.022,leds)

func shutter() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(5.556,.067,.045)
	var rows := MultiMesh.new()
	rows.mesh = mesh
	rows.transform_format = MultiMesh.TRANSFORM_3D
	rows.instance_count = 33
	for i in rows.instance_count:
		rows.set_instance_transform(i,Transform3D(Basis(Vector3.RIGHT,.14),Vector3(0,.274+.068*i,.158)))
	var screen := MultiMeshInstance3D.new()
	screen.name = "MixueShutter"
	screen.position = origin
	screen.multimesh = rows
	screen.material_override = shop.materials[steel]
	screen.visible = false
	shop.section.add_child(screen)
	shop._active_shop.shutter = screen
