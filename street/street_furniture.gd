@tool
extends "res://street/street_xinghua.gd"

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
	_riverside_market()
	_courtyard_parking()
	_plantings()
	_parked_vehicles()
	_courtyard_amenities()
	_roast_cart()
	_street_utilities()
	_street_wear()
	_municipal_details()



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
	var north_walk := [Vector2(west_end, wr_w), Vector2(wr_e + 5.80, Layout.SCHOOL_ROAD.position.x), Vector2(Layout.SCHOOL_ROAD.end.x, -gate), Vector2(gate, Layout.JUNCTION_WEST), Vector2(east, village_north)]
	for side in south_walk:
		_add_ground_slab(chunks, side.x, side.y, -0.07, 0.15, south, Layout.RIVER_NORTH_EDGE, tones.paving)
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
	for n_idx in north_walk.size():
		var side: Vector2 = north_walk[n_idx]
		var r_s := n_idx > 0
		var r_e := n_idx < north_walk.size()-1
		var w_k: String = tones.yellow if n_idx in [1, 2, 3] else ""
		_add_curb_slab(curb_chunks, side.x, side.y, north - 0.22, north, 0.015, 0.160, 1.0,
			r_s, r_e, w_k, tones.black)
	# Expanded 兴华小区 four-building courtyard concrete apron, central axis, and green strips (shifted -1.60m Z)
	_add_ground_slab(chunks, -gate, gate, -0.08, 0.069, -40.1, north + 0.006, tones.court)
	_add_ground_slab(chunks, -45.5, 45.5, -0.08, 0.071, -28.4, -18.0, tones.court)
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
		Vector2(-81.5, Layout.PARK_NORTH_X-2.), Vector2(Layout.PARK_NORTH_X+2., Layout.SCHOOL_ROAD.position.x-.52),
		Vector2(Layout.SCHOOL_ROAD.end.x+.55, Layout.PARK_EAST_X-1.52), Vector2(Layout.PARK_EAST_X+1.52,-14.8),
		Vector2(-8.2, -5.2),
		Vector2(5.2, 21.0),
		Vector2(24.2, 38.9), Vector2(42.4, 46.5),
		Vector2(east + 0.5, 65.3),
		Vector2(98.2, 134.0)
	]:
		build_guardrail_run(north_run.x, north_run.y, north - 0.14, tones.rail, tones.black, tones.bollard_band, 0.15)
	for south_run: Vector2 in [
		Vector2(-85.,Layout.PARK_NORTH_X-2.), Vector2(Layout.PARK_NORTH_X+2., Layout.PARK_EAST_X-1.52), Vector2(Layout.PARK_EAST_X+1.52,-28.4),
		Vector2(-21.2, -13.0),
		Vector2(-8.2, -1.55), Vector2(2.4, 18.0),
		Vector2(21.2, 38.9), Vector2(42.4, 46.5),
		Vector2(east + 0.5, 65.3),
		Vector2(98.2, 134.0)
	]:
		build_guardrail_run(south_run.x, south_run.y, south + 0.14, tones.rail, tones.black, tones.bollard_band, 0.15)
	for i in range(85):
		var x := -116.0 + i * 3.0
		var in_west_junc := x >= wr_w - 2.2 and x <= wr_e + 2.2
		if absf(x-Layout.PARK_NORTH_X)<2.65 or absf(x-Layout.PARK_EAST_X)<2.36 or absf(x-Layout.SCHOOL_ROAD.get_center().x)<3.5 or absf(x-Layout.VILLAGE_ROAD.get_center().x)<3.4:
			continue
		if absf(x-.44)<2.3 or absf(x-40.58)<2.3 or absf(x+10.6)<2.3:
			continue
		if not in_west_junc and (x < Layout.CROSSING_WEST - 2.75 or x > Layout.CROSSING_EAST + 2.75):
			block(Vector3(x, 0.008, (south + north) * 0.5), Vector3(1.60, 0.015, 0.102), tones.yellow)
	for z: float in [-.46,south+.46]:
		for i in 12:
			block(Vector3(Layout.PARK_NORTH_X+(i-5.5)*.25,.16,z),Vector3(.225,.018,.45),tones.yellow)
	for crossing_x: float in [.44,40.58,Layout.PARK_NORTH_X,Layout.PARK_EAST_X]:
		for i in range(14):
			block(Vector3(crossing_x,.014,.55+i*.60),Vector3(2.47,.016,.284),tones.paper)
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
	for x in [-73.5, -38.2, -4.1, 24.8, 49.1]:
		var cover := CylinderMesh.new()
		cover.height = 0.014
		cover.top_radius = 0.35
		cover.bottom_radius = 0.35
		cover.radial_segments = 18
		primitive(cover, Vector3(x, 0.012, 2.31), tones.metal)
		for i in range(8):
			block(Vector3(x - 0.20 + i * 0.056, 0.023, 2.31), Vector3(0.018, 0.009, 0.44), tones.black)
	span(Layout.RIVERSIDE_PARK.end.x, -10.7, 0.147, 0.163, 14.55, 14.745, tones.yellow)
	span(-9.0, 43.6, 0.147, 0.163, 14.55, 14.745, tones.yellow)
	finish_section()


func _drain(at: Vector3) -> void:
	# Recessed granite catch-basin rim + iron frame + 7 cast-iron drainage ribs
	block(at - Vector3(0, 0.004, 0), Vector3(0.58, 0.014, 0.42), tones.curb)
	block(at, Vector3(0.49, 0.022, 0.34), tones.black)
	for i in range(7):
		block(at + Vector3(-0.185 + i * 0.062, 0.017, 0.0), Vector3(0.024, 0.018, 0.28), tones.metal)
	block(at + Vector3(0.0, 0.017, 0.0), Vector3(0.42, 0.016, 0.024), tones.metal)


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


func _courtyard_parking() -> void:
	begin_section(self,"CourtyardBikeParking")
	for i in 7:
		block(Vector3(-3.8,.078,-35.35+i*.69),Vector3(2.04,.01,.04),tones.paper)
	for x in [-2.78,2.78]:
		block(Vector3(x,.078,-33.39),Vector3(.067,.01,9.83),tones.paper)
		for i in 3:
			block(Vector3(x,.083,-36.91+i*.57),Vector3(.24,.016,.38),tones.yellow)
	for z in [-30.0,-35.76]:
		model_batch("flowerbox",Vector3(4.27,.07,z),Basis(Vector3.UP,PI*.5),25,false)
		solid(3.86,4.68,z-.97,z+.97)
	build_slatted_bench(Vector3(4.27,.07,-32.9),-PI*.5,tones.wood,tones.black,false)
	solid(3.95,4.65,-33.8,-32.0)
	# Drain at the entrance, flush with the footpath.
	for x in [-1.78,1.78]:
		block(Vector3(x,.075,-37.76),Vector3(.59,.012,.44),tones.metal)
		for i in 7:
			block(Vector3(x-.212+i*.07,.084,-37.76),Vector3(.036,.009,.32),tones.black)
	finish_section()


func _riverside_market() -> void:
	begin_section(self,"RiversideMarket")
	for key in Layout.RIVER_STALL_X:
		var x: float = Layout.RIVER_STALL_X[key]
		model_batch("fruit_stall",Vector3(x,.15,14.39),Basis(Vector3.UP,PI),25,true)
		var sign := "周家果园" if key == "RiverOrchard" else "小林鲜果"
		market_canvas(sign,Vector3(x,2.09,14.717),Vector2(1.649,.30),Vector2.ZERO,PI)
		solid(x-.99,x+.99,13.85,14.92)
		for i in 2:
			var xx := x+1.24+i*.37
			block(Vector3(xx,.31,14.53),Vector3(.33,.32,.45),tones.wood)
			block(Vector3(xx,.476,14.53),Vector3(.071,.013,.45),tones.paper)
			solid(xx-.17,xx+.17,14.30,14.76)
	for x: float in Layout.RIVER_TABLE_X:
		block(Vector3(x,.797,14.5),Vector3(.78,.06,.95),tones.wood)
		block(Vector3(x,.46,14.5),Vector3(.11,.62,.11),tones.metal)
		block(Vector3(x,.18,14.5),Vector3(.51,.06,.51),tones.metal)
		for side in [-1.0,1.0]:
			var sx: float = x+side*.70
			block(Vector3(sx,.58,14.5),Vector3(.38,.075,.38),tones.wood)
			for leg in [-.15,.15]:
				block(Vector3(sx,.35,14.5+leg),Vector3(.34,.40,.044),tones.metal)
			model_batch("lunch_tray",Vector3(x+side*.17,.83,14.5),Basis(Vector3.UP,side*PI/2),18,false)
		solid(x-.93,x+.93,14.02,14.98)
	for x: float in [-17.5,5.3,22.8,36.4]:
		model_batch("flowerbox",Vector3(x,.15,14.92),Basis.IDENTITY,24,false)
		solid(x-.82,x+.82,14.56,15.26)
		build_slatted_bench(Vector3(x+1.91,.15,14.87),PI,tones.wood,tones.black,false)
		solid(x+.93,x+2.91,14.51,15.19)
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
		Vector2(-92.4, -31.1), Vector2(-92.4, -38.8), Vector2(-60.82, -0.94), Vector2(-32.47, -0.94),
		Vector2(-24.78, -0.94), Vector2(-17.05, -1.13), Vector2(10.79, -0.96), Vector2(25.82, -0.94),
		Vector2(37.41, -1.03), Vector2(49.02, -0.94), Vector2(-82.45, 9.59), Vector2(-59.5, 9.59),
		Vector2(-41.1, 14.09), Vector2(-12.9, 13.97), Vector2(18.0, 14.01), Vector2(43.1, 13.94)
	]:
		build_street_tree_pit(at, 0.15)
		build_organic_tree(at, random.randf_range(4.1, 5.0), leaves, foliage, tones.trunk, random)
	for pt: Vector2 in [Vector2(-75.61,-38.41),Vector2(-68.65,-38.2),Vector2(-58.44,-38.52),
			Vector2(-57.15,-19.46),Vector2(-71.39,-19.48),Vector2(-45.86,-31.76),Vector2(-45.88,-42.46)]:
		build_organic_tree(pt,5.8,leaves,foliage,tones.trunk,random,.178)
	for at in [
		Vector2(-4.0, -14.82), Vector2(3.9, -15.8), Vector2(-24.5, -26.7), Vector2(-9.5, -26.7),
		Vector2(9.5, -26.7), Vector2(24.5, -26.7), Vector2(-39., -26.7), Vector2(39., -26.7)
	]:
		build_organic_tree(at, random.randf_range(4.1, 5.0), leaves, foliage, tones.trunk, random, .185)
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


func _parked_vehicles() -> void:
	parking_spaces.clear()
	begin_section(self, "ParkedScootersAndCars")
	var scooters := [
		[Vector2(-3.86,-31.7),-5.0,true,"#894644",.07],
		[Vector2(-3.91,-32.55),7.0,false,"#557881",.07],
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
	_delivery_van(Vector3(-5.0, 0.02, 7.69))
	_car(Vector3(-12.8, .082, -20.43), Color("#888d83"))
	_car(Vector3(13.2, .082, -20.43), Color("#a49c8d"))
	finish_section()
	_parked_bicycles()


func _parked_bicycles() -> void:
	begin_section(self, "ParkedBicycles")
	var household := [
		[Vector2(-3.93,-33.47),-7.0,5,.07],
		[Vector2(-3.89,-34.15),12.0,11,.07],
		[Vector2(-3.95,-34.83),4.0,14,.07],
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
		[Vector2(86.02, -0.78), 65.0, 34],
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
			[Vector2(-57.12, -0.82), 72.0, BicycleStyle.HELLO],
			[Vector2(-56.73, -1.00), -110.0, BicycleStyle.MEITUAN],
			[Vector2(-56.32, -0.84), 68.0, BicycleStyle.HELLO],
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
		Vector2(-57.62, -54.52), Vector2(-43.25, -40.15), Vector2(-22.65, -18.65),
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
		[Vector2(-55.22, -1.26), 75.0],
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


func make_traffic_car(parent: Node3D, title: String, color: Color, wheels: Array[Node3D],
		is_van: bool = false, style: SedanStyle = SedanStyle.AUTO) -> Node3D:
	begin_section(parent, title)
	if is_van:
		build_van(Vector3.ZERO, "", "", tones.window, tones.paper, tones.red, tones.blue,
			tones.rubber, tones.hub, 0.0, true, color)
	else:
		_car_body(Vector3.ZERO, color, 0.0, true, style)
	for child in section.get_children():
		if child.name.begins_with("RollingWheel"):
			wheels.append(child as Node3D)
	finish_section()
	return section


func _car_body(at: Vector3, color: Color, turn: float, moving: bool = false,
		style: SedanStyle = SedanStyle.AUTO) -> void:
	build_sedan(at, color, turn, moving, tones.window, tones.metal, tones.black,
		tones.rubber, tones.hub, tones.paper, tones.red, tones.blue, style)


func _street_utilities() -> void:
	begin_section(self, "StreetUtilities")
	var poles := [-47.16, -22.9, 19.6, 45.1]
	var cable_height := 6.81
	for x in poles:
		model_batch("avenue_powerpole",Vector3(x,.15,-.49))
		var tip := Vector3(x,4.53,.57)
		tube(tip-Vector3.UP*.046,tip+Vector3.UP*.003,.245,_night_bulb_material())
		_add_night_spot(tip-Vector3.UP*.055,Basis.looking_at(Vector3(0,-1,.18),Vector3.RIGHT),
			Color("#ffbe68"),2.04,11.3,59.)
		solid(x - 0.12, x + 0.12, -0.61, -0.37)
	for i in range(poles.size() - 1):
		for z in [-.91,-.07]:
			var previous := Vector3(poles[i], cable_height, z)
			for step in range(1, 20):
				var t := step / 19.0
				var next := Vector3(lerpf(poles[i], poles[i + 1], t), cable_height - sin(t * PI) * 0.69, z)
				bar(previous, next, 0.021, tones.black)
				previous = next
	for x in [-43.4, -29.0, -13.0, 1.5, 16.0, 30.5, 44.5]:
		build_streetlight(Vector3(x, 0.15, 9.28), 6.05, 1.38, tones.metal, tones.paper, 0.0)
	for x in [-35.8, -8.54, 8.6, 28.4, 39.8]:
		build_streetlight(Vector3(x, 0.15, -0.35), 6.05, 1.35, tones.metal, tones.paper, PI)
		solid(x - 0.12, x + 0.12, -0.47, -0.23)
	for bin_spec in [
		[Vector3(-39.78, 0.15, -0.62), 0.0],
		[Vector3(-28.4, 0.15, -0.62), 0.0],
		[Vector3(5.89, 0.15, -0.67), 0.0],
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
	for at in [Vector2(-14.55, -5.64), Vector2(37.54, -5.68), Vector2(-32.39, -5.58)]:
		var bottom := Vector3(at.x, 0.32, at.y)
		block(bottom, Vector3(0.47, 0.34, 0.39), dark_paper, Basis(Vector3.UP, 0.03))
		block(bottom + Vector3(0.06, 0.27, -0.02), Vector3(0.28, 0.21, 0.26),
			tones.wood, Basis(Vector3.UP, -0.08))
		block(bottom + Vector3(-0.02, 0.11, 0.201), Vector3(0.14, 0.056, 0.014), scrap)
		solid(at.x - 0.25, at.x + 0.25, at.y - 0.21, at.y + 0.21)
	finish_section()


func _municipal_details() -> void:
	begin_section(self,"MunicipalDetails")
	var clay := ink("TactileOchre",Color("#c29753"),0,.29)
	var ridge := ink("TactileRidge",Color("#d2ae6e"),0,.23)
	var iron := ink("CastIron",Color("#45413b"),9)
	var rim := ink("WornIron",Color("#6b6050"),9)
	var border := ink("EdgeSetts",Color("#79776f"),10)
	# Keep driveways clear and turn the guide strip towards each pedestrian crossing.
	for run: Vector2 in [Vector2(-47,-5.24),Vector2(5.24,51.8),Vector2(62.1,65.7)]:
		for i in floori(run.y-run.x):
			block(Vector3(run.x+i+.5,.153,-.435),Vector3(.992,.009,.35),border)
		for i in floori((run.y-run.x)/.32):
			var x := run.x+.16+i*.32
			_guide_tile(x,-2.04,absf(x+10.6)<.35 or absf(x-40.58)<.35,false,clay,ridge)
	for x: float in [-10.6,40.58]:
		for i in range(1,6):
			_guide_tile(x,-2.04+i*.32,i==5,true,clay,ridge)
	for pos: Vector2 in [Vector2(-39,3.5),Vector2(-24,7.72),Vector2(-7.4,1.6),
			Vector2(12.2,6.41),Vector2(34,1.46),Vector2(72,4.13),Vector2(105,7.85)]:
		var at := Vector3(pos.x,.012,pos.y)
		for i in 4:
			var disc := CylinderMesh.new()
			disc.top_radius = .396-i*.024
			disc.bottom_radius = disc.top_radius
			disc.height = .01
			disc.radial_segments = 40
			primitive(disc,at+Vector3.UP*(i*.003),rim if i%2==0 else iron)
		for j in range(-4,5):
			for k in range(-4,5):
				if j*j+k*k<23:
					block(at+Vector3(j*.062,.016,k*.062),Vector3(.042,.006,.015),rim,Basis(Vector3.UP,.73 if j%2==0 else -.73))
	finish_section()


func _guide_tile(x: float,z: float,stop: bool,turn: bool,base: String,ridge: String) -> void:
	block(Vector3(x,.155,z),Vector3(.315,.012,.315),base)
	for i in 4:
		var d := (i-1.5)*.072
		if stop:
			for j in 4:
				var v := Vector3(x+d,.16,z+(j-1.5)*.072)
				tube(v,v+Vector3.UP*.008,.04,ridge)
		else:
			block(Vector3(x+d if turn else x,.164,z if turn else z+d),
				Vector3(.032,.008,.271) if turn else Vector3(.271,.008,.032),ridge)
