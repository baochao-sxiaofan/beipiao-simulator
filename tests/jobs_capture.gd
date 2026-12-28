extends "res://tests/street_renewal_capture.gd"

const VIEWS := [
	["ticker",Vector3(36.,2.98,-72.65),Vector3(36.,3.13,-74.46),36.],
	["queue",Vector3(35.95,3.24,-95.3),Vector3(36.,3.47,-100.1),52.],
	["detail",Vector3(38.35,2.06,-87.15),Vector3(39.43,1.81,-89.4),49.],
	["terminals",Vector3(40.16,2.14,-79.31),Vector3(41.48,1.56,-82.39),43.],
	["seats",Vector3(33.85,2.18,-92.24),Vector3(31.63,1.15,-90.96),48.],
	["window",Vector3(32.92,2.26,-97.47),Vector3(32.25,1.72,-99.4),47.],
	["front",Vector3(35.3,5.7,-57.5),Vector3(36.,6.1,-77.),46.],
	["gate",Vector3(36.,2.4,-51.5),Vector3(36.,2.45,-64.),54.],
	["street",Vector3(6.,2.71,-51.),Vector3(5.,2.,-64.),57.],
	["entry",Vector3(36.5,2.1,-67.),Vector3(36.,2.85,-77.),52.],
	["hall",Vector3(36.,2.64,-78.1),Vector3(36.,2.,-95.),61.],
	["counter",Vector3(34.,2.22,-93.9),Vector3(31.2,2.15,-99.4),53.],
	["fair",Vector3(38.5,2.13,-85.2),Vector3(41.45,1.85,-90.9),58.],
	["plaza",Vector3(5.,4.7,-80.),Vector3(6.,1.68,-98.),59.],
	["board",Vector3(3.,2.05,-98.),Vector3(5.,1.7,-104.),49.],
	["shelter",Vector3(-1.,2.33,-81.3),Vector3(-4.,1.75,-90.),54.],
	["kiosk",Vector3(14.,2.1,-87.),Vector3(15.5,1.6,-94.),53.],
	["agency",Vector3(-3.8,1.89,-56.9),Vector3(-4.,2.17,-63.2),56.],
	["shops",Vector3(-1.9,1.89,-57.),Vector3(-3.79,1.82,-63.),54.],
	["food",Vector3(12.,2.,-56.),Vector3(13.,1.87,-63.),53.],
	["aerial",Vector3(19.,35.,-49.),Vector3(19.,0.,-85.),52.],
]
const PLAY := [["walk",36.,-87.],["door",36.,-78.5],["market",8.,-87.],["desk",36.,-97.6]]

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
	for hour: float in [9.5,21.]:
		game.dialogue.set_hour_for_test(hour)
		var suffix := "-day" if hour==9.5 else "-night"
		game.actor.hide()
		for shot in VIEWS:
			if args.size()>1 and not args.has(shot[0]): continue
			var offset := Vector3(game.Layout.MARKET_OFFSET.x,0,0)
			var eye: Vector3 = shot[1]+offset
			game.ground_point = Vector2(eye.x,eye.z)
			game._update_view()
			for i in 4:
				game.life.step(1./60.,game.ground_point,game.BODY_RADIUS,game.camera)
			game.camera.far = 210.
			game.camera.fov = shot[3]
			game.camera.look_at_from_position(game.to_global(eye),game.to_global(shot[2]+offset),Vector3.UP)
			game.street.update_cutaway(eye,shot[2]+offset)
			game.labor_market.update_cutaway(Vector3.ZERO,Vector3.ZERO)
			await snap(shot[0]+suffix)
		game.actor.show()
		for pos in PLAY:
			if args.size()>1 and not args.has(pos[0]): continue
			game.ground_point=Vector2(pos[1],pos[2])+game.Layout.MARKET_OFFSET
			game.camera.fov=63.
			game._update_view()
			await snap(pos[0]+suffix)
	quit()
