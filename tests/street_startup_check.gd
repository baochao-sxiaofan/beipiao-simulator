extends SceneTree
## Exercise the real main scene including its loading layer and keyboard shortcuts.
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Layout = preload("res://street/street_layout.gd")


func _initialize() -> void:
	call_deferred("_run")


func _tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _run() -> void:
	change_scene_to_packed(Map)
	await scene_changed
	var game := current_scene as Game
	for i in 150:
		await process_frame
		if i>2 and game.is_physics_processing():
			break
	if not game.is_physics_processing() or game.ground_point!=Layout.SPAWN or game.actor.ride_mode!=0:
		push_error("Loading did not restore input and spawn (physics=%s, at=%s, ride=%d, draws=%d)" % [game.is_physics_processing(),game.ground_point,game.actor.ride_mode, Engine.get_frames_drawn()])
		quit(1)
		return
	for i in 100:
		await process_frame
	_tap(KEY_P)
	await process_frame
	var ok := game.dialogue.phone.visible and not game.hud.minimap.visible
	_tap(KEY_ESCAPE)
	_tap(KEY_B)
	await process_frame
	ok = ok and game.dialogue.bag.visible and not game.dialogue.phone.visible
	_tap(KEY_ESCAPE)
	await process_frame
	ok = ok and not game.dialogue.is_open() and game.hud.minimap.visible
	print("STARTUP_INPUT ",ok)
	quit(0 if ok else 1)
