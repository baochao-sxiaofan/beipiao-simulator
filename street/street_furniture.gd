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
		"wood": ink("BenchWood", Color("#8a6648"), 5, 0.28),
		"trunk": ink("TreeBark", Color("#787061"), 16, 0.40),
		"rubber": ink("Rubber", Color("#41423f"), 0, 0.27),
		"hub": ink("WheelHubs", Color("#999b98"), 9),
		"bin_blue": ink("StreetBinBlue", Color("#3a5a78"), 5, 0.22),
		"bin_green": ink("StreetBinGreen", Color("#3b5d47"), 5, 0.22),
		"rail": ink("StreetBollardRed", Color("#b8332a"), 5, 0.16),
		"bollard_band": ink("StreetBollardWhiteBand", Color("#eceae2"), 0, 0.10)
	}
	_road_and_courtyard()
	_gate()
	_bus_stop(-24.85, 11.40)
	_plantings()
	_parked_vehicles()
	_courtyard_amenities()
	_roast_cart()
	_street_utilities()
	_street_wear()
	_far_side_context()


func _add_ground_slab(chunks: Dictionary, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, key: String) -> void:
	const CHUNK_W := 16.0
	var ci0 := floori(x0 / CHUNK_W)
	var ci1 := ceili(x1 / CHUNK_W) - 1
	for ci in range(ci0, ci1 + 1):
		var sx0 := maxf(x0, float(ci) * CHUNK_W)
		var sx1 := minf(x1, float(ci + 1) * CHUNK_W)
		if sx1 - sx0 <= 0.002:
			continue
		if not chunks.has(ci):
			chunks[ci] = []
		(chunks[ci] as Array).append([sx0, sx1, y0, y1, z0, z1, key])


func _add_curb_slab(curb_chunks: Dictionary, x0: float, x1: float, cross_min: float, cross_max: float,
		y_bot: float, y_top: float, road_side_sign: float, ramp_start: bool = false,
		ramp_end: bool = false, warn_key: String = "", dark_key: String = "") -> void:
	const CHUNK_W := 16.0
	var ci0 := floori(x0 / CHUNK_W)
	var ci1 := ceili(x1 / CHUNK_W) - 1
	for ci in range(ci0, ci1 + 1):
		var sx0 := maxf(x0, float(ci) * CHUNK_W)
		var sx1 := minf(x1, float(ci + 1) * CHUNK_W)
		if sx1 - sx0 <= 0.02:
			continue
		if not curb_chunks.has(ci):
			curb_chunks[ci] = []
		(curb_chunks[ci] as Array).append([
			sx0, sx1, cross_min, cross_max, y_bot, y_top, road_side_sign,
			ramp_start, ramp_end, x0, x1, warn_key, dark_key
		])


func _road_and_courtyard() -> void:
	var chunks: Dictionary = {}
	var curb_chunks: Dictionary = {}
	var west_end := Layout.ROAD_END_WEST
	var wr_w := Layout.WEST_ROAD_WEST
	var wr_e := Layout.WEST_ROAD_EAST
	_add_ground_slab(chunks, west_end - 4.0, Layout.ROAD_END_EAST + 5.0, -0.40, -0.09,
		Layout.BRANCH_END_NORTH - 5.0, Layout.RIVER_NORTH_EDGE, tones.grit)
	_add_ground_slab(chunks, west_end - 4.0, Layout.ROAD_END_EAST + 5.0, -0.40, -0.09,
		Layout.RIVER_SOUTH_EDGE, Layout.BRANCH_END_SOUTH + 5.0, tones.grit)
	_add_ground_slab(chunks, Layout.JUNCTION_WEST - 2.42, Layout.ROAD_END_EAST + 5.0, -0.40, -0.09,
		Layout.RIVER_NORTH_EDGE, Layout.RIVER_SOUTH_EDGE, tones.grit)
	var north := Layout.ROAD_NORTH_EDGE
	var south := Layout.ROAD_SOUTH_EDGE
	var gate := Layout.DRIVEWAY_HALF_WIDTH
	var walk_back := Layout.SIDEWALK_BACK_EDGE
	_add_ground_slab(chunks, west_end, Layout.ROAD_END_EAST, -0.15, 0.00, north, south, tones.road)
	# The pavers end at the old residential lanes. Their forecourts are poured concrete.
	var east := Layout.JUNCTION_EAST
	var road_end := Layout.ROAD_END_EAST
	var village_north := 65.75
	var village_south := 90.00
	var south_walk := [Vector2(west_end, wr_w), Vector2(wr_e, Layout.JUNCTION_WEST), Vector2(east, village_south)]
	var north_walk := [Vector2(west_end, wr_w), Vector2(wr_e + 5.80, -gate), Vector2(gate, Layout.JUNCTION_WEST), Vector2(east, village_north)]
	for side in south_walk:
		_add_ground_slab(chunks, side.x, side.y, -0.07, 0.15, south, 15.85, tones.paving)
	for side in north_walk:
		_add_ground_slab(chunks, side.x, side.y, -0.06, 0.15, walk_back, north, tones.paving)
	var village_road := Layout.VILLAGE_ROAD
	for side: Vector2 in [Vector2(village_north, village_road.position.x), Vector2(village_road.end.x, road_end)]:
		_add_ground_slab(chunks, side.x, side.y, -0.06, 0.15, walk_back - 0.35, north - 1.12, tones.village_walk)
		_add_ground_slab(chunks, side.x, side.y, -0.06, 0.15, north - 1.12, north, tones.paving)
		_add_curb_slab(curb_chunks, side.x, side.y, north - 0.22, north, 0.015, 0.160, 1.0,
			side.x > 80.0, side.y < 92.0, tones.yellow, tones.black)
	_add_ground_slab(chunks, village_south, road_end, -0.07, 0.15, south, south + 1.36, tones.paving)
	_add_ground_slab(chunks, village_south, road_end, -0.07, 0.15, south + 1.36, 15.85, tones.village_walk)
	for x: float in [69.3, 73.08, 76.66, 81.46, 85.90, 99.83, 104.59, 108.92, 113.51, 118.1, 122.4, 127.24, 131.66]:
		_add_ground_slab(chunks, x, x + 0.018, 0.15, 0.152, walk_back - 0.35, north - 1.12, tones.village_joint)
	for side_idx in range(3):
		var side: Vector2 = [Vector2(west_end, wr_w), Vector2(wr_e, Layout.JUNCTION_WEST), Vector2(east, road_end)][side_idx]
		_add_curb_slab(curb_chunks, side.x, side.y, south, south + 0.20, 0.015, 0.160, -1.0,
			side_idx > 0, side_idx < 2, tones.yellow, tones.black)
	for n_idx in range(4):
		var side: Vector2 = north_walk[n_idx]
		var r_s := n_idx in [1, 2, 3]
		var r_e := n_idx in [0, 1, 2]
		var w_k: String = tones.yellow if n_idx in [1, 2] else ""
		_add_curb_slab(curb_chunks, side.x, side.y, north - 0.22, north, 0.015, 0.160, 1.0,
			r_s, r_e, w_k, tones.black)
	# Expanded 兴华小区 four-building courtyard concrete apron, central axis, and green strips (shifted -1.60m Z)
	_add_ground_slab(chunks, -gate, gate, -0.08, 0.069, -40.1, north + 0.006, tones.court)
	_add_ground_slab(chunks, -45.5, 45.5, -0.08, 0.071, -28.4, -18.0, tones.court)
	_add_ground_slab(chunks, -42.0, -7.2, -0.02, 0.085, -27.8, -26.2, tones.garden)
	_add_ground_slab(chunks, 7.2, 42.0, -0.02, 0.085, -27.8, -26.2, tones.garden)
	for ci in chunks:
		begin_section(self, "GroundChunk_%d" % int(ci))
		for s in chunks[ci]:
			span(float(s[0]), float(s[1]), float(s[2]), float(s[3]), float(s[4]), float(s[5]), String(s[6]))
		if curb_chunks.has(ci):
			for c in curb_chunks[ci]:
				emit_curb_run(float(c[0]), float(c[1]), float(c[2]), float(c[3]),
					float(c[4]), float(c[5]), float(c[6]), true, tones.curb,
					bool(c[7]), bool(c[8]), float(c[9]), float(c[10]),
					String(c[11]), String(c[12]))
		finish_section()
	begin_section(self, "RoadCurbsAndCourtyard")
	# Stone driveway & zebra-crossing corner bollards anchoring curb ends
	for bx: float in [-gate - 0.36, gate + 0.36, -12.35, -8.85]:
		var bz := north - 0.34
		var b_post := CylinderMesh.new()
		b_post.top_radius = 0.068
		b_post.bottom_radius = 0.082
		b_post.height = 0.62
		b_post.radial_segments = 12
		primitive(b_post, Vector3(bx, 0.15 + 0.31, bz), tones.curb)
		tube(Vector3(bx, 0.15 + 0.47, bz), Vector3(bx, 0.15 + 0.53, bz), 0.145, tones.yellow)
		solid(bx - 0.11, bx + 0.11, bz - 0.11, bz + 0.11)
	for north_run: Vector2 in [
		Vector2(-81.5, -14.8),
		Vector2(-8.2, -5.2),
		Vector2(5.2, 21.0),
		Vector2(24.2, 46.5),
		Vector2(east + 0.5, 65.3),
		Vector2(98.2, 134.0)
	]:
		build_guardrail_run(north_run.x, north_run.y, north - 0.14, tones.rail, tones.black, tones.bollard_band, 0.15)
	for south_run: Vector2 in [
		Vector2(-85.0, -28.4),
		Vector2(-21.2, -13.0),
		Vector2(-8.2, 18.0),
		Vector2(21.2, 46.5),
		Vector2(east + 0.5, 65.3),
		Vector2(98.2, 134.0)
	]:
		build_guardrail_run(south_run.x, south_run.y, south + 0.14, tones.rail, tones.black, tones.bollard_band, 0.15)
	for i in range(85):
		var x := -116.0 + i * 3.0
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
	span(-89.0, -10.7, 0.147, 0.163, 14.55, 14.745, tones.yellow)
	span(-9.0, 43.6, 0.147, 0.163, 14.55, 14.745, tones.yellow)
	# Courtyard parking lines tucked neatly along the 1号/2号楼 rear curb
	for i in range(10):
		var x := -34.0 + i * 5.25
		if absf(x) < 6.5:
			continue
		span(x, x + 0.054, 0.077, 0.087, -22.6, -19.4, tones.paper)
	finish_section()


func _drain(at: Vector3) -> void:
	# Recessed granite catch-basin rim + iron frame + 7 cast-iron drainage ribs
	block(at - Vector3(0, 0.004, 0), Vector3(0.58, 0.014, 0.42), tones.curb)
	block(at, Vector3(0.49, 0.022, 0.34), tones.black)
	for i in range(7):
		block(at + Vector3(-0.185 + i * 0.062, 0.017, 0.0), Vector3(0.024, 0.018, 0.28), tones.metal)
	block(at + Vector3(0.0, 0.017, 0.0), Vector3(0.42, 0.016, 0.024), tones.metal)


func _gate() -> void:
	begin_section(self, "XinghuaCompoundEntrance")
	var z := -6.72
	for x in [-4.56, 4.51]:
		rounded_block(Vector3(x, 1.33, z), Vector3(0.64, 2.66, 0.78), 0.026, tones.cream)
		rounded_block(Vector3(x, 2.65, z), Vector3(0.75, 0.145, 0.89), 0.024, tones.curb)
		solid(x - 0.37, x + 0.37, z - 0.41, z + 0.42)
	text_front("兴\n华\n小\n区", Vector3(-4.56, 1.40, z + 0.405), 0.285, Color("#733f35"))
	for i in range(5):
		var x := -4.11 + i * 0.31
		var depth := z - 0.04 * (i % 2)
		bar(Vector3(x, 0.16, depth), Vector3(x, 1.47, depth), 0.039, tones.black)
		bar(Vector3(x, 0.22, depth), Vector3(x + 0.29, 1.44, depth - 0.035), 0.031, tones.metal)
		bar(Vector3(x, 1.42, depth), Vector3(x + 0.29, 0.24, depth - 0.035), 0.031, tones.metal)
	solid(-4.16, -2.57, z - 0.14, z + 0.13)
	span(2.15, 4.04, 0.10, 2.27, -10.65, -8.74, tones.cream)
	span(2.05, 4.14, 2.25, 2.41, -10.82, -8.62, tones.metal)
	span(2.34, 3.87, 0.91, 1.96, -8.739, -8.707, tones.window)
	span(2.14, 2.166, 0.92, 1.92, -10.45, -8.95, tones.window)
	block(Vector3(3.05, 1.46, -8.680), Vector3(0.046, 1.04, 0.043), tones.metal)
	block(Vector3(3.05, 1.46, -8.673), Vector3(1.62, 0.040, 0.045), tones.metal)
	solid(2.10, 4.10, -10.67, -8.70)
	rounded_block(Vector3(1.72, 0.50, -8.47), Vector3(0.31, 0.83, 0.37), 0.028, tones.yellow)
	var barrier_base := Vector3(1.70, 1.01, -8.50)
	var barrier_dir := Vector3(-0.60, 0.80, 0.0)
	for i in range(8):
		bar(barrier_base + barrier_dir * (i * 0.48), barrier_base + barrier_dir * ((i + 1) * 0.48),
			0.078, tones.paper if i % 2 == 0 else tones.red)
	for i in range(13):
		block(Vector3(-2.6 + i * 0.34, 0.09, -7.42), Vector3(0.33, 0.048, 0.19),
			tones.yellow if i % 2 == 0 else tones.black)
	for i in range(7):
		block(Vector3(4.14, 0.52, -6.92 - i * 0.25), Vector3(0.027, 0.75, 0.029), tones.black)
	bar(Vector3(4.14, 0.93, -6.92), Vector3(4.14, 0.93, -8.42), 0.045, tones.metal)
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
	build_slatted_bench(Vector3(x - 0.30, 0.15, z - 0.16), PI, tones.wood, tones.black, false)
	block(Vector3(x + 1.90, 1.53, z - 0.60), Vector3(0.77, 1.65, 0.09), tones.blue)
	block(Vector3(x + 1.90, 1.48, z - 0.548), Vector3(0.65, 1.32, 0.023), tones.paper)
	for i in range(9):
		block(Vector3(x + 1.90, 1.88 - i * 0.103, z - 0.533), Vector3(0.53, 0.016, 0.009), tones.metal)
	text_front("公交线路", Vector3(x + 1.90, 2.14, z - 0.513), 0.106, Color("#494a43"))
	build_corner_trash_bin(Vector3(x + 3.45, 0.15, z + 0.36), PI, tones.bin_blue, tones.bin_green, tones.black, tones.metal)
	solid(x - 1.68, x + 1.12, z - 0.40, z + 0.07)
	finish_section()


func _plantings() -> void:
	begin_section(self, "PlaneTreesAndCourtyardPlanting")
	var leaves: Array[String] = []
	for i in range(5):
		leaves.append(foliage_card_material("Leaves%d" % i, Color(["#525f49", "#59654c", "#626c53", "#727951", "#485844"][i])))
	var foliage: Dictionary = {}
	for leaf in leaves:
		foliage[leaf] = []
	for at in [
		Vector2(-92.4, -31.1), Vector2(-92.4, -38.8), Vector2(-48.59, -0.89), Vector2(-32.47, -0.82),
		Vector2(-16.73, -0.81), Vector2(-11.75, -0.66), Vector2(10.79, -0.96), Vector2(25.82, -0.85),
		Vector2(37.41, -1.03), Vector2(49.02, -0.94), Vector2(-81.0, 14.02), Vector2(-59.5, 14.02),
		Vector2(-41.1, 14.09), Vector2(-12.9, 13.97), Vector2(18.0, 14.01), Vector2(43.1, 13.94),
		Vector2(-4.0, -14.82), Vector2(3.9, -15.8), Vector2(-24.5, -26.7), Vector2(-9.5, -26.7),
		Vector2(9.5, -26.7), Vector2(24.5, -26.7)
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
	return build_leaf_spray_mesh(2287)


func _tree(at: Vector2, leaves: Array[String], foliage: Dictionary, height: float) -> void:
	build_organic_tree(at, height, leaves, foliage, tones.trunk, random, 0.16, tones.grit, tones.curb)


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
		[Vector2(96.82, -32.70), -18.0, false, "#99776b", Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(96.74, -13.65), -49.0, true, "#939f8a", Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(88.18, -24.62), 24.0, true, "#99918a", Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(97.04, -30.28), -28.0, false, "#88867e", Layout.VILLAGE_SHOULDER_HEIGHT],
	]
	for vehicle in scooters:
		var place: Vector2 = vehicle[0]
		if place.y > -1.2 and place.y < -0.5:
			place.y -= 0.42
		elif absf(place.y - 9.60) < 0.15:
			place.y += 0.50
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
	_car(Vector3(-12.8, 0.08, -21.2), Color("#888d83"), true)
	_car(Vector3(13.2, 0.08, -21.2), Color("#a49c8d"), true)
	finish_section()
	_parked_bicycles()


func _parked_bicycles() -> void:
	begin_section(self, "ParkedBicycles")
	var household := [
		[Vector2(-43.74, -0.68), 63.0, 0],
		[Vector2(-35.84, -0.70), 110.0, 4],
		[Vector2(-30.49, -0.69), 114.0, 6],
		[Vector2(-24.35, -0.68), 62.0, 9],
		[Vector2(-17.45, -0.70), 74.0, 12],
		[Vector2(8.34, -0.70), 69.0, 15],
		[Vector2(15.51, -0.69), 116.0, 18],
		[Vector2(24.59, -0.69), 66.0, 21],
		[Vector2(28.14, -0.69), 66.0, 22],
		[Vector2(38.82, -0.70), 75.0, 26],
		[Vector2(-36.55, 9.60), -72.0, 28],
		[Vector2(-14.92, 9.59), -113.0, 31],
		[Vector2(86.02, -0.99), 65.0, 34],
		[Vector2(97.48, -0.99), 113.0, 38],
		[Vector2(88.30, -10.99), -54.0, 40, Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(88.42, -12.15), -64.0, 42, Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(96.71, -17.65), 64.0, 43, Layout.VILLAGE_SHOULDER_HEIGHT],
		[Vector2(88.26, -39.65), -56.0, 45, Layout.VILLAGE_SHOULDER_HEIGHT],
	]
	var colors := [Color("#697f72"), Color("#826950"), Color("#806262"), Color("#6b6f54")]
	for bike in household:
		var place: Vector2 = bike[0]
		if place.y > -1.2 and place.y < -0.5:
			place.y -= 0.42
		elif absf(place.y - 9.60) < 0.15:
			place.y += 0.50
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
			[Vector2(-50.95, -0.82), 72.0, BicycleStyle.HELLO],
			[Vector2(-50.56, -1.00), -110.0, BicycleStyle.MEITUAN],
			[Vector2(-50.15, -0.84), 68.0, BicycleStyle.HELLO],
		],
		[ # 春兰理发旁
			[Vector2(-42.65, -0.78), 70.0, BicycleStyle.HELLO],
			[Vector2(-42.29, -0.98), -114.0, BicycleStyle.MEITUAN],
			[Vector2(-41.91, -0.84), 64.0, BicycleStyle.HELLO],
			[Vector2(-40.86, -0.78), 73.0, BicycleStyle.MEITUAN],
		],
		[ # 蜜雪冰城门口的电线杆
			[Vector2(-22.15, -0.78), 65.0, BicycleStyle.HELLO],
			[Vector2(-21.75, -0.96), -110.0, BicycleStyle.MEITUAN],
			[Vector2(-21.35, -0.80), 73.0, BicycleStyle.MEITUAN],
			[Vector2(-20.68, -0.95), 70.0, BicycleStyle.HELLO],
		],
		[ # 老街水饺东侧
			[Vector2(9.25, -0.78), 66.0, BicycleStyle.MEITUAN],
			[Vector2(9.62, -0.98), -109.0, BicycleStyle.HELLO],
			[Vector2(10.00, -0.80), 74.0, BicycleStyle.MEITUAN],
			[Vector2(12.22, -0.96), -111.0, BicycleStyle.HELLO],
			[Vector2(12.88, -0.92), 68.0, BicycleStyle.MEITUAN],
		],
		[ # 华莱士旁
			[Vector2(20.61, -0.78), 74.0, BicycleStyle.MEITUAN],
			[Vector2(20.98, -0.94), -112.0, BicycleStyle.HELLO],
			[Vector2(21.36, -0.80), 67.0, BicycleStyle.MEITUAN],
			[Vector2(22.40, -0.92), 71.0, BicycleStyle.HELLO],
		],
		[ # 菜鸟驿站门外的路缘
			[Vector2(33.55, -0.78), 65.0, BicycleStyle.HELLO],
			[Vector2(33.94, -0.98), -106.0, BicycleStyle.MEITUAN],
			[Vector2(34.34, -0.80), 74.0, BicycleStyle.HELLO],
			[Vector2(34.76, -0.90), -111.0, BicycleStyle.MEITUAN],
		],
	]
	for cluster in shared_clusters:
		for i in range(cluster.size()):
			var bike: Array = cluster[i]
			var place: Vector2 = bike[0]
			if place.y > -1.2 and place.y < -0.5:
				place.y -= 0.42
			var angle := deg_to_rad(bike[1])
			var lean := -signf(sin(angle)) * (0.043 + (i % 3) * 0.009)
			_shared_bicycle(Vector3(place.x, 0.15, place.y), angle, bike[2], lean)
			shared_bikes.append({
				"pos": place,
				"style": "hello" if bike[2] == BicycleStyle.HELLO else "meituan",
				"brand": "哈啰单车" if bike[2] == BicycleStyle.HELLO else "美团单车",
			})
	# Sidewalk painted white shared bicycle/e-bike parking boxes (Field Photos 1 & 3) + parked Meituan shared mopeds
	for bay: Vector2 in [
		Vector2(-51.45, -48.35), Vector2(-43.25, -40.15), Vector2(-22.65, -18.65),
		Vector2(8.75, 13.45), Vector2(20.05, 23.05), Vector2(33.05, 36.75)
	]:
		var bz0 := -1.94
		var bz1 := -0.58
		var bx0 := bay.x
		var bx1 := bay.y
		span(bx0, bx1, 0.150, 0.154, bz0, bz0 + 0.052, tones.paper)
		span(bx0, bx1, 0.150, 0.154, bz1 - 0.052, bz1, tones.paper)
		span(bx0, bx0 + 0.052, 0.150, 0.154, bz0, bz1, tones.paper)
		span(bx1 - 0.052, bx1, 0.150, 0.154, bz0, bz1, tones.paper)
		var arrow_x := lerpf(bx0, bx1, 0.72)
		span(arrow_x - 0.22, arrow_x + 0.22, 0.150, 0.154, bz0 + 0.18, bz0 + 0.23, tones.paper)
		block(Vector3(arrow_x + 0.19, 0.152, bz0 + 0.205), Vector3(0.11, 0.004, 0.038), tones.paper, Basis(Vector3.UP, 0.65))
		block(Vector3(arrow_x + 0.19, 0.152, bz0 + 0.205), Vector3(0.11, 0.004, 0.038), tones.paper, Basis(Vector3.UP, -0.65))
	for meituan_moped in [
		[Vector2(-49.05, -1.26), 75.0],
		[Vector2(-19.42, -1.26), 76.0],
		[Vector2(11.10, -1.26), -104.0],
		[Vector2(35.85, -1.26), 74.0],
	]:
		var mp: Vector2 = meituan_moped[0]
		_step_through_ebike(Vector3(mp.x, 0.15, mp.y), deg_to_rad(float(meituan_moped[1])), Color("#eeb31b"), true)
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
	build_sedan(at, color, turn, moving, tones.window, tones.metal, tones.black,
		tones.rubber, tones.hub, tones.paper, tones.red, tones.blue)


func _street_utilities() -> void:
	begin_section(self, "StreetUtilities")
	var poles := [-47.6, -22.9, 19.6, 45.1]
	var cable_height := 6.81
	for x in poles:
		block(Vector3(x, 3.58, -0.49), Vector3(0.18, 6.93, 0.18), tones.curb)
		block(Vector3(x, 0.56, -0.49), Vector3(0.20, 0.77, 0.20), tones.cream)
		bar(Vector3(x - 0.37, cable_height - 0.035, -0.49),
			Vector3(x + 0.38, cable_height - 0.035, -0.49), 0.063, tones.black)
		build_pole_lamp(Vector3(x, 4.95, -0.41), 0.92, tones.metal, PI)
		solid(x - 0.12, x + 0.12, -0.61, -0.37)
	for i in range(poles.size() - 1):
		for z in [-0.40, -0.66]:
			var previous := Vector3(poles[i], cable_height, z)
			for step in range(1, 20):
				var t := step / 19.0
				var next := Vector3(lerpf(poles[i], poles[i + 1], t), cable_height - sin(t * PI) * 0.69, z)
				bar(previous, next, 0.021, tones.black)
				previous = next
	for x in [-43.4, -29.0, -13.0, 1.5, 16.0, 30.5, 44.5]:
		build_streetlight(Vector3(x, 0.15, 9.28), 6.05, 1.38, tones.metal, tones.paper, 0.0)
	for x in [-35.8, -9.5, 8.6, 28.4, 39.8]:
		build_streetlight(Vector3(x, 0.15, -0.35), 6.05, 1.35, tones.metal, tones.paper, PI)
		solid(x - 0.12, x + 0.12, -0.47, -0.23)
	for bin_spec in [
		[Vector3(-46.4, 0.15, -0.62), 0.0],
		[Vector3(-28.4, 0.15, -0.62), 0.0],
		[Vector3(5.6, 0.15, -0.62), 0.0],
		[Vector3(45.8, 0.15, -0.62), 0.0],
		[Vector3(24.0, 0.15, 15.05), PI],
	]:
		build_corner_trash_bin(bin_spec[0], float(bin_spec[1]), tones.bin_blue, tones.bin_green, tones.black, tones.metal)
	for bench_x: float in [-37.0, -16.8, 15.2, 37.5]:
		build_slatted_bench(Vector3(bench_x, 0.15, 15.00), PI, tones.wood, tones.black)
	finish_section()


func _delivery_van(at: Vector3) -> void:
	var shell := ink("VanOxidizedPaint", Color("#847e72"), 5, 0.28)
	var seams := ink("VanDoorSeams", Color("#45423c"), 5, 0.22)
	build_van(at, shell, seams, tones.window, tones.paper, tones.red, tones.blue, tones.rubber, tones.hub)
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
	for at in [Vector2(-14.55, -5.64), Vector2(37.54, -5.68), Vector2(-31.91, -5.68)]:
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
	var lamp_glow := ink("CourtyardLampGlow", Color("#ffd974"), 0, 0.08)
	var wheelie_green := ink("WheelieBinGreen", Color("#3a6a42"), 5, 0.16)
	var wheelie_black := ink("WheelieBinBlack", Color("#2b2e30"), 5, 0.18)
	register_night_glow(lamp_glow, 0.0, 1.55)

	# 1. Covered E-Bike Charging Shed (非机动车充电棚) along west courtyard edge (shifted -1.60m Z)
	var sx0 := -32.6
	var sx1 := -21.8
	var sz0 := -22.0
	var sz1 := -18.9
	var scx := (sx0 + sx1) * 0.5
	var scz := (sz0 + sz1) * 0.5
	# Raised concrete floor pad (small-radius rounded stone curb perimeter)
	rounded_span(sx0 - 0.15, sx1 + 0.15, y0, y0 + 0.06, sz0 - 0.15, sz1 + 0.15, 0.020, tones.curb)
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
		rounded_block(Vector3(bx, y0 + 1.14, sz1 - 0.20), Vector3(0.24, 0.30, 0.10), 0.018, charge_yellow)
		rounded_block(Vector3(bx, y0 + 1.14, sz1 - 0.255), Vector3(0.16, 0.10, 0.012), 0.004, tones.black)
	# Fascia header facing north into the courtyard (-z)
	block(Vector3(scx, y0 + 2.32, sz0 + 0.06), Vector3(4.6, 0.34, 0.07), tones.blue)
	text_front("非机动车充电棚 · 严禁飞线充电", Vector3(scx, y0 + 2.32, sz0 + 0.015), 0.165, Color("#eee8d8"), PI)
	# Parked scooters & bicycle neatly inside the shed
	_step_through_ebike(Vector3(-31.1, y0 + 0.06, -20.45), deg_to_rad(175.0), Color("#7e918a"))
	_classic_scooter(Vector3(-29.2, y0 + 0.06, -20.40), deg_to_rad(184.0), Color("#cfc9bc"))
	_step_through_ebike(Vector3(-26.8, y0 + 0.06, -20.50), deg_to_rad(178.0), Color("#8c7c72"))
	_household_bicycle(Vector3(-24.2, y0 + 0.06, -20.45), deg_to_rad(172.0), Color("#677d70"), true, 0.06)
	solid(sx0 - 0.15, sx1 + 0.15, sz1 - 0.28, sz1 + 0.15)

	# 2. Compound Property Bulletin Board (兴华小区物业公告栏) facing south toward main entrance
	var bbx := -7.6
	var bbz := -25.75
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
	var gz0 := -21.7
	var gz1 := -19.2
	var gcx := (gx0 + gx1) * 0.5
	var gcz := (gz0 + gz1) * 0.5
	rounded_span(gx0 - 0.12, gx1 + 0.12, y0, y0 + 0.07, gz0 - 0.12, gz1 + 0.12, 0.022, tones.curb)
	for px in [gx0 + 0.16, gx1 - 0.16]:
		for pz in [gz0 + 0.16, gz1 - 0.16]:
			bar(Vector3(px, y0 + 0.07, pz), Vector3(px, y0 + 2.38, pz), 0.055, board_green)
	block(Vector3(gcx, y0 + 2.42, gcz), Vector3(gx1 - gx0 + 0.45, 0.10, gz1 - gz0 + 0.42),
		board_green, Basis(Vector3.RIGHT, 0.06))
	span(gx0 + 0.15, gx1 - 0.15, y0 + 0.07, y0 + 1.65, gz1 - 0.14, gz1 - 0.06, tones.cream)
	rounded_block(Vector3(gcx, y0 + 2.18, gz0 + 0.08), Vector3(4.5, 0.34, 0.08), 0.020, board_green)
	text_front("生活垃圾分类投放点", Vector3(gcx, y0 + 2.18, gz0 + 0.032), 0.175, Color("#f2ead6"), PI)
	var bin_mats := [sort_green, sort_blue, sort_red, sort_gray]
	var bin_labels := ["厨余", "可回收", "有害", "其他"]
	for i in range(4):
		var bx := lerpf(gx0 + 0.78, gx1 - 0.78, float(i) / 3.0)
		var bmat: String = bin_mats[i]
		var blabel: String = bin_labels[i]
		rounded_block(Vector3(bx, y0 + 0.52, gcz + 0.18), Vector3(0.62, 0.88, 0.58), 0.034, bmat)
		rounded_block(Vector3(bx, y0 + 0.99, gcz + 0.18), Vector3(0.66, 0.08, 0.62), 0.022, tones.black)
		text_front(blabel, Vector3(bx, y0 + 0.64, gcz - 0.125), 0.115, Color("#f0ebd8"), PI)
	solid(gx0 - 0.12, gx1 + 0.12, gz0 - 0.05, gz1 + 0.12)

	# 4. Public Clothes-Drying Racks (公共晾衣架 & 晒被子) in sunny courtyard pockets
	var racks := [Vector2(-18.4, -25.65), Vector2(29.2, -25.65)]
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
	for bpos in [Vector2(-11.4, -25.8), Vector2(11.4, -25.8)]:
		build_slatted_bench(Vector3(bpos.x, y0, bpos.y), 0.0, tones.wood, tones.black)

	# 6. Courtyard Lamp Posts (庭院路灯)
	for lpos in [Vector2(-5.3, -23.4), Vector2(5.3, -23.4), Vector2(-21.2, -25.2), Vector2(21.2, -25.2)]:
		bar(Vector3(lpos.x, y0, lpos.y), Vector3(lpos.x, y0 + 3.55, lpos.y), 0.055, tones.black)
		rounded_block(Vector3(lpos.x, y0 + 0.20, lpos.y), Vector3(0.24, 0.36, 0.24), 0.026, tones.metal)
		rounded_block(Vector3(lpos.x, y0 + 3.68, lpos.y), Vector3(0.26, 0.34, 0.26), 0.028, lamp_glow)
		rounded_block(Vector3(lpos.x, y0 + 3.88, lpos.y), Vector3(0.38, 0.07, 0.38), 0.018, tones.black)
		_add_night_lamp(Vector3(lpos.x, y0 + 3.45, lpos.y), Color("#ffc24a"), 1.75, 11.8)
		solid(lpos.x - 0.16, lpos.x + 0.16, lpos.y - 0.16, lpos.y + 0.16)

	# 7. Municipal 240L Green & Black Wheeled Dumpsters (带轮大垃圾桶) in compound courtyard
	build_wheeled_trash_bin(Vector3(19.55, y0, -20.45), 0.0, wheelie_green, wheelie_black, tones.black, tones.metal, "厨余垃圾")
	build_wheeled_trash_bin(Vector3(26.25, y0, -20.45), 0.0, wheelie_black, wheelie_black, tones.black, tones.metal, "其他垃圾")
	build_wheeled_trash_bin(Vector3(-20.95, y0, -20.45), 0.0, wheelie_green, wheelie_green, tones.black, tones.metal, "可回收物")
	build_wheeled_trash_bin(Vector3(-15.40, y0, -25.75), 0.0, wheelie_black, wheelie_black, tones.black, tones.metal, "其他垃圾")
	build_wheeled_trash_bin(Vector3(-14.60, y0, -25.75), 0.0, wheelie_green, wheelie_green, tones.black, tones.metal, "厨余垃圾")
	build_wheeled_trash_bin(Vector3(8.00, y0, -25.75), 0.0, wheelie_green, wheelie_green, tones.black, tones.metal, "可回收物")

	finish_section()
