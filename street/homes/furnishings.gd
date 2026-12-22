extends "res://street/street_geometry.gd"
## All coordinates in metres. Back of the cutaway lies at z=0.
const Interior = preload("interior.gdshader")
const Wood = preload("res://street/textures/pbr/wood_base.png")
const COLORS := {
	"ash":["#be976e",1],"teak":["#865337",1],"walnut":["#523326",1],"slats":["#b77a48",2],
	"oak":["#ca9e73",2],"smoked":["#825436",2],"terra":["#a18669",3],"sage":["#75938a",3],
	"porcelain":["#d3d0be",3],"marble":["#e4d9c8",4],"slate":["#474846",4],
	"plaster":["#e6dbc4",5],"ochre":["#bb8e67",5],"blue":["#426068",5],"blush":["#c58e7e",5],
	"mint":["#698e81",6],"raw":["#999283",6],"stone":["#777875",6],"rust":["#85513e",6],
	"ink":["#252627",0],"graphite":["#393b3b",0],"paper":["#f8e9cc",0],"enamel":["#e1dfd4",0],
	"linen":["#eadbc1",7],"sand":["#bb956a",7],"wine":["#9c4033",7],"ocean":["#427079",7],
	"cognac":["#b16438",7],"wool":["#7c786e",7],"flax":["#c7ad89",8],"check":["#416476",8],
	"red":["#aa473a",8],"steel":["#bdbcb1",9],"brass":["#b88646",9],"bulb":["#ffbd64",10],
	"screen":["#517581",10],"sky":["#98b9c1",11],"kilim":["#8d4834",12],"carpet":["#968e7b",12],
	"leaf":["#3c6344",0],"lime":["#809258",0],"soil":["#362d25",0]
}
var size_m: Vector2
var window_depths := Vector4.ZERO
var windows: Array[Vector4] = []
var day_light := 1.
var mode := 0
var beds: Array[Vector2] = []
var entry: Vector2
var stairs: Vector2

func finish_materials() -> void:
	var panel := StandardMaterial3D.new()
	panel.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	panel.albedo_color = Color(.39,.576,.642,.32)
	panel.roughness = .164
	materials["glazing"] = panel
	for id: String in COLORS:
		var m := ShaderMaterial.new()
		m.shader = Interior
		m.set_shader_parameter("tint",Color(COLORS[id][0]))
		m.set_shader_parameter("kind",COLORS[id][1])
		m.set_shader_parameter("wood",Wood)
		m.set_shader_parameter("patina",Patina)
		m.set_shader_parameter("room",size_m)
		m.set_shader_parameter("daylight",day_light)
		m.set_shader_parameter("window_count",windows.size())
		m.set_shader_parameter("depths",window_depths)
		var glazing := PackedVector4Array(windows)
		glazing.resize(4)
		m.set_shader_parameter("windows",glazing)
		materials[id] = m

func piece(x:float,y:float,z:float,w:float,h:float,d:float,key:String,r:=0.,rot:=0.) -> void:
	var at := Vector3(x,y,z)
	var dims := Vector3(w,h,d)
	var frame := Basis(Vector3.UP,rot)
	if r>0:
		rounded_block(at,dims,r,key,frame)
	else:
		block(at,dims,key,frame)

func post(x:float,z:float,y:float,h:float,dia:float,mat:String) -> void:
	tube(Vector3(x,y,z),Vector3(x,y+h,z),dia,mat)

func occupy(x:float,z:float,w:float,d:float) -> void:
	solid(x-w/2,x+w/2,z-d/2,z+d/2)

func lamp(x:float,z:float,y:float) -> void:
	post(x,z,y,.033,.18,"brass")
	post(x,z,y,.28,.023,"brass")
	var shade := CylinderMesh.new()
	shade.top_radius = .105
	shade.bottom_radius = .17
	shade.height = .19
	mesh_batch(shade,"Shade",Vector3(x,y+.35,z),"bulb")
	var light := OmniLight3D.new()
	light.position = Vector3(x,y+.46,z)
	light.light_color = Color("#ffb458")
	light.light_energy = .56
	light.omni_range = 1.35
	section.add_child(light)

func flowers(x:float,z:float,y:float,s:=1.) -> void:
	if y<.06: occupy(x,z,.274*s,.274*s)
	mesh_batch(MeshKit.ceramic_pot_mesh(.16,.11,.26),"Pot",Vector3(x,y,z),"paper" if mode>2 else "rust",Basis.from_scale(Vector3.ONE*s))
	post(x,z,y+.22*s,.03*s,.28*s,"soil")
	for i in 14:
		var a := i*2.4
		var dir := Vector3(sin(a),0,cos(a))
		var root := Vector3(x,y+.235*s,z)
		var tip := root+(dir*(.05+.037*(i%6))+Vector3.UP*(.24+.089*(i%5)))*s
		tube(root,tip,.011*s,"leaf")
		var shape := Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,.55+.21*(i%6))
		var leaf := SphereMesh.new()
		leaf.radial_segments = 8
		leaf.rings = 5
		mesh_batch(leaf,"Blade",tip,"leaf" if i%3 else "lime",shape.scaled_local(Vector3(.114,.20,.032)*s))

func book_stack(x:float,z:float,y:float) -> void:
	for i in 3:
		var a := .27*sin(i*2.)
		piece(x,y+.014+i*.042,z,.22,.036,.27,["blue","paper","rust"][i],.005,a)
		piece(x,y+.014+i*.042,z,.223,.024,.253,"linen",0,a)

func legs(x:float,z:float,w:float,d:float,h:float,key:String) -> void:
	for dx:float in [-w/2,w/2]:
		for dz:float in [-d/2,d/2]:
			piece(x+dx,h/2,z+dz,.052,h,.052,key,.009)

func chair(x:float,z:float,side:float,mat:String) -> void:
	legs(x,z,.36,.36,.43,mat)
	piece(x,.45,z,.46,.085,.45,"sand",.04)
	for dx:float in [-.17,.17]:
		post(x+dx,z+side*.196,.47,.39,.033,mat)
	piece(x,.82,z+side*.196,.46,.17,.052,mat,.022)
	occupy(x,z,.45,.45)

func desk(x:float,z:float,pc:=false) -> void:
	piece(x,.745,z,1.32,.065,.61,"teak" if mode<2 else "ash",.019)
	legs(x,z,1.21,.48,.73,"graphite")
	occupy(x,z,1.32,.61)
	chair(x+.1,z+.56,1,"teak")
	book_stack(x-.46,z,.785)
	if pc:
		piece(x+.08,.798,z,.53,.032,.315,"ink",.01)
		piece(x+.08,.964,z-.148,.53,.33,.024,"ink",.009)
		piece(x+.08,.973,z-.133,.50,.283,.009,"screen")
		for i in 5:
			piece(x+.08,.816,z+.035*i-.062,.48,.006,.014,"wool")
	else:
		piece(x+.05,.783,z,.28,.012,.23,"paper",0,.19)
		piece(x+.08,.794,z,.014,.01,.17,"blue",0,-.44)
	post(x+.49,z,.78,.14,.089,"paper")
	post(x+.49,z,.92,.003,.077,"walnut")

func chest(x:float,z:float,w:float,h:float,mat:String,count:=2) -> void:
	occupy(x,z,w,.51)
	piece(x,h/2,z,w,h,.49,mat,.014)
	piece(x,h,z,w+.035,.038,.53,mat,.012)
	for i in count:
		var px := x-w/2+(i+.5)*w/count
		piece(px,h/2+.029,z+.253,w/count-.018,h-.099,.035,mat,.008)
		piece(px,minf(.95,h*.75),z+.286,.12,.022,.031,"brass",.006)

func bed(x:float,z:float,width:float,fabric:String,wood:String) -> void:
	occupy(x,z+.99,width+.08,2.13)
	beds.append(Vector2(x,z+2.09))
	legs(x,z+1.02,width-.12,1.85,.26,wood)
	piece(x,.25,z+1.03,width+.08,.165,2.04,wood,.036)
	if mode==0:
		for e:float in [z,z+2.04]:
			for i in 8:
				post(x-width*.45+width*.9*i/7,e,.25,.42,.024,wood)
			tube(Vector3(x-width/2,.67,e),Vector3(x+width/2,.67,e),.046,wood)
	else:
		piece(x,.58,z,width+.12,1.01,.105,wood,.044)
		if mode>=3:
			for i in 5:
				piece(x+width*.2*(i-2),.765,z+.065,width*.2-.008,.52,.109,"sand",.04)
	piece(x,.398,z+1.037,width,.226,1.97,"linen",.085)
	var pillows := 2 if width>1.41 else 1
	for i in pillows:
		var px := x+width*((i+.5)/pillows-.5)
		piece(px,.575,z+.336,width/pillows*.85,.166,.406,"paper",.078,.04-i*.13)
	piece(x,.538,z+1.27,width+.057,.141,1.426,fabric,.065)
	piece(x,.62,z+.665,width+.062,.089,.246,"linen",.043)
	for side:float in [-1.,1.]:
		piece(x+side*(width/2+.008),.424,z+1.28,.071,.27,1.375,fabric,.034)
	if mode>1:
		piece(x,.62,z+1.693,width+.09,.04,.39,"flax" if mode<4 else "cognac",.019)
		for t in [-.146,.146]:
			piece(x,.642,z+1.693+t,width+.086,.006,.016,"linen")

func painting(x:float,y:float,z:float,s:=1.) -> void:
	piece(x,y,z,1.26*s,.85*s,.052,"walnut",.012)
	piece(x,y,z+.031,1.2*s,.79*s,.016,"paper")
	piece(x,y,z+.041,1.08*s,.67*s,.008,"sand")
	tube(Vector3(x+.2*s,y+.11*s,z+.047),Vector3(x+.2*s,y+.11*s,z+.053),.26*s,"wine")
	for i in 16:
		var t := (i-7.5)*.066*s
		var h := (.21+.099*sin(4.2+i*.47))*s
		piece(x+t,y-.33*s+h/2,z+.052,.067*s,h,.009,"ocean")
		var h2 := (.103+.058*sin(.51*i))*s
		piece(x+t,y-.33*s+h2/2,z+.062,.067*s,h2,.009,"blue")

func lounge(x:float,z:float,fabric:String) -> void:
	# Sofa against the rear edge of the rug, low open media console at the front.
	piece(x,.016,z+1.39,3.03,.023,2.46,"kilim" if mode==3 else "carpet")
	legs(x,z+.48,2.29,.67,.19,"walnut")
	piece(x,.238,z+.48,2.54,.216,.95,fabric,.065)
	piece(x,.61,z+.13,2.51,.60,.25,fabric,.101)
	for side:float in [-1.,1.]:
		piece(x+side*1.19,.48,z+.49,.20,.4,.94,fabric,.079)
		piece(x+side*.91,.677,z+.448,.40,.417,.163,"flax" if side<0 else "wine",.069,.27*side)
	for i in 3:
		piece(x+(i-1)*.72,.39,z+.591,.711,.194,.73,fabric,.08)
		rounded_block(Vector3(x+(i-1)*.72,.698,z+.275),Vector3(.691,.53,.213),.094,fabric,Basis(Vector3.RIGHT,-.15))
	occupy(x,z+.5,2.54,.95)
	legs(x,z+1.86,1.07,.46,.397,"brass" if mode>=4 else "walnut")
	piece(x,.42,z+1.86,1.29,.076,.65,"marble" if mode>=4 else "teak",.036)
	book_stack(x-.29,z+1.87,.46)
	flowers(x+.35,z+1.79,.46,.54)
	occupy(x,z+1.86,1.29,.65)

func kitchen(x:float,z:float,w:float) -> void:
	var timber := "walnut" if mode>=4 else "teak"
	chest(x+w/2-.36,z+.34,w-.72,.854,timber,5)
	piece(x+w/2-.36,.889,z+.34,w-.68,.082,.682,"marble",.028)
	piece(x+w/2-.36,1.348,z+.03,w-.72,.88,.04,"porcelain")
	var sink := x+w-1.27
	piece(sink,.938,z+.337,.613,.024,.41,"steel",.011)
	piece(sink,.951,z+.337,.556,.017,.349,"graphite",.007)
	post(sink,z+.11,.928,.32,.036,"steel")
	tube(Vector3(sink,1.248,z+.11),Vector3(sink,1.248,z+.309),.033,"steel")
	post(sink,z+.309,1.192,.056,.032,"steel")
	piece(x+.493,.944,z+.35,.78,.033,.47,"ink",.013)
	for s:float in [.31,.68]:
		post(x+s,z+.35,.959,.021,.239,"steel")
		post(x+s,z+.35,.975,.018,.172,"graphite")
	post(x+.31,z+.35,.989,.197,.235,"wine")
	post(x+.31,z+.35,1.19,.019,.246,"steel")
	post(x+.31,z+.35,1.204,.033,.051,"ink")
	piece(x+.49,2.10,z+.17,.43,.77,.27,"steel")
	piece(x+.49,1.79,z+.24,.946,.135,.46,"graphite",.034)
	for i in 4:
		var ww := (w-1.74)/4.
		var px := x+.985+ww*(i+.5)
		piece(px,2.053,z+.208,ww-.012,.82,.349,"enamel",.01)
		piece(px,1.72,z+.392,.147,.026,.036,"brass",.01)
		post(x+1.09+i*.113,z+.136,.93,.144+.031*(i%3),.085,["wine","paper","blue","teak"][i])
	var fx := x+w-.34
	piece(fx,.954,z+.401,.663,1.90,.728,"steel",.044)
	for i in 2:
		piece(fx,.475+i*.947,z+.793,.656,.927,.076,"enamel",.036)
		piece(fx-.257,.766+i*.383,z+.841,.032,.261,.038,"steel",.015)
	occupy(fx,z+.413,.69,.84)

func dining(x:float,z:float,width:float,places:int) -> void:
	legs(x,z,width-.20,.69,.73,"walnut")
	piece(x,.75,z,width,.085,.91,"marble" if mode>=4 else "ash",.038)
	occupy(x,z,width,.91)
	for s:float in [-1.,1.]:
		for i in places:
			var px := x+width*((i+.5)/places-.5)
			chair(px,z+.677*s,s,"walnut")
			piece(px,.799,z+s*.263,.396,.012,.31,"ocean",.002)
			post(px,z+s*.262,.806,.022,.208,"paper")
			post(px,z+s*.262,.827,.005,.17,"enamel")
			for k in 2:
				piece(px+.133+k*.017,.818,z+s*.25,.009,.011,.214,"walnut")
	flowers(x,z,.805,.62)

func washroom(x:float,z:float,w:float,d:float,has_bath:=false) -> void:
	piece(x+w/2,.016,z+d/2,w,.026,d,"porcelain")
	piece(x+w/2,.514,z+.043,w,.973,.072,"sage")
	piece(x+.41,1.349,z+.046,.68,.773,.048,"brass",.021)
	piece(x+.41,1.353,z+.074,.613,.692,.025,"steel",.011)
	post(x+.701,z+.22,.91,.208,.077,"blue")
	post(x+.701,z+.22,1.114,.054,.041,"paper")
	piece(x+.41,.431,z+.34,.72,.804,.534,"mint",.023)
	piece(x+.41,.847,z+.34,.774,.09,.603,"enamel",.04)
	piece(x+.41,.899,z+.34,.534,.022,.315,"steel",.009)
	post(x+.41,z+.106,.88,.26,.037,"steel")
	tube(Vector3(x+.41,1.14,z+.106),Vector3(x+.41,1.14,z+.282),.037,"steel")
	occupy(x+.41,z+.338,.78,.626)
	var tx := x+w-.437
	piece(tx,.508,z+.21,.427,.824,.19,"enamel",.067)
	piece(tx,.274,z+.483,.411,.451,.558,"enamel",.163)
	piece(tx,.51,z+.519,.416,.062,.51,"paper",.031)
	occupy(tx,z+.458,.46,.8)
	if has_bath: return
	var dx := x+w-.43
	var dz := z+d-.46
	piece(dx,.054,dz,.81,.058,.838,"slate",.02)
	post(dx+.36,dz,.08,1.88,.034,"steel")
	tube(Vector3(dx+.36,1.935,dz),Vector3(dx+.05,1.935,dz),.036,"steel")
	post(dx+.05,dz,1.908,.041,.24,"steel")
	post(dx+.24,dz+.26,.086,.145,.092,"ocean")

func stairs_up(x:float,z:float,down_only:bool) -> void:
	stairs = Vector2(x,z+3.29)
	occupy(x,z+1.5,1.28,3.)
	for i in 12:
		var h := .16+i*.192 if not down_only else .024
		piece(x,h/2,z+2.875-i*.25,1.23,h,.25,"plaster")
		piece(x,h+.021,z+2.875-i*.25,1.266,.046,.27,"walnut",.009)
		if not down_only or i==11:
			post(x-.595,z+2.875-i*.25,h,.841,.034,"brass")
	if not down_only:
		tube(Vector3(x-.595,1.0,z+2.875),Vector3(x-.595,3.112,z+.125),.061,"walnut")
	else:
		piece(x,.061,z+1.5,1.09,.026,2.98,"ink")
		for j in 10:
			piece(x,.075+.003*j,z+2.843-j*.283,1.066,.006,.228,"teak" if j<4 else "walnut")
		for s:float in [-1.,1.]:
			for i in 9:
				post(x+.56*s,z+.1+i*.35,.07,.85,.04,"brass")
			piece(x+.56*s,.93,z+1.5,.056,.064,2.94,"walnut")

func bookcase(x:float,z:float,w:float) -> void:
	occupy(x,z+.19,w,.38)
	piece(x,1.084,z+.05,w,2.16,.061,"walnut")
	for s:float in [-1.,1.]:
		piece(x+s*(w/2-.03),1.084,z+.21,.059,2.16,.35,"teak")
	for i in 6:
		var y := .134+i*.40
		piece(x,y,z+.214,w,.048,.38,"teak")
		if i==5: break
		for j in floori((w-.2)/.083):
			if (j+3*i)%12>=9: continue
			var h := .21+.108*absf(sin(i*7.1+j*.83))
			var px := x-w/2+.123+j*.083
			piece(px,y+h/2+.025,z+.233,.078,h,.225,["wine","blue","lime","sand","paper"][(j*2+i)%5])
			piece(px,y+.092,z+.349,.068,.012,.009,"brass")

func wainscot(z:float,d:float) -> void:
	piece(.037,1.395,z+d/2,.072,2.79,d,"walnut")
	for i in floori(d/.089):
		piece(.088,1.404,z+.05+i*.089,.049,2.74,.056,"teak",.009)
	for i in floori(d/2.28):
		var pz := z+1.39+i*2.28
		piece(.13,1.59,pz,.073,1.45,1.02,"brass",.012)
		piece(.173,1.59,pz,.022,1.39,.96,"linen")
		tube(Vector3(.189,1.78,pz),Vector3(.204,1.78,pz),.581,"wine" if i%2 else "ocean")
		for j in 6:
			piece(.209,1.039+.058*j,pz,.014,.024,.56+j*.034,"walnut")

func television(x:float,z:float,y:float) -> void:
	piece(x,y+.093,z,.59,.169,.096,"ink",.013)
	piece(x,y+.012,z,.711,.032,.242,"ink",.01)
	piece(x,y+.63,z,1.818,1.019,.065,"ink",.02)
	piece(x,y+.635,z-.037,1.76,.961,.009,"blue")
	piece(x,y+.17,z+.041,.45,.016,.01,"steel")

func piano(x:float,z:float) -> void:
	piece(x,.65,z,1.593,1.29,.347,"ink",.029)
	piece(x,1.308,z,1.65,.038,.383,"walnut",.014)
	piece(x,.764,z+.287,1.611,.128,.331,"ink",.016)
	for i in 42:
		piece(x-.711+i*.0346,.847,z+.292,.032,.023,.283,"enamel")
		if i%7 not in [2,6]:
			piece(x-.694+i*.0346,.875,z+.237,.018,.044,.168,"ink")
	for s:float in [-1.,1.]:
		post(x+s*.737,z+.388,0,.733,.058,"ink")
		piece(x+s*.137,1.025,z+.196,.268,.313,.019,"paper")
		for i in 8:
			piece(x+s*.137,.944+i*.027,z+.208,.196,.008,.006,"walnut")
	legs(x,z+.964,.64,.283,.444,"ink")
	piece(x,.473,z+.964,.822,.119,.449,"wine",.055)
	occupy(x,z+.146,1.61,.611)
	occupy(x,z+.964,.822,.449)

func radiator(z:float,w:float) -> void:
	for y:float in [.245,.712]:
		tube(Vector3(.111,y,z-w/2),Vector3(.111,y,z+w/2),.047,"steel")
	for j in 12:
		piece(.114,.49,z-w*.441+j*w*.08,.146,.593,.071,"enamel",.027)
	post(.109,z+w/2,.0,.73,.044,"steel")
	post(.109,z+w/2,.735,.045,.089,"wine")

func aircon(z:float) -> void:
	piece(.132,2.296,z,.232,.337,1.046,"enamel",.061)
	piece(.245,2.213,z,.024,.075,.941,"graphite",.009)
	for j in 3:
		piece(.261,2.189+.02*j,z,.023,.008,.926,"wool")
	piece(.252,2.367,z+.35,.012,.032,.068,"screen")
	tube(Vector3(.141,2.296,z-.516),Vector3(.139,2.296,.0),.05,"enamel")

func calendar(x:float,y:float) -> void:
	piece(x,y,.055,.393,.521,.025,"paper")
	piece(x,y+.192,.071,.393,.135,.012,"wine")
	for j in 5:
		for k in 7:
			piece(x-.147+.049*k,y+.052-j*.054,.072,.022,.027,.013,"wine" if k>4 else "graphite")

func bath(x:float,z:float) -> void:
	occupy(x,z,.793,1.534)
	piece(x,.324,z,.793,.56,1.534,"enamel",.18)
	piece(x,.576,z,.664,.119,1.369,"steel",.053)
	piece(x,.63,z,.618,.028,1.321,"ocean",.013)
	for s:float in [-1.,1.]:
		piece(x+.354*s,.591,z,.091,.107,1.46,"paper",.042)
		piece(x,.591,z+.701*s,.73,.107,.133,"paper",.039)
	post(x-.279,z-.513,.641,.161,.035,"steel")
	tube(Vector3(x-.279,.795,z-.513),Vector3(x-.089,.795,z-.513),.042,"steel")

func side_wardrobe(x:float,z:float,w:float,h:float,mat:String) -> void:
	occupy(x,z,.531,w)
	piece(x,h/2,z,.491,h,w,mat,.018)
	piece(x,h,z,.535,.042,w+.038,mat,.014)
	for i in 2:
		var pz := z+w*(.25 if i else -.25)
		piece(x-.261,h/2+.031,pz,.034,h-.107,w/2-.012,mat,.011)
		piece(x-.294,.99,z+(.044 if i else -.044),.038,.19,.019,"brass",.008)
