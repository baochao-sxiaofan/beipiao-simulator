@tool
extends "res://scripts/iso_ink.gd"

enum Kind { REPAIR, TENEMENT, RADIO, MARKET, PUMP, GROCERY, CLINIC, TREE, LAMP, COTTAGE }

@export var footprint := Rect2(2.8, 2.0, 3.4, 2.15):
	set(value):
		footprint = value
		queue_redraw()
@export_range(0.45, 5.0, 0.05) var wall_height := 1.88:
	set(value):
		wall_height = value
		queue_redraw()
@export_enum("修理铺", "住宅", "广播站", "商铺", "水泵房", "杂货铺", "诊所", "乔木", "路灯", "平房") var kind := 0:
	set(value):
		kind = value
		queue_redraw()

var sign_font: FontVariation


func _draw() -> void:
	if kind == Kind.TREE:
		_draw_tree()
		return
	if kind == Kind.LAMP:
		_draw_lamp()
		return
	if sign_font == null:
		sign_font = chinese_font(650)
	var x0 := footprint.position.x
	var x1 := footprint.end.x
	var z0 := footprint.position.y
	var z1 := footprint.end.y
	var h := wall_height
	var swatches: Array[Color] = _swatches()

	var shadow := footprint.grow(0.06)
	shadow.position += Vector2(0.24, -0.20)
	wash(quad(shadow), Color(0.26, 0.24, 0.18, 0.23))
	wash(quad(footprint.grow(0.11)), Color("#9d9580"), Color("#615e52"), 1.0)
	wash(side_face(x1, z0, z1, 0.0, h), swatches[1], INK, 1.65)
	wash(front_face(x0, x1, z1, 0.0, h), swatches[0], INK, 1.65)
	_draw_wall_marks(x0, x1, z0, z1, h)
	match kind:
		Kind.REPAIR:
			_shutter(x0 + 0.20, x0 + 1.58, z1, 1.30, Color("#8d8c7d"))
			_window(x0 + 1.85, x1 - 0.25, z1, 0.48, 1.28)
			_awning(x0, x1, z1, 1.53)
			_sign("修理铺", x0 + 2.46, z1 + 0.14, 1.73, Color("#ddd0ae"), ACCENT)
		Kind.TENEMENT:
			_draw_tenement(x0, x1, z0, z1)
		Kind.RADIO:
			_window(x0 + 1.64, x1 - 0.27, z1, 0.53, 1.52)
			_door(x0 + 0.27, x0 + 1.23, z1, 1.49, Color("#555d57"))
			_sign("广播站", x0 + 1.75, z1 + 0.045, 1.81, Color("#d9d2b7"), Color("#4a5b54"))
		Kind.MARKET:
			_shutter(x0 + 0.22, x1 - 0.22, z1, 1.22, Color("#777a6d"))
			wash(front_face(x0 + 0.31, x1 - 0.31, z1 + 0.027, 0.37, 0.53), Color("#9a795b"), INK, 1.0)
			wash(front_face(x0 + 0.31, x1 - 0.31, z1 + 0.031, 0.76, 0.91), Color("#ad8e69"), INK, 1.0)
		Kind.PUMP:
			_door(x0 + 0.75, x0 + 1.93, z1, 1.29, Color("#79786a"))
			pencil([point(x1, z0 + 0.32, 0.15), point(x1, z0 + 0.32, h * 0.92)], Color("#4c5047"), 3.4)
			pencil([point(x1, z0 + 0.63, 0.15), point(x1, z0 + 0.63, h * 0.92)], Color("#6a6d5f"), 2.6)
		Kind.GROCERY:
			_door(x0 + 0.24, x0 + 1.05, z1, 1.45, Color("#7c735a"))
			_window(x0 + 1.43, x1 - 0.35, z1, 0.48, 1.50)
			_awning(x0, x1, z1, 1.73, Color("#738374"))
			_sign("杂货铺", (x0 + x1) * 0.5, z1 + 0.10, 1.97, Color("#e1d1aa"), Color("#49574a"))
		Kind.CLINIC:
			_window(x0 + 0.25, x0 + 1.42, z1, 0.63, 1.64)
			_door(x0 + 1.66, x0 + 2.51, z1, 1.54, Color("#6e7b74"))
			_window(x0 + 2.80, x1 - 0.25, z1, 0.63, 1.64)
			_sign("诊 所", (x0 + x1) * 0.5, z1 + 0.05, 1.96, Color("#ded9c4"), Color("#516963"))
		Kind.COTTAGE:
			_door(x0 + 0.30, x0 + 1.09, z1, 1.34, Color("#786a55"))
			_window(x0 + 1.45, x1 - 0.28, z1, 0.57, 1.38)
			_draw_pitched_roof(x0, x1, z0, z1, h, swatches[2])
			return
	_draw_roof(x0, x1, z0, z1, h, swatches[2])


func _swatches() -> Array[Color]:
	match kind:
		Kind.REPAIR:
			return [Color("#c2b292"), Color("#a39679"), Color("#b8b4a1")]
		Kind.TENEMENT:
			return [Color("#b5b8a5"), Color("#939985"), Color("#777e70")]
		Kind.RADIO:
			return [Color("#adbaaa"), Color("#889991"), Color("#818f87")]
		Kind.MARKET:
			return [Color("#bfb09c"), Color("#9b8c79"), Color("#a49580")]
		Kind.GROCERY:
			return [Color("#c6b998"), Color("#a7a184"), Color("#a9a591")]
		Kind.CLINIC:
			return [Color("#cbc9b7"), Color("#a7aea1"), Color("#8d9a92")]
		Kind.COTTAGE:
			return [Color("#bfb096"), Color("#ad9c81"), Color("#a49381")]
		_:
			return [Color("#aaa48b"), Color("#878570"), Color("#9c9986")]


func _draw_wall_marks(x0: float, x1: float, z0: float, z1: float, h: float) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 14093 + kind * 139
	for i in range(30):
		var z := random.randf_range(z0 + 0.09, z1 - 0.02)
		var y := random.randf_range(0.07, h - 0.10)
		pencil([point(x1 + 0.002, z, y), point(x1 + 0.002, maxf(z0, z - 0.19), y + 0.04)],
			Color(0.27, 0.27, 0.23, random.randf_range(0.16, 0.39)), 0.85)
	for i in range(34):
		var x := random.randf_range(x0 + 0.04, x1 - 0.13)
		var y := random.randf_range(0.05, h - 0.05)
		pencil([point(x, z1 + 0.001, y), point(x + 0.11, z1 + 0.001, y + 0.017)],
			Color(0.31, 0.29, 0.24, random.randf_range(0.11, 0.31)), 0.8)
	pencil([point(x0, z1 + 0.004, 0.15), point(x1, z1 + 0.004, 0.15)], Color("#6e6a5a"), 1.1)
	pencil([point(x1, z0, 0.15), point(x1, z1, 0.15)], Color("#625f50"), 1.3)


func _window(x0: float, x1: float, z: float, bottom: float, top: float) -> void:
	var middle := (x0 + x1) * 0.5
	wash(front_face(x0, x1, z + 0.012, bottom, top), Color("#5f6e66"), INK, 1.4)
	wash(front_face(x0 + 0.05, x1 - 0.05, z + 0.015, bottom + 0.07, (top + bottom) * 0.5),
		Color("#79847a"))
	pencil([point(middle, z + 0.018, bottom), point(middle, z + 0.018, top)], Color("#c1baa3"), 1.1)
	pencil([point(x0 - 0.05, z + 0.02, bottom), point(x1 + 0.05, z + 0.02, bottom)], INK, 1.8)
	pencil([
		point(x0 + 0.09, z + 0.02, (top + bottom) * 0.5),
		point(lerpf(x0, middle, 0.88), z + 0.02, top - 0.10)
	], Color(0.73, 0.78, 0.73, 0.46), 1.0)


func _shutter(x0: float, x1: float, z: float, h: float, color: Color) -> void:
	wash(front_face(x0, x1, z + 0.009, 0.035, h), color, INK, 1.5)
	for slat in range(1, int(h / 0.085)):
		var y := slat * 0.085
		pencil([point(x0 + 0.04, z + 0.012, y), point(x1 - 0.03, z + 0.012, y)], Color("#626354"), 0.92)
	pencil([point(x0 + 0.06, z + 0.016, 0.06), point(x1 - 0.05, z + 0.016, 0.06)], INK, 2.1)


func _door(x0: float, x1: float, z: float, h: float, color: Color) -> void:
	wash(front_face(x0, x1, z + 0.01, 0.02, h), color, INK, 1.5)
	wash(front_face(x0 + 0.11, x1 - 0.10, z + 0.02, h * 0.68, h - 0.15), Color("#a0a091"), INK)
	pencil([point(x1 - 0.22, z + 0.035, h * 0.43), point(x1 - 0.12, z + 0.035, h * 0.43)], Color("#e1d4b4"), 1.8)


func _awning(x0: float, x1: float, z: float, h: float, stripe: Color = Color("#a7604c")) -> void:
	var start := x0 + 0.12
	var width := (x1 - x0 - 0.24) / 11.0
	for i in range(11):
		var a := start + width * i
		var b := a + width
		wash([point(a, z, h), point(b, z, h), point(b, z + 0.42, h - 0.19), point(a, z + 0.42, h - 0.19)],
			stripe if i % 2 == 0 else Color("#c3b392"), GRAPHITE, 0.65)
	pencil([point(start, z + 0.42, h - 0.19), point(x1 - 0.12, z + 0.42, h - 0.19)], INK, 1.5)


func _sign(text: String, x: float, z: float, h: float, fill: Color, letters: Color) -> void:
	var at := screen(point(x, z, h))
	draw_set_transform(at, atan2(IsoProjection.TILE_Y, IsoProjection.TILE_X))
	draw_rect(Rect2(-35, -11, 70, 21), fill)
	draw_rect(Rect2(-35, -11, 70, 21), GRAPHITE, false, 1.05)
	draw_string(sign_font, Vector2(-30, 5), text, HORIZONTAL_ALIGNMENT_CENTER, 60.0, 14, letters)
	draw_set_transform(Vector2.ZERO)


func _draw_tenement(x0: float, x1: float, z0: float, z1: float) -> void:
	_door(x0 + 1.0, x0 + 1.82, z1, 1.28, Color("#6d7568"))
	for y in [1.48, 2.43]:
		for bay in range(3):
			var x := x0 + 0.22 + bay * 0.91
			_window(x, x + 0.60, z1, y, y + 0.55)
		pencil([point(x0, z1 + 0.018, y - 0.13), point(x1, z1 + 0.018, y - 0.13)], GRAPHITE, 1.2)
		for bay in range(2):
			var z := z0 + 0.46 + bay * 1.1
			wash(side_face(x1 + 0.014, z, z + 0.58, y, y + 0.55), Color("#636e63"), INK, 1.1)
			pencil([point(x1 + 0.016, z + 0.28, y), point(x1 + 0.016, z + 0.28, y + 0.55)], OCHRE, 0.95)


func _draw_roof(x0: float, x1: float, z0: float, z1: float, h: float, color: Color) -> void:
	var roof := footprint.grow(0.10)
	wash(side_face(roof.end.x, roof.position.y, roof.end.y, h - 0.09, h + 0.035), color.darkened(0.13), INK, 1.05)
	wash(front_face(roof.position.x, roof.end.x, roof.end.y, h - 0.09, h + 0.035), color.darkened(0.10), INK, 1.05)
	wash(quad(roof, h + 0.035), color, INK, 1.5)
	var slat_count := int((x1 - x0) * 8)
	for i in range(slat_count):
		var x := lerpf(x0 + 0.025, x1 - 0.015, float(i) / slat_count)
		var opacity := 0.19 + (i % 5) * 0.065
		pencil([point(x, z0 - 0.04, h + 0.04), point(x + sin(i * 43.0) * 0.015, z1 + 0.055, h + 0.04)],
			Color(0.22, 0.22, 0.18, opacity), 0.94)
	pencil([point(x0 - 0.06, z1 - 0.08, h + 0.04), point(x1 + 0.06, z1 - 0.08, h + 0.04)], color.lightened(0.37), 1.1)
	if kind == Kind.TENEMENT:
		_vent(x0 + 0.48, z0 + 0.74, h)
		_vent(x1 - 1.12, z1 - 0.96, h)
	if kind == Kind.RADIO:
		_vent(x1 - 1.11, z1 - 0.83, h)
		_antenna(x0 + 0.94, z0 + 1.03, h)


func _vent(x: float, z: float, h: float) -> void:
	var vent := Rect2(x, z, 0.62, 0.48)
	wash(side_face(vent.end.x, z, vent.end.y, h, h + 0.28), Color("#696e63"), INK, 0.9)
	wash(front_face(x, vent.end.x, vent.end.y, h, h + 0.28), Color("#929587"), INK, 0.9)
	wash(quad(vent, h + 0.29), Color("#aaa999"), INK, 1.0)
	for i in range(4):
		var a := x + 0.12 + i * 0.11
		pencil([point(a, z + 0.08, h + 0.30), point(a, vent.end.y - 0.08, h + 0.30)], GRAPHITE, 0.9)


func _antenna(x: float, z: float, h: float) -> void:
	wash(quad(Rect2(x - 0.24, z - 0.24, 0.48, 0.48), h + 0.042), Color("#626b65"), INK)
	pencil([point(x, z, h + 0.08), point(x, z, h + 1.86)], INK, 2.3)
	pencil([point(x - 0.48, z + 0.10, h + 0.10), point(x, z, h + 1.22),
		point(x + 0.49, z + 0.16, h + 0.10)], Color("#51584f"), 1.0)
	for y in [h + 1.22, h + 1.52]:
		pencil([point(x - 0.37, z, y), point(x + 0.37, z, y)], INK, 1.5)
	draw_circle(screen(point(x, z, h + 1.87)), 3.6, ACCENT, true, -1.0, true)


func _draw_pitched_roof(x0: float, x1: float, z0: float, z1: float, h: float, color: Color) -> void:
	var left := x0 - 0.10
	var right := x1 + 0.10
	var back := z0 - 0.11
	var front := z1 + 0.11
	var ridge := (z0 + z1) * 0.50
	var peak := h + 0.55
	wash([point(left, back, h), point(right, back, h), point(right, ridge, peak), point(left, ridge, peak)],
		color.darkened(0.11), INK, 1.2)
	wash([point(right, back, h), point(right, front, h), point(right, ridge, peak)],
		color.darkened(0.21), INK, 1.2)
	wash([point(left, ridge, peak), point(right, ridge, peak), point(right, front, h), point(left, front, h)],
		color, INK, 1.4)
	for i in range(int((right - left) * 9)):
		var x := left + 0.07 + i * 0.108
		pencil([point(x, ridge, peak + 0.004), point(x + 0.015, front, h + 0.004)],
			Color(0.25, 0.24, 0.21, 0.25 + float(i % 5) * 0.045), 0.88)
	pencil([point(left, ridge, peak + 0.015), point(right, ridge, peak + 0.015)], color.lightened(0.38), 1.3)


func _draw_tree() -> void:
	var center := footprint.get_center()
	var canopy := IsoProjection.on_screen(center, wall_height - 0.46)
	var base := IsoProjection.on_screen(center)
	draw_set_transform(base + Vector2(9, 1), 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, 21.0, Color(0.28, 0.27, 0.21, 0.24), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_polyline(PackedVector2Array([base, base + Vector2(-2, -20), canopy + Vector2(0, 13)]),
		Color("#605840"), 5.1, true)
	draw_line(base + Vector2(-1, -13), canopy + Vector2(-16, 17), Color("#605840"), 2.1, true)
	draw_line(base + Vector2(-1, -21), canopy + Vector2(15, 11), Color("#605840"), 2.0, true)
	var random := RandomNumberGenerator.new()
	random.seed = roundi(center.x * 89.0 + center.y * 763.0)
	for offset in [Vector2(14, 9), Vector2(-14, 4), Vector2(1, -7), Vector2(14, -3), Vector2(-10, -10), Vector2(0, -21)]:
		var radius := random.randf_range(12.0, 18.0)
		var at: Vector2 = canopy + offset
		var shade := Color("#8a8c72").lerp(Color("#a8a786"), random.randf())
		draw_circle(at, radius, shade, true, -1.0, true)
		draw_arc(at, radius, 0, TAU, 28, Color(0.32, 0.32, 0.26, 0.70), 1.05, true)
		for i in range(5):
			var p := at + Vector2(random.randf_range(-7.0, 7.0), random.randf_range(-7.0, 7.0))
			draw_line(p, p + Vector2(5, -3), Color(0.30, 0.32, 0.24, 0.38), 0.9, true)


func _draw_lamp() -> void:
	var center := footprint.get_center()
	var base := IsoProjection.on_screen(center)
	var top := IsoProjection.on_screen(center, wall_height)
	var lantern := top + Vector2(17, 0)
	draw_line(base, base + Vector2(15, 5), Color(0.31, 0.29, 0.24, 0.27), 1.9, true)
	draw_polyline(PackedVector2Array([base, top + Vector2(0, 7), top + Vector2(8, 0), lantern]),
		Color("#69675a"), 2.5, true)
	draw_line(base + Vector2(-3.5, 0), base + Vector2(3.5, 0), Color("#55584b"), 2.8, true)
	draw_line(lantern + Vector2(-4, 0), lantern + Vector2(5, 0), Color("#4e5148"), 3.9, true)
	draw_line(lantern + Vector2(-2, 3), lantern + Vector2(4, 3), Color("#d7c599"), 1.7, true)
