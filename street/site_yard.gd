extends "res://street/street_geometry.gd"

# The yard and the street share a world. All dimensions below are in metres.
const Finish = preload("site_finish.gd")
const CENTER := Vector3(34,.19,-77)
const BOUNDS := Rect2(-30,-15,45,30)
const MIX_OFFSET := Vector3(-10,0,0)
const WALL_OFFSET := Vector3(-10,0,6.22)
const LOAD := 2
const MIX := Vector2(-11.65,-.85)
const DROP := Vector2(.81,-.85)
const BRICKS := Vector2(.81,7.15)
const WALL := Vector2(-11.65,7.15)
var overview := 0.
var obstacles: Array[Rect2] = []
const STOPS := [MIX,MIX,DROP,BRICKS,WALL,MIX]
const LABELS := ["和水泥","装砂浆","卸砂浆","装砖","卸砖砌墙","返回和料"]
const SECONDS := [.92,.64,.68,1.04,1.04]
const YAW := [PI,PI/2,PI/2,0.,-PI/2,PI/2]
const Actor = preload("street_actor.gd")
var actor: Actor
var camera: Camera3D
var old_camera: Transform3D
var old_fov: float
var old_actor: Transform3D
var mixer: Node3D
var cart: Node3D
var wheel: Node3D
var mortar: Node3D
var shovel: Node3D
var blade_load: Node3D
var bundle: Node3D
var hat: Node3D
var stream: Node3D
var placed: Array[Node3D] = []
var stock: Array[Node3D] = []
var stage := 0
var delivered := 0
var at: Vector2 = STOPS[0]
var work := -1.0
var start_pos := Vector2.ZERO
var start_yaw := 0.0
var active := false
var last_delivery := -1.0
var shirt_mesh: Mesh
var shirt_materials := []
var rng := RandomNumberGenerator.new()
var mate: Actor
var mate_hat: Node3D
var mate_at := Vector2(1.4,-2.05)
var view_target := Vector3.ZERO
var grit_mesh := SphereMesh.new()
var tiny_rock := PrismMesh.new()

func _ready() -> void:
	position = CENTER
	rng.seed = 23816
	grit_mesh.radial_segments = 12
	grit_mesh.rings = 6
	for row in [["slab","#988e7b",10],["iron","#464a46",5],["zinc","#9ca6a5",5],["black","#23272a",6],
			["orange","#cd642b",9],["ochre","#e4ae3a",9],["blue","#4b7785",9],["pot","#657977",9],
			["red","#ac4c31",8],["brick","#b66542",8],["sand","#c5a77a",3],["wood","#9f7856",2],
			["grey","#77786f",10],["white","#e4dfc7",0],["net","#427767",6],["rust","#85492e",5],["dust","#9d8e74",3],
			["lime","#a29d8c",10],["rope","#484636",2],["clay","#884834",1],["fired","#a8583d",1],
			["paper","#b6a78b",2],["tarp","#3a5546",6],["mud","#615e52",10],["soil","#886846",3]]:
		var scan := Finish.yard(row[0],Color(row[1]))
		if scan: materials[row[0]] = scan
		else: ink(row[0],Color(row[1]),row[2],.24)
	materials["deck"] = Finish.ground(CENTER)
	materials["ivory"] = Finish.steel(Color("#d3cfbc"),1.8,.12)
	materials["cab"] = Finish.steel(Color("#be5426"),2.2,.21)
	ink("windscreen",Color("#28393e"),4,.06)
	materials["aggregate"] = Finish.surface("concrete_debris",Color("#858177"),1.13,.25)
	materials["mesh"] = ShaderMaterial.new()
	materials["mesh"].shader = preload("site_net.gdshader")
	_build_frame()
	_dress_site()
	_build_tools()
	_build_materials()
	_build_perimeter()
	mate = Actor.new()
	mate.wears_backpack = false
	mate.avatar_model = Actor.Avatar.Model.MAN_2
	mate.avatar_age = Actor.Avatar.Age.MIDDLE_AGED
	mate.name = "BarrowAssistant"
	add_child(mate)
	mate_hat = hat.duplicate()
	add_child(mate_hat)
	mate_hat.hide()
	mate.hide()
	hat.hide()
	bundle.hide()
	shovel.hide()
	stream.hide()
	mortar.hide()
	cart.position = Vector3(MIX.x,0,MIX.y)
	cart.rotation.y = PI/2

func _build_frame() -> void:
	begin_section(self,"StationBuild")
	block(Vector3(-7.5,-.03,0),Vector3(BOUNDS.size.x,.06,BOUNDS.size.y),"deck")
	_station_shell()
	for i in 16:
		tube(Vector3(3.42+i%4*.116,.068+floori(i/4.)*.111,-.25),Vector3(3.42+i%4*.116,.068+floori(i/4.)*.111,3.1),.106,"iron")
	for i in 2:
		block(Vector3(3.59,.24,.22+i*2.48),Vector3(.5,.5,.052),"zinc")
	for side in [-1,1]:
		for j in 4:
			var z := -2.8+j*1.53
			tube(Vector3((4.55 if side>0 else -15.2),0,z),Vector3((4.55 if side>0 else -15.2),1.1,z),.078,"ochre")
			block(Vector3((4.55 if side>0 else -15.2),.09,z),Vector3(.28,.18,.28),"iron")
		for j in 12:
			for y in [.49,.98]:
				block(Vector3((4.55 if side>0 else -15.2),y,-2.61+j*.38),Vector3(.07,.085,.38),"black" if j%2 else "ochre")
	finish_section()
	begin_section(self,"MixingBay")
	section.position = MIX_OFFSET
	for j in 4:
		for i in 3:
			var a := Vector3(-3.52+i*.412,.159+j*.179,-2.47)
			var turn := Basis(Vector3.UP,rng.randf_range(-.075,.075))
			mesh_batch(_sack(),"CementSacks",a,"paper",turn)
			for band in [-1,1]:
				rounded_block(a+turn*Vector3(0,0,.24*band),Vector3(.397,.153,.034),.016,"blue",turn)
			text_front("水泥  42.5",a+turn*Vector3(0,0,.362),.062,Color("#37382c"),turn.get_euler().y)
	for j in 5:
		block(Vector3(-3.62+j*.253,.054,-2.47),Vector3(.207,.09,.91),"wood")
	# Mortar trough and loading ramp.
	for x in [-1.65,2.86]:
		var z := -1.75 if x<0 else -.85
		var a := Vector3(x,0,z)-(MIX_OFFSET if x>0 else Vector3.ZERO)
		for side in [-1,1]:
			block(a+Vector3(side*.53,.32,0),Vector3(.058,.62,.86),"pot")
			block(a+Vector3(0,.32,side*.43),Vector3(1.12,.62,.057),"pot")
			block(a+Vector3(0,.64,side*.43),Vector3(1.16,.06,.076),"zinc")
		block(a+Vector3(0,.289,0),Vector3(1.04,.56,.8),"mud")
		for j in 17:
			var stain := a+Vector3(rng.randf_range(-.52,.52),.642,.434)
			var run := rng.randf_range(.019,.164)
			block(stain-Vector3(0,run*.5,-.027),Vector3(rng.randf_range(.009,.047),run,.006),"lime" if j%3 else "grey")
			_blob(stain,Vector3(.06,.033,.07),"lime")
		mesh_batch(_heap(.513,.4,.052,2),"MortarSurface",a+Vector3(0,.573,0),"grey")
	# Mixer chassis and motor housing.
	for x in [-2.7,-1.84]:
		for z in [-2.65,-2.18]:
			bar(Vector3(x,.05,z),Vector3(x,.99,z),.084,"blue")
		block(Vector3(x,.93,-2.42),Vector3(.12,.125,.81),"blue")
	block(Vector3(-2.34,.75,-2.56),Vector3(1.52,.18,.56),"blue")
	block(Vector3(-2.92,1.1,-2.5),Vector3(.45,.55,.61),"ochre")
	for i in 5:
		block(Vector3(-2.92,.96+i*.07,-2.19),Vector3(.31,.027,.028),"iron")
	finish_section()
	begin_section(self,"RotatingDrum")
	mixer = section
	mixer.position = MIX_OFFSET+Vector3(-2.19,1.36,-2.4)
	mixer.rotation = Vector3(-.26,.44,0)
	var shape: Array[Vector2] = [Vector2(.19,-.54),Vector2(.32,-.51),Vector2(.49,-.27),Vector2(.52,-.19),Vector2(.52,.05),Vector2(.48,.16),Vector2(.306,.405),Vector2(.307,.46),Vector2(.286,.465),Vector2(.26,.38),Vector2(.177,.16)]
	mesh_batch(MeshKit._lathe_y(shape,40),"SteelDrum",Vector3.ZERO,"orange",Basis(Vector3.RIGHT,PI/2))
	for ring in [[.518,-.19,.025,"iron"],[.524,-.11,.036,"black"],[.522,.038,.018,"ochre"],[.303,.46,.022,"zinc"]]:
		_ring(Vector3(0,0,ring[1]),ring[0],ring[2],ring[3])
	tube(Vector3(0,0,.145),Vector3(0,0,.159),.39,"black")
	for i in 48:
		var rot := Basis(Vector3.BACK,i*TAU/48.)
		block(rot*Vector3(.535,0,-.11),Vector3(.034,.03,.055),"iron",rot)
		if i%8==0:
			bar(rot*Vector3(.44,0,.16),rot*Vector3(.309,0,.389),.026,"ochre")
			bar(rot*Vector3(.17,0,.27),rot*Vector3(.263,0,.398),.037,"iron")
	finish_section()

func _build_tools() -> void:
	begin_section(self,"MortarBarrow")
	cart = section
	for side in [-1,1]:
		var x: float = side*.244
		bar(Vector3(x,.95,.22),Vector3(x,.29,1.25),.047,"blue")
		bar(Vector3(x,.96,.2),Vector3(x,.84,.39),.06,"black")
		bar(Vector3(x,.55,.74),Vector3(x,.04,.54),.042,"iron")
		bar(Vector3(x,.04,.54),Vector3(x,.48,.96),.042,"iron")
		block(Vector3(side*.31,.676,.92),Vector3(.035,.34,.76),"blue",Basis(Vector3.BACK,-side*.25))
		block(Vector3(0,.676,.92+side*.36),Vector3(.645,.35,.036),"blue",Basis(Vector3.RIGHT,side*.27))
		block(Vector3(side*.346,.846,.92),Vector3(.046,.048,.82),"zinc")
	block(Vector3(0,.514,.92),Vector3(.59,.05,.72),"iron")
	for side in [-1,1]:
		for j in 3:
			bar(Vector3(side*.29,.556,.68+j*.21),Vector3(side*.36,.826,.68+j*.21),.024,"pot")
		for i in 11:
			var h := rng.randf_range(.035,.132)
			var start := Vector3(side*.361,.853,rng.randf_range(.57,1.25))
			bar(start,start-Vector3(side*h*.25,h,0),rng.randf_range(.008,.024),"grey")
			_blob(start,Vector3(.06,.016,.036),"lime")

	tube(Vector3(-.28,.237,1.25),Vector3(.28,.237,1.25),.064,"zinc")
	finish_section()
	begin_section(cart,"FrontTyre")
	wheel = section
	wheel.position = Vector3(0,.237,1.25)
	tube(Vector3(-.057,0,0),Vector3(.057,0,0),.45,"black")
	for i in 28:
		var spin := Basis(Vector3.RIGHT,i*TAU/28.)
		block(spin*Vector3(0,.225,0),Vector3(.113,.019,.029),"black",spin)
	tube(Vector3(-.068,0,0),Vector3(.068,0,0),.318,"ochre")
	for i in 6:
		var r := Vector3(0,.14,0).rotated(Vector3.RIGHT,i*PI/3)
		bar(Vector3(.072,0,0),r+Vector3(.072,0,0),.023,"zinc")
		bar(Vector3(-.072,0,0),r+Vector3(-.072,0,0),.023,"zinc")
	finish_section()
	begin_section(cart,"WetMortar")
	mortar = section
	block(Vector3(0,.704,.92),Vector3(.595,.235,.67),"grey")
	mesh_batch(_heap(.298,.329,.061,2),"TrayMortar",Vector3(0,.825,.92),"grey")
	finish_section()
	begin_section(self,"Spade")
	shovel = section
	tube(Vector3(0,-.49,0),Vector3(0,.59,0),.041,"wood")
	rounded_block(Vector3(0,-.59,0),Vector3(.229,.305,.023),.011,"zinc")
	tube(Vector3(0,-.56,0),Vector3(0,-.37,0),.052,"iron")
	for side in [-1,1]:
		block(Vector3(side*.111,-.58,.019),Vector3(.012,.253,.055),"iron",Basis(Vector3.BACK,.08*side))
	bar(Vector3(-.111,.59,0),Vector3(.111,.59,0),.041,"orange")
	finish_section()
	begin_section(shovel,"Scoop")
	blade_load = section
	block(Vector3(0,-.59,.061),Vector3(.201,.25,.105),"grey")
	finish_section()
	begin_section(self,"Pour")
	stream = section
	tube(Vector3.ZERO,Vector3.UP,.146,"grey")
	finish_section()
	begin_section(self,"Helmet")
	hat = section
	var plastic := StandardMaterial3D.new()
	plastic.albedo_color = Color("#e8a624")
	plastic.roughness = .46
	materials["hat_shell"] = plastic
	mesh_batch(_hardhat_mesh(),"Hardhat",Vector3.ZERO,"hat_shell")
	for side in [-1,1]:
		for i in 3:
			var z := -.029+i*.015
			var x := .1027*sqrt(1.-pow(z/.122,2))
			rounded_block(Vector3(side*x,.034,z),
				Vector3(.003,.004,.010),.0014,"black",Basis(Vector3.UP,-side*z*7.))
	finish_section()

# One continuous rolled lip and visor. Local +Z faces the worker's gaze.
func _hardhat_mesh() -> ArrayMesh:
	const SIDES := 96
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Oval radius, height and visor extension.
	var profile := [Vector3(.89,.003,0),Vector3(1.05,0,.046),
		Vector3(1.065,.002,.047),Vector3(1.06,.006,.046),
		Vector3(1.012,.008,0),Vector3(1.,.012,0),Vector3(.994,.029,0),
		Vector3(.97,.05,0),Vector3(.92,.068,0),Vector3(.84,.083,0),
		Vector3(.73,.096,0),Vector3(.60,.105,0),Vector3(.45,.111,0),
		Vector3(.32,.114,0),Vector3(.22,.115,0),Vector3(.12,.116,0),Vector3(.05,.116,0)]
	for j in profile.size():
		var ring: Vector3 = profile[j]
		for i in SIDES:
			var a := TAU*i/SIDES
			var x := .104*ring.x*sin(a)
			var z := .124*ring.x*cos(a)
			var visor := ring.z*smoothstep(.51,1.,cos(a))
			var y := ring.y-.15*visor-.011*maxf(0.,-cos(a))*ring.x
			# Shallow reinforcing rib moulded into the crown.
			y += .006*(1.-smoothstep(.009,.021,absf(x)))*smoothstep(.067,.106,ring.y)
			st.add_vertex(Vector3(x,y,z+visor))
			if j>0:
				var b := j*SIDES+i
				var c := j*SIDES+(i+1)%SIDES
				for k in [b-SIDES,b,c,c,c-SIDES,b-SIDES]: st.add_index(k)
	var top := profile.size()*SIDES
	st.add_vertex(Vector3(0,.122,0))
	for i in SIDES:
		for k in [top-SIDES+i,top,top-SIDES+(i+1)%SIDES]: st.add_index(k)
	st.generate_normals()
	return st.commit()

func _fit_hat(worker: Actor, helmet: Node3D) -> void:
	var fit := Vector3(0,.095,-.015) if worker==actor else Vector3(0,.089,-.007)
	helmet.global_transform = worker.global_transform * worker.avatar.head_frame().translated_local(fit)

func _build_materials() -> void:
	begin_section(self,"WallBase")
	section.position = WALL_OFFSET
	block(Vector3(-1.65,.095,1.55),Vector3(2.32,.19,.45),"slab")
	for j in 4:
		for i in 7:
			_brick(Vector3(-2.54+i*.277+.13*(j%2),.231+j*.09,1.49),.083)
		block(Vector3(-1.71+.13*(j%2),.227+j*.09,1.49),Vector3(1.93,.093,.134),"lime")
	for side in [-1,1]:
		block(Vector3(-1.65+side*1.09,.49,1.55),Vector3(.07,.98,.07),"wood")
	bar(Vector3(-2.74,.97,1.55),Vector3(-.56,.97,1.55),.011,"white")
	finish_section()
	begin_section(self,"Pallets")
	section.rotation.y = PI/2
	section.position = Vector3(BRICKS.x,0,BRICKS.y)-section.basis*Vector3(1.55,0,.93)
	for x in [1.55]:
		for i in 5:
			block(Vector3(x-.58+i*.29,.068,1.66),Vector3(.256,.12,.84),"wood")
		for j in 4:
			for i in 5:
				for k in 4:
					_brick(Vector3(x-.56+i*.28+.025*(j%2),.178+j*.094,1.38+k*.17))
	finish_section()
	for i in 10:
		for source in [true,false]:
			begin_section(self,"Stack")
			var pile := stock if source else placed
			pile.append(section)
			var stop: Vector2 = BRICKS if source else WALL
			section.rotation.y = PI/2 if source else 0.
			section.position = Vector3(stop.x,0,stop.y)+section.basis*Vector3(((i%5)-2)*.276,(.55 if source else .59)+.19*floori(i/5.),.54)
			section.visible = source
			if not source: block(Vector3(0,.04,0),Vector3(.274,.192,.135),"lime")
			for k in 2:
				_brick(Vector3(0,k*.094,0))
			finish_section()
	begin_section(self,"CarriedBricks")
	bundle = section
	for k in 2:
		for side in [-1,1]: _brick(Vector3(0,k*.094,side*.083))
	finish_section()

func enter(player: Actor, view: Camera3D) -> void:
	actor = player
	camera = view
	old_camera = camera.transform
	old_fov = camera.fov
	old_actor = actor.transform
	var shirt: MeshInstance3D = actor.clothing.parts["上衣"]
	shirt_mesh = shirt.mesh
	shirt_materials.clear()
	for i in shirt_mesh.get_surface_count(): shirt_materials.append(shirt.get_surface_override_material(i))
	actor.clothing.change("上衣",{"style":"work_vest","color":"#35444b"})
	mate.show()
	mate_hat.show()
	mate_at = Vector2(1.22,-2.13)
	mate.rotation.y = -.45
	overview = 1.
	view_target = CENTER+Vector3(MIX.x,.72,MIX.y)
	actor.reset_pose()
	actor.rotation.y = PI
	at = STOPS[0]
	stage = 0
	work = -1
	delivered = 0
	active = true
	last_delivery = -1
	for i in 10:
		placed[i].hide()
		stock[i].show()
	hat.show()
	camera.fov = 46
	step(0,Vector2.ZERO,false,false)

func leave() -> void:
	if not active: return
	active = false
	for item in [hat,stream,bundle,shovel,mortar,mate,mate_hat]: item.hide()
	var shirt: MeshInstance3D = actor.clothing.parts["上衣"]
	shirt.mesh = shirt_mesh
	for i in shirt_materials.size(): shirt.set_surface_override_material(i,shirt_materials[i])
	shirt_materials.clear()
	actor.transform = old_actor
	actor.reset_pose()
	camera.transform = old_camera
	camera.fov = old_fov

func target_point() -> Vector2:
	return STOPS[stage]

func near_stop() -> bool:
	return at.distance_to(target_point())<=.6

func marker() -> Vector2:
	var target := target_point()
	return camera.unproject_position(CENTER+Vector3(target.x,.034,target.y))

func step(dt: float, direction: Vector2, fast: bool, interact: bool) -> bool:
	if not active: return false
	var prev := at
	last_delivery -= dt
	if work<0 and interact and near_stop():
		if stage==5: stage=0
		work = 0
		start_pos = at
		start_yaw = actor.rotation.y
	if work>=0:
		work = minf(1,work+dt*(1.66 if fast else 1.)/SECONDS[stage])
		var dock := smoothstep(0,.32,work)
		at = start_pos.lerp(target_point(),dock)
		actor.rotation.y = lerp_angle(start_yaw,YAW[stage],smoothstep(.33,.75,work) if stage==1 else dock)
	else:
		var speed := (7.48 if fast else 4.5) * (.91 if stage in [2,4] else 1.)
		var movement := direction.limit_length()*speed*dt
		if stage>=2 and movement.dot(target_point()-at)>0. and (at+movement).distance_to(target_point())<.19:
			movement = target_point()-at
		var steps := maxi(1,ceili(movement.length()/.12))
		for i in steps:
			for axis in [Vector2.RIGHT,Vector2.DOWN]:
				var next: Vector2 = at+movement*axis/steps
				if not _can_walk(next): continue
				if stage>=2:
					# Clearance for the tray and tyre. Allow reversing out of a tight spot.
					var forward := _heading(next,direction)
					if not _can_walk(next+forward*.79) or not _can_walk(next+forward*1.32): continue
				at = next
	var motion := at-prev
	var velocity := motion.length()/maxf(.001,dt)
	actor.position = CENTER+Vector3(at.x,0,at.y)
	var facing := _heading(at,motion) if stage>=2 and work<0 else motion
	actor.animate(facing,velocity if work<0 else 0.,dt)
	_pose_work(dt,motion)
	_assist(dt)
	_fit_hat(actor,hat)
	_update_camera(dt)
	if work<1: return false
	work = -1
	stage += 1
	if stage!=5: return false
	for j in LOAD:
		placed[delivered+j].show()
		stock[9-delivered-j].hide()
	delivered += LOAD
	last_delivery = .74
	bundle.hide()
	return true

func _heading(point: Vector2, motion: Vector2) -> Vector2:
	# Turn the barrow alongside the mixing tub before the return lane ends.
	var dock := Vector2(sin(YAW[stage]),cos(YAW[stage]))
	var distance := point.distance_to(target_point())
	var blend := 1.-smoothstep(.55,2.12,distance)
	return motion.normalized().lerp(dock,blend).normalized()

func _pose_work(dt: float, motion: Vector2) -> void:
	var t := clampf((work-.12)/.88,0.,1.)
	var effort := 0.
	var twist := 0.
	var transfer := 0.
	var plant := smoothstep(.0,.17,work)
	var look := .14
	var forward := 0.
	var step_in := 0.
	var pivot := 0.
	var pivot_angle := 0.
	var base := actor.position-CENTER
	var grips: Array[Vector3] = []
	var axes: Array[Vector3] = [Vector3.BACK,Vector3.FORWARD]
	var bend := .0
	mixer.rotate_object_local(Vector3.BACK,dt*(8. if stage==0 and work>=0 else .7))
	shovel.visible = stage<=1 and work>=0
	stream.visible = stage==2 and t>.38 and t<.89
	mortar.visible = (stage==1 and t>.7) or (stage==2 and t<.69)
	bundle.visible = (stage==3 and t>.27) or (stage==4 and t<.73)
	if stage<2:
		cart.position = Vector3(MIX.x,0,MIX.y)
		cart.rotation = Vector3(0,PI/2,0)
		if work>=0:
			# Drive the blade with a staggered stance, then pull it back towards the hip.
			var drive := smoothstep(0.,.43,t)
			var pull := smoothstep(.43,1.,t)
			effort = drive-.61*pull
			transfer = -.28+.94*drive-.91*pull
			twist = -.19+.42*drive-.34*pull
			look = .48
			var center := Vector3(.048+.054*transfer,1.18-.186*effort,.447+.10*drive-.157*pull)
			var axis := Vector3(.45,.84-.21*pull,-.60-.17*pull).normalized()
			if stage==1:
				var raise := smoothstep(.02,.56,t)
				var pour := smoothstep(.52,.91,t)
				effort = .39-.34*raise+.22*pour
				transfer = -.25+.62*raise
				twist = -.11+.26*raise
				center = Vector3(.026,1.107+.159*raise-.079*pour,.39+.096*raise)
				axis = Vector3(.45,.63-.43*raise+.18*pour,-.77-.13*raise).normalized()
			bend = .27+.44*effort
			forward = .08*effort
			shovel.position = base+actor.basis*center
			shovel.basis = actor.basis*Basis(Quaternion(Vector3.UP,axis))
			if stage==1: shovel.rotate_object_local(Vector3.UP,PI*smoothstep(.54,.89,t))
			blade_load.visible = stage==1 and t<.72
			grips.assign([center-axis*.063,center+axis*.48])
			axes.assign([Vector3.UP,Vector3.UP])
	else:
		var tip := .475*(smoothstep(.14,.54,t)-smoothstep(.68,1.,t)) if stage==2 else 0.
		var loaded := stage in [2,4]
		var gait := actor.stride_weight
		var roll := sin(actor.phase*TAU)
		var tilt := .075+tip+.009*gait*cos(actor.phase*TAU*2.)
		var axle := Vector3(0,.237,1.25)
		cart.rotation = Vector3(tilt,actor.rotation.y,0)
		cart.position = base+actor.basis*axle-cart.basis*axle
		wheel.rotate_x(motion.length()/.237)
		stream.position = Vector3(2.395,.55,-.85)
		stream.scale.y = .22
		bend = (.208 if loaded else .142)+.049*gait+.06*tip
		twist = .047*roll*gait
		look = .105+.36*tip
		if stage==2:
			effort = .32*smoothstep(.0,.12,t)*(1.-smoothstep(.12,.39,t))
			bend += .31*effort
			transfer = -.30*tip
			step_in = tip/.475
			forward = .19*step_in
		var tray := cart.transform*Vector3(0,.61,.85)
		bundle.position = tray
		bundle.basis = cart.basis
		if stage in [3,4] and work>=0 and t>0.:
			# Stack pickup and cart loading share a continuous two-handed lift.
			var picking := stage==3
			var u := t if picking else 1.-t
			for j in LOAD:
				if picking and u>.27: stock[9-delivered-j].hide()
				if not picking and u<=.27: placed[delivered+j].show()
			var pile := stock[9-delivered] if picking else placed[delivered]
			var second := stock[8-delivered] if picking else placed[delivered+1]
			var from := (pile.position+second.position)*.5
			# Stand up before pivoting. Reverse this path when unloading.
			var lift := smoothstep(.27,.78,u)
			var reach := smoothstep(.0,.255,u)*(1.-smoothstep(.78,1.,u))
			var turn := smoothstep(.0,.255,u)*(1.-smoothstep(.34,.72,u))
			var pile_angle := atan2(from.x-base.x,from.z-base.z)
			var angle := angle_difference(cart.rotation.y,pile_angle)
			pivot = turn
			pivot_angle = angle*.83
			actor.rotation.y = cart.rotation.y+pivot_angle*pivot
			twist = angle*turn*.17
			var arc := sin(PI*lift)
			var landing := cart.transform*Vector3(0,.86,.72)
			var load := from.lerp(landing,lift)+Vector3.UP*(arc*.37)
			bundle.position = load
			bundle.basis = cart.basis.slerp(actor.basis,reach)
			effort = reach*(1.-.82*arc)*lerpf(clampf((.98-from.y)*2.4,.5,1.),.72,lift)
			bend += .55*effort+.08*reach
			transfer = .42*turn
			look = .14+.49*reach
			forward = .125*reach*(1.-arc)
			for side in [-1,1]:
				var handle := cart.transform*Vector3(side*.244,.92,.272)
				var goal := load+actor.basis*Vector3(side*.116,-.01,0)
				grips.append(actor.basis.inverse()*(handle.lerp(goal,reach)-base))
				axes[int(side>0)] = Vector3.BACK.slerp(Vector3.DOWN,reach)*side
		else:
			for side in [-1,1]:
				grips.append(actor.basis.inverse()*(cart.transform*Vector3(side*.244,.92,.272)-base))
	if grips.size()==2:
		# Split the hinge between pelvis and lumbar spine. Preserve the walking
		# foot targets while pushing, brace both feet for stationary lifts.
		var hinge := bend*.56
		var pelvis := Vector3(.065*transfer,Actor.HIP_HEIGHT-.027-.222*effort-.038*step_in,forward-.106*effort)
		var brace := plant if stage<2 else 1.-actor.stride_weight
		actor.body.position = actor.body.position.lerp(pelvis,brace)
		actor.body.rotation = Vector3(hinge,twist*.24,-.045*transfer)
		actor.torso_euler = Vector3(bend-hinge,twist*.76,-.058*transfer)
		actor.head.rotation = Vector3(look-bend*.78,-twist*.32,.03*transfer)
		var walking_feet: Array[Transform3D] = []
		if brace>0.:
			for i in 2:
				var side := 2*i-1
				var lead := .154 if stage<2 else .057
				var foot: Node3D = actor.feet[i]
				walking_feet.append(foot.transform)
				# Lead foot turns first. Keep the other planted until weight transfers.
				var stride := smoothstep(.0,.62,pivot) if i==1 else smoothstep(.38,1.,pivot)
				var delta_yaw := pivot_angle*(stride-pivot)
				var lift := .055*sin(PI*stride)
				var z := -side*lead
				if i==0:
					z += .29*step_in
					lift += .058*sin(PI*step_in)
				var ankle := Vector3(side*.164,Actor.ANKLE_HEIGHT+lift,z).rotated(Vector3.UP,delta_yaw)
				var planted := Transform3D(Basis(Vector3.UP,side*.15+delta_yaw),ankle)
				foot.global_transform = foot.global_transform.interpolate_with(actor.global_transform*planted,brace)
		actor.avatar.follow(actor.body,actor.head,actor.feet,actor.elbows,actor.ANKLE_HEIGHT,actor.FOREARM,
			false,actor.Avatar.Hands.UPRIGHT_GRIP,0,.71,actor.torso_euler,grips,axes)
		for i in walking_feet.size(): actor.feet[i].transform = walking_feet[i]

func _brick(pos: Vector3, h := .088) -> void:
	var tone: String = ["clay","fired","fired","brick","brick"][rng.randi_range(0,4)]
	var rot := Basis(Vector3.UP,rng.randf_range(-.018,.018))
	rounded_block(pos,Vector3(.268,h,.158),.006,tone,rot)

func _blob(pos: Vector3, extent: Vector3, key: String) -> void:
	mesh_batch(grit_mesh,"Ballast",pos,key,Basis(Vector3.UP,rng.randf_range(-PI,PI)).scaled_local(extent))

func _ring(pos: Vector3, radius: float, thickness: float, key: String, basis := Basis.IDENTITY) -> void:
	for i in 36:
		var a := Vector3(radius,0,0).rotated(Vector3.BACK,TAU*i/36)
		var b := Vector3(radius,0,0).rotated(Vector3.BACK,TAU*(i+1)/36)
		tube(pos+basis*a,pos+basis*b,thickness,key)

var sack_mesh: ArrayMesh
func _sack() -> ArrayMesh:
	if sack_mesh==null:
		sack_mesh = MeshKit.rounded_box_mesh(Vector3(.412,.194,.721),.067).duplicate()
		var arrays := sack_mesh.surface_get_arrays(0)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i].y *= 1.-.39*pow(absf(v[i].z)/.361,4)
			v[i].x += .007*sin(v[i].z*51.)
		arrays[Mesh.ARRAY_VERTEX]=v
		sack_mesh.clear_surfaces()
		sack_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return sack_mesh

func _bucket(pos: Vector3, color: String) -> void:
	var profile: Array[Vector2] = [Vector2(.128,0),Vector2(.162,.291),Vector2(.169,.302),Vector2(.169,.317),Vector2(.151,.317),Vector2(.147,.285),Vector2(.12,.058)]
	mesh_batch(MeshKit._lathe_y(profile,28),"Pail",pos,color)
	tube(pos+Vector3.UP*.202,pos+Vector3.UP*.209,.271,"mud")
	for j in 12:
		var a := Vector3(.166,0,0).rotated(Vector3.BACK,PI*j/12)
		var b := Vector3(.166,0,0).rotated(Vector3.BACK,PI*(j+1)/12)
		tube(pos+Vector3.UP*.257+a,pos+Vector3.UP*.257+b,.009,"zinc")
	for i in 7:
		var x := rng.randf_range(-.11,.11)
		var y := rng.randf_range(.084,.27)
		var front := sqrt(.164*.164-x*x)
		bar(pos+Vector3(x,.309,front),pos+Vector3(x,y,front-(.309-y)*.126),.012,"lime")

func _dress_site() -> void:
	begin_section(self,"MasonrySupplies")
	# Staggered unfinished return wall and reinforced concrete jamb.
	for j in 21:
		var n := 8+floori((20-j)/4.)
		for i in n:
			_brick(Vector3(-1.53+.276*i+.134*(j%2),.046+j*.093,-4.27),.084)
		block(Vector3(-1.61+.138*n,.046+j*.093,-4.27),Vector3(.276*n,.093,.134),"lime")
	for x in [-1.67,1.68]:
		for side in [-1,1]:
			tube(Vector3(x+side*.069,0,-3.84),Vector3(x+side*.069,2.98,-3.84),.025,"rust")
		for j in 17:
			block(Vector3(x,.074+j*.17,-3.84),Vector3(.187,.014,.014),"rust")
	for i in 7:
		var x := -5.7+i*1.9
		block(Vector3(x,.036,-3.22),Vector3(.26,.063,.34),"iron")
		for y in [.22,1.5,2.81]:
			tube(Vector3(x,y,-3.31),Vector3(x,y,-3.09),.072,"iron")
			tube(Vector3(x+.047,y+.041,-3.3),Vector3(x+.047,y+.041,-3.1),.022,"rust")
	for i in 13:
		var x := 2.63+i*.12
		bar(Vector3(x,0,-3.01),Vector3(x+.48,1.69+.144*sin(i),-3.51),.092,"wood" if i%3 else "paper")
	for i in 14:
		var a := Vector3(3.49,.03+.055*i,-2.71)
		block(a,Vector3(1.52,.045,.55),"wood" if i%4 else "paper",Basis(Vector3.UP,.05*sin(i)))
	for j in 2:
		var center := MIX_OFFSET+Vector3(-3.5,.02,.16+j*2.)
		var height := .78 if j==0 else .5
		var m := "sand" if j==0 else "aggregate"
		mesh_batch(_heap(1.,1.16,height,j),"Pile"+str(j),center,m)
		for i in 180:
			var r := rng.randf_range(.53,1.36)
			var pt := center+Vector3(cos(i)*r,.018,sin(i)*r)
			var scale := rng.randf_range(.013,.065)
			mesh_batch(tiny_rock,"Aggregate",pt,["dust","grey","lime","sand"][i%4],Basis(Vector3.UP,i).scaled_local(Vector3(scale,scale*.53,scale*.76)))
	# Split bricks and fragments from dressing the wall ends.
	for i in 12:
		var angle := i*2.39
		var p := WALL_OFFSET+Vector3(-1.55+1.37*cos(angle),.036,1.86+.61*absf(sin(angle)))
		rounded_block(p,Vector3(.084,.066,.129),.008,"fired" if i%3 else "clay",Basis(Vector3.UP,angle))
	for i in 315:
		var point: Vector3 = [WALL_OFFSET+Vector3(-1.65,0,1.46),Vector3(1.55,0,7.15),MIX_OFFSET+Vector3(-1.66,0,-1.4),Vector3(2.8,0,-.79)][i%4]
		var r := rng.randf_range(.25,1.19)
		var pos := point+Vector3(cos(i*4.)*r,.009,sin(i*4.)*r*.64)
		var size := rng.randf_range(.009,.072)
		var mat := "fired" if i%4<2 and i%3==0 else ("grey" if i%2 else "lime")
		mesh_batch(tiny_rock,"Chips",pos,mat,Basis(Vector3.UP,i).scaled_local(Vector3(size,size*.36,size*.61)))
	_bucket(MIX_OFFSET+Vector3(-2.57,.01,-1.43),"blue")
	_bucket(WALL_OFFSET+Vector3(-.22,.01,1.68),"black")
	_bucket(Vector3(2.73,.01,.33),"orange")
	_bucket(Vector3(2.98,.01,.76),"pot")
	finish_section()
	begin_section(self,"MixerDetails")
	section.position = MIX_OFFSET
	# A hose runs from the wash stand to the mixing tub.
	for i in 5:
		_ring(Vector3(-.55,.035+i*.036,-2.64),.342+i*.012,.032,"tarp",Basis(Vector3.RIGHT,PI/2))
	for i in 24:
		var u := i/24.
		var v := (i+1)/24.
		tube(Vector3(-.27-u*1.05,.04+.63*u*u,-2.74+u*.86+.2*sin(u*6.28)),Vector3(-.27-v*1.05,.04+.63*v*v,-2.74+v*.86+.2*sin(v*6.28)),.034,"tarp")
	_ring(Vector3(-2.81,1.21,-2.08),.256,.03,"iron")
	for i in 4:
		bar(Vector3(-2.81,1.21,-2.08),Vector3(-2.81,1.21,-2.08)+Vector3(.256,0,0).rotated(Vector3.BACK,i*PI/2),.023,"iron")
	for i in 2:
		var z := -2.61+i*.38
		tube(Vector3(-2.84,.246,z),Vector3(-2.68,.246,z),.47,"black")
		tube(Vector3(-2.85,.246,z),Vector3(-2.67,.246,z),.29,"iron")
	finish_section()
	begin_section(self,"PipeEnds")
	for i in 16:
		var a := Vector3(3.42+i%4*.116,.068+floori(i/4.)*.111,3.103)
		tube(a,a+Vector3.BACK*.005,.087,"black")
	for z in [.26,2.68]:
		for y in [.18,.41]:
			bar(Vector3(3.33,y,z),Vector3(3.84,y,z),.023,"rust")
	finish_section()

func _assist(dt: float) -> void:
	mate.animate(Vector2.ZERO,0.,dt)
	mate.position = Vector3(mate_at.x,0,mate_at.y)
	_fit_hat(mate,mate_hat)

# Sample a continuous height field so the sand tapers to a rough edge.
# The mortar version uses a rectangular boundary and curved shovel furrows.
func _heap(rx: float, rz: float, height: float, kind: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 32 if kind==2 else 52
	for j in steps+1:
		for i in steps+1:
			var x := i*2./steps-1.
			var z := j*2./steps-1.
			var a := atan2(z,x)
			var r := Vector2(x+.074*sin(z*6.),z+.056*sin(x*5.)).length()
			var ridge := .043*sin(6*a)+.032*cos(11*a)+.018*sin(17*a)
			var y := height*(1.-sqrt(r*r+.024)*(1.02+ridge))+.018*sin(11*x+4*z)*cos(10*z)
			y += rng.randf_range(-.012,.012)*(2. if kind==1 else 1.)
			if kind!=2:
				# Concave shovel cuts into the working face.
				y -= height*(.22*exp(-15.*((x-.51)*(x-.51)+z*z))+.15*exp(-19.*((x-.31)*(x-.31)+(z-.41)*(z-.41))))
			if kind==2:
				y = height*(.4+.17*sin(x*12.+z*z*5.)+.11*cos(z*8.)+.3*(1.-r))+rng.randf_range(-.006,.006)
			st.set_uv(Vector2(x,z))
			st.add_vertex(Vector3(rx*x,y,rz*z))
			if i*j>0:
				var k := j*(steps+1)+i
				for index in [k-steps-2,k-steps-1,k,k-steps-2,k,k-1]:
					st.add_index(index)
	st.generate_normals()
	return st.commit()

func _can_walk(point: Vector2) -> bool:
	if not BOUNDS.grow(-.48).has_point(point): return false
	for rect in obstacles:
		if rect.has_point(point): return false
	if stage<2 and Rect2(-11.32,-1.32,1.25,1.04).has_point(point): return false
	return true

func _update_camera(dt: float) -> void:
	var wide := smoothstep(2.3,6.8,at.distance_to(target_point()))
	var ahead := (target_point()-at).limit_length(2.5)
	view_target = view_target.lerp(CENTER+Vector3(at.x+ahead.x*.55,.71,at.y+ahead.y*.55),1.-exp(-9.*dt))
	var aspect := camera.get_viewport().get_visible_rect().size.aspect()
	var offset := Vector3(1.24,3.49,5.72).lerp(Vector3(.54,7.9,6.27),wide)
	# Look down into narrow passages behind the taller structures.
	offset.z = lerpf(offset.z,.32,maxf(1.-smoothstep(-13.,-9.,at.y),smoothstep(10.,13.4,at.y)))
	var blend := smoothstep(0,1,overview)
	var focus := view_target.lerp(CENTER+Vector3(-7.5,1.8,0),blend)
	offset = offset.lerp(Vector3(1.5,39,21),blend)
	camera.look_at_from_position(focus+offset*maxf(1.,lerpf(1.45,1.48,blend)/aspect),focus)

func _build_perimeter() -> void:
	# Clearance includes the worker's shoulders. Keep the central aisle open.
	obstacles.assign([
		Rect2(-6.12,-13.03,12.19,10.18),Rect2(-6.7,-8.7,1.36,1.4),
		Rect2(-14.8,-3.12,3.71,1.84),Rect2(-12.44,-2.1,1.57,1.05),Rect2(-10.98,-3.1,1.15,.98),
		Rect2(-15.46,-3.06,3.12,6.3),Rect2(2.08,-1.62,1.63,1.3),
		Rect2(2.25,.03,1.06,1.12),Rect2(3.08,-.45,1.02,3.78),
		Rect2(2.29,-3,2.1,1.2),Rect2(4.27,-3.04,.55,5.07),
		Rect2(-13.07,7.43,2.82,.87),Rect2(1.07,6.18,1.18,1.96),Rect2(.91,-2.43,.64,.6),
		Rect2(2.04,9.97,2.79,4.95),Rect2(4.7,13.38,7.9,1.68),Rect2(6.06,11.8,1.53,2.38),Rect2(10.41,11.8,1.53,2.38),
		Rect2(-29.45,-13.6,8.68,4.71),Rect2(-29.4,-5.72,6.94,4.25),
		Rect2(-29.35,1.36,6.65,5.45),Rect2(-28.95,8.22,7.05,5.32),
		Rect2(7.42,-6.57,3.16,8.21),Rect2(6.87,2.07,.62,.62),Rect2(10.51,2.07,.62,.62),Rect2(7.14,-13.68,6.7,6.56),Rect2(12.01,-5,2.88,11.3)
	])
	_ready_mix_truck()
	begin_section(self,"StationLogistics")
	# Internal corrugated partitions meet the street hoarding on two sides.
	for turn in [0.,PI/2]:
		var length := 45. if turn==0. else 30.
		var offset := Vector3(-7.5 if turn==0. else -15.,0,0)
		var rot := Basis(Vector3.UP,turn)
		block(offset+rot*Vector3(0,1.19,-14.92),Vector3(length,2.38,.1),"blue",rot)
		for i in int(length*6)+1:
			block(offset+rot*Vector3(-length*.5+i/6.,1.17,-14.85),Vector3(.03,2.34,.04),"pot",rot)
		for i in int(length/2)+1:
			block(offset+rot*Vector3(-length*.5+i*2.,1.21,-14.8),Vector3(.09,2.42,.09),"zinc",rot)
		for h in [.18,2.32]:
			block(offset+rot*Vector3(0,h,-14.78),Vector3(length,.08,.08),"zinc",rot)
	# Concrete haul road, saw cuts and worn tyre lines.
	for x in [6.45,11.55]:
		for i in 10:
			block(Vector3(x,.012,11.5-i*2.1),Vector3(.09,.009,1.36),"ochre")
	finish_section()
	begin_section(self,"WestStores")
	section.position.x = -15
	# Canopied steel cutting beds with laced trusses and bundled lengths of rebar.
	for z in [-13.,-9.52]:
		for x in [-13.88,-10.14,-6.4]:
			block(Vector3(x,1.61,z),Vector3(.14,3.22,.14),"blue")
			block(Vector3(x,.32,z),Vector3(.29,.64,.29),"ochre")
			for side in [-1,1]:
				if absf(x+10.+side)<4:
					bar(Vector3(x,2.38,z),Vector3(x+side*.77,3.1,z),.065,"blue")
		for i in 16:
			bar(Vector3(-13.88+i*.47,3.08,z),Vector3(-13.41+i*.47,3.48,z),.045,"blue")
		block(Vector3(-10.14,3.1,z),Vector3(7.89,.09,.14),"blue")
	block(Vector3(-10.14,3.51,-11.25),Vector3(8.12,.08,4.02),"blue")
	for i in 49:
		block(Vector3(-14.1+i*.165,3.57,-11.25),Vector3(.043,.06,4.),"pot")
	block(Vector3(-10.14,3.29,-9.35),Vector3(7.91,.49,.08),"blue")
	text_front("钢 筋 加 工 区      严 禁 烟 火",Vector3(-10.14,3.29,-9.3),.28,Color.WHITE)
	for z in [-11.4,-5.,-3.91,-2.82]:
		for x in [-13.3,-10.86,-8.41]:
			block(Vector3(x,.09,z),Vector3(.17,.18,1.07),"wood")
		for i in 42:
			var p := Vector3(-13.93,.217+floori(i/7.)*.068,z+(i%7)*.071)
			tube(p,p+Vector3(6.+.13*sin(i),0,0),.066,"rust" if i%4 else "iron")
		for x in [-12.9,-8.83]:
			block(Vector3(x,.39,z+.21),Vector3(.048,.46,.53),"zinc")
	# Formwork packs, straps and bulk aggregate bays.
	for x in [-13.15,-11.1,-9.05]:
		for z in [2.98,5.26]:
			for j in 9+int(absf(x+z))%9:
				block(Vector3(x,.055+j*.088,z),Vector3(1.68,.081,1.84),"wood" if j%4 else "paper",Basis(Vector3.UP,.019*sin(j)))
			for dx in [-.56,.56]:
				var height := .088*(9+int(absf(x+z))%9)
				block(Vector3(x+dx,height*.5,z),Vector3(.055,height+.04,1.91),"iron")
	for x in [-13.53,-10.42,-7.31]:
		block(Vector3(x,.76,10.93),Vector3(.17,1.52,4.61),"slab")
	block(Vector3(-10.42,.76,13.17),Vector3(6.33,1.52,.18),"slab")
	for i in 2:
		mesh_batch(_heap(1.87,2.66,2.03,i),"Reserve"+str(i),Vector3(-11.97+i*3.12,0,10.97),"sand" if i==0 else "grey")
	finish_section()
	begin_section(self,"EastStores")
	# Aerated blocks on pallets alongside the truck lane.
	for i in 6:
		var base := Vector3(13.37,0,-3.91+1.8*i)
		for dx in [-.63,0,.63]:
			block(base+Vector3(dx,.075,0),Vector3(.14,.15,1.41),"wood")
		for j in 5+i%3:
			for k in 3:
				for l in 4:
					block(base+Vector3((k-1)*.55,.28+j*.262,(l-1.5)*.34),Vector3(.542,.255,.332),"lime" if (k+j)%3 else "slab")
	# Rear wing at the reinforced-concrete frame stage.
	for y in [3.42,6.84]:
		for x in [7.71,10.43,13.15]:
			for z in [-13.03,-10.37,-7.71]:
				block(Vector3(x,y-1.71,z),Vector3(.39,3.42,.39),"slab")
				if y>6:
					for dx in [-.13,.13]:
						for dz in [-.13,.13]:
							tube(Vector3(x+dx,y,z+dz),Vector3(x+dx,y+1.44+dz,z+dz),.032,"rust")
			block(Vector3(x,y-.23,-10.37),Vector3(.38,.46,5.72),"slab")
		block(Vector3(10.43,y,-10.37),Vector3(6.17,.19,5.94),"lime")
		for j in 6:
			var x := 7.47+j*1.18
			tube(Vector3(x,y,-7.52),Vector3(x,y+1.22,-7.52),.061,"ochre")
			if j<5:
				for h in [.58,1.16]:
					block(Vector3(x+.59,y+h,-7.52),Vector3(1.18,.058,.058),"red" if j%2 else "white")
	finish_section()

# Sewn mesh panels, tied at the corners and billowing between ledgers.
func _safety_mesh(phase: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 13:
		for i in 21:
			var u := i/20.
			var v := j/12.
			var sag := sin(PI*u)
			var wave := sin(PI*v)*sag
			var fold := sin(u*23.+phase+v*4.)*.043+cos(u*49.-v*5.)*.021
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(1.9*u,1.75*v-.065*sag,.05*sag+wave*(.13+fold)))
			if i*j>0:
				var k := j*21+i
				for index in [k-22,k-21,k,k-22,k,k-1]: st.add_index(index)
	st.generate_normals()
	return st.commit()

func _station_shell() -> void:
	var fabric := [_safety_mesh(.4),_safety_mesh(2.6),_safety_mesh(4.)]
	# A continuous three-storey frame. Timber shuttering remains on the last pour.
	for floor_id in 3:
		var y := floor_id*3.5
		for x in [-5.38,-1.82,1.74,5.30]:
			for z in [-4.42,-8.1,-11.78]:
				block(Vector3(x,y+1.75,z),Vector3(.48,3.5,.48),"slab")
				for h in 5:
					for dx in [-.132,.132]:
						tube(Vector3(x+dx,y+.39+h*.64,z+.238),Vector3(x+dx,y+.39+h*.64,z+.247),.034,"mud")
				if floor_id==2:
					for dx in [-.15,.15]:
						for dz in [-.15,.15]:
							tube(Vector3(x+dx,10.51,z+dz),Vector3(x+dx,11.87+dx,z+dz),.027,"rust")
					for j in 6:
						for side in [-1,1]:
							block(Vector3(x+side*.16,10.68+j*.18,z),Vector3(.018,.018,.34),"rust")
							block(Vector3(x,10.68+j*.18,z+side*.16),Vector3(.34,.018,.018),"rust")
			block(Vector3(x,y+3.21,-8.1),Vector3(.39,.51,7.79),"slab")
		for z in [-4.42,-8.1,-11.78]:
			block(Vector3(-.04,y+3.21,z),Vector3(11.21,.51,.41),"slab")
		block(Vector3(-.04,y+3.46,-8.1),Vector3(11.35,.18,7.99),"slab")
		for i in 3:
			if i+floor_id==2: continue
			var x := -3.6+3.56*i
			for k in 8:
				for j in 5:
					block(Vector3(x+(j-2)*.606,y+.23+k*.255,-11.75),Vector3(.598,.245,.21),"lime")
		for i in 6:
			var x := -5.7+i*1.9
			for j in 2:
				if floor_id==0 and j==0: continue
				var index := (i+floor_id+j)%3
				mesh_batch(fabric[index],"Net"+str(index),Vector3(x,y+1.75*j+.07,-3.098),"mesh")
			for j in 10:
				block(Vector3(x+.095+j*.19,y+3.51,-3.13),Vector3(.19,.17,.042),"ochre" if j%4<2 else "black")
		for side in [-1,1]:
			var rot := Basis(Vector3.UP,side*PI/2)
			for i in 5:
				var z: float = (-3.16-i*1.9) if side>0 else (-12.66+i*1.9)
				var base := Vector3(side*5.7,y,z)
				tube(base,base+Vector3.UP*3.5,.053,"zinc")
				for j in 2:
					mesh_batch(fabric[j],"Net"+str(j),base+Vector3(0,j*1.75+.09,0),"mesh",rot)
					bar(base+Vector3.UP*j*1.75,base+rot*Vector3(1.9,j*1.75,0),.05,"iron")
	# Scaffold walkways, double rows of standards, long cross braces and tie rods.
	for i in 7:
		var x := -5.7+i*1.9
		for z in [-3.97,-3.22]:
			tube(Vector3(x,0,z),Vector3(x,11.73+.19*sin(i),z),.049,"zinc")
		for h in 7:
			var y := .18+1.75*h
			tube(Vector3(x,y,-4.11),Vector3(x,y,-3.01),.048,"iron")
			block(Vector3(x,y,-3.22),Vector3(.1,.115,.13),"rust")
	for h in 7:
		var y := .18+h*1.75
		for z in [-3.97,-3.22]:
			tube(Vector3(-5.89,y,z),Vector3(5.89,y,z),.05,"zinc")
		if h>1:
			for j in 4:
				block(Vector3(0,y-.14,-3.33-.174*j),Vector3(11.61,.053,.165),"wood")
		for i in 2:
			if h%3==0 and h<6:
				var x := -5.7+i*5.7
				for side in [0,1]:
					tube(Vector3(x+side*5.7,y,-3.16),Vector3(x+(1-side)*5.7,y+5.25,-3.16),.053,"ochre")
	for i in 9:
		for j in 4:
			var p := Vector3(-4.97+i*1.22,7.12,-5.1-j*1.7)
			tube(p,p+Vector3.UP*3.19,.057,"iron")
			block(p+Vector3.UP*3.15,Vector3(.16,.14,1.81),"wood")
	for i in 4:
		block(Vector3(0,2.87,-3.28-i*.17),Vector3(11.7,.076,.16),"wood")
	block(Vector3(-.02,2.43,-2.79),Vector3(6.96,.6,.037),"red")
	text_front("安 全 生 产　　人 人 有 责",Vector3(-.02,2.43,-2.757),.34,Color("#fff3da"))
	for i in 3:
		block(Vector3(4.69,2.44+i*3.5,-2.79),Vector3(1.24,.72,.06),"blue")
		text_front("%d F"%(i+1),Vector3(4.69,2.44+i*3.5,-2.743),.43,Color.WHITE)

func _ready_mix_truck() -> void:
	begin_section(self,"ConcreteDelivery")
	section.position = Vector3(9,0,-2.45)
	block(Vector3(0,.91,0),Vector3(1.72,.31,7.08),"iron")
	for side in [-1,1]:
		for z in [-2.57,-1.26,2.42]:
			var axle := Vector3(side*.98,.522,z)
			tube(axle-Vector3(.207,0,0),axle+Vector3(.207,0,0),1.036,"black")
			var hub := axle+Vector3(side*.212,0,0)
			tube(hub,hub+Vector3(side*.04,0,0),.633,"zinc")
			tube(hub,hub+Vector3(side*.105,0,0),.283,"iron")
			for i in 10:
				var p := hub+Vector3(0,.212,0).rotated(Vector3.RIGHT,TAU*i/10.)
				tube(p,p+Vector3(side*.073,0,0),.061,"iron")
			for i in 36:
				var rot := Basis(Vector3.RIGHT,TAU*i/36.)
				block(axle+rot*Vector3(0,.515,0),Vector3(.403,.021,.053),"black",rot)
		rounded_block(Vector3(side*.91,.76,.59),Vector3(.45,.62,1.79),.11,"zinc")
		for h in [.49,.81]:
			block(Vector3(side*1.18,h,.49),Vector3(.05,.09,2.04),"ivory")
		for j in 9:
			block(Vector3(side*1.21,.81,-.48+.24*j),Vector3(.12,.075,.115),"red")
		block(Vector3(side*.94,1.11,-1.91),Vector3(.58,.085,2.63),"iron")
	# Cab, glazing, deep radiator grille, steps, mirrors and bumper lights.
	rounded_block(Vector3(0,1.95,2.55),Vector3(2.42,1.94,1.96),.135,"cab")
	rounded_block(Vector3(0,2.98,2.54),Vector3(2.45,.18,2.01),.069,"cab")
	rounded_block(Vector3(0,2.31,3.521),Vector3(2.23,.969,.061),.027,"windscreen")
	block(Vector3(0,1.27,3.521),Vector3(1.79,.75,.066),"black")
	for j in 6:
		block(Vector3(0,1.02+.11*j,3.56),Vector3(1.68,.043,.058),"iron")
	rounded_block(Vector3(0,.662,3.36),Vector3(2.48,.44,.47),.061,"iron")
	block(Vector3(0,.705,3.608),Vector3(.49,.16,.023),"ochre")
	text_front("兴 A·6257",Vector3(0,.705,3.623),.078,Color.BLACK)
	for side in [-1,1]:
		block(Vector3(side*.91,.69,3.61),Vector3(.423,.204,.05),"white")
		block(Vector3(side*1.211,2.34,2.64),Vector3(.034,.86,1.29),"windscreen")
		block(Vector3(side*1.233,1.74,2.18),Vector3(.04,.077,.219),"black")
		bar(Vector3(side*1.09,2.86,3.23),Vector3(side*1.41,2.83,3.52),.048,"black")
		rounded_block(Vector3(side*1.41,2.55,3.52),Vector3(.17,.62,.14),.05,"black")
		bar(Vector3(side*.49,1.81,3.58),Vector3(side*.49+.33,2.036,3.58),.031,"black")
		block(Vector3(side*.49+.33,2.04,3.58),Vector3(.63,.03,.027),"black")
		for h in [.43,.67,.91]:
			block(Vector3(side*1.051,h,3.17),Vector3(.34,.092,.36),"zinc")
	# Inclined mixer with reinforcing hoops, hopper, ladder and discharge chute.
	var drum := Vector3(0,2.345,-1.03)
	var tilt := Basis(Vector3.RIGHT,PI/2+.204)
	var profile: Array[Vector2] = [Vector2(.38,-2.33),Vector2(.49,-2.2),Vector2(1.09,-.56),Vector2(1.11,.77),Vector2(.97,1.55),Vector2(.67,2.),Vector2(.18,2.17)]
	materials["drum"] = materials["ivory"].duplicate()
	materials["drum"].set_shader_parameter("mixer_bands",true)
	mesh_batch(MeshKit._lathe_y(profile,48),"Drum",drum,"drum",tilt)
	for h in [-1.87,1.65]:
		tube(Vector3(-.97,1.31,h-1.),Vector3(.97,1.31,h-1.),.28,"iron")
		for side in [-1,1]:
			bar(Vector3(side*.83,1.08,h-1.),Vector3(side*.6,2.1,h-1.),.13,"ivory")
	block(Vector3(0,2.99,-3.51),Vector3(1.08,.42,.55),"zinc")
	bar(Vector3(0,2.67,-3.55),Vector3(.96,1.47,-3.79),.34,"grey")
	for x in [-1.02,-.57]:
		bar(Vector3(x,.57,-3.47),Vector3(x,3.44,-3.47),.049,"ochre")
	for i in 9:
		tube(Vector3(-1.02,.72+i*.31,-3.47),Vector3(-.57,.72+i*.31,-3.47),.039,"zinc")
	for x in [-1.82,1.82]:
		var p := Vector3(x,0,4.83)
		block(p+Vector3.UP*.041,Vector3(.42,.082,.42),"black")
		var cone: Array[Vector2] = [Vector2(.185,.07),Vector2(.043,.67),Vector2(.022,.68)]
		mesh_batch(MeshKit._lathe_y(cone,16),"Cone",p,"orange")
		tube(p+Vector3.UP*.389,p+Vector3.UP*.467,.224,"white")
	finish_section()
