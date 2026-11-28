extends Node3D

const Surface = preload("res://street/graphite_surface.gdshader")
const Patina = preload("res://street/textures/painted-patina.png")

const BIKE_WHEEL_R := 0.325
const BIKE_CRANK_POS := Vector3(0.0, 0.305, 0.03)
const BIKE_CRANK_R := 0.160
const BIKE_PEDAL_X := 0.145

const EBIKE_WHEEL_R := 0.215

var mats: Dictionary = {}

var bicycle_root: Node3D
var bike_rear_wheel: Node3D
var bike_steer: Node3D
var bike_front_wheel: Node3D
var bike_crank: Node3D
var bike_pedal_r: Node3D
var bike_pedal_l: Node3D

var ebike_root: Node3D
var ebike_rear_wheel: Node3D
var ebike_steer: Node3D
var ebike_front_wheel: Node3D

var wheel_angle := 0.0
var crank_angle := 0.0
var steer_angle := 0.0
var lean_angle := 0.0


func _ready() -> void:
	_init_materials()
	_build_bicycle()
	_build_ebike()
	set_mode(0)


func _init_materials() -> void:
	_mat("rubber", Color("#343634"), 0, 0.26)
	_mat("alloy", Color("#9a9d99"), 9, 0.16)
	_mat("dark", Color("#343738"), 5, 0.18)
	_mat("metal", Color("#6a706d"), 9, 0.18)
	_mat("bike_frame", Color("#476661"), 5, 0.18)
	_mat("ebike_body", Color("#4c6473"), 5, 0.16)
	_mat("ebike_ivory", Color("#d4cec0"), 5, 0.14)
	_mat("seat", Color("#3b3530"), 6, 0.26)
	_mat("lens", Color("#ebe2c8"), 8, 0.10)
	_mat("tail", Color("#a83c32"), 8, 0.14)
	_mat("glass", Color("#6c7d7c"), 4, 0.14)
	_mat("wire", Color("#464948"), 5, 0.20)
	(mats["lens"] as ShaderMaterial).set_shader_parameter("glow", 0.55)


func _mat(key: String, color: Color, finish: int, grain: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = Surface
	m.set_shader_parameter("patina_texture", Patina)
	m.set_shader_parameter("tint", color)
	m.set_shader_parameter("finish", finish)
	m.set_shader_parameter("grain", grain)
	mats[key] = m


func _mesh(parent: Node3D, m: Mesh, at: Vector3, key: String, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = m
	inst.material_override = mats[key]
	inst.position = at
	inst.rotation = rot
	parent.add_child(inst)
	return inst


func _box(parent: Node3D, at: Vector3, extent: Vector3, key: String, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = extent
	return _mesh(parent, b, at, key, rot)


func _tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, key: String) -> MeshInstance3D:
	var d := b - a
	var length := d.length()
	if length < 0.001:
		return null
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = length
	cyl.radial_segments = 10
	var inst := MeshInstance3D.new()
	inst.mesh = cyl
	inst.material_override = mats[key]
	inst.position = (a + b) * 0.5
	var up := d / length
	var helper := Vector3.RIGHT if absf(up.x) < 0.85 else Vector3.UP
	var x_ax := helper.cross(up).normalized()
	inst.basis = Basis(x_ax, up, x_ax.cross(up))
	parent.add_child(inst)
	return inst


func _build_spoked_wheel(parent: Node3D, radius: float, tire_thick: float, rim_key: String, spokes: int) -> Node3D:
	var w := Node3D.new()
	parent.add_child(w)
	var tire := TorusMesh.new()
	tire.outer_radius = radius
	tire.inner_radius = radius - tire_thick
	tire.rings = 28
	tire.ring_segments = 10
	_mesh(w, tire, Vector3.ZERO, "rubber", Vector3(0.0, 0.0, PI * 0.5))

	var rim := TorusMesh.new()
	rim.outer_radius = radius - tire_thick * 0.78
	rim.inner_radius = radius - tire_thick * 1.35
	rim.rings = 24
	rim.ring_segments = 8
	_mesh(w, rim, Vector3.ZERO, rim_key, Vector3(0.0, 0.0, PI * 0.5))

	var hub := CylinderMesh.new()
	hub.top_radius = 0.036
	hub.bottom_radius = 0.036
	hub.height = 0.088
	hub.radial_segments = 12
	_mesh(w, hub, Vector3.ZERO, rim_key, Vector3(0.0, 0.0, PI * 0.5))

	for i in range(spokes):
		var ang := TAU * float(i) / float(spokes)
		var rim_pt := Vector3(0.0, cos(ang) * (radius - tire_thick * 1.1), sin(ang) * (radius - tire_thick * 1.1))
		var hub_pt := Vector3(0.024 if i % 2 == 0 else -0.024, cos(ang) * 0.03, sin(ang) * 0.03)
		_tube(w, hub_pt, rim_pt, 0.0045, rim_key)
	return w


# ==============================================================================
# 1. COMMUTER BICYCLE (Forward = +Z, Up = +Y, Right = -X, Left = +X)
# ==============================================================================
func _build_bicycle() -> void:
	bicycle_root = Node3D.new()
	bicycle_root.name = "PlayerBicycle"
	add_child(bicycle_root)

	var rear_ax := Vector3(0.0, BIKE_WHEEL_R, -0.55)
	var seat_top := Vector3(0.0, 0.77, -0.25)
	var head_top := Vector3(0.0, 0.80, 0.37)
	var head_bot := Vector3(0.0, 0.65, 0.40)

	# Rear wheel
	bike_rear_wheel = _build_spoked_wheel(bicycle_root, BIKE_WHEEL_R, 0.036, "alloy", 14)
	bike_rear_wheel.position = rear_ax

	# Main steel commuter frame
	_tube(bicycle_root, BIKE_CRANK_POS, seat_top, 0.018, "bike_frame")
	_tube(bicycle_root, BIKE_CRANK_POS, head_bot, 0.019, "bike_frame")
	_tube(bicycle_root, seat_top, head_top, 0.016, "bike_frame")
	_tube(bicycle_root, head_bot, head_top, 0.024, "bike_frame")
	for sx: float in [-0.045, 0.045]:
		_tube(bicycle_root, rear_ax + Vector3(sx, 0, 0), BIKE_CRANK_POS + Vector3(sx * 0.7, 0, 0), 0.012, "bike_frame")
		_tube(bicycle_root, rear_ax + Vector3(sx, 0, 0), seat_top + Vector3(sx * 0.4, -0.04, 0), 0.011, "bike_frame")

	# Seat post & contoured saddle (top at y = 0.90, z = -0.25)
	_tube(bicycle_root, seat_top, Vector3(0.0, 0.88, -0.26), 0.014, "alloy")
	_box(bicycle_root, Vector3(0.0, 0.90, -0.26), Vector3(0.15, 0.055, 0.25), "seat")
	_box(bicycle_root, Vector3(0.0, 0.90, -0.15), Vector3(0.08, 0.045, 0.10), "seat")

	# Rear mudguard & luggage rack
	for i in range(7):
		var ph := lerpf(-0.9, 1.0, float(i) / 6.0)
		var mp := rear_ax + Vector3(0.0, cos(ph) * 0.35, sin(ph) * 0.35)
		_box(bicycle_root, mp, Vector3(0.06, 0.014, 0.11), "bike_frame", Vector3(ph, 0.0, 0.0))
	for sx: float in [-0.085, 0.085]:
		_tube(bicycle_root, rear_ax + Vector3(sx * 0.6, 0.02, 0), Vector3(sx, 0.72, -0.68), 0.009, "dark")
		_tube(bicycle_root, Vector3(sx, 0.72, -0.74), Vector3(sx, 0.72, -0.36), 0.009, "dark")
	for zi in range(4):
		var rz := lerpf(-0.72, -0.42, float(zi) / 3.0)
		_tube(bicycle_root, Vector3(-0.085, 0.72, rz), Vector3(0.085, 0.72, rz), 0.007, "dark")
	_box(bicycle_root, Vector3(0.0, 0.70, -0.75), Vector3(0.055, 0.045, 0.025), "tail")

	# Chainring & chain
	var ring := CylinderMesh.new()
	ring.top_radius = 0.092
	ring.bottom_radius = 0.092
	ring.height = 0.018
	ring.radial_segments = 16
	_mesh(bicycle_root, ring, BIKE_CRANK_POS + Vector3(-0.055, 0, 0), "metal", Vector3(0.0, 0.0, PI * 0.5))
	_tube(bicycle_root, rear_ax + Vector3(-0.052, 0.04, 0), BIKE_CRANK_POS + Vector3(-0.055, 0.075, 0), 0.007, "dark")
	_tube(bicycle_root, rear_ax + Vector3(-0.052, -0.04, 0), BIKE_CRANK_POS + Vector3(-0.055, -0.075, 0), 0.007, "dark")

	# Rotating crank & horizontal pedals
	bike_crank = Node3D.new()
	bike_crank.position = BIKE_CRANK_POS
	bicycle_root.add_child(bike_crank)
	_tube(bike_crank, Vector3(-0.09, 0, 0), Vector3(0.09, 0, 0), 0.016, "alloy")
	# Right crank arm starts UP (a=0 -> +Y), Left crank arm starts DOWN (-Y)
	_tube(bike_crank, Vector3(-0.085, 0, 0), Vector3(-0.095, BIKE_CRANK_R, 0), 0.011, "alloy")
	_tube(bike_crank, Vector3(0.085, 0, 0), Vector3(0.095, -BIKE_CRANK_R, 0), 0.011, "alloy")
	bike_pedal_r = Node3D.new()
	bike_pedal_r.position = Vector3(-BIKE_PEDAL_X, BIKE_CRANK_R, 0.0)
	bike_crank.add_child(bike_pedal_r)
	_box(bike_pedal_r, Vector3.ZERO, Vector3(0.10, 0.022, 0.095), "dark")
	bike_pedal_l = Node3D.new()
	bike_pedal_l.position = Vector3(BIKE_PEDAL_X, -BIKE_CRANK_R, 0.0)
	bike_crank.add_child(bike_pedal_l)
	_box(bike_pedal_l, Vector3.ZERO, Vector3(0.10, 0.022, 0.095), "dark")

	# Steering assembly (front fork, front wheel, swept handlebars, wire basket)
	bike_steer = Node3D.new()
	bike_steer.position = Vector3(0.0, 0.72, 0.39)
	bicycle_root.add_child(bike_steer)
	var front_local := Vector3(0.0, BIKE_WHEEL_R - 0.72, 0.56 - 0.39)
	bike_front_wheel = _build_spoked_wheel(bike_steer, BIKE_WHEEL_R, 0.036, "alloy", 14)
	bike_front_wheel.position = front_local
	for sx: float in [-0.046, 0.046]:
		_tube(bike_steer, Vector3(sx * 0.65, -0.05, 0.0), front_local + Vector3(sx, 0, 0), 0.013, "bike_frame")
	# Stem & swept-back commuter handlebars (grips at y = 1.02, z = +0.25 in root -> local (0, 0.30, -0.14))
	_tube(bike_steer, Vector3(0, 0.05, -0.01), Vector3(0, 0.29, -0.04), 0.014, "alloy")
	for side: float in [-1.0, 1.0]:
		var mid := Vector3(side * 0.14, 0.31, -0.05)
		var grip := Vector3(side * 0.275, 0.30, -0.15)
		_tube(bike_steer, Vector3(0, 0.29, -0.04), mid, 0.011, "alloy")
		_tube(bike_steer, mid, grip, 0.011, "alloy")
		_tube(bike_steer, mid.lerp(grip, 0.42), grip, 0.017, "rubber")
	# Front wire basket
	var bsk := Vector3(0.0, 0.05, 0.21)
	_tube(bike_steer, Vector3(0, -0.04, 0.01), bsk + Vector3(0, -0.08, 0), 0.012, "dark")
	_box(bike_steer, bsk + Vector3(0, -0.08, 0), Vector3(0.30, 0.014, 0.24), "wire")
	for sx: float in [-0.15, 0.15]:
		_tube(bike_steer, bsk + Vector3(sx, -0.08, -0.12), bsk + Vector3(sx * 1.12, 0.14, -0.14), 0.008, "wire")
		_tube(bike_steer, bsk + Vector3(sx, -0.08, 0.12), bsk + Vector3(sx * 1.12, 0.14, 0.14), 0.008, "wire")
		_tube(bike_steer, bsk + Vector3(sx * 1.12, 0.14, -0.14), bsk + Vector3(sx * 1.12, 0.14, 0.14), 0.009, "wire")
	for sz: float in [-0.14, 0.14]:
		_tube(bike_steer, bsk + Vector3(-0.168, 0.14, sz), bsk + Vector3(0.168, 0.14, sz), 0.009, "wire")
		_tube(bike_steer, bsk + Vector3(-0.16, 0.03, sz * 0.92), bsk + Vector3(0.16, 0.03, sz * 0.92), 0.007, "wire")


# ==============================================================================
# 2. STEP-THROUGH ELECTRIC SCOOTER / E-BIKE (Forward = +Z, Up = +Y)
# ==============================================================================
func _build_ebike() -> void:
	ebike_root = Node3D.new()
	ebike_root.name = "PlayerEBike"
	add_child(ebike_root)

	var rear_ax := Vector3(0.0, EBIKE_WHEEL_R, -0.57)
	ebike_rear_wheel = _build_spoked_wheel(ebike_root, EBIKE_WHEEL_R, 0.072, "dark", 6)
	ebike_rear_wheel.position = rear_ax

	# Battery housing + flat ribbed footboard (y = 0.425)
	_box(ebike_root, Vector3(0.0, 0.33, -0.02), Vector3(0.32, 0.18, 0.84), "ebike_body")
	_box(ebike_root, Vector3(0.0, 0.425, 0.02), Vector3(0.30, 0.028, 0.72), "dark")
	for ri in range(8):
		var rz := -0.26 + float(ri) * 0.075
		_box(ebike_root, Vector3(0.0, 0.442, rz), Vector3(0.24, 0.010, 0.018), "rubber")

	# Ivory step-through tubular chassis & rear shock springs
	for sx: float in [-0.10, 0.10]:
		_tube(ebike_root, rear_ax + Vector3(sx, 0.03, 0), Vector3(sx, 0.30, -0.32), 0.020, "ebike_ivory")
		_tube(ebike_root, rear_ax + Vector3(sx, 0.12, 0), Vector3(sx, 0.60, -0.44), 0.016, "alloy")
		_tube(ebike_root, Vector3(sx, 0.58, -0.44), Vector3(sx, 0.58, -0.82), 0.016, "ebike_ivory")
	_tube(ebike_root, Vector3(0.0, 0.36, -0.28), Vector3(0.0, 0.74, -0.32), 0.034, "ebike_ivory")
	_tube(ebike_root, Vector3(0.0, 0.36, 0.30), Vector3(0.0, 0.76, 0.42), 0.036, "ebike_ivory")

	# Cushioned rider saddle (top y = 0.80, z = -0.30) + passenger bench + padded backrest + taillight
	_box(ebike_root, Vector3(0.0, 0.78, -0.30), Vector3(0.26, 0.085, 0.32), "seat")
	_box(ebike_root, Vector3(0.0, 0.62, -0.64), Vector3(0.24, 0.075, 0.36), "seat")
	for sx: float in [-0.075, 0.075]:
		_tube(ebike_root, Vector3(sx, 0.62, -0.78), Vector3(sx, 0.84, -0.86), 0.012, "alloy")
	_box(ebike_root, Vector3(0.0, 0.84, -0.86), Vector3(0.20, 0.12, 0.07), "seat")
	_box(ebike_root, Vector3(0.0, 0.56, -0.84), Vector3(0.15, 0.05, 0.04), "tail")
	# Rear mudguard
	for i in range(6):
		var ph := lerpf(-0.9, 0.8, float(i) / 5.0)
		var mp := rear_ax + Vector3(0.0, cos(ph) * 0.245, sin(ph) * 0.245)
		_box(ebike_root, mp, Vector3(0.13, 0.022, 0.09), "ebike_body", Vector3(ph, 0.0, 0.0))

	# Steering column, front wheel, round headlamp, dashboard, mirrors & front basket
	ebike_steer = Node3D.new()
	ebike_steer.position = Vector3(0.0, 0.76, 0.42)
	ebike_root.add_child(ebike_steer)
	var front_local := Vector3(0.0, EBIKE_WHEEL_R - 0.76, 0.60 - 0.42)
	ebike_front_wheel = _build_spoked_wheel(ebike_steer, EBIKE_WHEEL_R, 0.072, "dark", 6)
	ebike_front_wheel.position = front_local
	for sx: float in [-0.075, 0.075]:
		_tube(ebike_steer, Vector3(sx, -0.02, 0.0), front_local + Vector3(sx, 0, 0), 0.017, "alloy")
	# Front fender
	for i in range(5):
		var ph := lerpf(-0.7, 0.7, float(i) / 4.0)
		var mp := front_local + Vector3(0.0, cos(ph) * 0.245, sin(ph) * 0.245)
		_box(ebike_steer, mp, Vector3(0.13, 0.022, 0.09), "ebike_body", Vector3(ph, 0.0, 0.0))
	# Steering stem + dashboard + swept handlebars (grips at y = 1.04, z = +0.20 in root -> local (0, 0.28, -0.22))
	_tube(ebike_steer, Vector3(0, 0.0, 0), Vector3(0, 0.28, -0.08), 0.022, "dark")
	_box(ebike_steer, Vector3(0, 0.30, -0.09), Vector3(0.14, 0.045, 0.10), "dark", Vector3(-0.35, 0, 0))
	_box(ebike_steer, Vector3(0, 0.325, -0.10), Vector3(0.10, 0.012, 0.07), "glass", Vector3(-0.35, 0, 0))
	# Round LED headlamp
	var lamp := CylinderMesh.new()
	lamp.top_radius = 0.082
	lamp.bottom_radius = 0.082
	lamp.height = 0.09
	lamp.radial_segments = 16
	_mesh(ebike_steer, lamp, Vector3(0, 0.14, 0.11), "dark", Vector3(PI * 0.5, 0, 0))
	var lens := CylinderMesh.new()
	lens.top_radius = 0.068
	lens.bottom_radius = 0.068
	lens.height = 0.02
	lens.radial_segments = 16
	_mesh(ebike_steer, lens, Vector3(0, 0.14, 0.155), "lens", Vector3(PI * 0.5, 0, 0))
	# Handlebars + grips + rearview mirrors
	for side: float in [-1.0, 1.0]:
		var mid := Vector3(side * 0.14, 0.29, -0.12)
		var grip := Vector3(side * 0.265, 0.28, -0.22)
		_tube(ebike_steer, Vector3(0, 0.28, -0.08), mid, 0.013, "alloy")
		_tube(ebike_steer, mid, grip, 0.013, "alloy")
		_tube(ebike_steer, mid.lerp(grip, 0.38), grip, 0.021, "rubber")
		# Rearview mirror stalk & head
		_tube(ebike_steer, Vector3(side * 0.17, 0.29, -0.13), Vector3(side * 0.24, 0.42, -0.14), 0.007, "metal")
		_box(ebike_steer, Vector3(side * 0.25, 0.44, -0.14), Vector3(0.11, 0.065, 0.028), "dark")
	# Front metal basket
	var eb := Vector3(0.0, -0.02, 0.23)
	_tube(ebike_steer, Vector3(0, -0.08, 0.02), eb + Vector3(0, -0.09, 0), 0.014, "metal")
	_box(ebike_steer, eb + Vector3(0, -0.09, 0), Vector3(0.32, 0.016, 0.24), "wire")
	for sx: float in [-0.16, 0.16]:
		_tube(ebike_steer, eb + Vector3(sx, -0.09, -0.12), eb + Vector3(sx * 1.1, 0.12, -0.14), 0.008, "wire")
		_tube(ebike_steer, eb + Vector3(sx, -0.09, 0.12), eb + Vector3(sx * 1.1, 0.12, 0.14), 0.008, "wire")
		_tube(ebike_steer, eb + Vector3(sx * 1.1, 0.12, -0.14), eb + Vector3(sx * 1.1, 0.12, 0.14), 0.009, "wire")
	for sz: float in [-0.14, 0.14]:
		_tube(ebike_steer, eb + Vector3(-0.176, 0.12, sz), eb + Vector3(0.176, 0.12, sz), 0.009, "wire")


func set_mode(mode: int) -> void:
	if bicycle_root != null:
		bicycle_root.visible = mode == 1
	if ebike_root != null:
		ebike_root.visible = mode == 2


func set_bicycle_style(style: String) -> void:
	var frame_mat := mats.get("bike_frame") as ShaderMaterial
	if frame_mat == null:
		return
	if style == "hello":
		frame_mat.set_shader_parameter("tint", Color("#3286c8"))
	elif style == "meituan":
		frame_mat.set_shader_parameter("tint", Color("#e5b528"))
	else:
		frame_mat.set_shader_parameter("tint", Color("#476661"))


func step_vehicle(mode: int, speed: float, steer_input: float, delta: float) -> void:
	var target_steer := clampf(steer_input * 0.42, -0.45, 0.45)
	var target_lean := clampf(-steer_input * clampf(speed / 7.5, 0.0, 1.0) * 0.22, -0.24, 0.24)
	steer_angle = lerpf(steer_angle, target_steer, 1.0 - exp(-delta * 12.0))
	lean_angle = lerpf(lean_angle, target_lean, 1.0 - exp(-delta * 9.0))
	if mode == 1:
		wheel_angle = fposmod(wheel_angle + speed * delta / BIKE_WHEEL_R, TAU)
		if speed > 0.15:
			crank_angle = fposmod(crank_angle + speed * delta * 1.05, TAU)
		bicycle_root.rotation.z = lean_angle
		bike_rear_wheel.rotation.x = wheel_angle
		bike_front_wheel.rotation.x = wheel_angle
		bike_steer.rotation.y = steer_angle
		bike_crank.rotation.x = crank_angle
		bike_pedal_r.rotation.x = -crank_angle
		bike_pedal_l.rotation.x = -crank_angle
	elif mode == 2:
		wheel_angle = fposmod(wheel_angle + speed * delta / EBIKE_WHEEL_R, TAU)
		ebike_root.rotation.z = lean_angle
		ebike_rear_wheel.rotation.x = wheel_angle
		ebike_front_wheel.rotation.x = wheel_angle
		ebike_steer.rotation.y = steer_angle


func get_grip_targets(mode: int) -> Array[Vector3]:
	if mode == 1:
		var root_t := Transform3D(Basis(Vector3.BACK, lean_angle), Vector3.ZERO)
		var st_t := root_t * Transform3D(Basis(Vector3.UP, steer_angle), bike_steer.position)
		return [
			st_t * Vector3(-0.275, 0.30, -0.15),
			st_t * Vector3(0.275, 0.30, -0.15),
		]
	var root_t := Transform3D(Basis(Vector3.BACK, lean_angle), Vector3.ZERO)
	var st_t := root_t * Transform3D(Basis(Vector3.UP, steer_angle), ebike_steer.position)
	return [
		st_t * Vector3(-0.265, 0.28, -0.22),
		st_t * Vector3(0.265, 0.28, -0.22),
	]


func get_pedal_world_local(side_idx: int) -> Vector3:
	# side_idx 0 = Right (-X), 1 = Left (+X)
	var a := crank_angle if side_idx == 0 else (crank_angle + PI)
	var x := -BIKE_PEDAL_X if side_idx == 0 else BIKE_PEDAL_X
	var pt := BIKE_CRANK_POS + Vector3(x, cos(a) * BIKE_CRANK_R, sin(a) * BIKE_CRANK_R)
	return Basis(Vector3.BACK, lean_angle) * pt
