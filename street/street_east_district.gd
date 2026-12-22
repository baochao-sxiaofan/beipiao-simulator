@tool
extends "res://street/street_village_main.gd"
const BRANCH_WALK := 3.80

var signals: Array[Dictionary] = []
var last_signal := -1


func _ready() -> void:
	palette = {
		"asphalt": ink("JunctionAsphalt", Color("#616362"), 3, 0.27),
		"concrete": ink("AlleyConcrete", Color("#969183"), 0, 0.30),
		"paving": ink("JunctionPavers", Color("#9d958c"), 2, 0.24),
		"curb": ink("JunctionKerb", Color("#a49d8e"), 10, 0.24),
		"white": ink("CrosswalkPaint", Color("#d8cfb6"), 0, 0.28),
		"yellow": ink("MarkingOchre", Color("#ba9f65"), 5, 0.22),
		"steel": ink("GalvanisedPosts", Color("#878784"), 9, 0.19),
		"black": ink("SignalHousing", Color("#383c3b"), 5, 0.16),
		"glass": ink("DustyHouseGlass", Color("#5d6d6b"), 4, 0.18),
		"paper": ink("StallCard", Color("#c3b89b"), 11, 0.20),
		"wood": ink("StallWeatheredTimber", Color("#8d785f"), 5, 0.32),
		"shadow": ink("RecessDark", Color("#49463d"), 0, 0.29),
		"brick": ink("AgedClayBrick", Color("#8e6e61"), 15, 0.38),
		"tile": ink("GreyRoofTile", Color("#716a63"), 10, 0.28),
		"sheet": ink("WarehouseSheetSteel", Color("#747770"), 9, 0.25),
		"rust": ink("GateRustedSteel", Color("#725144"), 9, 0.37),
		"plaster": ink("OldLimePlaster", Color("#b4a999"), 0, 0.34),
		"blue": ink("FadedStreetBlue", Color("#526b76"), 5, 0.20),
		"green": ink("PaleGreenIron", Color("#656e61"), 5, 0.25)
	}
	materials[palette.rust].set_shader_parameter("rust", 0.84)
	materials[palette.sheet].set_shader_parameter("rust", 0.39)
	_junction_ground()
	_traffic_lights()
	_houses()
	_market()
	_village_main_street()
	_market_chess_table()
	_factory()
	update_signals(Layout.SignalPhase.EAST_GREEN)


func ground_height(at: Vector2) -> float:
	var village_y := _village_ground_height(at)
	if village_y > 0.0:
		return village_y
	if Layout.WENMING_EAST_JOIN.has_point(at):
		return Layout.EXPANSION_ROAD_HEIGHT
	var side_road := at.x > Layout.JUNCTION_WEST and at.x < Layout.JUNCTION_EAST
	if side_road or (at.y >= Layout.ROAD_NORTH_EDGE and at.y <= Layout.ROAD_SOUTH_EDGE):
		return 0.018
	if at.x >= Layout.JUNCTION_WEST - BRANCH_WALK and at.x <= Layout.JUNCTION_EAST + BRANCH_WALK:
		return 0.15
	if at.y >= Layout.SIDEWALK_BACK_EDGE and at.y <= 15.85:
		return 0.15
	if Layout.FACTORY_GATE_APRON.has_point(at):
		return 0.122
	if Layout.MARKET.has_point(at):
		return 0.15
	return 0.067


func _junction_ground() -> void:
	begin_section(self, "XinghuaCrossroads")
	var left := Layout.JUNCTION_WEST
	var right := Layout.JUNCTION_EAST
	var center := (left + right) * 0.5
	var south := Layout.ROAD_SOUTH_EDGE
	var branches := [
		Vector2(Layout.BRANCH_END_NORTH, Layout.ROAD_NORTH_EDGE),
		Vector2(south, Layout.BRANCH_END_SOUTH)
	]
	for road in branches:
		span(left, right, -0.09, 0.0, road.x, road.y, palette.asphalt)
	var pads := [Vector2(Layout.DISTRICT_EDGE, left), Vector2(right, Layout.ROAD_END_EAST + 4.0)]
	for pad in pads:
		var north_runs := [Vector2(Layout.BRANCH_END_NORTH, Layout.SIDEWALK_BACK_EDGE)]
		if pad.x < left:
			north_runs = [Vector2(Layout.BRANCH_END_NORTH, Layout.JIANSHE_ROAD_Z.x),
				Vector2(Layout.JIANSHE_ROAD_Z.y, Layout.SIDEWALK_BACK_EDGE)]
		for run: Vector2 in north_runs:
			span(pad.x, pad.y, -0.089, 0.065, run.x, run.y, palette.concrete)
		if pad.x > left:
			span(pad.x, pad.y, -0.089, 0.065, 15.85, Layout.BRANCH_END_SOUTH, palette.concrete)
	var walks := [Vector2(left - BRANCH_WALK, left), Vector2(right, right + BRANCH_WALK)]
	for side in walks:
		var runs := [Vector2(Layout.BRANCH_END_NORTH, Layout.SIDEWALK_BACK_EDGE), Vector2(Layout.RIVER_NORTH_EDGE, Layout.BRANCH_END_SOUTH)]
		if side.x < left:
			runs = [Vector2(Layout.BRANCH_END_NORTH, Layout.JIANSHE_ROAD_Z.x),
				Vector2(Layout.JIANSHE_ROAD_Z.y, Layout.SIDEWALK_BACK_EDGE),
				Vector2(Layout.RIVER_NORTH_EDGE,Layout.WENMING_ROAD_NORTH),
				Vector2(Layout.WENMING_ROAD_SOUTH,Layout.BRANCH_END_SOUTH)]
		for run: Vector2 in runs:
			span(side.x, side.y, 0.061, 0.15, run.x, run.y, palette.paving)
	for curb_x in [left - 0.10, right + 0.10]:
		var road_dir := 1.0 if curb_x < center else -1.0
		var edges: Array[Vector2] = [
				Vector2(Layout.JIANSHE_ROAD_Z.y if curb_x < center else Layout.BRANCH_END_NORTH, Layout.CROSSING_NORTH - 1.32),
				Vector2(Layout.CROSSING_NORTH + 1.32, -0.19),
				Vector2(south + 0.18, Layout.CROSSING_SOUTH - 1.23),
				Vector2(Layout.CROSSING_SOUTH + 1.23, Layout.BRANCH_END_SOUTH)
			]
		if curb_x < center:
			edges[3].y = Layout.WENMING_ROAD_NORTH
			edges.append(Vector2(Layout.WENMING_ROAD_SOUTH,Layout.BRANCH_END_SOUTH))
		for r_i in edges.size():
			var run := edges[r_i]
			emit_curb_run(run.x, run.y, curb_x - 0.10, curb_x + 0.10, 0.015, 0.160, road_dir, false,
				palette.curb, r_i in [1,3,4], r_i in [0,2] or (r_i==3 and curb_x<center), run.x, run.y, palette.yellow, palette.black)
		for xing in [Layout.CROSSING_NORTH, Layout.CROSSING_SOUTH]:
			var apron: float = curb_x + (-0.36 if curb_x < center else 0.36)
			block(Vector3(apron, 0.152, xing), Vector3(0.55, 0.014, 2.43), palette.yellow)
			for i in range(10):
				block(Vector3(apron, 0.165, xing - 1.06 + i * 0.228),
					Vector3(0.49, 0.008, 0.041), palette.curb)
	for z: float in [Layout.WENMING_ROAD_NORTH-1.48,Layout.WENMING_ROAD_SOUTH+1.48]:
		for i in 13:
			block(Vector3(left+.62+i*.636,.014,z),Vector3(.3,.016,2.15),palette.white)
	for i in range(37):
		var z := -54.0 + i * 3.1
		if z > Layout.WENMING_ROAD_NORTH-3.4 and z < Layout.WENMING_ROAD_SOUTH+3.4:
			continue
		if (z > Layout.JIANSHE_ROAD_Z.y + 3.0 and z < Layout.CROSSING_NORTH - 2.9) or z > Layout.CROSSING_SOUTH + 2.9:
			block(Vector3(center, 0.009, z), Vector3(0.096, 0.016, 1.64), palette.yellow)
	for x in [Layout.CROSSING_WEST, Layout.CROSSING_EAST]:
		for i in range(13):
			block(Vector3(x, 0.014, 0.58 + i * 0.637), Vector3(2.33, 0.016, 0.298), palette.white)
	for z in [Layout.CROSSING_NORTH, Layout.CROSSING_SOUTH]:
		for i in range(13):
			block(Vector3(left + 0.59 + i * 0.637, 0.014, z),
				Vector3(0.298, 0.016, 2.43), palette.white)
	var center_z := south * 0.5
	for lane in [
		[Vector2(Layout.CROSSING_WEST - 1.80, center_z + south * 0.25), Vector2(0.28, south * 0.48)],
		[Vector2(Layout.CROSSING_EAST + 1.80, south * 0.25), Vector2(0.28, south * 0.48)],
		[Vector2(center - (right - left) * 0.25, Layout.CROSSING_NORTH - 1.89), Vector2((right - left) * 0.48, 0.28)],
		[Vector2(center + (right - left) * 0.25, Layout.CROSSING_SOUTH + 1.89), Vector2((right - left) * 0.48, 0.28)]
	]:
		var at: Vector2 = lane[0]
		var size: Vector2 = lane[1]
		block(Vector3(at.x, 0.014, at.y), Vector3(size.x, 0.018, size.y), palette.white)
	for at in [Vector2(left + 0.26, -8.3), Vector2(right - 0.26, -10.4),
			Vector2(left + 0.26, 14.8), Vector2(right - 0.26, 18.1),
			Vector2(70.5, 0.28), Vector2(81.75, 8.52)]:
		block(Vector3(at.x, 0.013, at.y), Vector3(0.28, 0.024, 0.56), palette.black)
		for rib in range(7):
			block(Vector3(at.x, 0.032, at.y - 0.22 + rib * 0.074),
				Vector3(0.24, 0.010, 0.023), palette.steel)
	finish_section()


func _traffic_lights() -> void:
	begin_section(self, "SignalMasts")
	var left := Layout.JUNCTION_WEST
	var right := Layout.JUNCTION_EAST
	var south := Layout.ROAD_SOUTH_EDGE
	var corners := [
		Vector3(left - 0.44, 0.0, -0.45), Vector3(right + 0.46, 0.0, -0.47),
		Vector3(left - 0.43, 0.0, south + 0.49), Vector3(right + 0.47, 0.0, south + 0.47)
	]
	for pole: Vector3 in corners:
		block(pole + Vector3.UP * 0.26, Vector3(0.39, 0.22, 0.39), palette.curb)
		tube(pole + Vector3.UP * 0.26, pole + Vector3.UP * 4.51, 0.147, palette.steel)
		for i in range(3):
			var y := 0.51 + i * 0.18
			tube(pole + Vector3.UP * y, pole + Vector3.UP * (y + 0.095), 0.155, palette.black)
		solid(pole.x - 0.19, pole.x + 0.19, pole.z - 0.19, pole.z + 0.19)
	var heads := [
		[Vector3(right + 0.46, 3.64, south - 2.85), -PI * 0.5, true, corners[3]],
		[Vector3(left - 0.44, 3.64, 2.70), PI * 0.5, true, corners[0]],
		[Vector3(right - 2.68, 3.64, -0.47), 0.0, false, corners[1]],
		[Vector3(left + 2.65, 3.64, south + 0.49), PI, false, corners[2]]
	]
	for head in heads:
		var at: Vector3 = head[0]
		var pole: Vector3 = head[3]
		tube(pole + Vector3.UP * 4.36, at + Vector3.UP * 0.72, 0.102, palette.steel)
		tube(at + Vector3.UP * 0.43, at + Vector3.UP * 0.72, 0.061, palette.steel)
		_signal_head(at, head[1], head[2])
	_signal_head(corners[1] + Vector3(-0.14, 2.30, 0.03), -PI * 0.5, true, 0.67)
	_signal_head(corners[0] + Vector3(0.11, 2.30, 0.09), 0.0, false, 0.67)
	_signal_head(corners[3] + Vector3(-0.14, 2.30, -0.03), PI, false, 0.67)
	_signal_head(corners[2] + Vector3(0.15, 2.30, 0.04), PI * 0.5, true, 0.67)
	var sign_at: Vector3 = corners[0] + Vector3(-0.63, 3.16, 0.12)
	beveled_panel(sign_at, Vector3(1.40, 0.33, 0.065), 0.017, palette.blue)
	text_front("兴华路", sign_at + Vector3(0, 0.003, 0.045), 0.217, Color("#e5e0d3"))
	finish_section()


func _signal_head(at: Vector3, yaw: float, east_west: bool, size: float = 1.0) -> void:
	var frame := Basis(Vector3.UP, yaw)
	beveled_panel(at, Vector3(0.39, 0.94, 0.24) * size, 0.026 * size, palette.black, Vector3(0, yaw, 0))
	for i in range(3):
		var lamp := CylinderMesh.new()
		lamp.top_radius = 0.098 * size
		lamp.bottom_radius = 0.098 * size
		lamp.height = 0.055 * size
		lamp.radial_segments = 18
		var label := "IntersectionLens%s%d" % ["EW" if east_west else "NS", i]
		var key := ink(label, Color("#383833"), 8, 0.12)
		var y := (0.262 - i * 0.264) * size
		var lens := primitive(lamp, at + frame * Vector3(0.0, y, 0.138 * size), key)
		lens.basis = frame * Basis(Vector3.RIGHT, PI * 0.5)
		block(at + frame * (Vector3(0, y / size + 0.082, 0.233) * size),
			Vector3(0.255, 0.032, 0.222) * size, palette.black, frame * Basis(Vector3.RIGHT, 0.13))
		if not signals.any(func(item: Dictionary) -> bool: return item.material == materials[key]):
			signals.append({"material": materials[key], "east_west": east_west, "color_index": i})


func update_signals(phase: Layout.SignalPhase) -> void:
	if phase == last_signal:
		return
	last_signal = phase
	var colors := [Color("#d65448"), Color("#dba849"), Color("#77a884")]
	for lamp in signals:
		var green := phase == (Layout.SignalPhase.EAST_GREEN if lamp.east_west else Layout.SignalPhase.NORTH_GREEN)
		var amber := phase == (Layout.SignalPhase.EAST_AMBER if lamp.east_west else Layout.SignalPhase.NORTH_AMBER)
		var active := 2 if green else (1 if amber else 0)
		var index: int = lamp.color_index
		var lit := index == active
		var material: ShaderMaterial = lamp.material
		material.set_shader_parameter("tint", colors[index] if lit else colors[index].darkened(0.78))
		material.set_shader_parameter("glow", 0.76 if lit else 0.0)


func _market() -> void:
	begin_section(self, "WestLaneGroundPad")
	var bounds := Layout.MARKET
	# Stop cleanly at VILLAGE_MARKET_LANE north curb (bounds.end.y) so the 2.37m lane stays lower than the sidewalk.
	span(bounds.position.x - 0.15, bounds.end.x + 0.30, 0.064, 0.15, bounds.position.y, bounds.end.y, palette.alley)
	finish_section()


func _factory() -> void:
	begin_section(self, "ShutteredHardwareWorks")
	var plot := Layout.FACTORY
	var left := plot.position.x
	var right := plot.end.x
	var front := plot.position.y
	var rear := plot.end.y
	var gate := Layout.FACTORY_GATE
	var gate_left := gate.x - 3.21
	var gate_right := gate.x + 3.21
	var apron := Layout.FACTORY_GATE_APRON
	span(left, right, 0.065, 0.12, front, rear, palette.alley)
	span(apron.position.x, apron.end.x, 0.065, 0.122, apron.position.y, apron.end.y, palette.alley)
	for edge in [left, right]:
		span(edge - 0.145, edge + 0.145, 0.12, 1.92, front, rear, palette.old_red)
		span(edge - 0.20, edge + 0.20, 1.92, 2.03, front, rear, palette.curb)
		solid(edge - 0.15, edge + 0.15, front - 0.14, rear + 0.14)
	for segment: Vector2 in [Vector2(left, gate_left), Vector2(gate_right, right)]:
		span(segment.x, segment.y, 0.12, 1.91, rear - 0.145, rear + 0.145, palette.old_red)
		span(segment.x - 0.042, segment.y + 0.042, 1.91, 2.035, rear - 0.20, rear + 0.20, palette.curb)
		solid(segment.x - 0.04, segment.y + 0.04, rear - 0.15, rear + 0.15)
	span(left, right, 0.12, 1.92, front - 0.145, front + 0.145, palette.old_red)
	span(left, right, 1.92, 2.03, front - 0.20, front + 0.20, palette.curb)
	solid(left, right, front - 0.16, front + 0.16)
	_locked_gate(gate_left, gate_right, rear)
	_factory_yard(plot,gate)
	_warehouse(Rect2(left + 1.69, front + 6.86, 13.4, 10.43), 5.46, false)
	_warehouse(Rect2(right - 4.90, front + 8.17, 3.92, 8.80), 3.06, true)
	var rust_bin := CylinderMesh.new()
	rust_bin.top_radius = 0.28
	rust_bin.bottom_radius = 0.28
	rust_bin.height = 0.82
	rust_bin.radial_segments = 12
	for at in [Vector2(left + 2.65, front + 3.56), Vector2(left + 3.19, front + 4.04),
			Vector2(right - 2.26, front + 4.78)]:
		primitive(rust_bin, Vector3(at.x, 0.53, at.y), palette.iron)
		for y in [0.37, 0.68, 0.93]:
			var lip := rust_bin.duplicate() as CylinderMesh
			lip.height = 0.043
			lip.top_radius = 0.294
			lip.bottom_radius = 0.294
			primitive(lip, Vector3(at.x, y, at.y), palette.iron)
	var oil := ink("OldYardOilMarks", Color("#6e695d"), 3, 0.36)
	for i in range(8):
		var stain := Vector3(left + 1.13 + i * 2.63, 0.122, front + 4.2 + sin(i * 2.43) * 1.23)
		var mark := CylinderMesh.new()
		mark.top_radius = 0.5
		mark.bottom_radius = 0.5
		mark.height = 0.005
		mark.radial_segments = 6 + i % 5
		primitive(mark, stain, oil).basis = Basis(Vector3.UP, 0.41 * i).scaled_local(Vector3(0.71, 1, 0.26 + i * 0.045))
	for i in range(8):
		var x := right - 1.02 - i * 0.108
		bar(Vector3(x, 0.18, front + 5.22), Vector3(x, 0.18, front + 6.65), 0.082, palette.wood)
	finish_section()


func _locked_gate(left: float, right: float, z: float) -> void:
	var middle := (left + right) * 0.5
	for x in [left, right]:
		block(Vector3(x, 1.27, z), Vector3(0.47, 2.34, 0.51), palette.lime)
		block(Vector3(x, 2.48, z), Vector3(0.56, 0.13, 0.56), palette.curb)
		solid(x - 0.25, x + 0.25, z - 0.27, z + 0.27)
	for side: float in [-1.0, 1.0]:
		var center := middle + side * (right - left) * 0.25
		var width := (right - left) * 0.5 - 0.17
		block(Vector3(center, 0.92, z), Vector3(width, 1.40, 0.113), palette.iron)
		for i in range(20):
			var x := center - width * 0.5 + 0.082 + i * (width - 0.164) / 19.0
			block(Vector3(x, 0.915, z + 0.066), Vector3(0.031, 1.39, 0.041), palette.iron)
		for x in [center - width * 0.5, center + width * 0.5]:
			bar(Vector3(x, 0.22, z), Vector3(x, 2.44, z), 0.085, palette.iron)
		for y in [0.24, 1.57, 2.42]:
			bar(Vector3(center - width * 0.5, y, z), Vector3(center + width * 0.5, y, z), 0.078, palette.iron)
		bar(Vector3(center - width * 0.49, 1.56, z - 0.08),
			Vector3(center + width * 0.49, 0.27, z - 0.08), 0.056, palette.iron)
		for i in range(11):
			var flute := center - width * 0.5 + 0.12 + i * (width - 0.24) / 10.0
			bar(Vector3(flute, 1.60, z), Vector3(flute, 2.38, z), 0.041, palette.iron)
		for y in [0.52, 1.94]:
			var hinge_x := left + 0.24 if side < 0.0 else right - 0.24
			tube(Vector3(hinge_x, y - 0.073, z + 0.025), Vector3(hinge_x, y + 0.073, z + 0.025),
				0.115, palette.iron)
	var plate := Vector3(middle - 1.60, 1.23, z + 0.088)
	beveled_panel(plate, Vector3(0.89, 0.268, 0.035), 0.012, palette.paper)
	text_front("厂区封闭", plate + Vector3(0, 0, 0.024), 0.132, Color("#784e42"))
	var link := TorusMesh.new()
	link.inner_radius = 0.021
	link.outer_radius = 0.040
	link.rings = 12
	link.ring_segments = 8
	for side: float in [-1.0, 1.0]:
		for i in range(5):
			var chain_x := middle + side * (0.030 + i * 0.038)
			var chain_y := 1.24 + i * 0.019
			primitive(link, Vector3(chain_x, chain_y, z + 0.098), palette.iron,
				Vector3(PI * 0.5, (i % 2) * 0.98, side * 0.28))
	block(Vector3(middle, 1.188, z + 0.141), Vector3(0.118, 0.101, 0.056), palette.iron)
	solid(left, right, z - 0.15, z + 0.15)


func _factory_yard(plot: Rect2, gate: Vector2) -> void:
	var z := gate.y
	var dry := ink("FallowGrass",Color("#827443"),12,.28)
	var ivy := ink("FactoryIvy",Color("#465532"),12,.26)
	var scar := ink("FiredLettering",Color("#853b2c"),0,.25)
	for x: float in [plot.position.x+.1,68.,79.6,82.25,84.83,plot.end.x-.1]:
		block(Vector3(x,1.094,z),Vector3(.34,1.996,.43),palette.old_red)
		block(Vector3(x,2.1,z),Vector3(.436,.084,.522),palette.mortar)
	for i in 8:
		var x := 78.+i*1.055
		if i>=4: x+=.54
		block(Vector3(x,1.16,z+.157),Vector3(.916,.887,.041),palette.lime)
		text_front("安全生产严禁烟火"[i],Vector3(x,1.168,z+.187),.654,Color("#894639"))
	var plaque := Vector3(68.79,1.12,z+.191)
	block(plaque,Vector3(1.12,.612,.045),palette.iron)
	block(plaque+Vector3.BACK*.035,Vector3(1.047,.536,.028),palette.paper)
	text_front("危房禁入\n注意落物",plaque+Vector3.BACK*.056,.165,Color("#843623"))
	var rng:=RandomNumberGenerator.new()
	rng.seed=637
	for i in 96:
		var x:=rng.randf_range(plot.position.x,plot.end.x)
		var pos:=Vector3(x,.079,z+rng.randf_range(.22,.54))
		if i>=58:
			pos.z=rng.randf_range(plot.position.y+.28,plot.position.y+5.83)
			pos.y=.119
		elif absf(x-gate.x)<3.46:
			continue
		var h:=rng.randf_range(.32,1.26)
		mesh_batch(MeshKit.shrub_cluster_mesh(742),"weeds",pos,ivy if i%3 else dry,Basis.from_scale(Vector3(.67,h,.61)))
		if i%4==0:
			for j in 7:
				var tip:=pos+Vector3(rng.randf_range(-.21,.21),rng.randf_range(.27,.76),.1)
				tube(pos,tip,.009,dry)
				tube(tip,tip+Vector3(.036,.108,.012),.023,dry)
		if i%5==0:
			block(pos+Vector3.UP*.068,Vector3(.25,.121,.13),palette.old_red,Basis(Vector3.UP,x))
	for x: float in [66.15,69.85,77.39,82.56,86.75]:
		for i in 10:
			var at:=Vector3(x+.156*sin(i*1.68),.18+i*.21,z+.224)
			mesh_batch(MeshKit.shrub_cluster_mesh(902),"climber",at,ivy,Basis.from_scale(Vector3(.81,.91,.42)))
	# Freestanding stack with a tapered shaft, steel hoops, inspection ladder and flue.
	var stack:=Vector3(68.87,.12,22.61)
	var shaft:=MeshKit._lathe_y([Vector2(.97,0),Vector2(.97,1.81),Vector2(.85,2.14),
		Vector2(.521,10.72),Vector2(.583,10.87),Vector2(.583,11.29)],32)
	mesh_batch(shaft,"KilnStack",stack,palette.old_red)
	for j in 7:
		var y:=2.35+j*1.438
		var diameter:=1.71-(y-2.14)*.075
		tube(stack+Vector3.UP*y,stack+Vector3.UP*(y+.063),diameter,palette.iron)
	tube(stack+Vector3.UP*11.29,stack+Vector3.UP*11.33,1.207,palette.iron)
	tube(stack+Vector3.UP*11.33,stack+Vector3.UP*11.34,1.016,palette.black)
	for side: float in [-1.,1.]:
		bar(stack+Vector3(.99,.38,.22*side),stack+Vector3(.708,11.48,.22*side),.031,palette.iron)
	for j in 36:
		var foot:=stack+Vector3(.99-.00786*j,.41+.31*j,0)
		bar(foot-Vector3.BACK*.23,foot+Vector3.BACK*.23,.027,palette.iron)
	tube(stack+Vector3.UP*1.71,stack+Vector3(0,1.71,1.75),.826,palette.iron)
	for i in 5:
		var x:=plot.position.x+.62+i*5.18
		block(Vector3(x,1.165,plot.position.y),Vector3(.32,2.024,.42),palette.mortar)
	for i in 13:
		var pipe_pos:=Vector3(78.+(i%5)*.283,.286+floorf(i/5.)*.254,20.869+.22*sin(i*2.48))
		mesh_batch(MeshKit.steel_pipe_mesh(),"salvage",pipe_pos,palette.iron,Basis(Vector3.RIGHT,PI*.5).scaled_local(Vector3(.27,3.64,.27)))
	for side: float in [-1.,1.]:
		var pier:=Vector3(gate.x+3.21*side,2.54,z)
		tube(pier,pier+Vector3.UP*.24,.089,palette.iron)
		tube(pier+Vector3.UP*.24,pier+Vector3.UP*.432,.248,palette.sodium_lamp if side<0 else palette.glass)
		tube(pier+Vector3.UP*.434,pier+Vector3.UP*.488,.341,palette.iron)
		if side<0:
			_add_night_lamp(pier+Vector3(0,.22,.195),Color("#ffb662"),1.72,5.35)
	# The old sliding doors remain locked. Mark the loading exclusion zone inside.
	for i in 9:
		block(Vector3(71.55+i*.54,.128,36.6),Vector3(.20,.009,.76),scar,Basis(Vector3.UP,.48))


func _steel_sash(at: Vector3, width: float, h: float, frame: Basis, offset: int) -> void:
	var shadow := ink("WorksBlackout",Color("#232626"),0,.12)
	var smoked := ink("SootGlass",Color("#435252"),4,.24)
	var panes:=maxi(4,roundi(width/.45))
	block(at,Vector3(width+.10,h+.10,.057),shadow,frame)
	for i in panes:
		for j in 4:
			var n:=(offset+i*7+j*17+i*j)%13
			if n==0 or n==3: continue
			var cell:=at+frame*Vector3(width*((i+.5)/panes-.5),h*((j+.5)/4.-.5),.041)
			block(cell,Vector3(width/panes-.024,h*.25-.022,.014),palette.glass if n>8 else smoked,frame)
	for i in panes+1:
		block(at+frame*Vector3(width*(float(i)/panes-.5),0,.056),Vector3(.032,h,.04),palette.iron,frame)
	for j in 5:
		block(at+frame*Vector3(0,(j-2)*h*.25,.056),Vector3(width,.036,.053),palette.iron,frame)
	block(at+frame*Vector3(0,-h*.5-.074,.067),Vector3(width+.29,.13,.286),palette.mortar,frame)


func _warehouse(plot: Rect2, eave: float, annex: bool) -> void:
	var x:=plot.get_center().x
	var z:=plot.end.y
	var back:=plot.position.y
	var w:=plot.size.x
	var d:=plot.size.y
	span(plot.position.x,plot.end.x,.12,eave,back,z,palette.lime if annex else palette.old_red)
	span(plot.position.x-.031,plot.end.x+.031,.12,.647,back-.058,z+.058,palette.mortar)
	solid(plot.position.x-.06,plot.end.x+.06,back-.16,z+.16)
	if annex:
		_flat_roof(plot,eave)
		_home_door(Vector3(x+.925,1.219,z+.091),1.,17)
		_steel_sash(Vector3(x-.761,1.58,z+.04),1.647,1.19,Basis.IDENTITY,11)
		block(Vector3(x,2.695,z+.325),Vector3(w+.2,.096,.83),palette.iron,Basis(Vector3.RIGHT,.15))
		text_front("值 班 室",Vector3(x+.926,2.46,z+.039),.202,Color("#80392b"))
		for i in 3:
			_steel_sash(Vector3(plot.end.x+.046,1.72,back+1.39+i*2.89),1.72,1.23,Basis(Vector3.UP,PI*.5),i)
		return
	_roof(plot,eave,.209,palette.iron,palette.old_red,false)
	for side: float in [-1.,1.]:
		var frame:=Basis(Vector3.UP,0. if side>0 else PI)
		var face:=z if side>0 else back
		for i in 3:
			var cx:=x+(i-1)*4.41
			if i!=1 or side<0:
				_steel_sash(Vector3(cx,2.94,face+side*.082),3.39,2.52,frame,i*7)
		for dx: float in [-6.51,-2.215,2.215,6.51]:
			block(Vector3(x+dx,eave*.5,face+side*.078),Vector3(.33,eave,.286),palette.mortar)
		block(Vector3(x,eave-.21,face+.16*side),Vector3(w+.18,.28,.259),palette.patched)
		var edge:=x+side*w*.5
		for i in 3:
			var az:=back+(i+.5)*d/3.
			_steel_sash(Vector3(edge+.055*side,2.969,az),2.67,2.29,Basis(Vector3.UP,PI*.5*side),i*5)
		for i in 4:
			block(Vector3(edge+.1*side,eave*.5,back+i*d/3.),Vector3(.281,eave,.274),palette.patched)
		tube(Vector3(edge-.23*side,.32,z+.294),Vector3(edge-.23*side,5.371,z+.294),.131,palette.iron)
	# Continuous high-level daylight monitor and its projecting rain cap.
	var ridge:=plot.get_center().y
	block(Vector3(x,6.601,ridge),Vector3(11.81,1.21,2.213),palette.iron)
	for side: float in [-1.,1.]:
		for i in 4:
			var c:=Vector3(x+(i-1.5)*2.88,6.748,ridge+side*1.123)
			_steel_sash(c,2.681,.724,Basis(Vector3.UP,0. if side>0. else PI),i+1)
		block(Vector3(x,7.368,ridge+side*.73),Vector3(12.35,.128,1.522),palette.iron,Basis(Vector3.RIGHT,side*.157))
	for i in 6:
		block(Vector3(x+(i-2.5)*1.918,5.888,z-1.146),Vector3(.87,.059,1.86),palette.iron,Basis(Vector3.RIGHT,.206))
	# Deep loading bay, tracked sliding steel doors, gussets and a sagging lintel cable.
	block(Vector3(x,1.961,z+.08),Vector3(3.787,3.712,.14),palette.black)
	for side: float in [-1.,1.]:
		var cx:=x+side*.956
		block(Vector3(cx,1.938,z+.148),Vector3(1.8,3.55,.092),palette.iron)
		for j in 9:
			block(Vector3(cx+(j-4)*.197,1.934,z+.212),Vector3(.038,3.52,.053),palette.iron)
		bar(Vector3(cx-.84*side,.208,z+.235),Vector3(cx+.84*side,3.653,z+.235),.085,palette.iron)
		for h: float in [.232,1.865,3.648]:
			block(Vector3(cx,h,z+.243),Vector3(1.796,.084,.082),palette.iron)
		bar(Vector3(cx,4.19,z+.14),Vector3(cx,3.773,z+1.139),.039,palette.iron)
	block(Vector3(x,3.84,z+.597),Vector3(4.614,.112,1.29),palette.iron,Basis(Vector3.RIGHT,.117))
	var sign:=Vector3(x,4.64,z+.149)
	block(sign,Vector3(4.06,.795,.235),palette.lime)
	text_front("兴华五金厂",sign+Vector3.BACK*.136,.583,Color("#85372a"))
	_service_span(Vector3(x+2.22,4.87,z+.317),Vector3(x+9.22,3.29,z-.442),1.145,2)
	for side: float in [-1.,1.]:
		for i in 4:
			var pos:=Vector3(x+side*4.51+(i-1.5)*.665,1.037,z+.096)
			block(pos,Vector3(.537,.591,.029),palette.lime)
			text_front(("团结奋进" if side<0 else "质量第一")[i],pos+Vector3.BACK*.026,.425,Color("#863e30"))
