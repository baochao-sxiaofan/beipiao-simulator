extends SceneTree

const Street = preload("res://street/street_scooter.gd")
const Assets = preload("res://street/street_model_library.gd")
const KEYS = ["sedan_body","sedan_executive","sedan_sport","sedan_hybrid","van_body",
	"bicycle_parked","bicycle_parked_no_basket","ebike_parked","classic_scooter_parked",
	"market_trike","village_trike","wheelie_green","wheelie_black","sorting_bin","bin"]

func _initialize():
	run.call_deferred()

func run():
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1024,1024)
	root.msaa_3d = Viewport.MSAA_4X
	var camera := Camera3D.new()
	root.add_child(camera)
	var env := Environment.new()
	camera.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("eeeeee")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .49
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-45,32,0)
	sun.light_energy = .65
	var sheet := Image.create_empty(1280,768,false,Image.FORMAT_RGB8)
	sheet.fill(Color("eeeeee"))
	var folder := "res://review/hy3d/installed/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for i in KEYS.size():
		var key: String = KEYS[i]
		var builder := Street.new()
		root.add_child(builder)
		builder.begin_section(builder,"Preview")
		var tint := Color("a4b9c7")
		if i < 4:
			builder.build_sedan(Vector3.ZERO,tint,0.,false,"","","","","","","","",i)
		elif i == 4:
			builder.build_van(Vector3.ZERO,"","","","","","","","")
		elif i < 9:
			builder._park_cycle(key,Vector3.ZERO,-PI/2,Color("267477"),0.,Vector2.ONE)
		elif i == 14:
			Assets.place(builder.section,key,Transform3D.IDENTITY)
		else:
			builder.model_batch(key,Vector3.ZERO,Basis.IDENTITY,42.)
		builder.finish_section()
		var bounds := AABB()
		for node in builder.find_children("*","VisualInstance3D",true,false):
			var box: AABB = node.global_transform * node.get_aabb()
			bounds = bounds.merge(box) if bounds.has_surface() else box
		assert(bounds.has_surface())
		var center := bounds.get_center()
		var dir := Vector3(.76,.4,1) if i < 5 else Vector3(1,.37,.58) if i < 9 else Vector3(.61,.55,1)
		camera.position = center + dir.normalized()*bounds.size.length()*3.
		camera.look_at(center)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		var projected := camera.global_transform.affine_inverse() * bounds
		camera.size = max(projected.size.x,projected.size.y)*1.1
		for j in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		frame.convert(Image.FORMAT_RGB8)
		var err := frame.save_png(folder+"preview_"+key+".png")
		assert(err == OK)
		frame.resize(256,256,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(frame,Rect2i(0,0,256,256),Vector2i(i%5*256,i/5*256))
		builder.free()

	sheet.save_png(folder+"lineup.png")
	quit()
