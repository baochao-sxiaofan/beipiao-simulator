@tool
extends "res://street/street_geometry.gd"

const Layout = preload("res://street/street_layout.gd")

enum Roof { TILES, CONCRETE, LEAN_TO, UPPER_ROOM }

var palette: Dictionary


func _window(at: Vector3, size: Vector2, facing: float, broken: bool) -> void:
	var grid: String = palette.steel if not broken else palette.rust
	block(at, Vector3(size.x + 0.12, size.y + 0.103, 0.12), palette.shadow)
	var columns := 2 if size.x < 2.0 else 5
	var width := size.x / columns
	for column in range(columns):
		var x := at.x - size.x * 0.5 + (column + 0.5) * width
		for row in range(2):
			if broken and (column + row * 3) % 5 == 2:
				continue
			block(Vector3(x, at.y + (row - 0.5) * size.y * 0.5, at.z + facing * 0.067),
				Vector3(width - 0.037, size.y * 0.5 - 0.039, 0.019), palette.glass)
	for column in range(columns + 1):
		block(Vector3(at.x - size.x * 0.5 + column * width, at.y, at.z + facing * 0.077),
			Vector3(0.033, size.y + 0.043, 0.036), grid)
	for i in [-1.0, 0.0, 1.0]:
		block(Vector3(at.x, at.y + i * size.y * 0.5, at.z + facing * 0.077),
			Vector3(size.x + 0.04, 0.035, 0.042), grid)
	block(Vector3(at.x, at.y - size.y * 0.5 - 0.08, at.z + facing * 0.05),
		Vector3(size.x + 0.21, 0.092, 0.24), palette.curb)


func _roof(plot: Rect2, eave: float, slope: float, roofing: String, wall: String, tiled: bool) -> void:
	var mid := plot.get_center()
	var half_depth := plot.size.y * 0.5 + 0.25
	var roof_length := sqrt(1.0 + slope * slope) * half_depth
	var roof_top := eave + slope * half_depth
	for side: float in [-1.0, 1.0]:
		var pitch := Basis(Vector3.RIGHT, side * atan(slope))
		var panel := Vector3(mid.x, eave + slope * half_depth * 0.5, mid.y + side * half_depth * 0.5)
		block(panel, Vector3(plot.size.x + 0.53, 0.131, roof_length + 0.045), roofing, pitch)
		var pitch_count := ceili((plot.size.x + 0.42) / (0.22 if tiled else 0.46))
		for i in range(pitch_count + 1):
			var x := lerpf(plot.position.x - 0.215, plot.end.x + 0.215, float(i) / pitch_count)
			var rib := panel + pitch * Vector3(x - mid.x, 0.073, 0.0)
			if tiled:
				var half_tile := pitch.z * roof_length * 0.5
				tube(rib - half_tile, rib + half_tile, 0.066, roofing)
			else:
				block(rib, Vector3(0.028, 0.022, roof_length), roofing, pitch)
		if tiled:
			var courses := ceili(roof_length / 0.28)
			for i in range(1, courses + 1):
				var course := panel + pitch * Vector3(0, 0.069, -roof_length * 0.5 + i * roof_length / courses)
				block(course, Vector3(plot.size.x + 0.48, 0.009, 0.016), palette.tile_edge, pitch)
		var gutter_z: float = mid.y + side * half_depth
		bar(Vector3(plot.position.x - 0.27, eave - 0.07, gutter_z),
			Vector3(plot.end.x + 0.27, eave - 0.07, gutter_z), 0.057, palette.steel)
	block(Vector3(mid.x, roof_top + 0.043, mid.y), Vector3(plot.size.x + 0.58, 0.16, 0.21), roofing)
	var gable := SurfaceTool.new()
	gable.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [plot.position.x, plot.end.x]:
		var north := Vector3(x, eave - 0.027, plot.position.y)
		var south := Vector3(x, eave - 0.027, plot.end.y)
		var peak := Vector3(x, roof_top - 0.036, mid.y)
		for point in ([north, peak, south] if x == plot.position.x else [north, south, peak]):
			gable.add_vertex(point)
	gable.generate_normals()
	primitive(gable.commit(), Vector3.ZERO, wall)


func _houses() -> void:
	_village_materials()
	begin_section(self, "VillageLanes")
	var lanes := section
	var plots := [
		# Back-lane residential dwellings behind Dongxiang & East Bungalow commercial avenue (varied heights for cluttered skyline)
		[Rect2(103.32, -22.88, 5.65, 6.65), Roof.UPPER_ROOM, 3, 2.95, 10],
		[Rect2(109.52, -23.84, 5.51, 5.28), Roof.CONCRETE, 2, 2.28, 11],
		[Rect2(105.11, -31.11, 7.49, 5.53), Roof.UPPER_ROOM, 1, 4.65, 15],
		[Rect2(103.81, -38.74, 6.37, 5.77), Roof.LEAN_TO, 0, 2.46, 18],
		[Rect2(66.78, -43.37, 5.05, 5.56), Roof.TILES, 1, 3.85, 19],
		[Rect2(73.63, -40.94, 7.25, 3.97), Roof.CONCRETE, 0, 2.38, 20],
		[Rect2(81.28, -44.16, 2.34, 5.42), Roof.LEAN_TO, 2, 3.25, 21],
		[Rect2(45.10, -29.48, 3.52, 5.78), Roof.CONCRETE, 2, 2.32, 22],
		[Rect2(44.98, -38.27, 3.64, 5.53), Roof.UPPER_ROOM, 0, 3.22, 23],
		[Rect2(92.31, 26.69, 5.35, 5.62), Roof.CONCRETE, 2, 2.34, 28],
		[Rect2(99.91, 25.72, 5.39, 7.39), Roof.LEAN_TO, 1, 4.55, 29],
		[Rect2(106.78, 27.82, 5.56, 5.42), Roof.UPPER_ROOM, 2, 2.80, 30],
	]
	for i in range(plots.size()):
		var plot: Array = plots[i]
		begin_section(lanes, "Dwelling%02d" % (i + 1))
		_dwelling(plot[0], plot[1], plot[2], plot[3], plot[4])
		finish_section()
	_courtyard(lanes, "MarketBackCourtyard", Rect2(73.62, -36.95, 7.25, 1.99), 0.24, false)

	begin_section(lanes, "AlleysAndHouseholdObjects")
	_lane_surface(Rect2(65.55, -38.34, 1.06, 4.21), true)
	_lane_surface(Rect2(91.90, 23.70, 22.50, 1.25), false)
	_lane_clothes(Vector3(74.04, 0.08, -36.48), Vector3(77.11, 0.08, -36.56), 2.04, 1)
	_lane_clothes(Vector3(108.48, 0.08, -28.74), Vector3(111.74, 0.08, -28.74), 2.11, 2)
	_lane_clothes(Vector3(94.90, 0.08, 24.35), Vector3(98.50, 0.08, 24.35), 2.05, 0)
	_doorstep_goods(Vector2(79.80, -35.56), 5)
	_doorstep_goods(Vector2(94.60, 26.05), 4)
	finish_section()


func _village_materials() -> void:
	palette["mortar"] = ink("VillageGreyBlock", Color("#96988a"), 15, 0.23)
	palette["old_red"] = ink("VillageWarmBrick", Color("#9a7161"), 15, 0.36)
	palette["patched"] = ink("VillageCementRepair", Color("#85827a"), 0, 0.34)
	palette["alley"] = ink("VillagePouredConcrete", Color("#aaa193"), 3, 0.34)
	palette["water"] = ink("GutterDamp", Color("#6b6b5d"), 3, 0.31)
	palette["yard_blue"] = ink("FadedVillageBlueTin", Color("#6b8090"), 9, 0.28)
	materials[palette.yard_blue].set_shader_parameter("rust", 0.25)
	palette["old_tile"] = ink("FadedClayRoof", Color("#887064"), 10, 0.28)
	palette["tile_edge"] = ink("RoofTileJoints", Color("#62594f"), 10, 0.18)
	palette["door_red"] = ink("FadedCourtyardRed", Color("#865447"), 5, 0.29)
	palette["washer"] = ink("VillageWashedFabric", Color("#acaca0"), 6, 0.26)
	palette["leaves"] = ink("LanePotLeaves", Color("#6f7755"), 12, 0.22)
	palette["wire_black"] = ink("TangledBlackCable", Color("#262729"), 5, 0.15)


func _dwelling(plot: Rect2, roof: Roof, wall_style: int, eave: float, index: int) -> void:
	var walls: Array[String] = [palette.plaster, palette.old_red, palette.mortar, palette.concrete]
	var wall := walls[wall_style]
	var front := plot.end.y
	var back := plot.position.y
	var left := plot.position.x
	var right := plot.end.x
	var center := plot.get_center()
	var high := eave
	span(left, right, 0.065, eave, back, front, wall)
	span(left - 0.016, right + 0.015, 0.066, 0.37, back - 0.016, front + 0.023, palette.patched)
	if roof == Roof.TILES:
		var clay: String = palette.old_tile if index % 2 == 0 else palette.tile
		_roof(plot, eave, 0.215 + (index % 3) * 0.064, clay, wall, true)
		high += (plot.size.y * 0.5 + 0.25) * (0.215 + (index % 3) * 0.064) + 0.15
	elif roof == Roof.LEAN_TO:
		high = _lean_to(plot, eave, palette.yard_blue if index % 2 == 0 else palette.sheet, wall)
	else:
		_flat_roof(plot, eave)
		high += 0.77
		if roof == Roof.UPPER_ROOM:
			var upper := Rect2(left + 0.36 + (index % 2) * 0.52, back + 0.36,
				plot.size.x - 0.63 - (index % 2) * 0.49, plot.size.y - 0.72)
			var top := eave + 2.12 + (index % 3) * 0.19
			var extension: String = palette.mortar if wall_style == 1 else palette.old_red
			span(upper.position.x, upper.end.x, eave + 0.044, top, upper.position.y, upper.end.y, extension)
			high = _lean_to(upper, top, palette.yard_blue if index % 2 == 0 else palette.sheet, extension)
			var window_at := Vector3(upper.get_center().x, eave + 1.19, upper.end.y + 0.049)
			_window(window_at, Vector2(1.52, 1.11), 1.0, false)
			_burglar_bars(window_at + Vector3(0, 0, 0.106), 1.46, 1.14)
			_air_conditioner(Vector3(upper.end.x - 0.56, eave + 0.65, upper.end.y + 0.19))
			_rooftop_tank(Vector3(upper.position.x + 0.45, high + 0.295, upper.position.y + 0.62), 0.69)
			# Asymmetric exterior welded roof-access iron ladder-stair on select upper-room dwellings
			if index % 2 == 1:
				var climb_x := left + 0.28
				var base_z := front + 0.34 if front > 0.0 else back - 0.34
				var top_z := front + 0.10 if front > 0.0 else back - 0.10
				for rail_dx: float in [-0.19, 0.19]:
					bar(Vector3(climb_x + rail_dx, 0.08, base_z), Vector3(climb_x + rail_dx, eave + 0.16, top_z), 0.024, palette.rust)
				for ri in range(8):
					var t := (float(ri) + 0.5) / 8.0
					var ry := lerpf(0.24, eave + 0.04, t)
					var rz := lerpf(base_z, top_z, t)
					block(Vector3(climb_x, ry, rz), Vector3(0.36, 0.026, 0.11), palette.steel)
				bar(Vector3(climb_x - 0.20, 0.95, lerpf(base_z, top_z, 0.3)),
					Vector3(climb_x - 0.20, eave + 0.85, top_z), 0.020, palette.rust)
			high += 0.69
		elif index % 3 != 0:
			_rooftop_tank(Vector3(right - 0.73, eave + 0.45, back + 0.80), 0.74)
	camera_covers[section] = AABB(Vector3(left - 0.25, 0.06, back - 0.27),
		Vector3(plot.size.x + 0.50, high, plot.size.y + 1.05))
	solid(left, right, back - 0.072, front + 0.074)
	var facing := -1.0 if front > 0.0 else 1.0
	var facade := front if facing > 0.0 else back
	var door_x := lerpf(left, right, [0.22, 0.69, 0.45, 0.77][index % 4])
	_home_door(Vector3(door_x, 1.17, facade + facing * 0.075), facing, index)
	var window_x := lerpf(left, right, 0.73 if door_x < center.x else 0.25)
	var window := Vector3(window_x, 1.56 + sin(index * 1.35) * 0.17, facade + facing * 0.048)
	var window_width := minf(1.52, plot.size.x * 0.35)
	_window(window, Vector2(window_width, 0.88 + (index % 3) * 0.124), facing, false)
	if facing > 0.0 and index % 3 != 2:
		_burglar_bars(window + Vector3(0, 0, 0.106), window_width, 1.10)
	if index % 3 == 0:
		var lintel := Vector3(door_x, 2.31, facade + facing * 0.29)
		block(lintel, Vector3(1.53, 0.074, 0.63), palette.yard_blue if index % 2 == 0 else palette.sheet,
			Basis(Vector3.RIGHT, facing * 0.146))
		for x in [door_x - 0.67, door_x + 0.67]:
			bar(Vector3(x, 2.02, facade + facing * 0.040),
				Vector3(x, 2.24, facade + facing * 0.56), 0.039, palette.rust)
	if index % 4 == 0 and facing > 0.0:
		_air_conditioner(Vector3(window_x, 0.87, facade + 0.16))
	var patch_x := left + 0.09
	block(Vector3(patch_x, 0.85 + index % 3 * 0.11, front + 0.021),
		Vector3(0.15 + index % 3 * 0.11, 1.05, 0.031), palette.old_red if wall_style != 1 else palette.plaster)
	_window(Vector3(center.x, 1.64, back - 0.048), Vector2(0.91 + index % 4 * 0.13, 0.76), -1.0, false)
	if eave >= 3.80:
		var up_win_w := minf(1.36, plot.size.x * 0.34)
		for wx_t: float in [0.28, 0.72]:
			var uw := Vector3(lerpf(left, right, wx_t), eave - 1.15, facade + facing * 0.048)
			_window(uw, Vector2(up_win_w * 0.85, 0.94), facing, false)
			_burglar_bars(uw + Vector3(0, 0, facing * 0.102), up_win_w * 0.85, 1.02)
	if index in [0, 7, 16, 20, 28]:
		var usable_z := front if facing > 0.0 else back
		var canopy_x := clampf(window_x, left + 1.02, right - 1.02)
		_corrugated_awning(Vector3(canopy_x, 2.37, usable_z), 1.82,
			1.24 if index in [0, 20] else 0.88, facing, index in [0, 20])
	_irregular_building_pipes(left, right, facade, facing, mini_eave_h(eave), high, index, eave >= 3.70)
	_irregular_wall_wires(left, right, facade, facing, mini_eave_h(eave), high, index)
	if roof == Roof.CONCRETE and index % 2 == 1:
		_solar_water_heater(Vector3(center.x - 0.3, eave + 0.084, center.y), 0.18 if index % 3 == 0 else -0.22)
	block(Vector3(right - 0.41, 1.69, front + 0.061), Vector3(0.179, 0.238, 0.083), palette.patched)


static func mini_eave_h(eave: float) -> float:
	return minf(eave, 2.85)


func _lean_to(plot: Rect2, eave: float, material: String, wall: String) -> float:
	var angle := 0.155
	var pitch := Basis(Vector3.RIGHT, angle)
	var slope := tan(angle)
	var depth := plot.size.y + 0.42
	var span_len := depth / cos(angle)
	var mid := plot.get_center()
	var roof_at := Vector3(mid.x, eave + slope * plot.size.y * 0.5 + 0.046, mid.y)
	# Masonry follows the pitch under the sheet, including the raised rear wall.
	var filler := SurfaceTool.new()
	filler.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z0 := plot.position.y
	var z1 := plot.end.y
	var x0 := plot.position.x
	var x1 := plot.end.x
	var high := eave + slope * plot.size.y + 0.018
	var rear_left := Vector3(x0, high, z0)
	var rear_right := Vector3(x1, high, z0)
	var foot_left := Vector3(x0, eave - 0.018, z0)
	var foot_right := Vector3(x1, eave - 0.018, z0)
	var front_left := Vector3(x0, eave + 0.018, z1)
	var front_right := Vector3(x1, eave + 0.018, z1)
	_panel_triangle(filler, foot_left, rear_left, front_left)
	_panel_triangle(filler, foot_right, front_right, rear_right)
	_panel_triangle(filler, foot_left, rear_right, rear_left)
	_panel_triangle(filler, foot_left, foot_right, rear_right)
	filler.generate_normals()
	primitive(filler.commit(), Vector3.ZERO, wall)
	block(roof_at, Vector3(plot.size.x + 0.43, 0.075, span_len), material, pitch)
	var count := ceili(plot.size.x / 0.23)
	for i in range(count + 1):
		var over := 0.043 if i % 9 != 0 else 0.066
		var x := lerpf(-plot.size.x * 0.5, plot.size.x * 0.5, float(i) / count)
		block(roof_at + pitch * Vector3(x, over, 0), Vector3(0.042, 0.030, span_len),
			material if i % 9 != 0 else palette.sheet, pitch)
	return roof_at.y + slope * depth * 0.5 + 0.11


func _flat_roof(plot: Rect2, eave: float) -> void:
	var left := plot.position.x
	var right := plot.end.x
	var front := plot.end.y
	var back := plot.position.y
	span(left - 0.13, right + 0.13, eave - 0.08, eave + 0.084, back - 0.13, front + 0.16, palette.patched)
	for x in [left, right - 0.11]:
		span(x, x + 0.11, eave + 0.08, eave + 0.43, back, front, palette.mortar)
	span(left, right, eave + 0.08, eave + 0.44, front - 0.12, front + 0.02, palette.mortar)
	span(left, right, eave + 0.08, eave + 0.39, back, back + 0.11, palette.plaster)


func _rooftop_tank(at: Vector3, height: float) -> void:
	var tank := CylinderMesh.new()
	tank.top_radius = 0.275
	tank.bottom_radius = 0.284
	tank.height = height
	tank.radial_segments = 18
	primitive(tank, at, palette.steel)
	var ring := tank.duplicate() as CylinderMesh
	ring.height = 0.028
	ring.top_radius = 0.296
	ring.bottom_radius = 0.296
	for y in [-0.27, -0.12, 0.10, 0.26]:
		primitive(ring, at + Vector3.UP * y, palette.patched)
	tube(at + Vector3(0.18, -0.31, 0.18), at + Vector3(0.19, -0.59, 0.34), 0.031, palette.rust)


func _home_door(at: Vector3, facing: float, index: int) -> void:
	var skin: String = [palette.door_red, palette.green, palette.blue, palette.wood][index % 4]
	var width := 1.02 + (index % 3) * 0.067
	block(at, Vector3(width + 0.14, 2.17, 0.131), palette.shadow)
	for side: float in [-1.0, 1.0]:
		var panel := at + Vector3(side * width * 0.25, -0.010, facing * 0.072)
		beveled_panel(panel, Vector3(width * 0.48, 2.03, 0.046), 0.012, skin)
		block(panel + Vector3(0, -0.573, facing * 0.027), Vector3(width * 0.41, 0.126, 0.019), palette.patched)
		block(at + Vector3(side * 0.073, -0.041, facing * 0.105), Vector3(0.026, 0.098, 0.036), palette.rust)
	# Vary household doorsteps so urban-village dwellings don't share uniform neat stairs.
	var stoop_style := index % 4
	if stoop_style == 0:
		block(at + Vector3(0.03, -0.975, facing * 0.12), Vector3(width + 0.24, 0.115, 0.30), palette.curb)
		block(at + Vector3(-0.04, -1.030, facing * 0.34), Vector3(width * 0.86, 0.052, 0.22), palette.patched)
		bar(at + Vector3(-width * 0.56, -0.98, facing * 0.42), at + Vector3(-width * 0.56, -0.24, facing * 0.42), 0.022, palette.rust)
		bar(at + Vector3(-width * 0.56, -0.24, facing * 0.42), at + Vector3(-width * 0.56, -0.10, facing * 0.06), 0.022, palette.rust)
	elif stoop_style == 1:
		block(at + Vector3(-0.08, -0.985, facing * 0.15), Vector3(width + 0.18, 0.108, 0.32), palette.old_red)
		block(at + Vector3(width * 0.42, -1.015, facing * 0.36), Vector3(0.30, 0.060, 0.34), palette.patched, Basis(Vector3.RIGHT, -facing * 0.18))
	elif stoop_style == 2:
		block(at + Vector3(0, -0.982, facing * 0.084), Vector3(width + 0.17, 0.104, 0.24), palette.curb)
		block(at + Vector3(0, -1.032, facing * 0.21), Vector3(width + 0.18, 0.044, 0.14), palette.patched)
	else:
		block(at + Vector3(0, -1.005, facing * 0.10), Vector3(width + 0.10, 0.075, 0.20), palette.patched)
	block(at + Vector3(0, -0.922, facing * 0.26), Vector3(width * 0.62, 0.014, 0.30), palette.door_red)
	if facing > 0.0:
		var number := at + Vector3(0.31, 1.146, 0.084)
		block(number, Vector3(0.29, 0.142, 0.033), palette.blue)
		text_front("%d 号" % (index + 7), number + Vector3(0, 0, 0.022), 0.082, Color("#eee2ce"))
		if index % 3 == 0:
			var notice := at + Vector3(width * 0.71, 0.32, 0.009)
			block(notice, Vector3(0.26, 0.20, 0.017), palette.paper)
			text_front("有房出租", notice + Vector3(0, 0.021, 0.012), 0.053, Color("#7a5247"))


func _burglar_bars(at: Vector3, width: float, height: float) -> void:
	for i in range(8):
		var x := at.x - width * 0.49 + i * width * 0.14
		bar(Vector3(x, at.y - height * 0.50, at.z), Vector3(x, at.y + height * 0.50, at.z),
			0.026, palette.rust)
	for y in [-height * 0.5, -height * 0.22, height * 0.5]:
		block(at + Vector3(0, y, 0.014), Vector3(width + 0.058, 0.030, 0.034), palette.steel)


func _air_conditioner(at: Vector3) -> void:
	rounded_block(at, Vector3(0.54, 0.37, 0.24), 0.024, palette.plaster)
	rounded_block(at + Vector3(0.0, 0.192, 0.004), Vector3(0.56, 0.020, 0.255), 0.008, palette.plaster)
	var cav := CylinderMesh.new()
	cav.top_radius = 0.125
	cav.bottom_radius = 0.125
	cav.height = 0.020
	cav.radial_segments = 14
	primitive(cav, at + Vector3(-0.085, 0.005, 0.116), palette.shadow, Vector3(PI * 0.5, 0.0, 0.0))
	for gi in range(5):
		var gy := -0.084 + float(gi) * 0.042
		var gw := sqrt(maxf(0.02, 0.125 * 0.125 - gy * gy)) * 2.0
		block(at + Vector3(-0.085, 0.005 + gy, 0.125), Vector3(gw, 0.009, 0.010), palette.patched)
	for i in range(6):
		block(at + Vector3(0.145, -0.11 + i * 0.042, 0.122), Vector3(0.13, 0.012, 0.010), palette.patched)
	tube(at + Vector3(0.24, -0.06, -0.05), at + Vector3(0.26, -0.18, -0.16), 0.022, palette.black)
	for x in [-0.22, 0.22]:
		bar(at + Vector3(x, -0.25, -0.137), at + Vector3(x, -0.179, 0.104), 0.027, palette.rust)


func _courtyard(parent: Node3D, title: String, yard: Rect2, opening: float, locked: bool) -> void:
	begin_section(parent, title)
	var floor_y := 0.065
	var left := yard.position.x
	var right := yard.end.x
	var back := yard.position.y
	var front := yard.end.y
	var gate := lerpf(left, right, opening)
	var half_gate := 0.64
	var face: String = palette.mortar if yard.size.x < 5.0 else palette.old_red
	span(left, right, floor_y, 0.085, back, front, palette.alley)
	for x: float in [left + 0.075, right - 0.075]:
		var wall_height := 1.58 if x < gate else 1.78
		span(x - 0.075, x + 0.075, floor_y, wall_height, back, front, palette.old_red)
		span(x - 0.108, x + 0.108, wall_height, wall_height + 0.062, back, front, palette.patched)
		solid(x - 0.075, x + 0.075, back, front)
	for segment: Vector2 in [Vector2(left, gate - half_gate), Vector2(gate + half_gate, right)]:
		span(segment.x, segment.y, floor_y, 1.46, front - 0.16, front, face)
		span(segment.x, segment.y, 0.066, 0.35, front - 0.17, front + 0.013, palette.patched)
		span(segment.x, segment.y, 1.43, 1.51, front - 0.202, front + 0.035, palette.old_red)
		solid(segment.x, segment.y, front - 0.18, front + 0.02)
	for x: float in [gate - half_gate - 0.069, gate + half_gate + 0.069]:
		block(Vector3(x, 0.91, front - 0.074), Vector3(0.18, 1.69, 0.22), palette.old_red)
		block(Vector3(x, 1.79, front - 0.074), Vector3(0.224, 0.079, 0.27), palette.curb)
	if locked:
		for side: float in [-1.0, 1.0]:
			var x := gate + side * half_gate * 0.5
			_gate_leaf(Vector3(x, 0.876, front - 0.052), Basis.IDENTITY, half_gate - 0.03)
			block(Vector3(gate + side * 0.044, 0.94, front - 0.008),
				Vector3(0.032, 0.11, 0.046), palette.rust)
		solid(gate - half_gate, gate + half_gate, front - 0.105, front + 0.005)
	else:
		for side: float in [-1.0, 1.0]:
			_gate_leaf(Vector3(gate + side * (half_gate - 0.04), 0.875, front - 0.37),
				Basis(Vector3.UP, PI * 0.5), half_gate - 0.03)
	span(gate - half_gate, gate + half_gate, floor_y, 0.11, front - 0.23, front + 0.011, palette.curb)
	var plate := Vector3(gate - half_gate - 0.31, 1.25, front + 0.03)
	block(plate, Vector3(0.31, 0.15, 0.020), palette.blue)
	var lane_name := "北巷" if yard.size.x > 5.0 else "东巷"
	text_front(lane_name, plate + Vector3(0, 0, 0.015), 0.082, Color("#e0ddd0"))
	var meter := Vector3(gate + half_gate + 0.24, 1.08, front + 0.017)
	block(meter, Vector3(0.18, 0.25, 0.069), palette.steel)
	block(meter + Vector3(0, 0.042, 0.039), Vector3(0.105, 0.082, 0.016), palette.glass)
	tube(meter + Vector3(0.048, 0.12, 0.001), meter + Vector3(0.048, 0.42, 0.001), 0.018, palette.black)
	finish_section()


func _gate_leaf(at: Vector3, tilt: Basis, width: float) -> void:
	block(at - Vector3.UP * 0.355, Vector3(width, 0.78, 0.044), palette.door_red, tilt)
	for y: float in [-0.73, 0.033, 0.735]:
		block(at + Vector3.UP * y, Vector3(width, 0.035, 0.058), palette.rust, tilt)
	for i in range(6):
		var x := lerpf(-width * 0.5, width * 0.5, float(i) / 5.0)
		block(at + tilt * Vector3(x, 0.38, 0), Vector3(0.024, 0.72, 0.029), palette.rust, tilt)


func _lane_surface(run: Rect2, vertical: bool) -> void:
	span(run.position.x, run.end.x, 0.060, 0.072, run.position.y, run.end.y, palette.alley)
	var axis := Vector3.BACK if vertical else Vector3.RIGHT
	var across := Vector3.RIGHT if vertical else Vector3.BACK
	var width := run.size.x if vertical else run.size.y
	var length := run.size.y if vertical else run.size.x
	var middle := run.get_center()
	var start := Vector3(middle.x, 0.074, middle.y) - axis * (length * 0.5)
	var gutter := start - across * (width * 0.5 - 0.105)
	var rotation := Basis.IDENTITY if vertical else Basis(Vector3.UP, PI * 0.5)
	block(gutter + axis * length * 0.5, Vector3(0.13, 0.006, length - 0.06), palette.water, rotation)
	for offset in range(1, floori(length / 1.2)):
		block(start + axis * (offset * 1.2 + sin(offset * 2.7) * 0.17),
			Vector3(width - 0.22, 0.005, 0.015), palette.patched, rotation)
		if offset % 3 == 1:
			var at := gutter + axis * (offset * 1.23)
			block(at, Vector3(0.22, 0.018, 0.35), palette.shadow, rotation)
			for i in range(5):
				block(at + axis * (-0.129 + i * 0.066) + Vector3.UP * 0.009,
					Vector3(0.18, 0.006, 0.019), palette.steel, rotation)


func _lane_clothes(first: Vector3, last: Vector3, height: float, variation: int) -> void:
	for post: Vector3 in [first, last]:
		tube(post, post + Vector3.UP * (height + 0.10), 0.055, palette.steel)
	var from := first + Vector3.UP * height
	var to := last + Vector3.UP * height
	var center := from.lerp(to, 0.5) - Vector3.UP * 0.08
	tube(from, center, 0.013, palette.rust)
	tube(center, to, 0.013, palette.rust)
	var fabrics: Array[String] = [palette.washer, palette.blue, palette.door_red, palette.washer]
	for i in range(4):
		var t := 0.18 + i * 0.18
		var at := from.lerp(to, t) - Vector3.UP * (minf(t, 1.0 - t) * 0.16)
		var width := 0.31 + ((i + variation) % 3) * 0.11
		var drop := 0.32 + ((i + 2 * variation) % 3) * 0.085
		var material := fabrics[(i + variation) % fabrics.size()]
		var tilt := Basis(Vector3.RIGHT, 0.06 + i * 0.039)
		block(at - Vector3.UP * drop * 0.48, Vector3(width, drop, 0.018), material, tilt)
		for side: float in [-1.0, 1.0]:
			block(at + Vector3(width * side * 0.36, 0.003, 0.009), Vector3(0.035, 0.067, 0.034), palette.wood)
		block(at - Vector3(0, drop * 0.93, 0.027), Vector3(width, 0.020, 0.020), material, tilt)


func _doorstep_goods(at: Vector2, index: int) -> void:
	var pot := CylinderMesh.new()
	pot.radial_segments = 12
	pot.top_radius = 0.15 + index % 3 * 0.031
	pot.bottom_radius = pot.top_radius * 0.76
	pot.height = 0.21 + index % 3 * 0.04
	var floor_y := 0.15 if at.y >= Layout.SIDEWALK_BACK_EDGE and at.y <= Layout.RIVER_NORTH_EDGE else 0.071
	for i in range(1 + index % 3):
		var center := Vector3(at.x + i * 0.37, floor_y, at.y + 0.11 * sin(float(i) * 1.7))
		primitive(pot, center + Vector3.UP * pot.height * 0.5, palette.door_red if i % 2 == 0 else palette.patched)
		var rim := pot.duplicate() as CylinderMesh
		rim.height = 0.041
		rim.top_radius += 0.025
		rim.bottom_radius = rim.top_radius
		primitive(rim, center + Vector3.UP * pot.height, palette.patched)
		for leaf in range(6):
			var angle := index * 2.3 + leaf * TAU / 6.0
			var stem := center + Vector3.UP * (pot.height - 0.002)
			var tip := stem + Vector3(cos(angle) * 0.16, 0.18 + (leaf % 3) * 0.045, sin(angle) * 0.16)
			tube(stem, tip, 0.018, palette.leaves)
			block(tip, Vector3(0.095, 0.025, 0.188), palette.leaves,
				Basis(Vector3.UP, -angle + PI * 0.5).rotated(Vector3.RIGHT, 0.43))
	if index % 2 == 1:
		var crate := Vector3(at.x - 0.31, floor_y + 0.104, at.y + 0.19)
		block(crate, Vector3(0.27, 0.21, 0.38), palette.blue)
		for i in range(3):
			block(crate + Vector3(0, (i - 1) * 0.052, 0.195), Vector3(0.21, 0.022, 0.016), palette.patched)


func _corrugated_awning(at: Vector3, width: float, depth: float, facing: float, posts: bool,
		bulb_key: String = "") -> void:
	var pitch := Basis(Vector3.RIGHT, facing * 0.139)
	var center := at + Vector3(0, -depth * 0.072, facing * depth * 0.5)
	block(center, Vector3(width, 0.056, depth), palette.yard_blue, pitch)
	var ribs := ceili(width / 0.146)
	for i in range(ribs):
		var rib := (i + 0.5) / ribs * width - width * 0.5
		block(center + pitch * Vector3(rib, 0.041, 0), Vector3(0.030, 0.024, depth),
			palette.sheet if i % 4 == 0 else palette.yard_blue, pitch)
	# Galvanized front eave fascia drip trim
	var front_edge := Vector3(at.x, at.y - depth * 0.135, at.z + facing * depth)
	block(front_edge, Vector3(width + 0.04, 0.055, 0.032), palette.steel)
	if not bulb_key.is_empty():
		# Alternating cloth valence tabs & small enamel-shaded awning doorway bulb
		var tabs := maxi(4, int(width / 0.36))
		var tab_w := width / float(tabs)
		for ti in range(tabs):
			var tx := at.x - width * 0.5 + (float(ti) + 0.5) * tab_w
			block(Vector3(tx, front_edge.y - 0.068, front_edge.z), Vector3(tab_w - 0.018, 0.10, 0.014),
				palette.door_red if ti % 2 == 0 else palette.washer)
		var l_pos := center + Vector3(0, -0.12, facing * 0.04)
		bar(center, l_pos, 0.010, palette.black)
		tube(l_pos + Vector3(0, 0.02, 0), l_pos - Vector3(0, 0.03, 0), 0.14, palette.green)
		tube(l_pos - Vector3(0, 0.03, 0), l_pos - Vector3(0, 0.09, 0), 0.048, bulb_key)
	for side: float in [-1.0, 1.0]:
		var x := at.x + side * (width * 0.5 - 0.085)
		var end := Vector3(x, at.y - depth * 0.12 - 0.045, at.z + facing * depth * 0.94)
		if posts:
			tube(Vector3(x, 0.075, end.z), end, 0.047, palette.rust)
			solid(x - 0.033, x + 0.033, end.z - 0.033, end.z + 0.033)
		else:
			bar(Vector3(x, at.y - 0.46, at.z), end, 0.028, palette.rust)


func _lane_wall_details(at: Vector2, facing: float, notice: String) -> void:
	var turn := facing * PI * 0.5
	var tilt := Basis(Vector3.UP, turn)
	var wall := Vector3(at.x, 1.46, at.y)
	var conduit := wall + Vector3(facing * 0.058, 0, -0.35)
	tube(conduit - Vector3.UP * 0.67, conduit + Vector3.UP * 1.19, 0.034, palette.steel)
	tube(conduit + Vector3.UP * 1.19, conduit + Vector3(0, 1.19, 0.71), 0.034, palette.steel)
	for i in range(3):
		var meter := wall + Vector3(facing * 0.071, -0.08, -0.21 + i * 0.19)
		block(meter, Vector3(0.15, 0.28, 0.11), palette.patched, tilt)
		block(meter + Vector3(facing * 0.062, 0.024, 0), Vector3(0.096, 0.085, 0.019), palette.glass, tilt)
	var card := wall + Vector3(facing * 0.025, 0.33, 0.11)
	block(card, Vector3(0.48, 0.17, 0.025), palette.paper, tilt)
	text_front(notice, card + Vector3(facing * 0.016, -0.006, 0), 0.072, Color("#7a5343"), turn)


func _crooked_pipe_run(points: Array[Vector3], diameter: float, pipe_mat: String,
		collar_mat: String, clamp_joints: bool = true) -> void:
	# Multi-segment hand-fitted pipe with sleeves and iron wall brackets at bends instead of rigid orthogonal pipes.
	for i in range(points.size() - 1):
		var a := points[i]
		var b := points[i + 1]
		tube(a, b, diameter, pipe_mat)
		if clamp_joints and i > 0 and i < points.size() - 1:
			var seg_dir := (b - a).normalized()
			tube(a - seg_dir * 0.035, a + seg_dir * 0.045, diameter * 1.32, collar_mat)
			block(a + Vector3(0.0, 0.0, 0.0), Vector3(diameter * 1.45, 0.026, diameter * 1.45), palette.rust)


func _irregular_building_pipes(left: float, right: float, front: float, facing: float,
		eave: float, top_y: float, seed_idx: int, tall: bool = true, upper_z_out: float = 0.0) -> void:
	# Slanted makeshift PVC drain stacks, diagonal branch taps, thin green/blue supply lines, and bent vents.
	var span_w := right - left
	if span_w < 1.8:
		return
	var z := front + facing * 0.065
	var zu := front + facing * (0.065 + upper_z_out)
	var drain_mat: String = palette.washer if seed_idx % 3 != 1 else palette.patched
	var on_left := seed_idx % 2 == 0
	var base_x := (left + 0.16) if on_left else (right - 0.18)
	var mid_x := clampf(base_x + (0.28 if on_left else -0.32) + sin(float(seed_idx) * 1.7) * 0.12, left + 0.14, right - 0.14)
	var top_x := clampf(mid_x + (-0.22 if seed_idx % 4 < 2 else 0.34), left + 0.18, right - 0.18)
	var pipe_top := minf(top_y - 0.16, eave + (2.75 if tall else 0.95))
	var jog_y := minf(eave + 0.42 + float(seed_idx % 3) * 0.18, pipe_top - 0.35)
	var pts_main: Array[Vector3] = [
		Vector3(base_x, 0.34, z + facing * 0.09),
		Vector3(base_x, 0.62, z + facing * 0.015),
		Vector3(mid_x, jog_y, zu + facing * 0.025),
		Vector3(top_x, pipe_top, zu + facing * 0.020),
	]
	_crooked_pipe_run(pts_main, 0.088 + float(seed_idx % 2) * 0.014, drain_mat, palette.patched)
	# Rainwater collector funnel at upper pipe top.
	tube(Vector3(top_x, pipe_top - 0.04, zu + facing * 0.04), Vector3(top_x, pipe_top + 0.10, zu + facing * 0.04),
		0.155, palette.sheet)
	# Slanted Y-branch pipe coming out of a bath/kitchen spandrel wall hole at an improvised 18-32 degree slope.
	if tall or seed_idx % 3 == 0:
		var tap_x := clampf(mid_x + (0.68 if on_left else -0.72), left + 0.28, right - 0.28)
		var tap_y := clampf(eave + 0.26 + sin(float(seed_idx)) * 0.14, eave + 0.02, pipe_top - 0.20) if tall else clampf(eave - 0.14, 2.28, pipe_top - 0.18)
		var join_y := maxf(2.05, tap_y - 0.56)
		var join_t := clampf((join_y - jog_y) / maxf(0.1, pipe_top - jog_y), 0.0, 1.0)
		var join_x := lerpf(mid_x, top_x, join_t)
		_crooked_pipe_run([
			Vector3(tap_x, tap_y, zu - facing * 0.03),
			Vector3(tap_x, tap_y, zu + facing * 0.05),
			Vector3(lerpf(tap_x, join_x, 0.62), lerpf(tap_y, join_y, 0.45), zu + facing * 0.055),
			Vector3(join_x, join_y, zu + facing * 0.025),
		], 0.058, palette.patched if drain_mat == palette.washer else palette.washer, palette.steel)
	# Thin blue/green PPR water & solar-heater riser crisscrossing awkwardly along walls.
	var supply_mat: String = palette.yard_blue if seed_idx % 2 == 1 else palette.green
	var sx0 := (right - 0.24) if on_left else (left + 0.24)
	var sx1 := clampf(sx0 + (-0.65 if on_left else 0.72), left + 0.20, right - 0.20)
	_crooked_pipe_run([
		Vector3(sx0, 0.28, z + facing * 0.015),
		Vector3(sx0 + (-0.06 if on_left else 0.07), eave - 0.18, z + facing * 0.020),
		Vector3(sx1, eave + 0.06 + sin(float(seed_idx)) * 0.10, zu + facing * 0.032),
		Vector3(sx1 + (-0.12 if seed_idx % 3 == 0 else 0.09), minf(top_y + 0.04, pipe_top + 0.12), zu + facing * 0.020),
	], 0.030, supply_mat, palette.rust, false)
	# Crooked galvanized upper-floor range-hood / exhaust elbow mounted on solid spandrel or pier (never in glass/doors).
	if seed_idx % 2 == 1:
		var on_pier_left := seed_idx % 4 == 1
		var vent_x := (left + 0.26) if on_pier_left else (right - 0.26)
		var vent_y := minf(top_y - 0.22, eave + 0.24) if tall else (eave - 0.12)
		var zv := zu if vent_y >= eave else z
		_crooked_pipe_run([
			Vector3(vent_x, vent_y, zv - facing * 0.04),
			Vector3(vent_x, vent_y - 0.05, zv + facing * 0.22),
			Vector3(vent_x + (0.20 if on_pier_left else -0.20), vent_y - 0.30, zv + facing * 0.30),
		], 0.128, palette.sheet, palette.steel)


func _irregular_wall_wires(left: float, right: float, front: float, facing: float,
		eave: float, top_y: float, seed_idx: int, upper_z_out: float = 0.0) -> void:
	# Chaotic broadband/power bundles slanting across masonry faces and creeping along wall edges.
	var span_w := right - left
	if span_w < 1.6:
		return
	var wire_key: String = palette.get("wire_black", palette.black)
	var accent_wire: String = palette.blue if seed_idx % 2 == 0 else palette.steel
	var z := front + facing * 0.075
	var zu := front + facing * (0.075 + upper_z_out)
	# Diagonal uneven wall-crossing bundles at inconsistent slopes across facades.
	var bundle_count := 3 if top_y < 3.8 else 5
	for bi in range(bundle_count):
		var ya := eave - 0.24 + float(bi % 3) * 0.56 + sin(float(seed_idx * 2 + bi) * 1.4) * 0.28
		var yb := eave + 0.18 + float((bi + 1) % 3) * 0.68 + cos(float(seed_idx + bi * 3) * 1.1) * 0.36
		ya = clampf(ya, 2.08, top_y - 0.12)
		yb = clampf(yb, 2.08, top_y - 0.12)
		var x_a := left + 0.05
		var x_b := right - 0.05
		var mat := accent_wire if bi == bundle_count - 1 else wire_key
		var dia := 0.012 if bi == bundle_count - 1 else 0.018
		var z_mid := zu if maxf(ya, yb) > eave else z
		var prev := Vector3(x_a, ya, z_mid + facing * float(bi % 3) * 0.012)
		for seg in range(1, 8):
			var t := float(seg) / 7.0
			var sag := (0.11 + float(bi) * 0.032) * sin(t * PI) + sin(t * TAU * 1.5 + float(seed_idx + bi)) * 0.045
			var z_j := z_mid + facing * (0.012 * float(bi % 3) + 0.018 * sin(t * PI + bi))
			var pt := Vector3(lerpf(x_a, x_b, t), clampf(lerpf(ya, yb, t) - sag, 1.98, top_y), z_j)
			tube(prev, pt, dia, mat)
			prev = pt
	# Wall-edge ("墙边") climbing vertical/wavy cable looms + skewed junction splitter box + loose hanging loops.
	for side_i in range(2):
		if (seed_idx + side_i) % 3 == 1:
			continue
		var edge_x := (left + 0.09) if side_i == 0 else (right - 0.10)
		var edge_top := clampf(top_y - 0.18 - float(side_i) * 0.45, 2.40, top_y)
		for strand in range(2):
			var prev_e := Vector3(edge_x + (float(strand) - 0.5) * 0.04, 0.38, zu + facing * 0.010)
			for seg in range(1, 7):
				var t := float(seg) / 6.0
				var wx := edge_x + sin(t * PI * 2.2 + float(seed_idx + strand * 2)) * 0.055
				var wy := lerpf(0.38, edge_top, t)
				var wz := zu + facing * (0.012 + 0.018 * absf(cos(t * PI + strand)))
				var next_e := Vector3(wx, wy, wz)
				tube(prev_e, next_e, 0.014 if strand == 0 else 0.011, wire_key)
				prev_e = next_e
		# Skewed fiber/junction box tucked right near the wall corner + dangling slack U-loop.
		var box_y := 1.48 + float((seed_idx + side_i) % 3) * 0.34
		var jbox := Vector3(edge_x + (0.06 if side_i == 0 else -0.06), box_y, z + facing * 0.015)
		block(jbox, Vector3(0.16, 0.21, 0.075), palette.patched, Basis(Vector3.BACK, 0.11 * (1.0 if side_i == 0 else -1.0)))
		var loop_p := jbox + Vector3(0.03 * (1.0 if side_i == 0 else -1.0), -0.10, facing * 0.015)
		for k in range(6):
			var t0 := float(k) / 6.0
			var t1 := float(k + 1) / 6.0
			var p0 := loop_p + Vector3(sin(t0 * PI) * 0.14 * (1.0 if side_i == 0 else -1.0), -sin(t0 * PI) * 0.34, facing * 0.015)
			var p1 := loop_p + Vector3(sin(t1 * PI) * 0.14 * (1.0 if side_i == 0 else -1.0), -sin(t1 * PI) * 0.34, facing * 0.015)
			tube(p0, p1, 0.013, wire_key)


func _solar_water_heater(at: Vector3, yaw: float = 0.0) -> void:
	# Iconic Chinese urban-village rooftop solar vacuum-tube water heater + white insulated cylinder tank.
	var rot := Basis(Vector3.UP, yaw)
	for lx: float in [-0.46, 0.46]:
		bar(at + rot * Vector3(lx, 0.0, 0.48), at + rot * Vector3(lx, 0.88, -0.34), 0.030, palette.rust)
		bar(at + rot * Vector3(lx, 0.0, -0.34), at + rot * Vector3(lx, 0.88, -0.34), 0.030, palette.rust)
	var tank := CylinderMesh.new()
	tank.top_radius = 0.195
	tank.bottom_radius = 0.195
	tank.height = 1.18
	tank.radial_segments = 14
	primitive(tank, at + rot * Vector3(0.0, 0.96, -0.34), palette.washer, Vector3(0.0, yaw, PI * 0.5))
	for band_x: float in [-0.44, 0.44]:
		block(at + rot * Vector3(band_x, 0.96, -0.34), Vector3(0.04, 0.41, 0.41), palette.sheet, rot)
	for ti in range(9):
		var tx := lerpf(-0.44, 0.44, float(ti) / 8.0)
		tube(at + rot * Vector3(tx, 0.10, 0.44), at + rot * Vector3(tx, 0.86, -0.26), 0.044, palette.blue)
	block(at + rot * Vector3(0.0, 0.10, 0.44), Vector3(0.96, 0.06, 0.08), palette.steel, rot)
