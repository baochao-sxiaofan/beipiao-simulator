extends SceneTree
const Tour = preload("res://street/homes/tour.gd")
const Rental = preload("res://street/phone/rental.gd")
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var folder := OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	root.size = Vector2i(1440,900)
	for i in 6:
		var tour := Tour.new()
		root.add_child(tour)
		tour.open(i,Rental.ROOMS[i].name,"85同城   /   实地看房",false,true,{})
		tour.set_physics_process(false)
		for level in (3 if i==5 else 1):
			if level: tour.select_floor(level)
			var id := "unit%d_%d"%[i,level]
			await render()
			root.get_texture().get_image().save_png(folder.path_join(id+".png"))
			tour.visitor.hide()
			tour.controls.hide()
			await render()
			var img := root.get_texture().get_image()
			img.resize(720,450,Image.INTERPOLATE_LANCZOS)
			img.save_png(folder.path_join(id+"_card.png"))
			tour.controls.show()
			tour.toggle_plan()
			await render()
			root.get_texture().get_image().save_png(folder.path_join(id+"_plan.png"))
			tour.toggle_plan()
			tour.visitor.show()
			if i in [2,4,5] and level==0:
				tour.cursor = Vector2(1.928,2.363) if i==2 else (Vector2(6.358,1.946) if i==4 else Vector2(4.421,3.766))
				tour.toggle_view()
				await render()
				root.get_texture().get_image().save_png(folder.path_join(id+"_near.png"))
				tour.toggle_view()
			print(id)
		tour.free()
	quit()

func render() -> void:
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
