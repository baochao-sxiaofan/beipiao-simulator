extends Node3D

const Models = preload("res://street/street_model_library.gd")
const BIKE_WHEEL_R := 0.325
const EBIKE_WHEEL_R := 0.215
const BIKE_CRANK_POS := Vector3(0.0, 0.305, 0.03)
const BIKE_CRANK_R := 0.160
const BIKE_PEDAL_X := 0.145
const GRIP_SIDE := [-1.0, 1.0]

var bicycle_root: Node3D
var bike_rear_wheel: Node3D
var bike_steer: Node3D
var bike_front_wheel: Node3D
var bike_crank: Node3D
var bike_pedals: Array[Node3D] = []
var ebike_root: Node3D
var ebike_rear_wheel: Node3D
var ebike_steer: Node3D
var ebike_front_wheel: Node3D
var grip_markers: Dictionary[int, Array] = {}
var seat_markers: Dictionary[int, Node3D] = {}
var deck_markers: Array[Node3D] = []

var wheel_angle := 0.0
var crank_angle := 0.0
var steer_angle := 0.0
var lean_angle := 0.0


func _ready() -> void:
	bicycle_root = _joint(self, "PlayerBicycle", Vector3.ZERO)
	bike_steer = _joint(bicycle_root, "Steering", Vector3(0, .80, .37))
	bike_front_wheel = _joint(bike_steer, "FrontWheel", Vector3(0, -.475, .21))
	bike_rear_wheel = _joint(bicycle_root, "RearWheel", Vector3(0, .325, -.55))
	_mount_cycle(bicycle_root, "bicycle_parked", bike_steer, bike_front_wheel, bike_rear_wheel)
	_mount_cycle(bicycle_root, "bicycle_parked_no_basket", bike_steer, bike_front_wheel, bike_rear_wheel)
	set_bicycle_style("meituan")
	bike_crank = _joint(bicycle_root, "Crank", BIKE_CRANK_POS)
	for side: float in GRIP_SIDE:
		var end := Vector3(side * BIKE_PEDAL_X, -side * BIKE_CRANK_R, 0)
		var pedal := _joint(bike_crank, "LeftPedal" if side > 0.0 else "RightPedal", end)
		bike_pedals.append(pedal)
		_hardware(bike_crank, Vector3(.016, .178, .025), Vector3(side*.085, end.y*.5, 0), Color("#62676b"))
		_hardware(pedal, Vector3(.115, .024, .074), Vector3.ZERO, Color("#23282d"))
		_hardware(pedal, Vector3(.068, .011, .076), Vector3.ZERO, Color("#dfa32c"))
	seat_markers[1] = _joint(bicycle_root, "SaddleContact", Vector3(0, 0.912, -0.26))
	grip_markers[1] = _grips(bike_steer, 0.252, -0.168)

	ebike_root = _joint(self, "PlayerEBike", Vector3.ZERO)
	ebike_steer = _joint(ebike_root, "Steering", Vector3(0, .76, .42))
	ebike_front_wheel = _joint(ebike_steer, "FrontWheel", Vector3(0, -.545, .18))
	ebike_rear_wheel = _joint(ebike_root, "RearWheel", Vector3(0, .215, -.57))
	_mount_cycle(ebike_root, "ebike_parked", ebike_steer, ebike_front_wheel, ebike_rear_wheel)
	grip_markers[2] = _grips(ebike_steer, 0.262, -0.168)
	seat_markers[2] = _joint(ebike_root, "SaddleContact", Vector3(0, 0.809, -0.315))
	for side: float in GRIP_SIDE:
		deck_markers.append(_joint(ebike_root, "DeckContact", Vector3(side * 0.105, 0.445, 0.079)))
	set_mode(0)


func _joint(parent: Node3D, title: String, at: Vector3) -> Node3D:
	var marker := Node3D.new()
	marker.name = title
	marker.position = at
	parent.add_child(marker)
	return marker


func _hardware(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	var finish := StandardMaterial3D.new()
	finish.albedo_color = color
	finish.metallic = .38
	finish.roughness = .52
	shape.material = finish
	part.mesh = shape
	part.position = at
	parent.add_child(part)


func _grips(steering: Node3D, half_width: float, z: float) -> Array[Node3D]:
	var result: Array[Node3D] = []
	for side: float in GRIP_SIDE:
		var grip := _joint(steering, "LeftGrip" if side > 0.0 else "RightGrip",
			Vector3(side * half_width, 0.291, z))
		grip.rotation.y = side * 0.40
		result.append(grip)
	return result


func set_mode(mode: int) -> void:
	bicycle_root.visible = mode == 1
	ebike_root.visible = mode == 2


var variants: Dictionary = {}


func _mount_cycle(body: Node3D, asset: String, steer: Node3D, front: Node3D, rear: Node3D) -> void:
	var scene := Models.place(body, asset, Transform3D.IDENTITY)
	var pieces: Array[Node3D] = [scene]
	for part_name in ["FrontTyre", "RearTyre", "Handle"]:
		var piece := scene.find_child(part_name, true, false) as Node3D
		var pivot: Node3D = {"FrontTyre": front, "RearTyre": rear, "Handle": steer}[part_name]
		piece.reparent(pivot)
		pieces.append(piece)
	variants[asset] = pieces


func set_bicycle_style(style: String) -> void:
	for key in ["bicycle_parked", "bicycle_parked_no_basket"]:
		for piece in variants.get(key, []):
			piece.visible = (style == "hello") == (key == "bicycle_parked_no_basket")


func _roll(pivot: Node3D) -> void:
	for piece: Node3D in pivot.get_children():
		piece.rotation.x = wheel_angle


func step_vehicle(mode: int, speed: float, steer_input: float, delta: float) -> void:
	var target_steer := clampf(steer_input * 0.36, -0.40, 0.40)
	var target_lean := clampf(-steer_input * clampf(speed / 7.5, 0.0, 1.0) * 0.164, -0.18, 0.18)
	steer_angle = lerpf(steer_angle, target_steer, 1.0 - exp(-delta * 12.0))
	lean_angle = lerpf(lean_angle, target_lean, 1.0 - exp(-delta * 9.0))
	if mode == 1:
		wheel_angle = fposmod(wheel_angle + speed * delta / BIKE_WHEEL_R, TAU)
		crank_angle = fposmod(crank_angle + delta * minf(speed * 1.03, 8.5), TAU)
		bicycle_root.rotation.z = lean_angle
		_roll(bike_rear_wheel)
		_roll(bike_front_wheel)
		bike_steer.rotation.y = steer_angle
		bike_crank.rotation.x = crank_angle
		for pedal in bike_pedals:
			pedal.rotation.x = -crank_angle
	elif mode == 2:
		wheel_angle = fposmod(wheel_angle + speed * delta / EBIKE_WHEEL_R, TAU)
		ebike_root.rotation.z = lean_angle
		_roll(ebike_rear_wheel)
		_roll(ebike_front_wheel)
		ebike_steer.rotation.y = steer_angle


func get_grip_targets(mode: int) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for marker: Node3D in grip_markers[mode]:
		result.append(to_local(marker.global_position))
	return result


func get_grip_axes(mode: int) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for marker: Node3D in grip_markers[mode]:
		result.append(global_basis.inverse() * marker.global_basis.x.normalized())
	return result


func get_seat(mode: int) -> Vector3:
	return to_local(seat_markers[mode].global_position)


func get_deck(side_idx: int) -> Vector3:
	return to_local(deck_markers[side_idx].global_position)


func get_pedal_world_local(side_idx: int) -> Vector3:
	return to_local(bike_pedals[side_idx].global_position)
