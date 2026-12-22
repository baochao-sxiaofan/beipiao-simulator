extends SceneTree
## Run graphically and specify an existing output directory after --.

const MAP := preload("res://street/commercial_street.tscn")
const Actor := preload("res://street/street_actor.gd")
const Layout := preload("res://street/street_layout.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("Pass image output directory after --")
		quit(1)
		return
	root.size = Vector2i(1360, 850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.hud.visible = false
	var camera: Camera3D = game.camera
	var output: String = args[0]
	var failed := false
	for shot in [
		["01-xinghua-driveway-south", Vector2(0, -12.4)],
		["02-xinghua-driveway-center", Vector2(0, -22.4)],
		["03-xinghua-driveway-north", Vector2(0, -31.0)],
	]:
		game.ground_point = shot[1]
		game._update_view()
		failed = not await _save(output, shot[0]) or failed
	game.ground_point = Vector2(0, -22)
	game._update_view()
	camera.look_at_from_position(Vector3(1, 5.3, -20.6), Vector3(-17, 4.0, -29))
	failed = not await _save(output, "04-xinghua-residence-detail") or failed

	game.dialogue.minutes_of_day = 22.0 * 60.0
	game.dialogue._sync_period_from_clock()
	game._update_view()
	camera.look_at_from_position(Vector3(1, 4.6, -20.6), Vector3(-17, 3.3, -29))
	failed = not await _save(output, "11-xinghua-night-alley") or failed

	game.ground_point = Vector2(11.1, 84.5)
	game._update_view()
	camera.fov = 53
	camera.look_at_from_position(Vector3(9.8, 2.9, 84.2), Vector3(2.95, 1.70, 80.1))
	failed = not await _save(output, "05-barbecue-sign-spill") or failed
	var sign_light: SpotLight3D = game.get_node("NightlifeQuarter").facade_washes["老木烧烤 · 精酿"]
	sign_light.visible = false
	failed = not await _save(output, "06-barbecue-sign-spill-disabled") or failed
	sign_light.visible = true
	game.dialogue.minutes_of_day = 14.0 * 60.0
	game.dialogue._sync_period_from_clock()
	for mode in [Actor.RideMode.BICYCLE, Actor.RideMode.EBIKE]:
		game.ground_point = Vector2(11, 88.4)
		game._update_view()
		game.actor.set_ride_mode(mode, "hello")
		game.actor.rotation.y = PI
		for i in range(77 if mode == Actor.RideMode.BICYCLE else 84):
			game.actor.animate(Vector2(0, -1), 4.1 if mode == Actor.RideMode.BICYCLE else 6.0, 1.0 / 60.0)
		camera.fov = 43.0
		camera.look_at_from_position(Vector3(8.40, 1.77, 86.31), Vector3(11.0, 0.98, 88.46))
		failed = not await _save(output, "07-bicycle-rider" if mode == Actor.RideMode.BICYCLE else "08-ebike-rider") or failed
		camera.look_at_from_position(Vector3(13.8, 1.54, 88.64), Vector3(11.0, 0.92, 88.38))
		failed = not await _save(output, "09-bicycle-profile" if mode == Actor.RideMode.BICYCLE else "10-ebike-profile") or failed
	quit(1 if failed else 0)


func _save(output: String, title: String) -> bool:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(output.path_join(title + ".png"))
	print("Captured " if result == OK else "Capture failed ", title)
	return result == OK
