extends SceneTree
const MAP := preload("res://street/commercial_street.tscn")
const BENCHMARKS := ["village", "school", "starlight"]
const SHOTS := [
	["village", Vector3(88, 6.7, -5), Vector3(94, 1.55, -22), 14.0],
	["school", Vector3(-94, 8.8, 1.8), Vector3(-73.0, 2.4, -7.5), 14.0],
	["starlight", Vector3(11, 6.0, 103.0), Vector3(11, 2.55, 80.0), 14.0],
	["ground", Vector3(-18.9, 2.95, 40.05), Vector3(-16, 0.10, 42.5), 14.0],
	["asphalt_close", Vector3(-19.82, 0.85, 40.84), Vector3(-17.5, 0.1, 42.35), 14.0],
	["starlight_night", Vector3(11, 6.1, 103.0), Vector3(11, 2.55, 80.0), 22.0],
	["south_gate", Vector3(11, 4.5, 119.9), Vector3(11, 3.30, 101.0), 14.0],
	["south_gate_night", Vector3(11, 4.5, 119.9), Vector3(11, 3.30, 101.0), 22.0],
	["shops_north", Vector3(11, 4.8, 83), Vector3(11, 2.5, 63), 14.0],
	["shops_central", Vector3(10.1, 3.1, 96), Vector3(10.8, 2.7, 79), 22.0],
	["shops_south", Vector3(11, 3.75, 105.1), Vector3(11, 2.53, 95), 22.0],
	["moon_close", Vector3(8.7, 3.65, 73.0), Vector3(2.5, 2.52, 68.0), 21.4],
	["barbecue_close", Vector3(9.1, 3.7, 84.0), Vector3(2.5, 2.55, 80.2), 21.4],
	["convenience_close", Vector3(13.4, 3.5, 72.8), Vector3(19.5, 2.55, 68.1), 21.4],
	["coffee_close", Vector3(9.7, 3.63, 96.2), Vector3(2.5, 2.60, 92.1), 15.0],
	["echo_close", Vector3(9.15, 3.7, 105.5), Vector3(2.5, 2.48, 101.3), 22.0],
	["ktv_close", Vector3(11.8, 4.32, 86.4), Vector3(19.5, 3.30, 82.0), 22.0],
	["arcade_close", Vector3(12.6, 3.4, 100.8), Vector3(19.5, 2.56, 97.0), 21.4],
	["bakery", Vector3(-1.4, 1.65, 37.05), Vector3(-2.1, 1.57, 32.11), 18.2],
	["bread_close", Vector3(-2.55, 1.68, 32.78), Vector3(-1.82, 1.11, 31.89), 18.2],
	["gym", Vector3(-63.5, 2.32, 1.20), Vector3(-61.1, 1.83, -6.35), 16.0],
	["gym_interior", Vector3(-63.78, 1.87, -6.74), Vector3(-59.92, 1.27, -9.75), 16.0],
	["village_close", Vector3(93.13, 2.58, -7.45), Vector3(97.05, 1.15, -10.9), 17.3],
	["mansion", Vector3(-126, 82.0, 171), Vector3(-74.0, 46.0, 86.0), 14.0],
	["mansion_gate", Vector3(-65, 4.9, 118.3), Vector3(-64.5, 4.15, 103.0), 14.0],
	["mansion_garden", Vector3(-65.2, 7.20, 108.0), Vector3(-65, 1.0, 89.14), 14.0],
	["villa", Vector3(-112, 6.2, 84), Vector3(-134, 2.8, 84), 14.0],
	["bins", Vector3(-16.85, 1.52, 42.0), Vector3(-18.5, 0.72, 39.97), 14.0],
	["wheelie_bins", Vector3(93.90, 1.38, -20.5), Vector3(96.88, 0.73, -21.38), 14.0],
]


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	var output: String = args[0]
	root.size = Vector2i(1360, 850)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.hud.visible = false
	var camera: Camera3D = game.camera
	var report := {}
	for shot: Array in SHOTS:
		game.ground_point = Vector2(shot[1].x, shot[1].z)
		game.dialogue.minutes_of_day = shot[3] * 60.0
		game.dialogue._sync_period_from_clock()
		game._update_view()
		game.actor.visible = shot[0] in BENCHMARKS
		if shot[0] == "mansion":
			camera.far = 220.0
		camera.look_at_from_position(shot[1], shot[2], Vector3.UP)
		camera.fov = 62.0
		for i in range(40 if shot[0] in BENCHMARKS else 4):
			await RenderingServer.frame_post_draw
		if shot[0] in BENCHMARKS:
			var ms: Array[float] = []
			var calls := 0.0
			var time := Time.get_ticks_usec()
			for i in range(100):
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				ms.append((now - time) / 1000.0)
				time = now
				calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			ms.sort()
			report[shot[0]] = {"median_ms": ms[50], "p95_ms": ms[94], "mean_draw_calls": calls / 100.0}
		if root.get_texture().get_image().save_png(output.path_join(shot[0] + ".png")) != OK:
			quit(1)
			return
		print("Captured ", shot[0])
	var file := FileAccess.open(output.path_join("metrics.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t"))
	print(JSON.stringify(report))
	quit()
