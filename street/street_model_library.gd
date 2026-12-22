@tool
extends RefCounted

const FOLDER := "res://street/models/starlight/"
static var scenes: Dictionary[String, PackedScene] = {}
static var parts: Dictionary[String, Mesh] = {}
static var mesh_templates: Dictionary[String, Array] = {}


static func place(parent: Node3D, asset: String, placement: Transform3D) -> Node3D:
	var instance := _scene(asset).instantiate() as Node3D
	parent.add_child(instance)
	instance.transform = placement
	if asset in ["ac", "bin", "chair", "table", "shelf", "cooler", "grill", "terrace", "flowerbox", "planter"]:
		for item: MeshInstance3D in instance.find_children("*", "MeshInstance3D", true, false):
			item.visibility_range_end = 31.0
			item.visibility_range_end_margin = 6.0
			if asset in ["ac", "shelf", "cooler", "planter", "flowerbox", "bin"]:
				item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


static func templates(asset: String) -> Array:
	if not mesh_templates.has(asset):
		var model := _scene(asset).instantiate() as Node3D
		var items: Array[Dictionary] = []
		for item: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			var placement := item.transform
			var ancestor := item.get_parent() as Node3D
			while ancestor != model:
				placement = ancestor.transform * placement
				ancestor = ancestor.get_parent() as Node3D
			var shadows := true
			for surface in item.mesh.get_surface_count():
				var material := item.mesh.surface_get_material(surface) as BaseMaterial3D
				# GLTF imports COLOR_0, but the Blender material uses a
				# constant base colour unless we enable the vertex channel.
				if material != null and material.resource_name == "ShopGoods":
					material.vertex_color_use_as_albedo = true
				if material != null and (material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.emission_enabled):
					shadows = false
			items.append({"mesh": item.mesh, "transform": model.transform * placement, "shadows": shadows})
		model.free()
		mesh_templates[asset] = items
	return mesh_templates[asset]


static func part(asset: String, mesh_name: String) -> Mesh:
	var key := asset + "/" + mesh_name
	if not parts.has(key):
		var model := _scene(asset).instantiate()
		var instance := model.find_child(mesh_name, true, false) as MeshInstance3D
		parts[key] = instance.mesh
		model.free()
	return parts[key]


static func _scene(asset: String) -> PackedScene:
	if not scenes.has(asset):
		scenes[asset] = load(FOLDER + asset + ".glb") as PackedScene
	return scenes[asset]


const VehicleFinish = preload("res://street/vehicle_finish.gdshader")
static var coachwork: Dictionary[Color, ShaderMaterial] = {}


static func finish_car(asset: Node3D, color: Color) -> void:
	for item: MeshInstance3D in asset.find_children("*", "MeshInstance3D", true, false):
		for index in item.mesh.get_surface_count():
			var name := item.mesh.surface_get_material(index).resource_name
			var glass := name.begins_with("CarWindowGlass")
			var paint := name.begins_with("MobilityEnamel")
			if not glass and not paint:
				item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				continue
			var key := Color.TRANSPARENT if glass else color
			if not coachwork.has(key):
				var finish := ShaderMaterial.new()
				finish.shader = VehicleFinish
				finish.set_shader_parameter("glazing", glass)
				finish.set_shader_parameter("tint", key)
				coachwork[key] = finish
			item.set_surface_override_material(index, coachwork[key])
			if glass:
				item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static var parked_enamel: StandardMaterial3D


static func parked_paint(original: StandardMaterial3D) -> StandardMaterial3D:
	if parked_enamel == null:
		parked_enamel = original.duplicate()
		parked_enamel.albedo_color = Color.WHITE
		parked_enamel.vertex_color_use_as_albedo = true
		parked_enamel.vertex_color_is_srgb = true
	return parked_enamel


static var vehicle_paints: Dictionary[Color, StandardMaterial3D] = {}


static func tint_vehicle(asset: Node3D, color: Color) -> void:
	for item: MeshInstance3D in asset.find_children("*", "MeshInstance3D", true, false):
		for index in item.mesh.get_surface_count():
			var paint := item.mesh.surface_get_material(index) as StandardMaterial3D
			if paint == null or not paint.resource_name.begins_with("MobilityEnamel"):
				continue
			if not vehicle_paints.has(color):
				var finish := paint.duplicate() as StandardMaterial3D
				finish.albedo_color = color
				vehicle_paints[color] = finish
			item.set_surface_override_material(index, vehicle_paints[color])
