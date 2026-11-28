extends Control

const Town = preload("res://scripts/town_layout.gd")
const Typeface = preload("res://scripts/typeface.gd")

const PANEL := Vector2(256, 240)
const MAP_ORIGIN := Vector2(45, 57)
const MAP_SCALE := 3.82
const PAPER := Color("#e7dec7")
const EDGE := Color("#817b66")
const INK := Color("#494d43")
const PLAYER := Color("#345d58")

var title_face: FontVariation
var street_face: FontVariation
var buildings: Array[Rect2] = []
var player_point := Vector2.ZERO


func _ready() -> void:
	title_face = Typeface.at_weight(700)
	street_face = Typeface.at_weight(500)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = PANEL


func set_buildings(footprints: Array[Rect2]) -> void:
	buildings = footprints
	queue_redraw()


func set_player_position(player: Vector2) -> void:
	player_point = player
	queue_redraw()


func _draw() -> void:
	if title_face == null:
		return
	var area := Rect2(Vector2.ZERO, PANEL)
	draw_rect(area, PAPER)
	draw_rect(area, EDGE, false, 1.1)
	draw_string(title_face, Vector2(13, 25), "小镇地图", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
	draw_string(street_face, Vector2(213, 25), "北 ↑", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	draw_line(Vector2(12, 34), Vector2(PANEL.x - 12, 34), Color("#b8ab8b"), 1.0, true)

	var bounds := _map_rect(Town.BOUNDS)
	draw_rect(bounds, Color("#cfc4a7"))
	draw_rect(_map_rect(Town.SQUARE), Color("#a7ad8f"))
	for z in Town.EAST_WEST:
		draw_rect(_map_rect(Town.east_west_road(z)), Color("#a2a499"))
	for x in Town.NORTH_SOUTH:
		draw_rect(_map_rect(Town.north_south_road(x)), Color("#a2a499"))
	for footprint in buildings:
		var box := _map_rect(footprint)
		draw_rect(box, Color("#8b806a"))
		draw_rect(box, Color("#746d59"), false, 0.7)
	draw_rect(bounds, EDGE, false, 1.0)

	for i in range(Town.EAST_WEST.size()):
		var y := _map_point(Vector2(0, Town.EAST_WEST[i])).y
		draw_string(street_face, Vector2(11, y + 4.0), Town.EAST_WEST_NAMES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
	for i in range(Town.NORTH_SOUTH.size()):
		var x := _map_point(Vector2(Town.NORTH_SOUTH[i], 0)).x
		var label: String = Town.NORTH_SOUTH_NAMES[i]
		var width := street_face.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(street_face, Vector2(x - width * 0.5, 50), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)

	var pin := _map_point(player_point)
	draw_circle(pin, 4.9, Color("#fff0d2"), true, -1, true)
	draw_circle(pin, 3.6, PLAYER, true, -1, true)


func _map_point(point: Vector2) -> Vector2:
	return MAP_ORIGIN + (point - Town.BOUNDS.position) * MAP_SCALE


func _map_rect(rect: Rect2) -> Rect2:
	return Rect2(_map_point(rect.position), rect.size * MAP_SCALE)
