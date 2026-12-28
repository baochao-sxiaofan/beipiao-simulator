extends "res://tests/street_renewal_capture.gd"

const VIEWS := [
	["mainpole",Vector3(-18.9,3.23,3.91),Vector3(-22.87,3.42,-.4),64.],
	["sorting",Vector3(5.96,1.39,1.31),Vector3(5.9,.69,-.65),39.],
	["sidewalk",Vector3(82.03,1.34,1.57),Vector3(83.32,.65,-.81),53.],
	["utility",Vector3(92.9,3.92,-9.49),Vector3(89.9,3.65,-6.83),46.],
	["refuse",Vector3(85.48,1.4,-3.36),Vector3(85.24,.72,-5.89),37.],
	["wenming",Vector3(2.17,1.56,53.49),Vector3(-2.1,.73,55.72),48.],
	["alley",Vector3(92.44,1.65,-4.18),Vector3(89.18,1.39,-8.34),52.],
	["cloth",Vector3(71.95,2.51,-14.38),Vector3(72.28,2.616,-17.35),31.],
	["fruit",Vector3(15.1,1.72,14.25),Vector3(15.75,1.34,10.51),52.],
	["citrus",Vector3(27.48,1.68,14.25),Vector3(26.8,1.34,10.51),52.],
	["bins",Vector3(94.55,1.46,-20.67),Vector3(96.86,.70,-21.65),36.],
	["pole",Vector3(90.57,2.38,-2.61),Vector3(89.64,2.61,-6.82),64.],
	["edge",Vector3(84.02,1.56,2.38),Vector3(86.14,1.05,-.65),53.],
	["island",Vector3(-72.7,1.65,119.25),Vector3(-78.23,.31,116.33),49.],
	["hedge",Vector3(-73.5,1.54,120.12),Vector3(-78.1,.53,123.31),47.],
	["street", Vector3(92.45,3.6,-4.1),Vector3(92.2,2.8,-20),57.],
	["lane",Vector3(89.3,2.15,-13.75),Vector3(81,1.83,-15.54),55.],
	["produce",Vector3(72.62,1.68,-13.44),Vector3(72.3,1.53,-17.75),49.],
	["fish",Vector3(76.45,1.68,-13.42),Vector3(76.85,1.53,-17.75),49.],
	["trike",Vector3(92.78,1.81,-3.34),Vector3(95.62,1.19,-5.25),46.],
	["gates",Vector3(73.5,3.56,47.45),Vector3(74,3.83,36.4),55.],
	["works",Vector3(86.44,9.84,44.5),Vector3(76.1,3.19,30.62),49.],
	["homes",Vector3(81.7,2.3,-24.8),Vector3(72,2.03,-25.1),58.],
	["roofs",Vector3(93,41.5,-4),Vector3(90,0,-28),58.],
	["corner",Vector3(88.96,2.18,-13.15),Vector3(85,1.6,-16.6),54.],
	["back",Vector3(92.3,3.61,-31.8),Vector3(91.4,3.9,-46),57.],
	["books",Vector3(69.4,1.63,-14.4),Vector3(68,.54,-16.5),55.],
	["stand",Vector3(91.35,1.5,-35.58),Vector3(88.72,1.16,-36.91),54.],
	["market",Vector3(79.3,2.4,-13.3),Vector3(73.2,1.47,-17.65),54.],
]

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
	game.actor.hide()
	for hour: float in [13.,21.,19.]:
		game.dialogue.set_hour_for_test(hour)
		var suffix := "-day" if hour==13 else ("-night" if hour==21 else "-dusk")
		for shot in VIEWS:
			if hour==19 and shot[0] not in ["market","produce","fish","street","lane","trike"]: continue
			if args.size()>1 and not args.has(shot[0]): continue
			var eye: Vector3 = shot[1]
			game.ground_point = Vector2(eye.x,eye.z)
			game._update_view()
			for i in 4:
				game.life.step(1./60.,game.ground_point,game.BODY_RADIUS,game.camera)
			game.camera.fov = shot[3]
			if shot[0] in ["fruit","citrus"]:
				game.camera.look_at_from_position(game.to_global(eye),game.to_global(shot[2]),Vector3.UP)
			else:
				game.camera.look_at_from_position(eye,shot[2],Vector3.UP)
			await snap(shot[0]+suffix)
		if hour==19: continue
		for pos in [["walk",74.,-14.87],["shop",72.28,-16.24],["entrance",92.,-6.45],["yard",76.,-24.78],["factory",73.55,39.27]]:
			if args.size()>1 and not args.has(pos[0]): continue
			game.ground_point=Vector2(pos[1],pos[2])
			game.actor.show()
			game.camera.fov=63.
			game._update_view()
			await snap(pos[0]+suffix)
			game.actor.hide()
	quit()
