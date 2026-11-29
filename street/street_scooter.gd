@tool
extends "res://street/street_geometry.gd"

var tones: Dictionary


func _classic_scooter(at: Vector3, angle: float, color: Color) -> void:
	var paint := ink("ScooterEnamel" + color.to_html(false), color, 5, 0.24)
	var seat := ink("ScooterVinyl", Color("#393733"), 6, 0.34)
	var tread := ink("ScooterFloorRubber", Color("#3d3b38"), 6, 0.27)
	var lens := ink("ScooterHeadlampGlass", Color("#b6ae9d"), 8)
	var tail := ink("ScooterTailLens", Color("#8c4638"), 8)
	var gasket := ink("ScooterPanelJoints", Color("#3d3b37"), 11)
	var piping := ink("ScooterSaddlePiping", Color("#686159"), 6)
	var basis := Basis(Vector3.UP, angle)
	var chassis := Transform3D(basis, at)

	_scooter_wheels(chassis, [-0.56, 0.59], tones.hub)
	_scooter_loft(chassis, [
		Vector4(-0.828, 0.467, 0.069, 0.107), Vector4(-0.778, 0.484, 0.118, 0.158),
		Vector4(-0.635, 0.483, 0.145, 0.205), Vector4(-0.465, 0.469, 0.149, 0.199),
		Vector4(-0.326, 0.445, 0.128, 0.152), Vector4(-0.240, 0.382, 0.079, 0.130)
	], paint, "RearBodyShell")
	_scooter_loft(chassis, [
		Vector4(-0.809, 0.589, 0.019, 0.096), Vector4(-0.752, 0.609, 0.024, 0.147),
		Vector4(-0.611, 0.616, 0.022, 0.176), Vector4(-0.443, 0.602, 0.022, 0.166),
		Vector4(-0.319, 0.577, 0.018, 0.124), Vector4(-0.272, 0.565, 0.013, 0.073)
	], gasket, "SaddleBase")
	_scooter_loft(chassis, [
		Vector4(-0.791, 0.625, 0.018, 0.095), Vector4(-0.742, 0.642, 0.041, 0.142),
		Vector4(-0.607, 0.650, 0.040, 0.167), Vector4(-0.490, 0.632, 0.032, 0.159),
		Vector4(-0.397, 0.613, 0.033, 0.129), Vector4(-0.307, 0.601, 0.032, 0.110),
		Vector4(-0.265, 0.591, 0.021, 0.073)
	], seat, "StitchedTwoLevelSaddle")

	_scooter_loft(chassis, [
		Vector4(-0.325, 0.340, 0.071, 0.143), Vector4(-0.245, 0.339, 0.060, 0.176),
		Vector4(0.020, 0.336, 0.054, 0.157), Vector4(0.306, 0.344, 0.055, 0.138),
		Vector4(0.404, 0.364, 0.058, 0.099)
	], paint, "BatteryTrayAndSills")
	block(chassis * Vector3(0.031, 0.389, 0), Vector3(0.533, 0.025, 0.278), tread, basis)
	for i in range(10):
		block(chassis * Vector3(-0.189 + i * 0.049, 0.404, 0), Vector3(0.012, 0.006, 0.254), gasket, basis)
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.168
		bar(chassis * Vector3(-0.198, 0.362, z), chassis * Vector3(0.271, 0.357, z * 0.86),
			0.012, gasket)

	var upright := chassis * Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3.ZERO)
	_scooter_loft(upright, [
		Vector4(0.355, -0.413, 0.077, 0.086), Vector4(0.435, -0.463, 0.079, 0.125),
		Vector4(0.551, -0.475, 0.090, 0.172), Vector4(0.681, -0.448, 0.081, 0.203),
		Vector4(0.770, -0.415, 0.065, 0.188), Vector4(0.821, -0.387, 0.052, 0.153),
		Vector4(0.861, -0.382, 0.038, 0.105)
	], paint, "MoldedFrontApron")
	_scooter_loft(upright, [
		Vector4(0.406, -0.366, 0.028, 0.084), Vector4(0.553, -0.387, 0.032, 0.136),
		Vector4(0.683, -0.371, 0.032, 0.166), Vector4(0.770, -0.351, 0.028, 0.156),
		Vector4(0.799, -0.348, 0.017, 0.103)
	], gasket, "InnerLegShield")
	_scooter_loft(chassis, [
		Vector4(0.371, 0.345, 0.011, 0.078), Vector4(0.402, 0.384, 0.013, 0.090),
		Vector4(0.474, 0.421, 0.017, 0.103), Vector4(0.585, 0.445, 0.021, 0.108),
		Vector4(0.684, 0.421, 0.016, 0.105), Vector4(0.757, 0.380, 0.015, 0.092),
		Vector4(0.800, 0.341, 0.011, 0.076)
	], paint, "WheelArchFender")

	bar(chassis * Vector3(0.42, 0.744, 0), chassis * Vector3(0.384, 0.948, 0), 0.044, tones.metal)
	_scooter_loft(chassis, [
		Vector4(0.290, 0.938, 0.031, 0.126), Vector4(0.338, 0.940, 0.067, 0.161),
		Vector4(0.427, 0.935, 0.060, 0.173), Vector4(0.511, 0.914, 0.050, 0.142),
		Vector4(0.544, 0.907, 0.032, 0.103)
	], gasket, "HandlebarConsole")
	_round_part(chassis, Vector3(0.504, 0.674, 0), Vector3(0.089, 0.235, 0.211), gasket, "RecessedHeadlampMount")
	_round_part(chassis, Vector3(0.536, 0.674, 0), Vector3(0.058, 0.204, 0.179), tones.hub, "OvalHeadlampBezel")
	_round_part(chassis, Vector3(0.558, 0.674, 0), Vector3(0.041, 0.174, 0.149), lens, "ApronHeadlampLens")
	_scooter_loft(chassis, [
		Vector4(-0.849, 0.505, 0.026, 0.090), Vector4(-0.836, 0.510, 0.036, 0.123),
		Vector4(-0.792, 0.512, 0.039, 0.131)
	], tail, "TailLampLens")
	_scooter_controls(chassis, gasket)
	_scooter_trim(chassis, gasket, piping)
	_scooter_backrest(chassis, seat, Vector3(-0.754, 0.721, 0), 0.181)
	_scooter_brake(chassis, 0.59)

	for side in [-1.0, 1.0]:
		var z := float(side)
		bar(chassis * Vector3(0.537, 0.573, z * 0.071), chassis * Vector3(0.585, 0.211, z * 0.071),
			0.027, tones.hub)
		bar(chassis * Vector3(-0.562, 0.228, z * 0.095), chassis * Vector3(-0.292, 0.327, z * 0.115),
			0.037, tones.metal)
		bar(chassis * Vector3(-0.491, 0.257, z * 0.103), chassis * Vector3(-0.412, 0.452, z * 0.127),
			0.036, gasket)
		_spring(chassis, Vector3(-0.486, 0.283, z * 0.105), Vector3(-0.421, 0.440, z * 0.126))
		_round_part(chassis, Vector3(-0.565, 0.279, z * 0.101), Vector3(0.238, 0.119, 0.061),
			tones.hub, "RoundedMotorCover")
		_round_part(chassis, Vector3(0.488, 0.559, z * 0.169), Vector3(0.052, 0.043, 0.039),
			tail, "ApronIndicator")
	block(chassis * Vector3(-0.808, 0.323, 0), Vector3(0.032, 0.123, 0.136), gasket,
		basis * Basis(Vector3.BACK, 0.20))
	block(chassis * Vector3(-0.829, 0.315, 0), Vector3(0.011, 0.057, 0.114), tones.paper,
		basis * Basis(Vector3.BACK, 0.20))
	bar(chassis * Vector3(-0.142, 0.307, 0.105), chassis * Vector3(-0.249, 0.024, 0.203), 0.020, tones.metal)
	block(chassis * Vector3(-0.251, 0.018, 0.206), Vector3(0.055, 0.018, 0.047), gasket, basis)
	_parked_hitbox(chassis, Vector2(0.83, 0.225))


func _scooter_wheels(chassis: Transform3D, centers: Array[float], alloy: String) -> void:
	var tire := TorusMesh.new()
	tire.outer_radius = 0.215
	tire.inner_radius = 0.136
	tire.rings = 30
	tire.ring_segments = 14
	var bead := TorusMesh.new()
	bead.outer_radius = 0.150
	bead.inner_radius = 0.117
	bead.rings = 28
	bead.ring_segments = 10
	var hub := CylinderMesh.new()
	hub.top_radius = 0.054
	hub.bottom_radius = 0.054
	hub.height = 0.096
	hub.radial_segments = 16
	var wheel_basis := chassis.basis * Basis(Vector3.RIGHT, PI / 2.0)
	for x in centers:
		var axle := Vector3(x, 0.216, 0)
		var wheel := primitive(tire, chassis * axle, tones.rubber)
		wheel.name = "ScooterTire"
		wheel.basis = wheel_basis
		primitive(hub, chassis * axle, tones.metal).basis = wheel_basis
		for side in [-1.0, 1.0]:
			var rim_at := axle + Vector3(0, 0, side * 0.022)
			var rim := primitive(bead, chassis * rim_at, alloy)
			rim.name = "ScooterAlloyRim"
			rim.basis = wheel_basis
			for i in range(5):
				var spoke := TAU * i / 5.0 + 0.22
				var hub_edge := Vector3(cos(spoke) * 0.041, sin(spoke) * 0.041, side * 0.015)
				var rim_edge := Vector3(cos(spoke + 0.26) * 0.130, sin(spoke + 0.26) * 0.130, 0)
				tube(chassis * (rim_at + hub_edge), chassis * (rim_at + rim_edge), 0.018, alloy)
		for i in range(18):
			var theta := TAU * i / 18.0
			var notch := Vector3(cos(theta) * 0.211, sin(theta) * 0.211, 0)
			var cut := Basis(Vector3.BACK, theta) * Basis(Vector3.RIGHT, 0.24 * (-1.0 if i % 2 == 0 else 1.0))
			block(chassis * (axle + notch), Vector3(0.008, 0.023, 0.056), tones.black, chassis.basis * cut)


func _scooter_controls(chassis: Transform3D, dark: String) -> void:
	var mirror := SphereMesh.new()
	mirror.radius = 0.5
	mirror.height = 1.0
	mirror.radial_segments = 16
	mirror.rings = 8
	for side in [-1.0, 1.0]:
		var z := float(side)
		tube(chassis * Vector3(0.381, 0.930, z * 0.134),
			chassis * Vector3(0.350, 0.946, z * 0.258), 0.036, dark)
		tube(chassis * Vector3(0.413, 0.939, z * 0.147),
			chassis * Vector3(0.409, 0.939, z * 0.242), 0.013, tones.hub)
		tube(chassis * Vector3(0.344, 0.962, z * 0.176),
			chassis * Vector3(0.307, 1.087, z * 0.247), 0.013, tones.metal)
		var case := primitive(mirror, chassis * Vector3(0.305, 1.101, z * 0.252), dark)
		case.basis = chassis.basis.scaled_local(Vector3(0.039, 0.060, 0.118))
		var glass := primitive(mirror, chassis * Vector3(0.289, 1.102, z * 0.252), tones.window)
		glass.basis = chassis.basis.scaled_local(Vector3(0.010, 0.051, 0.104))
	block(chassis * Vector3(0.342, 0.995, 0), Vector3(0.073, 0.012, 0.127), tones.window,
		chassis.basis * Basis(Vector3.BACK, -0.21))
	for i in range(5):
		block(chassis * Vector3(0.351, 1.002, -0.043 + i * 0.021), Vector3(0.014, 0.008, 0.009),
			tones.hub, chassis.basis)


func _scooter_trim(chassis: Transform3D, dark: String, piping: String) -> void:
	var amber := ink("ScooterForkReflector", Color("#a17c4d"), 8)
	for side in [-1.0, 1.0]:
		var flank := float(side)
		var seam := [
			Vector3(-0.747, 0.628, flank * 0.123), Vector3(-0.614, 0.641, flank * 0.164),
			Vector3(-0.485, 0.629, flank * 0.146), Vector3(-0.379, 0.613, flank * 0.131),
			Vector3(-0.297, 0.596, flank * 0.088)
		]
		for i in range(seam.size() - 1):
			bar(chassis * seam[i], chassis * seam[i + 1], 0.009, piping)
		var grab_start := chassis * Vector3(-0.712, 0.625, flank * 0.156)
		var grab_end := chassis * Vector3(-0.804, 0.665, flank * 0.112)
		bar(grab_start, grab_end, 0.023, tones.metal)
		bar(grab_end, chassis * Vector3(-0.838, 0.669, 0), 0.023, tones.metal)
		for i in range(3):
			block(chassis * Vector3(-0.555 + i * 0.041, 0.378 + i * 0.010, flank * 0.17),
				Vector3(0.024, 0.007, 0.010), dark, chassis.basis)
		block(chassis * Vector3(0.560, 0.346, flank * 0.088), Vector3(0.024, 0.052, 0.013),
			amber, chassis.basis)
		block(chassis * Vector3(-0.235, 0.356, flank * 0.183), Vector3(0.105, 0.022, 0.061),
			dark, chassis.basis)


func _wire_basket(frame: Transform3D, extent: Vector3, wire: String, slats: int = 7,
		wall: float = 0.009) -> void:
	var base := Vector3(extent.x * 0.38, 0, extent.z * 0.39)
	var rim := Vector3(extent.x * 0.50, extent.y, extent.z * 0.50)
	for side in [-1.0, 1.0]:
		var s := float(side)
		for i in range(slats):
			var t := lerpf(-1.0, 1.0, float(i) / (slats - 1))
			bar(frame * Vector3(base.x * s, 0, base.z * t), frame * Vector3(rim.x * s, rim.y, rim.z * t),
				wall, wire)
			bar(frame * Vector3(base.x * t, 0, base.z * s), frame * Vector3(rim.x * t, rim.y, rim.z * s),
				wall, wire)
		for level in [0.0, 0.33, 0.66, 1.0]:
			var edge := base.lerp(rim, float(level))
			bar(frame * Vector3(-edge.x, edge.y, edge.z * s), frame * Vector3(edge.x, edge.y, edge.z * s),
				wall * 1.30, wire)
			bar(frame * Vector3(edge.x * s, edge.y, -edge.z), frame * Vector3(edge.x * s, edge.y, edge.z),
				wall * 1.30, wire)
	block(frame.origin + frame.basis * Vector3(0, -0.007, 0), Vector3(base.x * 2.0, 0.012, base.z * 2.0),
		wire, frame.basis)


func _spring(chassis: Transform3D, bottom: Vector3, top: Vector3) -> void:
	var first := bottom
	for i in range(1, 25):
		var fraction := i / 24.0
		var theta := fraction * TAU * 4.0
		var turn := bottom.lerp(top, fraction) + Vector3(cos(theta) * 0.017, 0, sin(theta) * 0.017)
		bar(chassis * first, chassis * turn, 0.008, tones.hub)
		first = turn


# Each station gives the longitudinal axis, height of the center, half-height and half-width.
func _scooter_loft(frame: Transform3D, stations: Array[Vector4], key: String, title: String) -> void:
	const SIDES := 20
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	for row in range(stations.size() - 1):
		for i in range(SIDES):
			var a := _scooter_station(stations[row], i, SIDES)
			var b := _scooter_station(stations[row], i + 1, SIDES)
			var c := _scooter_station(stations[row + 1], i + 1, SIDES)
			var d := _scooter_station(stations[row + 1], i, SIDES)
			for p in [a, d, b, b, d, c]:
				tool.add_vertex(p)
	var rear := stations.front() as Vector4
	var front := stations.back() as Vector4
	for i in range(SIDES):
		for p in [Vector3(rear.x, rear.y, 0), _scooter_station(rear, i, SIDES), _scooter_station(rear, i + 1, SIDES),
			Vector3(front.x, front.y, 0), _scooter_station(front, i + 1, SIDES), _scooter_station(front, i, SIDES)]:
			tool.add_vertex(p)
	tool.index()
	tool.generate_normals()
	var piece := primitive(tool.commit(), frame.origin, key)
	piece.name = title
	piece.basis = frame.basis


func _scooter_station(station: Vector4, i: int, sides: int) -> Vector3:
	var angle := TAU * (i % sides) / sides
	var y := sin(angle)
	var z := cos(angle)
	return Vector3(station.x, station.y - signf(y) * pow(absf(y), 0.70) * station.z,
		signf(z) * pow(absf(z), 0.70) * station.w)


func _step_through_ebike(at: Vector3, angle: float, bottom_color: Color, is_shared_meituan: bool = false) -> void:
	var chassis := Transform3D(Basis(Vector3.UP, angle), at)
	var eff_color := Color("#eeb31b") if is_shared_meituan else bottom_color
	var paint := ink("StepThroughEnamel" + eff_color.to_html(false), eff_color, 5, 0.14 if is_shared_meituan else 0.16)
	var ivory := paint if is_shared_meituan else ink("StepThroughPowderCoatedFrame", Color("#c5c4b6"), 5, 0.14)
	var alloy := ink("StepThroughBlackAlloy", Color("#535652"), 9, 0.17)
	var dark := ink("StepThroughPlastic", Color("#3c3b36"), 11)
	var brown_seat := ink("MeituanBrownSeat", Color("#5e3c2c"), 6, 0.28)
	var cushion := brown_seat if is_shared_meituan else ink("ScooterVinyl", Color("#393733"), 6, 0.34)
	var foil_pad := ink("MeituanSilverSeatPad", Color("#a9b2ba"), 4, 0.22)
	var foil_seam := ink("MeituanSilverSeatSeam", Color("#6e767e"), 5, 0.24)
	var lens := ink("ScooterHeadlampGlass", Color("#b6ae9d"), 8)
	_scooter_wheels(chassis, [-0.592, 0.634], alloy)

	_scooter_loft(chassis, [
		Vector4(-0.438, 0.332, 0.052, 0.103), Vector4(-0.402, 0.335, 0.092, 0.147),
		Vector4(-0.235, 0.331, 0.100, 0.154), Vector4(0.171, 0.335, 0.099, 0.150),
		Vector4(0.354, 0.349, 0.086, 0.124), Vector4(0.403, 0.358, 0.062, 0.092)
	], paint, "StepThroughBatteryHousing")
	block(chassis * Vector3(-0.017, 0.436, 0), Vector3(0.77, 0.027, 0.269), dark, chassis.basis)
	for i in range(11):
		block(chassis * Vector3(-0.341 + i * 0.065, 0.454, 0), Vector3(0.019, 0.010, 0.239),
			tones.black, chassis.basis)
	var stripe := ink("StepThroughDeckStripe", Color("#a6a398"), 11)
	for side in [-1.0, 1.0]:
		var z := float(side)
		tube(chassis * Vector3(-0.670, 0.261, z * 0.081), chassis * Vector3(-0.353, 0.294, z * 0.112),
			0.039, ivory)
		tube(chassis * Vector3(-0.649, 0.369, z * 0.085), chassis * Vector3(-0.430, 0.611, z * 0.109),
			0.030, ivory)
		block(chassis * Vector3(-0.024, 0.396, z * 0.149), Vector3(0.540, 0.018, 0.007), stripe, chassis.basis)
		tube(chassis * Vector3(-0.594, 0.249, z * 0.083), chassis * Vector3(-0.697, 0.580, z * 0.107),
			0.028, alloy)
		_spring(chassis, Vector3(-0.604, 0.302, z * 0.092), Vector3(-0.685, 0.551, z * 0.104))
		tube(chassis * Vector3(0.514, 0.532, z * 0.073), chassis * Vector3(0.632, 0.214, z * 0.071),
			0.029, tones.hub)
		tube(chassis * Vector3(0.461, 0.738, z * 0.072), chassis * Vector3(0.535, 0.484, z * 0.072),
			0.036, dark)
		block(chassis * Vector3(0.577, 0.350, z * 0.097), Vector3(0.035, 0.079, 0.013),
			ink("ScooterForkReflector", Color("#a17c4d"), 8), chassis.basis)
		_round_part(chassis, Vector3(-0.603, 0.211, z * 0.079), Vector3(0.134, 0.134, 0.041),
			alloy, "ExposedRearMotor")

	_tube_path(chassis, [Vector3(0.30, 0.373, 0), Vector3(0.423, 0.492, 0), Vector3(0.450, 0.682, 0),
		Vector3(0.403, 0.893, 0)], 0.073, ivory)
	tube(chassis * Vector3(-0.316, 0.366, 0), chassis * Vector3(-0.351, 0.701, 0), 0.067, ivory)
	if is_shared_meituan:
		# Single wide brown Meituan saddle + bright quilted silver reflective sun-pad + rear body shell (Field Photos 1-3)
		_scooter_loft(chassis, [
			Vector4(-0.80, 0.57, 0.08, 0.14), Vector4(-0.64, 0.59, 0.10, 0.165),
			Vector4(-0.46, 0.56, 0.09, 0.155), Vector4(-0.34, 0.47, 0.06, 0.125)
		], paint, "MeituanRearBodyShell")
		_scooter_loft(chassis, [
			Vector4(-0.74, 0.70, 0.036, 0.125), Vector4(-0.56, 0.708, 0.052, 0.165),
			Vector4(-0.38, 0.705, 0.048, 0.155), Vector4(-0.24, 0.70, 0.030, 0.092)
		], brown_seat, "MeituanContouredSaddle")
		_scooter_loft(chassis, [
			Vector4(-0.69, 0.728, 0.022, 0.118), Vector4(-0.54, 0.738, 0.026, 0.156),
			Vector4(-0.38, 0.732, 0.022, 0.144), Vector4(-0.26, 0.718, 0.014, 0.088)
		], foil_pad, "MeituanSilverSunPad")
		for rib_i in range(6):
			var rx := lerpf(-0.65, -0.31, float(rib_i) / 5.0)
			block(chassis * Vector3(rx, 0.757, 0.0), Vector3(0.008, 0.004, 0.23), foil_seam, chassis.basis)
		for side: float in [-1.0, 1.0]:
			var strap := chassis * Vector3(-0.51, 0.720, side * 0.156)
			block(strap, Vector3(0.28, 0.012, 0.018), foil_seam, chassis.basis * Basis(Vector3.RIGHT, side * 0.45))
		for side: float in [-1.0, 1.0]:
			var decal := text_front("美团", chassis * Vector3(-0.58, 0.555, side * 0.168), 0.056, Color("#242018"))
			decal.basis = chassis.basis * Basis(Vector3.UP, 0.0 if side > 0.0 else PI)
		_scooter_backrest(chassis, brown_seat, Vector3(-0.78, 0.70, 0), 0.21)
	else:
		tube(chassis * Vector3(-0.351, 0.690, 0), chassis * Vector3(-0.370, 0.787, 0), 0.038, tones.hub)
		_scooter_loft(chassis, [
			Vector4(-0.537, 0.793, 0.024, 0.062), Vector4(-0.486, 0.795, 0.039, 0.137),
			Vector4(-0.393, 0.784, 0.044, 0.149), Vector4(-0.291, 0.771, 0.033, 0.097),
			Vector4(-0.197, 0.772, 0.021, 0.049)
		], cushion, "StepThroughSplitRiderSaddle")
		_scooter_loft(chassis, [
			Vector4(-0.869, 0.612, 0.020, 0.104), Vector4(-0.828, 0.619, 0.037, 0.121),
			Vector4(-0.647, 0.623, 0.036, 0.131), Vector4(-0.479, 0.612, 0.022, 0.111)
		], cushion, "StepThroughPassengerBench")
		_scooter_backrest(chassis, cushion, Vector3(-0.847, 0.632, 0), 0.197)
	for x in [-0.592, 0.634]:
		var shield: Array[Vector4] = []
		for i in range(10):
			var sweep := lerpf(2.45, 0.65, i / 9.0)
			shield.append(Vector4(x + 0.248 * cos(sweep), 0.217 + 0.235 * sin(sweep), 0.014, 0.076))
		_scooter_loft(chassis, shield, paint, "StepThroughPaintedMudguard")
	_round_part(chassis, Vector3(0.529, 0.878, 0), Vector3(0.107, 0.166, 0.169), dark, "StepThroughRoundLampHousing")
	_round_part(chassis, Vector3(0.579, 0.878, 0), Vector3(0.063, 0.139, 0.143), lens, "StepThroughRoundHeadlamp")
	_round_part(chassis, Vector3(-0.862, 0.560, 0), Vector3(0.038, 0.042, 0.144), tones.red, "StepThroughTaillight")
	_tube_path(chassis, [Vector3(0.401, 0.865, 0), Vector3(0.363, 1.018, 0), Vector3(0.374, 1.075, 0)],
		0.038, dark)
	for side in [-1.0, 1.0]:
		var z := float(side)
		_tube_path(chassis, [Vector3(0.374, 1.075, 0), Vector3(0.356, 1.097, z * 0.102),
			Vector3(0.291, 1.098, z * 0.216), Vector3(0.248, 1.093, z * 0.258)], 0.020, alloy)
		tube(chassis * Vector3(0.289, 1.097, z * 0.209), chassis * Vector3(0.233, 1.094, z * 0.281),
			0.039, tones.rubber)
		tube(chassis * Vector3(0.291, 1.095, z * 0.161), chassis * Vector3(0.281, 1.083, z * 0.262),
			0.011, tones.hub)
	_tube_path(chassis, [Vector3(0.324, 1.032, 0.103), Vector3(0.455, 0.822, 0.133),
		Vector3(0.478, 0.642, 0.119), Vector3(0.548, 0.485, 0.086)], 0.010, dark)
	block(chassis * Vector3(0.347, 1.103, 0), Vector3(0.103, 0.039, 0.122), dark, chassis.basis)
	block(chassis * Vector3(0.329, 1.126, 0), Vector3(0.075, 0.008, 0.094), tones.window, chassis.basis)
	tube(chassis * Vector3(0.480, 0.567, 0), chassis * Vector3(0.751, 0.604, 0), 0.025, tones.metal)
	if is_shared_meituan:
		# Molded yellow Meituan storage basket housing + matte black domed safety helmet + stem plaque + rear plate
		var b_pos := chassis * Vector3(0.665, 0.670, 0)
		rounded_block(b_pos, Vector3(0.32, 0.21, 0.34), 0.055, paint, chassis.basis)
		rounded_block(b_pos + chassis.basis * Vector3(0.0, 0.096, 0), Vector3(0.33, 0.026, 0.35), 0.010, dark, chassis.basis)
		for slit_z: float in [-0.045, 0.045]:
			block(b_pos + chassis.basis * Vector3(0.155, 0.01, slit_z), Vector3(0.018, 0.09, 0.020), dark, chassis.basis)
		_round_part(chassis, Vector3(0.668, 0.725, 0), Vector3(0.225, 0.145, 0.215), dark, "MeituanSafetyHelmet")
		rounded_block(chassis * Vector3(0.768, 0.735, 0), Vector3(0.022, 0.044, 0.115), 0.006, paint, chassis.basis)
		rounded_block(chassis * Vector3(0.345, 0.935, 0), Vector3(0.018, 0.092, 0.106), 0.010, paint, chassis.basis)
		var front_tag := text_front("美团", chassis * Vector3(0.330, 0.935, 0.0), 0.058, Color("#242018"))
		front_tag.basis = chassis.basis * Basis(Vector3.UP, -PI * 0.5)
		rounded_block(chassis * Vector3(-0.842, 0.385, 0), Vector3(0.020, 0.115, 0.175), 0.006, tones.paper,
			chassis.basis * Basis(Vector3.BACK, 0.22))
		var plate_lbl := text_front("京Z17111", chassis * Vector3(-0.858, 0.382, 0), 0.044, Color("#242a2e"))
		plate_lbl.basis = chassis.basis * Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, 0.22)
	else:
		_wire_basket(chassis.translated_local(Vector3(0.667, 0.607, 0)), Vector3(0.345, 0.218, 0.361), dark)
	tube(chassis * Vector3(-0.226, 0.258, 0.118), chassis * Vector3(-0.296, 0.021, 0.225), 0.025, tones.metal)
	block(chassis * Vector3(-0.299, 0.018, 0.222), Vector3(0.065, 0.015, 0.042), dark, chassis.basis)
	_scooter_brake(chassis, 0.634)
	_parked_hitbox(chassis, Vector2(0.84, 0.22))


func _scooter_backrest(chassis: Transform3D, vinyl: String, base: Vector3, height: float) -> void:
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.066
		_tube_path(chassis, [base + Vector3(0.060, 0, z), base + Vector3(-0.073, 0.035, z),
			base + Vector3(-0.072, height, z)], 0.022, tones.hub)
	_round_part(chassis, base + Vector3(-0.067, height + 0.010, 0), Vector3(0.072, 0.112, 0.172),
		vinyl, "PaddedPassengerBackrest")


func _scooter_brake(chassis: Transform3D, x: float) -> void:
	var brake := TorusMesh.new()
	brake.outer_radius = 0.105
	brake.inner_radius = 0.069
	brake.rings = 22
	brake.ring_segments = 8
	var black := ink("ScooterBrakeDust", Color("#514e47"), 9)
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.058
		var at := Vector3(x, 0.213, z)
		var hub := primitive(brake, chassis * at, tones.hub)
		hub.name = "FrontDiscBrake"
		hub.basis = chassis.basis * Basis(Vector3.RIGHT, PI / 2.0)
		for i in range(10):
			var dot_angle := TAU * i / 10
			var slot := at + Vector3(cos(dot_angle) * 0.086, sin(dot_angle) * 0.086, side * 0.020)
			block(chassis * slot, Vector3(0.012, 0.004, 0.003), black, chassis.basis * Basis(Vector3.BACK, dot_angle))
		block(chassis * Vector3(x - 0.079, 0.242, z * 1.17), Vector3(0.053, 0.041, 0.028), black, chassis.basis)


func _tube_path(frame: Transform3D, points: Array[Vector3], diameter: float, key: String) -> void:
	for i in range(points.size() - 1):
		var axis := (points[i + 1] - points[i]).normalized() * diameter * 0.16
		tube(frame * (points[i] - axis), frame * (points[i + 1] + axis), diameter, key)


func _round_part(frame: Transform3D, at: Vector3, extent: Vector3, key: String, title: String) -> void:
	var oval := SphereMesh.new()
	oval.radial_segments = 22
	oval.rings = 12
	var part := primitive(oval, frame * at, key)
	part.name = title
	part.basis = frame.basis.scaled_local(extent)


func _cycle_mudguard(frame: Transform3D, center: Vector3, radius: float, key: String) -> void:
	var station: Array[Vector4] = []
	for i in range(11):
		var mud_phase := lerpf(2.50, 0.68, i / 10.0)
		station.append(Vector4(center.x + cos(mud_phase) * radius, center.y + sin(mud_phase) * radius, 0.011, 0.039))
	_scooter_loft(frame, station, key, "BicycleFittedMudguard")


