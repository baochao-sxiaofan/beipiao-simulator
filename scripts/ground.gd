@tool
extends "res://scripts/iso_ink.gd"

const Town = preload("res://scripts/town_layout.gd")
const ASPHALT := Color("#a5a69a")
const CURB := Color("#857f6e")
const PAINT := Color("#d7cbae")
const YARD_COLORS := [
	Color("#ccc4aa"), Color("#c6c1a5"), Color("#cec2a2"), Color("#c7c5ac")
]

var street_font: FontVariation


func _draw() -> void:
	if street_font == null:
		street_font = chinese_font(650)
	_draw_outskirts()
	_draw_blocks()
	_draw_streets()
	_draw_square()
	_draw_weathering()
	_draw_street_names()


func _draw_outskirts() -> void:
	var border := Town.BOUNDS.grow(0.26)
	wash(quad(border), Color("#bfb599"), Color("#787261"), 1.3)
	wash(quad(Town.BOUNDS), Color("#c9c1a7"))

	# Open fields continue beyond the edge of the paved town.
	for field in [
		Rect2(2.0, -5.2, 15.0, 3.6), Rect2(29.0, -4.4, 17.0, 2.8),
		Rect2(-5.1, 12.0, 3.6, 9.0), Rect2(-4.6, 26.6, 3.4, 13.6),
		Rect2(51.35, 10.7, 4.2, 9.4), Rect2(51.7, 27.5, 4.1, 12.4),
		Rect2(2.2, 45.1, 15.7, 3.1), Rect2(30.0, 45.2, 16.6, 3.5)
	]:
		wash(quad(field), Color(0.61, 0.57, 0.42, 0.17), Color(0.39, 0.36, 0.28, 0.22))
		var horizontal: bool = field.size.x > field.size.y
		var rows: float = field.size.y if horizontal else field.size.x
		for i in range(1, int(rows / 0.41)):
			var offset := i * 0.41
			if horizontal:
				pencil([point(field.position.x, field.position.y + offset), point(field.end.x, field.position.y + offset)],
					Color(0.38, 0.36, 0.27, 0.23), 0.9)
			else:
				pencil([point(field.position.x + offset, field.position.y), point(field.position.x + offset, field.end.y)],
					Color(0.38, 0.36, 0.27, 0.23), 0.9)


func _draw_blocks() -> void:
	var blocks := Town.blocks()
	for i in range(blocks.size()):
		var block := blocks[i]
		wash(quad(block), Color("#d6ccb3"), CURB, 1.1)
		wash(quad(block.grow(-Town.SIDEWALK_WIDTH)), YARD_COLORS[i % YARD_COLORS.size()], Color("#ada28a"), 0.8)
		_draw_paving_joints(block)

	for yard in [
		Rect2(1.0, 11.0, 5.4, 8.7), Rect2(17.9, 11.8, 4.5, 6.1),
		Rect2(28.05, 14.7, 5.2, 5.1), Rect2(42.95, 11.0, 6.1, 7.5),
		Rect2(11.35, 25.25, 5.55, 6.6), Rect2(43.6, 25.3, 5.25, 7.6),
		Rect2(17.0, 39.0, 5.05, 3.9)
	]:
		wash(quad(yard), Color(0.55, 0.51, 0.43, 0.21), Color(0.42, 0.38, 0.32, 0.32), 0.85)


func _draw_paving_joints(block: Rect2) -> void:
	var curb_width := Town.SIDEWALK_WIDTH
	for i in range(1, int(block.size.x / 0.51)):
		var x := block.position.x + i * 0.51
		pencil([point(x, block.position.y + 0.045), point(x, block.position.y + curb_width)],
			Color("#a89e87"), 0.78)
		pencil([point(x, block.end.y - curb_width), point(x, block.end.y - 0.045)],
			Color("#a89e87"), 0.78)
	for i in range(1, int(block.size.y / 0.53)):
		var z := block.position.y + i * 0.53
		pencil([point(block.position.x + 0.045, z), point(block.position.x + curb_width, z)],
			Color("#a89e87"), 0.78)
		pencil([point(block.end.x - curb_width, z), point(block.end.x - 0.045, z)],
			Color("#a89e87"), 0.78)


func _draw_streets() -> void:
	for z in Town.EAST_WEST:
		wash(quad(Town.east_west_road(z)), ASPHALT)
	for x in Town.NORTH_SOUTH:
		wash(quad(Town.north_south_road(x)), ASPHALT)
	for z in Town.EAST_WEST:
		_draw_road_markings(z, Town.BOUNDS.size.x, Town.NORTH_SOUTH, false)
	for x in Town.NORTH_SOUTH:
		_draw_road_markings(x, Town.BOUNDS.size.y, Town.EAST_WEST, true)
	for x in Town.NORTH_SOUTH:
		for z in Town.EAST_WEST:
			_draw_crossing(x, z)


func _draw_road_markings(center: float, length: float, cross_streets: Array, vertical: bool) -> void:
	var edge := Town.ROAD_HALF_WIDTH - 0.12
	var last := 0.05
	for crossing in cross_streets:
		var stop: float = crossing - Town.ROAD_HALF_WIDTH - 0.19
		_draw_lane_segment(last, stop, center, edge, vertical)
		last = crossing + Town.ROAD_HALF_WIDTH + 0.19
	_draw_lane_segment(last, length - 0.05, center, edge, vertical)


func _draw_lane_segment(start: float, finish: float, center: float, edge: float, vertical: bool) -> void:
	for side in [-edge, edge]:
		pencil([_road_point(start, center + side, vertical), _road_point(finish, center + side, vertical)],
			Color("#c9c3b3"), 1.2)
	var at := start + 0.68
	while at + 0.37 < finish - 0.60:
		pencil([_road_point(at, center, vertical), _road_point(at + 0.45, center, vertical)], PAINT, 1.55)
		at += 1.09


func _road_point(along: float, across: float, vertical: bool) -> Vector3:
	if vertical:
		return point(across, along)
	return point(along, across)


func _draw_crossing(x: float, z: float) -> void:
	var edge := Town.ROAD_HALF_WIDTH + 0.32
	for i in range(7):
		var offset := -1.16 + i * 0.36
		wash(quad(Rect2(x - edge - 0.24, z + offset, 0.44, 0.14)), PAINT)
		wash(quad(Rect2(x + edge - 0.20, z + offset, 0.44, 0.14)), PAINT)
		wash(quad(Rect2(x + offset, z - edge - 0.24, 0.14, 0.44)), PAINT)
		wash(quad(Rect2(x + offset, z + edge - 0.20, 0.14, 0.44)), PAINT)


func _draw_square() -> void:
	var square := Town.SQUARE
	wash(quad(square), Color("#afa990"), Color("#787263"), 1.2)
	var paving := square.grow(-0.22)
	wash(quad(paving), Color("#c0b7a0"), Color("#9f957c"), 0.9)
	for column in range(1, int(paving.size.x / 0.50)):
		var x := paving.position.x + column * 0.50
		pencil([point(x, paving.position.y), point(x, paving.end.y)], Color("#a49b82"), 0.85)
	for row in range(1, int(paving.size.y / 0.50)):
		var z := paving.position.y + row * 0.50
		pencil([point(paving.position.x, z), point(paving.end.x, z)], Color("#a49b82"), 0.85)

	var center := square.get_center()
	var star: Array[Vector3] = []
	for i in range(16):
		var radius := 1.64 if i % 2 == 0 else 0.70
		var at := center + Vector2.from_angle(i * TAU / 16.0) * radius
		star.append(point(at.x, at.y))
	wash(star, Color("#ad9876"), Color("#827e65"), 1.05)
	var innermost: Array[Vector3] = []
	for i in range(24):
		var at := center + Vector2.from_angle(i * TAU / 24.0) * 0.42
		innermost.append(point(at.x, at.y))
	wash(innermost, Color("#8d8e77"), Color("#716a59"))
	_painted_name("镇广场", Vector2(center.x, square.end.y - 0.65), false, 17)


func _draw_weathering() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 6382
	for i in range(2190):
		var x := random.randf_range(0.18, Town.BOUNDS.end.x - 0.32)
		var z := random.randf_range(0.18, Town.BOUNDS.end.y - 0.28)
		var length := random.randf_range(0.055, 0.26)
		var shade := Color(0.27, 0.26, 0.22, random.randf_range(0.07, 0.29))
		pencil([point(x, z), point(x + length, z + 0.025)], shade, 0.82)
	for z in Town.EAST_WEST:
		for x in [3.3, 14.8, 30.5, 45.6]:
			var at := Vector2(x, z + random.randf_range(-1.1, 1.1))
			pencil([
				point(at.x, at.y), point(at.x + 0.19, at.y + 0.12),
				point(at.x + 0.30, at.y + 0.30), point(at.x + 0.58, at.y + 0.37)
			], Color("#7b7e71"), 0.86)
	for x in Town.NORTH_SOUTH:
		for z in [4.35, 17.55, 29.95, 39.35]:
			_draw_drain(Vector2(x - 1.42, z))


func _draw_drain(at: Vector2) -> void:
	wash(quad(Rect2(at, Vector2(0.27, 0.36))), Color("#797a70"), INK, 0.9)
	for i in range(4):
		var z := at.y + 0.06 + i * 0.074
		pencil([point(at.x + 0.035, z), point(at.x + 0.24, z)], INK, 0.76)


func _draw_street_names() -> void:
	for i in range(Town.EAST_WEST.size()):
		var z: float = Town.EAST_WEST[i]
		for x in [5.05, 21.2, 37.25, 46.25]:
			_painted_name(Town.EAST_WEST_NAMES[i], Vector2(x, z - 1.33), false, 15)
	for i in range(Town.NORTH_SOUTH.size()):
		var x: float = Town.NORTH_SOUTH[i]
		for z in [4.10, 15.05, 29.50, 40.8]:
			_painted_name(Town.NORTH_SOUTH_NAMES[i], Vector2(x + 1.10, z), true, 15)


func _painted_name(text: String, at: Vector2, vertical: bool, size: int) -> void:
	var tilt := atan2(IsoProjection.TILE_Y, IsoProjection.TILE_X)
	draw_set_transform(IsoProjection.on_screen(at), -tilt if vertical else tilt)
	var width := street_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(street_font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("#63665c"))
	draw_set_transform(Vector2.ZERO)
