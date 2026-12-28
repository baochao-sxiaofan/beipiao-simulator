@tool
extends RefCounted

const FOLDER := "res://street/models/starlight/"
static var scenes: Dictionary[String, PackedScene] = {}
static var parts: Dictionary[String, Mesh] = {}
static var mesh_templates: Dictionary[String, Array] = {}


static func _realistic_trike_mesh(source: Mesh) -> Mesh:
	# The authored trike is reused in several streets. Give the labor-stall
	# instance a grounded utility-vehicle finish without mutating the imported
	# GLB materials shared by the rest of the map.
	var mesh := source.duplicate(true) as Mesh
	for surface in mesh.get_surface_count():
		var original := source.surface_get_material(surface) as StandardMaterial3D
		if original == null:
			continue
		var material := original.duplicate() as StandardMaterial3D
		match original.resource_name:
			"PowderCoat":
				# Common teal utility enamel. Real trikes have a soft, slightly
				# chalky clear coat instead of a mirror-like metallic body.
				material.albedo_color = Color("#17656a")
				material.metallic = 0.08
				material.roughness = 0.62
				material.metallic_specular = 0.32
				material.clearcoat = 0.18
				material.clearcoat_roughness = 0.42
			"BrushedAluminium":
				material.albedo_color = Color("#a6aaa5")
				material.metallic = 0.82
				material.roughness = 0.34
				material.metallic_specular = 0.52
			"Rubber":
				material.albedo_color = Color("#171b1a")
				material.metallic = 0.0
				material.roughness = 0.96
				material.metallic_specular = 0.18
			"GlowWarm":
				material.albedo_color = Color("#ffe0a3")
				material.emission_enabled = true
				material.emission = Color("#ffb957")
				material.emission_energy_multiplier = 0.72
				material.roughness = 0.23
			"StandingSeamRoof":
				# Sun-faded painted steel for the box roof and mudguards.
				material.albedo_color = Color("#d2c7ab")
				material.metallic = 0.18
				material.roughness = 0.68
				material.metallic_specular = 0.28
			"TurquoiseTiles":
				# Keep the original detail map, but remove the toy-like cyan cast.
				material.albedo_color = Color("#4b7775")
				material.metallic = 0.04
				material.roughness = 0.72
				material.metallic_specular = 0.24
		mesh.surface_set_material(surface, material)
	return mesh


# Share tuned resources across parked batches and articulated player parts.
static var street_finishes: Dictionary = {}


static func _street_finish(source: StandardMaterial3D) -> StandardMaterial3D:
	if street_finishes.has(source):
		return street_finishes[source]
	var finish := source.duplicate() as StandardMaterial3D
	match source.resource_name:
		"MobilityEnamel", "CargoEnamel":
			var cargo := source.resource_name == "CargoEnamel"
			finish.metallic = .09
			finish.roughness = .47 if cargo else .29
			finish.clearcoat_enabled = true
			finish.clearcoat = .21 if cargo else .48
			finish.clearcoat_roughness = .38 if cargo else .19
		"MobilitySaddle":
			finish.roughness = .59
			finish.metallic = 0.
			finish.metallic_specular = .28
		"RoadRubber", "MobilityTyre", "Rubber":
			finish.metallic = 0.
			finish.metallic_specular = .17
			finish.roughness = .91
		"Stainless", "BrushedAluminium":
			finish.metallic = .84
			finish.roughness = .41
		"PowderCoat":
			finish.roughness = .58
			finish.metallic = .12
		_:
			finish = source
	street_finishes[source] = finish
	return finish


static func place(parent: Node3D, asset: String, placement: Transform3D) -> Node3D:
	var instance := _scene(asset).instantiate() as Node3D
	if asset.begins_with("bicycle_") or asset.begins_with("ebike_") or asset == "bin":
		for item: MeshInstance3D in instance.find_children("*", "MeshInstance3D", true, false):
			for index in item.mesh.get_surface_count():
				var source := item.mesh.surface_get_material(index) as StandardMaterial3D
				if source:
					item.set_surface_override_material(index, _street_finish(source))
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
			var mesh_for_batch: Mesh = item.mesh
			if asset == "village_trike":
				mesh_for_batch = _realistic_trike_mesh(item.mesh)
			elif asset in ["market_trike","bicycle_parked","bicycle_parked_no_basket","ebike_parked","classic_scooter_parked","bin"]:
				mesh_for_batch = item.mesh.duplicate() as Mesh
				for index in item.mesh.get_surface_count():
					var source := item.mesh.surface_get_material(index) as StandardMaterial3D
					if source:
						mesh_for_batch.surface_set_material(index, _street_finish(source))
			items.append({"mesh": mesh_for_batch, "transform": model.transform * placement, "shadows": shadows})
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
				finish.set_shader_parameter("road_grain", preload("res://street/street_textures.gd").detail_for_finish(0))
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
			var paint := item.get_active_material(index) as StandardMaterial3D
			if paint == null or not paint.resource_name.begins_with("MobilityEnamel"):
				continue
			if not vehicle_paints.has(color):
				var finish := paint.duplicate() as StandardMaterial3D
				finish.albedo_color = color
				vehicle_paints[color] = finish
			item.set_surface_override_material(index, vehicle_paints[color])
