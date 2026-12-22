extends SceneTree
## A repeatable camera route, a full-speed ride and a menu stress test.
## Each rendered frame includes one 60 Hz simulation step.
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Profiles = preload("res://street/street_interactions.gd")
var game: Game


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1440,900) if "--native" in args else Vector2i(1360,850)
	print("Window ",root.size)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	if "--prewarm" in args:
		await game.prime_neighborhoods()
		await game.prime_starlight_rendering(true)
	await _sample("DAY_ROUTE",540)
	if "--ride" in args:
		game.ground_point = Vector2(.44,-53)
		game.actor.rotation.y = 0
		game._update_view()
		await _sample("RIDE",210)
		Input.action_release(&"ui_down")
		print("RIDE_END ",game.ground_point)
		if game.ground_point.y < -13.0:
			quit(1)
			return
		game.actor.set_ride_mode(0)
	if "--menus" in args:
		game.ground_point = Vector2(-20.8,-4.9)
		game._update_view()
		await _sample("MENUS",300)
	quit()


func _sample(route: String, count: int) -> void:
	var frames: Array[float] = []
	var calls := 0.0
	var tris := 0.0
	for i in range(-36,count):
		var t := Time.get_ticks_usec()
		match route:
			"DAY_ROUTE":
				game.ground_point = Vector2(-44.0 + max(i,0) / 6.0,-2.8)
				game._update_view()
			"RIDE":
				if i==0:
					game._toggle_vehicle(2)
					Input.action_press(&"ui_down")
			"MENUS":
				if i>=0 and i%5==0:
					_menu_action((i/5)%15)
		game._physics_process(1.0 / 60.0)
		var simulation := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		if i >= 0:
			var ms := (Time.get_ticks_usec() - t) / 1000.0
			if ms > 1000.0/60.0:
				print(route," slow frame ",i," ms ",ms," simulation ms ",(simulation-t)/1000.0)
			frames.append(ms)
			calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			tris += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	frames.sort()
	print(route," ",JSON.stringify({"p50_ms":frames[count/2],"p95_ms":frames[int(count*.95)],
		"p99_ms":frames[int(count*.99)],"max_ms":frames.back(),
		"over_16ms":frames.filter(func(ms):return ms > 1000.0/60.0).size(),
		"draws":calls/count,"primitives":tris/count}))


func _menu_action(step: int) -> void:
	var d := game.dialogue
	var p := d.phone
	match step:
		0:
			d.yang_talked_jobs = true
			d.toggle_phone()
		1: p._open_contact("MixueClerk")
		2: p.send_text("有工作吗？")
		3: p.show_tab(0)
		4: p.show_tab(1)
		5: p._job_offer(0)
		6: p.show_tab(2)
		7: p._lesson(1)
		8,12,14: d.dismiss()
		9: d.toggle_bag()
		10: d._switch_tab(2)
		11: d._switch_tab(3)
		13: d.talk_to(Profiles.PEOPLE.MixueClerk)
