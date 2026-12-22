@tool
extends Node3D

const Surface = preload("res://street/graphite_surface.gdshader")
const FoliageCard = preload("res://street/foliage_card.gdshader")
const Typeface = preload("res://scripts/typeface.gd")
const Patina = preload("res://street/textures/painted-patina.png")
const Textures = preload("res://street/street_textures.gd")
const MeshKit = preload("res://street/street_mesh_kit.gd")
const NO_SHADOW_MATERIALS := {
	# Broad terrain and paving receive shadows. Casting from an overlapping subgrade
	# aliases the receiver in the Compatibility directional shadow atlas.
	"Earth": true, "MansionForecourt": true, "MansionGardenPath": true,
	"WmAsphalt": true, "WmSidewalkPavers": true, "WmRiverPromenade": true,
	"WdAsphalt": true, "WdPavers": true, "WdParkGrass": true, "WeatheredAsphalt": true,
	"SidewalkPavers": true, "CourtyardGrass": true, "ExpansionAsphalt": true,
	"ExpansionPaving": true, "ExpansionGrass": true, "StarlightPaver": true,
	"StarlightBorder": true, "LaborPermeablePavers": true,
	"JunctionAsphalt": true, "AlleyConcrete": true, "JunctionPavers": true, "JunctionKerb": true,
	# Thin paint must remain visible near both ends of long, batched roads.
	"RoadPaint": true, "TrafficYellow": true, "WmLineWhite": true, "WmLineYellow": true,
	"ExpansionWhitePaint": true, "ExpansionOchrePaint": true, "WestRoadPaint": true,
	"WestRoadStripe": true, "CourtBoundary": true, "CrosswalkPaint": true, "MarkingOchre": true, "VillageSharedAsphalt": true,
	"VillageAsphaltRepair": true, "OldUnevenConcreteShoulder": true, "VillagePouredConcrete": true,
	"GutterDamp": true, "TangledBlackCable": true, "FlyerYellow": true, "FlyerPink": true,
	"FlyerBlue": true, "OldYardOilMarks": true, "FishTankWater": true, "LiveFishSilver": true,
	"FriedSnackGold": true, "CookingOilAmber": true, "CrateLeafyVeg": true, "CrateTomatoVeg": true,
	"ProduceYellowVeg": true, "ProduceRadishWhite": true,
}

const ARCHITECTURE_TEXTURES := ["", "paving", "masonry", "wood", "brushed", "acrylic", "asphalt"]
static var architecture_sets: Dictionary[int, Array] = {}
static var _shared_unit_box: BoxMesh
static var _shared_unit_tube: CylinderMesh

static func _get_unit_box() -> BoxMesh:
	if _shared_unit_box == null:
		_shared_unit_box = BoxMesh.new()
		_shared_unit_box.size = Vector3.ONE
	return _shared_unit_box

static func _get_unit_tube() -> CylinderMesh:
	if _shared_unit_tube == null:
		_shared_unit_tube = CylinderMesh.new()
		_shared_unit_tube.top_radius = 0.5
		_shared_unit_tube.bottom_radius = 0.5
		_shared_unit_tube.height = 1.0
		_shared_unit_tube.radial_segments = 12
		_shared_unit_tube.rings = 0
	return _shared_unit_tube

var materials: Dictionary = {}
var obstruction: Array[Rect2] = []
var parking_spaces: Array[Dictionary] = []
var camera_covers: Dictionary = {}
var cutaway_state: Dictionary = {}
var cutaway_grid: Dictionary[Vector2i, Array] = {}
var cutaway_parts: Dictionary[Node3D, Array] = {}
const CUTAWAY_CELL := 16.0
var text_face: FontVariation
var section: Node3D
var batches: Dictionary = {}
var tube_batches: Dictionary = {}
var mesh_batches: Dictionary = {}
var model_batches: Dictionary = {}
var parked_batches: Dictionary = {}
var shadow_boxes: Array[Transform3D] = []
const DistrictModels = preload("res://street/street_model_library.gd")
enum SedanStyle { AUTO = -1, COMPACT, EXECUTIVE, SPORT, HYBRID }
const SEDAN_ASSETS := ["sedan_body", "sedan_executive", "sedan_sport", "sedan_hybrid"]
const SEDAN_WHEEL_RADIUS := 0.315
const VAN_WHEEL_RADIUS := 0.278
var night_lamps: Array[Dictionary] = []
var night_bulb_keys: Dictionary = {}
var night_glow_materials: Array[Dictionary] = []
var foliage_materials: Array[ShaderMaterial] = []
var storefront_signs: Dictionary[ShaderMaterial, Dictionary] = {}


func prepare_cutaways() -> void:
	for row: Node3D in camera_covers:
		var volume: AABB = camera_covers[row]
		var low := _cutaway_cell(volume.position)
		var high := _cutaway_cell(volume.end)
		for x in range(low.x, high.x + 1):
			for z in range(low.y, high.y + 1):
				var address := Vector2i(x, z)
				if not cutaway_grid.has(address):
					cutaway_grid[address] = []
				cutaway_grid[address].append(row)
		var reveal_height := maxf(2.05, volume.position.y)
		var copies: Dictionary[ShaderMaterial, ShaderMaterial] = {}
		var labels: Array[Label3D] = []
		for item in row.get_children():
			if item is MeshInstance3D or item is MultiMeshInstance3D:
				var original := item.material_override as ShaderMaterial
				if original == null or original.shader == null or not original.shader.code.contains("uniform float cutaway "):
					continue
				if not copies.has(original):
					var local_material := original.duplicate() as ShaderMaterial
					local_material.set_shader_parameter("cutaway_floor_height", reveal_height)
					copies[original] = local_material
					if storefront_signs.has(original):
						storefront_signs[original].cutaway_materials.append(local_material)
				item.material_override = copies[original]
			elif item is Label3D and item.global_position.y >= reveal_height:
				labels.append(item)
		cutaway_parts[row] = [copies.values(), labels]


func _consolidate_multimeshes(root_node: Node3D, protected: Dictionary, allow_recurse_protected: bool) -> void:
	var root_inv := root_node.global_transform.affine_inverse()
	var unit_box := _get_unit_box()
	var unit_tube := _get_unit_tube()
	var buckets: Dictionary = {}
	var to_free: Array[Node] = []
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node != root_node:
			if not allow_recurse_protected and protected.has(node):
				continue
			if node is Node3D and not (node as Node3D).visible:
				continue
			if node is Skeleton3D:
				continue
			var nname := String(node.name)
			if nname.contains("DoorPivot") or nname.contains("Shutter") or nname.contains("CartCover") or nname.contains("MorningWorker"):
				continue
		if node is MultiMeshInstance3D:
			var mmi := node as MultiMeshInstance3D
			var mm := mmi.multimesh
			if mm != null and mm.mesh != null and mm.instance_count > 0 \
					and mm.transform_format == MultiMesh.TRANSFORM_3D \
					and not mm.use_colors and not mm.use_custom_data:
				var mmi_to_root := root_inv * mmi.global_transform
				var is_primitive := (mm.mesh == unit_box or mm.mesh == unit_tube)
				var base_shadow := mmi.cast_shadow
				var base_dist := mmi.visibility_range_end
				var mat_override := mmi.material_override
				var mat_id := mat_override.get_instance_id() if mat_override != null else 0
				var mesh_id := mm.mesh.get_instance_id()
				var count := mm.instance_count
				for i in range(count):
					var local_xf := mmi_to_root * mm.get_instance_transform(i)
					var eff_shadow := base_shadow
					var eff_dist := base_dist
					if is_primitive and base_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
						var ext := local_xf.basis.get_scale().abs()
						var max_d := maxf(ext.x, maxf(ext.y, ext.z))
						var vol := ext.x * ext.y * ext.z
						if max_d < 0.72 or vol < 0.06:
							eff_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
							if eff_dist <= 0.0:
								eff_dist = 46.0
					var bkey := "%d:%d:%d:%d" % [mesh_id, mat_id, int(eff_shadow), int(round(eff_dist))]
					# Avoid district-wide AABBs for high-poly furniture and foliage.
					if not is_primitive or node.get_parent().has_meta("local_lighting"):
						bkey += ":%d:%d" % [floori(local_xf.origin.x/18.0),floori(local_xf.origin.z/18.0)]
					var bucket: Dictionary
					if buckets.has(bkey):
						bucket = buckets[bkey]
					else:
						bucket = {
							"mesh": mm.mesh,
							"mat": mat_override,
							"shadow": eff_shadow,
							"dist": eff_dist,
							"forms": [] as Array[Transform3D],
						}
						buckets[bkey] = bucket
					(bucket.forms as Array[Transform3D]).append(local_xf)
				to_free.append(mmi)
				continue
		elif node is MeshInstance3D:
			var mi := node as MeshInstance3D
			var mname := String(mi.name)
			if mi.mesh != null and mname != "ShadowProxy" and not mname.begins_with("Letters_"):
				var sz := mi.mesh.get_aabb().size * mi.global_basis.get_scale().abs()
				var max_ext := maxf(sz.x, maxf(sz.y, sz.z))
				if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and max_ext < 0.85:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if mi.visibility_range_end <= 0.0:
					if max_ext < 0.85:
						mi.visibility_range_end = 42.0
					elif max_ext < 2.2:
						mi.visibility_range_end = 58.0
		for c in node.get_children():
			stack.append(c)
	if not buckets.is_empty():
		var holder := Node3D.new()
		holder.name = "StaticBatches"
		root_node.add_child(holder)
		var idx := 0
		for bkey in buckets:
			var b: Dictionary = buckets[bkey]
			var forms: Array[Transform3D] = b.forms
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = b.mesh as Mesh
			mm.instance_count = forms.size()
			for i in range(forms.size()):
				mm.set_instance_transform(i, forms[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "Batch_%04d" % idx
			mmi.multimesh = mm
			mmi.material_override = b.mat as Material
			mmi.cast_shadow = int(b.shadow) as GeometryInstance3D.ShadowCastingSetting
			if float(b.dist) > 0.0:
				mmi.visibility_range_end = float(b.dist)
			holder.add_child(mmi)
			idx += 1
	for old_node in to_free:
		old_node.queue_free()


func optimize_static_geometry() -> void:
	var protected: Dictionary = {}
	var cutaway_rows: Array[Node3D] = []
	for row in camera_covers:
		if is_instance_valid(row):
			protected[row] = true
			cutaway_rows.append(row as Node3D)
	var upper_floors: Variant = get("upper_floors")
	if upper_floors is Dictionary:
		for k in (upper_floors as Dictionary).keys():
			if is_instance_valid(k):
				protected[k] = true
	var portal_canopies: Variant = get("portal_canopies")
	if portal_canopies is Dictionary:
		for parts in (portal_canopies as Dictionary).values():
			if parts is Array:
				for p in parts:
					if is_instance_valid(p):
						protected[p] = true
	_consolidate_multimeshes(self, protected, false)
	for row in cutaway_rows:
		_consolidate_multimeshes(row, protected, true)


func compute_world_bounds() -> Rect2:
	var has_any := false
	var min_x := INF
	var max_x := -INF
	var min_z := INF
	var max_z := -INF
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is VisualInstance3D and not (node as Node3D).is_queued_for_deletion():
			var vi := node as VisualInstance3D
			var aabb := vi.get_aabb()
			if aabb.size != Vector3.ZERO:
				var xf := vi.global_transform
				var gaabb := xf * aabb
				min_x = minf(min_x, gaabb.position.x)
				max_x = maxf(max_x, gaabb.end.x)
				min_z = minf(min_z, gaabb.position.z)
				max_z = maxf(max_z, gaabb.end.z)
				has_any = true
		for c in node.get_children():
			stack.append(c)
	if not has_any:
		return Rect2()
	return Rect2(min_x, min_z, max_x - min_x, max_z - min_z)


func _cutaway_cell(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x / CUTAWAY_CELL), floori(at.z / CUTAWAY_CELL))


func update_cutaway(eye: Vector3, target: Vector3) -> bool:
	var a := _cutaway_cell(eye)
	var b := _cutaway_cell(target)
	var hit: Dictionary[Node3D, bool] = {}
	if not cutaway_grid.is_empty():
		for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
			for z in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
				for row: Node3D in cutaway_grid.get(Vector2i(x, z), []):
					if not hit.has(row) and (camera_covers[row] as AABB).intersects_segment(eye, target) != null:
						hit[row] = true
	for row: Node3D in cutaway_state:
		if not hit.has(row):
			_show_cutaway(row, false)
	for row: Node3D in hit:
		if not cutaway_state.has(row):
			_show_cutaway(row, true)
	cutaway_state = hit
	return not hit.is_empty()


func _show_cutaway(row: Node3D, active: bool) -> void:
	var parts: Array = cutaway_parts[row]
	for material: ShaderMaterial in parts[0]:
		material.set_shader_parameter("cutaway", float(active))
	for label: Label3D in parts[1]:
		label.visible = not active


func begin_section(parent: Node3D, title: String) -> void:
	section = Node3D.new()
	section.name = title
	parent.add_child(section)
	batches = {}
	tube_batches = {}
	mesh_batches = {}
	model_batches = {}
	parked_batches = {}
	shadow_boxes.clear()


func finish_section() -> void:
	if not shadow_boxes.is_empty():
		var shadows := MultiMesh.new()
		shadows.transform_format = MultiMesh.TRANSFORM_3D
		shadows.mesh = _get_unit_box()
		shadows.instance_count = shadow_boxes.size()
		for i in shadows.instance_count:
			shadows.set_instance_transform(i, shadow_boxes[i])
		var proxy := MultiMeshInstance3D.new()
		proxy.name = "MasonryShadow"
		proxy.multimesh = shadows
		proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		section.add_child(proxy)
	# Per-instance paint allows a whole rack of mixed-colour bicycles to
	# share the chassis, wire baskets, tires and spoke meshes.
	for cell in parked_batches.values():
		for template in DistrictModels.templates(cell.asset):
			var parts := MultiMesh.new()
			parts.transform_format = MultiMesh.TRANSFORM_3D
			parts.mesh = template.mesh
			var mat := parts.mesh.surface_get_material(0) as StandardMaterial3D
			var painted := mat != null and mat.resource_name.begins_with("MobilityEnamel")
			parts.use_colors = painted
			parts.instance_count = cell.forms.size()
			var batch := MultiMeshInstance3D.new()
			if painted:
				batch.material_override = DistrictModels.parked_paint(mat)
			for index in parts.instance_count:
				parts.set_instance_transform(index, cell.forms[index]*template.transform)
				if painted:
					parts.set_instance_color(index, cell.colors[index])
			batch.name = cell.asset
			batch.multimesh = parts
			batch.visibility_range_end = 25.0
			batch.visibility_range_end_margin = 3.0
			batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			section.add_child(batch,true)
	for asset in model_batches:
		var entry: Dictionary = model_batches[asset]
		for template: Dictionary in DistrictModels.templates(asset):
			var instances := MultiMesh.new()
			instances.transform_format = MultiMesh.TRANSFORM_3D
			instances.mesh = template.mesh
			instances.instance_count = entry.forms.size()
			for i in instances.instance_count:
				instances.set_instance_transform(i, entry.forms[i] * template.transform)
			var group := MultiMeshInstance3D.new()
			if asset in ["wheelie_black","wheelie_green","sorting_bin","village_powerpole","avenue_powerpole"]:
				group.material_override = _curb_material(instances.mesh.surface_get_material(0))
			group.name = asset
			group.multimesh = instances
			group.visibility_range_end = entry.distance
			if not template.shadows or not entry.shadows:
				group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			section.add_child(group, true)
	_finish_batches(batches, _get_unit_box(), "")
	if not tube_batches.is_empty():
		_finish_batches(tube_batches, _get_unit_tube(), "Tubes")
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
		if _no_sign_shadow(key):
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
		if _no_sign_shadow(key):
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
		_apply_architecture_maps(material, key, finish)
		if finish == 16:
			material.set_shader_parameter("detail_texture", Textures.bark_texture())
			material.set_shader_parameter("use_detail_texture", true)
			material.set_shader_parameter("detail_uv_scale", 0.55)
			material.set_shader_parameter("detail_strength", 0.50)
		elif finish in [0, 1, 2, 3, 5, 6, 8, 9, 10, 15]:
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
			elif finish == 8:
				uv_scale = 1.35
				strength = 0.30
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


func _apply_architecture_maps(mat: ShaderMaterial, key: String, finish: int) -> void:
	var token := key.to_lower()
	var profile := 0
	var treatment := 0
	if "asphalt" in token or key == "Resurfacing":
		treatment = 1
	elif key in ["RoadPaint","TrafficYellow","CrosswalkPaint","MarkingOchre","WdYellow",
			"WdWhite","WmLineYellow","WmLineWhite","ExpansionWhitePaint","ExpansionOchrePaint"]:
		treatment = 2
	elif key in ["PouredVillageApron","CourtConcrete","AlleyConcrete","OldUnevenConcreteShoulder","VillagePouredConcrete"]:
		treatment = 3
	elif finish == 1 or finish == 15 or "plaster" in token or "render" in token or "stucco" in token:
		treatment = 4
	elif finish == 4 and ("window" in token or "house" in token or "stair" in token):
		treatment = 5
	mat.set_shader_parameter("street_surface",treatment)
	if finish == 2 or (finish == 10 and ("paver" in token or "border" in token)):
		profile = 1
	elif finish == 3:
		profile = 6
	elif finish == 15 or ("brick" in token or "masonry" in token):
		profile = 2
	elif finish == 0 and ("plaster" in token or "concrete" in token or "stucco" in token):
		profile = 1
	elif "wood" in token or "oak" in token or "walnut" in token:
		profile = 3
	elif finish == 9:
		profile = 4
	elif finish == 8 or "fascia" in token or "signface" in token:
		profile = 5
	if profile == 0:
		return
	if not architecture_sets.has(profile):
		var stem := "res://street/textures/pbr/" + String(ARCHITECTURE_TEXTURES[profile])
		architecture_sets[profile] = [load(stem + "_base.png"), load(stem + "_normal.png"), load(stem + "_orm.png")]
	var maps: Array = architecture_sets[profile]
	mat.set_shader_parameter("architectural_profile", profile)
	mat.set_shader_parameter("architecture_base", maps[0])
	mat.set_shader_parameter("architecture_normal", maps[1])
	mat.set_shader_parameter("architecture_orm", maps[2])


func foliage_card_material(key: String, color: Color) -> String:
	if not materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = FoliageCard
		mat.set_shader_parameter("leaf_texture", Textures.leaf_cluster_texture())
		mat.set_shader_parameter("tint", color)
		mat.set_shader_parameter("alpha_cutoff", 0.38)
		materials[key] = mat
		foliage_materials.append(mat)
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


func masonry_shadow(at: Vector3, size: Vector3) -> void:
	shadow_boxes.append(Transform3D(Basis.from_scale(size), at))


func model_batch(asset: String, at: Vector3, basis: Basis = Basis.IDENTITY,
		distance: float = 0.0, shadows: bool = true) -> void:
	if not model_batches.has(asset):
		model_batches[asset] = {"forms": [], "distance": distance, "shadows": shadows}
	(model_batches[asset].forms as Array).append(Transform3D(basis, at))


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
	sign.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	if _no_sign_shadow(key):
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	section.add_child(instance)
	return instance


func _no_sign_shadow(key: String) -> bool:
	return NO_SHADOW_MATERIALS.has(key) or key.begins_with("Sign") \
		or key.begins_with("ExpansionPanel_") or key.begins_with("ShopBulb_") \
		or key.ends_with("Lightbox") or key.ends_with("ChannelLetters") or key in ["GlazedStorefront","RetailGlazing"]


func storefront_wash(parent: Node3D, at: Vector3, direction: Vector3, color: Color, reach: float) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.position = at
	light.basis = Basis.looking_at(direction.normalized(), Vector3.UP)
	light.light_color = color
	light.spot_range = reach
	light.spot_attenuation = 1.22
	light.spot_angle = 59.0
	light.spot_angle_attenuation = 0.67
	light.visible = false
	light.light_energy = 0.0
	_limit_light(light)
	parent.add_child(light)
	return light


func add_omni_light(at: Vector3, color: Color, energy: float, omni_range: float,
		target: Node3D = null) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = omni_range
	light.omni_attenuation = 1.25
	_limit_light(light)
	(target if target != null else section).add_child(light)
	return light


func build_sedan(at: Vector3, color: Color, yaw: float, moving: bool,
		_glass_key: String, _metal_key: String, _dark_key: String, _rubber_key: String,
		_hub_key: String, _head_key: String, _tail_key: String, _plate_key: String,
		style: SedanStyle = SedanStyle.AUTO) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var variant := int(style)
	if style == SedanStyle.AUTO:
		var color_and_position := hash(Vector4(color.r, color.g, color.b, at.x))
		variant = posmod(color_and_position, SEDAN_ASSETS.size())
	var body_node := DistrictModels.place(section, SEDAN_ASSETS[variant], Transform3D(frame, at))
	DistrictModels.finish_car(body_node, color)
	var sport := variant == SedanStyle.SPORT
	_place_car_wheels(at, frame, "sport_wheel" if sport else "car_wheel", Vector2(-1.36, 1.40),
		SEDAN_WHEEL_RADIUS, 0.805 if sport else 0.795, moving)


func build_van(at: Vector3, shell_key: String, _seams_key: String, _glass_key: String,
		_head_key: String, _tail_key: String, _plate_key: String, _rubber_key: String, _hub_key: String,
		yaw: float = 0.0, moving: bool = false, tint_override: Color = Color(0, 0, 0, 0)) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var van_color := tint_override
	if van_color.a <= 0.01:
		van_color = Color("#c8cdd2")
		if materials.has(shell_key) and materials[shell_key] is ShaderMaterial:
			var t: Variant = (materials[shell_key] as ShaderMaterial).get_shader_parameter("tint")
			if t is Color:
				van_color = t as Color
	var van_node := DistrictModels.place(section, "van_body", Transform3D(frame, at))
	DistrictModels.finish_car(van_node, van_color)
	_place_car_wheels(at, frame, "van_wheel", Vector2(-1.18, 1.24), VAN_WHEEL_RADIUS, 0.665, moving)


func _place_car_wheels(at: Vector3, frame: Basis, asset: String, axles: Vector2, radius: float,
		half_track: float, moving: bool) -> void:
	var wheel_basis := frame * Basis(Vector3.RIGHT, PI * 0.5)
	for side: float in [-1.0, 1.0]:
		for wx: float in [axles.x, axles.y]:
			var wheel := DistrictModels.place(section, asset,
				Transform3D(wheel_basis, at + frame * Vector3(wx, radius, side * half_track)))
			for mesh: MeshInstance3D in wheel.find_children("*", "MeshInstance3D", true, false):
				if not String(mesh.name).contains("Tyre"):
					mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mesh.visibility_range_end = 24.0
			if moving:
				wheel.name = "RollingWheel%d%d" % [int(wx > 0.0), int(side > 0.0)]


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


const RoadsidePlants = preload("res://street/roadside_plants.gd")

func planted_strip(area: Rect2, soil_y: float, height: float, untrimmed := false) -> void:
	if not area.has_area():
		return
	if not materials.has("RoadsideFoliage"):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://street/roadside_plants.gdshader")
		materials["RoadsideFoliage"] = mat
	var soil := ink("PlantingSoil",Color("#574939"),3,.47)
	var center := area.get_center()
	block(Vector3(center.x,soil_y-.03,center.y),Vector3(area.size.x,.06,area.size.y),soil)
	var along_x := area.size.x>area.size.y
	var length := maxf(area.size.x,area.size.y)
	var width := minf(area.size.x,area.size.y)
	var rotation := Basis.IDENTITY if along_x else Basis(Vector3.UP,PI*.5)
	var cols := maxi(1,roundi(length/.73))
	var rows := maxi(1,roundi(width/.72))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(area)
	for row in rows:
		for i in cols:
			var step := length/cols
			var point := Vector3(center.x,soil_y,center.y)+rotation*Vector3(
				step*(i+.5)-length*.5,0,width*((row+.5)/rows-.5))
			var style := rng.randi_range(0,2)
			var h := height*rng.randf_range(.78,1.18)
			if untrimmed:
				h *= rng.randf_range(.50,1.16)
			elif rows>1 and row==0:
				h *= .51
			if i%13 in [6,7] and row==0:
				style = 3
			var frame := rotation*Basis(Vector3.UP,PI*(i%2)+rng.randf_range(-.16,.16))
			var shape := Vector3(step/.76,h/.51,width/rows/.65)
			mesh_batch(RoadsidePlants.clump(style),"Thicket%d"%style,point,"RoadsideFoliage",frame.scaled_local(shape))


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


const Prints = preload("res://street/market_prints.gd")

func market_canvas(title: String, face: Vector3, size: Vector2, hours: Vector2,
		yaw: float = 0., stripe := Color.TRANSPARENT) -> void:
	var id := Prints.index_of(title)
	assert(id >= 0, "Missing printed shop name " + title)
	var awning := stripe.a>0.
	var key := ("Awning_" if awning else "SignPrint_")+title+("_Side" if yaw!=0. else "")
	if not materials.has(key):
		var cloth := ShaderMaterial.new()
		cloth.shader = preload("res://street/market_canvas.gdshader")
		cloth.set_shader_parameter("prints",MarketAtlas)
		cloth.set_shader_parameter("dirt",Textures.detail_for_finish(0))
		var row := 1./Prints.rows()
		cloth.set_shader_parameter("cell",Vector4(.5*(id%2)+.002,(floori(id*.5)+.024)*row,.496,.952*row))
		cloth.set_shader_parameter("seed",id+.371)
		cloth.set_shader_parameter("aspect",size.x/size.y)
		cloth.set_shader_parameter("awning",awning)
		cloth.set_shader_parameter("stripe",stripe)
		materials[key] = cloth
		if hours != Vector2.ZERO and not awning:
			register_storefront_sign(cloth,hours,.31 if id<2 else .56,0.,Color("#ffe5bf"))
	# The face stays nearly taut. The canopy folds over its projecting front tube.
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := 120 if awning else maxi(32,ceili(size.x*20.))
	var rows := 12 if awning else 6
	for j in rows+1:
		var v := float(j)/rows
		for i in columns+1:
			var u := float(i)/columns
			var x := (u-.5)*size.x
			var y := (.5-v)*size.y
			var z := sin(PI*v)*(.005*sin(x*12.+v*4.+id)+.003*sin(32.*x-4.*v))
			if awning:
				var t := minf(1.,v*1.2)
				var drop := maxf(0.,v*6.-5.)
				y = -.134*t-.030*sin(t*PI)-drop*(.116+.031*sin(PI*fposmod(u*15.,1.)))
				z = .711*t+.011*sin(x*19.+drop)
			mesh.set_uv(Vector2(u,v))
			mesh.add_vertex(Vector3(x,y,z))
			if i>0 and j>0:
				var a := (j-1)*(columns+1)+i-1
				for index in [a,a+1,a+columns+1,a+1,a+columns+2,a+columns+1]:
					mesh.add_index(index)
	mesh.generate_normals()
	mesh.generate_tangents()
	primitive(mesh.commit(),face,key,Vector3(0,yaw,0))


func register_storefront_sign(mat: ShaderMaterial, hours: Vector2, night_glow: float,
		day_glow: float = 0.0, fill_color: Color = Color.TRANSPARENT) -> void:
	mat.set_shader_parameter("glow", 0.0)
	storefront_signs[mat] = {
		"hours": hours, "day": day_glow, "night": night_glow if fill_color.a > 0.0 else night_glow * 0.42,
		"glow": 0.0, "night_amount": 0.0, "fill_color": fill_color,
		"labels": {} as Dictionary[Label3D, Color], "cutaway_materials": [] as Array[ShaderMaterial],
	}


func storefront_sign_material(key: String, base: String, hours: Vector2,
		brightness: float = 0.90, day_glow: float = 0.0, fill_color: Color = Color("#ffe4b9")) -> String:
	var mat := (materials[base] as ShaderMaterial).duplicate() as ShaderMaterial
	materials[key] = mat
	register_storefront_sign(mat, hours, brightness, day_glow, fill_color)
	return key


func lightbox_lettering(key: String, label: Label3D) -> void:
	storefront_signs[materials[key]].labels[label] = label.modulate


func update_storefront_signs(hour: float, night_amount: float) -> void:
	var time := fposmod(hour, 24.0)
	for mat in storefront_signs:
		var sign := storefront_signs[mat]
		var hours: Vector2 = sign.hours
		var is_open := time >= hours.x and time < hours.y
		if hours.y < hours.x:
			is_open = time >= hours.x or time < hours.y
		var glow := lerpf(sign.day, sign.night, night_amount) if is_open else 0.0
		var lit_night := night_amount if is_open else 0.0
		if glow == sign.glow and lit_night == sign.night_amount:
			continue
		sign.glow = glow
		sign.night_amount = lit_night
		var fill: Color = sign.fill_color
		fill.a *= lit_night
		mat.set_shader_parameter("glow", glow)
		mat.set_shader_parameter("sign_fill", fill)
		for local_material: ShaderMaterial in sign.cutaway_materials:
			local_material.set_shader_parameter("glow", glow)
			local_material.set_shader_parameter("sign_fill", fill)
		for label: Label3D in sign.labels:
			var ink_color: Color = sign.labels[label]
			var brightness := lerpf(0.86, 0.74, lit_night)
			label.modulate = Color(ink_color.r * brightness, ink_color.g * brightness, ink_color.b * brightness, ink_color.a)
			label.shaded = not (is_open and lit_night > 0.08)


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
	_limit_light(spot)
	section.add_child(spot)
	night_lamps.append({"light": spot, "energy": energy})


func _limit_light(light: Light3D) -> void:
	light.shadow_enabled = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 18.0
	light.distance_fade_length = 10.0


func set_night_lighting(amount: float) -> void:
	for mat: ShaderMaterial in foliage_materials:
		mat.set_shader_parameter("night_amount", amount)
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
		var level := lerpf(float(glow_entry.day), float(glow_entry.night), amount)
		var mat_obj: Variant = glow_entry.material
		if mat_obj is ShaderMaterial:
			var smat := mat_obj as ShaderMaterial
			if is_instance_valid(smat):
				smat.set_shader_parameter("glow", level)
		elif mat_obj is StandardMaterial3D:
			var std_mat := mat_obj as StandardMaterial3D
			if is_instance_valid(std_mat):
				std_mat.emission_enabled = level > 0.005
				std_mat.emission_energy_multiplier = level


func build_street_tree_pit(at: Vector2, pavement_y: float) -> void:
	const OUTER_SIZE := 1.28
	const BRICK_WIDTH := 0.13
	const BRICK_HEIGHT := 0.08
	const BRICK_RADIUS := 0.028
	const JOINT := 0.009
	var half_outer := OUTER_SIZE * 0.5
	var half_grate := half_outer - BRICK_WIDTH
	var brick_y := pavement_y + 0.032
	var bricks: Array[String] = [
		ink("TreePitClayBrick", Color("#909295"), 10, 0.22),
		ink("TreePitClayBrickLight", Color("#9b9da0"), 10, 0.21),
		ink("TreePitClayBrickDark", Color("#85878a"), 10, 0.22),
	]
	var brick_variant := absi(roundi(at.x * 10.0 + at.y * 7.0))
	var edge := half_outer - BRICK_WIDTH * 0.5
	var long_step := OUTER_SIZE / 6.0
	var short_step := half_grate * 2.0 / 5.0
	for side: float in [-1.0, 1.0]:
		var side_variant := brick_variant + int(side > 0.0)
		for i in range(6):
			var x := at.x - half_outer + (float(i) + 0.5) * long_step
			rounded_block(Vector3(x, brick_y, at.y + side * edge),
				Vector3(long_step - JOINT, BRICK_HEIGHT, BRICK_WIDTH - JOINT), BRICK_RADIUS, bricks[(side_variant + i) % 3])
		for i in range(5):
			var z := at.y - half_grate + (float(i) + 0.5) * short_step
			rounded_block(Vector3(at.x + side * edge, brick_y, z),
				Vector3(BRICK_WIDTH - JOINT, BRICK_HEIGHT, short_step - JOINT), BRICK_RADIUS, bricks[(side_variant + i * 2 + 1) % 3])

	var soil := ink("TreePitSoil", Color("#594838"), 3, 0.31)
	var grate := ink("TreePitGrate", Color("#505050"), 5, 0.16)
	var frame := ink("TreePitGrateFrame", Color("#3c3c3c"), 5, 0.18)
	var grate_bounds := Rect2(at - Vector2.ONE * half_grate, Vector2.ONE * half_grate * 2.0)
	span(grate_bounds.position.x, grate_bounds.end.x, pavement_y - 0.012, pavement_y + 0.003,
		grate_bounds.position.y, grate_bounds.end.y, soil)

	var root := at + Vector2(sin(_tree_lean_seed(at)) * 0.085, 0.0)
	var opening := Rect2(root - Vector2.ONE * 0.252, Vector2.ONE * 0.504)
	var grate_y := pavement_y + 0.027
	_tree_grate_frame(grate_bounds, grate_y, 0.026, frame)
	_tree_grate_frame(opening, grate_y, 0.021, frame)
	const RIB_WIDTH := 0.013
	const DIVISIONS := 17
	var bottom := grate_y - 0.010
	var top := grate_y + 0.010
	for i in range(1, DIVISIONS):
		var fraction := float(i) / DIVISIONS
		var x := lerpf(grate_bounds.position.x, grate_bounds.end.x, fraction)
		var z := lerpf(grate_bounds.position.y, grate_bounds.end.y, fraction)
		if x > opening.position.x and x < opening.end.x:
			span(x - RIB_WIDTH * 0.5, x + RIB_WIDTH * 0.5, bottom, top, grate_bounds.position.y, opening.position.y, grate)
			span(x - RIB_WIDTH * 0.5, x + RIB_WIDTH * 0.5, bottom, top, opening.end.y, grate_bounds.end.y, grate)
		else:
			span(x - RIB_WIDTH * 0.5, x + RIB_WIDTH * 0.5, bottom, top, grate_bounds.position.y, grate_bounds.end.y, grate)
		# Set the crossing ribs just below the first set to keep their top faces from overlapping.
		if z > opening.position.y and z < opening.end.y:
			span(grate_bounds.position.x, opening.position.x, bottom, top - 0.001, z - RIB_WIDTH * 0.5, z + RIB_WIDTH * 0.5, grate)
			span(opening.end.x, grate_bounds.end.x, bottom, top - 0.001, z - RIB_WIDTH * 0.5, z + RIB_WIDTH * 0.5, grate)
		else:
			span(grate_bounds.position.x, grate_bounds.end.x, bottom, top - 0.001, z - RIB_WIDTH * 0.5, z + RIB_WIDTH * 0.5, grate)


func _tree_grate_frame(bounds: Rect2, y: float, width: float, key: String) -> void:
	var center := bounds.get_center()
	for side: float in [-1.0, 1.0]:
		block(Vector3(center.x, y, center.y + side * (bounds.size.y - width) * 0.5),
			Vector3(bounds.size.x, 0.027, width), key)
		block(Vector3(center.x + side * (bounds.size.x - width) * 0.5, y, center.y),
			Vector3(width, 0.027, bounds.size.y - width * 2.0), key)


func _tree_lean_seed(at: Vector2) -> float:
	return fmod(absf(at.x * 0.37 + at.y * 0.23), TAU)


func build_organic_tree(at: Vector2, height: float, leaves: Array[String], foliage: Dictionary,
		trunk_key: String, rng: RandomNumberGenerator, base_y: float = 0.16,
		pit_ground_key: String = "", curb_key: String = "") -> void:
	if not pit_ground_key.is_empty():
		span(at.x - 0.62, at.x + 0.62, 0.149, 0.162, at.y - 0.62, at.y + 0.62, pit_ground_key)
		for side: float in [-1.0, 1.0]:
			block(Vector3(at.x + side * 0.62, 0.172, at.y), Vector3(0.05, 0.03, 1.28), curb_key)
			block(Vector3(at.x, 0.172, at.y + side * 0.62), Vector3(1.24, 0.03, 0.05), curb_key)
	var trunk_h := height * 0.68
	var lean_seed := _tree_lean_seed(at)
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


const MarketAtlas = preload("res://street/textures/signs/market_prints.png")

func _curb_material(original: StandardMaterial3D) -> Material:
	var key := original.resource_name
	if key not in ["PoleCement","PoleSteel","BinBlue","BinGrey","BinCharcoal","BinGreen"]:
		return null
	if not materials.has(key):
		var finish := ShaderMaterial.new()
		finish.shader = preload("res://street/curb_finish.gdshader")
		finish.set_shader_parameter("grit",Textures.detail_for_finish(0))
		finish.set_shader_parameter("color",original.albedo_color)
		finish.set_shader_parameter("pole",key=="PoleCement")
		finish.set_shader_parameter("steel",key=="PoleSteel")
		finish.set_shader_parameter("paper",MarketAtlas)
		finish.set_shader_parameter("print_origin",Vector2(.5,1.-1./Prints.rows()))
		materials[key] = finish
	return materials[key]


func _bin_stencil(at: Vector3, frame: Basis, category: int, size: float) -> void:
	var key := "SignWaste%d" % category
	if not materials.has(key):
		var ink_mat := ShaderMaterial.new()
		ink_mat.shader = preload("res://street/bin_stencil.gdshader")
		ink_mat.set_shader_parameter("grit",Textures.detail_for_finish(0))
		ink_mat.set_shader_parameter("atlas",MarketAtlas)
		ink_mat.set_shader_parameter("offset",Vector2(.5+category*224./MarketAtlas.get_width(),1.-1./Prints.rows()))
		materials[key] = ink_mat
	var print_face := QuadMesh.new()
	print_face.size = Vector2.ONE*size
	var decal := primitive(print_face,at,key)
	decal.basis = frame
	decal.visibility_range_end = 22.


func build_corner_trash_bin(at: Vector3, yaw: float, _blue_key: String, _green_key: String,
		_dark_key: String, _metal_key: String) -> void:
	var frame := Basis(Vector3.UP,yaw)
	model_batch("sorting_bin",at,frame,42.,true)
	for side in [-1.,1.]:
		_bin_stencil(at+frame*Vector3(.198*side,.402,.169),frame,2 if side<0 else 0,.228)
	var reach := absf(cos(yaw)) * 0.46 + absf(sin(yaw)) * 0.22
	var depth := absf(sin(yaw)) * 0.46 + absf(cos(yaw)) * 0.22
	solid(at.x - reach, at.x + reach, at.z - depth, at.z + depth)


func build_wheeled_trash_bin(at: Vector3, yaw: float, body_key: String, _lid_key: String,
		_dark_key: String, _metal_key: String, label_text: String = "其他垃圾") -> void:
	var frame := Basis(Vector3.UP, yaw)
	var model := "wheelie_green" if body_key.to_lower().contains("green") or label_text == "厨余垃圾" else "wheelie_black"
	model_batch(model,at,frame,42.,true)
	if not label_text.is_empty():
		var category := 2 if label_text=="可回收物" else (1 if label_text=="厨余垃圾" else 0)
		_bin_stencil(at+frame*Vector3(0,.547,.288),frame*Basis(Vector3.RIGHT,.0852),category,.315)
	var reach := absf(cos(yaw)) * 0.34 + absf(sin(yaw)) * 0.39
	var depth := absf(sin(yaw)) * 0.34 + absf(cos(yaw)) * 0.39
	solid(at.x - reach, at.x + reach, at.z - depth, at.z + depth)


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
