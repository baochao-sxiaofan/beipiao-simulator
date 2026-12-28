extends SceneTree

const MAP := preload("res://street/commercial_street.tscn")
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _run() -> void:
	var game := MAP.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var sound = game.street_audio
	var life = game.life
	var camera = game.camera
	var shop: Vector3 = sound.clerk.position
	check(sound.stalls.size() == 2 and sound.motors.size() == life.cars.size(), "摊贩和车队")
	for stream in [sound.ROAD, sound.GRILL, sound.CROWD, sound.RECRUIT, sound.NUTS] + sound.AMBIENCE:
		check(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_end > 0, stream.resource_path)
	sound.step(1.0, life, shop, camera, 12.0, false, false)
	check(not sound.crowd.playing and not sound.clerk.playing, "白天闭店")
	sound.step(1.0, life, shop, camera, 21.0, false, false)
	check(sound.crowd.playing and sound.barbecue.playing and sound.clerk.playing, "夜间开店")
	var level: float = sound.crowd.volume_db
	sound.step(1.0, life, shop, camera, 21.0, true, false)
	check(not sound.clerk.playing and sound.crowd.volume_db < level, "交谈降音")
	sound.step(1.0, life, shop, camera, 1.0, false, false)
	check(sound.crowd.playing and not sound.clerk.playing, "跨夜营业及招呼间隔")
	sound.step(1.0, life, shop, camera, 3.0, false, false)
	check(not sound.crowd.playing and not sound.barbecue.playing, "凌晨收摊")
	check(sound.beds[2].playing, "深夜虫鸣")
	sound.step(3.0, life, shop, camera, 12.0, false, false)
	check(sound.beds[0].playing and not sound.beds[2].playing, "白天底噪")
	sound.step(0.5, life, shop, camera, 17.5, false, false)
	check(sound.beds[0].playing and sound.beds[1].playing, "入夜交叉淡化")
	sound.step(2.0, life, shop, camera, 20.0, false, false)
	check(not sound.beds[0].playing and sound.beds[1].playing, "晚间底噪")
	check(sound.broadcasts.size() == 2, "只保留市场和炒货铺广播")
	for speaker in sound.broadcasts:
		var hours: Vector2 = sound.broadcasts[speaker]
		var distance := 40.0 if speaker == sound.loudspeaker else 20.0
		sound.step(1.0, life, speaker.position + Vector3.RIGHT * distance, camera, 12.0, false, false)
		check(speaker.playing, "远处仍能听到广播")
		sound.cooldown = 45.0
		sound.step(1.0, life, speaker.position, camera, hours.x, false, false)
		check(speaker.playing and speaker.stream.get_length() > 15.0, "营业时持续轮播")
		sound.step(1.0, life, speaker.position, camera, hours.x, true, false)
		check(speaker.playing and speaker.volume_db < -19.0, "交谈时广播降音并继续")
		sound.step(1.0, life, speaker.position, camera, hours.y, false, false)
		check(not speaker.playing, "关门停播")
	sound.cooldown = 0
	sound.step(1.0, life, sound.loudspeaker.position, camera, 9.0, false, false)
	check(sound.loudspeaker.playing, "劳务门口")
	var car = life.cars[0]
	car.body.visible = true
	sound.step(1.0, life, car.body.position, camera, 9.0, false, false)
	level = sound.motors[0].volume_db
	check(sound.motors[0].playing and not sound.loudspeaker.playing, "离开劳务店走到车旁")
	car.speed = 0.0
	sound.step(1.0, life, car.body.position, camera, 9.0, false, false)
	check(sound.motors[0].volume_db < level, "停车降音")
	sound.step(1.0, life, car.body.position, camera, 9.0, false, true)
	check(not sound.motors[0].playing, "看房时停止街声")
	for bed in sound.beds:
		check(not bed.playing, "看房停止底噪")
	game.queue_free()
	await process_frame
	quit(failures)
