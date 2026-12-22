@tool
extends "res://street/street_geometry.gd"

const VehicleModels = preload("res://street/street_model_library.gd")
var tones: Dictionary


func _classic_scooter(at: Vector3, angle: float, color: Color) -> void:
	_park_cycle("classic_scooter_parked", at, angle, color, 0.0, Vector2(0.87, 0.25))


func _step_through_ebike(at: Vector3, angle: float, color: Color, is_shared_meituan: bool = false) -> void:
	var key := "ebike_parked"
	_park_cycle(key, at, angle, Color("#eeb31b") if is_shared_meituan else color, 0.0, Vector2(0.84, 0.22))


func _park_cycle(asset: String, at: Vector3, yaw: float, color: Color, lean: float, half_size: Vector2) -> void:
	# Older callers specify the local +X heading. New models face +Z.
	var old_frame := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lean)
	var frame := old_frame * Basis(Vector3.UP, PI * 0.5)
	var key := "%s/%d/%d" % [asset,floori(at.x/12.0),floori(at.z/12.0)]
	if not parked_batches.has(key):
		parked_batches[key] = {"asset":asset,"forms":[],"colors":[]}
	var cell: Dictionary = parked_batches[key]
	cell.forms.append(Transform3D(frame,at))
	cell.colors.append(color)
	_parked_hitbox(Transform3D(old_frame, at), half_size)


func _cycle_mudguard(frame: Transform3D, center: Vector3, radius: float, key: String) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	for i in range(28):
		var a := lerpf(-1.40, 1.40, i / 28.0)
		var b := lerpf(-1.40, 1.40, (i + 1) / 28.0)
		for strip in range(6):
			var lo := lerpf(-0.041, 0.041, strip / 6.0)
			var hi := lerpf(-0.041, 0.041, (strip + 1) / 6.0)
			var one := frame * (center + _mudguard_point(radius, a, lo))
			var two := frame * (center + _mudguard_point(radius, b, lo))
			var three := frame * (center + _mudguard_point(radius, b, hi))
			var four := frame * (center + _mudguard_point(radius, a, hi))
			surface.add_triangle_fan(PackedVector3Array([one, two, three, four]),
				PackedVector2Array([Vector2(a, lo), Vector2(b, lo), Vector2(b, hi), Vector2(a, hi)]))
	surface.generate_normals()
	primitive(surface.commit(), Vector3.ZERO, key)


func _mudguard_point(radius: float, angle: float, width: float) -> Vector3:
	var curved_radius := radius - 0.018 * pow(absf(width / 0.041), 2.0)
	return Vector3(sin(angle) * curved_radius, cos(angle) * curved_radius, width)
