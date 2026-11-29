@tool
extends Node3D

const Surface = preload("res://street/graphite_surface.gdshader")
const FoliageCard = preload("res://street/foliage_card.gdshader")
const Typeface = preload("res://scripts/typeface.gd")
const Patina = preload("res://street/textures/painted-patina.png")
const Textures = preload("res://street/street_textures.gd")
const MeshKit = preload("res://street/street_mesh_kit.gd")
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
var mesh_batches: Dictionary = {}
var night_lamps: Array[Dictionary] = []
var night_bulb_keys: Dictionary = {}
var night_glow_materials: Array[Dictionary] = []
var storefront_signs: Dictionary[ShaderMaterial, Dictionary] = {}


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
	mesh_batches = {}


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
	for batch_id in mesh_batches:
		var entry: Dictionary = mesh_batches[batch_id]
		var key: String = entry.key
		var forms: Array = entry.forms
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = entry.mesh as Mesh
		instances.instance_count = forms.size()
		for i in range(forms.size()):
			instances.set_instance_transform(i, forms[i])
		var group := MultiMeshInstance3D.new()
		group.name = String(batch_id)
		group.multimesh = instances
		group.material_override = materials[key]
		if NO_SHADOW_MATERIALS.has(key):
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		section.add_child(group)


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
		if finish == 16:
			material.set_shader_parameter("detail_texture", Textures.bark_texture())
			material.set_shader_parameter("use_detail_texture", true)
			material.set_shader_parameter("detail_uv_scale", 0.55)
			material.set_shader_parameter("detail_strength", 0.50)
		elif finish in [0, 1, 2, 3, 5, 6, 9, 10, 15]:
			material.set_shader_parameter("detail_texture", Textures.detail_for_finish(finish))
			material.set_shader_parameter("use_detail_texture", true)
			var uv_scale := 0.42
			var strength := 0.34
			if finish == 3:
				uv_scale = 0.54
				strength = 0.48
			elif finish == 2:
				uv_scale = 0.62
				strength = 0.42
			elif finish in [0, 15]:
				uv_scale = 0.36
				strength = 0.42
			elif finish in [5, 9]:
				uv_scale = 0.95
				strength = 0.28
			elif finish == 6:
				uv_scale = 1.25
				strength = 0.24
			elif finish == 10:
				uv_scale = 0.68
				strength = 0.36
			material.set_shader_parameter("detail_uv_scale", uv_scale)
			material.set_shader_parameter("detail_strength", strength)
		materials[key] = material
	return key


func foliage_card_material(key: String, color: Color) -> String:
	if not materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = FoliageCard
		mat.set_shader_parameter("leaf_texture", Textures.leaf_cluster_texture())
		mat.set_shader_parameter("tint", color)
		mat.set_shader_parameter("alpha_cutoff", 0.38)
		materials[key] = mat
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


func mesh_batch(mesh: Mesh, tag: String, at: Vector3, key: String, basis: Basis = Basis.IDENTITY) -> void:
	var batch_id := "%s_%s" % [key, tag]
	if not mesh_batches.has(batch_id):
		mesh_batches[batch_id] = {"key": key, "mesh": mesh, "forms": []}
	(mesh_batches[batch_id].forms as Array).append(Transform3D(basis, at))


func rounded_block(at: Vector3, extent: Vector3, radius: float, key: String, basis: Basis = Basis.IDENTITY) -> void:
	if extent.x <= 0.002 or extent.y <= 0.002 or extent.z <= 0.002:
		return
	mesh_batch(MeshKit.rounded_box_mesh(extent, radius), MeshKit.rounded_box_tag(extent, radius), at, key, basis)


func rounded_span(x0: float, x1: float, floor_y: float, ceiling: float, z0: float, z1: float,
		radius: float, key: String) -> void:
	rounded_block(Vector3((x0 + x1) * 0.5, (floor_y + ceiling) * 0.5, (z0 + z1) * 0.5),
		Vector3(x1 - x0, ceiling - floor_y, z1 - z0), radius, key)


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
	sign.shaded = true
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


func add_omni_light(at: Vector3, color: Color, energy: float, omni_range: float,
		target: Node3D = null) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = omni_range
	light.omni_attenuation = 1.25
	(target if target != null else section).add_child(light)
	return light


func build_sedan(at: Vector3, color: Color, yaw: float, moving: bool,
		glass_key: String, metal_key: String, dark_key: String, rubber_key: String,
		hub_key: String, head_key: String, tail_key: String, plate_key: String) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var tone := ink("SedanPaint_" + color.to_html(false), color, 5, 0.14)
	var trim := ink("SedanTrimDark", Color("#2d3032"), 5, 0.16)
	var grille_mat := ink("SedanGrille", Color("#232527"), 9, 0.12)

	var body := primitive(MeshKit.sedan_body_mesh(), at, tone)
	body.basis = frame
	var cabin := primitive(MeshKit.sedan_cabin_mesh(), at, glass_key)
	cabin.basis = frame
	var roof := primitive(MeshKit.sedan_roof_cap_mesh(), at, tone)
	roof.basis = frame

	# Sculpted bumpers, grille, pillars, mirrors, door handles, lights & license plates.
	block(at + frame * Vector3(2.07, 0.34, 0.0), Vector3(0.14, 0.19, 1.54), trim, frame)
	block(at + frame * Vector3(-2.06, 0.36, 0.0), Vector3(0.14, 0.21, 1.56), trim, frame)
	block(at + frame * Vector3(2.11, 0.45, 0.0), Vector3(0.05, 0.14, 0.72), grille_mat, frame)
	block(at + frame * Vector3(2.135, 0.45, 0.0), Vector3(0.015, 0.024, 0.66), hub_key, frame)
	block(at + frame * Vector3(2.148, 0.33, 0.0), Vector3(0.014, 0.115, 0.32), plate_key, frame)
	block(at + frame * Vector3(-2.135, 0.44, 0.0), Vector3(0.014, 0.115, 0.32), plate_key, frame)

	for end_i: int in [-1, 1]:
		var x := -0.25 + 1.03 * float(end_i)
		for z: float in [-0.81, 0.81]:
			var z_top := z * 0.78
			bar(at + frame * Vector3(x, 0.85, z), at + frame * Vector3(x - 0.32 * float(end_i), 1.35, z_top), 0.048, tone)

	for z: float in [-1.0, 1.0]:
		var side_z := z * 0.83
		# B-pillar & subtle body waist rub strip + door handles
		block(at + frame * Vector3(-0.34, 1.11, z * 0.72), Vector3(0.065, 0.42, 0.045), trim, frame)
		block(at + frame * Vector3(-0.08, 0.56, side_z * 1.02), Vector3(2.05, 0.032, 0.025), trim, frame)
		block(at + frame * Vector3(0.24, 0.73, side_z * 1.02), Vector3(0.13, 0.030, 0.035), hub_key, frame)
		block(at + frame * Vector3(-0.62, 0.73, side_z * 1.02), Vector3(0.13, 0.030, 0.035), hub_key, frame)
		# Angled side mirrors
		bar(at + frame * Vector3(0.84, 0.85, side_z * 0.96), at + frame * Vector3(0.84, 0.91, side_z * 1.10), 0.026, trim)
		block(at + frame * Vector3(0.85, 0.91, side_z * 1.13), Vector3(0.11, 0.095, 0.16), tone, frame)
		# Wrap-around headlamps and rear tail lamp clusters
		block(at + frame * Vector3(2.02, 0.54, z * 0.58), Vector3(0.10, 0.11, 0.28), head_key,
			frame * Basis(Vector3.UP, -z * 0.16))
		block(at + frame * Vector3(-2.01, 0.58, z * 0.58), Vector3(0.09, 0.11, 0.30), tail_key,
			frame * Basis(Vector3.UP, z * 0.14))
		# Sculpted tire + alloy rim + 5-spoke hub
		for wx: float in [-1.34, 1.40]:
			var tire := CylinderMesh.new()
			tire.height = 0.20
			tire.top_radius = 0.31
			tire.bottom_radius = 0.31
			tire.radial_segments = 18
			var wheel := primitive(tire, at + frame * Vector3(wx, 0.315, z * 0.83), rubber_key, Vector3(PI * 0.5, yaw, 0))
			var rim_m := CylinderMesh.new()
			rim_m.height = 0.035
			rim_m.top_radius = 0.21
			rim_m.bottom_radius = 0.21
			rim_m.radial_segments = 16
			var rim := primitive(rim_m, at + frame * Vector3(wx, 0.315, z * 0.935), hub_key, wheel.rotation)
			if moving:
				wheel.name = "RollingWheel%d%d" % [int(wx > 0.0), int(z > 0.0)]
				rim.reparent(wheel)
				var spoke_mesh := BoxMesh.new()
				spoke_mesh.size = Vector3(0.024, 0.014, 0.125)
				for i in range(5):
					var ang := i * TAU / 5.0
					var spoke := MeshInstance3D.new()
					spoke.mesh = spoke_mesh
					spoke.material_override = materials[dark_key]
					spoke.position = rim.position + Vector3(sin(ang) * 0.105, signf(z) * 0.022, cos(ang) * 0.105)
					spoke.rotation.y = ang
					wheel.add_child(spoke)


func build_van(at: Vector3, shell_key: String, seams_key: String, glass_key: String,
		head_key: String, tail_key: String, plate_key: String, rubber_key: String, hub_key: String) -> void:
	primitive(MeshKit.van_body_mesh(), at, shell_key)
	# Sloped front windshield + side cab windows + rear cargo window
	block(at + Vector3(1.42, 1.24, 0.0), Vector3(0.68, 0.045, 1.46), glass_key, Basis(Vector3.BACK, -0.82))
	block(at + Vector3(1.94, 0.44, 0.0), Vector3(0.16, 0.18, 1.62), seams_key)
	block(at + Vector3(-2.06, 0.44, 0.0), Vector3(0.16, 0.18, 1.66), seams_key)
	block(at + Vector3(1.98, 0.68, 0.0), Vector3(0.04, 0.16, 0.74), seams_key)
	block(at + Vector3(2.03, 0.43, 0.0), Vector3(0.015, 0.115, 0.32), plate_key)
	for side in [-1.0, 1.0]:
		var z := float(side) * 0.855
		block(at + Vector3(0.86, 1.26, z * 0.96), Vector3(0.66, 0.48, 0.045), glass_key)
		block(at + Vector3(-0.74, 1.36, z), Vector3(1.56, 0.48, 0.036), glass_key)
		block(at + Vector3(-0.69, 1.06, z * 1.01), Vector3(0.035, 1.38, 0.030), seams_key)
		block(at + Vector3(0.18, 1.05, z * 1.02), Vector3(0.15, 0.032, 0.055), seams_key)
		block(at + Vector3(1.26, 1.15, z * 1.12), Vector3(0.10, 0.14, 0.18), seams_key)
		block(at + Vector3(1.88, 0.66, z * 0.66), Vector3(0.06, 0.14, 0.26), head_key)
		block(at + Vector3(-2.03, 0.72, z * 0.80), Vector3(0.04, 0.26, 0.14), tail_key)
		for wx in [-1.34, 1.22]:
			var tire := CylinderMesh.new()
			tire.top_radius = 0.31
			tire.bottom_radius = 0.31
			tire.height = 0.20
			tire.radial_segments = 16
			primitive(tire, at + Vector3(wx, 0.31, z), rubber_key, Vector3(PI * 0.5, 0, 0))
			var hub := CylinderMesh.new()
			hub.top_radius = 0.17
			hub.bottom_radius = 0.17
			hub.height = 0.04
			hub.radial_segments = 14
			primitive(hub, at + Vector3(wx, 0.31, z * 1.11), hub_key, Vector3(PI * 0.5, 0, 0))


func build_potted_plant(at: Vector3, h: float, pot_key: String, trunk_key: String,
		leaf_key: String, flower_key: String = "", with_flowers: bool = false) -> void:
	var soil_key := ink("PlanterSoilDark", Color("#352c24"), 3, 0.30)
	var pot_h := 0.36
	primitive(MeshKit.ceramic_pot_mesh(0.22, 0.15, pot_h), at, pot_key)
	var soil := CylinderMesh.new()
	soil.top_radius = 0.195
	soil.bottom_radius = 0.19
	soil.height = 0.03
	soil.radial_segments = 16
	primitive(soil, at + Vector3(0, pot_h - 0.035, 0), soil_key)
	var scale_h := clampf(h / 1.25, 0.75, 1.40)
	# Organic curved central stems
	bar(at + Vector3(0, pot_h - 0.04, 0), at + Vector3(0.03, pot_h + 0.35 * scale_h, -0.02), 0.028, trunk_key)
	bar(at + Vector3(0.03, pot_h + 0.35 * scale_h, -0.02), at + Vector3(-0.02, pot_h + 0.62 * scale_h, 0.02), 0.020, trunk_key)
	var crown := primitive(MeshKit.botanical_frond_crown_mesh(7731), at + Vector3(0, 0.04, 0), leaf_key)
	crown.scale = Vector3(scale_h * 0.92, scale_h, scale_h * 0.92)
	if with_flowers and not flower_key.is_empty():
		var blossom := SphereMesh.new()
		blossom.radius = 0.048
		blossom.height = 0.068
		blossom.radial_segments = 10
		blossom.rings = 5
		for fi in range(5):
			var ang := float(fi) * TAU / 5.0 + 0.4
			var r := 0.24 * scale_h
			var fy := (0.68 + float(fi % 2) * 0.16) * scale_h
			primitive(blossom, at + Vector3(cos(ang) * r, fy, sin(ang) * r), flower_key)


func build_ac_unit(x_face: float, y: float, z: float, body_key: String, grille_key: String,
		metal_key: String, bracket_key: String) -> void:
	# Main enameled housing + recessed circular fan grille + louvered vent + brackets
	block(Vector3(x_face - 0.21, y + 0.25, z), Vector3(0.30, 0.50, 0.74), body_key)
	block(Vector3(x_face - 0.21, y + 0.505, z), Vector3(0.315, 0.022, 0.755), metal_key)
	var fan_ring := TorusMesh.new()
	fan_ring.outer_radius = 0.19
	fan_ring.inner_radius = 0.165
	fan_ring.rings = 20
	fan_ring.ring_segments = 8
	primitive(fan_ring, Vector3(x_face - 0.365, y + 0.25, z - 0.11), bracket_key, Vector3(0.0, 0.0, PI * 0.5))
	var shroud := CylinderMesh.new()
	shroud.top_radius = 0.17
	shroud.bottom_radius = 0.17
	shroud.height = 0.024
	shroud.radial_segments = 18
	primitive(shroud, Vector3(x_face - 0.362, y + 0.25, z - 0.11), grille_key, Vector3(0.0, 0.0, PI * 0.5))
	for gi in range(4):
		var gy := y + 0.12 + float(gi) * 0.085
		block(Vector3(x_face - 0.368, gy, z - 0.11), Vector3(0.012, 0.012, 0.34), metal_key)
	block(Vector3(x_face - 0.368, y + 0.25, z - 0.11), Vector3(0.012, 0.34, 0.012), metal_key)
	block(Vector3(x_face - 0.364, y + 0.26, z + 0.21), Vector3(0.018, 0.32, 0.16), metal_key)
	for bz: float in [-0.26, 0.26]:
		bar(Vector3(x_face - 0.02, y, z + bz), Vector3(x_face - 0.34, y, z + bz), 0.022, bracket_key)
		bar(Vector3(x_face - 0.02, y, z + bz), Vector3(x_face - 0.02, y - 0.22, z + bz), 0.022, bracket_key)
		bar(Vector3(x_face - 0.04, y - 0.18, z + bz), Vector3(x_face - 0.28, y, z + bz), 0.016, bracket_key)


func build_shrub_mound(at: Vector3, scale_vec: Vector3, leaf_key: String,
		accent_key: String = "", seed_val: int = 3319) -> void:
	var mound := primitive(MeshKit.shrub_cluster_mesh(seed_val), at, leaf_key)
	mound.scale = scale_vec
	if not accent_key.is_empty():
		var blossom := SphereMesh.new()
		blossom.radius = 0.042
		blossom.height = 0.056
		blossom.radial_segments = 8
		blossom.rings = 4
		for fi in range(6):
			var ang := float(fi) * 1.12
			var off := Vector3(sin(ang) * 0.28 * scale_vec.x,
				(0.24 + float(fi % 2) * 0.07) * scale_vec.y,
				cos(ang) * 0.24 * scale_vec.z)
			primitive(blossom, at + off, accent_key)


func build_streetlight(foot: Vector3, pole_h: float, arm_reach: float,
		pole_key: String, _bulb_key: String, arm_yaw: float = 0.0) -> void:
	var dir := Basis(Vector3.UP, arm_yaw)
	var bulb := _night_bulb_material()
	# Flanged cast base + tapered pole + curved bracket + streamlined luminaire hood
	var base := CylinderMesh.new()
	base.top_radius = 0.075
	base.bottom_radius = 0.105
	base.height = 0.42
	base.radial_segments = 14
	primitive(base, foot + Vector3(0, 0.21, 0), pole_key)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.042
	pole.bottom_radius = 0.062
	pole.height = pole_h
	pole.radial_segments = 14
	primitive(pole, foot + Vector3(0, pole_h * 0.5, 0), pole_key)
	var shoulder := foot + Vector3(0, pole_h - 0.08, 0)
	var tip := foot + dir * Vector3(0.0, pole_h + 0.26, -arm_reach)
	var mid := shoulder.lerp(tip, 0.5) + Vector3(0, 0.10, 0)
	tube(shoulder, mid, 0.056, pole_key)
	tube(mid, tip + dir * Vector3(0, 0, 0.14), 0.048, pole_key)
	var hood := primitive(MeshKit.lamp_hood_mesh(), tip, pole_key)
	hood.basis = dir
	var dome := SphereMesh.new()
	dome.radius = 0.105
	dome.height = 0.115
	dome.radial_segments = 12
	dome.rings = 8
	var bulb_inst := primitive(dome, tip + dir * Vector3(0, -0.025, -0.04), bulb)
	bulb_inst.basis = dir
	_add_night_spot(tip + dir * Vector3(0.0, -0.14, -0.06),
		dir * Basis(Vector3.RIGHT, -PI * 0.5 + 0.16), Color("#ffc44d"), 2.70, 14.0, 62.0)


func build_pole_lamp(bracket_base: Vector3, arm_reach: float, pole_key: String, arm_yaw: float = 0.0) -> void:
	var dir := Basis(Vector3.UP, arm_yaw)
	var bulb := _night_bulb_material()
	var tip := bracket_base + dir * Vector3(0.0, 0.22, -arm_reach)
	var mid := bracket_base.lerp(tip, 0.5) + Vector3(0, 0.06, 0)
	tube(bracket_base, mid, 0.042, pole_key)
	tube(mid, tip + dir * Vector3(0, 0, 0.10), 0.036, pole_key)
	var hood := primitive(MeshKit.lamp_hood_mesh(), tip, pole_key)
	hood.basis = dir
	var dome := SphereMesh.new()
	dome.radius = 0.095
	dome.height = 0.105
	dome.radial_segments = 12
	dome.rings = 8
	var bulb_inst := primitive(dome, tip + dir * Vector3(0, -0.024, -0.04), bulb)
	bulb_inst.basis = dir
	_add_night_spot(tip + dir * Vector3(0.0, -0.14, -0.05),
		dir * Basis(Vector3.RIGHT, -PI * 0.5 + 0.14), Color("#ffbe42"), 2.18, 12.2, 60.0)


func _night_bulb_material() -> String:
	var key := "NightStreetLampBulb"
	if not night_bulb_keys.has(key):
		ink(key, Color("#ffd974"), 0, 0.06)
		night_bulb_keys[key] = true
		register_night_glow(key, 0.0, 1.85)
	return key


func register_night_glow(key: String, day_glow: float, night_glow: float) -> void:
	if not materials.has(key):
		return
	var mat := materials[key] as ShaderMaterial
	if mat == null:
		return
	mat.set_shader_parameter("glow", day_glow)
	night_glow_materials.append({"material": mat, "day": day_glow, "night": night_glow})


func register_storefront_sign(mat: ShaderMaterial, hours: Vector2, night_glow: float, day_glow: float = 0.22) -> void:
	mat.set_shader_parameter("glow", 0.0)
	storefront_signs[mat] = {"hours": hours, "day": day_glow, "night": night_glow, "glow": 0.0, "labels": [] as Array[Label3D]}


func storefront_sign_material(key: String, base: String, hours: Vector2, brightness: float = 0.90) -> String:
	var mat := (materials[base] as ShaderMaterial).duplicate() as ShaderMaterial
	materials[key] = mat
	register_storefront_sign(mat, hours, brightness)
	return key


func lightbox_lettering(key: String, label: Label3D) -> void:
	(storefront_signs[materials[key]].labels as Array[Label3D]).append(label)


func update_storefront_signs(hour: float, night_amount: float) -> void:
	var time := fposmod(hour, 24.0)
	for mat in storefront_signs:
		var sign := storefront_signs[mat]
		var hours: Vector2 = sign.hours
		var is_open := time >= hours.x and time < hours.y
		if hours.y < hours.x:
			is_open = time >= hours.x or time < hours.y
		var glow := lerpf(sign.day, sign.night, night_amount) if is_open else 0.0
		if glow != sign.glow:
			sign.glow = glow
			mat.set_shader_parameter("glow", glow)
			for label: Label3D in sign.labels:
				label.shaded = not is_open


func _add_night_lamp(at: Vector3, color: Color, energy: float, omni_range: float) -> void:
	var light := add_omni_light(at, color, 0.0, omni_range)
	light.omni_attenuation = 1.05
	light.visible = false
	night_lamps.append({"light": light, "energy": energy})


func _add_night_spot(at: Vector3, aim: Basis, color: Color, energy: float, spot_range: float,
		angle_deg: float) -> void:
	var spot := SpotLight3D.new()
	spot.position = at
	spot.basis = aim
	spot.light_color = color
	spot.light_energy = 0.0
	spot.spot_range = spot_range
	spot.spot_angle = angle_deg
	spot.spot_angle_attenuation = 0.65
	spot.spot_attenuation = 0.72
	spot.visible = false
	section.add_child(spot)
	night_lamps.append({"light": spot, "energy": energy})


func set_night_lighting(amount: float) -> void:
	var enabled := amount > 0.01
	for entry in night_lamps:
		var light := entry.light as Light3D
		if is_instance_valid(light):
			light.visible = enabled
			light.light_energy = float(entry.energy) * amount
	for key: String in night_bulb_keys:
		if materials.has(key) and night_glow_materials.is_empty():
			(materials[key] as ShaderMaterial).set_shader_parameter("glow", 1.25 * amount)
	for glow_entry in night_glow_materials:
		var mat := glow_entry.material as ShaderMaterial
		if is_instance_valid(mat):
			mat.set_shader_parameter("glow", lerpf(float(glow_entry.day), float(glow_entry.night), amount))


func build_organic_tree(at: Vector2, height: float, leaves: Array[String], foliage: Dictionary,
		trunk_key: String, rng: RandomNumberGenerator, base_y: float = 0.16,
		pit_ground_key: String = "", curb_key: String = "") -> void:
	if not pit_ground_key.is_empty():
		span(at.x - 0.62, at.x + 0.62, 0.149, 0.162, at.y - 0.62, at.y + 0.62, pit_ground_key)
		for side: float in [-1.0, 1.0]:
			block(Vector3(at.x + side * 0.62, 0.172, at.y), Vector3(0.05, 0.03, 1.28), curb_key)
			block(Vector3(at.x, 0.172, at.y + side * 0.62), Vector3(1.24, 0.03, 0.05), curb_key)
	var trunk_h := height * 0.68
	var lean_seed := fmod(absf(at.x * 0.37 + at.y * 0.23), TAU)
	primitive(MeshKit.curved_tree_trunk_mesh(trunk_h, lean_seed), Vector3(at.x, base_y, at.y), trunk_key)
	var crown_anchor := Vector3(
		at.x + sin(PI + lean_seed) * 0.085,
		base_y + trunk_h * 0.86,
		at.y + cos(PI * 0.8 + lean_seed * 1.7) * 0.055
	)
	for i in range(40):
		var theta := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(0.16, 1.18)
		var top := Vector3(at.x + cos(theta) * radius, height + rng.randf_range(-1.18, -0.08),
			at.y + sin(theta) * radius)
		if i < 8:
			var fork := crown_anchor.lerp(top, 0.56) + Vector3(cos(theta + 0.4) * 0.10, -0.14, sin(theta + 0.4) * 0.10)
			tube(crown_anchor, fork, 0.072, trunk_key)
			tube(fork, top, 0.040, trunk_key)
			if i % 2 == 0:
				var sub_tip := fork + Vector3(cos(theta + 0.85) * 0.48, 0.34, sin(theta + 0.85) * 0.48)
				tube(fork, sub_tip, 0.026, trunk_key)
		var sz := rng.randf_range(0.84, 1.32)
		var frame := Basis.from_euler(Vector3(theta, radius, theta * 0.35))
		var dims := Vector3(sz, sz * rng.randf_range(0.68, 1.04), sz * rng.randf_range(0.76, 1.22))
		(foliage[leaves[i % leaves.size()]] as Array).append(Transform3D(frame.scaled_local(dims), top))
	solid(at.x - 0.18, at.x + 0.18, at.y - 0.18, at.y + 0.18)


func build_leaf_spray_mesh(seed_val: int = 2287) -> ArrayMesh:
	return MeshKit.leaf_cluster_card_mesh(seed_val)


func build_slatted_bench(at: Vector3, yaw: float, wood_key: String, iron_key: String,
		add_collision: bool = true) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var xform := Transform3D(frame, at)
	# Contoured 5-slat seat + 3-slat tilted backrest + arched cast-iron legs & curved armrests
	for sz_i in range(5):
		var f := float(sz_i) / 4.0
		var z_off := lerpf(-0.18, 0.20, f)
		var y_off := 0.435 + (0.015 if sz_i == 4 else (0.008 if sz_i == 0 else 0.0))
		var pitch := 0.06 if sz_i == 4 else (-0.08 if sz_i == 0 else 0.0)
		block(xform * Vector3(0.0, y_off, z_off), Vector3(1.66, 0.028, 0.074), wood_key,
			frame * Basis(Vector3.RIGHT, pitch))
	for bi in range(3):
		var y_b := 0.56 + float(bi) * 0.115
		var z_b := -0.225 - float(bi) * 0.024
		block(xform * Vector3(0.0, y_b, z_b), Vector3(1.66, 0.088, 0.026), wood_key,
			frame * Basis(Vector3.RIGHT, -0.22))
	# Under-seat steel strap stiffener
	bar(xform * Vector3(-0.68, 0.40, 0.0), xform * Vector3(0.68, 0.40, 0.0), 0.028, iron_key)
	for sx: float in [-0.66, 0.66]:
		# Front & rear curved legs with bolted foot pads
		bar(xform * Vector3(sx, 0.0, 0.21), xform * Vector3(sx, 0.42, 0.18), 0.038, iron_key)
		bar(xform * Vector3(sx, 0.0, -0.21), xform * Vector3(sx, 0.42, -0.19), 0.038, iron_key)
		bar(xform * Vector3(sx, 0.42, -0.19), xform * Vector3(sx, 0.42, 0.18), 0.036, iron_key)
		bar(xform * Vector3(sx, 0.17, -0.18), xform * Vector3(sx, 0.17, 0.18), 0.024, iron_key)
		block(xform * Vector3(sx, 0.014, 0.21), Vector3(0.075, 0.026, 0.095), iron_key, frame)
		block(xform * Vector3(sx, 0.014, -0.21), Vector3(0.075, 0.026, 0.095), iron_key, frame)
		# Backrest upright & looped armrest
		bar(xform * Vector3(sx, 0.42, -0.20), xform * Vector3(sx, 0.84, -0.295), 0.032, iron_key)
		bar(xform * Vector3(sx, 0.43, 0.17), xform * Vector3(sx, 0.61, 0.15), 0.028, iron_key)
		bar(xform * Vector3(sx, 0.61, 0.15), xform * Vector3(sx, 0.62, -0.23), 0.032, iron_key)
	if add_collision:
		var reach := absf(cos(yaw)) * 0.86 + absf(sin(yaw)) * 0.30
		var depth := absf(sin(yaw)) * 0.86 + absf(cos(yaw)) * 0.30
		solid(at.x - reach, at.x + reach, at.z - depth, at.z + depth)


func build_corner_trash_bin(at: Vector3, yaw: float, blue_key: String, green_key: String,
		dark_key: String, metal_key: String) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var xform := Transform3D(frame, at)
	# Heavy filleted plinth base + center post + dual rounded-edge sorted barrels + curved rain canopy + ashtray
	rounded_block(xform * Vector3(0.0, 0.03, 0.0), Vector3(0.90, 0.06, 0.40), 0.022, dark_key, frame)
	for sx: float in [-0.39, 0.39]:
		bar(xform * Vector3(sx, 0.05, 0.0), xform * Vector3(sx, 0.86, 0.0), 0.044, metal_key)
	bar(xform * Vector3(0.0, 0.05, -0.14), xform * Vector3(0.0, 0.86, -0.14), 0.036, metal_key)
	for side_idx in range(2):
		var bx := -0.195 if side_idx == 0 else 0.195
		var body_key := blue_key if side_idx == 0 else green_key
		rounded_block(xform * Vector3(bx, 0.42, 0.02), Vector3(0.35, 0.66, 0.33), 0.028, body_key, frame)
		rounded_block(xform * Vector3(bx, 0.76, 0.02), Vector3(0.37, 0.04, 0.35), 0.014, metal_key, frame)
		rounded_block(xform * Vector3(bx, 0.61, 0.188), Vector3(0.24, 0.14, 0.018), 0.007, dark_key, frame)
		rounded_block(xform * Vector3(bx, 0.36, 0.190), Vector3(0.20, 0.14, 0.008), 0.003, metal_key, frame)
	# Curved galvanized hood + rounded top cigarette ashtray tray
	var hood := primitive(MeshKit.bin_canopy_hood_mesh(0.88, 0.21), xform * Vector3(0.0, 0.86, 0.0), metal_key)
	hood.basis = frame
	rounded_block(xform * Vector3(0.0, 1.075, 0.0), Vector3(0.20, 0.032, 0.14), 0.011, dark_key, frame)
	rounded_block(xform * Vector3(0.0, 1.095, 0.0), Vector3(0.16, 0.010, 0.10), 0.004, metal_key, frame)
	var reach := absf(cos(yaw)) * 0.46 + absf(sin(yaw)) * 0.22
	var depth := absf(sin(yaw)) * 0.46 + absf(cos(yaw)) * 0.22
	solid(at.x - reach, at.x + reach, at.z - depth, at.z + depth)


func build_wheeled_trash_bin(at: Vector3, yaw: float, body_key: String, lid_key: String,
		dark_key: String, metal_key: String, label_text: String = "其他垃圾") -> void:
	var frame := Basis(Vector3.UP, yaw)
	var xform := Transform3D(frame, at)
	var top_lid_key := body_key if lid_key.is_empty() else lid_key
	var tire_key := dark_key
	var stencil_col := Color("#f0efe8")
	# Rear heavy steel axle + dual dished rubber caster wheels + rounded front bottom wear skids
	bar(xform * Vector3(-0.30, 0.105, -0.21), xform * Vector3(0.30, 0.105, -0.21), 0.022, metal_key)
	for wx: float in [-0.275, 0.275]:
		var wheel_c := xform * Vector3(wx, 0.105, -0.21)
		var wheel_axis := frame * Vector3(0.050, 0.0, 0.0)
		tube(wheel_c - wheel_axis * 0.5, wheel_c + wheel_axis * 0.5, 0.205, tire_key)
		var cap_c := xform * Vector3(wx + signf(wx) * 0.022, 0.105, -0.21)
		var cap_axis := frame * Vector3(0.014, 0.0, 0.0)
		tube(cap_c - cap_axis * 0.5, cap_c + cap_axis * 0.5, 0.115, metal_key)
		rounded_block(xform * Vector3(wx * 0.62, 0.018, 0.18), Vector3(0.06, 0.036, 0.075), 0.012, tire_key, frame)
	# Molded 240L EN-840 HDPE body (large R~9.5cm corners, front pilasters, side grips, comb-lift collar + gussets)
	mesh_batch(MeshKit.wheeled_bin_body_mesh(), "WheeledBinBodyV2", at, body_key, frame)
	# Molded hinged overlapping lid + central raised trapezoid crown + corner grip pads & finger ribs
	mesh_batch(MeshKit.wheeled_bin_lid_mesh(), "WheeledBinLidV2", at, top_lid_key, frame)
	for side_x: float in [-0.205, 0.205]:
		rounded_block(xform * Vector3(side_x, 0.962, 0.305), Vector3(0.092, 0.020, 0.070), 0.008, top_lid_key, frame)
		for ri in range(4):
			var rx := side_x - 0.027 + float(ri) * 0.018
			rounded_block(xform * Vector3(rx, 0.974, 0.305), Vector3(0.009, 0.008, 0.056), 0.003, top_lid_key, frame)
	# Molded rear hinge knuckles & push handle rail
	for hx: float in [-0.185, 0.185]:
		rounded_block(xform * Vector3(hx, 0.946, -0.345), Vector3(0.044, 0.052, 0.110), 0.013, top_lid_key, frame)
	bar(xform * Vector3(-0.21, 0.946, -0.388), xform * Vector3(0.21, 0.946, -0.388), 0.030, top_lid_key)
	# Circular white litter-thrower pictogram aligned parallel to the tapered front belly + compact collar stencil badge
	var emblem := Sprite3D.new()
	emblem.texture = Textures.wheeled_bin_emblem_texture()
	emblem.pixel_size = 0.00175
	emblem.shaded = true
	emblem.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	emblem.basis = frame * Basis(Vector3.RIGHT, 0.084)
	emblem.position = xform * Vector3(0.0, 0.50, 0.296)
	section.add_child(emblem)
	if not label_text.is_empty():
		var collar_badge := label_text.left(4)
		text_front(collar_badge, xform * Vector3(-0.14, 0.892, 0.391), 0.040, stencil_col, yaw)
	var w_reach := absf(cos(yaw)) * 0.34 + absf(sin(yaw)) * 0.39
	var w_depth := absf(sin(yaw)) * 0.34 + absf(cos(yaw)) * 0.39
	solid(at.x - w_reach, at.x + w_reach, at.z - w_depth, at.z + w_depth)


func build_guardrail_run(x0: float, x1: float, z: float, rail_key: String, _base_key: String,
		warn_key: String, base_y: float = 0.15) -> void:
	var length := x1 - x0
	if length < 0.55:
		return
	var count := maxi(1, roundi(length / 1.35))
	var step := length / float(count)
	var post_mesh := MeshKit.sidewalk_bollard_post_mesh()
	var band_mesh := MeshKit.sidewalk_bollard_bands_mesh()
	for bi in range(count + 1):
		var px := x0 + float(bi) * step
		var at := Vector3(px, base_y, z)
		mesh_batch(post_mesh, "sidewalk_bollard_post", at, rail_key)
		mesh_batch(band_mesh, "sidewalk_bollard_bands", at, warn_key)
		solid(px - 0.10, px + 0.10, z - 0.10, z + 0.10)


func build_wheel_fender(xform: Transform3D, center: Vector3, radius: float, width: float, key: String) -> void:
	var segs := 8
	var span_arc := PI * 0.56
	var start_a := PI * 0.22
	var seg_len := (radius * span_arc / float(segs)) * 1.12
	for i in range(segs):
		var a := lerpf(start_a, start_a + span_arc, (float(i) + 0.5) / float(segs))
		var local_p := center + Vector3(0.0, sin(a) * radius, cos(a) * radius)
		var seg_b := xform.basis * Basis(Vector3.RIGHT, -(a - PI * 0.5))
		block(xform * local_p, Vector3(width, 0.016, seg_len), key, seg_b)


func emit_curb_run(start_pos: float, end_pos: float, cross_min: float, cross_max: float,
		y_bot: float, y_top: float, road_side_sign: float, axis_is_x: bool,
		curb_key: String, ramp_start: bool = false, ramp_end: bool = false,
		true_start: float = 0.0, true_end: float = 0.0, warn_key: String = "",
		dark_key: String = "") -> void:
	if end_pos - start_pos <= 0.02:
		return
	var r0 := true_start if true_end > true_start else start_pos
	var r1 := true_end if true_end > true_start else end_pos
	var base_col := (materials[curb_key] as ShaderMaterial).get_shader_parameter("tint") as Color
	var alt_key := ink(curb_key + "_Alt", base_col * Color(0.90, 0.89, 0.86), 10, 0.22)
	var seam_key := ink(curb_key + "_Seam", Color("#474540"), 3, 0.28)
	var gutter_key := ink(curb_key + "_Gutter", Color("#565855"), 3, 0.26)
	# Recessed dark mortar core so every granite stone joint casts an authentic vertical shadow
	_curb_span(axis_is_x, start_pos, end_pos, y_bot, y_top - 0.028,
		cross_min + 0.022, cross_max - 0.022, seam_key)
	# Concrete roadside gutter haunch apron anchoring curbstone into the asphalt shoulder
	var g0 := (cross_min - 0.13) if road_side_sign < 0.0 else (cross_max - 0.005)
	var g1 := (cross_min + 0.005) if road_side_sign < 0.0 else (cross_max + 0.13)
	_curb_span(axis_is_x, start_pos, end_pos, 0.001, 0.016, g0, g1, gutter_key)

	var step_len := 0.86
	var gap := 0.014
	var i0 := floori(start_pos / step_len)
	var i1 := ceili(end_pos / step_len) - 1
	for i in range(i0, i1 + 1):
		var s0 := maxf(start_pos, float(i) * step_len + gap * 0.5)
		var s1 := minf(end_pos, float(i + 1) * step_len - gap * 0.5)
		if s1 - s0 <= 0.03:
			continue
		var mid := (s0 + s1) * 0.5
		var drop := 1.0
		var corner_warn := false
		if ramp_start and (mid - r0) < 1.85:
			drop = minf(drop, clampf((mid - r0) / 1.85, 0.18, 1.0))
			corner_warn = (mid - r0) < 1.50
		if ramp_end and (r1 - mid) < 1.85:
			drop = minf(drop, clampf((r1 - mid) / 1.85, 0.18, 1.0))
			corner_warn = corner_warn or (r1 - mid) < 1.50
		var stone_top := lerpf(y_bot + 0.022, y_top, drop)
		var tone := curb_key if (posmod(i, 5) != 2 and posmod(i, 7) != 4) else alt_key
		if corner_warn and not warn_key.is_empty():
			tone = warn_key if posmod(i, 2) == 0 else (dark_key if not dark_key.is_empty() else seam_key)
		var fillet_r := clampf(0.024, 0.008, minf(stone_top - y_bot, cross_max - cross_min) * 0.28)
		_curb_rounded_span(axis_is_x, s0, s1, y_bot, stone_top, cross_min, cross_max, fillet_r, tone)


func _curb_span(axis_is_x: bool, s0: float, s1: float, y0: float, y1: float,
		c0: float, c1: float, key: String) -> void:
	if s1 - s0 <= 0.002 or c1 - c0 <= 0.002 or y1 - y0 <= 0.002:
		return
	if axis_is_x:
		span(s0, s1, y0, y1, c0, c1, key)
	else:
		span(c0, c1, y0, y1, s0, s1, key)


func _curb_rounded_span(axis_is_x: bool, s0: float, s1: float, y0: float, y1: float,
		c0: float, c1: float, radius: float, key: String) -> void:
	if s1 - s0 <= 0.004 or c1 - c0 <= 0.004 or y1 - y0 <= 0.004:
		return
	if axis_is_x:
		rounded_span(s0, s1, y0, y1, c0, c1, radius, key)
	else:
		rounded_span(c0, c1, y0, y1, s0, s1, radius, key)
