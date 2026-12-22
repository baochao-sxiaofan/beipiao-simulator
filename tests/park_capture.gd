extends "res://tests/street_renewal_capture.gd"

const VIEWS := [
	["park",Vector3(-64.,26.,39.),Vector3(-64.,0.,28.4),68.],
	["river",Vector3(-76.,6.54,21.6),Vector3(-59.3,1.1,17.),45.],
	["deck",Vector3(-58.,2.84,22.65),Vector3(-59.5,1.6,14.5),52.],
	["loop",Vector3(-48.3,2.39,24.17),Vector3(-48.7,1.64,16.),58.],
	["jog",Vector3(-69.1,2.69,10.12),Vector3(-81.7,1.15,12.38),56.],
	["meadow",Vector3(-87.,2.23,35.1),Vector3(-80.13,1.25,37.28),60.],
	["exercise",Vector3(-76.,3.67,18.99),Vector3(-81.2,1.2,13.62),53.],
	["badminton",Vector3(-88.12,4.58,31.3),Vector3(-79.2,1.,29.),59.],
	["brook",Vector3(-59.16,2.32,29.6),Vector3(-62.,1.1,33.2),58.],
	["kids",Vector3(-53.13,2.96,35.4),Vector3(-54.,1.45,28.85),55.],
	["junction",Vector3(50.,22.5,57.6),Vector3(52.,0.,44.65),56.],
	["chess",Vector3(-56.8,2.12,38.45),Vector3(-53.38,.94,36.1),51.],
	["plan",Vector3(-64.9,36,33.),Vector3(-64.9,0,32),49.],
	["overview",Vector3(-55.,23.,55.),Vector3(-64.,0.,31.),55.],
	["stream",Vector3(-60.9,2.5,24.),Vector3(-61.5,1.,33.),50.],
	["pavilion",Vector3(-49.8,3.,36.),Vector3(-45.,2.,29),54.],
	["entry",Vector3(-69.,2.28,45.4),Vector3(-69.,1.67,38.),53.],
	["west",Vector3(-98.,40.,21.),Vector3(-98.,0.,19.),83.],
	["south",Vector3(-34.,43.,49.),Vector3(-34.,0.,47.),70.],
	["east",Vector3(53.,42.,20.),Vector3(53.,0.,17.),84.],
	["crossing",Vector3(-71.,16.,14.),Vector3(-70.,0.,4.),57.],
]
const PLAY := [["view",-59.5,16.57],["cross",-48.65,19.45],["rest",-45.3,28.9],["walk",-61.6,33.5],["square",-68.,31.8],["garden",-49.8,33.6]]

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
			game.camera.far = 210.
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
