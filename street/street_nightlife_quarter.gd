@tool
extends "res://street/street_expansion_ground.gd"

const Models = preload("res://street/street_model_library.gd")
const SHOP_WIDTH := 10.0
const SHOP_DEPTH := 10.0
const SHOP_TINTS := [Color("#e9b37b"), Color("#ffae71"), Color("#efd59f"), Color("#ffd8a2"),
	Color("#f2acd6"), Color("#d9c4fa"), Color("#99e1d8")]

const BLADE_HEIGHT := [3.03, 3.12, 2.88, 2.79, 3.18, 3.75, 3.16]
const BLADE_TYPE_SIZE := [0.26, 0.30, 0.28, 0.21, 0.29, 0.36, 0.27]
const BLADE_INK := [Color("#ffe3ad"), Color("#ffc687"), Color("#183b2d"), Color("#fff0d6"),
	Color("#ffd5fc"), Color("#ffdda2"), Color("#b2faed")]
const BRUSH_FACE := preload("res://assets/MaShanZheng-Regular.ttf")

var paint: Dictionary
var shop_lamps: Dictionary[String, Light3D] = {}
var facade_washes: Dictionary[String, SpotLight3D] = {}
var shop_glow: Dictionary[String, Array] = {}
var shop_glass: Dictionary[String, ShaderMaterial] = {}
var shop_light_level: Dictionary[String, float] = {}
var upper_floors: Dictionary[MeshInstance3D, Rect2] = {}
var public_glow: Array[StandardMaterial3D] = []
var portal_canopies: Dictionary[Node3D, Array] = {}


func _ready() -> void:
	prepare_expansion()
	paint = {
		"stone": ink("StarlightPaver", Color("#a99d89"), 10, 0.19),
		"basalt": ink("StarlightBorder", Color("#625e59"), 10, 0.13),
		"brass": ink("StarlightBrass", Color("#b1945b"), 9, 0.17),
		"porcelain": ink("StarlightChannelLetters", Color("#f8d9a0"), 11, 0.07),
	}
	for key: String in [paint.stone, paint.basalt]:
		var mat := materials[key] as ShaderMaterial
		mat.set_shader_parameter("vertex_tone", true)
		mat.set_shader_parameter("weathered_paving", true)
	_roads()
	_walkway()
	_hotel()
	for i in range(Layout.NIGHTLIFE_STOREFRONTS.size()):
		_storefront(i)
	_outdoor_seating()


func set_night_lighting(amount: float) -> void:
	super.set_night_lighting(amount)
	shop_light_level.clear()
	for mat in public_glow:
		mat.emission_energy_multiplier = lerpf(0.12, 1.4, amount)


func update_storefront_signs(hour: float, night_amount: float) -> void:
	super.update_storefront_signs(hour, night_amount)
	for title in shop_lamps:
		var hours := Layout.shop_hours(title)
		var open := (hour >= hours.x or hour < hours.y) if hours.y < hours.x else (hour >= hours.x and hour < hours.y)
		var active := night_amount if open else 0.0
		if shop_light_level.get(title, -1.0) == active:
			continue
		shop_light_level[title] = active
		shop_lamps[title].visible = active > 0.01
		facade_washes[title].visible = active > 0.01
		facade_washes[title].light_energy = active * 1.82
		for mat: StandardMaterial3D in shop_glow[title]:
			var max_emission := 0.72 if mat.resource_name.begins_with("GlowIvory") else 1.18
			mat.emission_energy_multiplier = lerpf(0.08, max_emission, active)
		shop_glass[title].set_shader_parameter("interior_light", active)


func update_cutaway(eye: Vector3, target: Vector3) -> bool:
	var cutaway := super.update_cutaway(eye, target)
	var at := Vector2(target.x, target.z)
	for mesh in upper_floors:
		var in_shop: bool = upper_floors[mesh].grow(-0.10).has_point(at)
		if mesh.visible == in_shop:
			mesh.visible = not in_shop
		cutaway = cutaway or in_shop
	for portal in portal_canopies:
		var anchor := portal.position
		var past_portal := target.z < anchor.z - 0.65
		var cover := AABB(anchor + Vector3(-6.45, 4.10, -1.61), Vector3(12.9, 2.18, 3.22))
		var obscured := past_portal and cover.intersects_segment(eye, target) != null
		for part: MeshInstance3D in portal_canopies[portal]:
			if part.visible == obscured:
				part.visible = not obscured
		cutaway = cutaway or obscured
	return cutaway


func _roads() -> void:
	var east := Layout.SOUTH_EXPANSION
	east.position.x = Layout.BINJIANG_SOUTH_ROAD.position.x
	east.size.x = Layout.SOUTH_EXPANSION.end.x - east.position.x
	var branch_legacy := Rect2(Layout.JUNCTION_WEST - 3.8, Layout.WENMING_WALK_END,
		Layout.BRANCH_SOUTH_ROAD.size.x + 7.6, Layout.BRANCH_END_SOUTH - Layout.WENMING_WALK_END)
	var branch_paving: Array[Rect2] = subtract_rect(branch_legacy, Layout.BRANCH_SOUTH_ROAD)
	var branch_asphalt: Array[Rect2] = [branch_legacy.intersection(Layout.BRANCH_SOUTH_ROAD)]
	lay_ground("StarlightRoadGround", east, Layout.SOUTH_ROADS, branch_paving, branch_asphalt)
	begin_section(self, "BinjiangAndXinchengJunctions")
	slab(Rect2(Layout.BINJIANG_SOUTH_ROAD.position, Vector2(Layout.BINJIANG_SOUTH_ROAD.size.x,
		Layout.WENMING_WALK_END - Layout.WENMING_ROAD_SOUTH)), -0.09, 0.0, road.asphalt)
	var avenue := Layout.XINCHENG_AVENUE_Z
	for lane in [Layout.BINJIANG_SOUTH_ROAD, Layout.BRANCH_SOUTH_ROAD]:
		var range_x := Vector2(lane.position.x, lane.end.x)
		var start: float = Layout.WENMING_ROAD_SOUTH if lane == Layout.BINJIANG_SOUTH_ROAD else Layout.BRANCH_END_SOUTH
		for side in [-1.0, 1.0]:
			var edge := range_x.x if side < 0 else range_x.y
			curb_run(Vector2(start, avenue.x), edge, side, false, lane == Layout.BINJIANG_SOUTH_ROAD, true)
		center_line(Rect2(range_x.x, start + 4.0, lane.size.x, avenue.x - start - 8.0), false)
		crossing(range_x, avenue.x - 1.25, true, -1.0)
		# The west side of Binjiang is marked by the estate district.
		if lane == Layout.BINJIANG_SOUTH_ROAD:
			crossing(avenue,range_x.y+1.25,false,1.)
		else:
			crossing(avenue,range_x.x-1.25,false,-1.)
		junction_signals(Vector2(range_x.x - 0.7, avenue.x - 0.78), 1.0, 1.0, "新城大道")
	crossing(Layout.BINJIANG_SOUTH_ROAD_X, Layout.WENMING_ROAD_SOUTH + 1.15, true, 1.0)
	crossing(Vector2(Layout.WENMING_ROAD_NORTH, Layout.WENMING_ROAD_SOUTH), Layout.BINJIANG_SOUTH_ROAD_X.x - 1.4, false, -1.0)
	crossing(Vector2(Layout.WENMING_ROAD_NORTH, Layout.WENMING_ROAD_SOUTH), Layout.BINJIANG_SOUTH_ROAD_X.y + 1.4, false, 1.0)
	junction_signals(Vector2(Layout.BINJIANG_SOUTH_ROAD_X.y + 0.68, Layout.WENMING_ROAD_SOUTH + 0.7),
		-1.0, -1.0, "滨江南路")
	var south_crossing := Layout.NIGHTLIFE_AVENUE_CROSSING
	avenue_run(Vector2(Layout.BINJIANG_SOUTH_ROAD_X.y, south_crossing.x))
	avenue_run(Vector2(south_crossing.y, Layout.JUNCTION_WEST))
	_pedestrian_crossing(south_crossing, avenue)
	_pedestrian_crossing(Vector2(9.1, 12.9), Vector2(Layout.WENMING_ROAD_NORTH, Layout.WENMING_ROAD_SOUTH))
	finish_section()
	begin_section(self, "StarlightStreetTrees")
	street_trees([Vector2(-24.8, 66), Vector2(-24.8, 75), Vector2(-24.8, 98), Vector2(51, 67),
		Vector2(51, 98), Vector2(-17, 110.5), Vector2(-4, 110.5), Vector2(29, 110.5), Vector2(47, 110.5)], "Starlight")
	for i in range(4):
		var z := Layout.NIGHTLIFE_QUARTER.position.y + 9.0 + i * 12.3
		street_lamp(Vector2(-25.18, z), PI * 0.5, i == 0)
		street_lamp(Vector2(Layout.JUNCTION_WEST - 0.58, z), -PI * 0.5, i == 3)
	var verge := Rect2(east.position.x, Layout.XINCHENG_AVENUE_Z.y + 1.85, east.size.x, 2.05)
	planted_strip(verge,PAVEMENT+.041,.84)
	square_solid(verge)
	finish_section()


func _pedestrian_crossing(width: Vector2, length: Vector2) -> void:
	for i in range(floori((length.y - length.x - 0.5) / 0.62)):
		var at := Vector3((width.x + width.y) * 0.5, 0.021, length.x + 0.40 + i * 0.62)
		# Painted road markings, flush with the asphalt.
		block(at, Vector3(width.y - width.x, 0.010, 0.28), road.white)


func _walkway() -> void:
	var lane := Layout.NIGHTLIFE_WALK
	var south := Layout.NIGHTLIFE_SOUTH_PLAZA
	var square := Layout.NIGHTLIFE_SQUARE
	var north := Layout.NIGHTLIFE_NORTH_APPROACH
	begin_section(self, "StarlightWalk")
	for strip: Rect2 in subtract_all(lane, [square, south]):
		_paving(strip, Vector2(0.81, 0.59), paint.stone, true)
	for apron: Rect2 in subtract_all(north, [lane, square, south]):
		_paving(apron, Vector2(0.65, 0.48), paint.stone, true)
	_paving(square, Vector2(0.69, 0.61), paint.stone, true)
	_paving(south, Vector2(0.81, 0.59), paint.stone, true)
	for x in [lane.position.x + 0.52, lane.end.x - 0.76]:
		_paving(Rect2(x, lane.position.y + 0.6, 0.24, south.position.y - lane.position.y - 0.8),
			Vector2(0.24, 0.52), paint.basalt, false, 0.012)
	_paving(Rect2(south.position.x + 0.26, south.end.y - 0.66, south.size.x - 0.52, 0.35),
		Vector2(0.39, 0.35), paint.basalt, false, 0.011)
	for at: Vector2 in [Vector2(-1.8, 109.65), Vector2(23.35, 109.65)]:
		Models.place(section, "flowerbox", Transform3D(Basis.IDENTITY, world(at)))
		square_solid(center_rect(at, Vector2(1.56, 0.63)))
	for spot: Vector2 in [Vector2(4.22, 74.1), Vector2(16.57, 89.25),
			Vector2(6.78, 62.15), Vector2(15.22, 62.15)]:
		Models.place(section, "planter", Transform3D(Basis.IDENTITY.scaled(Vector3(1.45, 1.2, 1.45)), world(spot)))
		square_solid(center_rect(spot, Vector2(0.74, 0.74)))
	finish_section()
	_portal(Layout.NIGHTLIFE_SOUTH_GATE, "SouthPortal", 0.0)
	_portal(Layout.NIGHTLIFE_NORTH_GATE, "NorthPortal", PI)


func _paving(area: Rect2, pitch: Vector2, key: String, staggered: bool, raised: float = 0.0) -> void:
	var mesh := MeshKit.starlight_pavers(area.size, pitch, staggered)
	var surface := MeshInstance3D.new()
	surface.mesh = mesh
	surface.material_override = materials[key]
	surface.position = world(area.position, PAVEMENT + raised)
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	section.add_child(surface)


func _portal(at: Vector2, title: String, yaw: float) -> void:
	begin_section(self, title)
	section.position = world(at)
	section.rotation.y = yaw
	var asset := Models.place(section, "portal", Transform3D.IDENTITY)
	portal_canopies[section] = []
	for part: MeshInstance3D in asset.find_children("*", "MeshInstance3D", true, false):
		if String(part.name).begins_with("Canopy_") or String(part.name).begins_with("Letters_"):
			portal_canopies[section].append(part)
	public_glow.append_array(_configure_materials(asset, null))
	for x in [-Layout.NIGHTLIFE_GATE_PIER_X, Layout.NIGHTLIFE_GATE_PIER_X]:
		square_solid(center_rect(at + Vector2(x, 0), Vector2(1.43, 1.79)))
		_add_night_lamp(Vector3(x, 0.56, 0.52), Color("#f8c582"), 1.45, 3.2)
	var wash := storefront_wash(section, Vector3(0, 4.91, 1.68), Vector3(0, -1.0, 0.18), Color("#ffe0a1"), 7.6)
	night_lamps.append({"light": wash, "energy": 1.64})
	finish_section()


func _hotel() -> void:
	var bounds := Layout.NIGHTLIFE_HOTEL
	begin_section(self, "StarlightHotel")
	var front := world(Vector2(bounds.get_center().x, bounds.end.y))
	var fit := Basis.IDENTITY.scaled(Vector3(bounds.size.x / SHOP_WIDTH, 1, bounds.size.y / SHOP_DEPTH))
	var asset := Models.place(section, "hotel", Transform3D(fit, front))
	public_glow.append_array(_configure_materials(asset, null))
	for elevation: float in [3.53, 53.72]:
		metal_lettering("星光国际酒店", front + Vector3(0, elevation, 1.53 if elevation < 4 else 0.26),
			0.48 if elevation < 4 else 0.91, paint.porcelain)
	register_night_glow(paint.porcelain, 0.08, 1.2)
	_add_night_lamp(front + Vector3(0, 2.64, -0.71), Color("#ffd8a1"), 2.4, 8.0)
	square_solid(bounds)
	finish_section()


func _storefront(i: int) -> void:
	var profile: Array = Layout.NIGHTLIFE_STOREFRONTS[i]
	var title: String = profile[0]
	var bounds: Rect2 = profile[1]
	var door := Layout.nightlife_door(profile)
	var yaw := Layout.nightlife_yaw(profile)
	var fit := Basis(Vector3.UP, yaw).scaled_local(Vector3(bounds.size.y / SHOP_WIDTH, 1, bounds.size.x / SHOP_DEPTH))
	var frame := Transform3D(fit, world(door))
	begin_section(self, "ShopGround_%02d" % i)
	section.position = frame.origin
	section.rotation.y = yaw
	var sizing := Vector3(bounds.size.y / SHOP_WIDTH, 1, bounds.size.x / SHOP_DEPTH)
	var model := Models.place(section, profile[4], Transform3D(Basis.IDENTITY.scaled(sizing), Vector3.ZERO))
	var pane := ShaderMaterial.new()
	pane.shader = GLAZING
	pane.render_priority = 2
	pane.set_shader_parameter("interior_tint", SHOP_TINTS[i])
	pane.set_shader_parameter("clear_display", 1.0)
	shop_glass[title] = pane
	shop_glow[title] = _configure_materials(model, pane)
	for instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var kind := String(instance.name)
		if kind.begins_with("Upper_"):
			upper_floors[instance] = bounds
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif kind.begins_with("Interior_"):
			instance.visibility_range_end = 24.0
			instance.visibility_range_end_margin = 5.0
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The upper shell is opaque enough to use one inset volume for its shadow.
	# Keep the proxy with the upper meshes so the cutaway hides both together.
	var top := 3.88 + (float(profile[2]) - 1.0) * 2.53 + 0.54
	var shadow_mesh := BoxMesh.new()
	shadow_mesh.size = Vector3(bounds.size.y - 0.22, top - 3.89, bounds.size.x - 0.19)
	var shadow := MeshInstance3D.new()
	shadow.name = "UpperMasonryShadow"
	shadow.mesh = shadow_mesh
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shadow.position = Vector3(0, (top + 3.89) * 0.5, -bounds.size.x * 0.5)
	section.add_child(shadow)
	upper_floors[shadow] = bounds
	var blade_x := -float(profile[3]) * 4.64 * sizing.x
	var blade_z := 0.055
	var blade_h: float = BLADE_HEIGHT[i]
	var blade := Models.place(section, "blade_" + String(profile[4]),
		Transform3D(Basis.IDENTITY, Vector3(blade_x, blade_h, blade_z)))
	shop_glow[title].append_array(_configure_materials(blade, null))
	for side in [-1.0, 1.0]:
		var face: Font = BRUSH_FACE if i == 1 else Typeface.at_weight([720, 640, 640, 440, 850, 740, 900][i])
		var label := text_front(profile[5], Vector3(blade_x + side * 0.131, blade_h, blade_z + 0.90),
			BLADE_TYPE_SIZE[i], BLADE_INK[i], side * PI * 0.5, face)
		label.shaded = false
		label.outline_size = 0
	# Under-eave wall mount. Its complete bracket lives below the lowest fabric hem.
	var wall_x := float(profile[3]) * 4.38 * sizing.x
	var lamp_frame := Transform3D(Basis.IDENTITY, Vector3(wall_x, 2.41, -0.12))
	public_glow.append_array(_configure_materials(Models.place(section, "wall_lamp", lamp_frame), null))
	_add_night_lamp(Vector3(0, 2.42, -2.33 * sizing.z), SHOP_TINTS[i], 2.45, 8.0)
	shop_lamps[title] = night_lamps.back().light
	facade_washes[title] = storefront_wash(section, Vector3(0, 3.11, 1.52 * sizing.z), Vector3(0, -1.0, -0.16),
		SHOP_TINTS[i], 5.0)
	_shop_obstructions(frame, i)
	finish_section()


func _configure_materials(asset: Node3D, pane: ShaderMaterial) -> Array[StandardMaterial3D]:
	var glows: Array[StandardMaterial3D] = []
	var copies: Dictionary[Material, StandardMaterial3D] = {}
	for item: MeshInstance3D in asset.find_children("*", "MeshInstance3D", true, false):
		if String(item.name).begins_with("Letters_") or String(asset.name).begins_with("blade"):
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for index in item.mesh.get_surface_count():
			var mat := item.mesh.surface_get_material(index) as StandardMaterial3D
			if mat == null:
				continue
			if mat.resource_name.begins_with("DisplayGlass"):
				item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if pane != null:
					item.set_surface_override_material(index, pane)
			elif mat.resource_name.begins_with("Glow"):
				item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if not copies.has(mat):
					var copy := mat.duplicate() as StandardMaterial3D
					copy.emission_enabled = true
					copy.emission_energy_multiplier = 0.12
					copies[mat] = copy
					glows.append(copy)
				item.set_surface_override_material(index, copies[mat])
	return glows


func _shop_obstructions(frame: Transform3D, index: int) -> void:
	# Footprints share the model coordinates. Front sections leave the sliding doorway open.
	for area: Rect2 in [Rect2(-5.0, -10.0, 0.31, 9.86), Rect2(4.69, -10.0, 0.31, 9.86),
			Rect2(-5.0, -10.0, 10.0, 0.29), Rect2(-4.97, -0.57, 4.12, 0.61),
			Rect2(0.85, -0.57, 4.12, 0.61), Rect2(3.66, 0.43, 0.60, 0.56)]:
		_local_obstruction(frame, area)
	_local_obstruction(frame, Rect2(-4.33, -1.25, 0.65, 0.65))
	_local_obstruction(frame, Rect2(3.71, -7.3, 0.63, 0.73))
	match index:
		0, 3, 4:
			_local_obstruction(frame, Rect2(-4.59, -4.07, 3.64, 2.00))
			_local_obstruction(frame, Rect2(-3.85, -6.64, 2.06, 0.63))
			for z in [-2.6, -5.3]:
				_local_obstruction(frame, Rect2(2.20, z - 0.41, 1.37, 1.38))
		2:
			for z in [-2.5, -4.57, -6.8]:
				_local_obstruction(frame, Rect2(-3.99, z - 0.29, 2.03, 0.58))
			_local_obstruction(frame, Rect2(2.13, -3.60, 1.86, 0.83))
			_local_obstruction(frame, Rect2(0.96, -6.83, 3.64, 1.27))
		1:
			for x in [-2.81, 2.80]:
				for z in [-2.4, -4.88, -7.23]:
					_local_obstruction(frame, Rect2(x - 0.69, z - 0.41, 1.38, 1.39))
			_local_obstruction(frame, Rect2(-4.56, -9.05, 2.05, 0.64))
		_:
			_local_obstruction(frame, Rect2(-4.54, -4.51, 3.66, 1.29))
			for z in [-2.8, -5.3, -7.65]:
				_local_obstruction(frame, Rect2(2.19, z - 0.41, 1.38, 1.39))
			if index == 5:
				for x: float in [-3.57, 3.57]:
					_local_obstruction(frame, Rect2(x - 0.20, 0.72, 0.40, 0.42))
			if index == 6:
				for z in [-6.3, -8.4]:
					_local_obstruction(frame, Rect2(-3.27, z - 0.39, 0.96, 0.78))


func _local_obstruction(frame: Transform3D, area: Rect2) -> void:
	# The two axes are orthogonal in map space and rotate by exactly a quarter-turn.
	var start := frame * Vector3(area.position.x, 0, area.position.y)
	var end := frame * Vector3(area.end.x, 0, area.end.y)
	square_solid(Rect2(Vector2(start.x, start.z), Vector2(end.x - start.x, end.z - start.z)).abs())


func _outdoor_seating() -> void:
	begin_section(self, "StarlightTerracesAndParking")
	for index in [0, 1, 3]:
		var shop: Array = Layout.NIGHTLIFE_STOREFRONTS[index]
		var yaw := Layout.nightlife_yaw(shop)
		for offset: float in [-3.15, 3.15]:
			var spot := Layout.terrace_center(index,offset)
			if index == 1 and offset > 0:
				_terrace_fixture("grill", spot - Vector2(0.37, 0.0), yaw, Vector2(1.13, 1.62))
			else:
				_terrace_fixture("terrace", spot, yaw, Vector2(1.48, 1.61))
	for index in [4, 5, 6]:
		var shop: Array = Layout.NIGHTLIFE_STOREFRONTS[index]
		var at := Layout.nightlife_door(shop) + Vector2(float(shop[3]) * 1.2, -2.7)
		_terrace_fixture("planter", at, Layout.nightlife_yaw(shop), Vector2(0.57, 0.57))
	var convenience: Array = Layout.NIGHTLIFE_STOREFRONTS[2]
	var east := Layout.nightlife_door(convenience)
	for z in [-3.1, 3.1]:
		var at := east + Vector2(-0.82, z)
		_step_through_ebike(world(at), 0.0, Color("#647966"))
		square_solid(center_rect(at, Vector2(0.49, 1.55)))
	_terrace_fixture("bin", east + Vector2(-1.0, 4.42), 0, Vector2(0.51, 0.51))
	for i in range(3):
		parked_sedan(Vector2(-18.7 + i * 2.74, Layout.XINCHENG_AVENUE_Z.x - 2.74),
			Color("#d8d6cd") if i % 2 == 0 else Color("#4c5867"), PI * 0.5)
	finish_section()


func _terrace_fixture(kind: String, at: Vector2, yaw: float, footprint: Vector2) -> void:
	var frame := Basis(Vector3.UP, yaw)
	if kind in ["terrace", "planter"]:
		model_batch(kind, world(at), frame, 34.0, kind == "terrace")
	else:
		var asset := Models.place(section, kind, Transform3D(frame, world(at)))
		public_glow.append_array(_configure_materials(asset, null))
	var placement := Transform3D(frame, world(at))
	match kind:
		"terrace":
			for area: Rect2 in [Rect2(-0.68,-0.40,1.36,0.80),
					Rect2(-0.34,0.43,0.68,0.58), Rect2(-1.23,-0.34,0.60,0.60)]:
				_local_obstruction(placement, area)
		"grill":
			_local_obstruction(placement, Rect2(-0.85,-0.40,1.70,0.80))
		_:
			square_solid(center_rect(at, footprint))
