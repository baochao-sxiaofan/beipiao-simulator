@tool
extends RefCounted

const BOUNDS := Rect2(0.0, 0.0, 50.0, 44.0)
const ROAD_HALF_WIDTH := 1.75
const SIDEWALK_WIDTH := 0.56

# X increases eastward. Z increases southward.
const EAST_WEST := [8.0, 22.0, 36.0]
const NORTH_SOUTH := [9.0, 25.0, 41.0]
const EAST_WEST_NAMES := ["北街", "中街", "南街"]
const NORTH_SOUTH_NAMES := ["西路", "中心路", "东路"]

const SQUARE := Rect2(27.6, 25.15, 6.9, 8.17)


static func east_west_road(z: float) -> Rect2:
	return Rect2(BOUNDS.position.x, z - ROAD_HALF_WIDTH, BOUNDS.size.x, ROAD_HALF_WIDTH * 2.0)


static func north_south_road(x: float) -> Rect2:
	return Rect2(x - ROAD_HALF_WIDTH, BOUNDS.position.y, ROAD_HALF_WIDTH * 2.0, BOUNDS.size.y)


static func blocks() -> Array[Rect2]:
	var columns := _block_ranges(BOUNDS.position.x, BOUNDS.end.x, NORTH_SOUTH)
	var rows := _block_ranges(BOUNDS.position.y, BOUNDS.end.y, EAST_WEST)
	var result: Array[Rect2] = []
	for row in rows:
		for column in columns:
			result.append(Rect2(column.x, row.x, column.y - column.x, row.y - row.x))
	return result


static func _block_ranges(start: float, finish: float, roads: Array) -> Array[Vector2]:
	var ranges: Array[Vector2] = []
	var edge := start
	for center in roads:
		ranges.append(Vector2(edge, center - ROAD_HALF_WIDTH))
		edge = center + ROAD_HALF_WIDTH
	ranges.append(Vector2(edge, finish))
	return ranges
