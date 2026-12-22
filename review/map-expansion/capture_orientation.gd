extends SceneTree

const Layout := preload("res://street/street_layout.gd")
const Minimap := preload("res://street/street_minimap.gd")
const MAP := preload("res://street/commercial_street.tscn")
const OUTPUT := "res://review/map-expansion/"

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(1360, 850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.get_node("FollowCamera/DepthInk").visible = false
	await process_frame
	var map := game.hud.minimap as Control
	var toggle := InputEventKey.new()
	toggle.physical_keycode = KEY_M
	toggle.pressed = true
	root.push_input(toggle)
	assert(map.expanded, "M should open the minimap")
	await process_frame
	await process_frame
	_capture("40-starlight-minimap")
	var sidebar: Rect2 = map._panel_rect()
	var line: Rect2 = map._waypoint_row(sidebar, 9)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = map.global_position + line.get_center()
	click.global_position = click.position
	root.push_input(click, true)
	if map.expanded or game.ground_point != Minimap.WAYPOINTS[9][1]:
		push_error("Click failed at %s in %s; expanded=%s arrived=%s" % [click.position, map.get_global_rect(), map.expanded, game.ground_point])
		quit(1)
		return
	game.dialogue.minutes_of_day = 22.0 * 60.0
	game.dialogue._sync_period_from_clock()
	game.dialogue._show_balance()
	game._update_view()
	await process_frame
	await process_frame
	_capture("35-starlight-echo-follow-camera")
	var shots := [
		["36-starlight-ktv-follow-camera", Layout.nightlife_forecourt(Layout.NIGHTLIFE_STOREFRONTS[5]), 22.0],
		["37-starlight-south-follow-day", Layout.NIGHTLIFE_SOUTH_GATE + Vector2(0, 4.6), 14.0],
		["38-starlight-south-follow-night", Layout.NIGHTLIFE_SOUTH_GATE + Vector2(0, 4.6), 22.0],
		["39-starlight-axis-follow-night", Vector2(Layout.NIGHTLIFE_CENTER_X, 85.0), 22.0],
		["26-luxury-south-gate-follow-camera", Vector2(-64.5, 108.45), 14.0],
		["27-factory-south-gate-follow-camera", Vector2(73.55, 40.5), 14.0],
		["28-village-south-shops-follow-camera", Vector2(112.0, 25.7), 14.0],
	]
	for shot: Array in shots:
		if "--starlight-only" in OS.get_cmdline_user_args() and not String(shot[0]).contains("starlight"):
			continue
		game.ground_point = shot[1]
		game.dialogue.minutes_of_day = shot[2] * 60.0
		game.dialogue._sync_period_from_clock()
		game.dialogue._show_balance()
		game._update_view()
		await process_frame
		_capture(shot[0])
	root.push_input(toggle)
	assert(map.expanded, "M should reopen the minimap")
	var escape := InputEventAction.new()
	escape.action = &"ui_cancel"
	escape.pressed = true
	root.push_input(escape)
	assert(not map.expanded, "Escape should close the minimap")
	quit()


func _capture(label: String) -> void:
	RenderingServer.force_draw(false)
	var frame := root.get_texture().get_image()
	var result := frame.save_png(OUTPUT + label + ".png")
	if result != OK:
		push_error("Capture failed for %s: %s" % [label, error_string(result)])
		quit(1)
		return
	print("Captured ", label)
