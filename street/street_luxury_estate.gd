@tool
extends "res://street/street_expansion_ground.gd"

const TOWER_BASE := 5.8
const TOWER_FLOOR := 3.0
const NPC = preload("res://street/street_npc.gd")

var paint: Dictionary


func _ready() -> void:
	prepare_expansion()
	paint = {
		"stone": ink("MansionLimestone", Color("#c4b9a3"), 10, 0.20),
		"forecourt": ink("MansionForecourt", Color("#bcb5aa"), 2, 0.18),
		"garden_path": ink("MansionGardenPath", Color("#948b7c"), 2, 0.19),
		"shadow": ink("MansionRecessedStone", Color("#8e887c"), 10, 0.22),
		"bronze": ink("MansionBronzeLettering", Color("#b5a074"), 9, 0.15),
		"iron": ink("MansionWroughtIron", Color("#454442"), 5, 0.18),
		"green": ink("MansionTopiary", Color("#657353"), 12, 0.22),
		"water": ink("MansionPoolWater", Color("#5c7877"), 8, 0.13),
		"cool_glass": ink("MansionCoolOccupiedWindow", Color("#a1b2b1"), 4, 0.12),
	}
	register_night_glow(paint.cool_glass, 0.0, 0.24)
	_roads_and_edges()
	_fences()
	_main_gate()
	_side_gate(Layout.LUXURY_CAR_GATE, "滨江华府 · 车库", false)
	_side_gate(Layout.LUXURY_VILLA_GATE, "御墅", true)
	_gardens()
	_towers()
	_villas()


func _roads_and_edges() -> void:
	var bounds := Layout.SOUTH_EXPANSION
	bounds.size.x = Layout.BINJIANG_SOUTH_ROAD.position.x - bounds.position.x
	var west_asphalt: Array[Rect2] = [Rect2(Layout.WEST_ROAD_WEST, Layout.WENMING_WALK_END,
		Layout.WEST_SOUTH_ROAD.size.x, Layout.BRANCH_END_SOUTH - Layout.WENMING_WALK_END)]
	lay_ground("EstateRoadGround", bounds, Layout.SOUTH_ROADS, [], west_asphalt)
	begin_section(self, "XinchengWestJunctions")
	var avenue := Layout.XINCHENG_AVENUE_Z
	var west := Layout.WEST_ROAD_X
	var binjiang := Layout.BINJIANG_SOUTH_ROAD_X
	for x in [west.x, west.y]:
		curb_run(Vector2(Layout.WENMING_WALK_END, avenue.x), x, -1.0 if x == west.x else 1.0, false, false, true)
	center_line(Rect2(west.x, Layout.BRANCH_END_SOUTH, west.y - west.x, avenue.x - Layout.BRANCH_END_SOUTH - 4.0), false)
	crossing(west, avenue.x - 1.25, true, -1.0)
	crossing(avenue, west.x - 1.25, false, -1.0)
	crossing(avenue, west.y + 1.25, false, 1.0)
	crossing(avenue, binjiang.x - 1.25, false, -1.0)
	junction_signals(Vector2(west.x - 0.68, avenue.x - 0.72), 1.0, 1.0, "新城大道")
	avenue_run(Vector2(Layout.XINCHENG_AVENUE.position.x, west.x))
	avenue_run(Vector2(west.y, binjiang.x))
	finish_section()
	begin_section(self, "EstateStreetscape")
	var points: Array[Vector2] = []
	for x in [west.x - 0.96, west.y + 0.95]:
		for z in [62.0, 74.0, 94.0, 104.0]:
			points.append(Vector2(x, z))
		for z in [67.0, 100.0]:
			street_lamp(Vector2(x, z), PI * 0.5 if x < west.x else -PI * 0.5, z == 67.0)
	for x in [-159.0, -142.0, -125.0, -113.0, -86.0, -69.0, -51.0]:
		points.append(Vector2(x, avenue.x - 0.87))
	street_trees(points, "RiverMansion")
	var wetland := Rect2(bounds.position.x, bounds.position.y, 3.3, bounds.size.y)
	slab(wetland, PAVEMENT, PAVEMENT + 0.015, road.grass)
	for i in range(15):
		var at := Vector2(bounds.position.x + 0.60 + 0.71 * sin(i), bounds.position.y + 1.6 + i * 4.2)
		build_shrub_mound(world(at), Vector3(2.1, 0.78, 2.9), paint.green, "", 503 + i)
	var greenbelt := Rect2(bounds.position.x, avenue.y + 1.9, bounds.size.x, bounds.end.y - avenue.y - 1.9)
	planted_strip(greenbelt,PAVEMENT+.041,.84)
	square_solid(greenbelt)
	var north_verge := Rect2(bounds.position, Vector2(Layout.ROAD_END_WEST - bounds.position.x, 1.35))
	planted_strip(north_verge,PAVEMENT+.041,.84)
	square_solid(north_verge)
	finish_section()


func _fences() -> void:
	for estate: Rect2 in [Layout.LUXURY_TOWERS, Layout.LUXURY_VILLAS]:
		begin_section(self, "EstateBoundary" if estate == Layout.LUXURY_TOWERS else "VillaBoundary")
		var north := estate.position.y
		var south := estate.end.y
		var west := estate.position.x
		var east := estate.end.x
		_fence_run(Vector2(west, north), Vector2(east, north))
		if estate == Layout.LUXURY_TOWERS:
			var plaza := Layout.LUXURY_GATE_FORECOURT
			_fence_run(Vector2(west, south), Vector2(plaza.position.x, south))
			_fence_run(Vector2(plaza.end.x, south), Vector2(east, south))
			for x in [plaza.position.x, plaza.end.x]:
				_fence_run(Vector2(x, plaza.position.y), Vector2(x, south))
			for enclosed in subtract_rect(estate.grow(-0.18), plaza):
				square_solid(enclosed)
		else:
			_fence_run(Vector2(west, south), Vector2(east, south))
			square_solid(estate.grow(-0.18))
		_fence_run(Vector2(west, north), Vector2(west, south))
		var gate_y := Layout.LUXURY_CAR_GATE.y if estate == Layout.LUXURY_TOWERS else Layout.LUXURY_VILLA_GATE.y
		_fence_run(Vector2(east, north), Vector2(east, gate_y - 4.0))
		_fence_run(Vector2(east, gate_y + 4.0), Vector2(east, south))
		finish_section()


func _fence_run(from: Vector2, to: Vector2) -> void:
	var direction := (to - from).normalized()
	var length := from.distance_to(to)
	var yaw := atan2(-direction.y, direction.x)
	var count := maxi(1, ceili(length / 3.0))
	var frame := Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(length / (count * 3.0), 1, 1))
	for i in range(count):
		var center := from.lerp(to, (float(i) + 0.5) / count)
		model_batch("estate_fence", world(center), frame, 0.0, false)
	square_solid(Rect2(from.min(to), (to - from).abs()).grow(0.20))


func _main_gate() -> void:
	var at := Layout.LUXURY_MAIN_GATE
	begin_section(self, "BinjiangMansionMainEntranceSouth")
	slab(Layout.LUXURY_GATE_FORECOURT, PAVEMENT, PAVEMENT + 0.024, paint.forecourt)
	model_batch("estate_gate", world(at))
	metal_lettering("滨江华府", world(at + Vector2(0, 1.058), 6.08), 0.43, paint.bronze)
	text_front("BINJIANG MANSION", world(at + Vector2(0, 1.056), 5.83), 0.16, Color("#cbbb94"))
	for x in [-2.54, 0.0, 2.54]:
		var lane := at + Vector2(x, -0.22)
		block(world(lane - Vector2(1.03, 0), 0.59), Vector3(0.37, 0.87, 0.51), paint.shadow)
		for i in range(8):
			block(world(lane + Vector2(-0.95 + i * 0.27, 0), 1.02), Vector3(0.27, 0.10, 0.095),
				road.yellow if i % 2 == 0 else road.iron)
		block(world(lane + Vector2(0.81, 0), 1.25), Vector3(0.11, 2.20, 0.13), road.iron)
		block(world(lane + Vector2(0.81, 0.10), 2.28), Vector3(0.22, 0.15, 0.33), road.silver)
	var booth := at + Vector2(4.72, -2.78)
	block(world(booth, 1.47), Vector3(2.75, 2.65, 2.29), paint.iron)
	block(world(booth + Vector2(0, 1.154), 1.68), Vector3(2.46, 1.20, 0.031), paint.cool_glass)
	block(world(booth, 2.82), Vector3(3.04, 0.20, 2.61), paint.stone)
	text_front("访客请预约  ·  外来人员请登记", world(booth + Vector2(0, 1.18), 2.37), 0.165, Color("#e5ddca"))
	var pool := at + Vector2(-5.28, 2.95)
	model_batch("estate_fountain", world(pool), Basis.IDENTITY, 58.0)
	square_solid(center_rect(at + Vector2(0, -0.06), Vector2(Layout.LUXURY_GATE_WIDTH, 0.58)))
	square_solid(center_rect(booth, Vector2(2.75, 2.29)))
	square_solid(center_rect(pool, Vector2(2.45, 2.45)))
	_add_night_lamp(world(at + Vector2(-4.5, 0.81), 1.68), Color("#f1c693"), 1.9, 8.2)
	_add_night_lamp(world(at + Vector2(4.5, 0.81), 1.68), Color("#ead4aa"), 1.7, 8.2)
	var guard := NPC.new()
	guard.name = "EstateGuard"
	guard.role = NPC.Role.GUARD
	guard.outfit = "#33383e"
	guard.trousers = "#35363a"
	guard.position = world(booth + Vector2(-1.49, 1.52))
	section.add_child(guard)
	finish_section()


func _side_gate(at: Vector2, name_text: String, villa: bool) -> void:
	begin_section(self, "VillaEastGate" if villa else "MansionGarageGate")
	var pier_height := 2.84 if villa else 3.34
	for z in [-3.64, 3.64]:
		block(world(at + Vector2(0, z), pier_height * 0.5), Vector3(0.87, pier_height, 0.82), paint.stone)
		block(world(at + Vector2(0, z), pier_height + 0.03), Vector3(1.02, 0.15, 0.95), paint.shadow)
	block(world(at, pier_height - 0.24), Vector3(0.68, 0.57, 7.5), paint.stone)
	metal_lettering(name_text, world(at + Vector2(0.35, 0), pier_height - 0.23), 0.32, paint.bronze, PI * 0.5)
	for z in [-2.97, -1.79, -0.61, 0.61, 1.79, 2.97]:
		block(world(at + Vector2(0, z), pier_height - 0.85), Vector3(0.20, 0.54, 0.39), road.iron)
		block(world(at + Vector2(0, z), 1.32), Vector3(0.15, 2.34, 1.15), paint.iron)
		for i in range(6):
			block(world(at + Vector2(0.09, z - 0.49 + i * 0.196), 1.35),
				Vector3(0.061, 2.17, 0.038), paint.bronze)
	var guard := at + Vector2(-2.3, -2.54)
	block(world(guard, 1.47), Vector3(2.70, 2.64, 2.35), paint.iron)
	block(world(guard + Vector2(1.37, 0), 1.68), Vector3(0.034, 1.19, 1.85), paint.cool_glass)
	block(world(guard, 2.84), Vector3(2.91, 0.18, 2.55), paint.stone)
	square_solid(center_rect(at, Vector2(0.94, 8.0)))
	finish_section()


func _gardens() -> void:
	var bounds := Layout.LUXURY_TOWERS
	var garden := bounds.get_center() + Vector2(0, 1.4)
	begin_section(self, "MansionCentralGarden")
	slab(bounds.grow(-0.36), PAVEMENT, PAVEMENT + 0.014, road.grass)
	model_batch("estate_fountain", world(garden + Vector2(0, -1.6)),
		Basis.from_scale(Vector3(2.7, 1.38, 2.7)))
	model_batch("estate_pavilion", world(garden + Vector2(0, 5.72)))
	for i in range(10):
		var x := garden.x + 13.1 * cos(TAU * i / 10.0)
		var z := garden.y + 7.6 * sin(TAU * i / 10.0)
		build_shrub_mound(Vector3(x, PAVEMENT, z), Vector3(1.85, 1.4, 1.38), paint.green, "", 811 + i)
	street_trees([garden + Vector2(-9.7, -7.5), garden + Vector2(-11.7, 6.6), garden + Vector2(10.2, -6.0),
		garden + Vector2(13.5, 6.2)], "MansionGarden")
	finish_section()


func _towers() -> void:
	var origin := Layout.LUXURY_TOWERS.position
	var positions := [Vector2(8.1, 11.2), Vector2(45.8, 26.0), Vector2(43.8, 9.0),
		Vector2(11.7, 40.0), Vector2(43.6, 42.0)]
	var storeys: Array[int] = [26, 31, 24, 28, 30]
	for tower in range(positions.size()):
		var center: Vector2 = origin + positions[tower]
		var footprint := center_rect(center, Vector2(12.6, 14.2))
		var height := TOWER_BASE + (storeys[tower] - 1) * TOWER_FLOOR
		begin_section(self, "MansionTowerLobby%02d" % tower)
		model_batch("estate_tower_base", world(center, PAVEMENT))
		square_solid(footprint)
		finish_section()
		begin_section(self, "MansionTowerFacade%02d" % tower)
		var count := ceili((storeys[tower] - 1) / 4.0)
		var segment_height := (height - TOWER_BASE) / count
		for band in range(count):
			var step := 1.0 if band < count - 2 else (0.93 if band < count - 1 else 0.84)
			var scale := Vector3(step, segment_height / 12.0, step)
			model_batch("estate_tower_band", world(center, TOWER_BASE + band * segment_height), Basis.from_scale(scale))
		model_batch("estate_tower_crown", world(center, height), Basis.from_scale(Vector3(0.84, 1, 0.84)))
		finish_section()


func _villas() -> void:
	var bounds := Layout.LUXURY_VILLAS
	var center := bounds.get_center()
	begin_section(self, "VillaCourtyardGardens")
	slab(bounds.grow(-0.36), PAVEMENT, PAVEMENT + 0.013, road.grass)
	var promenade := Rect2(bounds.position.x + 1.3, center.y - 3.0, bounds.size.x - 2.6, 6.0)
	slab(promenade, PAVEMENT + 0.017, PAVEMENT + 0.027, paint.garden_path)
	model_batch("estate_fountain", world(center), Basis.from_scale(Vector3(2.5, 1.24, 2.5)))
	model_batch("estate_pavilion", world(center + Vector2(-12.0, 0.0)))
	for i in range(7):
		var at := Vector2(bounds.position.x + 5.4 + i * 8.0, center.y + 3.6)
		tube(world(at), world(at, 0.85), 0.13, paint.iron)
		block(world(at, 0.78), Vector3(0.14, 0.13, 0.14), road.bulb)
	finish_section()
	for row in range(3):
		for column in range(4):
			var pos := bounds.position + Vector2(8.8 + column * 14.8, [7.7, 34.7, 46.3][row])
			_villa(pos, row * 4 + column)


func _villa(at: Vector2, index: int) -> void:
	var body := center_rect(at, Vector2(8.3, 7.4))
	begin_section(self, "VillaEntry%02d" % index)
	model_batch("estate_villa", world(at))
	square_solid(body)
	for side: float in [-1.0, 1.0]:
		var hedge := at + Vector2(side * 5.30, 0.07)
		for i in range(5):
			build_shrub_mound(world(hedge + Vector2(0, (i - 2) * 1.62)),
				Vector3(0.66, 0.77, 1.81), paint.green, "", 1200 + index * 11 + i)
	if index % 4 == 0:
		parked_sedan(at + Vector2(2.08, 5.1), Color("#4e5960"))
	finish_section()
