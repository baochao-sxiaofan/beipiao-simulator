@tool
extends "res://street/street_scooter.gd"

const ROAST_CART := Vector3(-13.30, 0.15, -0.91)

enum BicycleStyle { HOUSEHOLD, HELLO, MEITUAN }


func _household_bicycle(at: Vector3, angle: float, color: Color, basket: bool, lean: float) -> void:
	var frame_color := ink("HouseholdOxidizedEnamel" + color.to_html(false), color, 5, 0.22)
	var oxide := ink("HouseholdRustyRim", Color("#847e6f"), 9, 0.26)
	var carrier_key := ink("HouseholdRustyCarrier", Color("#6e6052"), 9, 0.30)
	var frame_material: ShaderMaterial = materials[frame_color]
	var rim_material: ShaderMaterial = materials[oxide]
	var carrier_material: ShaderMaterial = materials[carrier_key]
	frame_material.set_shader_parameter("rust", 0.59)
	rim_material.set_shader_parameter("rust", 0.46)
	carrier_material.set_shader_parameter("rust", 0.69)
	var saddle := ink("BicycleSeatVinyl", Color("#49443e"), 6, 0.22)
	var pose := Transform3D(Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, lean), at)
	var axle_a := Vector3(-0.552, 0.326, 0)
	var axle_b := Vector3(0.572, 0.326, 0)
	_spoked_wheel(pose, axle_a, 0.324, "HouseholdRearWheel", oxide)
	_spoked_wheel(pose, axle_b, 0.324, "HouseholdFrontWheel", oxide)
	var seat_tube := Vector3(-0.297, 0.794, 0)
	var crank := Vector3(-0.115, 0.294, 0)
	var head_top := Vector3(0.379, 0.802, 0)
	var head_base := Vector3(0.409, 0.658, 0)
	tube(pose * axle_a, pose * seat_tube, 0.025, frame_color)
	tube(pose * axle_a, pose * crank, 0.030, frame_color)
	tube(pose * crank, pose * seat_tube, 0.036, frame_color)
	tube(pose * crank, pose * head_base, 0.035, frame_color)
	var dip := Vector3(0.071, 0.50, 0)
	_tube_path(pose, [seat_tube, Vector3(-0.116, 0.638, 0), dip, Vector3(0.234, 0.634, 0), head_top], 0.033,
		frame_color)
	tube(pose * head_top, pose * head_base, 0.047, frame_color)
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.041
		tube(pose * (head_base + Vector3(0, 0, z * 0.68)), pose * (axle_b + Vector3(0, 0, z)),
			0.021, frame_color)
		var arm := crank + Vector3(side * 0.078, side * 0.066, z * 1.7)
		bar(pose * (crank + Vector3(0, 0, z * 1.7)), pose * arm, 0.018, tones.hub)
		block(pose * (arm + Vector3(0, 0, z * 0.82)), Vector3(0.113, 0.022, 0.064), tones.black, pose.basis)
	tube(pose * seat_tube, pose * Vector3(-0.326, 0.93, 0), 0.029, oxide)
	_scooter_loft(pose, [
		Vector4(-0.445, 0.932, 0.023, 0.065), Vector4(-0.389, 0.940, 0.029, 0.089),
		Vector4(-0.303, 0.938, 0.024, 0.055), Vector4(-0.247, 0.933, 0.022, 0.034),
		Vector4(-0.207, 0.931, 0.016, 0.026)
	], saddle, "BicycleSaddle")
	var steering := Vector3(0.348, 0.962, 0)
	tube(pose * head_top, pose * steering, 0.025, oxide)
	for side in [-1.0, 1.0]:
		var mid := Vector3(0.358, 0.998, side * 0.119)
		var grip := Vector3(0.253, 1.009, side * 0.269)
		tube(pose * steering, pose * mid, 0.019, oxide)
		tube(pose * mid, pose * grip, 0.019, oxide)
		bar(pose * grip.lerp(mid, 0.30), pose * grip, 0.031, tones.rubber)
	var chain_side := Vector3(0, 0, 0.054)
	_cycle_hub(pose, crank + chain_side, 0.095, 0.024, tones.metal)
	bar(pose * (axle_a + chain_side + Vector3(0, 0.04, 0)), pose * (crank + chain_side + Vector3(0, 0.08, 0)),
		0.013, tones.black)
	bar(pose * (axle_a + chain_side + Vector3(0, -0.04, 0)), pose * (crank + chain_side + Vector3(0, -0.08, 0)),
		0.013, tones.black)
	var rest_side := -signf(lean)
	tube(pose * Vector3(-0.23, 0.307, rest_side * 0.043), pose * Vector3(-0.31, 0.030, rest_side * 0.158),
		0.016, carrier_key)
	block(pose * Vector3(-0.692, 0.659, 0), Vector3(0.031, 0.055, 0.065), tones.red, pose.basis)
	for axle in [axle_a, axle_b]:
		_cycle_mudguard(pose, axle, 0.345, frame_color)
	for side in [-1.0, 1.0]:
		var rail_z := float(side) * 0.096
		_tube_path(pose, [axle_a + Vector3(0, 0, rail_z * 0.6), Vector3(-0.674, 0.653, rail_z),
			Vector3(-0.760, 0.718, rail_z), Vector3(-0.415, 0.733, rail_z)], 0.021, carrier_key)
	for i in range(5):
		var x := -0.754 + i * 0.082
		tube(pose * Vector3(x, 0.731, -0.103), pose * Vector3(x, 0.731, 0.103), 0.015, carrier_key)
	if basket:
		var carrier := pose.translated_local(Vector3(0.612, 0.676, 0))
		tube(pose * head_base, carrier.origin, 0.024, carrier_key)
		_wire_basket(carrier, Vector3(0.36, 0.249, 0.36), carrier_key)
	_parked_hitbox(pose, Vector2(0.82, 0.19))


func _spoked_wheel(frame: Transform3D, center: Vector3, radius: float, title: String, rim_key: String = "") -> void:
	var rim_finish := tones.hub as String if rim_key.is_empty() else rim_key
	var tire := TorusMesh.new()
	tire.outer_radius = radius
	tire.inner_radius = radius - 0.039
	tire.rings = 32
	tire.ring_segments = 9
	var rim := TorusMesh.new()
	rim.outer_radius = radius - 0.031
	rim.inner_radius = radius - 0.057
	rim.rings = 30
	rim.ring_segments = 7
	var turn := frame.basis * Basis(Vector3.RIGHT, PI / 2.0)
	var rubber := primitive(tire, frame * center, tones.rubber)
	rubber.name = title
	rubber.basis = turn
	primitive(rim, frame * center, rim_finish).basis = turn
	_cycle_hub(frame, center, 0.034, 0.086, rim_finish)
	for i in range(18):
		var angle := TAU * i / 18
		var spoke := Vector3(cos(angle), sin(angle), 0) * (radius - 0.048)
		var hub_side := Vector3(cos(angle - 0.34) * 0.033, sin(angle - 0.34) * 0.033,
			0.029 if i % 2 == 0 else -0.029)
		bar(frame * (center + hub_side), frame * (center + spoke), 0.0065, rim_finish)


func _cycle_hub(frame: Transform3D, center: Vector3, radius: float, thickness: float, key: String) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = thickness
	disc.radial_segments = 18
	primitive(disc, frame * center, key).basis = frame.basis * Basis(Vector3.RIGHT, PI / 2.0)


func _cycle_collision(at: Vector3, yaw: float, half_length: float, half_width: float) -> void:
	var width := absf(cos(yaw)) * half_length + absf(sin(yaw)) * half_width
	var depth := absf(sin(yaw)) * half_length + absf(cos(yaw)) * half_width
	solid(at.x - width, at.x + width, at.z - depth, at.z + depth)


func _roast_cart() -> void:
	begin_section(self, "RoastCornAndSweetPotatoCart")
	var at := ROAST_CART
	var frame := Transform3D(Basis.IDENTITY, at)
	var oxidized := ink("CartWeatheredEnamel", Color("#66756d"), 9, 0.28)
	var rusted_material: ShaderMaterial = materials[oxidized]
	rusted_material.set_shader_parameter("rust", 0.56)
	var chipped := ink("CartWornCorners", Color("#755645"), 9, 0.36)
	var chip_material: ShaderMaterial = materials[chipped]
	chip_material.set_shader_parameter("rust", 0.77)
	var coal := ink("CartSootAndIron", Color("#454039"), 5, 0.29)
	var grate := ink("CartGrillSteel", Color("#817b6c"), 9, 0.21)
	var tray := ink("CartStainlessTrays", Color("#a29d8d"), 9, 0.19)
	var board := ink("CartHandPaintedMenu", Color("#86714f"), 11, 0.17)
	for z in [-0.476, 0.476]:
		_spoked_wheel(frame, Vector3(-0.600, 0.341, z), 0.339, "RoastCartRearWheel")
		bar(at + Vector3(-1.017, 0.516, z * 0.80), at + Vector3(0.867, 0.286, z * 0.21), 0.045,
			oxidized)
	_spoked_wheel(frame, Vector3(0.897, 0.323, 0), 0.319, "RoastCartFrontWheel")
	bar(at + Vector3(-0.600, 0.341, -0.505), at + Vector3(-0.600, 0.341, 0.505), 0.053, chipped)
	for z in [-0.04, 0.04]:
		bar(at + Vector3(0.632, 0.844, z), at + Vector3(0.897, 0.323, z), 0.042, oxidized)
	bar(at + Vector3(0.632, 0.79, 0), at + Vector3(0.608, 1.049, 0), 0.047, grate)
	bar(at + Vector3(0.608, 1.050, -0.280), at + Vector3(0.608, 1.050, 0.280), 0.031, coal)
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.245
		bar(at + Vector3(0.607, 1.050, z * 0.77), at + Vector3(0.607, 1.050, z * 1.22), 0.042, tones.rubber)
		bar(at + Vector3(0.148, 0.623, z), at + Vector3(0.457, 0.631, z), 0.034, grate)
	bar(at + Vector3(0.151, 0.583, 0), at + Vector3(0.172, 0.827, 0), 0.054, oxidized)
	block(at + Vector3(0.164, 0.833, 0), Vector3(0.290, 0.078, 0.229), tones.rubber)
	block(at + Vector3(-0.524, 0.658, 0), Vector3(1.29, 0.374, 0.872), oxidized)
	block(at + Vector3(-0.535, 0.854, 0), Vector3(1.33, 0.075, 0.909), grate)
	for z in [-0.451, 0.451]:
		for x in [-1.104, 0.047]:
			block(at + Vector3(x, 0.658, z), Vector3(0.099, 0.402, 0.034), chipped)
		bar(at + Vector3(-1.13, 0.791, z), at + Vector3(0.084, 0.791, z), 0.033, chipped)
		bar(at + Vector3(-1.13, 0.512, z), at + Vector3(0.084, 0.512, z), 0.030, chipped)
	for i in range(8):
		block(at + Vector3(-0.998 + i * 0.061, 0.608, 0.455), Vector3(0.034, 0.024, 0.009), coal)
	var menu := at + Vector3(-0.542, 0.719, 0.479)
	beveled_panel(menu, Vector3(0.92, 0.228, 0.036), 0.010, board)
	text_front("烤玉米 · 烤山芋", menu + Vector3(0, 0.001, 0.025), 0.115, Color("#e8d9bc"))
	# Curved sheet-metal rear mudguard fenders, front bicycle fender, bell & mirror + small handlebar bag
	for side: float in [-1.0, 1.0]:
		_cycle_mudguard(frame.translated_local(Vector3(0.0, 0.0, side * 0.476)), Vector3(-0.600, 0.341, 0.0), 0.365, oxidized)
	_cycle_mudguard(frame, Vector3(0.897, 0.323, 0.0), 0.345, oxidized)
	block(at + Vector3(0.60, 0.88, -0.22), Vector3(0.06, 0.15, 0.03), coal)
	block(at + Vector3(0.60, 1.07, -0.22), Vector3(0.045, 0.035, 0.045), tray)
	bar(at + Vector3(0.62, 1.05, 0.23), at + Vector3(0.65, 1.17, 0.25), 0.012, tones.black)
	block(at + Vector3(0.65, 1.19, 0.25), Vector3(0.022, 0.075, 0.11), tones.black)
	# Overhead iron stall canopy posts + weathered striped awning + warm tungsten hanging bulb
	var tarp_red := ink("CartCanopyRed", Color("#8c443c"), 6, 0.26)
	var warm_bulb := ink("CartWarmLamp", Color("#f2ca82"), 0, 0.06)
	register_night_glow(warm_bulb, 0.0, 1.15)
	for cx: float in [-1.14, 0.02]:
		for cz: float in [-0.44, 0.44]:
			bar(at + Vector3(cx, 0.84, cz), at + Vector3(cx, 1.88, cz), 0.026, oxidized)
	var awning_tilt := Basis(Vector3.RIGHT, 0.10)
	for si in range(5):
		block(at + Vector3(-0.56 + float(si) * 0.26, 1.89, 0.0), Vector3(0.255, 0.032, 1.08),
			tarp_red if si % 2 == 0 else board, awning_tilt)
	bar(at + Vector3(-0.58, 1.88, 0.0), at + Vector3(-0.58, 1.66, 0.0), 0.012, tones.black)
	var lamp := SphereMesh.new()
	lamp.radius = 0.052
	lamp.height = 0.095
	primitive(lamp, at + Vector3(-0.58, 1.62, 0.0), warm_bulb)
	_add_night_lamp(at + Vector3(-0.58, 1.54, 0.0), Color("#ffcb7d"), 1.25, 3.6)
	# Stainless utensil cup, chili-oil/sugar jars & coal chimney vent
	var skewer_cup := CylinderMesh.new()
	skewer_cup.top_radius = 0.044
	skewer_cup.bottom_radius = 0.038
	skewer_cup.height = 0.16
	primitive(skewer_cup, at + Vector3(0.03, 0.97, -0.30), tray)
	for ji in range(2):
		var jar := CylinderMesh.new()
		jar.top_radius = 0.038
		jar.bottom_radius = 0.038
		jar.height = 0.11
		primitive(jar, at + Vector3(0.04, 0.94, 0.12 + float(ji) * 0.13), board if ji == 0 else tarp_red)
	var chimney := CylinderMesh.new()
	chimney.top_radius = 0.042
	chimney.bottom_radius = 0.046
	chimney.height = 0.72
	primitive(chimney, at + Vector3(-1.08, 1.18, -0.34), coal)
	var grill := at + Vector3(-0.844, 0.926, -0.025)
	block(grill, Vector3(0.552, 0.108, 0.646), coal)
	for i in range(11):
		var x := -0.252 + i * 0.050
		bar(grill + Vector3(x, 0.063, -0.287), grill + Vector3(x, 0.063, 0.287), 0.015, grate)
	_roast_trays(at, tray, coal)
	_cycle_collision(at + Vector3(-0.02, 0, 0), 0.0, 1.255, 0.57)
	finish_section()


func _roast_trays(at: Vector3, tray: String, coal: String) -> void:
	var gold := ink("RoastedCornGold", Color("#b79457"), 11)
	var husk := ink("CornHuskMutedOchre", Color("#82764d"), 6)
	var starch := ink("RoastCornPaleKernels", Color("#d0b277"), 11)
	var yam := ink("RoastSweetPotatoSkin", Color("#805441"), 5, 0.40)
	var yam_material: ShaderMaterial = materials[yam]
	yam_material.set_shader_parameter("rust", 0.39)
	var potatoes := SphereMesh.new()
	potatoes.radius = 0.5
	potatoes.height = 1.0
	potatoes.radial_segments = 14
	potatoes.rings = 7
	var ear := CylinderMesh.new()
	ear.top_radius = 0.026
	ear.bottom_radius = 0.034
	ear.height = 0.236
	ear.radial_segments = 16
	for i in range(5):
		var corn := at + Vector3(-0.86 + (i % 2) * 0.259, 1.021, -0.239 + i * 0.102)
		var turn := Basis(Vector3.UP, -0.10 + i * 0.08)
		primitive(ear, corn, gold).basis = turn * Basis(Vector3.BACK, -PI / 2.0)
		for row in range(11):
			for side in [-1.0, 0.0, 1.0]:
				var husk_tone := coal if (row + i * 3) % 9 == 4 and side != 1.0 else starch
				block(corn + turn * Vector3(-0.105 + row * 0.019, 0.030 - absf(side) * 0.007, side * 0.016),
					Vector3(0.012, 0.008, 0.013), husk_tone, turn)
		bar(corn + turn * Vector3(-0.158, 0.006, 0), corn + turn * Vector3(-0.109, 0.006, 0), 0.017, husk)
	var pan := at + Vector3(-0.278, 0.915, 0.022)
	block(pan, Vector3(0.432, 0.035, 0.566), tray)
	for side in [-1.0, 1.0]:
		block(pan + Vector3(side * 0.211, 0.034, 0), Vector3(0.023, 0.068, 0.569), tray)
		block(pan + Vector3(0, 0.034, side * 0.270), Vector3(0.43, 0.068, 0.023), tray)
	for i in range(7):
		var root := pan + Vector3(-0.10 + i % 2 * 0.186, 0.076 + (i % 3) * 0.006, -0.189 + floori(i / 2.0) * 0.123)
		var turn := Basis.from_euler(Vector3(0.18, sin(float(i) * 3.2) * 0.75, -0.12))
		var potato := primitive(potatoes, root, yam)
		potato.basis = turn.scaled_local(Vector3(0.160 + i % 3 * 0.019, 0.074, 0.078))
		var tip := primitive(potatoes, root + turn * Vector3(0.065, -0.011, 0.010), yam)
		tip.basis = turn.scaled_local(Vector3(0.095, 0.045, 0.042))
	for z in [-0.316, -0.285]:
		bar(at + Vector3(-0.147, 0.951, z), at + Vector3(0.055, 0.970, z + 0.009), 0.013, tray)
	block(at + Vector3(0.051, 0.953, -0.29), Vector3(0.044, 0.025, 0.053), coal)


func _shared_bicycle(at: Vector3, angle: float, style: BicycleStyle, lean: float) -> void:
	var hello := style == BicycleStyle.HELLO
	var brand := "Hello" if hello else "Meituan"
	var enamel := ink(brand + "SharedBikePaint", Color("#2d82c1") if hello else Color("#e9b33d"), 5, 0.065)
	var pale := ink("SharedBikeWhite", Color("#dedfd7"), 11, 0.07)
	var graphite := ink("SharedBikeMoldedPolymer", Color("#3f4341"), 11, 0.055)
	var grip := ink("SharedBikeHandleGrip", Color("#4a4b46"), 6, 0.10)
	var rim := ink(brand + "CleanPaintedRim", Color("#407a9f") if hello else Color("#d3a44b"), 9, 0.10)
	var mount := ink("SharedBikeFreshHardware", Color("#9b9f97"), 9, 0.075)
	var pose := Transform3D(Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, lean), at)
	var rear := Vector3(-0.539, 0.328, 0)
	var front := Vector3(0.588, 0.328, 0)
	if hello:
		_spoked_wheel(pose, rear, 0.324, "HelloSharedRearWheel", rim)
		_spoked_wheel(pose, front, 0.325, "HelloSharedFrontWheel", rim)
	else:
		_cast_shared_wheel(pose, rear, rim, mount, "MeituanSharedRearWheel")
		_cast_shared_wheel(pose, front, rim, mount, "MeituanSharedFrontWheel")
	var head_top := Vector3(0.400, 0.845, 0)
	var head_low := Vector3(0.445, 0.675, 0)
	var seat_top := Vector3(-0.264, 0.788, 0)
	var crank := Vector3(-0.095, 0.301, 0)
	var fork := enamel if hello else pale
	_tube_path(pose, [crank, Vector3(0.024, 0.329, 0), Vector3(0.150, 0.442, 0), head_low, head_top],
		0.076 if hello else 0.083, enamel)
	tube(pose * crank, pose * seat_top, 0.057, enamel if hello else pale)
	tube(pose * seat_top, pose * Vector3(-0.294, 0.941, 0), 0.032, graphite)
	for side in [-1.0, 1.0]:
		var z := float(side)
		tube(pose * (rear + Vector3(0, 0, z * 0.053)),
			pose * (crank + Vector3(0, 0.005, z * 0.054)), 0.037, enamel)
		tube(pose * (rear + Vector3(0.018, 0.0, z * 0.059)),
			pose * (seat_top + Vector3(0, -0.139, z * 0.018)), 0.032, enamel)
		_tube_path(pose, [head_low + Vector3(0, 0, z * 0.025), Vector3(0.496, 0.574, z * 0.046),
			Vector3(0.552, 0.464, z * 0.051), front + Vector3(0, 0, z * 0.056)], 0.031, fork)
		var pedal := crank + Vector3(0.027 * z, z * 0.082, z * 0.093)
		tube(pose * (crank + Vector3(0, 0, z * 0.068)), pose * pedal, 0.022, graphite)
		block(pose * (pedal + Vector3(0, 0, z * 0.025)), Vector3(0.074, 0.015, 0.060),
			graphite, pose.basis)
	_cycle_hub(pose, crank, 0.084 if hello else 0.078, 0.136, graphite)
	_cycle_mudguard(pose, front, 0.349, enamel if hello else graphite)
	if hello:
		_hello_rear_cover(pose, enamel, pale)
	else:
		_cycle_mudguard(pose, rear, 0.349, graphite)
		_scooter_loft(pose.translated_local(Vector3(0, 0, 0.065)), [
			Vector4(-0.638, 0.336, 0.045, 0.017), Vector4(-0.576, 0.356, 0.065, 0.022),
			Vector4(-0.265, 0.344, 0.049, 0.017), Vector4(-0.119, 0.323, 0.064, 0.021)
		], pale, "MeituanStripedChainCase")
		for i in range(6):
			var x := -0.525 + i * 0.065
			bar(pose * Vector3(x, 0.311, 0.086), pose * Vector3(x + 0.018, 0.383, 0.086), 0.013, enamel)

	_scooter_loft(pose, [
		Vector4(-0.429, 0.945, 0.017, 0.061), Vector4(-0.369, 0.953, 0.028, 0.101),
		Vector4(-0.280, 0.946, 0.028, 0.070), Vector4(-0.200, 0.938, 0.019, 0.044)
	], pale if hello else graphite, "SharedBikeShapedSaddle")
	if hello:
		_scooter_loft(pose, [
			Vector4(-0.428, 0.929, 0.015, 0.061), Vector4(-0.366, 0.931, 0.018, 0.099),
			Vector4(-0.282, 0.932, 0.019, 0.068), Vector4(-0.200, 0.929, 0.014, 0.044)
		], graphite, "HelloSaddleBase")
	block(pose * Vector3(-0.417, 0.617, 0), Vector3(0.139, 0.092, 0.118), graphite, pose.basis)
	block(pose * Vector3(-0.489, 0.626, 0), Vector3(0.012, 0.033, 0.070), tones.red, pose.basis)
	var handle := Vector3(0.367, 1.009, 0.0)
	tube(pose * head_top, pose * handle, 0.037, graphite)
	for side in [-1.0, 1.0]:
		var z := float(side)
		var palm := Vector3(0.235, 1.066, z * 0.263)
		_tube_path(pose, [handle, Vector3(0.368, 1.040, z * 0.087), Vector3(0.311, 1.063, z * 0.164),
			palm], 0.024, graphite)
		tube(pose * palm.lerp(Vector3(0.311, 1.063, z * 0.164), 0.32),
			pose * (palm + Vector3(-0.023, 0, z * 0.031)), 0.039, grip if not hello else enamel)
	var carrier := pose.translated_local(Vector3(0.600, 0.681, 0))
	tube(pose * head_low, carrier.origin, 0.030, graphite)
	_wire_basket(carrier, Vector3(0.340, 0.221, 0.375), graphite, 5, 0.015)
	block(pose * Vector3(0.773, 0.844, 0), Vector3(0.014, 0.057, 0.265), enamel, pose.basis)
	var mark := "HelloRide" if hello else "美团单车"
	_cycle_lettering(pose, mark, Vector3(0.247, 0.548, 0), 0.802, 0.050, 0.044,
		Color("#eae9dc") if hello else Color("#433d2e"))
	var rest_side := -signf(lean)
	tube(pose * Vector3(-0.207, 0.307, rest_side * 0.085),
		pose * Vector3(-0.305, 0.029, rest_side * 0.169), 0.022, graphite)
	_parked_hitbox(pose, Vector2(0.85, 0.205))


func _cast_shared_wheel(frame: Transform3D, center: Vector3, gold: String, axle: String, title: String) -> void:
	var tire := TorusMesh.new()
	tire.outer_radius = 0.326
	tire.inner_radius = 0.279
	tire.rings = 32
	tire.ring_segments = 10
	var rim := TorusMesh.new()
	rim.outer_radius = 0.293
	rim.inner_radius = 0.247
	rim.rings = 31
	rim.ring_segments = 9
	var turn := frame.basis * Basis(Vector3.RIGHT, PI / 2.0)
	var rubber := primitive(tire, frame * center, tones.rubber)
	rubber.basis = turn
	rubber.name = title
	primitive(rim, frame * center, gold).basis = turn
	_cycle_hub(frame, center, 0.050, 0.104, axle)
	for i in range(5):
		var theta := TAU * i / 5.0 + 0.34
		var base := Vector3(cos(theta), sin(theta), 0) * 0.049
		for side in [-1.0, 1.0]:
			var spread := theta + float(side) * 0.115
			var upper := Vector3(cos(spread), sin(spread), 0) * 0.271
			tube(frame * (center + base), frame * (center + upper), 0.018, gold)


func _hello_rear_cover(frame: Transform3D, blue: String, lettering: String) -> void:
	for side in [-1.0, 1.0]:
		var z := float(side)
		var cover := frame.translated_local(Vector3(0, 0, z * 0.057))
		_scooter_loft(cover, [
			Vector4(-0.885, 0.420, 0.048, 0.029), Vector4(-0.851, 0.468, 0.104, 0.039),
			Vector4(-0.766, 0.485, 0.150, 0.044), Vector4(-0.632, 0.494, 0.164, 0.047),
			Vector4(-0.475, 0.493, 0.148, 0.042), Vector4(-0.326, 0.452, 0.093, 0.037),
			Vector4(-0.266, 0.405, 0.055, 0.028)
		], blue, "HelloRearWheelSkirt")
		for i in range(4):
			var mark := Vector3(-0.763 + i * 0.040, 0.534 - i * 0.024, z * 0.107)
			block(frame * mark, Vector3(0.056, 0.017, 0.006), lettering,
				frame.basis * Basis(Vector3.BACK, 0.209 * z))
	_cycle_mudguard(frame, Vector3(-0.539, 0.328, 0), 0.350, blue)
	_cycle_lettering(frame, "Hello", Vector3(-0.499, 0.527, 0), 0.0, 0.105, 0.057, Color("#eee9dd"))


func _cycle_lettering(frame: Transform3D, words: String, middle: Vector3, slope: float, outward: float,
		height: float, tint: Color) -> void:
	for side in [-1.0, 1.0]:
		var z := float(side)
		var yaw := 0.0 if z > 0.0 else PI
		var text := text_front(words, frame * (middle + Vector3(0, 0, z * outward)), height, tint)
		text.double_sided = false
		text.basis = frame.basis * Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, slope * z)
