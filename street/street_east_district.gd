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
	_market()
	_houses()
	_village_main_street()
	_market_chess_table()
	_factory()
	update_signals(Layout.SignalPhase.EAST_GREEN)


func ground_height(at: Vector2) -> float:
	var village_y := _village_ground_height(at)
	if village_y > 0.0:
		return village_y
	var side_road := at.x > Layout.JUNCTION_WEST and at.x < Layout.JUNCTION_EAST
	if side_road or (at.y >= Layout.ROAD_NORTH_EDGE and at.y <= Layout.ROAD_SOUTH_EDGE):
		return 0.018
	if at.x >= Layout.JUNCTION_WEST - BRANCH_WALK and at.x <= Layout.JUNCTION_EAST + BRANCH_WALK:
		return 0.15
	if at.y >= Layout.SIDEWALK_BACK_EDGE and at.y <= 15.85:
		return 0.15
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
		span(pad.x, pad.y, -0.089, 0.065, Layout.BRANCH_END_NORTH, Layout.SIDEWALK_BACK_EDGE, palette.concrete)
		span(pad.x, pad.y, -0.089, 0.065, 15.85, Layout.BRANCH_END_SOUTH, palette.concrete)
	var walks := [Vector2(left - BRANCH_WALK, left), Vector2(right, right + BRANCH_WALK)]
	for side in walks:
		for run in [Vector2(Layout.BRANCH_END_NORTH, Layout.SIDEWALK_BACK_EDGE),
				Vector2(15.85, Layout.BRANCH_END_SOUTH)]:
			span(side.x, side.y, 0.061, 0.15, run.x, run.y, palette.paving)
	for curb_x in [left - 0.10, right + 0.10]:
		var road_dir := 1.0 if curb_x < center else -1.0
		for r_i in range(4):
			var run: Vector2 = [
				Vector2(Layout.BRANCH_END_NORTH, Layout.CROSSING_NORTH - 1.32),
				Vector2(Layout.CROSSING_NORTH + 1.32, -0.19),
				Vector2(south + 0.18, Layout.CROSSING_SOUTH - 1.23),
				Vector2(Layout.CROSSING_SOUTH + 1.23, Layout.BRANCH_END_SOUTH)
			][r_i]
			emit_curb_run(run.x, run.y, curb_x - 0.10, curb_x + 0.10, 0.015, 0.160, road_dir, false,
				palette.curb, r_i == 1 or r_i == 3, r_i == 0 or r_i == 2, run.x, run.y, palette.yellow, palette.black)
		for xing in [Layout.CROSSING_NORTH, Layout.CROSSING_SOUTH]:
			var apron: float = curb_x + (-0.36 if curb_x < center else 0.36)
			block(Vector3(apron, 0.152, xing), Vector3(0.55, 0.014, 2.43), palette.yellow)
			for i in range(10):
				block(Vector3(apron, 0.165, xing - 1.06 + i * 0.228),
					Vector3(0.49, 0.008, 0.041), palette.curb)
	for i in range(34):
		var z := -54.0 + i * 3.1
		if z < Layout.CROSSING_NORTH - 2.9 or z > Layout.CROSSING_SOUTH + 2.9:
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
	span(bounds.position.x - 0.15, bounds.end.x + 0.30, 0.064, 0.15, bounds.position.y, bounds.end.y, palette.concrete)
	finish_section()


func _factory() -> void:
	begin_section(self, "ShutteredHardwareWorks")
	var plot := Layout.FACTORY
	var left := plot.position.x
	var right := plot.end.x
	var front := plot.position.y
	var rear := plot.end.y
	var gate_left := left + 4.84
	var gate_right := gate_left + 6.42
	span(left, right, 0.065, 0.12, front, rear, palette.concrete)
	span(gate_left - 0.61, gate_right + 0.61, 0.065, 0.122, 15.85, front, palette.concrete)
	for edge in [left, right]:
		span(edge - 0.145, edge + 0.145, 0.12, 1.92, front, rear, palette.brick)
		span(edge - 0.20, edge + 0.20, 1.92, 2.03, front, rear, palette.curb)
		solid(edge - 0.15, edge + 0.15, front - 0.14, rear + 0.14)
	for segment in [Vector2(left, gate_left), Vector2(gate_right, right)]:
		span(segment.x, segment.y, 0.12, 1.91, front - 0.145, front + 0.145, palette.brick)
		span(segment.x - 0.042, segment.y + 0.042, 1.91, 2.035, front - 0.20, front + 0.20, palette.curb)
		solid(segment.x - 0.04, segment.y + 0.04, front - 0.15, front + 0.15)
	span(left, right, 0.12, 1.92, rear - 0.145, rear + 0.145, palette.brick)
	span(left, right, 1.92, 2.03, rear - 0.20, rear + 0.20, palette.curb)
	solid(left, right, rear - 0.16, rear + 0.16)
	_locked_gate(gate_left, gate_right, front)
	_warehouse(Rect2(left + 1.69, front + 6.86, 13.4, 10.43), 4.69, false)
	_warehouse(Rect2(right - 4.90, front + 8.17, 3.92, 8.80), 3.06, true)
	var rust_bin := CylinderMesh.new()
	rust_bin.top_radius = 0.28
	rust_bin.bottom_radius = 0.28
	rust_bin.height = 0.82
	rust_bin.radial_segments = 12
	for at in [Vector2(left + 2.65, front + 3.56), Vector2(left + 3.19, front + 4.04),
			Vector2(right - 2.26, front + 4.78)]:
		primitive(rust_bin, Vector3(at.x, 0.53, at.y), palette.rust)
		for y in [0.37, 0.68, 0.93]:
			var lip := rust_bin.duplicate() as CylinderMesh
			lip.height = 0.043
			lip.top_radius = 0.294
			lip.bottom_radius = 0.294
			primitive(lip, Vector3(at.x, y, at.y), palette.sheet)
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
		block(Vector3(x, 1.27, z), Vector3(0.47, 2.34, 0.51), palette.plaster)
		block(Vector3(x, 2.48, z), Vector3(0.56, 0.13, 0.56), palette.curb)
		solid(x - 0.25, x + 0.25, z - 0.27, z + 0.27)
	for side: float in [-1.0, 1.0]:
		var center := middle + side * (right - left) * 0.25
		var width := (right - left) * 0.5 - 0.17
		block(Vector3(center, 0.92, z), Vector3(width, 1.40, 0.113), palette.rust)
		for i in range(20):
			var x := center - width * 0.5 + 0.082 + i * (width - 0.164) / 19.0
			block(Vector3(x, 0.915, z - 0.066), Vector3(0.031, 1.39, 0.041), palette.sheet)
		for x in [center - width * 0.5, center + width * 0.5]:
			bar(Vector3(x, 0.22, z), Vector3(x, 2.44, z), 0.085, palette.rust)
		for y in [0.24, 1.57, 2.42]:
			bar(Vector3(center - width * 0.5, y, z), Vector3(center + width * 0.5, y, z), 0.078, palette.rust)
		bar(Vector3(center - width * 0.49, 1.56, z + 0.08),
			Vector3(center + width * 0.49, 0.27, z + 0.08), 0.056, palette.sheet)
		for i in range(11):
			var flute := center - width * 0.5 + 0.12 + i * (width - 0.24) / 10.0
			bar(Vector3(flute, 1.60, z), Vector3(flute, 2.38, z), 0.041, palette.rust)
		for y in [0.52, 1.94]:
			var hinge_x := left + 0.24 if side < 0.0 else right - 0.24
			tube(Vector3(hinge_x, y - 0.073, z - 0.025), Vector3(hinge_x, y + 0.073, z - 0.025),
				0.115, palette.sheet)
	var plate := Vector3(middle - 1.60, 1.23, z - 0.088)
	beveled_panel(plate, Vector3(0.89, 0.268, 0.035), 0.012, palette.paper)
	text_front("厂区封闭", plate - Vector3(0, 0, 0.024), 0.132, Color("#784e42"), PI)
	var link := TorusMesh.new()
	link.inner_radius = 0.021
	link.outer_radius = 0.040
	link.rings = 12
	link.ring_segments = 8
	for side: float in [-1.0, 1.0]:
		for i in range(5):
			var chain_x := middle + side * (0.030 + i * 0.038)
			var chain_y := 1.24 + i * 0.019
			primitive(link, Vector3(chain_x, chain_y, z - 0.098), palette.sheet,
				Vector3(PI * 0.5, (i % 2) * 0.98, side * 0.28))
	block(Vector3(middle, 1.188, z - 0.141), Vector3(0.118, 0.101, 0.056), palette.rust)
	solid(left, right, z - 0.15, z + 0.15)


func _warehouse(plot: Rect2, eave: float, annex: bool) -> void:
	span(plot.position.x, plot.end.x, 0.12, eave, plot.position.y, plot.end.y, palette.brick)
	span(plot.position.x - 0.033, plot.end.x + 0.033, 0.12, 0.68, plot.position.y - 0.03,
		plot.end.y + 0.03, palette.concrete)
	_roof(plot, eave, 0.195, palette.sheet, palette.brick, false)
	var center := plot.get_center()
	for facing in [-1.0, 1.0]:
		var z := plot.end.y if facing > 0.0 else plot.position.y
		var y := 2.03 if annex else 2.96
		if annex:
			_window(Vector3(center.x, y, z + facing * 0.044), Vector2(1.84, 0.92), facing, true)
		else:
			for x in [center.x - 4.22, center.x, center.x + 4.22]:
				_window(Vector3(x, y + 0.14, z + facing * 0.044), Vector2(2.67, 1.39), facing, true)
			for x in [plot.position.x + 0.11, center.x - 2.25, center.x + 2.22, plot.end.x - 0.11]:
				block(Vector3(x, 2.47, z + facing * 0.07), Vector3(0.24, 4.49, 0.19), palette.plaster)
			block(Vector3(center.x, 1.03, z + facing * 0.062), Vector3(2.55, 1.83, 0.130), palette.shadow)
			for i in range(15):
				var x := center.x - 1.19 + i * 0.170
				block(Vector3(x, 1.04, z + facing * 0.149), Vector3(0.135, 1.77, 0.033), palette.sheet)
	if not annex:
		var sign := Vector3(center.x, 4.12, plot.position.y - 0.071)
		block(sign, Vector3(4.11, 0.48, 0.062), palette.plaster)
		text_front("兴华五金厂", sign - Vector3(0, 0, 0.046), 0.316, Color("#84594f"), PI)
		var chimney := Vector3(plot.end.x - 0.93, eave + 0.92, plot.end.y - 2.03)
		block(chimney + Vector3.UP * 0.61, Vector3(0.53, 1.83, 0.59), palette.brick)
		block(chimney + Vector3.UP * 1.54, Vector3(0.66, 0.16, 0.70), palette.concrete)
	solid(plot.position.x - 0.06, plot.end.x + 0.06, plot.position.y - 0.16, plot.end.y + 0.16)
