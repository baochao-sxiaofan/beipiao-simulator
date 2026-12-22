extends SceneTree

const MAP := preload("res://street/commercial_street.tscn")
const Game := preload("res://street/street_game.gd")
const Actor := preload("res://street/street_actor.gd")
const Layout := preload("res://street/street_layout.gd")

var game: Game
var output: String
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	output = args[0]
	root.size = Vector2i(1360,850)
	game = MAP.instantiate() as Game
	root.add_child(game)
	game.set_physics_process(false)
	game.hud.hide()
	game.dialogue.minutes_of_day = 14.0 * 60.0
	game.dialogue._sync_period_from_clock()
	_place(Vector2(92,-12))
	game.actor.hide()
	await _shot("village-pole-front",Vector3(91.3,3.40,-7.6),Vector3(95.15,2.47,-13),59)
	await _shot("village-pole-side",Vector3(91.7,2.95,-13.95),Vector3(95.1,2.52,-12.63),69)
	_place(Vector2(-64.6,31.90))
	for i in range(5):
		var angle := -.58 + i * .32
		var center := Vector3(-65,.54,31.85)
		var camera_pos := center + Vector3(12.0*sin(angle), 4.25, 12.0*cos(angle))
		await _shot("park-orbit-%02d" % (i+1),camera_pos,center,61)
	await _shot("river-bank-railing",Vector3(-49,2.57,25.5),Vector3(-48,1.00,22.85),54)
	await _shot("west-stone-bridge",Vector3(-39,3.32,25.35),Vector3(-37.4,1.0,18.60),61)
	await _shot("park-stone-bridge",Vector3(-71.5,3.55,25.15),Vector3(-70,1.1,18.6),61)
	_place(Vector2(-72.0,-4.4))
	await _shot("school-existing-columns",Vector3(-80,3.1,0.3),Vector3(-71.2,1.75,-5.7),58)
	_place(Vector2(-12.41,34.18))
	await _shot("florist-open-entry",Vector3(-12.1,1.85,36.45),Vector3(-12.40,1.15,32.20),55)
	game.actor.show()
	await _ride_shots(Actor.RideMode.BICYCLE, "bicycle")
	await _ride_shots(Actor.RideMode.EBIKE, "ebike")
	await _gait_shots(false)
	await _gait_shots(true)
	quit(1 if errors else 0)


func _place(at: Vector2) -> void:
	game.ground_point = at
	game._update_view()


func _shot(name: String, camera_pos: Vector3, look_at: Vector3, fov: float) -> void:
	game.camera.look_at_from_position(camera_pos, look_at, Vector3.UP)
	game.camera.fov = fov
	for i in range(5):
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var status := image.save_png(output.path_join(name + ".png"))
	if status != OK:
		errors += 1
	print(name, " ", error_string(status))


func _ride_shots(mode: Actor.RideMode, title: String) -> void:
	var front := Layout.WENMING_SHOP_FRONT
	var x := Layout.WENMING_ROW_START + 2.6
	_place(Vector2(x,front + 3.0))
	game.actor.rotation.y = PI
	game.actor.set_ride_mode(mode)
	var camera_pos := Vector3(x + 3.8,2.5,front + 5.4)
	var target := Vector3(x,1.05,front + 1.2)
	await _shot(title + "-approach",camera_pos,target,46)
	var speed := Game.BICYCLE_SPEED if mode == Actor.RideMode.BICYCLE else Game.EBIKE_SPEED
	for i in range(45):
		var old := game.ground_point
		game._walk(Vector2(0,-speed / 60.0),1.0 / 60.0)
		var motion := game.ground_point - old
		game.actor.animate(motion,motion.length() * 60.0,1.0 / 60.0,false)
		game._update_view()
	await _shot(title + "-contact",camera_pos - Vector3(.7,.27,.98), target - Vector3(0,0.08,.20),46)
	print(title, " closest center to facade: ", game.ground_point.y - front)
	game.actor.set_ride_mode(Actor.RideMode.FOOT)


func _gait_shots(running: bool) -> void:
	_place(Vector2(-24.0,36.35))
	game.actor.rotation.y = PI * .5
	game.actor.reset_pose()
	var speed := Game.RUN_SPEED if running else Game.WALK_SPEED
	var name := "run" if running else "walk"
	for frame in range(57):
		var old := game.ground_point
		game._walk(Vector2(speed / 60.0,0))
		var motion := game.ground_point - old
		game.actor.animate(motion,motion.length() * 60,1.0 / 60.0)
		game._update_view()
		if frame in [30,36,42,48]:
			var focus := game.actor.position + Vector3.UP * .95
			await _shot("%s-%02d" % [name,frame],focus + Vector3(.65,.29,3.03),focus,45)
