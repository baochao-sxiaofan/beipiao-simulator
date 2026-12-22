@tool
extends "res://street/shops/fittings.gd"
## Coordinates in metres from the middle of the street elevation, inside is -Z.
const Prints = preload("res://street/textures/signs/wenming_prints.png")
const Layout = preload("res://street/street_layout.gd")
const Products = preload("res://street/street_interactions.gd")
var tenant: String
var linen: String
var bronze: String

func furnish(road, key: String, left: float, right: float) -> void:
	host = road
	tenant = key
	id = "Wenming_"+key
	origin = Vector3((left+right)*.5,0,Layout.WENMING_SHOP_FRONT)
	hours = host._wm_shop_hours(key)
	width = right-left
	edge = width*.5-.18
	prepare_finishes(Prints,key=="phone")
	bronze = material("BlackBronze","#493a2f",9)
	linen = material("Limestone","#c9bba3",10)
	frame = bronze
	fit_out()

func footprint(x: float,z: float,w: float,d: float) -> void:
	host.solid(origin.x+x-w*.5,origin.x+x+w*.5,origin.z+z-d*.5,origin.z+z+d*.5)

func light(x: float,y: float,z: float,tint: String,energy: float,radius: float,day := .38) -> void:
	host._add_shop_light(tenant,origin+Vector3(x,y,z),Color(tint),energy,radius,day)

func room(wall: String,floor_key: String,trim: String) -> void:
	box(0,.194,-3.40,2*edge,.092,6.86,floor_key)
	box(0,1.84,-6.77,2*edge,3.2,.14,wall)
	for side: float in [-1,1]:
		box(side*(edge-.026),1.84,-3.4,.052,3.2,6.77,wall)
		box(side*(edge-.063),.32,-3.4,.028,.16,6.77,trim)
		box(side*(edge+.068),1.49,.031,.202,2.68,.18,trim)
		box(side*(edge+.068),.337,.046,.207,.364,.20,bronze)
	box(0,3.36,-3.37,edge*2,.14,6.74,wall)
	for z: float in [-.8,-3.62,-5.97]:
		box(0,3.18,z,edge*2,.072,.074,trim)
		var count := maxi(3,roundi(edge*1.23))
		for i in count:
			var x := lerpf(.4-edge,edge-.4,float(i)/(count-1))
			cyl(x,3.107,z,.132,.11,trim)
			cyl(x,3.046,z,.108,.013,lamp)

func portal(x: float,half: float,trim: String,sign_text: String) -> void:
	var centre := origin.x+x
	host._entry_step(centre-half-.043,centre+half+.043,origin.z,.251)
	for s: float in [-1,1]:
		var hinge := origin+Vector3(x+s*half,.25,-.155)
		host._add_hinged_door(tenant,hinge,half-.007,.25,2.445,trim,s*1.39,s>0)
		box(x+s*(half+.038),1.40,-.065,.076,2.32,.194,trim)
		box(x+s*(half+.038),1.40,.035,.012,2.285,.008,steel)
	box(x,2.578,-.054,2*half+.12,.255,.202,trim)
	caption(sign_text,x,2.58,.054,.089)
	box(x,.25,-.735,half*1.86,.017,.662,material("Doormat","#48423b",6))
	for i in 10:
		box(x,.26,-1.+.056*i,half*1.83,.003,.012,dark)

func pane(a: float,b: float,trim: String,sill := .366) -> void:
	var x := (a+b)*.5
	box(x,(sill+.16)*.5,-.016,b-a,sill-.16,.186,trim)
	box(x,sill,.013,b-a,.041,.21,trim,.008)
	# Unbroken tall display glass so the mullion never crosses product artwork.
	box(x,(2.68+sill)*.5,-.055,b-a-.042,2.68-sill,.011,GLASS)
	for px in [a+.019,b-.019]:
		box(px,(2.68+sill)*.5,-.041,.038,2.68-sill,.083,trim)
		box(px,(2.68+sill)*.5,.005,.012,2.68-sill,.009,steel)
	box(x,2.67,-.048,b-a,.094,.178,trim)

func shopfront(trim: String,sign_text: String) -> void:
	frame=trim
	portal(0,.825,trim,sign_text)
	pane(-edge,-.90,trim)
	pane(.90,edge,trim)

func fascia(copy: String,back: String,ink: String,size: float,weight: int,sub: String) -> void:
	title=copy
	panel=lit("Board",back,11,0.,.28)
	face=lit("Lettering",ink,8,0.,1.59)
	box(0,3.173,.035,width-.036,1.008,.322,frame,.012)
	box(0,3.18,.207,width-.12,.92,.041,panel)
	for y: float in [2.708,3.645]:
		box(0,y,.227,width-.104,.025,.038,brass)
	for y: float in [2.77,3.59]:
		for s: float in [-1,1]:
			cyl(s*(edge-.04),y,.24,.014,.02,steel)
	letters(0,3.285,size,weight,1.,.233)
	caption(sub,0,2.886,.24,.119,"#e2cca1")
	box(0,2.647,.094,width-.06,.054,.394,frame)
	box(0,2.616,.213,width-.39,.012,.043,lamp)

func globe_lamp(x: float,y: float,z: float,d: float,top := 3.29) -> void:
	cyl(x,(top+y)*.5,z,.012,top-y,bronze)
	cyl(x,y+d*.38,z,.076,.107,brass)
	oval(Vector3(x,y,z),Vector3(d,d*.77,d),lamp)
	cyl(x,y-d*.37,z,d*.34,.022,brass)

func till(x: float,y: float,z: float) -> void:
	box(x,y+.02,z,.35,.04,.225,bronze,.012)
	cyl(x,y+.13,z,.048,.2,dark)
	box(x,y+.236,z,.339,.232,.042,dark,.013,Basis(Vector3.RIGHT,.21))
	box(x,y+.21,z+.041,.197,.078,.015,frame)
	box(x+.28,y+.066,z,.145,.132,.138,dark,.014)
	box(x+.28,y+.127,z+.011,.096,.048,.014,paper)

func side_blade(x: float,copy: String,bg: String) -> void:
	for y: float in [2.92,3.42]:
		box(x,y,.40,.044,.044,.4,bronze)
	box(x,3.17,.793,.132,.72,.597,bronze,.022)
	for s: float in [-1,1]:
		box(x+.071*s,3.17,.793,.013,.687,.556,bg)
		caption(copy,x+.081*s,3.17,.793,.145,IVORY,bold,s*PI*.5)

func vase(x: float,y: float,z: float,k: int,flowers: bool) -> void:
	var pot := material("Celadon","#779588",8) if k%2==0 else porcelain
	cyl(x,y+.116,z,.155,.218,pot)
	oval(Vector3(x,y+.16,z),Vector3(.236,.237,.236),pot)
	cyl(x,y+.256,z,.11,.10,pot)
	for i in 9:
		var t := i*2.4+k*1.54
		var p := Vector3(x,y+.28,z)
		var q := p+Vector3(.192*cos(t),.185+.071*(i%4),.163*sin(t))
		rod(p,q,.009,host.wm.foliage_a)
		for s: float in [-1,1]:
			var leaf := q-Vector3(0,.082,0)+Vector3(cos(t)*s,.43,sin(t)*s)*.051
			host.mesh_batch(globe,"Leaf",origin+leaf,host.wm.foliage_b if i%3 else host.wm.foliage_a,
				Basis.from_euler(Vector3(.37,-t,.69*s)).scaled_local(Vector3(.17,.022,.065)))
		if flowers:
			var petal: String = [host.wm.petal_pink,host.wm.petal_cream,host.wm.petal_rose,host.wm.petal_gold,host.wm.petal_lilac][(k+i/7)%5]
			for j in 5:
				var a := TAU*j/5.
				oval(q+Vector3(.031*cos(a),.014*sin(2*a),.031*sin(a)),Vector3(.072,.069,.042),petal,-a)
			oval(q+Vector3.UP*.023,Vector3(.061,.062,.06),petal)

