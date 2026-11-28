@tool
extends "res://street/street_geometry.gd"

const CLOTH_SIDES := 18

var paint: Dictionary


func _display_mannequin(at: Vector3, look: int) -> void:
	var turn := -0.10 if look % 2 == 0 else 0.16
	var pose := Transform3D(Basis(Vector3.UP, turn), at)
	var porcelain := ink("MannequinMatteIvory", Color("#bbb4a7"), 11)
	var sole := ink("BoutiqueShoeLeather", Color("#48403b"), 5)
	var fabric := _textile(look)
	var denim := _textile(4 if look % 2 == 0 else 5)
	var cloth: ShaderMaterial = materials[fabric]
	var color: Color = cloth.get_shader_parameter("tint")
	var trim := ink("BoutiqueGarmentBinding%d" % look, color.darkened(0.26), 6)
	block(at + Vector3(0, 0.018, 0), Vector3(0.50, 0.036, 0.46), paint.cement, pose.basis)
	for side in [-1.0, 1.0]:
		var leg := pose.translated_local(Vector3(side * 0.086, 0, 0))
		_cloth_form(leg, [
			Vector4(0.108, 0.040, 0.044, 0.018), Vector4(0.146, 0.046, 0.047, 0.010),
			Vector4(0.332, 0.050, 0.055, 0.004), Vector4(0.435, 0.053, 0.057, 0.019),
			Vector4(0.493, 0.058, 0.056, 0.011), Vector4(0.693, 0.073, 0.068, 0.005),
			Vector4(0.850, 0.072, 0.078, 0.0)
		], denim, "MannequinTailoredTrouser", 0.007)
		_cloth_form(leg, [
			Vector4(0.039, 0.052, 0.109, 0.058), Vector4(0.069, 0.053, 0.120, 0.065),
			Vector4(0.096, 0.051, 0.101, 0.053), Vector4(0.125, 0.043, 0.056, 0.016)
		], sole, "MannequinShoe", 0.001)
		var sleeve := pose * Transform3D(Basis(Vector3.BACK, side * 0.115), Vector3(side * 0.151, 0.744, 0))
		_cloth_form(sleeve, [
			Vector4(0.0, 0.039, 0.040, 0.025), Vector4(0.04, 0.047, 0.052, 0.017),
			Vector4(0.20, 0.052, 0.055, 0.004), Vector4(0.30, 0.059, 0.060, 0.0),
			Vector4(0.49, 0.067, 0.068, -0.001), Vector4(0.54, 0.047, 0.050, -0.004)
		], fabric, "MannequinShapedSleeve", 0.008)
		_cloth_form(sleeve, [
			Vector4(-0.082, 0.016, 0.013, 0.028), Vector4(-0.056, 0.030, 0.019, 0.026),
			Vector4(0.014, 0.027, 0.021, 0.021)
		], porcelain, "MannequinHand", 0.0)
	var hem := 0.72 if look % 2 == 0 else 0.82
	var jacket: Array[Vector4] = [
		Vector4(hem, 0.158, 0.101, 0.005), Vector4(hem + 0.046, 0.153, 0.109, 0.007),
		Vector4(0.926, 0.129, 0.099, 0.001), Vector4(1.064, 0.141, 0.115, 0.007),
		Vector4(1.207, 0.173, 0.104, 0), Vector4(1.277, 0.149, 0.086, -0.006),
		Vector4(1.322, 0.063, 0.059, 0.005)
	]
	const FOLDS := 0.014
	_cloth_form(pose, jacket, fabric, "MannequinDrapedJacket", FOLDS)
	for i in range(jacket.size() - 2):
		var a := _cloth_point(jacket[i], 0, CLOTH_SIDES, FOLDS) + Vector3(0, 0, 0.006)
		var b := _cloth_point(jacket[i + 1], 0, CLOTH_SIDES, FOLDS) + Vector3(0, 0, 0.006)
		bar(pose * a, pose * b, 0.011, trim)
		if i > 0:
			block(pose * a.lerp(b, 0.38), Vector3(0.021, 0.013, 0.008), trim, pose.basis)
	_cloth_form(pose, [
		Vector4(1.294, 0.045, 0.044, 0.009), Vector4(1.358, 0.048, 0.047, 0.007),
		Vector4(1.373, 0.053, 0.054, 0.006)
	], porcelain, "MannequinNeck", 0.0)
	_cloth_form(pose, [
		Vector4(1.35, 0.025, 0.038, 0.028), Vector4(1.389, 0.056, 0.057, 0.017),
		Vector4(1.448, 0.073, 0.070, 0.003), Vector4(1.517, 0.072, 0.071, -0.009),
		Vector4(1.567, 0.041, 0.050, -0.013), Vector4(1.584, 0.018, 0.026, -0.013)
	], porcelain, "MannequinHead", 0.0)


func _clothes_rail(x: float, back: float, front: float, offset: int) -> void:
	var tube := ink("BoutiqueLongitudinalRail", Color("#595e58"), 5, 0.21)
	var y := 1.75
	for z in [back, front]:
		bar(Vector3(x - 0.31, 0.278, z), Vector3(x + 0.31, 0.278, z), 0.043, tube)
		bar(Vector3(x, 0.27, z), Vector3(x, y, z), 0.036, tube)
	bar(Vector3(x, y, back), Vector3(x, y, front), 0.027, tube)
	var count := maxi(3, floori((front - back) / 0.18))
	for i in range(count):
		var z := lerpf(front - 0.12, back + 0.10, float(i) / (count - 1))
		var kind := (i + offset) % 6
		var yaw := sin(float(i) * 1.6 + offset) * 0.23
		var hanger := Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))
		_hanger(hanger, _textile(kind), kind)


func _hanger(hanger: Transform3D, fabric: String, kind: int) -> void:
	var wood := paint.wood as String
	var metal := paint.aluminum as String
	var previous := hanger * Vector3(0, -0.091, 0)
	for i in range(8):
		var theta := lerpf(PI, -0.76, float(i) / 7.0)
		var point := hanger * Vector3(0.021 + cos(theta) * 0.025, 0.002 + sin(theta) * 0.029, 0)
		bar(previous, point, 0.009, metal)
		previous = point
	var shoulder := hanger * Vector3(0, -0.118, 0)
	for side in [-1.0, 1.0]:
		var tip := hanger * Vector3(side * 0.193, -0.217, 0)
		bar(shoulder, tip, 0.023, wood)
	bar(hanger * Vector3(-0.193, -0.217, 0), hanger * Vector3(0.193, -0.217, 0), 0.011, wood)
	var hem := -0.72 - kind * 0.044
	_cloth_form(hanger, [
		Vector4(hem, 0.155, 0.027, 0.009), Vector4(hem + 0.043, 0.166, 0.046, 0.008),
		Vector4(-0.55, 0.141, 0.037, 0.001), Vector4(-0.337, 0.157, 0.044, 0),
		Vector4(-0.238, 0.183, 0.044, 0), Vector4(-0.192, 0.137, 0.034, 0),
		Vector4(-0.145, 0.056, 0.026, 0.003)
	], fabric, "HangingGarment", 0.014)
	for side in [-1.0, 1.0]:
		var arm := hanger * Transform3D(Basis(Vector3.BACK, side * 0.16), Vector3(side * 0.153, -0.189, 0.006))
		var length := 0.29 if kind == 0 or kind == 3 else 0.53
		_cloth_form(arm, [
			Vector4(-length, 0.046, 0.025, 0), Vector4(-length + 0.038, 0.048, 0.030, 0.009),
			Vector4(-0.146, 0.058, 0.039, 0.003), Vector4(-0.018, 0.061, 0.042, 0.0)
		], fabric, "HangingSleeve", 0.009)
		if kind == 1 or kind == 4:
			bar(hanger * Vector3(0, hem + 0.02, 0.044), hanger * Vector3(0, -0.186, 0.047), 0.012, metal)


func _textile(look: int) -> String:
	var variant := posmod(look, 6)
	var key := "BoutiqueTextile%d" % variant
	if not materials.has(key):
		var palette := [Color("#bdafa1"), Color("#8d6257"), Color("#8b9481"), Color("#a29276"),
			Color("#777f88"), Color("#535660")]
		ink(key, palette[variant], 6, 0.24)
		var material: ShaderMaterial = materials[key]
		material.set_shader_parameter("textile", [4, 1, 3, 4, 2, 2][variant])
		material.set_shader_parameter("local_patina", true)
	return key


# Rows define height, half-width, half-depth and the offset from the garment's center.
func _cloth_form(frame: Transform3D, rows: Array[Vector4], key: String, title: String, folds: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	for row in range(rows.size() - 1):
		for i in range(CLOTH_SIDES):
			var a := _cloth_point(rows[row], i, CLOTH_SIDES, folds)
			var b := _cloth_point(rows[row], i + 1, CLOTH_SIDES, folds)
			var c := _cloth_point(rows[row + 1], i + 1, CLOTH_SIDES, folds)
			var d := _cloth_point(rows[row + 1], i, CLOTH_SIDES, folds)
			_panel_triangle(surface, a, d, b)
			_panel_triangle(surface, b, d, c)
	var bottom := rows.front() as Vector4
	var top := rows.back() as Vector4
	for i in range(CLOTH_SIDES):
		_panel_triangle(surface, Vector3(0, bottom.x, bottom.w), _cloth_point(bottom, i, CLOTH_SIDES, folds),
			_cloth_point(bottom, i + 1, CLOTH_SIDES, folds))
		_panel_triangle(surface, Vector3(0, top.x, top.w), _cloth_point(top, i + 1, CLOTH_SIDES, folds),
			_cloth_point(top, i, CLOTH_SIDES, folds))
	surface.index()
	surface.generate_normals()
	var part := primitive(surface.commit(), frame.origin, key)
	part.basis = frame.basis
	part.name = title


func _cloth_point(row: Vector4, index: int, sides: int, folds: float) -> Vector3:
	var angle := TAU * (index % sides) / sides
	var crease := cos(angle * 5.0 + row.x * 7.0) * folds + sin(angle * 3.0 - row.x * 8.0) * folds * 0.52
	return Vector3(sin(angle) * (row.y + crease * 0.65), row.x + crease * 0.5,
		cos(angle) * (row.z + crease) + row.w)
