extends Node2D

const IsoProjection = preload("res://scripts/projection.gd")
const CONTOUR := Color("#333831")
const COAT := Color("#526760")
const SHADE := Color("#3b4e49")
const CLOTH_LIGHT := Color("#84918a")
const SKIN := Color("#c2a281")
const SCARF := Color("#af472f")

var walk_phase := 0.0
var moving := false
var facing := 1.0


func pose(world_point: Vector2, screen_input: Vector2, speed: float, delta: float) -> void:
	position = IsoProjection.on_screen(world_point)
	moving = speed > 0.12
	if moving:
		walk_phase = fmod(walk_phase + speed * delta * 6.3, TAU)
		if absf(screen_input.x) > 0.1:
			facing = signf(screen_input.x)
	else:
		walk_phase = 0.0
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(2.5, 0.5), 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, 15.0, Color(0.16, 0.16, 0.13, 0.26), true, -1.0, true)
	draw_set_transform(Vector2(0.0, -absf(sin(walk_phase)) * 1.9), 0.0, Vector2(facing, 1.0))
	var step := sin(walk_phase) * 6.8 if moving else 0.0

	_leg(Vector2(4, -22), Vector2(5 - step * 0.5, -12), Vector2(7 - step, -3), Color("#48504a"))
	_arm(Vector2(5, -41), Vector2(11 - step * 0.42, -35), Vector2(12 - step * 0.55, -25), SHADE)
	_leg(Vector2(-5, -22), Vector2(-5 + step * 0.5, -13), Vector2(-5 + step, -1), Color("#555852"))

	_shape([
		Vector2(-9, -46), Vector2(3, -47), Vector2(9, -42), Vector2(9, -22),
		Vector2(1, -20), Vector2(-10, -24), Vector2(-13, -37)
	], COAT, 1.65)
	_shape([Vector2(-8, -43), Vector2(-1, -44), Vector2(-1, -23), Vector2(-9, -25)], SHADE, 0.9)
	draw_line(Vector2(4, -40), Vector2(3, -25), CLOTH_LIGHT, 1.3, true)
	draw_line(Vector2(3, -29), Vector2(7, -28), CONTOUR, 1.1, true)
	draw_line(Vector2(-4, -30), Vector2(-1, -28), CLOTH_LIGHT, 1.0, true)

	_arm(Vector2(-9, -40), Vector2(-12 + step * 0.38, -34), Vector2(-11 + step * 0.62, -24), COAT)
	_shape([Vector2(-7, -47), Vector2(6, -48), Vector2(7, -44), Vector2(-3, -41), Vector2(-9, -43)], SCARF, 1.2)
	_shape([Vector2(-5, -44), Vector2(-2, -43), Vector2(-7, -36), Vector2(-11, -38)], SCARF, 1.05)

	_shape([
		Vector2(-7, -53), Vector2(-5, -60), Vector2(3, -62), Vector2(8, -57),
		Vector2(11, -53), Vector2(8, -51), Vector2(6, -47), Vector2(-1, -46), Vector2(-6, -49)
	], SKIN, 1.35)
	_shape([
		Vector2(-8, -52), Vector2(-9, -57), Vector2(-6, -62), Vector2(1, -65),
		Vector2(7, -62), Vector2(9, -57), Vector2(2, -56), Vector2(-3, -52)
	], Color("#46453c"), 1.25)
	draw_line(Vector2(-6, -58), Vector2(1, -62), Color("#8c8270"), 1.1, true)
	draw_line(Vector2(5, -54), Vector2(7, -54), CONTOUR, 1.2, true)
	draw_set_transform(Vector2.ZERO)


func _leg(hip: Vector2, knee: Vector2, foot: Vector2, color: Color) -> void:
	var line := PackedVector2Array([hip, knee, foot])
	draw_polyline(line, CONTOUR, 10.0, true)
	draw_polyline(line, color, 7.0, true)
	draw_line(knee + Vector2(-1.5, 0), foot + Vector2(-1.5, -2), Color("#898a7d"), 1.1, true)
	_shape([foot + Vector2(-4, -1), foot + Vector2(2, -2), foot + Vector2(8, 1), foot + Vector2(7, 3), foot + Vector2(-4, 3)],
		Color("#696356"), 1.15)


func _arm(shoulder: Vector2, elbow: Vector2, hand: Vector2, color: Color) -> void:
	var line := PackedVector2Array([shoulder, elbow, hand])
	draw_polyline(line, CONTOUR, 7.8, true)
	draw_polyline(line, color, 5.3, true)
	draw_circle(hand, 2.9, CONTOUR, true, -1.0, true)
	draw_circle(hand + Vector2(0.2, -0.1), 1.95, SKIN, true, -1.0, true)


func _shape(coords: Array[Vector2], color: Color, width: float) -> void:
	var points := PackedVector2Array(coords)
	draw_colored_polygon(points, color)
	points.append(points[0])
	draw_polyline(points, CONTOUR, width, true)
