@tool
extends RefCounted

const ORIGIN := Vector2(640.0, 308.0)
const TILE_X := 37.0
const TILE_Y := 17.0
const HEIGHT := 39.0


static func on_screen(point: Vector2, height: float = 0.0) -> Vector2:
	return ORIGIN + Vector2(
		(point.x - point.y) * TILE_X,
		(point.x + point.y) * TILE_Y - height * HEIGHT
	)


static func world_direction(screen_direction: Vector2) -> Vector2:
	return Vector2(
		screen_direction.x / TILE_X + screen_direction.y / TILE_Y,
		screen_direction.y / TILE_Y - screen_direction.x / TILE_X
	).normalized()
