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
	Models.place(bicycle_root, "bicycle_chassis", Transform3D.IDENTITY)
	bike_rear_wheel = _part(bicycle_root, "RearWheel", "bicycle_wheel", Vector3(0, BIKE_WHEEL_R, -0.55))
	bike_steer = _part(bicycle_root, "Steering", "bicycle_steering", Vector3(0, 0.80, 0.37))
	bike_front_wheel = _part(bike_steer, "FrontWheel", "bicycle_wheel", Vector3(0, -0.475, 0.21))
	bike_crank = _part(bicycle_root, "Crank", "bicycle_crank", BIKE_CRANK_POS)
	for side: float in GRIP_SIDE:
		bike_pedals.append(_part(bike_crank, "LeftPedal" if side > 0.0 else "RightPedal",
			"bicycle_pedal", Vector3(side * BIKE_PEDAL_X, -side * BIKE_CRANK_R, 0)))
	seat_markers[1] = _joint(bicycle_root, "SaddleContact", Vector3(0, 0.912, -0.26))
	grip_markers[1] = _grips(bike_steer, 0.252, -0.168)

	ebike_root = _joint(self, "PlayerEBike", Vector3.ZERO)
	Models.place(ebike_root, "ebike_chassis", Transform3D.IDENTITY)
	ebike_rear_wheel = _part(ebike_root, "RearWheel", "ebike_wheel", Vector3(0, EBIKE_WHEEL_R, -0.57))
	ebike_steer = _part(ebike_root, "Steering", "ebike_steering", Vector3(0, 0.76, 0.42))
	ebike_front_wheel = _part(ebike_steer, "FrontWheel", "ebike_wheel", Vector3(0, -0.545, 0.18))
	grip_markers[2] = _grips(ebike_steer, 0.262, -0.168)
	seat_markers[2] = _joint(ebike_root, "SaddleContact", Vector3(0, 0.809, -0.315))
	for side: float in GRIP_SIDE:
		deck_markers.append(_joint(ebike_root, "DeckContact", Vector3(side * 0.105, 0.445, 0.079)))
	Models.tint_vehicle(ebike_root, Color("#42677d"))
	set_mode(0)


func _joint(parent: Node3D, title: String, at: Vector3) -> Node3D:
	var marker := Node3D.new()
	marker.name = title
	marker.position = at
	parent.add_child(marker)
	return marker


func _part(parent: Node3D, title: String, asset: String, at: Vector3) -> Node3D:
	var joint := _joint(parent, title, at)
	Models.place(joint, asset, Transform3D.IDENTITY)
	return joint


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


func set_bicycle_style(style: String) -> void:
	var colors := {"hello": Color("#3286c8"), "meituan": Color("#e5b528")}
	Models.tint_vehicle(bicycle_root, colors.get(style, Color("#507c70")))


func step_vehicle(mode: int, speed: float, steer_input: float, delta: float) -> void:
	var target_steer := clampf(steer_input * 0.36, -0.40, 0.40)
	var target_lean := clampf(-steer_input * clampf(speed / 7.5, 0.0, 1.0) * 0.164, -0.18, 0.18)
	steer_angle = lerpf(steer_angle, target_steer, 1.0 - exp(-delta * 12.0))
	lean_angle = lerpf(lean_angle, target_lean, 1.0 - exp(-delta * 9.0))
	if mode == 1:
		wheel_angle = fposmod(wheel_angle + speed * delta / BIKE_WHEEL_R, TAU)
		crank_angle = fposmod(crank_angle + delta * minf(speed * 1.03, 8.5), TAU)
		bicycle_root.rotation.z = lean_angle
		bike_rear_wheel.rotation.x = wheel_angle
		bike_front_wheel.rotation.x = wheel_angle
		bike_steer.rotation.y = steer_angle
		bike_crank.rotation.x = crank_angle
		for pedal in bike_pedals:
			pedal.rotation.x = -crank_angle
	elif mode == 2:
		wheel_angle = fposmod(wheel_angle + speed * delta / EBIKE_WHEEL_R, TAU)
		ebike_root.rotation.z = lean_angle
		ebike_rear_wheel.rotation.x = wheel_angle
		ebike_front_wheel.rotation.x = wheel_angle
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
