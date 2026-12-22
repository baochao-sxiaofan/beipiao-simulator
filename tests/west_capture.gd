extends "res://tests/street_renewal_capture.gd"

const VIEWS := [
	["detail",Vector3(-50.11,1.75,-8.14),Vector3(-54.75,1.98,-9.13),57.],
	["street",Vector3(-55.44,2.81,3.9),Vector3(-68.72,3.06,-6.8),48.],
	["yard",Vector3(-53.64,2.77,-27.45),Vector3(-71.22,2.36,-30.51),49.],
	["schoolroad",Vector3(-51.22,2.05,-16.),Vector3(-50.65,2.6,-35.),53.],
	["front",Vector3(-71.1,7.45,16.35),Vector3(-71.,6.38,-6.),55.],
	["corner",Vector3(-97.8,5.85,3.16),Vector3(-84.,4.56,-10.1),52.],
	["bike",Vector3(-92.1,2.1,-1.45),Vector3(-86.55,1.89,-7.54),45.],
	["repair",Vector3(-81.54,1.91,-1.65),Vector3(-81.,2.06,-6),52.],
	["school",Vector3(-73.41,2.02,5.),Vector3(-73.66,2.46,-6.),44.],
	["lobby",Vector3(-72.75,1.85,-4.79),Vector3(-71.8,1.55,-11),54.],
	["gym",Vector3(-64.97,1.92,.32),Vector3(-64.45,2.06,-6.1),43.],
	["books",Vector3(-57.48,1.91,.12),Vector3(-57.72,2.11,-6.1),44.],
	["road",Vector3(-49.83,2.34,4.89),Vector3(-50.22,2.71,-10.1),55.],
	["side",Vector3(-47.35,2.59,-2.71),Vector3(-53.95,4.21,-13),61.],
	["court",Vector3(-50.5,6.,-33.8),Vector3(-68.,4.,-19.8),56.],
	["north",Vector3(-51.,3.21,-54.4),Vector3(-50.7,2.19,-38),49.],
	["overview",Vector3(-59.,39.,8.),Vector3(-61.,0.,-20.),60.],
	["wing",Vector3(-101.,3.6,-32.9),Vector3(-88.,4.,-24.),55.],
]
const PLAY := [["walk",-50.6,-11.],["campus",-72.,-3.],["shops",-58.12,-2.5]]

func _run() -> void:
	root.size = Vector2i(1360,850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var args := OS.get_cmdline_user_args()
	output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.hud.hide()
	for car in game.life.cars:
		car.body.hide()
	for hour: float in [13.,21.]:
		game.dialogue.set_hour_for_test(hour)
		var suffix := "-day" if hour==13 else "-night"
		game.actor.hide()
		for shot in VIEWS:
			if args.size()>1 and not args.has(shot[0]): continue
			var eye: Vector3 = shot[1]
			game.ground_point = Vector2(eye.x,eye.z)
			game._update_view()
			for i in 4:
				game.life.step(1./60.,game.ground_point,game.BODY_RADIUS,game.camera)
			game.camera.fov = shot[3]
			game.camera.look_at_from_position(eye,shot[2],Vector3.UP)
			game.street.update_cutaway(eye,shot[2])
			game.west_district.update_cutaway(eye,eye)
			await snap(shot[0]+suffix)
		game.actor.show()
		for pos in PLAY:
			if args.size()>1 and not args.has(pos[0]): continue
			game.ground_point=Vector2(pos[1],pos[2])
			game.camera.fov=63.
			game._update_view()
			await snap(pos[0]+suffix)
	quit()
