extends Node3D

const Layout = preload("res://street/street_layout.gd")
const Dialogue = preload("res://street/street_dialogue.gd")
const Life = preload("res://street/street_life.gd")
const ROAD = preload("res://assets/street_audio/traffic.wav")
const CROWD = preload("res://assets/street_audio/night_market.wav")
const GRILL = preload("res://assets/street_audio/grill.wav")
const GREETING = preload("res://assets/street_audio/clerk.wav")
const RECRUIT = preload("res://assets/street_audio/labor.wav")
const NUTS = preload("res://assets/street_audio/nuts.wav")
const AMBIENCE = [
	preload("res://assets/street_audio/day.wav"),
	preload("res://assets/street_audio/evening.wav"),
	preload("res://assets/street_audio/late.wav"),
]
const BED_DB := [-27.0, -30.0, -34.0]

var listener := AudioListener3D.new()
var motors: Array[AudioStreamPlayer3D] = []
var crowd: AudioStreamPlayer3D
var barbecue: AudioStreamPlayer3D
var stalls: Dictionary[Node3D, AudioStreamPlayer3D] = {}
var clerk: AudioStreamPlayer3D
var loudspeaker: AudioStreamPlayer3D
var barbecue_hours: Vector2
var broadcasts: Dictionary[AudioStreamPlayer3D, Vector2] = {}
var beds: Array[AudioStreamPlayer] = []
var elapsed := 0.0
var cooldown := 0.0
var rng := RandomNumberGenerator.new()
var duck := 0.0


func setup(life: Life) -> void:
	add_child(listener)
	listener.make_current()
	for car in life.cars:
		motors.append(_source(ROAD, Vector2.ZERO, 24.0, 4.0))
	for shop in Layout.NIGHTLIFE_STOREFRONTS:
		if shop[4] == "barbecue":
			var door := Layout.nightlife_forecourt(shop, 1.0)
			barbecue_hours = Layout.shop_hours(shop[0])
			barbecue = _source(GRILL, door, 9.0, 2.8)
			clerk = _source(GREETING, door, 14.0, 4.0)
	for staff in life.clerks:
		if staff.name in [&"VillageSnackStallVendor", &"BungalowStallVendorNW"]:
			stalls[staff] = _source(GRILL, Vector2(staff.position.x, staff.position.z), 8.0, 2.5)
	crowd = _source(CROWD, Layout.NIGHTLIFE_SQUARE.get_center(), 30.0, 13.0)
	loudspeaker = _source(RECRUIT, Layout.LABOR_GATE, 54.0, 16.0)
	broadcasts[loudspeaker] = Layout.shop_hours("兴华县人力资源市场")
	for bay in Layout.WEST_BAYS:
		if bay[3] == "roastery":
			var at := Vector2((bay[0] + bay[1]) * 0.5, Layout.SHOPFRONT_LINE + 0.5)
			var speaker := _source(NUTS, at, 28.0, 8.5)
			broadcasts[speaker] = Layout.shop_hours(bay[2])
	for clip in AMBIENCE:
		var bed := AudioStreamPlayer.new()
		bed.stream = clip
		bed.volume_linear = 0.0
		add_child(bed)
		beds.append(bed)


func _ambience(delta: float, hour: float, away: bool) -> void:
	var period := 0 if hour >= 6.0 and hour < 17.5 else (1 if hour >= 17.5 and hour < 23.0 else 2)
	for i in beds.size():
		var bed := beds[i]
		var active := not away and i == period
		if active and not bed.playing:
			bed.play(fmod(elapsed, bed.stream.get_length()))
		var gain := db_to_linear(BED_DB[i])
		var target := gain * db_to_linear(duck) if active else 0.0
		# Crossfade the street bed over two seconds, fade faster when leaving the street.
		bed.volume_linear = move_toward(bed.volume_linear, target, gain * delta * (4.0 if away else 0.5))
		if not active and bed.volume_linear <= 0.00001:
			bed.stop()


func _source(clip: AudioStreamWAV, at: Vector2, reach: float, unit: float) -> AudioStreamPlayer3D:
	var node := AudioStreamPlayer3D.new()
	node.stream = clip
	node.position = Vector3(at.x, 1.4, at.y)
	node.max_distance = reach
	node.unit_size = unit
	node.max_db = 0.0
	node.volume_db = -60.0
	add_child(node)
	return node


func _loop(node: AudioStreamPlayer3D, enabled: bool, level: float, delta: float) -> void:
	var near := listener.position.distance_squared_to(node.position) < node.max_distance ** 2
	if not near:
		node.stop()
		node.volume_db = -60.0
		return
	if enabled and not node.playing:
		# The PA keeps its place in the programme even outside hearing range.
		var phase := elapsed if broadcasts.has(node) else rng.randf() * node.stream.get_length()
		node.play(fmod(phase, node.stream.get_length()))
	node.volume_db = move_toward(node.volume_db, level + duck if enabled else -60.0, delta * 85.0)
	if not enabled and node.volume_db <= -60.0:
		node.stop()


func step(delta: float, life: Life, player: Vector3, camera: Camera3D, hour: float,
		talking: bool, away: bool) -> void:
	# Hear from street level, with left and right aligned to the elevated camera.
	listener.position = player + Vector3.UP * 1.4
	listener.rotation.y = camera.rotation.y
	duck = move_toward(duck, -12.0 if talking else 0.0, delta * 55.0)
	elapsed += delta
	_ambience(delta, hour, away)
	for speaker in broadcasts:
		var hours := broadcasts[speaker]
		var on_air := not away and Dialogue.is_open_at_hour(hour, hours.x, hours.y)
		_loop(speaker, on_air, -9.0 if speaker == loudspeaker else -11.0, delta)
	for i in motors.size():
		var car := life.cars[i]
		var speed := clampf(car.speed / car.cruise, 0.0, 1.0)
		var motor := motors[i]
		motor.position = car.body.position + Vector3.UP * 0.5
		motor.pitch_scale = (0.69 + speed * 0.31) * (0.94 + i % 4 * 0.04)
		_loop(motor, not away and car.body.visible, -29.0 + speed * 20.0, delta)
	var open := not away and Dialogue.is_open_at_hour(hour, barbecue_hours.x, barbecue_hours.y)
	_loop(crowd, open, -9.0 if hour >= 19.0 and hour < 24.0 else -15.0, delta)
	_loop(barbecue, open, -6.0, delta)
	for staff in stalls:
		_loop(stalls[staff], not away and staff.is_visible_in_tree(), -7.0, delta)
	cooldown = maxf(0.0, cooldown - delta)
	_call(clerk, open and not talking, 9.0, delta)


func _call(node: AudioStreamPlayer3D, enabled: bool, radius: float, delta: float) -> void:
	var distance := node.position.distance_to(listener.position)
	if node.playing:
		if not enabled or distance >= node.max_distance:
			node.volume_db = move_toward(node.volume_db, -60.0, delta * 220.0)
			if node.volume_db <= -60.0:
				node.stop()
		return
	if enabled and distance < radius and cooldown <= 0.0:
		node.volume_db = -4.0
		node.play()
		cooldown = rng.randf_range(32.0, 55.0)
