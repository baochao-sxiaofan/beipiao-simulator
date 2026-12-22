@tool
extends "res://street/street_scooter.gd"

const Layout = preload("res://street/street_layout.gd")
const PAVEMENT := Layout.EXPANSION_WALK_HEIGHT
const ASPHALT := Layout.EXPANSION_ROAD_HEIGHT
const GLAZING = preload("res://street/shop_glazing.gdshader")
const SIGNAL_COLORS := [Color("#c85043"), Color("#c5a04b"), Color("#74aa83")]

var road: Dictionary
var signal_lenses: Array[ShaderMaterial] = []
var last_signal := -1
var tree_random := RandomNumberGenerator.new()


func prepare_expansion() -> void:
	tree_random.seed = 20261201
	road = {
		"asphalt": ink("ExpansionAsphalt", Color("#616260"), 3, 0.25),
		"walk": ink("ExpansionPaving", Color("#a7a397"), 2, 0.22),
		"curb": ink("ExpansionGraniteCurb", Color("#a7a39b"), 10, 0.22),
		"white": ink("ExpansionWhitePaint", Color("#e0dacb"), 0, 0.14),
		"yellow": ink("ExpansionOchrePaint", Color("#bda268"), 0, 0.15),
		"iron": ink("ExpansionIron", Color("#393d3d"), 5, 0.20),
		"soil": ink("ExpansionSoil", Color("#63684e"), 3, 0.28),
		"grass": ink("ExpansionGrass", Color("#69755a"), 12, 0.25),
		"bark": ink("ExpansionBark", Color("#6d6153"), 16, 0.30),
		"blue": ink("ExpansionSignBlue", Color("#456277"), 5, 0.14),
		"glass": ink("ExpansionWindowGlass", Color("#596966"), 4, 0.14),
		"silver": ink("ExpansionAlloy", Color("#a09d92"), 9, 0.19),
		"rubber": ink("ExpansionRubber", Color("#363637"), 0, 0.23),
		"red": ink("ExpansionTailLamp", Color("#a14539"), 4, 0.18),
		"bulb": ink("ExpansionWarmLight", Color("#edce93"), 8, 0.09),
	}
	tones = {"hub": road.silver, "metal": road.silver, "rubber": road.rubber, "black": road.iron,
		"window": road.glass, "red": road.red, "paper": road.white}
	register_night_glow(road.bulb, 0.0, 1.65)
	var pane := ShaderMaterial.new()
	pane.shader = GLAZING
	pane.render_priority = 2
	materials["ExpansionDisplayGlazing"] = pane


func subtract_rect(area: Rect2, cut: Rect2) -> Array[Rect2]:
	var hit := area.intersection(cut)
	if not hit.has_area():
		return [area]
	var pieces: Array[Rect2] = []
	for piece: Rect2 in [
		Rect2(area.position, Vector2(area.size.x, hit.position.y - area.position.y)),
		Rect2(Vector2(area.position.x, hit.end.y), Vector2(area.size.x, area.end.y - hit.end.y)),
		Rect2(Vector2(area.position.x, hit.position.y), Vector2(hit.position.x - area.position.x, hit.size.y)),
		Rect2(Vector2(hit.end.x, hit.position.y), Vector2(area.end.x - hit.end.x, hit.size.y)),
	]:
		if piece.size.x > 0.002 and piece.size.y > 0.002:
			pieces.append(piece)
	return pieces


func subtract_all(area: Rect2, cuts: Array[Rect2]) -> Array[Rect2]:
	var pieces: Array[Rect2] = [area]
	for cut in cuts:
		var remaining: Array[Rect2] = []
		for piece in pieces:
			remaining.append_array(subtract_rect(piece, cut))
		pieces = remaining
	return pieces


func slab(area: Rect2, low: float, high: float, material: String) -> void:
	if area.size.x > 0.002 and area.size.y > 0.002:
		span(area.position.x, area.end.x, low, high, area.position.y, area.end.y, material)


func square_solid(area: Rect2) -> void:
	solid(area.position.x, area.end.x, area.position.y, area.end.y)


func center_rect(at: Vector2, size: Vector2) -> Rect2:
	return Rect2(at - size * 0.5, size)


func world(at: Vector2, y: float = PAVEMENT) -> Vector3:
	return Vector3(at.x, y, at.y)


func lay_ground(title: String, bounds: Rect2, roads: Array[Rect2], old_walks: Array[Rect2],
		old_lanes: Array[Rect2]) -> void:
	const CHUNK_LENGTH := 24.0
	for i in range(ceili(bounds.size.x / CHUNK_LENGTH)):
		var chunk_left := bounds.position.x + i * CHUNK_LENGTH
		var chunk := Rect2(Vector2(chunk_left, bounds.position.y),
			Vector2(minf(CHUNK_LENGTH, bounds.end.x - chunk_left), bounds.size.y))
		begin_section(self, "%s_%02d" % [title, i])
		for area in subtract_all(chunk, roads + old_walks):
			slab(area, -0.12, PAVEMENT, road.walk)
		for lane in roads:
			for area in subtract_all(chunk.intersection(lane), old_lanes):
				slab(area, -0.095, 0.0, road.asphalt)
		finish_section()


func curb_run(run: Vector2, edge: float, pavement_side: float, along_x: bool,
		round_start: bool = false, round_end: bool = false) -> void:
	var outer := edge + 0.20 * pavement_side
	emit_curb_run(run.x, run.y, minf(edge, outer), maxf(edge, outer),
		0.015, PAVEMENT + 0.01, -pavement_side, along_x, road.curb, round_start, round_end,
		run.x, run.y, road.yellow, road.iron)


func center_line(lane: Rect2, along_x: bool) -> void:
	var length := lane.size.x if along_x else lane.size.y
	for i in range(floori((length - 1.0) / 3.0)):
		var along := (lane.position.x if along_x else lane.position.y) + 1.5 + i * 3.0
		var center := lane.get_center()
		var at := Vector2(along, center.y) if along_x else Vector2(center.x, along)
		var extent := Vector3(1.65, 0.012, 0.095) if along_x else Vector3(0.095, 0.012, 1.65)
		block(world(at, 0.008), extent, road.yellow)


func crossing(across: Vector2, along: float, across_x: bool, inbound: float) -> void:
	for i in range(floori((across.y - across.x - 0.54) / 0.62)):
		var across_at := across.x + 0.54 + i * 0.62
		var at := Vector2(across_at, along) if across_x else Vector2(along, across_at)
		var extent := Vector3(0.31, 0.016, 1.95) if across_x else Vector3(1.95, 0.016, 0.31)
		block(world(at, 0.012), extent, road.white)
	var half_lane := (across.y - across.x) * 0.5 - 0.36
	var mark := (across.x + across.y) * 0.5 + (half_lane * 0.5) * inbound * (-1.0 if across_x else 1.0)
	var stop_at := along + inbound * 1.46
	var pos := Vector2(mark, stop_at) if across_x else Vector2(stop_at, mark)
	block(world(pos, 0.013), Vector3(half_lane, 0.018, 0.24) if across_x else Vector3(0.24, 0.018, half_lane), road.white)


func junction_signals(at: Vector2, x_direction: float, z_direction: float, title: String) -> void:
	var foot := world(at)
	tube(foot, foot + Vector3.UP * 4.3, 0.14, road.iron)
	block(foot + Vector3.UP * 0.13, Vector3(0.30, 0.26, 0.30), road.curb)
	square_solid(center_rect(at, Vector2(0.30, 0.30)))
	var sign_at := foot + Vector3(0.0, 3.10, 0.04)
	block(sign_at, Vector3(1.44, 0.30, 0.065), road.blue)
	text_front(title, sign_at + Vector3(0, 0, 0.038), 0.19, Color("#eee6d5"))
	var lens := CylinderMesh.new()
	lens.top_radius = 0.085
	lens.bottom_radius = 0.085
	lens.height = 0.035
	lens.radial_segments = 14
	var arm_ends := [foot + Vector3(x_direction * 1.8, 3.86, 0), foot + Vector3(0, 3.86, z_direction * 1.8)]
	for axis in range(2):
		var head: Vector3 = arm_ends[axis]
		var facing := Vector3(0, 0, -z_direction) if axis == 0 else Vector3(-x_direction, 0, 0)
		var frame := Basis(Vector3.UP, atan2(facing.x, facing.z))
		tube(foot + Vector3.UP * 4.25, head + Vector3.UP * 0.39, 0.065, road.iron)
		block(head, Vector3(0.29, 0.72, 0.18), road.iron, frame)
		for i in range(3):
			var key := ink("ExpansionSignal_%d_%d" % [axis, i], SIGNAL_COLORS[i], 8, 0.08)
			mesh_batch(lens, "SignalLens_%d_%d" % [axis, i],
				head + Vector3.UP * (0.22 - i * 0.22) + facing * 0.10, key, frame * Basis(Vector3.RIGHT, PI * 0.5))
			if signal_lenses.size() < 6:
				signal_lenses.append(materials[key])


func update_signals(phase: int) -> void:
	if phase == last_signal or signal_lenses.size() != 6:
		return
	last_signal = phase
	var lit_indices := [0, 0]
	if phase == Layout.SignalPhase.EAST_GREEN or phase == Layout.SignalPhase.EAST_AMBER:
		lit_indices[1] = 2 if phase == Layout.SignalPhase.EAST_GREEN else 1
	if phase == Layout.SignalPhase.NORTH_GREEN or phase == Layout.SignalPhase.NORTH_AMBER:
		lit_indices[0] = 2 if phase == Layout.SignalPhase.NORTH_GREEN else 1
	for axis in range(2):
		for i in range(3):
			var mat := signal_lenses[axis * 3 + i]
			var lit: bool = i == lit_indices[axis]
			mat.set_shader_parameter("tint", SIGNAL_COLORS[i] if lit else SIGNAL_COLORS[i].darkened(0.78))
			mat.set_shader_parameter("glow", 0.8 if lit else 0.0)


func street_trees(points: Array[Vector2], salt: String) -> void:
	var leaf_keys: Array[String] = [
		foliage_card_material(salt + "Leaf", Color("#566349")),
		foliage_card_material(salt + "LeafLight", Color("#697454")),
	]
	var foliage := {leaf_keys[0]: [], leaf_keys[1]: []}
	for at in points:
		build_street_tree_pit(at, PAVEMENT)
		build_organic_tree(at, tree_random.randf_range(3.6, 4.7), leaf_keys, foliage, road.bark, tree_random)
	var spray := build_leaf_spray_mesh()
	for key in leaf_keys:
		for pose: Transform3D in foliage[key]:
			mesh_batch(spray, key + "Crowns", pose.origin, key, pose.basis)


func street_lamp(at: Vector2, yaw: float, real_light: bool = false) -> void:
	var base := world(at)
	var top := base + Vector3.UP * 5.45
	var tip := top + Basis(Vector3.UP, yaw) * Vector3(0, 0.16, -1.12)
	tube(base, top, 0.11, road.iron)
	tube(top - Vector3.UP * 0.12, tip, 0.063, road.iron)
	rounded_block(tip, Vector3(0.26, 0.12, 0.42), 0.045, road.iron, Basis(Vector3.UP, yaw))
	block(tip - Vector3.UP * 0.06, Vector3(0.16, 0.033, 0.29), road.bulb, Basis(Vector3.UP, yaw))
	square_solid(center_rect(at, Vector2(0.22, 0.22)))
	if real_light:
		_add_night_spot(tip - Vector3.UP * 0.08, Basis(Vector3.RIGHT, -PI * 0.5), Color("#f2cb91"), 2.1, 12.0, 60.0)


func parked_sedan(at: Vector2, color: Color, yaw: float = 0.0) -> void:
	var position_3d := world(at)
	build_sedan(position_3d, color, yaw, false, road.glass, road.iron, road.iron,
		road.rubber, road.silver, road.white, road.red, road.blue)
	_parked_hitbox(Transform3D(Basis(Vector3.UP, yaw), position_3d), Vector2(2.16, 0.95))


func upper_cover(bounds: Rect2, first_floor_top: float, building_top: float) -> void:
	camera_covers[section] = AABB(world(bounds.position, first_floor_top),
		Vector3(bounds.size.x, building_top - first_floor_top, bounds.size.y))


func metal_lettering(value: String, at: Vector3, height: float, key: String, angle: float = 0.0) -> void:
	var letters := TextMesh.new()
	letters.text = value
	letters.font = Typeface.at_weight(750)
	letters.font_size = 64
	letters.pixel_size = height / 64.0
	letters.depth = 0.028
	primitive(letters, at, key, Vector3(0, angle, 0))


func textured_shop_sign(title: String, at: Vector3, height: float, yaw: float) -> void:
	var identity: String = Layout.SHOP_SCHEDULES[title].sign_id
	var key := ink("ExpansionPanel_" + identity, Color.WHITE, 11, 0.03)
	var material := materials[key] as ShaderMaterial
	material.set_shader_parameter("use_sign_texture", true)
	material.set_shader_parameter("sign_albedo_tex", Textures.sign_texture(identity))
	material.set_shader_parameter("use_sign_emission_mask", true)
	material.set_shader_parameter("sign_emission_tex", Textures.sign_emission_texture(identity))
	material.set_shader_parameter("patina_strength", 0.22)
	register_storefront_sign(material, Layout.shop_hours(title), 1.8, 0.0)
	var face := QuadMesh.new()
	face.size = Vector2(height * 4.8, height)
	primitive(face, at, key, Vector3(0, yaw, 0))


func avenue_run(run: Vector2) -> void:
	var z := Layout.XINCHENG_AVENUE_Z
	curb_run(run, z.x, -1.0, true, true, true)
	curb_run(run, z.y, 1.0, true)
	var island := Rect2(run.x + 3.15, (z.x + z.y) * 0.5 - 0.40, run.y - run.x - 6.3, 0.8)
	if island.has_area():
		slab(island, 0.0, 0.13, road.curb)
		var n := ceili(island.size.x/.97)
		var step := island.size.x/n
		for side in [-1.,1.]:
			for k in n:
				var x := island.position.x+(k+.5)*step
				var at := Vector3(x,.152,island.get_center().y+.347*side)
				rounded_block(at,Vector3(step-.009,.109,.106),.012,road.curb)
			rounded_block(Vector3(island.get_center().x+side*(island.size.x*.5-.051),.152,island.get_center().y),
				Vector3(.102,.109,.585),.008,road.curb)
		planted_strip(island.grow(-.107),.178,.48)
		square_solid(island)
	for i in range(floori((run.y - run.x - 4.0) / 3.6)):
		var at := run.x + 2.0 + i * 3.6
		for offset in [-2.4, 2.4]:
			block(Vector3(at, 0.01, (z.x + z.y) * 0.5 + offset), Vector3(1.55, 0.016, 0.084), road.white)
