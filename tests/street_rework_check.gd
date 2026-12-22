extends SceneTree

const MAP := preload("res://street/commercial_street.tscn")
const Game := preload("res://street/street_game.gd")
const Layout := preload("res://street/street_layout.gd")
const Actor := preload("res://street/street_actor.gd")

var failed := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var bloom := game.get_node("NightlifeQuarter")
	check(game.buildings.camera_covers.is_empty(), "兴华四栋居民楼不参与像素切面")
	for name: String in ["xinghua_1", "xinghua_2", "xinghua_3", "xinghua_4"]:
		check(game.buildings.find_child(name, true, false) != null, "%s 装入独立建筑模型" % name)

	var last := Vector3.ZERO
	var max_step := 0.0
	var max_pitch := 0.0
	var pitch := 0.0
	for i in range(241):
		game.ground_point = Vector2(Layout.NIGHTLIFE_CENTER_X, lerpf(82.0, 118.0, i / 240.0))
		game._update_view()
		var offset: Vector3 = game.camera.position - game.actor.position
		if i > 0:
			max_step = maxf(max_step, offset.distance_to(last))
			max_pitch = maxf(max_pitch, absf(game.camera.rotation.x - pitch))
		last = offset
		pitch = game.camera.rotation.x
	check(max_step < 0.07 and rad_to_deg(max_pitch) < 0.24,
		"南行相机连续，偏移 %.3f m / 倾角 %.3f° 每步" % [max_step, rad_to_deg(max_pitch)])

	var camera_test_end: Vector2 = game.ground_point
	var previous_far := Game.STARLIGHT_CAMERA_FAR
	var clip_step := 0.0
	for i in range(129):
		game.ground_point = Vector2(Layout.NIGHTLIFE_CENTER_X, 102.0 + i * 0.25)
		game._update_view()
		clip_step = maxf(clip_step, absf(game.camera.far - previous_far))
		previous_far = game.camera.far
	check(clip_step < 0.61 and is_equal_approx(previous_far, Game.STREET_CAMERA_FAR),
		"离开星光里时远裁剪面连续恢复，最大变化 %.3f 米每步" % clip_step)
	game.ground_point = camera_test_end

	game.dialogue.minutes_of_day = 22.0 * 60.0
	game.dialogue._sync_period_from_clock()
	game._update_view()
	for title in bloom.facade_washes:
		var lamp: SpotLight3D = bloom.facade_washes[title]
		check(lamp.visible and lamp.light_energy > 0 and not lamp.shadow_enabled and lamp.distance_fade_enabled,
			"%s 夜间招牌面光生效，有限距且无自投影" % title)
	game.dialogue.minutes_of_day = 4.5 * 60.0
	game.dialogue._sync_period_from_clock()
	game._update_view()
	check(not bloom.facade_washes["ECHO 夜店"].visible and bloom.facade_washes["邻里优选 24h"].visible,
		"灯牌按跨午夜营业状态更新")

	for mode in [Actor.RideMode.BICYCLE, Actor.RideMode.EBIKE]:
		game.actor.set_ride_mode(mode, "hello")
		var greatest_wrist_error := 0.0
		var greatest_deck_error := 0.0
		for i in range(150):
			game.actor.animate(Vector2(0.04 * sin(i * 0.04), 1), 4.2 if mode == Actor.RideMode.BICYCLE else 6.1, 1.0 / 60.0)
			var grip: Array[Vector3] = game.actor.vehicles.get_grip_targets(mode)
			var rig = game.actor.avatar
			for side in range(2):
				var wrist: Transform3D = rig._pose(rig.arms[side].end)
				var elbow: Transform3D = rig._pose(rig.arms[side].lower)
				var palm := wrist.origin + (wrist.origin - elbow.origin).normalized() * 0.052
				greatest_wrist_error = maxf(greatest_wrist_error, palm.distance_to(grip[side]))
				if i > 50:
					var platform: Vector3 = game.actor.vehicles.get_pedal_world_local(side) if mode == Actor.RideMode.BICYCLE \
						else game.actor.vehicles.get_deck(side)
					var foot: Transform3D = rig._pose(rig.legs[side].end)
					var contact := foot.origin + Vector3(0,-rig.rest[rig.legs[side].end].origin.y,0.066)
					greatest_deck_error = maxf(greatest_deck_error, contact.distance_to(platform))
		check(greatest_wrist_error < 0.083 and greatest_deck_error < 0.075,
			"骑行 %d 握持误差 %.3f m、脚底接触误差 %.3f m" % [mode, greatest_wrist_error, greatest_deck_error])
	game.actor.set_ride_mode(Actor.RideMode.FOOT)
	for i in range(100):
		var speed: float = [0.0, 2.22, 5.82, 0.0][i / 25]
		game.actor.animate(Vector2(0, 1), speed, 1.0 / 60.0)
		check(game.actor.avatar._pose(game.actor.avatar.hips_id).is_finite(), "动作样本 %d 骨盆有效" % i)
	for model in Actor.Avatar.FILES.size():
		var sample := Actor.new()
		sample.avatar_model = model
		sample.wears_backpack = false
		root.add_child(sample)
		sample.animate(Vector2(0.1, 1), 2.2, 0.10)
		var rig := sample.avatar
		var valid := rig != null and rig.rest.size() > 20
		if valid:
			for i in range(2):
				valid = valid and rig.arms[i].top_length > 0.15 and rig.legs[i].lower_length > 0.20 \
					and rig._pose(rig.arms[i].end).is_finite() and rig._pose(rig.legs[i].end).is_finite()
		check(valid, "重定向骨架 " + Actor.Avatar.FILES[model])
		sample.free()
	print("Street rework checks completed with %d failure(s)." % failed)
	quit(1 if failed else 0)


func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failed += 1
