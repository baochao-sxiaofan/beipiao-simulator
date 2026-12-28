extends SceneTree
const DIR = "res://review/hy3d/comparison/"
func _initialize():
	run.call_deferred()
func run():
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(960,540)
	root.msaa_3d = Viewport.MSAA_4X
	var cam = Camera3D.new()
	root.add_child(cam)
	var env = Environment.new()
	cam.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("d9dce0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .41
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	var sun = DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-42,35,0)
	sun.light_energy = .62
	var sheet = Image.create_empty(2880,1620,false,Image.FORMAT_RGB8)
	sheet.fill(Color("d9dce0"))
	var keys = ["C","A","B"]
	for k in keys:
		var title = {"C":"3.6   /   Image","A":"Flash   /   Image","B":"Flash   /   Text"}[k]
		if not FileAccess.file_exists(DIR+k+".glb"): continue
		var doc = GLTFDocument.new()
		var state = GLTFState.new()
		assert(doc.append_from_file(DIR+k+".glb",state)==OK)
		var model = doc.generate_scene(state)
		root.add_child(model)
		var bounds = AABB()
		var count = 0
		for obj in model.find_children("*","MeshInstance3D",true,false):
			var box = obj.global_transform*obj.get_aabb()
			bounds = bounds.merge(box) if bounds.has_surface() else box
			count += obj.mesh.get_faces().size()/3
		print(k,bounds,count)
		if bounds.size.z>bounds.size.x: model.rotate_y(PI/2)
		model.scale = Vector3.ONE*4.63/max(bounds.size.x,bounds.size.z)
		model.position = -(model.basis*bounds.get_center())
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 3.22
		var label = Label.new()
		label.text = title+"   /   "+str(count)+" tris"
		label.position = Vector2(24,14)
		label.add_theme_font_size_override("font_size",24)
		label.add_theme_color_override("font_color",Color("192634"))
		root.add_child(label)
		for i in 3:
			cam.position = [Vector3(6,3,9),Vector3(0,0,10),Vector3(-6,3,-9)][i]
			cam.look_at(Vector3.ZERO)
			for j in 4: await process_frame
			await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.save_png(DIR+k+str(i)+".png")
			sheet.blit_rect(img,Rect2i(0,0,960,540),Vector2i(keys.find(k)*960,i*540))
		model.free()
		label.free()
	sheet.save_png(DIR+"trials.png")
	sheet.resize(1440,810,Image.INTERPOLATE_LANCZOS)
	sheet.save_png(DIR+"trials_small.png")
	quit()
