@tool
extends Node3D

const Surface = preload("res://street/graphite_surface.gdshader")
const Typeface = preload("res://scripts/typeface.gd")
const Patina = preload("res://street/textures/painted-patina.png")
const NO_SHADOW_MATERIALS := {
	"JunctionAsphalt": true, "AlleyConcrete": true, "JunctionPavers": true, "JunctionKerb": true,
	"CrosswalkPaint": true, "MarkingOchre": true, "VillageSharedAsphalt": true,
	"VillageAsphaltRepair": true, "OldUnevenConcreteShoulder": true, "VillagePouredConcrete": true,
	"GutterDamp": true, "TangledBlackCable": true, "FlyerYellow": true, "FlyerPink": true,
	"FlyerBlue": true, "OldYardOilMarks": true, "FishTankWater": true, "LiveFishSilver": true,
	"FriedSnackGold": true, "CookingOilAmber": true, "CrateLeafyVeg": true, "CrateTomatoVeg": true,
	"ProduceYellowVeg": true, "ProduceRadishWhite": true,
}

var materials: Dictionary = {}
var obstruction: Array[Rect2] = []
var parking_spaces: Array[Dictionary] = []
var camera_covers: Dictionary = {}
var cutaway_state: Dictionary = {}
var text_face: FontVariation
var section: Node3D
var batches: Dictionary = {}
var tube_batches: Dictionary = {}


func update_cutaway(eye: Vector3, target: Vector3) -> bool:
	var has_cutaway := false
	for row in camera_covers:
		var enclosure: AABB = camera_covers[row]
		var blocked := enclosure.intersects_segment(eye, target) != null
		has_cutaway = has_cutaway or blocked
		if blocked == cutaway_state.get(row, false):
			continue
		cutaway_state[row] = blocked
		for item in row.get_children():
			if item is MultiMeshInstance3D or item is MeshInstance3D:
				if not item.has_meta("cutaway_material"):
					var local_material := item.material_override.duplicate() as ShaderMaterial
					item.material_override = local_material
					item.set_meta("cutaway_material", true)
				item.material_override.set_shader_parameter("cutaway", 1.0 if blocked else 0.0)
			elif item is Label3D:
				item.visible = not blocked
	return has_cutaway


func begin_section(parent: Node3D, title: String) -> void:
	section = Node3D.new()
	section.name = title
	parent.add_child(section)
	batches = {}
	tube_batches = {}


func finish_section() -> void:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	_finish_batches(batches, box, "")
	if not tube_batches.is_empty():
		var round_tube := CylinderMesh.new()
		round_tube.top_radius = 0.5
		round_tube.bottom_radius = 0.5
		round_tube.height = 1.0
		round_tube.radial_segments = 12
		round_tube.rings = 0
		_finish_batches(tube_batches, round_tube, "Tubes")


func _finish_batches(pieces: Dictionary, unit: Mesh, suffix: String) -> void:
	for key in pieces:
		var forms: Array = pieces[key]
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = unit
		instances.instance_count = forms.size()
		for i in range(forms.size()):
			instances.set_instance_transform(i, forms[i])
		var group := MultiMeshInstance3D.new()
		group.name = key + suffix
		group.multimesh = instances
		group.material_override = materials[key]
		if NO_SHADOW_MATERIALS.has(key):
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		section.add_child(group)


func ink(key: String, color: Color, finish: int = 0, grain: float = 0.14) -> String:
	if not materials.has(key):
		var material := ShaderMaterial.new()
		material.shader = Surface
		material.set_shader_parameter("patina_texture", Patina)
		material.set_shader_parameter("tint", color)
		material.set_shader_parameter("finish", finish)
		material.set_shader_parameter("grain", grain)
		materials[key] = material
	return key


func block(at: Vector3, extent: Vector3, key: String, basis: Basis = Basis.IDENTITY) -> void:
	if extent.x <= 0.0 or extent.y <= 0.0 or extent.z <= 0.0:
		return
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(basis.scaled_local(extent), at))


func span(x0: float, x1: float, floor_y: float, ceiling: float, z0: float, z1: float, key: String) -> void:
	block(Vector3((x0 + x1) * 0.5, (floor_y + ceiling) * 0.5, (z0 + z1) * 0.5),
		Vector3(x1 - x0, ceiling - floor_y, z1 - z0), key)


func bar(start: Vector3, finish: Vector3, width: float, key: String) -> void:
	var direction := finish - start
	var length := direction.length()
	if length < 0.0001:
		return
	var axis := direction / length
	var helper := Vector3.FORWARD if absf(axis.dot(Vector3.UP)) > 0.96 else Vector3.UP
	var side := helper.cross(axis).normalized()
	block((start + finish) * 0.5, Vector3(width, width, length), key, Basis(side, axis.cross(side), axis))


func tube(start: Vector3, finish: Vector3, diameter: float, key: String) -> void:
	var axis := finish - start
	var length := axis.length()
	if length < 0.0001:
		return
	var up := axis / length
	var helper := Vector3.RIGHT if absf(up.x) < 0.85 else Vector3.UP
	var across := up.cross(helper).normalized()
	var frame := Basis(across * diameter, axis, across.cross(up) * diameter)
	if not tube_batches.has(key):
		tube_batches[key] = []
	tube_batches[key].append(Transform3D(frame, (start + finish) * 0.5))


func solid(x0: float, x1: float, z0: float, z1: float) -> void:
	obstruction.append(Rect2(x0, z0, x1 - x0, z1 - z0))


func _parked_hitbox(chassis: Transform3D, half_size: Vector2) -> void:
	var yaw := atan2(chassis.basis.x.z, chassis.basis.x.x)
	var origin := Vector2(chassis.origin.x, chassis.origin.z)
	var world_to_vehicle := Transform2D(yaw, origin).inverse()
	parking_spaces.append({"world_to_vehicle": world_to_vehicle, "half_size": half_size})


func blocks_parked_vehicle(at: Vector2, radius: float) -> bool:
	for space in parking_spaces:
		var to_vehicle: Transform2D = space.world_to_vehicle
		var half_size: Vector2 = space.half_size
		var outside := ((to_vehicle * at).abs() - half_size).max(Vector2.ZERO)
		if outside.length_squared() < radius * radius:
			return true
	return false


func text_front(value: String, at: Vector3, height: float, color: Color, direction: float = 0.0,
	face: Font = null) -> Label3D:
	if text_face == null:
		text_face = Typeface.at_weight(650)
	var sign := Label3D.new()
	sign.text = value
	sign.font = face if face != null else text_face
	sign.font_size = 66
	sign.outline_size = 0
	sign.pixel_size = height / 66.0
	sign.modulate = color
	sign.position = at
	sign.rotation.y = direction
	section.add_child(sign)
	return sign


func beveled_panel(at: Vector3, extent: Vector3, bevel: float, key: String,
		orientation: Vector3 = Vector3.ZERO) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_smooth_group(-1)
	var outer := Vector2(extent.x, extent.y) * 0.5
	var inner := outer - Vector2.ONE * bevel
	var half_depth := extent.z * 0.5
	var rings: Array[PackedVector3Array] = [
		_panel_ring(inner, -half_depth, bevel * 0.35),
		_panel_ring(outer, -half_depth + bevel, bevel),
		_panel_ring(outer, half_depth - bevel, bevel),
		_panel_ring(inner, half_depth, bevel * 0.35)
	]
	for side in range(8):
		var next := (side + 1) % 8
		_panel_triangle(mesh, Vector3(0, 0, half_depth), rings[3][side], rings[3][next])
		_panel_triangle(mesh, Vector3(0, 0, -half_depth), rings[0][next], rings[0][side])
		for depth in range(3):
			var back := rings[depth]
			var front := rings[depth + 1]
			_panel_triangle(mesh, back[side], back[next], front[next])
			_panel_triangle(mesh, back[side], front[next], front[side])
	mesh.generate_normals()
	primitive(mesh.commit(), at, key, orientation)


func _panel_ring(half_extent: Vector2, z: float, corner: float) -> PackedVector3Array:
	var x := half_extent.x
	var y := half_extent.y
	return PackedVector3Array([
		Vector3(-x + corner, -y, z), Vector3(-x, -y + corner, z),
		Vector3(-x, y - corner, z), Vector3(-x + corner, y, z),
		Vector3(x - corner, y, z), Vector3(x, y - corner, z),
		Vector3(x, -y + corner, z), Vector3(x - corner, -y, z)
	])


func _panel_triangle(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	mesh.add_vertex(a)
	mesh.add_vertex(b)
	mesh.add_vertex(c)


func primitive(mesh: Mesh, at: Vector3, key: String, orientation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = materials[key]
	instance.position = at
	instance.rotation = orientation
	if NO_SHADOW_MATERIALS.has(key):
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	section.add_child(instance)
	return instance
