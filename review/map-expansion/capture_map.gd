extends SceneTree

const Layout := preload("res://street/street_layout.gd")
const MAP := preload("res://street/commercial_street.tscn")
const OUTPUT := "res://review/map-expansion/"

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(1360, 850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.get_node("StreetHUD").visible = false
	game.get_node("FollowCamera/DepthInk").visible = false
	game.actor.visible = false
	var shots := [
		["01-labor-plaza", Vector3(20, 17, -72), Vector3(2, 1.3, -94), 8.0],
		["02-labor-hall", Vector3(43, 5.7, -65), Vector3(35, 3.3, -78), 14.0],
		["03-labor-interior", Vector3(35, 2.75, -80), Vector3(36, 2.15, -97), 14.0],
		["04-labor-after-hours", Vector3(48, 8.5, -66), Vector3(35, 3.3, -82), 22.0],
		["11-riverside-main-gate", Vector3(-64.5, 4.5, 45.5), Vector3(-64.5, 4.0, 61), 14.0],
		["12-riverside-garden", Vector3(-34.5, 3.1, 76), Vector3(-59, 2, 86), 14.0],
		["13-villa-street", Vector3(-96, 6, 69), Vector3(-123, 4.0, 88), 14.0],
		["14-riverside-skyline-night", Vector3(-32, 23, 43), Vector3(-70, 36, 87), 22.0],
		["15-south-overview", Vector3(-46, 92, 18), Vector3(-60, 31, 87), 14.0],
		["16-north-overview", Vector3(-12, 26, -43), Vector3(28, 2.1, -78), 14.0],
		["17-existing-shangmao", Vector3(-20, 8, 10), Vector3(-20, 2, -7), 14.0],
		["18-existing-housing", Vector3(0, 15, -5.0), Vector3(-10, 4, -25), 14.0],
		["19-existing-vocational-school", Vector3(-93, 12, 14), Vector3(-79, 3.8, -8), 14.0],
		["20-existing-wenming", Vector3(26, 8, 49), Vector3(14, 2, 30), 14.0],
		["21-existing-village", Vector3(89.5, 9, 1.3), Vector3(96, 2, -13), 14.0],
		["22-existing-factory", Vector3(60, 10, 15), Vector3(73, 2, 23), 14.0],
	]
	var axis := Layout.NIGHTLIFE_CENTER_X
	var south := Layout.NIGHTLIFE_SOUTH_GATE.y
	var starlight := [
		["29-starlight-south-day", Vector3(axis, 4.7, south + 13.25), Vector3(axis, 3.35, south - 4), 14.0, 58.0],
		["30-starlight-south-night", Vector3(axis, 4.7, south + 13.25), Vector3(axis, 3.35, south - 4), 22.0, 58.0],
		["31-starlight-axis-night", Vector3(axis, 7.6, 90.7), Vector3(axis, 2.1, 78.3), 22.0, 65.0],
		["32-starlight-coffee-detail", Vector3(10, 2.65, 95.0), Vector3(2.15, 1.85, 91.6), 20.0, 65.0],
		["33-starlight-grill-detail", Vector3(11.15, 2.59, 85.4), Vector3(2.7, 1.68, 80.65), 22.0, 63.0],
		["34-starlight-convenience-detail", Vector3(12.8, 2.92, 72.4), Vector3(19.51, 1.79, 68.15), 22.0, 63.0],
	]
	if "--starlight-only" in OS.get_cmdline_user_args():
		shots = starlight
	else:
		shots.append_array(starlight)

	var camera: Camera3D = game.camera
	for shot in shots:
		game.ground_point = Vector2(shot[1].x, shot[1].z)
		game.dialogue.minutes_of_day = shot[3] * 60.0
		game.dialogue._sync_period_from_clock()
		game._update_view()
		camera.fov = shot[4] if shot.size() > 4 else (73.0 if String(shot[0]).begins_with("15-") else 63.0)
		camera.look_at_from_position(shot[1], shot[2])
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		var frame := root.get_texture().get_image()
		var result := frame.save_png(OUTPUT + shot[0] + ".png")
		if result != OK:
			push_error("Capture failed for %s: %s" % [shot[0], error_string(result)])
			quit(1)
			return
		print("Captured ", shot[0])
	quit()
