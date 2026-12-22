extends SceneTree
## Visual benchmark. Pass an output directory after -- to keep the route captures.

const MAP := preload("res://street/commercial_street.tscn")
const Layout := preload("res://street/street_layout.gd")
const STEPS := 240
const START_Z := 82.0
const END_Z := 118.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(1360, 850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var args := OS.get_cmdline_user_args()
	var warmup_ms := -1.0
	if "--full" in args:
		var started := Time.get_ticks_usec()
		await game.prime_neighborhoods()
		await game.prime_starlight_rendering(true)
		warmup_ms = (Time.get_ticks_usec() - started) / 1000.0
	game.dialogue.minutes_of_day = 22.0 * 60.0
	game.dialogue._sync_period_from_clock()
	game.dialogue._show_balance()
	game.ground_point = Vector2(Layout.NIGHTLIFE_CENTER_X, START_Z)
	game._update_view()
	if "--prewarm" in args and not "--full" in args:
		var started := Time.get_ticks_usec()
		await game.prime_starlight_rendering()
		warmup_ms = (Time.get_ticks_usec() - started) / 1000.0
	for warmup in range(35):
		await RenderingServer.frame_post_draw

	var frame_ms: Array[float] = []
	var view_us: Array[float] = []
	var draw_calls: Array[float] = []
	var last_offset := game.camera.position - game.actor.position as Vector3
	var max_offset_step := 0.0
	var max_heading_step := 0.0
	var last_pitch: float = game.camera.rotation.x
	var shots: Dictionary[int, Image] = {}
	var output := ""
	for argument in args:
		if not argument.begins_with("--"):
			output = argument
			break
	if "--live" in args:
		call_deferred("_walk_live", game, output)
		return
	for index in range(STEPS + 1):
		var started := Time.get_ticks_usec()
		var z := lerpf(START_Z, END_Z, float(index) / STEPS)
		game.ground_point = Vector2(Layout.NIGHTLIFE_CENTER_X, z)
		game._update_view()
		view_us.append(Time.get_ticks_usec() - started)
		await RenderingServer.frame_post_draw
		frame_ms.append((Time.get_ticks_usec() - started) / 1000.0)
		draw_calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var offset: Vector3 = game.camera.position - game.actor.position
		max_offset_step = maxf(max_offset_step, last_offset.distance_to(offset))
		max_heading_step = maxf(max_heading_step, absf(game.camera.rotation.x - last_pitch))
		last_offset = offset
		last_pitch = game.camera.rotation.x
		if not output.is_empty() and index in [0, 60, 120, 165, 195, 240]:
			shots[index] = root.get_texture().get_image()
			await RenderingServer.frame_post_draw

	var trace := []
	for index in frame_ms.size():
		trace.append([lerpf(START_Z, END_Z, float(index) / STEPS), frame_ms[index], draw_calls[index]])
	var measurements := {
		"frames": frame_ms.size(), "frame_mean_ms": _mean(frame_ms), "route_prewarm_ms": warmup_ms,
		"frame_p50_ms": _percentile(frame_ms, 0.5), "frame_p95_ms": _percentile(frame_ms, 0.95),
		"frame_p99_ms": _percentile(frame_ms, 0.99), "view_p95_us": _percentile(view_us, 0.95),
		"draw_calls_mean": _mean(draw_calls), "draw_calls_p95": _percentile(draw_calls, 0.95),
		"max_offset_step_m": max_offset_step, "max_pitch_step_deg": rad_to_deg(max_heading_step),
	}
	print("SOUTH_BENCHMARK ", JSON.stringify(measurements))
	if not output.is_empty():
		var report := FileAccess.open(output.path_join("measurements.json"), FileAccess.WRITE)
		if report != null:
			report.store_string(JSON.stringify({"summary": measurements, "by_frame_z_ms_draw_calls": trace}, "\t"))
			report.close()
		for index in shots:
			if shots[index].save_png(output.path_join("south_%03d.png" % index)) != OK:
				push_error("Could not write benchmark frame %d" % index)
				quit(1)
				return
	quit()


func _walk_live(game: Node3D, output: String) -> void:
	# Real movement, collisions, input, traffic and NPC updates stay enabled.
	var frame_ms: Array[float] = []
	var start := Time.get_ticks_usec()
	var last := start
	var last_rendered := Engine.get_frames_drawn()
	print("SOUTH_LIVE route started")
	game.set_physics_process(true)
	Input.action_press(&"ui_down")
	while game.ground_point.y < END_Z and Time.get_ticks_usec() - start < 28000000:
		await process_frame
		var rendered := Engine.get_frames_drawn()
		if rendered != last_rendered:
			var now := Time.get_ticks_usec()
			frame_ms.append((now - last) / 1000.0)
			if frame_ms.back() > 1000.0/60.0:
				print("SOUTH_LIVE slow frame ",frame_ms.size()," z ",game.ground_point.y," ms ",frame_ms.back())
			last_rendered = rendered
			last = now
	Input.action_release(&"ui_down")
	game.set_physics_process(false)
	if frame_ms.is_empty():
		push_error("No live renders counted")
		quit(1)
		return
	var result := {
		"reached_end": game.ground_point.y >= END_Z, "frames": frame_ms.size(),
		"max_ms": frame_ms.max(), "over_16ms": frame_ms.filter(func(ms): return ms > 1000.0/60.0).size(),
		"seconds": (last - start) / 1000000.0, "end_z": game.ground_point.y,
		"frame_mean_ms": _mean(frame_ms), "frame_p50_ms": _percentile(frame_ms, 0.5),
		"frame_p95_ms": _percentile(frame_ms, 0.95), "frame_p99_ms": _percentile(frame_ms, 0.99),
	}
	print("SOUTH_LIVE ", JSON.stringify(result))
	if not output.is_empty():
		var report := FileAccess.open(output.path_join("live-measurements.json"), FileAccess.WRITE)
		if report != null:
			report.store_string(JSON.stringify(result, "\t"))
			report.close()
	quit(0 if result.reached_end else 1)


func _percentile(values: Array[float], quantile: float) -> float:
	values.sort()
	return values[mini(values.size() - 1, int(floor((values.size() - 1) * quantile)))]


func _mean(values: Array[float]) -> float:
	var sum := 0.0
	for value in values:
		sum += value
	return sum / values.size()
