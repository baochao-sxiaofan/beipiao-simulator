@tool
extends Node2D

const Typeface = preload("res://scripts/typeface.gd")
const IsoProjection = preload("res://scripts/projection.gd")

const INK := Color("#383934")
const GRAPHITE := Color("#57584f")
const OCHRE := Color("#b1a588")
const ACCENT := Color("#a43d2c")
const PAPER := Color("#ddd4bf")


func point(x: float, z: float, h: float = 0.0) -> Vector3:
	return Vector3(x, z, h)


func screen(p: Vector3) -> Vector2:
	return IsoProjection.on_screen(Vector2(p.x, p.y), p.z)


func quad(rect: Rect2, h: float = 0.0) -> Array[Vector3]:
	return [
		point(rect.position.x, rect.position.y, h),
		point(rect.end.x, rect.position.y, h),
		point(rect.end.x, rect.end.y, h),
		point(rect.position.x, rect.end.y, h)
	]


func wash(points: Array[Vector3], fill: Color, edge: Color = Color.TRANSPARENT, width: float = 1.0) -> void:
	var outline := PackedVector2Array()
	for p in points:
		outline.append(screen(p))
	draw_colored_polygon(outline, fill)
	if edge.a > 0.0:
		outline.append(outline[0])
		draw_polyline(outline, edge, width, true)


func pencil(points: Array[Vector3], shade: Color = GRAPHITE, width: float = 1.0) -> void:
	var line := PackedVector2Array()
	for p in points:
		line.append(screen(p))
	draw_polyline(line, shade, width, true)


func front_face(x0: float, x1: float, z: float, base: float, top: float) -> Array[Vector3]:
	return [point(x0, z, base), point(x1, z, base), point(x1, z, top), point(x0, z, top)]


func side_face(x: float, z0: float, z1: float, base: float, top: float) -> Array[Vector3]:
	return [point(x, z0, base), point(x, z1, base), point(x, z1, top), point(x, z0, top)]


func chinese_font(weight: int = 400) -> FontVariation:
	return Typeface.at_weight(weight)
