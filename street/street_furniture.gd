@tool
extends "res://street/street_road_props.gd"

const Layout = preload("res://street/street_layout.gd")

var random := RandomNumberGenerator.new()
var shared_bikes: Array[Dictionary] = []


func _ready() -> void:
	random.seed = 11934
	tones = {
		"road": ink("WeatheredAsphalt", Color("#616362"), 3, 0.26),
		"patch": ink("Resurfacing", Color("#575b59"), 3, 0.24),
		"paving": ink("SidewalkPavers", Color("#9d958c"), 2, 0.24),
		"court": ink("CourtConcrete", Color("#9d9887"), 0, 0.25),
		"village_walk": ink("PouredVillageApron", Color("#a49a8b"), 5, 0.24),
		"village_joint": ink("ConcreteControlJoint", Color("#827c72"), 5, 0.22),
		"curb": ink("StoneCurb", Color("#a4a099"), 10),
		"grit": ink("Earth", Color("#8e8669"), 3, 0.23),
		"garden": ink("CourtyardGrass", Color("#838468"), 3, 0.26),
		"paper": ink("RoadPaint", Color("#d8cfb6"), 0, 0.26),
		"yellow": ink("TrafficYellow", Color("#cdb06c"), 0, 0.21),
		"metal": ink("PaintedSteel", Color("#6e736e"), 5, 0.20),
		"black": ink("DarkMetal", Color("#4c524d"), 5, 0.23),
		"cream": ink("OldRender", Color("#c2b69f"), 1, 0.22),
		"window": ink("GateGlass", Color("#61706b"), 4, 0.19),
		"blue": ink("TransitBlue", Color("#405d77"), 5, 0.17),
		"red": ink("BarrierRed", Color("#ac5546"), 5, 0.15),
		"wood": ink("BenchWood", Color("#9e7757"), 5, 0.26),
		"trunk": ink("TreeBark", Color("#7b7362"), 5, 0.40),
		"rubber": ink("Rubber", Color("#41423f"), 0, 0.27),
		"hub": ink("WheelHubs", Color("#999b98"), 9)
	}
	_road_and_courtyard()
	_gate()
	_bus_stop(-24.85, 10.48)
	_plantings()
	_parked_vehicles()
	_courtyard_amenities()
	_roast_cart()
	_street_utilities()
	_street_wear()
	_far_side_context()


func _road_and_courtyard() -> void:
	begin_section(self, "RoadCurbsAndCourtyard")
	var west_end := Layout.ROAD_END_WEST
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST
	span(west_end - 4.0, Layout.ROAD_END_EAST + 5.0, -0.40, -0.09,
		Layout.BRANCH_END_NORTH - 5.0, Layout.RIVER_NORTH_EDGE, tones.grit)
	span(west_end - 4.0, Layout.ROAD_END_EAST + 5.0, -0.40, -0.09,
		Layout.RIVER_SOUTH_EDGE, Layout.BRANCH_END_SOUTH + 5.0, tones.grit)
	span(Layout.JUNCTION_WEST - 2.42, Layout.ROAD_END_EAST + 5.0, -0.40, -0.09,
		Layout.RIVER_NORTH_EDGE, Layout.RIVER_SOUTH_EDGE, tones.grit)
	var north := Layout.ROAD_NORTH_EDGE
	var south := Layout.ROAD_SOUTH_EDGE
	var gate := Layout.DRIVEWAY_HALF_WIDTH
	var walk_back := Layout.SIDEWALK_BACK_EDGE
	span(west_end, Layout.ROAD_END_EAST, -0.15, 0.00, north, south, tones.road)
	# The pavers end at the old residential lanes. Their forecourts are poured concrete.
	var east := Layout.JUNCTION_EAST
	var road_end := Layout.ROAD_END_EAST
	var village_north := 64.15
	var village_south := 87.0
	var south_walk := [Vector2(west_end, wr_w), Vector2(wr_e, Layout.JUNCTION_WEST), Vector2(east, village_south)]
	var north_walk := [Vector2(west_end, wr_w), Vector2(wr_e + 4.20, -gate), Vector2(gate, Layout.JUNCTION_WEST), Vector2(east, village_north)]
	for side in south_walk:
		span(side.x, side.y, -0.07, 0.15, south, 14.25, tones.paving)
	for side in north_walk:
		span(side.x, side.y, -0.06, 0.15, walk_back, north, tones.paving)
	var village_road := Layout.VILLAGE_ROAD
	for side: Vector2 in [Vector2(village_north, village_road.position.x), Vector2(village_road.end.x, road_end)]:
		span(side.x, side.y, -0.06, 0.15, walk_back, north - 1.12, tones.village_walk)
		span(side.x, side.y, -0.06, 0.15, north - 1.12, north, tones.paving)
		span(side.x, side.y, 0.015, 0.157, north - 0.22, north, tones.curb)
	span(village_south, road_end, -0.07, 0.15, south, south + 1.36, tones.paving)
	span(village_south, road_end, -0.07, 0.15, south + 1.36, 14.25, tones.village_walk)
	for x: float in [67.7, 71.48, 75.06, 79.86, 84.30, 95.43, 100.19, 104.52, 109.11, 113.7, 118.0, 122.84, 127.26]:
		span(x, x + 0.018, 0.15, 0.152, walk_back, north - 1.12, tones.village_joint)
	for side in [Vector2(west_end, wr_w), Vector2(wr_e, Layout.JUNCTION_WEST), Vector2(east, road_end)]:
		span(side.x, side.y, 0.015, 0.157, south, south + 0.20, tones.curb)
	for side in [north_walk[0], north_walk[1], north_walk[2], north_walk[3]]:
		span(side.x, side.y, 0.015, 0.157, north - 0.22, north, tones.curb)
	# Expanded 兴华小区 four-building courtyard concrete apron, central axis, and green strips
	span(-gate, gate, -0.08, 0.069, -38.5, north + 0.006, tones.court)
	span(-45.5, 45.5, -0.08, 0.071, -26.8, -16.4, tones.court)
	span(-42.0, -7.2, -0.02, 0.085, -26.2, -24.6, tones.garden)
	span(7.2, 42.0, -0.02, 0.085, -26.2, -24.6, tones.garden)
	for i in range(340):
		var x := -112.0 + i * 0.69
		var in_west_junc := x >= wr_w and x <= wr_e
		if not in_west_junc and (x < Layout.JUNCTION_WEST or x > Layout.JUNCTION_EAST):
			block(Vector3(x, 0.160, south + 0.08), Vector3(0.019, 0.009, 0.22), tones.metal)
			if x > wr_e + 4.20 and absf(x) > gate and (x < village_road.position.x or x > village_road.end.x):
				block(Vector3(x, 0.160, north - 0.10), Vector3(0.019, 0.009, 0.20), tones.metal)
	for i in range(82):
		var x := -114.0 + i * 3.0
		var in_west_junc := x >= wr_w - 2.2 and x <= wr_e + 2.2
		if not in_west_junc and (x < Layout.CROSSING_WEST - 2.75 or x > Layout.CROSSING_EAST + 2.75):
			block(Vector3(x, 0.008, (south + north) * 0.5), Vector3(1.60, 0.015, 0.102), tones.yellow)
	for i in range(13):
		block(Vector3(-10.6, 0.013, 0.62 + i * 0.60), Vector3(2.55, 0.016, 0.286), tones.paper)
	for i in range(33):
		var x := random.randf_range(-88.0, 52.0)
		var z := random.randf_range(0.3, 8.45)
		block(Vector3(x, 0.005, z), Vector3(random.randf_range(0.20, 1.40), 0.009, random.randf_range(0.16, 0.50)),
			tones.patch, Basis(Vector3.UP, random.randf_range(-0.20, 0.20)))
	for x in [-81.0, -61.5, -37.0, -16.9, -6.7, 8.5, 25.9, 41.0]:
		_drain(Vector3(x, 0.014, 0.27))
	for x in [-78.0, -58.0, -40.3, -19.9, 4.4, 23.1, 40.9]:
		_drain(Vector3(x, 0.014, 8.58))
	for x in [-70.0, -38.2, -4.1, 24.8, 49.1]:
		var cover := CylinderMesh.new()
		cover.height = 0.014
		cover.top_radius = 0.35
		cover.bottom_radius = 0.35
		cover.radial_segments = 18
		primitive(cover, Vector3(x, 0.012, 2.31), tones.metal)
		for i in range(8):
			block(Vector3(x - 0.20 + i * 0.056, 0.023, 2.31), Vector3(0.018, 0.009, 0.44), tones.black)
	span(-89.0, -10.7, 0.147, 0.163, 12.95, 13.145, tones.yellow)
	span(-9.0, 43.6, 0.147, 0.163, 12.95, 13.145, tones.yellow)
	# Courtyard parking lines tucked neatly along the 1号/2号楼 rear curb
	for i in range(10):
		var x := -34.0 + i * 5.25
		if absf(x) < 6.5:
			continue
		span(x, x + 0.054, 0.077, 0.087, -21.0, -17.8, tones.paper)
	finish_section()


func _drain(at: Vector3) -> void:
	block(at, Vector3(0.48, 0.022, 0.33), tones.black)
	for i in range(6):
		block(at + Vector3(-0.175 + i * 0.071, 0.018, 0.0), Vector3(0.027, 0.017, 0.27), tones.metal)


func _gate() -> void:
	begin_section(self, "XinghuaCompoundEntrance")
	var z := -5.12
	for x in [-4.56, 4.51]:
		block(Vector3(x, 1.33, z), Vector3(0.64, 2.66, 0.78), tones.cream)
		block(Vector3(x, 2.65, z), Vector3(0.75, 0.145, 0.89), tones.curb)
		solid(x - 0.37, x + 0.37, z - 0.41, z + 0.42)
	text_front("兴\n华\n小\n区", Vector3(-4.56, 1.40, z + 0.405), 0.285, Color("#733f35"))
	for i in range(5):
		var x := -4.11 + i * 0.31
		var depth := z - 0.04 * (i % 2)
		bar(Vector3(x, 0.16, depth), Vector3(x, 1.47, depth), 0.039, tones.black)
		bar(Vector3(x, 0.22, depth), Vector3(x + 0.29, 1.44, depth - 0.035), 0.031, tones.metal)
		bar(Vector3(x, 1.42, depth), Vector3(x + 0.29, 0.24, depth - 0.035), 0.031, tones.metal)
	solid(-4.16, -2.57, z - 0.14, z + 0.13)
	span(2.15, 4.04, 0.10, 2.27, -9.05, -7.14, tones.cream)
	span(2.05, 4.14, 2.25, 2.41, -9.22, -7.02, tones.metal)
	span(2.34, 3.87, 0.91, 1.96, -7.139, -7.107, tones.window)
	span(2.14, 2.166, 0.92, 1.92, -8.85, -7.35, tones.window)
	block(Vector3(3.05, 1.46, -7.080), Vector3(0.046, 1.04, 0.043), tones.metal)
	block(Vector3(3.05, 1.46, -7.073), Vector3(1.62, 0.040, 0.045), tones.metal)
	solid(2.10, 4.10, -9.07, -7.10)
	block(Vector3(1.72, 0.50, -6.87), Vector3(0.31, 0.83, 0.37), tones.yellow)
	var barrier_base := Vector3(1.70, 1.01, -6.90)
	var barrier_dir := Vector3(-0.60, 0.80, 0.0)
	for i in range(8):
		bar(barrier_base + barrier_dir * (i * 0.48), barrier_base + barrier_dir * ((i + 1) * 0.48),
			0.078, tones.paper if i % 2 == 0 else tones.red)
	for i in range(13):
		block(Vector3(-2.6 + i * 0.34, 0.09, -5.82), Vector3(0.33, 0.048, 0.19),
			tones.yellow if i % 2 == 0 else tones.black)
	for i in range(7):
		block(Vector3(4.14, 0.52, -5.32 - i * 0.25), Vector3(0.027, 0.75, 0.029), tones.black)
	bar(Vector3(4.14, 0.93, -5.32), Vector3(4.14, 0.93, -6.82), 0.045, tones.metal)
	finish_section()


func _bus_stop(x: float, z: float) -> void:
	begin_section(self, "ShangmaoStreetBusStop")
	for edge in [x - 2.56, x + 2.56]:
		for side in [z - 0.65, z + 0.62]:
			block(Vector3(edge, 1.43, side), Vector3(0.103, 2.57, 0.102), tones.metal)
			solid(edge - 0.08, edge + 0.08, side - 0.08, side + 0.08)
	block(Vector3(x, 2.79, z), Vector3(5.64, 0.095, 1.71), tones.metal, Basis(Vector3.RIGHT, 0.061))
	for i in range(5):
		block(Vector3(x - 2.22 + i * 1.10, 2.85, z), Vector3(0.96, 0.030, 1.55), tones.window,
			Basis(Vector3.RIGHT, 0.061))
	block(Vector3(x, 2.43, z + 0.66), Vector3(3.04, 0.40, 0.095), tones.blue)
	text_front("商贸街站", Vector3(x, 2.43, z + 0.719), 0.255, Color("#eee9d9"))
	block(Vector3(x - 0.30, 0.63, z - 0.18), Vector3(2.63, 0.092, 0.39), tones.wood)
	for i in [-1.37, 0.72]:
		block(Vector3(x + i, 0.39, z - 0.20), Vector3(0.07, 0.44, 0.29), tones.metal)
	block(Vector3(x + 1.90, 1.53, z - 0.60), Vector3(0.77, 1.65, 0.09), tones.blue)
	block(Vector3(x + 1.90, 1.48, z - 0.548), Vector3(0.65, 1.32, 0.023), tones.paper)
	for i in range(9):
		block(Vector3(x + 1.90, 1.88 - i * 0.103, z - 0.533), Vector3(0.53, 0.016, 0.009), tones.metal)
	text_front("公交线路", Vector3(x + 1.90, 2.14, z - 0.513), 0.106, Color("#494a43"))
	span(x + 3.17, x + 3.62, 0.15, 0.86, z + 0.15, z + 0.55, tones.metal)
	solid(x - 1.68, x + 1.12, z - 0.40, z + 0.07)
	finish_section()


func _plantings() -> void:
	begin_section(self, "PlaneTreesAndCourtyardPlanting")
	var leaves: Array[String] = []
	for i in range(5):
		leaves.append(ink("Leaves%d" % i, Color(["#525f49", "#59654c", "#626c53", "#727951", "#485844"][i]), 12))
	var foliage: Dictionary = {}
	for leaf in leaves:
		foliage[leaf] = []
	for at in [
		Vector2(-90.6, -29.5), Vector2(-90.6, -37.2), Vector2(-48.59, -0.89), Vector2(-32.47, -0.82),
		Vector2(-16.73, -0.81), Vector2(-11.75, -0.66), Vector2(10.79, -0.96), Vector2(25.82, -0.85),
		Vector2(37.41, -1.03), Vector2(49.02, -0.94), Vector2(-81.0, 12.42), Vector2(-59.5, 12.42),
		Vector2(-41.1, 12.49), Vector2(-12.9, 12.37), Vector2(18.0, 12.41), Vector2(43.1, 12.34),
		Vector2(-4.0, -13.22), Vector2(3.9, -14.2), Vector2(-24.5, -25.1), Vector2(-9.5, -25.1),
		Vector2(9.5, -25.1), Vector2(24.5, -25.1)
	]:
		_tree(at, leaves, foliage, random.randf_range(4.1, 5.0))
	var spray := _leaf_spray()
	for leaf in leaves:
		var masses: Array = foliage[leaf]
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.mesh = spray
		mesh.instance_count = masses.size()
		for i in range(masses.size()):
			mesh.set_instance_transform(i, masses[i])
		var crowns := MultiMeshInstance3D.new()
		crowns.name = "%sCrowns" % leaf
		crowns.multimesh = mesh
		crowns.material_override = materials[leaf]
		section.add_child(crowns)
	finish_section()


func _leaf_spray() -> ArrayMesh:
	var spray := SurfaceTool.new()
	spray.begin(Mesh.PRIMITIVE_TRIANGLES)
	spray.set_smooth_group(-1)
	var leaf_random := RandomNumberGenerator.new()
	leaf_random.seed = 2287
	for i in range(34):
		var orientation := Basis.from_euler(Vector3(leaf_random.randf_range(-1.2, 1.2),
			leaf_random.randf_range(0.0, TAU), leaf_random.randf_range(-1.2, 1.2)))
		var center := orientation * Vector3(leaf_random.randf_range(0.04, 0.40), 0, 0)
		var length := leaf_random.randf_range(0.11, 0.21)
		var root := center + orientation * Vector3(-length * 0.52, 0, 0)
		var tip := center + orientation * Vector3(length * 0.55, length * 0.10, 0)
		var fold := center + orientation * Vector3(0.005, length * 0.12, 0)
		for side in [-1.0, 1.0]:
			var edge := center + orientation * Vector3(-length * 0.12, 0, length * 0.32 * side)
			for point in [root, edge, fold, fold, edge, tip, fold, edge, root, tip, edge, fold]:
				spray.set_uv(Vector2(0.70 if point == edge else 0.24, 0))
				spray.add_vertex(point)
	spray.generate_normals()
	return spray.commit()


func _tree(at: Vector2, leaves: Array[String], foliage: Dictionary, height: float) -> void:
	span(at.x - 0.60, at.x + 0.60, 0.149, 0.161, at.y - 0.64, at.y + 0.63, tones.grit)
	for side in [-1.0, 1.0]:
		block(Vector3(at.x + float(side) * 0.616, 0.171, at.y), Vector3(0.047, 0.028, 1.31), tones.curb)
		block(Vector3(at.x, 0.171, at.y + float(side) * 0.642), Vector3(1.20, 0.028, 0.043), tones.curb)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.067
	trunk.bottom_radius = 0.132
	trunk.height = height * 0.74
	trunk.radial_segments = 12
	primitive(trunk, Vector3(at.x, 0.16 + trunk.height / 2.0, at.y), tones.trunk, Vector3(0, 0, 0.036))
	for i in range(38):
		var theta := random.randf_range(0.0, TAU)
		var radius := random.randf_range(0.17, 1.03)
		var top := Vector3(at.x + cos(theta) * radius, height + random.randf_range(-1.17, -0.12),
			at.y + sin(theta) * radius)
		if i < 7:
			var low := Vector3(at.x, height * 0.61, at.y)
			var middle := low.lerp(top, 0.65) + Vector3(0.06, -0.19, 0.08)
			bar(low, middle, 0.063, tones.trunk)
			bar(middle, top, 0.041, tones.trunk)
		var size := random.randf_range(0.75, 1.22)
		var frame := Basis.from_euler(Vector3(theta, radius, theta * 0.35))
		var dimensions := Vector3(size, size * random.randf_range(0.66, 1.07), size * random.randf_range(0.76, 1.23))
		foliage[leaves[i % leaves.size()]].append(Transform3D(frame.scaled_local(dimensions), top))
	solid(at.x - 0.16, at.x + 0.16, at.y - 0.17, at.y + 0.17)


func _parked_vehicles() -> void:
	parking_spaces.clear()
	begin_section(self, "ParkedScootersAndCars")
	var scooters := [
		[Vector2(-38.62, -0.71), 111.0, true, "#9fae9b"],
		[Vector2(-26.68, -0.70), 69.0, false, "#d7d4c9"],
		[Vector2(-15.49, -0.71), 72.0, true, "#a0aa98"],
		[Vector2(-7.35, -0.70), 114.0, false, "#c5c4b7"],
		[Vector2(7.02, -0.70), 66.0, true, "#8f9f98"],
		[Vector2(17.42, -0.70), 107.0, false, "#d6d2c6"],
		[Vector2(31.28, -0.81), 112.0, false, "#d7d3c8"],
		[Vector2(32.64, -0.71), 71.0, true, "#9ba899"],
		[Vector2(-34.02, 9.60), -67.0, true, "#97a6a0"],
		[Vector2(-13.59, 9.60), -109.0, false, "#c7c7bd"],
		[Vector2(86.75, -7.56), 60.0, false, "#99776b", Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(92.34, -12.05), -49.0, true, "#939f8a", Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(86.58, -21.12), 24.0, true, "#99918a", Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(92.64, -26.78), -28.0, false, "#88867e", Layout.VILLAGE_SHOULDER_HEIGHT],
	]
	for vehicle in scooters:
		var place: Vector2 = vehicle[0]
		var height: float = vehicle[4] if vehicle.size() > 4 else 0.15
		var at := Vector3(place.x, height, place.y)
		var angle := deg_to_rad(vehicle[1])
		var paint_color := Color(vehicle[3])
		if vehicle[2]:
			_step_through_ebike(at, angle, paint_color)
		else:
			_classic_scooter(at, angle, paint_color)
	_car(Vector3(28.4, 0.02, 7.71), Color("#a9aba2"))
	_delivery_van(Vector3(-2.4, 0.02, 7.69))
	_car(Vector3(-12.8, 0.08, -19.6), Color("#888d83"), true)
	_car(Vector3(13.2, 0.08, -19.6), Color("#a49c8d"), true)
	finish_section()
	_parked_bicycles()


func _parked_bicycles() -> void:
	begin_section(self, "ParkedBicycles")
	var household := [
		[Vector2(-43.74, -0.68), 63.0, 0],
		[Vector2(-35.84, -0.70), 110.0, 4],
		[Vector2(-30.49, -0.69), 114.0, 6],
		[Vector2(-24.35, -0.68), 62.0, 9],
		[Vector2(-18.36, -0.70), 74.0, 12],
		[Vector2(8.34, -0.70), 69.0, 15],
		[Vector2(15.51, -0.69), 116.0, 18],
		[Vector2(24.59, -0.69), 66.0, 21],
		[Vector2(28.14, -0.69), 66.0, 22],
		[Vector2(38.82, -0.70), 75.0, 26],
		[Vector2(-36.55, 9.60), -72.0, 28],
		[Vector2(-14.92, 9.59), -113.0, 31],
		[Vector2(84.42, -0.99), 65.0, 34],
		[Vector2(93.08, -0.99), 113.0, 38],
		[Vector2(86.70, -9.39), -54.0, 40, Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(86.82, -10.55), -64.0, 42, Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(92.31, -16.67), 64.0, 43, Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(86.66, -31.87), -56.0, 45, Layout.VILLAGE_SHOULDER_HEIGHT],
	]
	var colors := [Color("#697f72"), Color("#826950"), Color("#806262"), Color("#6b6f54")]
	for bike in household:
		var place: Vector2 = bike[0]
		var variant: int = bike[2]
		var side := 1.0 if variant % 3 == 0 else -1.0
		var lean := side * (0.052 + (variant % 4) * 0.024)
		var height: float = bike[3] if bike.size() > 3 else 0.15
		_household_bicycle(Vector3(place.x, height, place.y), deg_to_rad(bike[1]),
			colors[variant % colors.size()], variant % 3 != 2, lean)

	# Each cluster starts with three bikes squeezed together. Stagger the wheels
	# and reverse the middle bike so the neighboring handlebars can sit close.
	shared_bikes.clear()
	var shared_clusters := [
		[ # 启明书店东侧路缘（方便西侧技工学校片区扫码骑车）
			[Vector2(-50.85, -0.78), 72.0, BicycleStyle.HELLO],
			[Vector2(-50.48, -0.96), -110.0, BicycleStyle.MEITUAN],
			[Vector2(-50.10, -0.82), 68.0, BicycleStyle.HELLO],
		],
		[ # 春兰理发旁
			[Vector2(-42.65, -0.74), 70.0, BicycleStyle.HELLO],
			[Vector2(-42.29, -0.95), -114.0, BicycleStyle.MEITUAN],
			[Vector2(-41.91, -0.83), 64.0, BicycleStyle.HELLO],
			[Vector2(-40.86, -0.75), 73.0, BicycleStyle.MEITUAN],
		],
		[ # 蜜雪冰城门口的电线杆
			[Vector2(-22.03, -0.73), 65.0, BicycleStyle.HELLO],
			[Vector2(-21.68, -0.92), -110.0, BicycleStyle.MEITUAN],
			[Vector2(-21.29, -0.77), 73.0, BicycleStyle.MEITUAN],
			[Vector2(-20.37, -0.95), 70.0, BicycleStyle.HELLO],
		],
		[ # 老街水饺东侧
			[Vector2(9.30, -0.73), 66.0, BicycleStyle.MEITUAN],
			[Vector2(9.65, -0.95), -109.0, BicycleStyle.HELLO],
			[Vector2(10.03, -0.77), 74.0, BicycleStyle.MEITUAN],
			[Vector2(11.64, -0.96), -111.0, BicycleStyle.HELLO],
			[Vector2(12.57, -0.92), 68.0, BicycleStyle.MEITUAN],
		],
		[ # 华莱士旁
			[Vector2(20.61, -0.74), 74.0, BicycleStyle.MEITUAN],
			[Vector2(20.98, -0.90), -112.0, BicycleStyle.HELLO],
			[Vector2(21.36, -0.78), 67.0, BicycleStyle.MEITUAN],
			[Vector2(22.40, -0.90), 71.0, BicycleStyle.HELLO],
		],
		[ # 菜鸟驿站门外的路缘
			[Vector2(34.61, -0.73), 65.0, BicycleStyle.HELLO],
			[Vector2(34.98, -0.95), -106.0, BicycleStyle.MEITUAN],
			[Vector2(35.34, -0.79), 74.0, BicycleStyle.HELLO],
			[Vector2(33.66, -0.87), -111.0, BicycleStyle.MEITUAN],
		],
	]
	for cluster in shared_clusters:
		for i in range(cluster.size()):
			var bike: Array = cluster[i]
			var place: Vector2 = bike[0]
			var angle := deg_to_rad(bike[1])
			var lean := -signf(sin(angle)) * (0.043 + (i % 3) * 0.009)
			_shared_bicycle(Vector3(place.x, 0.15, place.y), angle, bike[2], lean)
			shared_bikes.append({
				"pos": place,
				"style": "hello" if bike[2] == BicycleStyle.HELLO else "meituan",
				"brand": "哈啰单车" if bike[2] == BicycleStyle.HELLO else "美团单车",
			})
	finish_section()


func _car(at: Vector3, color: Color, facing_yard: bool = false) -> void:
	var turn := PI / 2.0 if facing_yard else 0.0
	_car_body(at, color, turn)
	var radius := Vector2(0.91, 2.12) if facing_yard else Vector2(2.12, 0.91)
	solid(at.x - radius.x, at.x + radius.x, at.z - radius.y, at.z + radius.y)


func make_traffic_car(parent: Node3D, title: String, color: Color, wheels: Array[Node3D]) -> Node3D:
	begin_section(parent, title)
	_car_body(Vector3.ZERO, color, 0.0, true)
	for child in section.get_children():
		if child.name.begins_with("RollingWheel"):
			wheels.append(child as Node3D)
	finish_section()
	return section


func _car_body(at: Vector3, color: Color, turn: float, moving: bool = false) -> void:
	var basis := Basis(Vector3.UP, turn)
	var tone := ink("Car" + color.to_html(false), color, 5, 0.15)
	block(at + basis * Vector3(0, 0.60, 0), Vector3(4.14, 0.62, 1.69), tone, basis)
	block(at + basis * Vector3(0, 0.39, 0), Vector3(4.22, 0.12, 1.72), tones.metal, basis)
	block(at + basis * Vector3(-0.22, 1.00, 0), Vector3(2.59, 0.35, 1.57), tones.window, basis)
	block(at + basis * Vector3(-0.31, 1.33, 0), Vector3(1.62, 0.095, 1.43), tone, basis)
	for end in [-1, 1]:
		var x := -0.25 + 1.03 * float(end)
		block(at + basis * Vector3(x, 1.17, 0), Vector3(0.58, 0.06, 1.49), tones.window,
			basis * Basis(Vector3.BACK, -0.57 * end))
		for z in [-0.84, 0.84]:
			bar(at + basis * Vector3(x, 0.84, z), at + basis * Vector3(x - 0.29 * end, 1.32, z * 0.85), 0.055, tone)
	for z in [-0.84, 0.84]:
		block(at + basis * Vector3(-0.33, 1.11, z), Vector3(0.067, 0.39, 0.042), tone, basis)
		block(at + basis * Vector3(1.19, 0.89, z * 1.13), Vector3(0.23, 0.12, 0.11), tone, basis)
		for x in [-1.34, 1.40]:
			var tire := CylinderMesh.new()
			tire.height = 0.19
			tire.top_radius = 0.31
			tire.bottom_radius = 0.31
			tire.radial_segments = 16
			var wheel := primitive(tire, at + basis * Vector3(x, 0.32, z), tones.rubber, Vector3(PI * 0.5, turn, 0))
			var hub := tire.duplicate() as CylinderMesh
			hub.top_radius = 0.20
			hub.bottom_radius = 0.20
			hub.height = 0.035
			var rim := primitive(hub, at + basis * Vector3(x, 0.32, z * 1.12), tones.hub, wheel.rotation)
			if moving:
				wheel.name = "RollingWheel%d%d" % [int(x > 0.0), int(z > 0.0)]
				rim.reparent(wheel)
				var bolt := BoxMesh.new()
				bolt.size = Vector3(0.025, 0.015, 0.097)
				for i in range(5):
					var angle := i * TAU / 5.0
					var spoke := MeshInstance3D.new()
					spoke.mesh = bolt
					spoke.material_override = materials[tones.black]
					spoke.position = rim.position + Vector3(sin(angle) * 0.113, signf(z) * 0.023, cos(angle) * 0.113)
					spoke.rotation.y = angle
					wheel.add_child(spoke)
		block(at + basis * Vector3(2.075, 0.65, z * 0.74), Vector3(0.031, 0.15, 0.26), tones.paper, basis)
		block(at + basis * Vector3(-2.075, 0.65, z * 0.74), Vector3(0.031, 0.14, 0.24), tones.red, basis)
	if moving:
		for end in [-1.0, 1.0]:
			block(Vector3(end * 2.10, 0.45, 0), Vector3(0.085, 0.13, 1.49), tones.black)
			block(Vector3(end * 2.151, 0.52, 0), Vector3(0.012, 0.119, 0.314), tones.blue)
		for z in [-0.858, 0.858]:
			bar(Vector3(-1.83, 0.728, z), Vector3(1.72, 0.728, z), 0.024, tones.black)
			for x in [-0.66, 0.63]:
				block(Vector3(x, 0.807, z), Vector3(0.168, 0.024, 0.036), tones.metal)


func _street_utilities() -> void:
	begin_section(self, "StreetUtilities")
	var poles := [-47.6, -22.9, 19.6, 45.1]
	var cable_height := 6.81
	for x in poles:
		block(Vector3(x, 3.58, -0.49), Vector3(0.18, 6.93, 0.18), tones.curb)
		block(Vector3(x, 0.56, -0.49), Vector3(0.20, 0.77, 0.20), tones.cream)
		bar(Vector3(x - 0.37, cable_height - 0.035, -0.49),
			Vector3(x + 0.38, cable_height - 0.035, -0.49), 0.063, tones.black)
		solid(x - 0.12, x + 0.12, -0.61, -0.37)
	for i in range(poles.size() - 1):
		for z in [-0.40, -0.66]:
			var previous := Vector3(poles[i], cable_height, z)
			for step in range(1, 20):
				var t := step / 19.0
				var next := Vector3(lerpf(poles[i], poles[i + 1], t), cable_height - sin(t * PI) * 0.69, z)
				bar(previous, next, 0.021, tones.black)
				previous = next
	for x in [-43.4, -21.2, 12.8, 43.4]:
		var foot := Vector3(x, 0.15, 9.13)
		bar(foot, foot + Vector3(0, 4.83, 0), 0.087, tones.metal)
		bar(foot + Vector3(0, 4.83, 0), foot + Vector3(0.07, 5.16, -1.15), 0.066, tones.metal)
		block(foot + Vector3(0.07, 5.17, -1.17), Vector3(0.29, 0.094, 0.47), tones.paper)
	finish_section()


func _delivery_van(at: Vector3) -> void:
	var shell := ink("VanOxidizedPaint", Color("#847e72"), 5, 0.30)
	var seams := ink("VanDoorSeams", Color("#45423c"), 5, 0.22)
	block(at + Vector3(-0.55, 1.10, 0), Vector3(2.98, 1.56, 1.72), shell)
	block(at + Vector3(1.36, 0.66, 0), Vector3(1.09, 0.67, 1.70), shell)
	block(at + Vector3(1.23, 1.24, 0), Vector3(0.77, 0.63, 1.61), tones.window)
	block(at + Vector3(-0.17, 1.92, 0), Vector3(3.74, 0.16, 1.72), shell)
	block(at + Vector3(1.65, 1.32, 0), Vector3(0.62, 0.077, 1.55), tones.window, Basis(Vector3.BACK, -1.05))
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.872
		block(at + Vector3(0.68, 1.34, z), Vector3(0.051, 1.09, 0.035), seams)
		block(at + Vector3(-0.69, 1.06, z), Vector3(0.037, 1.42, 0.035), seams)
		block(at + Vector3(-1.37, 1.38, z), Vector3(0.55, 0.52, 0.036), tones.window)
		block(at + Vector3(0.13, 1.16, z + float(side) * 0.025), Vector3(0.16, 0.035, 0.067), seams)
		block(at + Vector3(1.47, 1.18, z + float(side) * 0.16), Vector3(0.095, 0.114, 0.212), seams)
		for x in [-1.34, 1.19]:
			var tire := CylinderMesh.new()
			tire.top_radius = 0.31
			tire.bottom_radius = 0.31
			tire.height = 0.20
			tire.radial_segments = 12
			primitive(tire, at + Vector3(x, 0.31, z), tones.rubber, Vector3(PI * 0.5, 0, 0))
			var hub := tire.duplicate() as CylinderMesh
			hub.top_radius = 0.16
			hub.bottom_radius = 0.16
			hub.height = 0.045
			primitive(hub, at + Vector3(x, 0.31, z * 1.12), tones.hub, Vector3(PI * 0.5, 0, 0))
		block(at + Vector3(1.929, 0.70, z * 0.68), Vector3(0.025, 0.14, 0.254), tones.paper)
		block(at + Vector3(-2.056, 0.78, z * 0.86), Vector3(0.031, 0.25, 0.13), tones.red)
	block(at + Vector3(1.97, 0.43, 0), Vector3(0.19, 0.16, 1.79), seams)
	block(at + Vector3(-2.07, 0.43, 0), Vector3(0.16, 0.15, 1.78), seams)
	solid(at.x - 2.16, at.x + 2.08, at.z - 0.95, at.z + 0.95)


func _street_wear() -> void:
	begin_section(self, "WornStreetDetails")
	var crack := ink("CrackedTar", Color("#494b49"), 3, 0.22)
	var scrap := ink("DiscardedPaper", Color("#aca596"), 6, 0.34)
	var dark_paper := ink("SoiledCardboard", Color("#706353"), 6, 0.33)
	for at in [
		Vector2(-40.0, 0.37), Vector2(-20.9, 0.55), Vector2(-12.8, 0.43),
		Vector2(-6.23, 1.02), Vector2(7.90, 1.16), Vector2(20.34, 1.73), Vector2(36.70, 0.38)
	]:
		var last := Vector3(at.x, 0.005, at.y)
		for i in range(random.randi_range(3, 6)):
			var next := last + Vector3(random.randf_range(0.16, 0.44), 0, random.randf_range(-0.13, 0.28))
			bar(last, next, random.randf_range(0.007, 0.014), crack)
			if i == 2:
				bar(last, last + Vector3(-0.095, 0, 0.26), 0.009, crack)
			last = next
	for group in [Vector2(-33.7, -0.37), Vector2(-21.52, -1.26), Vector2(-9.77, -0.35),
			Vector2(7.19, -1.58), Vector2(20.42, -0.50), Vector2(-25.09, 11.56)]:
		for i in range(9):
			var at := Vector3(group.x + random.randf_range(-0.55, 0.55), 0.165,
				group.y + random.randf_range(-0.31, 0.31))
			var stretch := random.randf_range(0.06, 0.21)
			block(at, Vector3(stretch, 0.014, stretch * random.randf_range(0.42, 1.20)),
				scrap if i % 3 != 0 else dark_paper, Basis(Vector3.UP, random.randf_range(-PI, PI)))
	for at in [Vector2(-14.55, -4.04), Vector2(37.54, -4.08), Vector2(-31.91, -4.08)]:
		var bottom := Vector3(at.x, 0.32, at.y)
		block(bottom, Vector3(0.47, 0.34, 0.39), dark_paper, Basis(Vector3.UP, 0.03))
		block(bottom + Vector3(0.06, 0.27, -0.02), Vector3(0.28, 0.21, 0.26),
			tones.wood, Basis(Vector3.UP, -0.08))
		block(bottom + Vector3(-0.02, 0.11, 0.201), Vector3(0.14, 0.056, 0.014), scrap)
		solid(at.x - 0.25, at.x + 0.25, at.y - 0.21, at.y + 0.21)
	finish_section()


func _far_side_context() -> void:
	# Old placeholder blocks behind 兴华小区 have been replaced by proper 3号楼 / 4号楼 residential blocks.
	pass


func _courtyard_amenities() -> void:
	begin_section(self, "XinghuaCourtyardAmenities")
	var y0 := 0.071
	var shed_roof := ink("CourtyardShedBlue", Color("#475d70"), 5, 0.19)
	var board_green := ink("CourtyardBoardGreen", Color("#3b5c4d"), 5, 0.18)
	var sort_green := ink("BinKitchenGreen", Color("#4a7048"), 5, 0.20)
	var sort_blue := ink("BinRecycleBlue", Color("#3e5f80"), 5, 0.20)
	var sort_red := ink("BinHazardRed", Color("#9a443c"), 5, 0.20)
	var sort_gray := ink("BinOtherGray", Color("#595b59"), 5, 0.22)
	var charge_yellow := ink("ChargerBoxYellow", Color("#c7a246"), 5, 0.18)
	var quilt_a := ink("CourtyardQuiltA", Color("#9e6b62"), 6, 0.28)
	var quilt_b := ink("CourtyardQuiltB", Color("#6b7f8a"), 6, 0.28)
	var quilt_c := ink("CourtyardQuiltC", Color("#b89c6f"), 6, 0.28)
	var lamp_glow := ink("CourtyardLampGlow", Color("#efe2bd"), 0, 0.08)

	# 1. Covered E-Bike Charging Shed (非机动车充电棚) along west courtyard edge
	var sx0 := -32.6
	var sx1 := -21.8
	var sz0 := -20.4
	var sz1 := -17.3
	var scx := (sx0 + sx1) * 0.5
	var scz := (sz0 + sz1) * 0.5
	# Raised concrete floor pad
	span(sx0 - 0.15, sx1 + 0.15, y0, y0 + 0.06, sz0 - 0.15, sz1 + 0.15, tones.curb)
	# Steel posts (front taller than back for rainwater slope)
	for px in [sx0 + 0.22, scx - 1.8, scx + 1.8, sx1 - 0.22]:
		bar(Vector3(px, y0 + 0.06, sz0 + 0.15), Vector3(px, y0 + 2.48, sz0 + 0.15), 0.055, tones.metal)
		bar(Vector3(px, y0 + 0.06, sz1 - 0.15), Vector3(px, y0 + 2.18, sz1 - 0.15), 0.055, tones.metal)
		bar(Vector3(px, y0 + 2.46, sz0 + 0.15), Vector3(px, y0 + 2.16, sz1 - 0.15), 0.048, tones.metal)
	# Sloped corrugated metal roof
	block(Vector3(scx, y0 + 2.36, scz), Vector3(sx1 - sx0 + 0.55, 0.08, sz1 - sz0 + 0.55),
		shed_roof, Basis(Vector3.RIGHT, 0.095))
	# Back horizontal rail & 6 yellow/green charging boxes
	span(sx0 + 0.15, sx1 - 0.15, y0 + 0.06, y0 + 1.55, sz1 - 0.10, sz1 - 0.02, tones.metal)
	bar(Vector3(sx0 + 0.25, y0 + 1.12, sz1 - 0.16), Vector3(sx1 - 0.25, y0 + 1.12, sz1 - 0.16), 0.04, tones.black)
	for i in range(6):
		var bx := lerpf(sx0 + 1.1, sx1 - 1.1, float(i) / 5.0)
		block(Vector3(bx, y0 + 1.14, sz1 - 0.20), Vector3(0.24, 0.30, 0.10), charge_yellow)
		block(Vector3(bx, y0 + 1.14, sz1 - 0.255), Vector3(0.16, 0.10, 0.012), tones.black)
	# Fascia header facing north into the courtyard (-z)
	block(Vector3(scx, y0 + 2.32, sz0 + 0.06), Vector3(4.6, 0.34, 0.07), tones.blue)
	text_front("非机动车充电棚 · 严禁飞线充电", Vector3(scx, y0 + 2.32, sz0 + 0.015), 0.165, Color("#eee8d8"), PI)
	# Parked scooters & bicycle neatly inside the shed
	_step_through_ebike(Vector3(-31.1, y0 + 0.06, -18.85), deg_to_rad(175.0), Color("#7e918a"))
	_classic_scooter(Vector3(-29.2, y0 + 0.06, -18.80), deg_to_rad(184.0), Color("#cfc9bc"))
	_step_through_ebike(Vector3(-26.8, y0 + 0.06, -18.90), deg_to_rad(178.0), Color("#8c7c72"))
	_household_bicycle(Vector3(-24.2, y0 + 0.06, -18.85), deg_to_rad(172.0), Color("#677d70"), true, 0.06)
	solid(sx0 - 0.15, sx1 + 0.15, sz1 - 0.28, sz1 + 0.15)

	# 2. Compound Property Bulletin Board (兴华小区物业公告栏) facing south toward main entrance
	var bbx := -7.6
	var bbz := -24.15
	for sx in [-1.52, 1.52]:
		bar(Vector3(bbx + sx, y0, bbz), Vector3(bbx + sx, y0 + 2.36, bbz), 0.062, board_green)
	block(Vector3(bbx, y0 + 2.40, bbz), Vector3(3.46, 0.10, 0.72), board_green)
	block(Vector3(bbx, y0 + 2.15, bbz + 0.06), Vector3(3.12, 0.28, 0.08), board_green)
	text_front("兴华小区物业公告栏", Vector3(bbx, y0 + 2.15, bbz + 0.112), 0.155, Color("#f2e8ce"))
	block(Vector3(bbx, y0 + 1.38, bbz), Vector3(2.96, 1.24, 0.12), tones.cream)
	block(Vector3(bbx, y0 + 1.38, bbz + 0.064), Vector3(2.84, 1.12, 0.016), tones.paper)
	for i in range(4):
		var px := bbx - 1.02 + float(i) * 0.68
		block(Vector3(px, y0 + 1.54, bbz + 0.078), Vector3(0.54, 0.44, 0.008), tones.cream if i % 2 == 0 else tones.yellow)
		block(Vector3(px, y0 + 1.06, bbz + 0.078), Vector3(0.54, 0.36, 0.008), tones.cream)
	text_front("物业公示", Vector3(bbx - 1.02, y0 + 1.66, bbz + 0.088), 0.068, Color("#4a3d34"))
	text_front("停水通知", Vector3(bbx - 0.34, y0 + 1.66, bbz + 0.088), 0.068, Color("#7c3329"))
	text_front("防诈提醒", Vector3(bbx + 0.34, y0 + 1.66, bbz + 0.088), 0.068, Color("#35526c"))
	text_front("业委会", Vector3(bbx + 1.02, y0 + 1.66, bbz + 0.088), 0.068, Color("#3f5946"))
	solid(bbx - 1.62, bbx + 1.62, bbz - 0.25, bbz + 0.25)

	# 3. Garbage Sorting Pavilion (生活垃圾分类投放点) on east courtyard side
	var gx0 := 20.4
	var gx1 := 25.4
	var gz0 := -20.1
	var gz1 := -17.6
	var gcx := (gx0 + gx1) * 0.5
	var gcz := (gz0 + gz1) * 0.5
	span(gx0 - 0.12, gx1 + 0.12, y0, y0 + 0.07, gz0 - 0.12, gz1 + 0.12, tones.curb)
	for px in [gx0 + 0.16, gx1 - 0.16]:
		for pz in [gz0 + 0.16, gz1 - 0.16]:
			bar(Vector3(px, y0 + 0.07, pz), Vector3(px, y0 + 2.38, pz), 0.055, board_green)
	block(Vector3(gcx, y0 + 2.42, gcz), Vector3(gx1 - gx0 + 0.45, 0.10, gz1 - gz0 + 0.42),
		board_green, Basis(Vector3.RIGHT, 0.06))
	span(gx0 + 0.15, gx1 - 0.15, y0 + 0.07, y0 + 1.65, gz1 - 0.14, gz1 - 0.06, tones.cream)
	block(Vector3(gcx, y0 + 2.18, gz0 + 0.08), Vector3(4.5, 0.34, 0.08), board_green)
	text_front("生活垃圾分类投放点", Vector3(gcx, y0 + 2.18, gz0 + 0.032), 0.175, Color("#f2ead6"), PI)
	var bin_mats := [sort_green, sort_blue, sort_red, sort_gray]
	var bin_labels := ["厨余", "可回收", "有害", "其他"]
	for i in range(4):
		var bx := lerpf(gx0 + 0.78, gx1 - 0.78, float(i) / 3.0)
		var bmat: String = bin_mats[i]
		var blabel: String = bin_labels[i]
		block(Vector3(bx, y0 + 0.52, gcz + 0.18), Vector3(0.62, 0.88, 0.58), bmat)
		block(Vector3(bx, y0 + 0.99, gcz + 0.18), Vector3(0.66, 0.08, 0.62), tones.black)
		text_front(blabel, Vector3(bx, y0 + 0.64, gcz - 0.125), 0.115, Color("#f0ebd8"), PI)
	solid(gx0 - 0.12, gx1 + 0.12, gz0 - 0.05, gz1 + 0.12)

	# 4. Public Clothes-Drying Racks (公共晾衣架 & 晒被子) in sunny courtyard pockets
	var racks := [Vector2(-18.4, -24.05), Vector2(29.2, -24.05)]
	for r_idx in range(racks.size()):
		var rp: Vector2 = racks[r_idx]
		for sx in [-1.55, 1.55]:
			bar(Vector3(rp.x + sx, y0, rp.y), Vector3(rp.x + sx, y0 + 1.88, rp.y), 0.036, tones.metal)
			bar(Vector3(rp.x + sx, y0 + 1.86, rp.y - 0.34), Vector3(rp.x + sx, y0 + 1.86, rp.y + 0.34), 0.030, tones.metal)
		for dz in [-0.30, 0.0, 0.30]:
			bar(Vector3(rp.x - 1.55, y0 + 1.86, rp.y + dz), Vector3(rp.x + 1.55, y0 + 1.86, rp.y + dz), 0.018, tones.hub)
		# Draped airing quilt + folded garment
		var qmat: String = quilt_a if r_idx == 0 else quilt_b
		block(Vector3(rp.x - 0.45, y0 + 1.38, rp.y), Vector3(1.18, 0.96, 0.09), qmat)
		block(Vector3(rp.x + 0.78, y0 + 1.48, rp.y + 0.30), Vector3(0.58, 0.74, 0.05), quilt_c)
		solid(rp.x - 1.62, rp.x + 1.62, rp.y - 0.38, rp.y + 0.38)

	# 5. Wooden Courtyard Benches near shade trees (facing south)
	for bpos in [Vector2(-11.4, -24.2), Vector2(11.4, -24.2)]:
		block(Vector3(bpos.x, y0 + 0.44, bpos.y), Vector3(1.68, 0.08, 0.44), tones.wood)
		block(Vector3(bpos.x, y0 + 0.78, bpos.y - 0.19), Vector3(1.68, 0.28, 0.06), tones.wood)
		for sx in [-0.68, 0.68]:
			block(Vector3(bpos.x + sx, y0 + 0.24, bpos.y), Vector3(0.08, 0.46, 0.40), tones.black)
			bar(Vector3(bpos.x + sx, y0 + 0.44, bpos.y - 0.18), Vector3(bpos.x + sx, y0 + 0.88, bpos.y - 0.20), 0.032, tones.black)
		solid(bpos.x - 0.88, bpos.x + 0.88, bpos.y - 0.28, bpos.y + 0.26)

	# 6. Courtyard Lamp Posts (庭院路灯)
	for lpos in [Vector2(-5.3, -21.8), Vector2(5.3, -21.8), Vector2(-21.2, -23.6), Vector2(21.2, -23.6)]:
		bar(Vector3(lpos.x, y0, lpos.y), Vector3(lpos.x, y0 + 3.55, lpos.y), 0.055, tones.black)
		block(Vector3(lpos.x, y0 + 0.20, lpos.y), Vector3(0.24, 0.36, 0.24), tones.metal)
		block(Vector3(lpos.x, y0 + 3.68, lpos.y), Vector3(0.26, 0.34, 0.26), lamp_glow)
		block(Vector3(lpos.x, y0 + 3.88, lpos.y), Vector3(0.38, 0.07, 0.38), tones.black)
		solid(lpos.x - 0.16, lpos.x + 0.16, lpos.y - 0.16, lpos.y + 0.16)

	finish_section()
