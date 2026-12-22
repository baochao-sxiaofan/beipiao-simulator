extends "res://tests/street_renewal_capture.gd"

const VIEWS := [
	["chess",Vector3(-37.85,2.02,-23.15),Vector3(-38.63,.666,-20.24),52.],
	["games",Vector3(35.77,1.96,-23.42),Vector3(38.83,.83,-20.2),48.],
	["rear",Vector3(-.13,2.02,-16.03),Vector3(-.6,2.41,-6.),49.],
	["clothes",Vector3(-20.51,1.56,-23.15),Vector3(-18.3,1.23,-25.65),48.],
	["front2",Vector3(-17.82,1.93,.92),Vector3(-17.96,2.47,-6.),52.],
	["front3",Vector3(16.68,1.93,.92),Vector3(17.93,2.47,-6.),52.],
	["portal",Vector3(.73,2.74,6.77),Vector3(-.23,2.57,-7.11),39.],
	["south",Vector3(-1.45,2.35,4.4),Vector3(.1,2.25,-7.1),45.],
	["booth",Vector3(-1.05,1.78,-4.99),Vector3(3.1,1.38,-8.85),44.],
	["axis",Vector3(.25,2.3,-10.55),Vector3(.0,2.,-26),49.],
	["west",Vector3(-24.,7.2,17.),Vector3(-25.8,5.8,-6.),62.],
	["east",Vector3(27.,7.,17.),Vector3(26.,5.8,-6.),62.],
	["entry",Vector3(-32.52,1.78,-1.87),Vector3(-33.77,1.75,-6.),52.],
	["unit",Vector3(36.44,2.17,.24),Vector3(38.85,2.55,-6.),55.],
	["yard",Vector3(-3.6,2.56,-21.24),Vector3(-19.,1.7,-25.8),55.],
	["garden",Vector3(4.5,2.25,-22.74),Vector3(17,1.86,-26.7),51.],
	["inner",Vector3(-13.35,1.85,-22.54),Vector3(-15.22,1.81,-28),49.],
	["shed",Vector3(-24.7,1.61,-25.65),Vector3(-27.85,1.28,-20.4),55.],
	["north",Vector3(-.64,1.88,-30.33),Vector3(0,1.59,-38.6),52.],
	["square",Vector3(25.64,2.2,-22.86),Vector3(37.6,1.5,-25),54.],
	["bins",Vector3(20.36,1.57,-24.89),Vector3(22.78,1.26,-20.3),48.],
]
const PLAY := [["charging",-27.72,-21.68],["threshold",0.,-10.9],["walk",0.,-4.1],["under",0.,-8.88],["drive",0.,-13.],["inside",-12.,-22.9],["eastwalk",15.2,-24.],["arrival",0.,-20.5],["door",-33.725,-5.15]]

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
			await snap(shot[0]+suffix)
		game.actor.show()
		for pos in PLAY:
			if args.size()>1 and not args.has(pos[0]): continue
			game.ground_point=Vector2(pos[1],pos[2])
			game.camera.fov=63.
			game._update_view()
			await snap(pos[0]+suffix)
	quit()
