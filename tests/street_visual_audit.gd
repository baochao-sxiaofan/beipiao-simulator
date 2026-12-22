extends SceneTree
## Graphical audit. Pass an existing output folder after --.

const Map := preload("res://street/commercial_street.tscn")
const Layout := preload("res://street/street_layout.gd")

const ROUTES := [
	["village", Vector2(92.4, -33.0), Vector2(92.4, -11.0), 14.0],
	["school", Vector2(-89.0, -2.8), Vector2(-55.0, -2.8), 14.0],
	["starlight", Vector2(11.0, 77.0), Vector2(11.0, 111.0), 22.0],
]
const SHOTS := [
	["ground-day", Vector3(-19.4, 2.04, 1.55), Vector3(-16.2, 0.07, -1.55), 14.0, 58.0],
	["starlight-day", Vector3(11, 4.65, 120), Vector3(11, 3.0, 100), 14.0, 60.0],
	["starlight-night", Vector3(11, 4.65, 120), Vector3(11, 3.0, 100), 22.0, 60.0],
	["starlight-north", Vector3(11, 5.8, 88.4), Vector3(11, 2.2, 73.0), 14.0, 72.0],
	["starlight-south", Vector3(11, 5.8, 81.5), Vector3(11, 2.5, 98.0), 22.0, 72.0],
	["waste", Vector3(17.03, 1.6, 75.2), Vector3(18.5, 0.6, 72.4), 14.0, 46.0],
	["bakery", Vector3(-2.1, 1.78, 37.6), Vector3(-2.6, 1.39, 32.45), 17.0, 65.0],
	["gym", Vector3(-61.25, 2.9, 0.1), Vector3(-60.9, 1.61, -7.6), 17.0, 67.0],
	["gym-interior", Vector3(-61.95, 2.06, -6.99), Vector3(-60.4, 1.42, -12.0), 17.0, 68.0],
	["school", Vector3(-76.0, 7.6, 14.8), Vector3(-74.8, 5.2, -9.0), 14.0, 62.0],
	["village", Vector3(91.95, 4.6, -3.4), Vector3(92.55, 2.0, -26.0), 14.0, 63.0],
	["village-market", Vector3(90.3, 2.8, -11.2), Vector3(78.4, 1.8, -16.9), 14.0, 71.0],
	["estate-overview", Vector3(-131.0, 42.0, 125.0), Vector3(-106, 11, 73.0), 14.0, 74.0],
	["estate-main-gate", Vector3(-64.5, 3.9, 116.7), Vector3(-64.5, 2.9, 102.5), 14.0, 62.0],
	["estate-villa", Vector3(-102.0, 5.05, 87.0), Vector3(-121.0, 2.9, 86.0), 14.0, 60.0],
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(2)
		return
	var output: String = args[0]
	root.size = Vector2i(1360, 850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var game := Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.hud.visible = false
	game.actor.visible = false
	var totals := {}
	for route: Array in ROUTES:
		_clock(game, route[3])
		# Draw the same positions once so the comparison excludes first-use GL compilation.
		for i in range(13):
			game.ground_point = (route[1] as Vector2).lerp(route[2], float(i) / 12.0)
			game._update_view()
			await RenderingServer.frame_post_draw
		var frames: Array[float] = []
		var calls := 0.0
		for i in range(90):
			var start := Time.get_ticks_usec()
			game.ground_point = (route[1] as Vector2).lerp(route[2], float(i) / 89.0)
			game._update_view()
			await RenderingServer.frame_post_draw
			frames.append((Time.get_ticks_usec() - start) / 1000.0)
			calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var mean := 0.0
		for frame in frames:
			mean += frame / frames.size()
		frames.sort()
		totals[route[0]] = {"fps": 1000.0 / mean, "draw_calls": calls / frames.size(),
			"p50_ms": frames[44], "p95_ms": frames[84], "samples": frames.size()}
		print("ROUTE ", route[0], " ", totals[route[0]])
	var report := FileAccess.open(output.path_join("performance.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify(totals, "\t"))
	report.close()
	var camera: Camera3D = game.camera
	for shot: Array in SHOTS:
		_clock(game, shot[3])
		game.ground_point = Vector2(shot[1].x, shot[1].z)
		game._update_view()
		camera.far = 155.0 if shot[0] == "estate-overview" else 77.0
		camera.fov = shot[4]
		camera.look_at_from_position(shot[1], shot[2])
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var result := root.get_texture().get_image().save_png(output.path_join(shot[0] + ".png"))
		if result != OK:
			push_error("Capture failed: " + shot[0])
			quit(1)
			return
		print("Captured ", shot[0])
	quit()


func _clock(game: Node3D, hour: float) -> void:
	game.dialogue.minutes_of_day = hour * 60.0
	game.dialogue._sync_period_from_clock()
