@tool
extends RefCounted
## Shangmao Street. Dimensions in metres, relative to the centre of each storefront.
## The outer face points towards +Z. The pavement is at y=.15.
const Typeface = preload("res://scripts/typeface.gd")
const Brush = preload("res://assets/MaShanZheng-Regular.ttf")
const Pictures = preload("res://street/textures/signs/shangmao_prints.png")
const PrintShader = preload("res://street/mixue_lightbox.gdshader")
const GLASS := "RetailGlazing"
const IVORY := "#eee4d1"
const INK := "#302a25"

var host
var origin: Vector3
var hours: Vector2
var title: String
var id: String
var width: float
var edge: float
var steel: String
var brass: String
var dark: String
var oak: String
var walnut: String
var porcelain: String
var paper: String
var lamp: String
var panel: String
var face: String
var frame: String
var bold := Typeface.at_weight(790)
var globe := SphereMesh.new()

func build(shop, left: float, right: float, front: float) -> void:
	host = shop
	id = host._active_shop.sign_id
	title = host._active_shop.name
	origin = Vector3((left+right)*.5,0,front)
	hours = Vector2(host._active_shop.open_hour,host._active_shop.close_hour)
	width = right-left-.30
	edge = width*.5-.16
	var cool := id in ["conv_shunxin","parcels_cainiao","realty_anju","barber_ajun"]
	prepare_finishes(Pictures,cool)
	fit_out()
	lighting(cool)
	if hours != Vector2(0,24):
		shutter()

func prepare_finishes(atlas: Texture2D, cool: bool) -> void:
	globe.radial_segments = 10
	globe.rings = 5
	globe.radius = .5
	globe.height = 1.
	if not host.materials.has(GLASS):
		var pane: ShaderMaterial = host.materials["GlazedStorefront"].duplicate()
		pane.set_shader_parameter("clear_display",.78)
		host.materials[GLASS] = pane
	steel = material("BrushedSteel","#b7bbb8",9)
	brass = material("Brass","#c5a163",9)
	dark = material("PowderCoat","#2e3132",5)
	oak = material("HoneyOak","#bf8751",5)
	walnut = material("Walnut","#69432d",5)
	porcelain = material("Ceramic","#ded8cb",10)
	paper = lit("Paper","#e3daca",11,.09,1.06)
	lamp = lit("Led","#e6eef1" if cool else "#ffe4bd",8,.23,1.77)
	var print_mat := ShaderMaterial.new()
	print_mat.shader = PrintShader
	print_mat.set_shader_parameter("artwork",atlas)
	host.materials[id+"Print"] = print_mat
	host.register_storefront_sign(print_mat,hours,1.52,.42)

func fit_out() -> void:
	pass

func material(key: String, tint: String, finish := 11) -> String:
	return host.ink("Retail"+key,Color(tint),finish,.09)

func lit(key: String, tint: String, finish: int, day: float, night: float) -> String:
	var name := id+key
	host.ink(name,Color(tint),finish,.05)
	var mat: ShaderMaterial = host.materials[name]
	mat.set_shader_parameter("patina_strength",.12)
	host.register_storefront_sign(mat,hours,night,day)
	return name

func box(x: float,y: float,z: float,w: float,h: float,d: float,key: String,r := 0.,b := Basis.IDENTITY) -> void:
	var at := origin+Vector3(x,y,z)
	if r > 0:
		host.rounded_block(at,Vector3(w,h,d),r,key,b)
	else:
		host.block(at,Vector3(w,h,d),key,b)

func rod(a: Vector3,b: Vector3,d: float,key: String) -> void:
	host.tube(origin+a,origin+b,d,key)

func cyl(x: float,y: float,z: float,d: float,h: float,key: String) -> void:
	rod(Vector3(x,y-h*.5,z),Vector3(x,y+h*.5,z),d,key)

func oval(p: Vector3, size: Vector3, key: String, angle := 0.) -> void:
	host.mesh_batch(globe,"Oval",origin+p,key,Basis(Vector3.UP,angle).scaled_local(size))

func caption(copy: String,x: float,y: float,z: float,size: float,tint := IVORY,
		font: Font = null, yaw := 0.) -> Label3D:
	var pigment := Color(tint)
	if y > 2.56 and pigment.v > .8 and pigment.s < .2:
		pigment = pigment.darkened(.15)
	var label: Label3D = host.text_front(copy,origin+Vector3(x,y,z),size,pigment,yaw,font if font else bold)
	label.visibility_range_end = 32 if size >= .13 else (20 if size >= .075 else 12)
	host.lightbox_lettering(paper,label)
	return label

func photo(idx: int,x: float,y: float,z: float,w: float,h: float) -> void:
	var tile := Vector2(idx%4,floori(idx/4.))
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for uv: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		var crop := (uv-Vector2(.5,.5))*Vector2(minf(1.,w/h),minf(1.,h/w))
		mesh.set_uv((tile+crop*.965+Vector2(.5,.5))*.25)
		mesh.set_normal(Vector3.BACK)
		mesh.add_vertex(Vector3((uv.x-.5)*w,(.5-uv.y)*h,0))
	var inst: MeshInstance3D = host.primitive(mesh.commit(),origin+Vector3(x,y,z),id+"Print")
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inst.visibility_range_end = 29

func print_frame(idx: int,x: float,y: float,z: float,w: float,h: float,copy: String) -> void:
	box(x,y,z,w+.042,h+.042,.055,frame,.009)
	box(x,y,z+.029,w,h,.012,paper)
	photo(idx,x,y+h*.095,z+.037,w-.024,h*.78)
	caption(copy,x,y-h*.392,z+.039,minf(h*.11,w/(copy.length()+.5)),INK)

# Divide glass on the actual door jambs. Single swing doors open inwards.
func window(a: float,b: float,base := .27,z := -.08) -> void:
	if base > .22:
		box((a+b)*.5,(base+.20)*.5,z,b-a,base-.20,.16,frame)
	var height := 2.46-base
	var y := base+height*.5
	box((a+b)*.5,y,z,b-a-.043,height-.054,.009,GLASS)
	for x: float in [a+.018,b-.018]:
		box(x,y,z,.038,height,.072,frame)
		box(move_toward(x,(a+b)*.5,.022),y,z+.016,.01,height,.016,dark)
	for rail: float in [base+.023,2.437]:
		box((a+b)*.5,rail,z,b-a,.047,.074,frame)

# Both leaves pivot inward from symmetric jambs. Keep the centreline clear of furniture.
func entry(w: float, angle := 1.07) -> void:
	host._entry_step(origin.x-w*.5,origin.x+w*.5,origin.z,.249)
	box(0,.242,-.64,w-.06,.018,.51,material("Mat","#544845",6))
	for i in 9:
		box(0,.253,-.84+i*.05,w-.13,.003,.012,dark)
	for side: float in [-1,1]:
		var hinge := Vector3(side*(w*.5-.041),.249,-.105)
		var leaf := -side*(w*.5-.069)
		var turn := Basis(Vector3.UP,-side*angle)
		box(side*(w*.5-.014),1.36,-.076,.033,2.21,.098,frame)
		var centre := hinge+turn*Vector3(leaf*.5,1.016,0)
		host.block(origin+centre,Vector3(absf(leaf)-.031,1.998,.011),GLASS,turn)
		for dx: float in [0.,leaf]:
			host.block(origin+hinge+turn*Vector3(dx,1.016,0),Vector3(.032,2.036,.041),frame,turn)
		for y: float in [.048,2.012]:
			host.block(origin+hinge+turn*Vector3(leaf*.5,y,0),Vector3(absf(leaf),.076,.049),frame,turn)
		for y: float in [.22,1.813]:
			host.block(origin+hinge+turn*Vector3(0,y,.012),Vector3(.054,.088,.061),steel,turn)
		var handle := hinge+turn*Vector3(leaf+side*.099,0,0)
		for out: float in [-.071,.071]:
			var pull := handle+turn*Vector3(0,0,out)
			rod(pull+Vector3.UP*.642,pull+Vector3.UP*1.24,.026,steel)
		for y in [.711,1.171]:
			rod(handle+turn*Vector3(0,y,-.071),handle+turn*Vector3(0,y,.071),.022,steel)
		var stripe := hinge+turn*Vector3(leaf*.5,1.309,.012)
		host.block(origin+stripe,Vector3(absf(leaf)-.048,.068,.009),panel,turn)
		var push := hinge+turn*Vector3(leaf+side*.098,1.309,.022)
		caption("推",push.x,push.y,push.z,.05,IVORY,bold,-side*angle)
	box(0,2.37,-.10,w,.183,.085,frame)
	caption(host._active_shop.hours_text,0,2.37,-.052,.085)

# Folded sheet over a dark chassis, drip edge and projecting returns.
func shell(enamel: String, acrylic: String, trim: String, wall: String, floor_key: String,
		panel_night := .28, face_night := 1.79) -> void:
	panel = lit("Panel",enamel,11,0.,panel_night)
	# Only pale channel faces receive dust and UV yellowing. Gold and bronze
	# type use their original finish, as do the matching trim and shop fixtures.
	var opal := Color(acrylic)
	var wear := 0.0
	if opal.v > .8 and opal.s < .1:
		wear = .26
		opal.s *= .48
		opal = opal.darkened(.135)
		face_night *= .94
	elif face_night > 1.:
		opal = opal.darkened(.062)
	face = lit("Acrylic",opal.to_html(false),8,0.,face_night)
	host.materials[face].set_shader_parameter("diffuser_wear",wear)
	if wear > 0.0:
		host.materials[face].set_shader_parameter("detail_strength",.10)
	frame = trim
	box(0,3.086,.074,width,1.036,.174,dark,.012)
	box(0,3.09,.17,width-.023,1.004,.056,panel,.008)
	box(0,3.619,.103,width+.032,.035,.29,steel)
	box(0,2.57,.099,width,.046,.272,frame)
	box(0,2.53,-.038,edge*2,.118,.36,frame)
	box(0,.198,-2.48,2*edge+.08,.044,5.14,floor_key)
	box(0,1.41,-5.04,edge*2,2.46,.09,wall)
	box(0,2.60,-2.54,edge*2,.12,5.06,porcelain)
	for side: float in [-1,1]:
		box(side*(edge+.043),1.42,-2.53,.091,2.53,5.03,wall)
		box(side*(edge-.009),.283,-2.54,.033,.13,4.95,trim)
		box(side*(edge+.075),1.36,.003,.16,2.42,.212,trim)
		box(side*(edge+.074),.309,.025,.162,.245,.204,steel)
		box(side*(edge+.016),1.36,.127,.043,2.41,.051,dark)
		box(side*(edge+.105),3.08,.20,.009,.97,.004,frame)
		for y in [2.66,3.51]:
			rod(Vector3(side*(edge+.045),y,.197),Vector3(side*(edge+.045),y,.212),.019,steel)

func letters(x: float,y: float,size: float,weight := 890, stretch := 1.,z := .206) -> void:
	var font: Font = Brush if weight == 0 else Typeface.at_weight(weight)
	for cap in [false,true]:
		var glyphs := TextMesh.new()
		glyphs.font = font
		glyphs.font_size = 96
		glyphs.pixel_size = size/96.
		glyphs.text = title
		glyphs.depth = .011 if cap else .057
		var at := origin + Vector3(x,y,z+(.061 if cap else .028))
		var node: MeshInstance3D = host.primitive(glyphs,at,face if cap else frame)
		node.scale.x = stretch
		node.name = id+("Letters" if cap else "Returns")

func blade(copy: String,side: float,wide := false) -> void:
	var x := side*(edge+.069)
	var h := .54 if wide else 1.17
	var w := .54 if wide else .408
	for y: float in [3.18-h*.32,3.18+h*.32]:
		box(x,y,.31,.064,.046,.38,dark)
		box(x,y,.207,.10,.145,.022,steel)
	box(x,3.18,.44+w*.5,.135,h,w,frame,.017)
	for side_x: float in [-1,1]:
		box(x+side_x*.069,3.18,.44+w*.5,.012,h-.043,w-.04,panel)
		caption(copy,x+side_x*.078,3.18,.44+w*.5,.174 if wide else .201,IVORY,bold,PI*.5*side_x)

func lighting(cool: bool) -> void:
	var tint := Color("#f3f8ff" if cool else "#ffe5bf")
	var span_x := edge*.49
	for x: float in [-span_x,span_x]:
		for z in [-.48,-3.27]:
			cyl(x,2.505,z,.174,.042,dark)
			cyl(x,2.479,z,.116,.012,lamp)
		var fill: OmniLight3D = host.add_omni_light(origin+Vector3(x,2.19,-1.09),tint,0.,3.66)
		fill.omni_attenuation = 1.08
		host._active_shop.lights.append({"light":fill,"energy":1.19,"day":.46})
	var rear: OmniLight3D = host.add_omni_light(origin+Vector3(0,2.22,-3.49),tint,0.,3.35)
	host._active_shop.lights.append({"light":rear,"energy":.79,"day":.46})
	var spill: SpotLight3D = host.storefront_wash(host.section,origin+Vector3(0,2.50,.27),
		Vector3(0,-1,.36),tint,4.1)
	host._active_shop.lights.append({"light":spill,"energy":1.57})

func pendant(x: float,z: float,y: float,key: String) -> void:
	cyl(x,(2.54+y)*.5,z,.013,2.54-y,dark)
	cyl(x,y+.112,z,.085,.13,brass)
	var shade := CylinderMesh.new()
	shade.top_radius = .049
	shade.bottom_radius = .171
	shade.height = .14
	shade.radial_segments = 20
	shade.rings = 0
	host.mesh_batch(shade,"PendantShade",origin+Vector3(x,y,z),key)
	cyl(x,y-.072,z,.307,.009,lamp)
	oval(Vector3(x,y-.074,z),Vector3(.094,.105,.094),lamp)

func register_pos(x: float,y: float,z: float) -> void:
	box(x,y+.02,z,.34,.04,.23,dark,.012)
	cyl(x,y+.108,z,.043,.18,steel)
	box(x,y+.227,z,.37,.248,.05,dark,.012)
	box(x,y+.228,z+.027,.339,.21,.007,paper)
	box(x,y+.30,z+.032,.34,.07,.007,panel)
	caption("欢迎光临",x,y+.194,z+.033,.051,INK)
	box(x+.278,y+.058,z,.137,.116,.172,dark,.013)
	box(x+.278,y+.128,z,.087,.06,.003,porcelain,0.,Basis(Vector3.RIGHT,.34))

func shutter() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(edge*2,.069,.043)
	var rows := MultiMesh.new()
	rows.mesh = mesh
	rows.transform_format = MultiMesh.TRANSFORM_3D
	rows.instance_count = 33
	for i in rows.instance_count:
		rows.set_instance_transform(i,Transform3D(Basis(Vector3.RIGHT,.16),Vector3(0,.275+i*.068,.124)))
	var screen := MultiMeshInstance3D.new()
	screen.name = id+"Shutter"
	screen.position = origin
	screen.multimesh = rows
	screen.material_override = host.materials[host.paint.shutter]
	screen.visible = false
	host.section.add_child(screen)
	host._active_shop.shutter = screen
	var bottom := MeshInstance3D.new()
	var rail := BoxMesh.new()
	rail.size = Vector3(edge*2,.083,.063)
	bottom.mesh = rail
	bottom.position = Vector3(0,.282,.132)
	bottom.material_override = host.materials[dark]
	screen.add_child(bottom)
	for side: float in [-1,1]:
		var handle := MeshInstance3D.new()
		var grip := BoxMesh.new()
		grip.size = Vector3(.174,.033,.041)
		handle.mesh = grip
		handle.position = Vector3(side*edge*.356,.39,.166)
		handle.material_override = host.materials[dark]
		screen.add_child(handle)
