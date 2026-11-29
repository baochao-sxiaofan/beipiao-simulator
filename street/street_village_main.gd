@tool
extends "res://street/street_village.gd"

const CARRIAGEWAY := Layout.VILLAGE_ROAD
const MARKET_LANE := Layout.VILLAGE_MARKET_LANE
const ROAD_Y := Layout.VILLAGE_ROAD_HEIGHT
const SHOULDER_Y := Layout.VILLAGE_SHOULDER_HEIGHT
const SHOULDER_LEFT := 87.48
const SHOULDER_RIGHT := 97.64
const WALK_END := Layout.SIDEWALK_BACK_EDGE
const SETBACKS := [Rect2(87.41, -12.80, 0.07, 5.85), Rect2(97.64, -32.83, 0.24, 6.46)]

enum Front {
	HOME, GROCERY, SNACK_SHOP, SALON, MASSAGE, INN, MINI_BOUTIQUE,
	GRAIN_OIL, VEG_WAREHOUSE, VEG_SHOP, FISH_SHOP, SHUTTER, CLOSED_SHUTTER, STAIR
}

const SIGN_HOURS_BY_FRONT := {
	Front.GROCERY: Vector2(8.0, 22.0),
	Front.SNACK_SHOP: Vector2(7.0, 23.0),
	Front.SALON: Vector2(10.0, 23.0),
	Front.MASSAGE: Vector2(14.0, 2.0),
	Front.INN: Vector2(0.0, 24.0),
	Front.MINI_BOUTIQUE: Vector2(9.0, 21.0),
	Front.GRAIN_OIL: Vector2(7.0, 20.0),
	Front.VEG_WAREHOUSE: Vector2(6.0, 21.0),
	Front.VEG_SHOP: Vector2(6.0, 20.0),
	Front.FISH_SHOP: Vector2(6.0, 20.0),
}

var shop_floors: Array[Rect2] = []


func _village_ground_height(at: Vector2) -> float:
	for threshold in shop_floors:
		if threshold.has_point(at):
			return 0.169
	if CARRIAGEWAY.has_point(at) or MARKET_LANE.has_point(at):
		return ROAD_Y
	if at.y >= CARRIAGEWAY.position.y and at.y < WALK_END and at.x >= SHOULDER_LEFT and at.x <= SHOULDER_RIGHT:
		return SHOULDER_Y
	for setback: Rect2 in SETBACKS:
		if setback.has_point(at):
			return SHOULDER_Y
	if at.x >= 90.8 and at.x <= 120.9 and at.y >= 15.80 and at.y <= 17.25:
		return 0.15
	return 0.0


func _village_main_street() -> void:
	_street_materials()
	begin_section(self, "Dongxiang")
	var district := section
	_village_roadbed(district)
	var west := PI * 0.5
	var east := -west
	# Width measures the frontage along the street. Depth measures back from its door.
	var addresses: Array[Array] = [
		# West side (south to north): staggered 1-4F heights & add-on shacks for authentic urban-village disorder
		[Vector2(87.48, -9.88), Vector2(5.80, 3.40), west, Front.GROCERY, Roof.TILES, 1, 2],
		[Layout.VILLAGE_SALON_FRONT, Vector2(3.80, 3.80), 0.0, Front.SALON, Roof.UPPER_ROOM, 3, 1],
		[Vector2(87.65, -23.30), Vector2(4.20, 3.60), west, Front.MASSAGE, Roof.CONCRETE, 4, 1],
		[Vector2(87.62, -27.70), Vector2(4.40, 3.60), west, Front.INN, Roof.CONCRETE, 5, 4],
		[Vector2(87.68, -31.95), Vector2(3.90, 3.55), west, Front.MINI_BOUTIQUE, Roof.LEAN_TO, 2, 1],
		[Vector2(87.60, -37.15), Vector2(6.20, 4.10), west, Front.GRAIN_OIL, Roof.TILES, 4, 3],
		[Vector2(87.78, -43.15), Vector2(5.50, 4.00), west, Front.STAIR, Roof.UPPER_ROOM, 0, 2],
		[Vector2(87.75, -49.00), Vector2(5.90, 4.80), west, Front.HOME, Roof.CONCRETE, 1, 4],
		# East side (south to north): staggered 1-4F heights
		[Vector2(97.64, -9.85), Vector2(5.80, 4.80), east, Front.SNACK_SHOP, Roof.CONCRETE, 3, 2],
		[Vector2(97.58, -16.80), Vector2(7.60, 5.40), east, Front.VEG_WAREHOUSE, Roof.UPPER_ROOM, 4, 2],
		[Vector2(97.50, -23.95), Vector2(5.50, 5.20), east, Front.STAIR, Roof.TILES, 1, 4],
		[Vector2(97.68, -29.85), Vector2(6.00, 5.30), east, Front.SHUTTER, Roof.CONCRETE, 5, 3],
		[Vector2(97.35, -36.15), Vector2(6.30, 5.30), east, Front.HOME, Roof.TILES, 0, 2],
		[Vector2(97.45, -42.65), Vector2(6.40, 5.50), east, Front.STAIR, Roof.UPPER_ROOM, 4, 3],
		[Vector2(97.30, -49.45), Vector2(6.90, 5.20), east, Front.HOME, Roof.LEAN_TO, 2, 1],
	]
	for i in range(addresses.size()):
		var address: Array = addresses[i]
		begin_section(district, "Frontage%02d" % (i + 1))
		section.position = Vector3(address[0].x, 0, address[0].y)
		section.rotation.y = address[2]
		_row_building(address[1], address[3], address[4], address[5], address[6], i)
		finish_section()
	_village_street_life_props(district)
	_bungalow_avenue_district(district)
	_west_lane_village_block(district)


func _street_materials() -> void:
	palette["village_asphalt"] = ink("VillageSharedAsphalt", Color("#726c63"), 3, 0.19)
	palette["road_repair"] = ink("VillageAsphaltRepair", Color("#625e56"), 3, 0.19)
	for road: String in [palette.village_asphalt, palette.road_repair]:
		materials[road].set_shader_parameter("patina_strength", 0.30)
	palette["margin"] = ink("OldUnevenConcreteShoulder", Color("#a39a8b"), 5, 0.27)
	palette["cream_tiles"] = ink("VillageCeramicFacing", Color("#b4a394"), 1, 0.24)
	palette["cinderblock"] = ink("VillageCinderBlock2F", Color("#989b96"), 15, 0.30)
	palette["sky_plaster"] = ink("VillageSkyBluePlaster", Color("#7293b3"), 0, 0.28)
	palette["sign"] = ink("VillageFadedShopSign", Color("#855d51"), 11, 0.29)
	palette["sign_red"] = ink("VillageSignRed", Color("#98453d"), 11, 0.26)
	palette["sign_green"] = ink("VillageSignGreen", Color("#476956"), 11, 0.26)
	palette["sign_amber"] = ink("VillageSignAmber", Color("#a97d42"), 11, 0.24)
	palette["maroon"] = ink("FadedRedSteel", Color("#80544b"), 5, 0.26)
	palette["pink"] = ink("SalonDustRoseTube", Color("#ee669e"), 5, 0.12)
	palette["purple_glow"] = ink("RoomPurpleNeonTube", Color("#be68f2"), 5, 0.12)
	palette["massage_glow"] = ink("MassageWarmRoseGlow", Color("#d08b6f"), 5, 0.14)
	palette["inn_glow"] = ink("InnSignRedGlow", Color("#c95a4b"), 5, 0.14)
	palette["warm_lamp"] = ink("GrillWarmLamp", Color("#ffcf62"), 5, 0.11)
	palette["sodium_lamp"] = ink("OldSodiumStreetBulb", Color("#ffc84a"), 5, 0.08)
	register_night_glow(palette.pink, 0.12, 0.72)
	register_night_glow(palette.purple_glow, 0.12, 0.72)
	register_night_glow(palette.massage_glow, 0.04, 0.52)
	register_night_glow(palette.inn_glow, 0.0, 0.52)
	register_night_glow(palette.warm_lamp, 0.0, 1.05)
	register_night_glow(palette.sodium_lamp, 0.0, 1.35)
	palette["enamel_green"] = ink("OldLampEnamelGreen", Color("#445d4a"), 9, 0.26)
	materials[palette.enamel_green].set_shader_parameter("rust", 0.32)
	palette["wheelie_green"] = ink("VillageWheelieGreen", Color("#2a7e49"), 5, 0.15)
	palette["wheelie_black"] = ink("VillageWheelieBlack", Color("#2a2d2f"), 5, 0.18)
	palette["cardboard_sheet"] = ink("FlattenedCardboard", Color("#ad875b"), 11, 0.26)
	palette["newsprint_sheet"] = ink("DiscardedNewsprint", Color("#cfc8b6"), 6, 0.24)
	palette["sunroom_frame"] = ink("SunroomSilverFrame", Color("#b4bdc5"), 9, 0.12)
	palette["sunroom_warm"] = ink("SunroomWarmGlow", Color("#d7b173"), 8, 0.12)
	register_night_glow(palette.sunroom_warm, 0.0, 0.42)
	palette["sign_ink_lit"] = ink("VillageSignLitInk", Color("#f2e6ce"), 8, 0.08)
	palette["snack_gold"] = ink("FriedSnackGold", Color("#9b7045"), 5, 0.24)
	palette["oil_amber"] = ink("CookingOilAmber", Color("#ba8c3a"), 8, 0.16)
	palette["sack_cream"] = ink("WovenRiceSack", Color("#cabda3"), 6, 0.28)
	palette["foam_white"] = ink("ColdChainFoamBox", Color("#cfc9bc"), 0, 0.22)
	palette["veg_green"] = ink("CrateLeafyVeg", Color("#5c7448"), 12, 0.24)
	palette["veg_red"] = ink("CrateTomatoVeg", Color("#9a4a3f"), 5, 0.22)
	palette["veg_yellow"] = ink("ProduceYellowVeg", Color("#b08a48"), 6, 0.22)
	palette["veg_white"] = ink("ProduceRadishWhite", Color("#c6bfb0"), 6, 0.20)
	palette["tank_tile"] = ink("FishTankBlueTile", Color("#55788a"), 1, 0.20)
	palette["tank_water"] = ink("FishTankWater", Color("#446e7d"), 8, 0.12)
	palette["fish_silver"] = ink("LiveFishSilver", Color("#b6c0c4"), 9, 0.16)
	palette["plastic"] = ink("DustyCratePlastic", Color("#784f46"), 5, 0.22)
	palette["black_bag"] = ink("JumboGlossBlackBag", Color("#2a2c2e"), 5, 0.18)
	palette["black_bag_alt"] = ink("JumboMatteBlackBag", Color("#343638"), 6, 0.24)
	palette["wire_black"] = ink("TangledBlackCable", Color("#262729"), 5, 0.15)
	palette["ad_yellow"] = ink("FlyerYellow", Color("#cdb87d"), 11, 0.22)
	palette["ad_pink"] = ink("FlyerPink", Color("#c69d9e"), 11, 0.22)
	palette["ad_blue"] = ink("FlyerBlue", Color("#95b0bc"), 11, 0.22)
	palette["cloth_rose"] = ink("MiniShopDressRose", Color("#a96b75"), 6, 0.24)
	palette["cloth_ochre"] = ink("MiniShopTopOchre", Color("#b89a64"), 6, 0.24)
	palette["cloth_teal"] = ink("MiniShopSkirtTeal", Color("#5c7e82"), 6, 0.24)


func _village_roadbed(parent: Node3D) -> void:
	var left := CARRIAGEWAY.position.x
	var right := CARRIAGEWAY.end.x
	var north := CARRIAGEWAY.position.y
	var west_runs: Array[Vector2] = [Vector2(north, MARKET_LANE.position.y), Vector2(MARKET_LANE.end.y, WALK_END)]
	# Split long Dongxiang carriageway and shoulders into 3 Z-chunks so GLES3 renders every village streetlamp cleanly at night
	var z_bands: Array[Vector2] = [Vector2(north, -38.0), Vector2(-38.0, -19.0), Vector2(-19.0, 0.0)]
	for bi in range(z_bands.size()):
		begin_section(parent, "DongxiangRoadChunk_%d" % bi)
		var zb := z_bands[bi]
		span(left, right, 0.009, ROAD_Y, zb.x, zb.y, palette.village_asphalt)
		var band_end := zb.y if bi < z_bands.size() - 1 else WALK_END
		for run: Vector2 in west_runs:
			var r0 := maxf(run.x, zb.x)
			var r1 := minf(run.y, band_end)
			if r1 - r0 > 0.02:
				_village_shoulder(SHOULDER_LEFT, left, left, Vector2(r0, r1), -1.0)
		if band_end - zb.x > 0.02:
			_village_shoulder(right, SHOULDER_RIGHT, right, Vector2(zb.x, band_end), 1.0)
		finish_section()
	begin_section(parent, "ContinuousRoadbed")
	span(MARKET_LANE.position.x, left, 0.062, ROAD_Y, MARKET_LANE.position.y,
		MARKET_LANE.end.y, palette.margin)
	for setback: Rect2 in SETBACKS:
		span(setback.position.x, setback.end.x, 0.062, SHOULDER_Y, setback.position.y, setback.end.y, palette.margin)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77942
	for i in range(30):
		var width := rng.randf_range(0.23, 1.35)
		var length := rng.randf_range(0.39, 2.30)
		var center := Vector2(rng.randf_range(left + width * 0.68, right - width * 0.68),
			rng.randf_range(north + 1.3, -0.6 - length * 0.5))
		_road_patch(center, Vector2(width, length), rng)
	for z: float in [-5.21, -18.11, -31.27, -40.85]:
		_manhole(Vector3(92.12 + sin(z) * 0.87, ROAD_Y + 0.004, z))
	finish_section()


func _village_shoulder(left: float, right: float, kerb: float, run: Vector2, side: float) -> void:
	span(left, right, 0.062, SHOULDER_Y, run.x, run.y, palette.margin)
	# Segmented beveled village granite curbstones + weathered mortar & concrete gutter
	var k_min := minf(kerb, kerb + side * 0.21)
	var k_max := maxf(kerb, kerb + side * 0.21)
	emit_curb_run(run.x, run.y, k_min, k_max, ROAD_Y - 0.02, SHOULDER_Y + 0.028,
		-side, false, palette.curb, false, true, run.x, run.y,
		palette.yellow if run.y > -2.0 else "", palette.black)
	var cursor := run.y
	var i := 0
	while cursor > run.x + 0.014:
		var next := maxf(run.x, cursor - 0.54 - sin(i * 2.34) * 0.10)
		var center := (cursor + next) * 0.5
		if i % 5 == 3:
			block(Vector3((left + right) * 0.5, SHOULDER_Y + 0.001, center + 0.11),
				Vector3(right - left - 0.22, 0.004, 0.013), palette.patched)
		if i % 11 == 5:
			_gutter_grate(Vector3(kerb - side * 0.113, ROAD_Y + 0.008, center))
		i += 1
		cursor = next


func _road_patch(center: Vector2, size: Vector2, rng: RandomNumberGenerator) -> void:
	var patch := SurfaceTool.new()
	patch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge: Array[Vector3] = []
	for i in range(8):
		var angle := float(i) / 8.0 * TAU
		var point := center + Vector2(cos(angle), sin(angle)) * size * rng.randf_range(0.35, 0.54)
		edge.append(Vector3(point.x, ROAD_Y + 0.002, point.y))
	for i in range(edge.size()):
		_panel_triangle(patch, Vector3(center.x, ROAD_Y + 0.002, center.y), edge[i], edge[(i + 1) % edge.size()])
	patch.generate_normals()
	primitive(patch.commit(), Vector3.ZERO, palette.road_repair)


func _gutter_grate(at: Vector3) -> void:
	block(at, Vector3(0.23, 0.014, 0.46), palette.black)
	for i in range(7):
		block(at + Vector3(0, 0.009, -0.183 + i * 0.061), Vector3(0.201, 0.01, 0.018), palette.steel)


func _manhole(at: Vector3) -> void:
	tube(at - Vector3.UP * 0.008, at + Vector3.UP * 0.010, 0.66, palette.patched)
	tube(at, at + Vector3.UP * 0.011, 0.606, palette.rust)
	for i in range(6):
		block(at + Vector3((i - 2.5) * 0.072, 0.013, 0),
			Vector3(0.018, 0.008, 0.43 - absf(i - 2.5) * 0.043), palette.steel)


func _row_building(size: Vector2, use: Front, roof: Roof, wall_style: int, floors: int, index: int,
		custom_title: String = "", add_side_box: bool = false, is_dongxiang: bool = true) -> void:
	var walls: Array[String] = [
		palette.plaster, palette.old_red, palette.mortar, palette.cream_tiles,
		palette.cinderblock, palette.sky_plaster
	]
	var wall: String = walls[clampi(wall_style, 0, walls.size() - 1)]
	var half_width := size.x * 0.5
	var depth := size.y
	# Keep single-story eaves tall enough (>= 2.94m) so pitched tile/tin overhangs never clip shop signs.
	var upper_y := (2.94 + 0.08 * ((index * 3 + int(use)) % 3)) if floors == 1 else (
		2.48 + 0.14 * ((index * 3 + int(use)) % 4) + (0.16 if use == Front.VEG_WAREHOUSE else 0.0))
	var sign_eave := 2.56 if floors == 1 else upper_y
	var base := Rect2(-half_width, -depth, size.x, depth)
	var roof_rect := base
	var roof_y := upper_y
	var open := use in [
		Front.GROCERY, Front.SNACK_SHOP, Front.SALON, Front.MASSAGE, Front.INN,
		Front.MINI_BOUTIQUE, Front.GRAIN_OIL, Front.VEG_WAREHOUSE, Front.VEG_SHOP,
		Front.FISH_SHOP, Front.STAIR
	]
	if open:
		var opening_width := _opening_width(use, size.x)
		var opening_x := (-0.28 if index % 2 == 0 else 0.24) if use == Front.STAIR else (-0.42 if use == Front.INN else 0.0)
		var left := opening_x - opening_width * 0.5
		var right := opening_x + opening_width * 0.5
		var recess := minf(depth - 0.55, 2.75 if use == Front.VEG_WAREHOUSE else 2.40)
		span(-half_width, half_width, ROAD_Y, upper_y, -depth, -recess, wall)
		span(-half_width, left, ROAD_Y, upper_y, -recess, 0.0, wall)
		span(right, half_width, ROAD_Y, upper_y, -recess, 0.0, wall)
		span(left, right, 2.24, upper_y, -recess, 0.0, wall)
		span(left, right, ROAD_Y, 0.157, -recess, 0.25, palette.curb)
		if use != Front.STAIR:
			_shopfront_threshold(left, right, index + int(use))
		span(left + 0.035, right - 0.035, 0.157, 0.171, -recess, -0.02, palette.paving)
		# Interior ceramic wall wainscoting & galvanized coiled-shutter hood above doorway
		var interior_dado := ink("VillageShopDado", Color("#b8b3a6"), 1, 0.18)
		span(left + 0.02, right - 0.02, 0.17, 1.18, -recess, -recess + 0.045, interior_dado)
		if use != Front.STAIR:
			block(Vector3(opening_x, 2.24, 0.055), Vector3(opening_width + 0.14, 0.17, 0.14), palette.steel)
		for jamb_x: float in [left, right]:
			span(jamb_x - 0.06, jamb_x + 0.06, 0.16, 2.26, -0.03, 0.045, palette.patched)
		shop_floors.append(_world_rect(Rect2(left, -recess, opening_width, recess + 0.25)))
		_world_footprint(Rect2(-half_width, -depth, size.x, depth - recess))
		_world_footprint(Rect2(-half_width, -recess, left + half_width, recess))
		_world_footprint(Rect2(right, -recess, half_width - right, recess))
		_open_front(use, opening_x, opening_width, sign_eave, half_width, custom_title, add_side_box, is_dongxiang, index)
	else:
		span(-half_width, half_width, ROAD_Y, upper_y, -depth, 0.0, wall)
		_world_footprint(base)
		if use == Front.HOME:
			_home_door(Vector3(-half_width + 0.94, 1.19, 0.046), 1.0, index)
			var window := Vector3(half_width - 1.21, 1.56, 0.065) if index != 7 and index != 44 else Vector3(-half_width + 2.30, 1.62, 0.065)
			var win_w := 1.48 if index != 7 and index != 44 else 1.05
			_window(window, Vector2(win_w, 1.00), 1.0, false)
			_burglar_bars(window + Vector3.BACK * 0.104, win_w + 0.06, 1.08)
			span(-half_width, half_width, 0.082, 0.24 + 0.05 * (index % 3), -0.025, 0.022, palette.patched)
		elif use == Front.CLOSED_SHUTTER:
			var shutter_w := minf(3.05, size.x - 0.80)
			_roller_door(Vector3(0.0, 1.15, 0.049), shutter_w, 2.08)
			# Overhead steel shutter box housing & bottom lock latch
			block(Vector3(0.0, 2.27, 0.092), Vector3(shutter_w + 0.14, 0.20, 0.16), palette.steel)
			block(Vector3(0.0, 0.18, 0.095), Vector3(0.18, 0.055, 0.045), palette.rust)
			block(Vector3(0.0, 0.15, 0.115), Vector3(0.055, 0.075, 0.036), palette.black)
			span(-half_width, half_width, 0.082, 0.24, -0.025, 0.022, palette.patched)
		else:
			_roller_door(Vector3(-0.22, 1.16, 0.049), minf(3.2, size.x - 0.78), 2.04)
			var repair_title: String = ["永兴修车", "双喜水电", "顺达五金"][index % 3]
			_front_sign(repair_title, Vector3(-0.22, upper_y - 0.20, 0.092), 2.62, palette.blue, Vector2(8.0, 20.0), index % 3)
	var max_front_overhang := 0.0
	for level in range(1, floors):
		var floor_h := 2.26 + 0.14 * ((index + level * 2) % 4)
		var has_sunroom := level == 1 and (index in [3, 11, 23] or use == Front.SNACK_SHOP or use == Front.VEG_WAREHOUSE)
		var front_delta := 0.0
		if not (index in [7, 12, 44]):
			front_delta = ([0.06, -0.18, 0.04] if has_sunroom else [0.24, -0.18, 0.06])[(index + level) % 3]
		max_front_overhang = maxf(max_front_overhang, front_delta)
		var tier_left := -half_width + 0.06 + 0.08 * (index % 3)
		var tier_right := half_width - 0.12 - (0.08 * ((index + 1) % 3) if index != 8 else 0.0)
		var tier_back := -depth + 0.14
		var tier_front := front_delta
		var tier := Rect2(tier_left, tier_back, tier_right - tier_left, tier_front - tier_back)
		roof_rect = tier
		var tier_wall := wall
		if wall_style == 3:
			tier_wall = palette.cinderblock if level == 1 else palette.old_red
		elif wall_style == 4 and level >= 2:
			tier_wall = palette.plaster if level == 2 else palette.old_red
		elif level >= 2 and wall_style != 5:
			tier_wall = palette.old_red if (index + level) % 2 == 0 else palette.plaster
		span(tier.position.x, tier.end.x, roof_y, roof_y + floor_h, tier.position.y, tier.end.y, tier_wall)
		span(-half_width - 0.05, half_width + 0.045, roof_y - 0.06, roof_y + 0.10, -depth - 0.06, maxf(0.19, tier_front + 0.04), palette.patched)
		if front_delta > 0.16:
			# Underside steel I-beam brackets supporting projecting cantilever upper floor ("挑楼").
			for bx: float in [tier_left + 0.45, tier_right - 0.45]:
				bar(Vector3(bx, roof_y - 0.36, 0.0), Vector3(bx, roof_y - 0.04, tier_front - 0.04), 0.055, palette.rust)
		var win_layout := (index + level) % 3
		if win_layout == 0:
			var main_win := Vector3(-size.x * 0.17, roof_y + floor_h * 0.53, tier.end.y + 0.046)
			var main_w := minf(size.x * 0.36, 1.48)
			_window(main_win, Vector2(main_w, 1.10), 1.0, false)
			_burglar_bars(main_win + Vector3.BACK * 0.105, main_w, 1.18)
			var small_win := Vector3(size.x * 0.27, roof_y + floor_h * 0.60, tier.end.y + 0.046)
			_window(small_win, Vector2(0.76, 0.72), 1.0, false)
		elif win_layout == 1:
			var left_w := minf(size.x * 0.30, 1.24)
			var right_w := minf(size.x * 0.24, 0.96)
			var lw := Vector3(-size.x * 0.23, roof_y + floor_h * 0.55, tier.end.y + 0.046)
			var rw := Vector3(size.x * 0.24, roof_y + floor_h * 0.51, tier.end.y + 0.046)
			_window(lw, Vector2(left_w, 1.02), 1.0, false)
			_burglar_bars(lw + Vector3.BACK * 0.105, left_w, 1.12)
			_window(rw, Vector2(right_w, 0.92), 1.0, index % 4 == 2)
		else:
			var bays := 3 if size.x >= 5.2 else 2
			var win_w := minf(1.12, (size.x - 0.85) / float(bays))
			for wi in range(bays):
				var wx := lerpf(-size.x * 0.30, size.x * 0.30, float(wi) / float(maxi(1, bays - 1)))
				var wpos := Vector3(wx, roof_y + floor_h * 0.55, tier.end.y + 0.046)
				_window(wpos, Vector2(win_w, 1.06), 1.0, false)
				if wi % 2 == 0:
					_burglar_bars(wpos + Vector3.BACK * 0.105, win_w, 1.14)
		var sun_z1 := tier.end.y + 0.26
		if has_sunroom:
			# Enclosed 2F aluminum-framed glass balcony corridor projecting over street shops (Field Photo 5)
			var sun_z0 := tier.end.y - 0.02
			span(-half_width + 0.14, half_width - 0.14, roof_y, roof_y + 0.92, sun_z0, sun_z1, tier_wall)
			span(-half_width + 0.12, half_width - 0.12, roof_y + floor_h - 0.20, roof_y + floor_h, sun_z0 - 0.04, sun_z1 + 0.08, palette.steel)
			var bay_bars := maxi(4, int((size.x - 0.4) / 0.85))
			for bi in range(bay_bars):
				var bx0 := lerpf(-half_width + 0.16, half_width - 0.16, float(bi) / float(bay_bars))
				var bx1 := lerpf(-half_width + 0.16, half_width - 0.16, float(bi + 1) / float(bay_bars))
				var bay_mat: String = palette.sunroom_warm if ((index + bi) % 3 == 0) else palette.glass
				span(bx0 + 0.024, bx1 - 0.024, roof_y + 0.92, roof_y + floor_h - 0.20, sun_z0 + 0.14, sun_z1 - 0.015, bay_mat)
			for bi in range(bay_bars + 1):
				var bx := lerpf(-half_width + 0.16, half_width - 0.16, float(bi) / float(bay_bars))
				block(Vector3(bx, roof_y + 1.56, sun_z1 - 0.005), Vector3(0.056, floor_h - 1.10, 0.068), palette.sunroom_frame)
			block(Vector3(0.0, roof_y + 1.62, sun_z1 - 0.005), Vector3(size.x - 0.30, 0.048, 0.064), palette.sunroom_frame)
		if level == 1 or use == Front.INN:
			var ac_z := (sun_z1 + 0.15) if has_sunroom else (tier.end.y + 0.23)
			var ac_x := (0.55 if index % 2 == 0 else -0.62) + sin(index + level) * 0.25
			_air_conditioner(Vector3(ac_x, roof_y + 0.56 + 0.22 * (index % 2), ac_z))
			if index % 3 == 0 and size.x > 4.8:
				_air_conditioner(Vector3(-ac_x * 0.95, roof_y + 0.84, ac_z))
		roof_y += floor_h
	var wall_top := roof_y
	match roof:
		Roof.TILES:
			_roof(roof_rect, roof_y, 0.24 + 0.05 * (index % 3), palette.old_tile if index % 2 == 0 else palette.tile, wall, true)
			wall_top = roof_y - 0.06
			roof_y += roof_rect.size.y * 0.15 + 0.18
		Roof.LEAN_TO:
			roof_y = _lean_to(roof_rect, roof_y, palette.yard_blue if index % 2 == 1 else palette.sheet, wall)
			wall_top = roof_y - 0.14
		Roof.UPPER_ROOM:
			# Offset self-built rooftop corrugated add-on shack leaving a cramped terrace beside it.
			_flat_roof(roof_rect, roof_y)
			var shack_w := clampf(roof_rect.size.x * 0.64, 2.20, 4.40)
			var shack_d := clampf(roof_rect.size.y * 0.72, 2.20, 3.80)
			var align_left := index % 2 == 0
			var sx0 := roof_rect.position.x + 0.22 if align_left else roof_rect.end.x - shack_w - 0.22
			var sz0 := roof_rect.position.y + 0.22
			var shack := Rect2(sx0, sz0, shack_w, shack_d)
			var shack_h := 1.95 + 0.18 * (index % 3)
			var shack_mat: String = palette.cinderblock if index % 3 != 1 else palette.yard_blue
			span(shack.position.x, shack.end.x, roof_y + 0.08, roof_y + shack_h, shack.position.y, shack.end.y, shack_mat)
			_window(Vector3(shack.get_center().x, roof_y + shack_h * 0.55, shack.end.y + 0.046), Vector2(0.92, 0.72), 1.0, index % 4 == 1)
			var terrace_x := roof_rect.end.x - 0.75 if align_left else roof_rect.position.x + 0.75
			_solar_water_heater(Vector3(terrace_x, roof_y + 0.084, roof_rect.get_center().y), -0.15 if align_left else 0.18)
			wall_top = roof_y + 0.36
			roof_y = _lean_to(shack, roof_y + shack_h, palette.sheet if index % 2 == 0 else palette.yard_blue, shack_mat)
		_:
			_flat_roof(roof_rect, roof_y)
			if index % 2 == 1:
				_rooftop_tank(Vector3(half_width - 0.82, roof_y + 0.45, -depth + 0.92), 0.73)
			if index % 3 == 0:
				_solar_water_heater(Vector3(-half_width * 0.35, roof_y + 0.084, -depth * 0.48), 0.12 * (index % 3 - 1))
			wall_top = roof_y + 0.34
			roof_y += 0.97
	_street_electrical(half_width - 0.22, upper_y, wall_top, index)
	_wall_tangled_wires(half_width, upper_y, wall_top, index)
	_irregular_wall_wires(-half_width, half_width, 0.0, 1.0, upper_y, wall_top, index, max_front_overhang)
	_irregular_building_pipes(-half_width, half_width, 0.0, 1.0, upper_y, wall_top, index, floors >= 2, max_front_overhang)
	if index in [0, 8, 20, 24, 33, 40]:
		# Exposed side gable exterior drainage pipes + climbing wall wires flush against concrete/brick gable.
		var side_sign := -1.0 if (index == 0 or index == 20 or index == 40) else 1.0
		var gx := side_sign * (half_width + 0.05)
		_crooked_pipe_run([
			Vector3(gx, 0.30, -depth * 0.78),
			Vector3(gx, upper_y * 0.82, -depth * 0.74),
			Vector3(gx, wall_top - 0.22, -depth * 0.56),
		], 0.078, palette.washer if index % 2 == 0 else palette.patched, palette.steel)
		tube(Vector3(gx, 1.25, -depth * 0.88), Vector3(gx + side_sign * 0.02, wall_top - 0.18, -0.35), 0.015, palette.wire_black)
	if index % 2 == 0:
		_wall_small_ads(Vector3(-half_width + 0.34, 1.36, 0.028), index)
	if index in [7, 8, 12, 44]:
		_external_side_stair(half_width, depth, upper_y, index)
	if is_dongxiang and index == 0:
		var side_sign := Vector3(-half_width - 0.071, 2.37, -0.80)
		var face := storefront_sign_material("VillageSideFace%d" % storefront_signs.size(),
			palette.sign_green, SIGN_HOURS_BY_FRONT[Front.GROCERY])
		beveled_panel(side_sign, Vector3(1.52, 0.36, 0.075), 0.015, face, Vector3(0, -PI * 0.5, 0))
		lightbox_lettering(face, text_front("便民小便利店", side_sign - Vector3.RIGHT * 0.047, 0.165, Color("#efe5cf"), -PI * 0.5))
	var pad_ext := 0.85 if index in [7, 8, 12, 44] else 0.25
	var volume := AABB(Vector3(-half_width - pad_ext, ROAD_Y, -depth - 0.25), Vector3(size.x + pad_ext * 2.0, roof_y, depth + 1.05))
	camera_covers[section] = section.transform * volume


func _opening_width(use: Front, frontage: float) -> float:
	match use:
		Front.VEG_WAREHOUSE:
			return minf(frontage - 0.85, 3.85)
		Front.GRAIN_OIL, Front.GROCERY, Front.SNACK_SHOP, Front.VEG_SHOP, Front.FISH_SHOP:
			return minf(frontage - 0.70, 3.15)
		Front.MINI_BOUTIQUE:
			return minf(frontage - 0.95, 2.25)
		Front.MASSAGE:
			return 1.68
		Front.INN:
			return 1.38
		_:
			return 1.27


func _world_footprint(rect: Rect2) -> void:
	obstruction.append(_world_rect(rect))


func _world_rect(rect: Rect2) -> Rect2:
	var a := section.transform * Vector3(rect.position.x, 0, rect.position.y)
	var b := section.transform * Vector3(rect.end.x, 0, rect.end.y)
	var start := Vector2(a.x, a.z)
	var end := Vector2(b.x, b.z)
	return Rect2(start.min(end), (end - start).abs())


func _open_front(use: Front, center: float, width: float, eave: float, half_wall: float,
		custom_title: String = "", add_side_box: bool = false, is_dongxiang: bool = true, index: int = 0) -> void:
	var opening := Vector3(center, 1.20, 0.0)
	var half := width * 0.5
	for side: float in [-1.0, 1.0]:
		var x := center + side * (half - 0.03)
		block(Vector3(x, 1.19, 0.063), Vector3(0.052, 2.10, 0.085), palette.steel)
		block(Vector3(x - side * 0.004, 1.18, -0.023), Vector3(0.027, 2.04, 0.13), palette.shadow)
	block(opening + Vector3(0, 1.025, 0.054), Vector3(width + 0.14, 0.082, 0.123), palette.steel)
	var sign_hours: Vector2 = SIGN_HOURS_BY_FRONT.get(use, Vector2.ZERO)
	match use:
		Front.GROCERY:
			var label := custom_title if custom_title != "" else "便民小便利店"
			_front_sign(label, Vector3(center, eave - 0.12, 0.16), width + 0.30, palette.sign_green, sign_hours, 1)
			if add_side_box:
				_vertical_lightbox("便\n利\n店", Vector3(half_wall - 0.22, 3.05, 0.42), palette.sign_green, Color("#f2ead6"), sign_hours)
			_roller_door(Vector3(center, 1.98, -0.043), width - 0.052, 0.40)
			_corner_grocery(center)
			# Forecourt ice-cream chest freezer tucked flush against masonry pier & worn red welcome mat
			var freezer := Vector3(center - half + 0.38, 0.51, 0.22)
			beveled_panel(freezer, Vector3(0.70, 0.68, 0.42), 0.024, palette.washer)
			block(freezer + Vector3(0, 0.345, 0.0), Vector3(0.62, 0.022, 0.34), palette.glass)
			block(freezer + Vector3(0, 0.05, 0.215), Vector3(0.64, 0.22, 0.012), palette.ad_yellow)
			text_front("雪糕冷饮", freezer + Vector3(0, 0.05, 0.226), 0.068, Color("#98332c"))
			_world_footprint(Rect2(freezer.x - 0.36, freezer.z - 0.22, 0.72, 0.44))
			block(Vector3(center + 0.28, 0.172, 0.08), Vector3(0.92, 0.014, 0.42), palette.door_red)
		Front.SNACK_SHOP:
			var label := custom_title if custom_title != "" else "老街小吃店"
			_front_sign(label, Vector3(center, eave - 0.10, 0.18), width + 0.30, palette.sign_red, sign_hours, 0)
			if add_side_box:
				_vertical_lightbox("小\n吃\n烧\n烤", Vector3(half_wall - 0.22, 3.05, 0.46), palette.sign_red, Color("#fff0d4"), sign_hours)
			_corrugated_awning(Vector3(center, 2.16, 0.12), width + 0.35, 0.52, 1.0, false, palette.warm_lamp)
			_roller_door(Vector3(center, 2.08, -0.043), width - 0.052, 0.20)
			_snack_shop_interior(center, is_dongxiang)
			# Exterior galvanized kitchen exhaust duct climbing beside left pier (clear of right-side AC unit)
			var duct_x := center - half + 0.14
			block(Vector3(duct_x, eave * 0.85, 0.22), Vector3(0.20, eave + 0.85, 0.20), palette.sheet)
			block(Vector3(duct_x, eave + 1.32, 0.22), Vector3(0.28, 0.08, 0.28), palette.steel)
			block(Vector3(center + 0.15, 0.172, 0.10), Vector3(0.96, 0.014, 0.42), palette.door_red)
		Front.SALON:
			var unmarked := custom_title == "-"
			if not unmarked:
				var label := custom_title if custom_title != "" else "丽人洗头房"
				_front_sign(label, Vector3(center, eave - 0.18, 0.14), 2.35, palette.sign_red, sign_hours, 1)
				if add_side_box:
					_vertical_lightbox("洗\n头\n吹\n风", Vector3(half_wall - 0.22, 3.05, 0.42), palette.pink, Color("#fff3ec"), sign_hours)
			_corrugated_awning(Vector3(center, 2.24, 0.14), 1.95, 0.52, 1.0, false, palette.pink)
			_salon_interior(center, unmarked)
		Front.MASSAGE:
			var unmarked := custom_title == "-"
			if not unmarked:
				var label := custom_title if custom_title != "" else "足浴·养生按摩"
				_front_sign(label, Vector3(center, eave - 0.20, 0.13), 2.55, palette.maroon, sign_hours, 2)
				_vertical_lightbox("按\n摩\n足\n浴", Vector3(half_wall - 0.24, 3.10, 0.40), palette.massage_glow, Color("#fff2dc"), sign_hours)
			_corrugated_awning(Vector3(center, 2.24, 0.12), 2.20, 0.50, 1.0, false, palette.massage_glow)
			_massage_interior(center, unmarked)
		Front.INN:
			var label := custom_title if custom_title != "" else "鸿运小旅馆"
			_front_sign(label, Vector3(0.0, eave - 0.18, 0.16), 2.75, palette.sign_red, sign_hours, 1)
			_vertical_lightbox("住\n宿\n钟\n点\n房", Vector3(half_wall - 0.20, 3.65, 0.44), palette.inn_glow, Color("#fff3dd"), sign_hours)
			_corrugated_awning(Vector3(center, 2.24, 0.12), width + 0.40, 0.54, 1.0, false, palette.inn_glow)
			_inn_interior(center, width, half_wall)
		Front.MINI_BOUTIQUE:
			var label := custom_title if custom_title != "" else "小芳女装"
			_front_sign(label, Vector3(center, eave - 0.14, 0.16), 2.35, palette.sign, sign_hours, 2)
			if add_side_box:
				_vertical_lightbox("特\n价\n女\n装", Vector3(half_wall - 0.22, 3.05, 0.42), palette.sign, Color("#fff0dd"), sign_hours)
			_roller_door(Vector3(center, 2.04, -0.043), width - 0.052, 0.30)
			_mini_boutique_interior(center, width)
			# Foreground slipper bargain basket on threshold
			var basket := Vector3(center + half - 0.35, 0.29, 0.34)
			block(basket, Vector3(0.46, 0.24, 0.36), palette.blue)
			for si in range(3):
				block(basket + Vector3(-0.12 + float(si) * 0.12, 0.13, 0), Vector3(0.09, 0.05, 0.22), palette.cloth_rose)
			_world_footprint(Rect2(basket.x - 0.25, basket.z - 0.20, 0.50, 0.40))
		Front.GRAIN_OIL:
			var label := custom_title if custom_title != "" else "惠民粮油店"
			_front_sign(label, Vector3(center, eave - 0.10, 0.17), width + 0.25, palette.sign_amber, sign_hours, 0)
			_pvc_door_curtain(Vector3(center, 1.20, 0.10), width - 0.22, 1.94)
			_roller_door(Vector3(center, 2.05, -0.043), width - 0.052, 0.26)
			_grain_oil_interior(center)
		Front.VEG_WAREHOUSE:
			var label := custom_title if custom_title != "" else "沃全鲜超市"
			_front_sign(label, Vector3(center, eave + 0.02, 0.18), width + 0.25, palette.sign_red, sign_hours, 0)
			_pvc_door_curtain(Vector3(center, 1.18, 0.10), width - 0.28, 1.90)
			_roller_door(Vector3(center, 1.92, -0.043), width - 0.052, 0.62)
			_veg_warehouse_interior(center, width)
		Front.VEG_SHOP:
			var label := custom_title if custom_title != "" else "鲜蔬门店"
			_front_sign(label, Vector3(center, eave - 0.10, 0.15), width + 0.24, palette.sign_green, sign_hours, 3)
			_pvc_door_curtain(Vector3(center, 1.20, 0.10), width - 0.24, 1.92)
			_roller_door(Vector3(center, 2.04, -0.043), width - 0.052, 0.28)
			_veg_shop_interior(center, width)
			# Doorstep sloped vegetable crate & price card
			var veg_box := Vector3(center - half + 0.38, 0.29, 0.35)
			_produce_crate(veg_box - Vector3(0, 0.11, 0), palette.sign_green)
			for vi in range(4):
				block(veg_box + Vector3(-0.12 + float(vi % 2) * 0.22, 0.14, -0.08 + float(vi / 2) * 0.16),
					Vector3(0.14, 0.10, 0.14), palette.veg_green)
			block(veg_box + Vector3(0, 0.24, 0.18), Vector3(0.28, 0.15, 0.015), palette.ad_yellow, Basis(Vector3.RIGHT, -0.25))
			text_front("青菜 2元", veg_box + Vector3(0, 0.24, 0.195), 0.048, Color("#852b25"))
			_world_footprint(Rect2(veg_box.x - 0.26, veg_box.z - 0.26, 0.52, 0.52))
		Front.FISH_SHOP:
			var label := custom_title if custom_title != "" else "鲜鱼水产"
			_front_sign(label, Vector3(center, eave - 0.20, 0.13), width + 0.24, palette.blue, sign_hours)
			_corrugated_awning(Vector3(center, 2.26, 0.12), width + 0.36, 0.56, 1.0, false, palette.warm_lamp)
			_roller_door(Vector3(center, 2.04, -0.043), width - 0.052, 0.28)
			_fish_shop_interior(center, width)
		Front.STAIR:
			_stair_entrance(center, width, eave, half_wall, index)


func _stair_entrance(center: float, width: float, _eave: float, _half_wall: float, index: int) -> void:
	# Vary stairwell entries across buildings (stoop steps, push-ramps, iron gates, rails) so they don't look uniform.
	var style: int = {6: 0, 10: 1, 13: 2, 45: 3}.get(index, index % 4)
	var half := width * 0.5
	var usable_w := width - 0.16
	if style == 0:
		# Protruding uneven 2-step concrete stoop outside doorway + brick dwarf pier + right-hand iron grab rail.
		span(center - half - 0.06, center + half * 0.72, ROAD_Y, 0.19, 0.20, 0.46, palette.curb)
		span(center - half * 0.78, center + half * 0.48, ROAD_Y, 0.10, 0.46, 0.68, palette.patched)
		_world_footprint(Rect2(center - half - 0.06, 0.20, width * 0.86, 0.48))
		span(center - half + 0.04, center - half + 0.22, 0.16, 1.24, -1.65, 0.34, palette.old_red)
		for step in range(9):
			var z := -0.26 - step * 0.21
			span(center - half + 0.22, center + half - 0.07, 0.15, 0.31 + step * 0.18, z - 0.21, z, palette.curb)
			block(Vector3(center + 0.07, 0.309 + step * 0.18, z - 0.018), Vector3(usable_w - 0.15, 0.024, 0.06), palette.patched)
		bar(Vector3(center + half - 0.09, 0.92, 0.28), Vector3(center + half - 0.09, 2.38, -2.04), 0.036, palette.steel)
		var note := Vector3(center - half + 0.13, 1.38, 0.35)
		block(note, Vector3(0.24, 0.30, 0.036), palette.paper)
		text_front("单间出租", note + Vector3(0, 0.06, 0.022), 0.048, Color("#775349"))
	elif style == 1:
		# Narrow terrazzo steps paired with a sloped e-bike concrete wheel ramp along the left cheek.
		var ramp_w := 0.26
		var tread_left := center - half + 0.08 + ramp_w
		var tread_right := center + half - 0.08
		for step in range(10):
			var z := -0.22 - step * 0.19
			span(tread_left, tread_right, 0.15, 0.30 + step * 0.17, z - 0.19, z, palette.cream_tiles)
			block(Vector3((tread_left + tread_right) * 0.5, 0.302 + step * 0.17, z - 0.016),
				Vector3(tread_right - tread_left - 0.02, 0.020, 0.048), palette.steel)
		var ramp_slope := atan2(1.70, 1.90)
		block(Vector3(tread_left - ramp_w * 0.5, 1.05, -1.16), Vector3(ramp_w, 0.14, 2.55), palette.patched, Basis(Vector3.RIGHT, ramp_slope))
		bar(Vector3(center + half - 0.10, 0.88, -0.20), Vector3(center + half - 0.10, 2.42, -2.02), 0.034, palette.rust)
		var note := Vector3(center + half + 0.30, 1.44, 0.028)
		block(note, Vector3(0.26, 0.32, 0.038), palette.ad_yellow)
		text_front("拎包入住", note + Vector3(0, 0.07, 0.024), 0.052, Color("#7a3228"))
	elif style == 2:
		# Raised masonry apron + ajar green iron gate + lower coarse steps turning onto mid-landing.
		span(center - half - 0.05, center + half + 0.05, ROAD_Y, 0.19, 0.12, 0.40, palette.mortar)
		_world_footprint(Rect2(center - half - 0.05, 0.12, width + 0.10, 0.28))
		_gate_leaf(Vector3(center - half + 0.09, 0.94, -0.34), Basis(Vector3.UP, PI * 0.5), 0.58)
		_gate_leaf(Vector3(center + half - 0.24, 0.94, 0.01), Basis(Vector3.UP, -0.18), 0.44)
		for step in range(6):
			var z := -0.35 - step * 0.24
			span(center - half + 0.08, center + half - 0.08, 0.15, 0.32 + step * 0.20, z - 0.24, z, palette.curb)
		span(center - half + 0.08, center + half - 0.08, 0.15, 1.38, -2.40, -1.78, palette.patched)
		bar(Vector3(center - half + 0.10, 0.96, -0.30), Vector3(center - half + 0.10, 2.15, -1.78), 0.034, palette.green)
	else:
		# Wide double-width stoop with central pipe divider & tenant cluster mailbox on left jamb.
		span(center - half - 0.10, center + half + 0.10, ROAD_Y, 0.18, 0.16, 0.48, palette.curb)
		_world_footprint(Rect2(center - half - 0.10, 0.16, width + 0.20, 0.32))
		for step in range(9):
			var z := -0.28 - step * 0.22
			span(center - half + 0.08, center + half - 0.08, 0.15, 0.31 + step * 0.185, z - 0.22, z, palette.curb)
			block(Vector3(center, 0.308 + step * 0.185, z - 0.02), Vector3(usable_w - 0.04, 0.022, 0.055), palette.patched)
		bar(Vector3(center, 0.94, 0.32), Vector3(center, 2.46, -2.06), 0.036, palette.steel)
		block(Vector3(center - half - 0.34, 1.46, 0.035), Vector3(0.42, 0.34, 0.11), palette.sheet)
		var note := Vector3(center + half + 0.31, 1.36, 0.029)
		block(note, Vector3(0.28, 0.34, 0.043), palette.paper)
		text_front("单间出租", note + Vector3(0, 0.092, 0.028), 0.055, Color("#775349"))
	_world_footprint(Rect2(center - half, -2.40, width, 2.08))


func _shopfront_threshold(left: float, right: float, variant: int) -> void:
	# Irregular village doorstep aprons & ramps (matching Field Photo 5 sloped entries).
	var style := variant % 5
	if style == 0:
		span(left - 0.06, right - 0.45, ROAD_Y, 0.092, 0.25, 0.48, palette.patched)
		block(Vector3(right - 0.22, 0.120, 0.40), Vector3(0.46, 0.072, 0.34), palette.curb, Basis(Vector3.RIGHT, 0.22))
	elif style == 1:
		var split_x := lerpf(left, right, 0.66)
		span(left - 0.05, split_x, ROAD_Y, 0.095, 0.25, 0.50, palette.patched)
		span(split_x, right + 0.03, ROAD_Y, 0.126, 0.25, 0.39, palette.curb)
	elif style == 2:
		span(left - 0.04, right + 0.04, ROAD_Y, 0.105, 0.25, 0.49, palette.cream_tiles)
	elif style == 3:
		span(left - 0.02, right + 0.02, ROAD_Y, 0.088, 0.25, 0.38, palette.patched)
	else:
		span(left - 0.06, right + 0.06, ROAD_Y, 0.102, 0.25, 0.52, palette.curb)
		var rail_x := left + 0.05
		bar(Vector3(rail_x, 0.15, 0.46), Vector3(rail_x, 0.78, 0.46), 0.022, palette.rust)
		bar(Vector3(rail_x, 0.78, 0.46), Vector3(rail_x, 0.84, 0.04), 0.022, palette.rust)


func _upper_exterior_door(at: Vector3, facing_east: bool, door_paint: String) -> void:
	var yaw := PI * 0.5 if facing_east else 0.0
	var orient := Vector3(0.0, yaw, 0.0)
	var fwd := Vector3(1.0, 0.0, 0.0) if facing_east else Vector3(0.0, 0.0, 1.0)
	block(at, Vector3(0.76, 1.76, 0.075), palette.shadow, Basis(Vector3.UP, yaw))
	beveled_panel(at + fwd * 0.025, Vector3(0.68, 1.68, 0.042), 0.012, door_paint, orient)
	block(at + fwd * 0.052 + Vector3(0.20, -0.04, 0.0) if not facing_east else at + fwd * 0.052 + Vector3(0.0, -0.04, -0.20),
		Vector3(0.026, 0.095, 0.032), palette.rust, Basis(Vector3.UP, yaw))
	block(at + fwd * 0.12 + Vector3(0.0, 0.92, 0.0), Vector3(0.92, 0.075, 0.28), palette.patched, Basis(Vector3.UP, yaw))


func _external_side_stair(half_width: float, depth: float, upper_y: float, index: int) -> void:
	# Non-uniform exterior urban-village staircases attached to select dwellings/shops.
	if index == 8:
		# Exterior steel-and-concrete-tread stair climbing the exposed South gable wall of Frontage09.
		var sx := half_width + 0.34
		var z0 := -minf(depth - 0.55, 3.60)
		var z1 := -0.55
		block(Vector3(sx, 0.18, z0 + 0.12), Vector3(0.70, 0.20, 0.54), palette.curb)
		for si in range(9):
			var t := float(si) / 8.0
			var sy := lerpf(0.32, upper_y - 0.08, t)
			var sz := lerpf(z0 + 0.25, z1 - 0.35, t)
			block(Vector3(sx, sy, sz), Vector3(0.64, 0.048, 0.24), palette.patched)
		for rail_x: float in [sx - 0.26, sx + 0.30]:
			bar(Vector3(rail_x, 0.26, z0 + 0.22), Vector3(rail_x, upper_y - 0.05, z1 - 0.30), 0.026, palette.rust)
			bar(Vector3(rail_x, 1.05, z0 + 0.22), Vector3(rail_x, upper_y + 0.80, z1 - 0.30), 0.020, palette.steel)
			for p_t: float in [0.0, 0.5, 1.0]:
				var py := lerpf(0.32, upper_y - 0.05, p_t)
				var pz := lerpf(z0 + 0.22, z1 - 0.30, p_t)
				bar(Vector3(rail_x, py, pz), Vector3(rail_x, py + 0.82, pz), 0.018, palette.steel)
		block(Vector3(sx, upper_y + 0.02, z1 + 0.08), Vector3(0.70, 0.08, 0.76), palette.patched)
		for z_br: float in [z1 - 0.22, z1 + 0.38]:
			bar(Vector3(half_width, upper_y - 0.56, z_br), Vector3(sx + 0.28, upper_y, z_br), 0.024, palette.rust)
		bar(Vector3(sx + 0.32, upper_y + 0.04, z1 + 0.44), Vector3(sx + 0.32, upper_y + 0.84, z1 + 0.44), 0.020, palette.steel)
		bar(Vector3(sx + 0.32, upper_y + 0.04, z1 - 0.28), Vector3(sx + 0.32, upper_y + 0.84, z1 + 0.44), 0.022, palette.steel)
		_upper_exterior_door(Vector3(half_width + 0.03, upper_y + 0.94, z1 + 0.08), true, palette.door_red)
		_world_footprint(Rect2(half_width, z0 - 0.16, 0.72, z1 - z0 + 0.62))
	elif index == 7:
		# Front-facade welded green steel stringer stair climbing left-to-right on Dongxiang West HOME.
		var x0 := 0.28
		var x1 := half_width - 0.20
		var sz := 0.36
		block(Vector3(x0, 0.20, sz), Vector3(0.46, 0.24, 0.60), palette.curb)
		for si in range(9):
			var t := float(si) / 8.0
			var sx := lerpf(x0 + 0.14, x1 - 0.48, t)
			var sy := lerpf(0.35, upper_y - 0.06, t)
			block(Vector3(sx, sy, sz), Vector3(0.24, 0.036, 0.56), palette.green)
		for rz: float in [sz - 0.26, sz + 0.26]:
			bar(Vector3(x0 + 0.12, 0.32, rz), Vector3(x1 - 0.44, upper_y - 0.04, rz), 0.024, palette.rust)
		bar(Vector3(x0 + 0.12, 1.06, sz + 0.26), Vector3(x1 - 0.44, upper_y + 0.78, sz + 0.26), 0.020, palette.steel)
		for p_t: float in [0.0, 0.5, 1.0]:
			var px := lerpf(x0 + 0.12, x1 - 0.44, p_t)
			var py := lerpf(0.32, upper_y - 0.04, p_t)
			bar(Vector3(px, py, sz + 0.26), Vector3(px, py + 0.78, sz + 0.26), 0.018, palette.steel)
		block(Vector3(x1 - 0.14, upper_y, sz), Vector3(0.76, 0.08, 0.64), palette.steel)
		for bx: float in [x1 - 0.44, x1 + 0.16]:
			bar(Vector3(bx, upper_y - 0.52, 0.0), Vector3(bx, upper_y, sz + 0.26), 0.022, palette.rust)
		bar(Vector3(x1 + 0.22, upper_y, sz + 0.26), Vector3(x1 + 0.22, upper_y + 0.78, sz + 0.26), 0.018, palette.steel)
		bar(Vector3(x1 - 0.48, upper_y + 0.78, sz + 0.26), Vector3(x1 + 0.22, upper_y + 0.78, sz + 0.26), 0.020, palette.steel)
		_upper_exterior_door(Vector3(x1 - 0.14, upper_y + 0.94, 0.04), false, palette.blue)
		_world_footprint(Rect2(x0 - 0.24, 0.0, x1 - x0 + 0.48, 0.68))
	elif index == 12:
		# Masonry & coarse concrete dog-leg exterior stair on Dongxiang East HOME (opposite style & brick under-locker).
		var x0 := 0.26
		var x1 := half_width - 0.16
		var sz := 0.39
		var lx := x1 - 0.38
		for li in range(2):
			block(Vector3(lx, 0.19 + li * 0.16, sz + 0.24 - li * 0.14), Vector3(0.68, 0.16, 0.32), palette.curb)
		span(x0 + 0.46, x0 + 1.48, ROAD_Y, 1.32, 0.04, sz + 0.22, palette.old_red)
		block(Vector3(x0 + 0.97, 0.68, sz + 0.23), Vector3(0.56, 1.02, 0.028), palette.wood)
		for si in range(8):
			var t := float(si) / 7.0
			var sx := lerpf(lx - 0.22, x0 + 0.54, t)
			var sy := lerpf(0.46, upper_y - 0.06, t)
			block(Vector3(sx, sy, sz), Vector3(0.24, 0.065, 0.60), palette.patched)
		bar(Vector3(lx - 0.18, 1.18, sz + 0.28), Vector3(x0 + 0.48, upper_y + 0.74, sz + 0.28), 0.026, palette.rust)
		for p_t: float in [0.0, 0.5, 1.0]:
			var px := lerpf(lx - 0.18, x0 + 0.48, p_t)
			var py := lerpf(0.48, upper_y - 0.04, p_t)
			bar(Vector3(px, py, sz + 0.28), Vector3(px, py + 0.74, sz + 0.28), 0.020, palette.rust)
		block(Vector3(x0 + 0.16, upper_y - 0.02, sz), Vector3(0.76, 0.10, 0.66), palette.curb)
		_upper_exterior_door(Vector3(x0 + 0.16, upper_y + 0.92, 0.04), false, palette.door_red)
		_world_footprint(Rect2(x0 - 0.24, 0.0, x1 - x0 + 0.42, 0.74))
	elif index == 44:
		# Steep open steel-stringer mezzanine stair on back alley WestLaneBack01 (climbs right-to-left).
		var x0 := 0.42
		var x1 := half_width - 0.18
		var sz := 0.32
		for si in range(8):
			var t := float(si) / 7.0
			var sx := lerpf(x1 - 0.16, x0 + 0.50, t)
			var sy := lerpf(0.32, upper_y - 0.08, t)
			block(Vector3(sx, sy, sz), Vector3(0.20, 0.036, 0.50), palette.wood)
		for rz: float in [sz - 0.22, sz + 0.22]:
			bar(Vector3(x1 - 0.12, 0.24, rz), Vector3(x0 + 0.46, upper_y - 0.06, rz), 0.024, palette.rust)
		bar(Vector3(x1 - 0.12, 1.02, sz + 0.22), Vector3(x0 + 0.46, upper_y + 0.74, sz + 0.22), 0.018, palette.steel)
		for p_t: float in [0.0, 0.5, 1.0]:
			var px := lerpf(x1 - 0.12, x0 + 0.46, p_t)
			var py := lerpf(0.30, upper_y - 0.06, p_t)
			bar(Vector3(px, py, sz + 0.22), Vector3(px, py + 0.76, sz + 0.22), 0.018, palette.steel)
		block(Vector3(x0 + 0.14, upper_y, sz), Vector3(0.72, 0.07, 0.56), palette.steel)
		_upper_exterior_door(Vector3(x0 + 0.14, upper_y + 0.90, 0.04), false, palette.green)
		_world_footprint(Rect2(x0 - 0.22, 0.0, x1 - x0 + 0.34, 0.60))


func _vertical_lightbox(title: String, at: Vector3, frame_paint: String, ink_color: Color,
		hours: Vector2) -> void:
	# Projecting steel ladder-truss double-sided lightbox (Field Photos 2 & 3 style)
	for y_off: float in [-0.62, 0.62]:
		bar(Vector3(at.x, at.y + y_off, 0.02), Vector3(at.x, at.y + y_off, at.z + 0.24), 0.032, palette.rust)
	bar(Vector3(at.x, at.y + 0.58, at.z + 0.16), Vector3(at.x, at.y + 0.86, 0.02), 0.022, palette.rust)
	for rung in range(4):
		var ry := lerpf(at.y - 0.54, at.y + 0.54, float(rung) / 3.0)
		bar(Vector3(at.x, ry, 0.06), Vector3(at.x, ry, 0.16), 0.018, palette.rust)
	rounded_block(at, Vector3(0.16, 1.56, 0.48), 0.020, palette.steel)
	var face := storefront_sign_material("VillageBladeFace%d" % storefront_signs.size(), frame_paint, hours)
	for side: float in [-1.0, 1.0]:
		rounded_block(at + Vector3(side * 0.082, 0.0, 0.0), Vector3(0.013, 1.48, 0.43), 0.005, face)
		lightbox_lettering(face, text_front(title, at + Vector3(side * 0.092, 0.02, 0), 0.17, ink_color, side * PI * 0.5))


func _salon_interior(center: float, unmarked: bool = false) -> void:
	block(Vector3(center - 0.42, 1.24, -0.10), Vector3(0.34, 1.98, 0.045), palette.glass)
	block(Vector3(center - 0.25, 1.24, -0.09), Vector3(0.037, 1.98, 0.063), palette.steel)
	if not unmarked:
		var decal := Vector3(center - 0.42, 1.56, -0.07)
		text_front("洗头\n吹风", decal, 0.085, Color("#f2d5dc"))
	# Unmistakable dim pink neon lighting hint inside the room
	_tube_lamp(Vector3(center + 0.50, 1.66, -0.04), 0.78, palette.pink, true)
	_tube_lamp(Vector3(center, 2.12, -0.52), 0.88, palette.pink, false)
	_practical_light(Vector3(center + 0.08, 1.82, -0.35), Color("#ff4b9a"), 1.25 if unmarked else 1.05, 3.00)
	# Welcome mat + low cushioned waiting stool right inside the doorway + reclining wash chair & basin
	block(Vector3(center, 0.18, -0.45), Vector3(0.84, 0.016, 0.46), palette.maroon)
	_plastic_stool(Vector3(center + 0.16, 0.17, -0.78), palette.maroon)
	block(Vector3(center - 0.22, 0.52, -1.42), Vector3(0.56, 0.18, 0.72), palette.door_red)
	block(Vector3(center - 0.22, 0.80, -1.76), Vector3(0.56, 0.46, 0.12), palette.door_red)
	block(Vector3(center - 0.22, 0.68, -2.06), Vector3(0.48, 0.34, 0.42), palette.washer)
	block(Vector3(center - 0.22, 0.86, -2.06), Vector3(0.42, 0.05, 0.36), palette.shadow)
	# Half-drawn rose curtain deeper inside
	for i in range(5):
		block(Vector3(center - 0.52 + i * 0.08, 1.26, -0.96), Vector3(0.055, 1.62, 0.022), palette.cloth_rose)
	_world_footprint(Rect2(center - 0.52, -2.20, 0.84, 1.35))


func _massage_interior(center: float, unmarked: bool = false) -> void:
	# Frosted glass front half + dim purple interior glow (subtle hint, no loud sign on main road)
	block(Vector3(center - 0.46, 1.22, -0.08), Vector3(0.68, 1.96, 0.045), palette.glass)
	block(Vector3(center - 0.11, 1.22, -0.07), Vector3(0.04, 1.96, 0.065), palette.steel)
	if not unmarked:
		var poster := Vector3(center - 0.46, 1.48, -0.045)
		block(poster, Vector3(0.48, 0.68, 0.016), palette.paper)
		text_front("足浴\n推拿\n刮痧", poster + Vector3(0, 0.02, 0.014), 0.105, Color("#8a3f46"))
	_tube_lamp(Vector3(center + 0.72, 1.62, -0.04), 0.82, palette.purple_glow, true)
	_tube_lamp(Vector3(center, 2.10, -0.52), 0.96, palette.purple_glow, false)
	_practical_light(Vector3(center + 0.12, 1.82, -0.35), Color("#b94eff"), 1.25 if unmarked else 1.05, 3.00)
	# Low waiting stool near the open doorway + privacy curtain + massage bed deeper inside
	_plastic_stool(Vector3(center + 0.18, 0.17, -0.78), palette.maroon)
	for i in range(6):
		block(Vector3(center - 0.62 + i * 0.11, 1.28, -0.98), Vector3(0.095, 1.68, 0.024), palette.cloth_rose)
	block(Vector3(center + 0.18, 0.58, -1.68), Vector3(0.74, 0.16, 1.22), palette.washer)
	block(Vector3(center + 0.18, 0.34, -1.68), Vector3(0.66, 0.34, 1.12), palette.wood)
	block(Vector3(center + 0.18, 0.70, -2.06), Vector3(0.48, 0.10, 0.24), palette.cloth_rose)
	_world_footprint(Rect2(center - 0.24, -2.28, 0.85, 1.45))


func _inn_interior(center: float, width: float, half_wall: float) -> void:
	# Tiled lobby stairs going up + reception sliding window on the side wall
	var half := width * 0.5
	for step in range(7):
		var z := -0.78 - step * 0.23
		span(center - half + 0.08, center + half - 0.08, 0.16, 0.32 + step * 0.19, z - 0.23, z, palette.curb)
	bar(Vector3(center + half - 0.09, 0.98, -0.72), Vector3(center + half - 0.09, 2.25, -2.18), 0.036, palette.steel)
	_world_footprint(Rect2(center - half, -2.35, width, 1.60))
	_tube_lamp(Vector3(center, 2.14, -0.32), 0.65, palette.warm_lamp, false)
	_practical_light(Vector3(center, 1.92, -0.25), Color("#f7be7d"), 1.35, 2.85)
	# Small sliding reception window next to entrance
	var desk_x := half_wall - 0.82
	var win := Vector3(desk_x, 1.48, 0.05)
	_window(win, Vector2(0.95, 0.82), 1.0, false)
	block(Vector3(desk_x, 1.03, 0.14), Vector3(1.04, 0.08, 0.24), palette.wood)
	var price := Vector3(desk_x, 2.02, 0.05)
	block(price, Vector3(0.86, 0.26, 0.025), palette.inn_glow)
	text_front("日租50 钟点30", price + Vector3(0, 0, 0.018), 0.072, Color("#fff1d6"))


func _mini_boutique_interior(center: float, width: float) -> void:
	# Tiny humble urban-village women's clothing shop
	_tube_lamp(Vector3(center, 2.14, -0.45), 0.95, palette.warm_lamp, false)
	_practical_light(Vector3(center, 1.92, -0.35), Color("#fae4c2"), 0.85, 2.55)
	# Interior wall rack + tall narrow mirror
	bar(Vector3(center - width * 0.42, 1.56, -1.85), Vector3(center + width * 0.42, 1.56, -1.85), 0.025, palette.steel)
	var fabrics: Array[String] = [palette.cloth_rose, palette.cloth_ochre, palette.cloth_teal, palette.washer, palette.maroon]
	for i in range(9):
		var gx := lerpf(center - width * 0.36, center + width * 0.36, float(i) / 8.0)
		var g_col := fabrics[i % fabrics.size()]
		block(Vector3(gx, 1.15, -1.85), Vector3(0.06, 0.68, 0.28), g_col, Basis(Vector3.UP, sin(i * 1.4) * 0.18))
	block(Vector3(center + width * 0.42, 1.08, -0.95), Vector3(0.04, 1.55, 0.48), palette.glass)
	# Small portable rolling clothing rack pushed right out onto the doorstep
	var rack_at := Vector3(center - 0.18, 0.16, 0.36)
	for side: float in [-1.0, 1.0]:
		var rx := rack_at.x + side * 0.56
		bar(Vector3(rx, rack_at.y + 0.06, rack_at.z - 0.18), Vector3(rx, rack_at.y + 0.06, rack_at.z + 0.18), 0.028, palette.steel)
		bar(Vector3(rx, rack_at.y + 0.06, rack_at.z), Vector3(rx, rack_at.y + 1.36, rack_at.z), 0.028, palette.steel)
		for wz: float in [-0.15, 0.15]:
			tube(Vector3(rx, rack_at.y + 0.03, rack_at.z + wz), Vector3(rx + 0.03, rack_at.y + 0.03, rack_at.z + wz), 0.06, palette.black)
	bar(Vector3(rack_at.x - 0.58, rack_at.y + 1.36, rack_at.z), Vector3(rack_at.x + 0.58, rack_at.y + 1.36, rack_at.z), 0.026, palette.steel)
	for i in range(8):
		var gx := lerpf(rack_at.x - 0.46, rack_at.x + 0.46, float(i) / 7.0)
		var col := fabrics[(i + 2) % fabrics.size()]
		var drop := 0.56 + (i % 3) * 0.11
		block(Vector3(gx, rack_at.y + 1.30 - drop * 0.5, rack_at.z), Vector3(0.055, drop, 0.27), col, Basis(Vector3.UP, cos(i * 1.9) * 0.15))
	# Handwritten discount cardboard sign on the rack
	var card := Vector3(rack_at.x + 0.12, rack_at.y + 1.48, rack_at.z + 0.06)
	block(card, Vector3(0.42, 0.24, 0.018), palette.ad_yellow)
	text_front("特价清仓\n29元起", card + Vector3(0, 0.01, 0.014), 0.058, Color("#8f2f2b"))
	_world_footprint(Rect2(rack_at.x - 0.62, rack_at.z - 0.22, 1.24, 0.44))


func _grain_oil_interior(center: float) -> void:
	_tube_lamp(Vector3(center, 2.15, -0.55), 1.05, palette.warm_lamp, false)
	_practical_light(Vector3(center, 1.92, -0.45), Color("#f6e0b8"), 0.72, 2.60)
	# Stacked woven rice & flour sacks on wooden pallet at left & back
	block(Vector3(center - 0.92, 0.20, -0.35), Vector3(1.10, 0.07, 1.35), palette.wood)
	for row in range(3):
		for col in range(2):
			var sack := Vector3(center - 1.15 + col * 0.46, 0.34 + row * 0.20, -0.18 - (row % 2) * 0.08)
			beveled_panel(sack, Vector3(0.42, 0.19, 0.66), 0.045, palette.sack_cream, Vector3(0, sin(row + col) * 0.10, 0))
			if row == 2 and col == 0:
				text_front("东北大米", sack + Vector3(0, 0.02, 0.34), 0.060, Color("#7c3e35"))
	for row in range(3):
		var flour := Vector3(center - 0.92, 0.34 + row * 0.20, -0.82)
		beveled_panel(flour, Vector3(0.68, 0.19, 0.44), 0.045, palette.washer, Vector3(0, cos(row) * 0.08, 0))
	_world_footprint(Rect2(center - 1.48, -1.08, 1.12, 1.45))
	# Rows of 5L amber plastic cooking oil jugs on shelves & doorstep
	_oil_rack(Vector3(center + 0.85, 0.18, -0.65), 1.10, 3)
	_oil_rack(Vector3(center - 0.10, 0.18, -1.88), 1.85, 3)
	# Front counter & small electronic scale + doorstep rice sack
	block(Vector3(center + 0.45, 0.52, -0.10), Vector3(0.68, 0.68, 0.46), palette.wood)
	block(Vector3(center + 0.42, 0.91, -0.06), Vector3(0.28, 0.10, 0.24), palette.sign_red)
	block(Vector3(center + 0.42, 0.98, -0.06), Vector3(0.24, 0.025, 0.20), palette.steel)
	beveled_panel(Vector3(center - 1.12, 0.27, 0.14), Vector3(0.44, 0.18, 0.62), 0.045, palette.sack_cream, Vector3(0, 0.12, 0))
	_world_footprint(Rect2(center + 0.10, -0.35, 0.72, 0.50))


func _oil_rack(at: Vector3, width: float, levels: int) -> void:
	for row in range(levels):
		var y := at.y + 0.08 + row * 0.42
		block(Vector3(at.x, y, at.z), Vector3(width, 0.036, 0.38), palette.steel)
		var count := maxi(2, floori(width / 0.22))
		for i in range(count):
			var jx := lerpf(at.x - width * 0.42, at.x + width * 0.42, float(i) / maxf(1.0, float(count - 1)))
			var jug := Vector3(jx, y + 0.15, at.z + 0.02)
			beveled_panel(jug, Vector3(0.15, 0.25, 0.15), 0.025, palette.oil_amber)
			tube(jug + Vector3(0, 0.125, 0), jug + Vector3(0, 0.165, 0), 0.052, palette.sign_red)
			block(jug + Vector3(0, 0.02, 0.082), Vector3(0.11, 0.09, 0.008), palette.paper)
	_world_footprint(Rect2(at.x - width * 0.5, at.z - 0.20, width, 0.42))


func _veg_warehouse_interior(center: float, width: float) -> void:
	_tube_lamp(Vector3(center, 2.15, -0.75), 1.30, palette.warm_lamp, false)
	_practical_light(Vector3(center, 1.96, -0.55), Color("#ffe1a6"), 1.35, 3.60)
	# Stacks of plastic vegetable crates loaded with greens/tomatoes
	var crate_colors: Array[String] = [palette.blue, palette.plastic, palette.sign_green]
	for col in range(3):
		var cx := center - width * 0.34 + col * 0.56
		for tier in range(3 - (col % 2)):
			var at := Vector3(cx, 0.17 + tier * 0.24, -0.42 - (col % 2) * 0.22)
			_produce_crate(at, crate_colors[(col + tier) % crate_colors.size()])
			# Fill top crate with veggies
			if tier == 2 - (col % 2):
				var veg_col: String = palette.veg_green if col != 1 else palette.veg_red
				for k in range(5):
					block(at + Vector3((k % 3 - 1) * 0.11, 0.17 + (k % 2) * 0.03, (floori(k / 3.0) - 0.5) * 0.14),
						Vector3(0.13, 0.09, 0.13), veg_col, Basis(Vector3.UP, float(k) * 0.6))
	_world_footprint(Rect2(center - width * 0.44, -0.95, 1.75, 0.85))
	# White styrofoam cold-chain boxes stacked on the right
	for col in range(2):
		for tier in range(3):
			var fx := center + width * 0.20 + col * 0.54
			var fy := 0.32 + tier * 0.32
			var fz := -0.68 - col * 0.12
			beveled_panel(Vector3(fx, fy, fz), Vector3(0.48, 0.29, 0.38), 0.02, palette.foam_white)
			block(Vector3(fx, fy + 0.12, fz + 0.195), Vector3(0.48, 0.024, 0.012), palette.snack_gold)
	_world_footprint(Rect2(center + width * 0.08, -1.05, 1.15, 0.65))
	# Bulk potato/onion sacks in back
	for i in range(4):
		beveled_panel(Vector3(center - 0.75 + i * 0.50, 0.36, -1.85), Vector3(0.46, 0.36, 0.58), 0.05, palette.sack_cream)
	# Red steel 2-wheel hand-truck dolly parked just outside entrance
	var dolly := Vector3(center + width * 0.42, 0.16, 0.35)
	var tilt := Basis(Vector3.UP, -0.45).rotated(Vector3.RIGHT, -0.18)
	for side: float in [-1.0, 1.0]:
		bar(dolly + tilt * Vector3(side * 0.19, 0.08, 0), dolly + tilt * Vector3(side * 0.19, 1.18, 0), 0.030, palette.sign_red)
		tube(dolly + tilt * Vector3(side * 0.23, 0.10, -0.05), dolly + tilt * Vector3(side * 0.26, 0.10, -0.05), 0.20, palette.black)
	for y_rung: float in [0.35, 0.68, 1.02]:
		bar(dolly + tilt * Vector3(-0.19, y_rung, 0), dolly + tilt * Vector3(0.19, y_rung, 0), 0.024, palette.sign_red)
	block(dolly + tilt * Vector3(0, 0.07, 0.18), Vector3(0.42, 0.022, 0.32), palette.sign_red, tilt)
	_world_footprint(Rect2(dolly.x - 0.28, dolly.z - 0.25, 0.56, 0.50))


func _veg_shop_interior(center: float, width: float) -> void:
	_tube_lamp(Vector3(center, 2.14, -0.62), 1.24, palette.warm_lamp, false)
	_practical_light(Vector3(center, 1.92, -0.48), Color("#f8ebc4"), 0.92, 3.05)
	var veg_colors: Array[String] = [palette.veg_green, palette.veg_red, palette.veg_yellow, palette.veg_white]
	var crate_colors: Array[String] = [palette.sign_green, palette.blue, palette.plastic, palette.sign_green]
	# Back wall two-tier sloped produce display rack
	var rack_w := minf(width - 0.36, 2.68)
	var back_z := -1.96
	for side: float in [-1.0, 1.0]:
		var rx := center + side * (rack_w * 0.46)
		bar(Vector3(rx, 0.17, back_z - 0.20), Vector3(rx, 1.48, back_z - 0.20), 0.032, palette.steel)
		bar(Vector3(rx, 0.17, back_z + 0.18), Vector3(rx, 1.24, back_z + 0.18), 0.032, palette.steel)
	for tier in range(2):
		var ty := 0.58 + tier * 0.52
		var tz := back_z + (0.04 if tier == 0 else -0.02)
		block(Vector3(center, ty, tz), Vector3(rack_w, 0.042, 0.48), palette.wood, Basis(Vector3.RIGHT, 0.20))
		for col in range(4):
			var cx := lerpf(center - rack_w * 0.38, center + rack_w * 0.38, float(col) / 3.0)
			var box_at := Vector3(cx, ty + 0.06, tz + 0.02)
			var crate_mat: String = crate_colors[(col + tier) % crate_colors.size()]
			var prod_mat: String = veg_colors[(col + tier * 2) % veg_colors.size()]
			_produce_crate(box_at, crate_mat)
			for k in range(5):
				block(box_at + Vector3((k % 3 - 1) * 0.10, 0.16 + (k % 2) * 0.035, (floori(k / 3.0) - 0.5) * 0.12),
					Vector3(0.13, 0.095, 0.13), prod_mat, Basis(Vector3.UP, float(k + col) * 0.6))
	_world_footprint(Rect2(center - rack_w * 0.5, back_z - 0.28, rack_w, 0.58))
	# Left street-facing stepped produce stand & open crates (clearly visible from the lane)
	var stand_x := center - width * 0.33
	block(Vector3(stand_x, 0.34, -0.66), Vector3(0.72, 0.34, 1.18), palette.wood)
	for row in range(2):
		var cz := -0.34 - row * 0.56
		var cy := 0.51 + row * 0.08
		var c_at := Vector3(stand_x, cy, cz)
		_produce_crate(c_at, crate_colors[row % crate_colors.size()])
		var v_mat: String = veg_colors[row % veg_colors.size()]
		for k in range(6):
			block(c_at + Vector3((k % 3 - 1) * 0.11, 0.16 + (k % 2) * 0.03, (floori(k / 3.0) - 0.5) * 0.14),
				Vector3(0.13, 0.09, 0.13), v_mat, Basis(Vector3.UP, float(k) * 0.55))
	# Small front floor crate + handwritten yellow price card right by the doorway
	var front_crate := Vector3(stand_x + 0.04, 0.17, 0.08)
	_produce_crate(front_crate, palette.sign_green)
	for k in range(5):
		block(front_crate + Vector3((k % 3 - 1) * 0.11, 0.17 + (k % 2) * 0.03, (floori(k / 3.0) - 0.5) * 0.12),
			Vector3(0.13, 0.09, 0.13), palette.veg_green, Basis(Vector3.UP, float(k) * 0.7))
	var tag := Vector3(stand_x + 0.06, 0.88, -0.06)
	bar(Vector3(tag.x, 0.52, tag.z), tag, 0.016, palette.wood)
	block(tag, Vector3(0.36, 0.20, 0.018), palette.ad_yellow)
	text_front("青菜2.5\n番茄4元", tag + Vector3(0, 0.005, 0.015), 0.052, Color("#7e2d25"))
	_world_footprint(Rect2(stand_x - 0.42, -1.28, 0.88, 1.62))
	# Right weighing table + red electronic produce scale + hanging plastic bag roll
	var desk_x := center + width * 0.33
	block(Vector3(desk_x, 0.50, -0.56), Vector3(0.66, 0.66, 0.52), palette.wood)
	block(Vector3(desk_x - 0.04, 0.88, -0.52), Vector3(0.28, 0.10, 0.24), palette.sign_red)
	block(Vector3(desk_x - 0.04, 0.95, -0.52), Vector3(0.25, 0.025, 0.21), palette.steel)
	bar(Vector3(desk_x + 0.24, 0.83, -0.68), Vector3(desk_x + 0.24, 1.32, -0.68), 0.022, palette.steel)
	tube(Vector3(desk_x + 0.12, 1.24, -0.68), Vector3(desk_x + 0.34, 1.24, -0.68), 0.09, palette.ad_pink)
	_world_footprint(Rect2(desk_x - 0.36, -0.86, 0.72, 0.62))


func _fish_shop_interior(center: float, width: float) -> void:
	_tube_lamp(Vector3(center, 2.14, -0.60), 1.26, palette.foam_white, false)
	_practical_light(Vector3(center, 1.94, -0.45), Color("#dff2f7"), 1.02, 3.15)
	# Damp splash-darkened concrete floor inside the live-fish shop
	block(Vector3(center, 0.174, -0.68), Vector3(width - 0.24, 0.008, 1.72), palette.water)
	# Front-left blue-tiled glass-fronted live-fish tank (活鱼池)
	var tank_a := Vector3(center - width * 0.24, 0.17, -0.78)
	_live_fish_tank(tank_a, Vector2(1.26, 0.82), 0.86, 5)
	_world_footprint(Rect2(tank_a.x - 0.66, tank_a.z - 0.44, 1.32, 0.88))
	# Back wider tiled live-fish tank + overhead white PVC oxygen manifold pipes
	var tank_b := Vector3(center - 0.24, 0.17, -1.94)
	_live_fish_tank(tank_b, Vector2(1.92, 0.74), 0.90, 7)
	_world_footprint(Rect2(tank_b.x - 0.98, tank_b.z - 0.40, 1.96, 0.80))
	bar(Vector3(center - width * 0.42, 1.56, -2.26), Vector3(center + width * 0.36, 1.56, -2.26), 0.030, palette.foam_white)
	for px: float in [tank_a.x - 0.32, tank_b.x - 0.45, tank_b.x + 0.42]:
		bar(Vector3(px, 1.56, -2.24), Vector3(px, 0.88, -1.94 if px > tank_a.x else tank_a.z), 0.018, palette.foam_white)
	# Back wall handwritten price strip
	var price_board := Vector3(center - 0.18, 1.80, -2.28)
	block(price_board, Vector3(1.58, 0.34, 0.022), palette.ad_yellow)
	text_front("活草鱼8元 鲫鱼10元\n黑鱼16元 现杀现称", price_board + Vector3(0, 0.01, 0.016), 0.068, Color("#243e52"))
	# Right fish-prep station: heavy round wooden chopping block + steel cleaver + red/blue live-fish basins
	var block_at := Vector3(center + width * 0.32, 0.17, -0.58)
	tube(block_at, block_at + Vector3.UP * 0.74, 0.46, palette.wood)
	tube(block_at + Vector3.UP * 0.72, block_at + Vector3.UP * 0.76, 0.42, palette.paper)
	# Steel cleaver resting on chopping stump
	block(block_at + Vector3(-0.04, 0.775, 0.02), Vector3(0.18, 0.014, 0.09), palette.steel, Basis(Vector3.UP, 0.35))
	block(block_at + Vector3(0.09, 0.78, -0.02), Vector3(0.11, 0.024, 0.028), palette.wood, Basis(Vector3.UP, 0.35))
	# Red & blue plastic wash basins on the right side
	for idx in range(2):
		var basin := Vector3(block_at.x - 0.02, 0.17, -1.24 - idx * 0.48)
		var b_col: String = palette.sign_red if idx == 0 else palette.blue
		tube(basin, basin + Vector3.UP * 0.24, 0.46, b_col)
		tube(basin + Vector3.UP * 0.18, basin + Vector3.UP * 0.20, 0.41, palette.tank_water)
		block(basin + Vector3(0.03, 0.20, 0.02), Vector3(0.16, 0.032, 0.055), palette.fish_silver, Basis(Vector3.UP, 0.5 + idx))
	_world_footprint(Rect2(block_at.x - 0.28, -1.96, 0.58, 1.66))
	# Hanging mechanical spring dial scale tucked over the right prep side (clear of shopkeeper)
	var scale_top := Vector3(center + 0.96, 2.22, -0.26)
	bar(scale_top, scale_top - Vector3.UP * 0.44, 0.014, palette.steel)
	var dial := scale_top - Vector3.UP * 0.52
	tube(dial - Vector3(0, 0, 0.028), dial + Vector3(0, 0, 0.028), 0.16, palette.sign_red)
	tube(dial - Vector3(0, 0, 0.032), dial + Vector3(0, 0, 0.032), 0.12, palette.paper)
	bar(dial - Vector3.UP * 0.08, dial - Vector3.UP * 0.28, 0.012, palette.steel)
	tube(dial - Vector3.UP * 0.32, dial - Vector3.UP * 0.28, 0.21, palette.steel)


func _live_fish_tank(at: Vector3, size: Vector2, height: float, fish_count: int) -> void:
	# Open-top county-town blue ceramic-tiled live-fish pool (瓷砖活鱼池) so water & fish read clearly
	var base_h := height * 0.72
	block(at + Vector3(0, base_h * 0.5, 0), Vector3(size.x, base_h, size.y), palette.tank_tile)
	# White concrete tiled rim framing the open water basin
	var rim_y := base_h + 0.035
	var rim_w := 0.085
	block(at + Vector3(0, rim_y, -size.y * 0.5 + rim_w * 0.5), Vector3(size.x + 0.04, 0.07, rim_w), palette.curb)
	block(at + Vector3(0, rim_y, size.y * 0.5 - rim_w * 0.5), Vector3(size.x + 0.04, 0.07, rim_w), palette.curb)
	for side: float in [-1.0, 1.0]:
		block(at + Vector3(side * (size.x * 0.5 - rim_w * 0.5), rim_y, 0), Vector3(rim_w, 0.07, size.y), palette.curb)
	# Shimmering teal water surface just inside the tiled rim
	var water_y := base_h + 0.028
	block(at + Vector3(0, water_y, 0), Vector3(size.x - rim_w * 2.0, 0.04, size.y - rim_w * 2.0), palette.tank_water)
	# Swimming silver live fish clearly visible right at the water surface
	for i in range(fish_count):
		var fx := lerpf(-size.x * 0.34, size.x * 0.34, float(i) / maxf(1.0, float(fish_count - 1)))
		var fz := sin(float(i) * 2.15) * (size.y * 0.22)
		var fy := water_y + 0.028
		var yaw := 0.35 if i % 2 == 0 else -0.42
		var f_basis := Basis(Vector3.UP, yaw)
		block(at + Vector3(fx, fy, fz), Vector3(0.22, 0.034, 0.068), palette.fish_silver, f_basis)
		block(at + Vector3(fx, fy, fz) + f_basis * Vector3(-0.13, 0, 0), Vector3(0.065, 0.038, 0.032), palette.fish_silver, f_basis)


func _roller_door(at: Vector3, width: float, height: float) -> void:
	block(at, Vector3(width, height, 0.058), palette.patched)
	var count := maxi(2, floori(height / 0.065))
	for i in range(count):
		var y := (float(i) + 0.5) * height / count - height * 0.5
		block(at + Vector3(0, y, 0.034), Vector3(width - 0.027, 0.022, 0.023), palette.steel)
	block(at - Vector3(0, height * 0.5 - 0.013, -0.032), Vector3(width + 0.024, 0.044, 0.044), palette.shadow)


func _front_sign(title: String, at: Vector3, width: float, paint: String,
		hours: Vector2, style_variant: int = 0) -> void:
	var depth := 0.14 if style_variant in [1, 2] else 0.11
	var height := 0.52 if style_variant == 0 else 0.46
	var face_z := at.z + depth * 0.5
	rounded_block(at, Vector3(width, height, depth), 0.018, paint)
	rounded_block(at + Vector3(0, height * 0.5 + 0.015, 0.028 if style_variant == 1 else 0.012),
		Vector3(width + 0.06, 0.026, depth + (0.09 if style_variant == 1 else 0.04)), 0.008, palette.sheet)
	if style_variant == 1:
		rounded_block(Vector3(at.x, at.y + height * 0.5 - 0.004, face_z + 0.022),
			Vector3(width - 0.10, 0.018, 0.020), 0.006, palette.washer)
	elif style_variant == 0 and width > 3.0:
		# Horizontal cream decorative ribbed bars flanking bold market signage (Field Photo 4 style)
		for side: float in [-1.0, 1.0]:
			var bx := at.x + side * (width * 0.5 - 0.28)
			for ri in range(5):
				var ry := at.y - 0.14 + float(ri) * 0.070
				rounded_block(Vector3(bx, ry, face_z + 0.008), Vector3(0.32, 0.036, 0.022), 0.012, palette.washer)
	var text_h := minf(width / (title.length() + 0.8), 0.266)
	if style_variant in [0, 1]:
		var tm := TextMesh.new()
		tm.text = title
		tm.font = Typeface.at_weight(800)
		tm.font_size = 56
		tm.pixel_size = text_h / 56.0
		tm.depth = 0.026
		var letters := storefront_sign_material("VillageChannelLetters%d" % storefront_signs.size(), palette.sign_ink_lit, hours, 0.95)
		primitive(tm, Vector3(at.x, at.y + 0.01, face_z + 0.016), letters)
	else:
		var face := storefront_sign_material("VillageSignFace%d" % storefront_signs.size(), paint, hours)
		rounded_block(Vector3(at.x, at.y, face_z + 0.004), Vector3(width - 0.06, height - 0.058, 0.014), 0.005, face)
		lightbox_lettering(face, text_front(title, Vector3(at.x, at.y + 0.016, face_z + 0.014), text_h, Color("#f2e6cf")))
	for side: float in [-1.0, 1.0]:
		block(at + Vector3(side * (width * 0.5 - 0.071), 0.15, depth * 0.52), Vector3(0.019, 0.019, 0.013), palette.steel)
		bar(at + Vector3(side * (width * 0.36), 0.22, -0.02), at + Vector3(side * (width * 0.36), 0.50, -0.07), 0.018, palette.rust)


func _pvc_door_curtain(at: Vector3, width: float, height: float) -> void:
	# Genuine translucent flexible PVC thermal doorway strips showing lit interior behind (Field Photo 4)
	var strips := clampi(int(width / 0.22), 6, 12)
	bar(Vector3(at.x - width * 0.5, at.y + height * 0.5 + 0.02, at.z),
		Vector3(at.x + width * 0.5, at.y + height * 0.5 + 0.02, at.z), 0.032, palette.steel)
	var pvc_mat := StandardMaterial3D.new()
	pvc_mat.albedo_color = Color(0.84, 0.89, 0.92, 0.34)
	pvc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pvc_mat.roughness = 0.08
	pvc_mat.metallic = 0.12
	pvc_mat.rim_enabled = true
	pvc_mat.rim = 0.38
	pvc_mat.rim_tint = 0.45
	var strip_w := (width / float(strips)) * 0.90
	for i in range(strips):
		var sx := lerpf(at.x - width * 0.45, at.x + width * 0.45, float(i) / float(maxi(1, strips - 1)))
		var strip_z := at.z + (0.012 if i % 2 == 0 else -0.010)
		var qm := BoxMesh.new()
		qm.size = Vector3(strip_w, height, 0.008)
		var mi := MeshInstance3D.new()
		mi.mesh = qm
		mi.material_override = pvc_mat
		mi.position = Vector3(sx, at.y, strip_z)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		section.add_child(mi)


func _street_electrical(x: float, eave: float, roof_y: float, index: int) -> void:
	var meter := Vector3(x - 0.16, 1.56, 0.074)
	block(meter, Vector3(0.263, 0.344, 0.125), palette.patched)
	block(meter + Vector3(0, 0.051, 0.071), Vector3(0.159, 0.086, 0.041), palette.glass)
	tube(meter + Vector3(0.044, 0.10, 0.03), Vector3(meter.x + 0.044, eave + 0.28, 0.105), 0.034, palette.wire_black)
	var height := minf(4.04, roof_y - 0.14)
	tube(Vector3(x, 0.29, 0.079), Vector3(x, height, 0.079), 0.078, palette.steel)
	for y: float in [0.42, 1.54, 2.56]:
		block(Vector3(x, y, 0.083), Vector3(0.098, 0.055, 0.094), palette.rust)


func _wall_tangled_wires(half_width: float, eave: float, roof_y: float, index: int) -> void:
	# Multi-strand black cables strapped & sagging across the building facade
	var base_y := eave + 0.14
	for strand in range(4):
		var y0 := base_y + strand * 0.065 + sin(float(index + strand) * 1.9) * 0.04
		var y1 := base_y + strand * 0.055 + cos(float(index * 2 + strand)) * 0.06
		var prev := Vector3(-half_width + 0.05, y0, 0.085 + strand * 0.012)
		for seg in range(1, 7):
			var t := float(seg) / 6.0
			var sag := (0.09 + strand * 0.025) * sin(t * PI) + sin(t * TAU + strand) * 0.025
			var pt := Vector3(lerpf(-half_width + 0.05, half_width - 0.05, t), lerpf(y0, y1, t) - sag, 0.085 + strand * 0.014)
			tube(prev, pt, 0.018 if strand == 0 else 0.013, palette.wire_black)
			prev = pt
	# Diagonal feeder drop into the meter box + secondary upper bundle
	var meter_top := Vector3(half_width - 0.38, 1.74, 0.09)
	var tap_a := Vector3(half_width - 0.95, base_y + 0.05, 0.095)
	var tap_b := Vector3(half_width - 0.18, minf(roof_y - 0.25, eave + 1.55), 0.095)
	tube(tap_a, meter_top, 0.016, palette.wire_black)
	tube(tap_a + Vector3(0.04, 0.03, 0.01), meter_top + Vector3(0.03, 0.0, 0.01), 0.013, palette.wire_black)
	tube(meter_top, tap_b, 0.015, palette.wire_black)
	# Hanging coiled spare cable ring on wall bracket
	var coil_x := half_width - 0.62 if index % 2 == 0 else -half_width + 0.56
	var coil_center := Vector3(coil_x, base_y - 0.24, 0.115)
	var coil_r := 0.17 + (index % 3) * 0.03
	for ring in range(2):
		var r := coil_r - ring * 0.022
		for k in range(10):
			var a0 := float(k) / 10.0 * TAU
			var a1 := float(k + 1) / 10.0 * TAU
			var p0 := coil_center + Vector3(cos(a0) * r, sin(a0) * r * 1.15, ring * 0.018)
			var p1 := coil_center + Vector3(cos(a1) * r, sin(a1) * r * 1.15, ring * 0.018)
			tube(p0, p1, 0.014, palette.wire_black)
	# Wall clamp pin holding the coil
	block(coil_center + Vector3(0, coil_r * 1.12, -0.02), Vector3(0.045, 0.045, 0.07), palette.rust)


func _wall_small_ads(at: Vector3, seed_idx: int) -> void:
	var ad_colors: Array[String] = [palette.paper, palette.ad_yellow, palette.ad_pink, palette.ad_blue]
	var labels: Array[String] = ["通下水道", "专业开锁", "高价回收", "办证刻章", "修漏水"]
	for i in range(4):
		var ox := (i % 2 - 0.5) * 0.22 + sin(float(seed_idx + i) * 2.1) * 0.04
		var oy := (floori(i / 2.0) - 0.5) * 0.24 + cos(float(seed_idx + i) * 1.7) * 0.04
		var tilt := Basis(Vector3.BACK, sin(float(seed_idx * 3 + i) * 1.3) * 0.18)
		var pos := at + Vector3(ox, oy, float(i) * 0.004)
		block(pos, Vector3(0.16, 0.11, 0.008), ad_colors[(seed_idx + i) % ad_colors.size()], tilt)
		if i < 2:
			text_front(labels[(seed_idx + i) % labels.size()], pos + Vector3(0, 0, 0.009), 0.032, Color("#4c3530"))


func _corner_grocery(x: float) -> void:
	var cooler := Vector3(x + 0.93, 1.06, -0.54)
	block(cooler, Vector3(0.69, 1.79, 0.62), palette.sign_red)
	block(cooler + Vector3(0, 0.03, 0.328), Vector3(0.56, 1.47, 0.047), palette.glass)
	for row in range(5):
		var y := 0.51 + row * 0.265
		block(Vector3(cooler.x, y - 0.126, cooler.z + 0.35), Vector3(0.54, 0.025, 0.061), palette.washer)
		for i in range(5):
			var at := Vector3(cooler.x - 0.219 + i * 0.106, y, cooler.z + 0.351)
			var bottle: String = [palette.green, palette.wood, palette.maroon, palette.blue][(i + row) % 4]
			tube(at - Vector3.UP * 0.086, at + Vector3.UP * 0.062, 0.064, bottle)
			tube(at + Vector3.UP * 0.058, at + Vector3.UP * 0.089, 0.031, palette.washer)
	block(cooler + Vector3(0, 0.754, 0.33), Vector3(0.56, 0.084, 0.05), palette.warm_lamp)
	_world_footprint(Rect2(cooler.x - 0.35, cooler.z - 0.32, 0.70, 0.65))
	_goods_shelf(Vector3(x - 0.54, 0.18, -1.94), 1.72, 4)
	_goods_shelf(Vector3(x - 1.10, 0.18, -0.95), 0.56, 3)
	for i in range(3):
		_produce_crate(Vector3(x - 1.15, 0.18 + 0.229 * i, -0.20), palette.plastic if i != 1 else palette.blue)
	_world_footprint(Rect2(x - 1.40, -0.54, 0.48, 0.54))
	# Miniature corner checkout counter & warm tea-egg crock inside convenience shop
	var cash := Vector3(x + 0.18, 0.55, -0.78)
	block(cash, Vector3(0.76, 0.74, 0.44), palette.sign_green)
	block(cash + Vector3(0, 0.39, 0), Vector3(0.80, 0.048, 0.48), palette.wood)
	tube(cash + Vector3(-0.18, 0.41, 0.05), cash + Vector3(-0.18, 0.60, 0.05), 0.18, palette.steel)
	block(cash + Vector3(0.18, 0.50, 0), Vector3(0.24, 0.18, 0.03), palette.black)
	_world_footprint(Rect2(cash.x - 0.40, cash.z - 0.24, 0.80, 0.48))
	_practical_light(Vector3(x - 0.10, 1.99, -0.45), Color("#ffe9be"), 1.25, 4.80)


func _goods_shelf(at: Vector3, width: float, levels: int) -> void:
	block(at + Vector3(0, levels * 0.183, -0.155), Vector3(width, levels * 0.366, 0.061), palette.wood)
	for row in range(levels):
		var y := 0.13 + row * 0.337
		block(at + Vector3(0, y, 0), Vector3(width, 0.043, 0.31), palette.steel)
		var columns := floori(width / 0.13)
		for i in range(columns):
			var x := -width * 0.5 + 0.08 + i * 0.124
			var h := 0.10 + (i + row * 3) % 4 * 0.032
			var bag: String = [palette.maroon, palette.snack_gold, palette.green, palette.blue][(i * 3 + row) % 4]
			block(at + Vector3(x, y + h * 0.54, 0.051), Vector3(0.091, h, 0.077), bag)
			block(at + Vector3(x, y + h * 0.61, 0.094), Vector3(0.054, h * 0.26, 0.013), palette.paper)
	_world_footprint(Rect2(at.x - width * 0.5, at.z - 0.19, width, 0.35))


func _produce_crate(at: Vector3, paint: String) -> void:
	block(at + Vector3.UP * 0.02, Vector3(0.46, 0.035, 0.49), paint)
	for side: float in [-1.0, 1.0]:
		for y: float in [0.057, 0.124, 0.194]:
			block(at + Vector3(0, y, side * 0.241), Vector3(0.46, 0.027, 0.029), paint)
			block(at + Vector3(side * 0.222, y, 0), Vector3(0.028, 0.027, 0.49), paint)
		for edge: float in [-1.0, 1.0]:
			block(at + Vector3(side * 0.22, 0.123, edge * 0.233), Vector3(0.034, 0.198, 0.034), paint)


func _snack_shop_interior(x: float, is_dongxiang: bool = true) -> void:
	var counter := Vector3(x + 0.88, 0.53, -1.58)
	block(counter, Vector3(1.22, 0.71, 0.61), palette.concrete)
	block(counter + Vector3.UP * 0.38, Vector3(1.28, 0.061, 0.65), palette.steel)
	# Bamboo steamer stack & soup pot on counter
	for tier in range(3):
		tube(counter + Vector3(-0.34, 0.41 + tier * 0.12, 0.0),
			counter + Vector3(-0.34, 0.52 + tier * 0.12, 0.0), 0.32, palette.wood)
	tube(counter + Vector3(0.24, 0.41, 0.02), counter + Vector3(0.24, 0.66, 0.02), 0.34, palette.steel)
	_world_footprint(Rect2(counter.x - 0.62, counter.z - 0.32, 1.24, 0.64))
	var menu := Vector3(x + 1.83, 1.73, 0.046)
	block(menu, Vector3(0.46, 0.72, 0.034), palette.paper)
	text_front("拌面·蒸饺\n炒粉·砂锅\n羊肉串", menu + Vector3(0, 0.015, 0.025), 0.075, Color("#7d3830"))
	_tube_lamp(Vector3(x - 0.4, 2.11, -0.37), 0.65, palette.warm_lamp, false)
	_practical_light(Vector3(x - 0.2, 1.94, 0.19), Color("#f7be7a"), 0.95, 2.95)
	if is_dongxiang:
		var cook := Layout.VILLAGE_GRILL_COOK
		var cook_local := section.transform.affine_inverse() * Vector3(cook.x, 0.0, cook.y)
		var grill := Vector3(cook_local.x, SHOULDER_Y, cook_local.z + 0.54)
		_grill(grill)
		_world_footprint(Rect2(grill.x - 0.58, grill.z - 0.195, 1.16, 0.39))
	else:
		var grill := Vector3(x - 0.62, 0.15, 0.38)
		_grill(grill)
		_world_footprint(Rect2(grill.x - 0.58, grill.z - 0.195, 1.16, 0.39))


func _tube_lamp(at: Vector3, length: float, material: String, upright: bool) -> void:
	var line := (Vector3.UP if upright else Vector3.RIGHT) * length * 0.5
	tube(at - line, at + line, 0.027, material)
	for side: float in [-1.0, 1.0]:
		tube(at + line * side, at + line * side + line.normalized() * side * 0.046, 0.048, palette.steel)


func _practical_light(at: Vector3, color: Color, energy: float, radius: float) -> void:
	_add_night_lamp(at, color, energy * 0.62, radius * 0.90)


func _grill(at: Vector3) -> void:
	var bowl := at + Vector3.UP * 0.815
	block(bowl, Vector3(1.15, 0.21, 0.39), palette.rust)
	block(bowl + Vector3.UP * 0.110, Vector3(1.10, 0.043, 0.34), palette.black)
	for x: float in [-0.49, 0.49]:
		for z: float in [-0.139, 0.139]:
			bar(at + Vector3(x, 0, z), bowl + Vector3(x * 0.94, -0.062, z), 0.038, palette.steel)
		bar(at + Vector3(x, 0.25, -0.139), at + Vector3(x, 0.25, 0.139), 0.025, palette.rust)
	for i in range(12):
		var x := (i - 5.5) * 0.085
		bar(bowl + Vector3(x, 0.134, -0.171), bowl + Vector3(x, 0.134, 0.171), 0.011, palette.steel)
	for i in range(7):
		var x := i * 0.116 - 0.32
		bar(bowl + Vector3(x, 0.147, -0.151), bowl + Vector3(x + 0.014, 0.147, 0.24), 0.013, palette.wood)
		for k in range(4):
			block(bowl + Vector3(x + 0.003 * k, 0.169, -0.095 + k * 0.045),
				Vector3(0.044, 0.040, 0.040), palette.snack_gold if i % 3 != 0 else palette.maroon,
				Basis(Vector3.UP, cos(i + k) * 0.17))
	if not Engine.is_editor_hint():
		_grill_smoke(bowl + Vector3(0, 0.15, 0))


func _grill_smoke(at: Vector3) -> void:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.83, 0.80, 0.74, 0.18), Color(0.84, 0.80, 0.75, 0.0)])
	var texture := GradientTexture2D.new()
	texture.width = 48
	texture.height = 48
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.99, 0.5)
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var fading := Gradient.new()
	fading.offsets = PackedFloat32Array([0.0, 0.22, 1.0])
	fading.colors = PackedColorArray([Color(1, 1, 1, 0.1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var quad := QuadMesh.new()
	quad.size = Vector2(0.72, 0.62)
	quad.material = material
	var smoke := CPUParticles3D.new()
	smoke.name = "CharcoalSmoke"
	smoke.position = at
	smoke.local_coords = true
	smoke.amount = 16
	smoke.lifetime = 1.45
	smoke.preprocess = 1.45
	smoke.direction = Vector3(-0.19, 1.0, 0.12)
	smoke.gravity = Vector3(0.05, 0.28, 0.03)
	smoke.spread = 14.0
	smoke.initial_velocity_min = 0.42
	smoke.initial_velocity_max = 0.67
	smoke.scale_amount_min = 0.52
	smoke.scale_amount_max = 1.18
	smoke.color_ramp = fading
	smoke.mesh = quad
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	section.add_child(smoke)


func _village_street_life_props(parent: Node3D) -> void:
	begin_section(parent, "StreetEdges")
	var table := Layout.VILLAGE_TABLE
	_dining_table(Vector3(table.x, SHOULDER_Y, table.y), true)
	_dining_table(Vector3(97.15, SHOULDER_Y, -11.92), false)
	# Two tricycle/pushcart street-food stalls (三轮车手推小吃摊)
	_tricycle_snack_stall(Vector3(95.40, 0.15, -5.05), -0.18, "煎饼果子·烤冷面", "现做现卖", true)
	_tricycle_snack_stall(Vector3(95.40, SHOULDER_Y, -26.85), 0.05, "炸串·臭豆腐", "淀粉肠 5元", false)
	# Two village refuse collection corners tucked in blank piers/gaps (2 wheeled bins + black bag pile + flat cardboard & newspapers)
	build_wheeled_trash_bin(Vector3(96.88, SHOULDER_Y, -21.02), -PI * 0.5, palette.wheelie_black, palette.wheelie_black, palette.black, palette.steel, "其他垃圾")
	build_wheeled_trash_bin(Vector3(96.88, SHOULDER_Y, -21.72), -PI * 0.5, palette.wheelie_green, palette.wheelie_green, palette.black, palette.steel, "厨余垃圾")
	_black_bag_trash_pile(Vector3(96.82, SHOULDER_Y, -22.55), 1, false)
	build_wheeled_trash_bin(Vector3(88.04, SHOULDER_Y, -34.00), PI * 0.5, palette.wheelie_black, palette.wheelie_black, palette.black, palette.steel, "其他垃圾")
	build_wheeled_trash_bin(Vector3(88.04, SHOULDER_Y, -34.68), PI * 0.5, palette.wheelie_green, palette.wheelie_green, palette.black, palette.steel, "厨余垃圾")
	_black_bag_trash_pile(Vector3(88.08, SHOULDER_Y, -35.48), 2, false)
	# Staggered old-style streetlamp utility poles covered in small ads along BOTH shoulders
	var west_poles: Array[Vector3] = [
		Vector3(89.80, SHOULDER_Y, -6.80),
		Vector3(89.80, SHOULDER_Y, -21.15),
		Vector3(89.80, SHOULDER_Y, -33.60),
		Vector3(89.80, SHOULDER_Y, -44.70),
		Vector3(89.80, SHOULDER_Y, -53.70)
	]
	var east_poles: Array[Vector3] = [
		Vector3(95.20, SHOULDER_Y, -12.75),
		Vector3(95.20, SHOULDER_Y, -28.30),
		Vector3(95.20, SHOULDER_Y, -40.30),
		Vector3(95.20, SHOULDER_Y, -50.30)
	]
	for i in range(west_poles.size()):
		_old_street_lamp_pole(west_poles[i], Vector3.RIGHT, i)
	for i in range(east_poles.size()):
		_old_street_lamp_pole(east_poles[i], Vector3.LEFT, i + 4)
	_village_signpost()
	_lane_wall_details(Vector2(88.02, -24.93), 1.0, "共用电表")
	_doorstep_goods(Vector2(96.65, -34.60), 4)
	_lane_clothes(Vector3(88.30, 0.127, -40.40), Vector3(88.32, 0.127, -41.80), 2.13, 1)
	_village_services(west_poles, east_poles)
	finish_section()


func _dining_table(at: Vector3, served: bool, east_west: bool = false) -> void:
	var surface := at + Vector3.UP * 0.71
	if east_west:
		for slat in range(7):
			block(surface + Vector3((slat - 3) * 0.105, 0, 0), Vector3(0.103, 0.040, 0.59), palette.wood)
		for side: float in [-1.0, 1.0]:
			var z := side * 0.241
			bar(at + Vector3(-0.292, 0.044, z), at + Vector3(0.285, 0.690, z), 0.033, palette.black)
			bar(at + Vector3(0.292, 0.044, z), at + Vector3(-0.285, 0.690, z), 0.033, palette.black)
			var stool := at + Vector3(side * 0.67, 0, 0.06 if side < 0.0 else -0.07)
			_plastic_stool(stool, palette.maroon if served else palette.blue)
			solid(stool.x - 0.16, stool.x + 0.16, stool.z - 0.16, stool.z + 0.16)
		if served:
			for i in range(3):
				var dish := surface + Vector3((-1 + i) * 0.19, 0.028, (i % 2 - 0.5) * 0.26)
				tube(dish, dish + Vector3.UP * 0.016, 0.167, palette.washer)
				for j in range(4):
					block(dish + Vector3(0.013 * sin(j), 0.033, (j - 1.5) * 0.029),
						Vector3(0.063, 0.015, 0.036), palette.snack_gold)
			tube(surface + Vector3(0.26, 0.021, -0.18), surface + Vector3(0.26, 0.16, -0.18),
				0.057, palette.green)
		solid(at.x - 0.36, at.x + 0.36, at.z - 0.29, at.z + 0.29)
		return
	for slat in range(7):
		block(surface + Vector3(0, 0, (slat - 3) * 0.105), Vector3(0.59, 0.040, 0.103), palette.wood)
	for side: float in [-1.0, 1.0]:
		var x := side * 0.241
		bar(at + Vector3(x, 0.044, -0.292), at + Vector3(x, 0.690, 0.285), 0.033, palette.black)
		bar(at + Vector3(x, 0.044, 0.292), at + Vector3(x, 0.690, -0.285), 0.033, palette.black)
		var stool := at + Vector3(0.067 if side < 0.0 else -0.09, 0, side * 0.67)
		_plastic_stool(stool, palette.maroon if served else palette.blue)
		solid(stool.x - 0.16, stool.x + 0.16, stool.z - 0.16, stool.z + 0.16)
	if served:
		for i in range(3):
			var dish := surface + Vector3((i % 2 - 0.5) * 0.29, 0.028, (-1 + i) * 0.19)
			tube(dish, dish + Vector3.UP * 0.016, 0.167, palette.washer)
			for j in range(4):
				block(dish + Vector3((j - 1.5) * 0.029, 0.033, 0.013 * sin(j)),
					Vector3(0.036, 0.015, 0.063), palette.snack_gold)
		tube(surface + Vector3(-0.196, 0.021, 0.28), surface + Vector3(-0.196, 0.16, 0.28),
			0.057, palette.green)
	solid(at.x - 0.29, at.x + 0.29, at.z - 0.36, at.z + 0.36)


func _plastic_stool(at: Vector3, paint: String) -> void:
	beveled_panel(at + Vector3.UP * 0.437, Vector3(0.35, 0.055, 0.33), 0.016, paint)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			bar(at + Vector3(x * 0.147, 0.01, z * 0.137), at + Vector3(x * 0.129, 0.425, z * 0.117), 0.049, paint)
		bar(at + Vector3(x * 0.138, 0.20, -0.131), at + Vector3(x * 0.138, 0.20, 0.131), 0.033, paint)


func _tricycle_snack_stall(at: Vector3, yaw: float, banner_text: String, sub_text: String, with_stools: bool) -> void:
	var frame := Basis(Vector3.UP, yaw)
	var xform := Transform3D(frame, at)
	# Rear cargo flatbed & sheet-metal stall cabinet (local -X faces customers on street)
	block(xform * Vector3(0, 0.54, -0.12), Vector3(0.76, 0.44, 1.18), palette.yard_blue, frame)
	block(xform * Vector3(0, 0.79, -0.12), Vector3(0.84, 0.06, 1.26), palette.steel, frame)
	# LPG gas tank tucked underneath
	tube(xform * Vector3(0.08, 0.14, -0.32), xform * Vector3(0.08, 0.48, -0.32), 0.27, palette.blue)
	tube(xform * Vector3(0.08, 0.48, -0.32), xform * Vector3(0.08, 0.56, -0.32), 0.12, palette.steel)
	# Two large rear tricycle wheels on axle
	bar(xform * Vector3(-0.44, 0.28, -0.12), xform * Vector3(0.44, 0.28, -0.12), 0.036, palette.rust)
	for side: float in [-1.0, 1.0]:
		var wheel_c := xform * Vector3(side * 0.43, 0.28, -0.12)
		var w_axis := frame * Vector3(0.028, 0, 0)
		tube(wheel_c - w_axis, wheel_c + w_axis, 0.54, palette.black)
		tube(wheel_c - w_axis * 1.15, wheel_c + w_axis * 1.15, 0.41, palette.steel)
		tube(wheel_c - w_axis * 1.3, wheel_c + w_axis * 1.3, 0.10, palette.rust)
		build_wheel_fender(xform, Vector3(side * 0.43, 0.28, -0.12), 0.305, 0.088, palette.yard_blue)
	# Front bicycle fork, front wheel, frame tube, saddle & handlebars (local +Z is tricycle front)
	var front_hub := xform * Vector3(0, 0.25, 0.92)
	var fw_axis := frame * Vector3(0.026, 0, 0)
	tube(front_hub - fw_axis, front_hub + fw_axis, 0.48, palette.black)
	tube(front_hub - fw_axis * 1.15, front_hub + fw_axis * 1.15, 0.36, palette.steel)
	build_wheel_fender(xform, Vector3(0.0, 0.25, 0.92), 0.275, 0.075, palette.yard_blue)
	var stem_top := xform * Vector3(0, 0.92, 0.72)
	for side: float in [-1.0, 1.0]:
		bar(front_hub + frame * Vector3(side * 0.05, 0, 0), stem_top + frame * Vector3(side * 0.04, -0.14, 0.06), 0.024, palette.rust)
	bar(xform * Vector3(0, 0.36, 0.44), stem_top - Vector3.UP * 0.10, 0.032, palette.rust)
	bar(xform * Vector3(0, 0.78, 0.56), xform * Vector3(0, 0.38, 0.44), 0.030, palette.rust)
	# Saddle & handlebars with black grips
	beveled_panel(xform * Vector3(0, 0.81, 0.54), Vector3(0.16, 0.06, 0.24), 0.02, palette.black, Vector3(0, yaw, 0))
	bar(xform * Vector3(-0.30, 0.94, 0.70), xform * Vector3(0.30, 0.94, 0.70), 0.026, palette.steel)
	for side: float in [-1.0, 1.0]:
		bar(xform * Vector3(side * 0.22, 0.94, 0.70), xform * Vector3(side * 0.32, 0.94, 0.70), 0.038, palette.black)
	# Handlebar bell, rearview mirror & hanging plastic bags on cabinet corner
	block(xform * Vector3(-0.22, 0.97, 0.72), Vector3(0.042, 0.030, 0.042), palette.steel, frame)
	bar(xform * Vector3(0.24, 0.94, 0.70), xform * Vector3(0.27, 1.08, 0.74), 0.012, palette.black)
	block(xform * Vector3(0.27, 1.10, 0.75), Vector3(0.09, 0.065, 0.020), palette.black, frame)
	block(xform * Vector3(-0.39, 0.65, 0.38), Vector3(0.016, 0.18, 0.11), palette.foam_white, frame)
	tube(xform * Vector3(0.26, 0.81, 0.32), xform * Vector3(0.26, 0.97, 0.32), 0.088, palette.steel)
	# Glass sneeze guard, griddle, skewers & condiment bottles on top
	block(xform * Vector3(-0.37, 1.00, -0.12), Vector3(0.024, 0.34, 1.18), palette.glass, frame)
	for gz: float in [-0.70, 0.46]:
		block(xform * Vector3(-0.08, 1.00, gz), Vector3(0.58, 0.34, 0.024), palette.glass, frame)
	# Iron griddle & fried snacks
	block(xform * Vector3(-0.05, 0.84, 0.14), Vector3(0.46, 0.04, 0.42), palette.black, frame)
	block(xform * Vector3(-0.05, 0.87, 0.14), Vector3(0.32, 0.025, 0.28), palette.snack_gold, frame)
	block(xform * Vector3(-0.06, 0.85, -0.38), Vector3(0.44, 0.04, 0.38), palette.steel, frame)
	for i in range(6):
		block(xform * Vector3(-0.18 + (i % 3) * 0.11, 0.90, -0.46 + floori(i / 3.0) * 0.15),
			Vector3(0.06, 0.05, 0.11), palette.snack_gold if i % 2 == 0 else palette.sign_red, frame)
	for b in range(3):
		var bt := xform * Vector3(0.24, 0.88, -0.50 + b * 0.12)
		tube(bt - Vector3.UP * 0.06, bt + Vector3.UP * 0.07, 0.048, [palette.sign_red, palette.oil_amber, palette.washer][b])
	# Canopy poles + pitched striped tarp + warm hanging bulb
	for px: float in [-0.36, 0.36]:
		for pz: float in [-0.70, 0.46]:
			tube(xform * Vector3(px, 0.82, pz), xform * Vector3(px, 1.78, pz), 0.032, palette.rust)
	var roof_basis := frame * Basis(Vector3.BACK, 0.10)
	for stripe in range(5):
		var sz := -0.60 + stripe * 0.24
		block(xform * Vector3(0, 1.80, sz), Vector3(1.04, 0.042, 0.24),
			palette.sign_red if stripe % 2 == 0 else palette.yard_blue, roof_basis)
	var bulb := xform * Vector3(-0.16, 1.66, -0.12)
	tube(xform * Vector3(-0.16, 1.79, -0.12), bulb, 0.012, palette.wire_black)
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.055
	bulb_mesh.height = 0.11
	primitive(bulb_mesh, bulb, palette.warm_lamp)
	_practical_light(bulb - Vector3.UP * 0.08, Color("#ffcb80"), 1.05, 2.75)
	# Customer-facing canopy header banner + upper side menu decal (clear of rear wheel)
	var header := xform * Vector3(-0.39, 1.66, -0.12)
	block(header, Vector3(0.028, 0.22, 1.14), palette.sign_red, frame)
	text_front(banner_text, header + frame * Vector3(-0.022, 0.008, 0), 0.115, Color("#fff2d2"), yaw - PI * 0.5)
	var board := xform * Vector3(-0.41, 0.67, -0.12)
	block(board, Vector3(0.024, 0.18, 0.72), palette.ad_yellow, frame)
	text_front(sub_text, board + frame * Vector3(-0.020, 0.006, 0), 0.088, Color("#7e2d25"), yaw - PI * 0.5)
	if with_stools:
		for sz: float in [-0.45, 0.15]:
			var st := xform * Vector3(-0.82, 0.0, sz)
			_plastic_stool(st, palette.sign_red if sz < 0.0 else palette.blue)
			solid(st.x - 0.17, st.x + 0.17, st.z - 0.17, st.z + 0.17)
	var c0 := xform * Vector3(-0.48, 0.0, -0.80)
	var c1 := xform * Vector3(0.48, 0.0, -0.80)
	var c2 := xform * Vector3(-0.48, 0.0, 1.05)
	var c3 := xform * Vector3(0.48, 0.0, 1.05)
	var min_x := minf(minf(c0.x, c1.x), minf(c2.x, c3.x))
	var max_x := maxf(maxf(c0.x, c1.x), maxf(c2.x, c3.x))
	var min_z := minf(minf(c0.z, c1.z), minf(c2.z, c3.z))
	var max_z := maxf(maxf(c0.z, c1.z), maxf(c2.z, c3.z))
	solid(min_x, max_x, min_z, max_z)


func _black_bag_trash_pile(at: Vector3, variant: int, _with_bin: bool = false) -> void:
	# Dark damp curb stain underneath the garbage mound
	block(at + Vector3(0.02, 0.006, 0.02), Vector3(1.38, 0.008, 1.24), palette.water, Basis(Vector3.UP, float(variant) * 0.7))
	# Mound of jumbo bulging knotted black plastic garbage bags (2 tiers!)
	var bag_mesh := SphereMesh.new()
	bag_mesh.radial_segments = 14
	bag_mesh.rings = 10
	var layouts: Array[Array] = [
		# [offset Vector3, scale Vector3, knot_yaw]
		[Vector3(0.04, 0.22, 0.05), Vector3(0.62, 0.48, 0.56), 0.3],
		[Vector3(0.42, 0.20, -0.10), Vector3(0.56, 0.44, 0.50), 1.4],
		[Vector3(-0.28, 0.19, 0.28), Vector3(0.54, 0.42, 0.48), 2.2],
		[Vector3(0.32, 0.18, 0.30), Vector3(0.48, 0.38, 0.44), 0.9],
		[Vector3(-0.08, 0.18, -0.28), Vector3(0.52, 0.40, 0.46), 2.9],
		[Vector3(-0.34, 0.17, -0.14), Vector3(0.44, 0.36, 0.42), 1.1],
		# Upper tier bags perched & slumped on top
		[Vector3(0.14, 0.50, 0.04), Vector3(0.50, 0.40, 0.46), 1.9],
		[Vector3(-0.12, 0.45, 0.14), Vector3(0.42, 0.35, 0.40), 0.6],
	]
	var rot := Basis(Vector3.UP, float(variant) * 1.1)
	for i in range(layouts.size()):
		var item: Array = layouts[i]
		var pos := at + rot * (item[0] as Vector3)
		var sz := item[1] as Vector3
		var mat: String = palette.black_bag if (i + variant) % 3 != 0 else palette.black_bag_alt
		var main_lobe := primitive(bag_mesh, pos, mat)
		main_lobe.scale = sz
		# Secondary bulging lobe so the bag looks stuffed & irregular, not like a neat ball
		var side_lobe := primitive(bag_mesh, pos + rot * Vector3(sz.x * 0.20, -sz.y * 0.12, sz.z * 0.16), mat)
		side_lobe.scale = sz * Vector3(0.72, 0.68, 0.74)
		# Pinched tied neck + two flared plastic ears sticking out of the knot
		var knot_at := pos + Vector3(0, sz.y * 0.44, 0)
		var knot_basis := Basis(Vector3.UP, float(item[2]))
		block(knot_at, Vector3(0.080, 0.062, 0.080), mat, knot_basis)
		for ear: float in [-1.0, 1.0]:
			var ear_tilt := knot_basis * Basis(Vector3.BACK, ear * 0.48)
			block(knot_at + ear_tilt * Vector3(ear * 0.052, 0.060, 0), Vector3(0.058, 0.105, 0.028), mat, ear_tilt)
	# Two flattened corrugated cardboard sheets spread on the ground beside the black bag heap
	var c1_rot := Basis(Vector3.UP, 0.26 + float(variant) * 0.45)
	var c1_at := at + rot * Vector3(0.30, 0.011, 0.48)
	rounded_block(c1_at, Vector3(0.66, 0.010, 0.48), 0.004, palette.cardboard_sheet, c1_rot)
	block(c1_at + c1_rot * Vector3(0.0, 0.006, 0.0), Vector3(0.64, 0.003, 0.045), palette.yellow, c1_rot)
	var c2_rot := Basis(Vector3.UP, -0.58 + float(variant) * 0.35)
	var c2_at := at + rot * Vector3(-0.34, 0.012, 0.44)
	rounded_block(c2_at, Vector3(0.56, 0.009, 0.40), 0.004, palette.cardboard_sheet, c2_rot)
	# Two rumpled open newspaper sheets lying partly beside/under the cardboard
	var n1_rot := Basis(Vector3.UP, 0.72 + float(variant) * 0.60)
	var n1_at := at + rot * Vector3(0.02, 0.016, 0.56)
	block(n1_at, Vector3(0.42, 0.004, 0.54), palette.newsprint_sheet, n1_rot)
	for li in range(3):
		block(n1_at + n1_rot * Vector3(-0.08 + float(li) * 0.09, 0.003, -0.06 + float(li % 2) * 0.12),
			Vector3(0.065, 0.002, 0.22), palette.patched, n1_rot)
	var n2_rot := Basis(Vector3.UP, -1.05 + float(variant) * 0.50)
	var n2_at := at + rot * Vector3(-0.46, 0.015, 0.14)
	block(n2_at, Vector3(0.38, 0.004, 0.46), palette.newsprint_sheet, n2_rot)
	block(n2_at + n2_rot * Vector3(0.02, 0.003, -0.10), Vector3(0.24, 0.002, 0.055), palette.patched, n2_rot)
	solid(at.x - 0.56, at.x + 0.56, at.z - 0.50, at.z + 0.50)


func _old_street_lamp_pole(at: Vector3, street_dir: Vector3, index: int) -> void:
	var dir := street_dir.normalized()
	var tangent := Vector3(-dir.z, 0.0, dir.x)
	# Weathered tapered concrete utility pole
	var pole_h := 4.95
	var shaft := CylinderMesh.new()
	shaft.bottom_radius = 0.102
	shaft.top_radius = 0.072
	shaft.height = pole_h
	shaft.radial_segments = 12
	primitive(shaft, at + Vector3.UP * (pole_h * 0.5), palette.patched)
	# Base concrete collar + black/yellow warning bands
	tube(at, at + Vector3.UP * 0.24, 0.23, palette.curb)
	for band in range(2):
		tube(at + Vector3.UP * (0.34 + band * 0.22), at + Vector3.UP * (0.44 + band * 0.22), 0.206, palette.black)
	# Steel climbing rungs up the pole
	for step in range(5):
		var sy := 2.35 + step * 0.44
		var side := -1.0 if step % 2 == 0 else 1.0
		bar(at + Vector3.UP * sy + tangent * (side * 0.07), at + Vector3.UP * sy + tangent * (side * 0.16), 0.020, palette.rust)
	# Top horizontal steel cross-arm + ceramic insulators for overhead wires
	var arm_y := pole_h - 0.32
	bar(at + Vector3.UP * arm_y - tangent * 0.48, at + Vector3.UP * arm_y + tangent * 0.48, 0.044, palette.rust)
	for iz: float in [-0.40, -0.15, 0.15, 0.40]:
		tube(at + Vector3.UP * (arm_y + 0.02) + tangent * iz, at + Vector3.UP * (arm_y + 0.12) + tangent * iz, 0.052, palette.washer)
	# Old gooseneck street-lamp arm extending over the street + vintage green-enamel dish shade
	var arm_start := at + dir * 0.08 + Vector3.UP * 4.02
	var arm_mid := at + dir * 0.54 + Vector3.UP * 4.38
	var lamp_tip := at + dir * 1.06 + Vector3.UP * 4.52
	tube(arm_start, arm_mid, 0.040, palette.rust)
	tube(arm_mid, lamp_tip, 0.034, palette.rust)
	bar(at + dir * 0.08 + Vector3.UP * 3.72, arm_mid, 0.022, palette.rust)
	# Dish lampshade & glowing warm old sodium/tungsten bulb
	var shade := CylinderMesh.new()
	shade.top_radius = 0.06
	shade.bottom_radius = 0.22
	shade.height = 0.11
	shade.radial_segments = 14
	primitive(shade, lamp_tip - Vector3.UP * 0.05, palette.enamel_green)
	var bulb := SphereMesh.new()
	bulb.radius = 0.068
	bulb.height = 0.136
	primitive(bulb, lamp_tip - Vector3.UP * 0.12, palette.sodium_lamp)
	var down_aim := (dir * 0.22 + Vector3.DOWN).normalized()
	var up_hint := Vector3.RIGHT if absf(dir.x) < 0.5 else Vector3.BACK
	_add_night_spot(lamp_tip - Vector3.UP * 0.14, Basis.looking_at(down_aim, up_hint),
		Color("#ffc052"), 2.45, 12.2, 64.0)
	# Plastered small ads ("牛皮癣"小广告) all around eye level on the pole!
	_small_ads_on_pole(at, index, 0.095)
	solid(at.x - 0.13, at.x + 0.13, at.z - 0.13, at.z + 0.13)


func _small_ads_on_pole(pole_base: Vector3, seed_idx: int, pole_radius: float = 0.095) -> void:
	var ad_colors: Array[String] = [palette.paper, palette.ad_yellow, palette.ad_pink, palette.ad_blue]
	var texts: Array[String] = ["通下水道", "专业开锁", "办证刻章", "高价回收", "单间出租", "修漏水", "收旧空调"]
	var count := 12 if pole_radius > 0.07 else 8
	var width_scale := clampf(pole_radius / 0.095, 0.62, 1.0)
	for i in range(count):
		var angle := float(i) * 1.18 + float(seed_idx) * 0.7
		var y := 0.88 + float(i) * 0.11 + sin(float(seed_idx + i) * 1.9) * 0.03
		var radius := pole_radius + 0.004 + float(i % 3) * 0.002
		var pos := pole_base + Vector3(cos(angle) * radius, y, sin(angle) * radius)
		var yaw := atan2(cos(angle), sin(angle))
		var tilt := Basis(Vector3.UP, yaw).rotated(Vector3(sin(yaw), 0, cos(yaw)), sin(float(i * 3 + seed_idx)) * 0.14)
		var w := (0.092 + (i % 3) * 0.014) * width_scale
		var h := 0.092 + ((i + seed_idx) % 3) * 0.022
		block(pos, Vector3(w, h, 0.006), ad_colors[(i + seed_idx) % ad_colors.size()], tilt)
		if i % 3 == 0:
			var label_pos := pole_base + Vector3(cos(angle) * (radius + 0.006), y, sin(angle) * (radius + 0.006))
			text_front(texts[(i + seed_idx) % texts.size()], label_pos, 0.019 * width_scale, Color("#4a302b"), yaw)


func _village_signpost() -> void:
	var pole := Vector3(89.47, SHOULDER_Y, -5.80)
	tube(pole, pole + Vector3.UP * 3.49, 0.084, palette.steel)
	var sign := pole + Vector3(0.39, 2.96, 0.017)
	beveled_panel(sign, Vector3(0.97, 0.36, 0.074), 0.019, palette.blue)
	text_front("东巷", sign + Vector3(0, 0.01, 0.052), 0.24, Color("#e8dfc9"))
	_small_ads_on_pole(pole - Vector3.UP * 0.10, 9, 0.044)
	solid(pole.x - 0.045, pole.x + 0.045, pole.z - 0.045, pole.z + 0.045)
	var way := Vector3(88.01, 2.91, -15.61)
	beveled_panel(way, Vector3(1.37, 0.31, 0.074), 0.017, palette.green)
	text_front("← 东巷西支巷", way + Vector3(0, 0.01, 0.049), 0.155, Color("#e5dfcf"))


func _village_services(west_poles: Array[Vector3], east_poles: Array[Vector3]) -> void:
	# Dense overhead cable bundles along West poles, East poles, and spiderweb cross-alley spans
	var top_h := 4.58
	for i in range(1, west_poles.size()):
		_service_span(west_poles[i - 1] + Vector3.UP * top_h, west_poles[i] + Vector3.UP * top_h, 0.38, 4)
	for i in range(1, east_poles.size()):
		_service_span(east_poles[i - 1] + Vector3.UP * top_h, east_poles[i] + Vector3.UP * top_h, 0.40, 4)
	# Cross-alley zigzag spans & house drops
	_service_span(west_poles[0] + Vector3.UP * (top_h - 0.18), east_poles[0] + Vector3.UP * top_h, 0.32, 3)
	_service_span(west_poles[1] + Vector3.UP * top_h, east_poles[0] + Vector3.UP * (top_h - 0.20), 0.36, 3)
	_service_span(west_poles[1] + Vector3.UP * (top_h - 0.14), east_poles[1] + Vector3.UP * top_h, 0.38, 3)
	_service_span(west_poles[2] + Vector3.UP * top_h, east_poles[1] + Vector3.UP * (top_h - 0.18), 0.34, 3)
	_service_span(west_poles[2] + Vector3.UP * (top_h - 0.18), east_poles[2] + Vector3.UP * top_h, 0.36, 3)
	_service_span(west_poles[3] + Vector3.UP * top_h, east_poles[2] + Vector3.UP * (top_h - 0.14), 0.34, 3)
	if east_poles.size() > 3:
		_service_span(west_poles[3] + Vector3.UP * (top_h - 0.16), east_poles[3] + Vector3.UP * top_h, 0.34, 3)
	if west_poles.size() > 4 and east_poles.size() > 3:
		_service_span(west_poles[4] + Vector3.UP * top_h, east_poles[3] + Vector3.UP * (top_h - 0.14), 0.34, 3)
	# Irregular mid-height feeder drops from poles onto building walls and roof edges
	for i in range(west_poles.size()):
		var p := west_poles[i]
		_service_span(p + Vector3.UP * (top_h - 0.28), p + Vector3(-1.35, 2.55 + float(i % 3) * 0.45, -0.55 + sin(float(i)) * 0.4), 0.24, 2)
		_service_span(p + Vector3.UP * (top_h - 0.95), p + Vector3(-2.10, 2.25 + float((i + 1) % 3) * 0.35, 0.65), 0.20, 1)
	for i in range(east_poles.size()):
		var p := east_poles[i]
		_service_span(p + Vector3.UP * (top_h - 0.28), p + Vector3(1.55, 2.75 + float(i % 3) * 0.40, 0.45 + cos(float(i)) * 0.35), 0.22, 2)
		_service_span(p + Vector3.UP * (top_h - 0.90), p + Vector3(2.25, 2.35 + float((i + 1) % 3) * 0.35, -0.75), 0.26, 1)


func _service_span(from: Vector3, to: Vector3, sag: float, strands: int = 3) -> void:
	for s in range(strands):
		var offset := Vector3(0.035 * (s - strands * 0.5), -0.048 * s, 0.025 * (s % 2))
		var extra_sag := sag + float(s) * 0.055
		var previous := from + offset
		for i in range(1, 11):
			var t := float(i) / 10.0
			var point := from.lerp(to, t) + offset - Vector3.UP * (4.0 * extra_sag * t * (1.0 - t))
			tube(previous, point, 0.013 if s == 0 else 0.009, palette.wire_black)
			previous = point


func _market_chess_table() -> void:
	begin_section(self, "MarketChessTable")
	var table := Layout.CHESS_TABLE
	var at := Vector3(table.x, 0.15, table.y)
	var top := at + Vector3.UP * 0.69
	block(top, Vector3(0.65, 0.059, 0.62), palette.wood)
	for x: float in [-0.255, 0.255]:
		for z: float in [-0.23, 0.23]:
			bar(at + Vector3(x, 0.02, z), top + Vector3(x, -0.034, z), 0.054, palette.rust)
		bar(at + Vector3(x, 0.28, -0.23), at + Vector3(x, 0.28, 0.23), 0.035, palette.rust)
	for side: float in [-1.0, 1.0]:
		var stool := at + Vector3.BACK * side * Layout.CHESS_SEAT_DISTANCE
		_plastic_stool(stool, palette.blue if side < 0.0 else palette.maroon)
		solid(stool.x - 0.17, stool.x + 0.17, stool.z - 0.17, stool.z + 0.17)
	solid(at.x - 0.32, at.x + 0.32, at.z - 0.31, at.z + 0.31)
	var board := top + Vector3.UP * 0.039
	var spacing := 0.052
	block(board, Vector3(0.493, 0.018, 0.543), palette.paper)
	for line in range(10):
		block(board + Vector3(0, 0.011, (line - 4.5) * spacing), Vector3(8.0 * spacing, 0.003, 0.003), palette.shadow)
	for line in range(9):
		var x := (line - 4.0) * spacing
		if line in [0, 8]:
			block(board + Vector3(x, 0.011, 0), Vector3(0.003, 0.003, 9.0 * spacing), palette.shadow)
		else:
			for side: float in [-1.0, 1.0]:
				block(board + Vector3(x, 0.011, side * spacing * 2.5), Vector3(0.003, 0.003, 4.0 * spacing), palette.shadow)
	for side: float in [-1.0, 1.0]:
		var sign := text_front("楚河" if side < 0.0 else "汉界", board + Vector3(side * 0.108, 0.014, 0),
			0.020, Color("#635047"))
		sign.rotation.x = -PI * 0.5
	var top_pieces := [[0, 0, "車"], [2, 0, "象"], [3, 0, "士"], [4, 0, "將"], [5, 0, "士"],
		[7, 0, "馬"], [4, 2, "砲"], [7, 2, "砲"], [0, 3, "卒"], [6, 4, "卒"], [8, 3, "卒"]]
	var bottom_pieces := [[0, 9, "俥"], [2, 9, "相"], [3, 9, "仕"], [4, 9, "帥"], [5, 9, "仕"],
		[1, 7, "炮"], [7, 7, "炮"], [8, 6, "兵"], [4, 5, "兵"], [2, 6, "兵"], [6, 8, "傌"]]
	for side in range(2):
		var pieces := top_pieces if side == 0 else bottom_pieces
		for piece: Array in pieces:
			var slot := board + Vector3((piece[0] - 4.0) * spacing, 0.011, (piece[1] - 4.5) * spacing)
			tube(slot, slot + Vector3.UP * 0.014, 0.041, palette.wood)
			tube(slot + Vector3.UP * 0.013, slot + Vector3.UP * 0.016, 0.033, palette.plaster)
			var mark := text_front(piece[2], slot + Vector3.UP * 0.018, 0.024, Color("#665548") if side == 0 else Color("#8d453d"))
			mark.rotation.x = -PI * 0.5
	finish_section()


func _bungalow_avenue_district(parent: Node3D) -> void:
	# Bustling urban-village street frontages lining BOTH sides of 东巷平房区 (x = 66.1 .. 121.8)
	var north_facing_south := 0.0
	var south_facing_north := PI
	var avenue_shops: Array[Array] = [
		# [pos, size(width, depth), yaw, Front, Roof, wall_style, floors, custom_title, add_side_box]
		# North-West side (varied 1-4F heights between Xinghua crossroads and Dongxiang entrance)
		[Vector2(68.35, -6.60), Vector2(4.40, 5.40), north_facing_south, Front.GROCERY, Roof.TILES, 1, 1, "旺角小便利店", false],
		[Vector2(72.85, -6.60), Vector2(4.50, 5.50), north_facing_south, Front.SNACK_SHOP, Roof.CONCRETE, 4, 3, "兰州拉面·小吃", false],
		[Vector2(77.15, -6.60), Vector2(4.00, 5.40), north_facing_south, Front.SALON, Roof.UPPER_ROOM, 0, 1, "-", false],
		[Vector2(81.50, -6.60), Vector2(4.50, 5.50), north_facing_south, Front.MASSAGE, Roof.CONCRETE, 5, 4, "-", false],
		# North-East side (varied 1-4F heights east of Dongxiang entrance)
		[Vector2(104.65, -6.60), Vector2(4.00, 5.20), north_facing_south, Front.MINI_BOUTIQUE, Roof.LEAN_TO, 2, 2, "平价小女装", true],
		[Vector2(109.20, -6.60), Vector2(5.00, 5.40), north_facing_south, Front.GRAIN_OIL, Roof.TILES, 1, 1, "顺发粮油店", false],
		[Vector2(114.00, -6.60), Vector2(4.50, 5.30), north_facing_south, Front.INN, Roof.CONCRETE, 5, 4, "金鑫小旅馆", false],
		[Vector2(119.05, -6.60), Vector2(5.50, 5.40), north_facing_south, Front.VEG_WAREHOUSE, Roof.UPPER_ROOM, 4, 2, "鲜蔬食品仓库", false],
		# South-East side (varied 1-2F low profiles keeping FollowCamera sightline clear!)
		[Vector2(94.10, 17.05), Vector2(4.90, 5.20), south_facing_north, Front.SNACK_SHOP, Roof.TILES, 3, 1, "兴旺小吃店", true],
		[Vector2(98.65, 17.05), Vector2(4.10, 5.10), south_facing_north, Front.SALON, Roof.UPPER_ROOM, 1, 1, "-", false],
		[Vector2(103.00, 17.05), Vector2(4.50, 5.15), south_facing_north, Front.MASSAGE, Roof.CONCRETE, 2, 1, "-", false],
		[Vector2(107.35, 17.05), Vector2(4.10, 5.10), south_facing_north, Front.MINI_BOUTIQUE, Roof.LEAN_TO, 0, 2, "欣欣小女装", true],
		[Vector2(112.00, 17.05), Vector2(5.10, 5.20), south_facing_north, Front.GROCERY, Roof.TILES, 4, 1, "顺心小便利店", true],
		[Vector2(117.10, 17.05), Vector2(5.00, 5.25), south_facing_north, Front.INN, Roof.CONCRETE, 3, 2, "宏达小旅馆", false],
	]
	for i in range(avenue_shops.size()):
		var shop: Array = avenue_shops[i]
		begin_section(parent, "BungalowShop%02d" % (i + 1))
		section.position = Vector3((shop[0] as Vector2).x, 0.0, (shop[0] as Vector2).y)
		section.rotation.y = float(shop[2])
		_row_building(shop[1] as Vector2, shop[3] as Front, shop[4] as Roof,
			int(shop[5]), int(shop[6]), i + 20, shop[7] as String, bool(shop[8]), false)
		finish_section()
	_bungalow_avenue_props(parent)


func _bungalow_avenue_props(parent: Node3D) -> void:
	begin_section(parent, "BungalowAvenueProps")
	var walk_y := 0.15
	# Poured concrete forecourt apron linking South sidewalk (z = 15.85) to South bungalow shopfronts (z = 17.05)
	span(90.80, 120.90, 0.06, walk_y, 15.82, 17.20, palette.margin)
	# Outdoor eatery dining tables hugging North-West & South-East snack shops
	var nw_table := Layout.BUNGALOW_DINING_NW
	_dining_table(Vector3(nw_table.x, walk_y, nw_table.y), true, true)
	var se_table := Layout.BUNGALOW_DINING_SE
	_dining_table(Vector3(se_table.x, walk_y, se_table.y), true, true)
	# Three tricycle/pushcart street-food stalls along North & South curbs (banners facing South toward FollowCamera!)
	_tricycle_snack_stall(Vector3(72.20, walk_y, -1.08), PI * 0.5, "铁板鱿鱼·烤肠", "现烤现卖", false)
	for stool_z: float in [-0.90, -1.36]:
		var st := Vector3(70.98, walk_y, stool_z)
		_plastic_stool(st, palette.sign_red if stool_z > -1.1 else palette.blue)
		solid(st.x - 0.17, st.x + 0.17, st.z - 0.17, st.z + 0.17)
	_tricycle_snack_stall(Vector3(105.80, walk_y, -1.08), PI * 0.5, "卤味鸭脖·凉皮", "5元起", false)
	for stool_z: float in [-0.90, -1.36]:
		var st := Vector3(104.58, walk_y, stool_z)
		_plastic_stool(st, palette.blue if stool_z > -1.1 else palette.sign_red)
		solid(st.x - 0.17, st.x + 0.17, st.z - 0.17, st.z + 0.17)
	_tricycle_snack_stall(Vector3(95.00, walk_y, 10.75), PI * 0.5, "麻辣烫·关东煮", "热乎现煮", true)
	# Three bungalow refuse corners placed cleanly in blank gaps (2 wheeled bins + black bag mound + flat cardboard & newspapers)
	build_wheeled_trash_bin(Vector3(84.55, walk_y, -5.95), 0.0, palette.wheelie_black, palette.wheelie_black, palette.black, palette.steel, "其他垃圾")
	build_wheeled_trash_bin(Vector3(85.23, walk_y, -5.95), 0.0, palette.wheelie_green, palette.wheelie_green, palette.black, palette.steel, "厨余垃圾")
	_black_bag_trash_pile(Vector3(86.05, walk_y, -5.85), 4, false)
	build_wheeled_trash_bin(Vector3(122.25, walk_y, -5.95), 0.0, palette.wheelie_black, palette.wheelie_black, palette.black, palette.steel, "其他垃圾")
	build_wheeled_trash_bin(Vector3(122.93, walk_y, -5.95), 0.0, palette.wheelie_green, palette.wheelie_green, palette.black, palette.steel, "厨余垃圾")
	_black_bag_trash_pile(Vector3(123.75, walk_y, -5.85), 5, false)
	build_wheeled_trash_bin(Vector3(120.10, walk_y, 16.28), PI, palette.wheelie_black, palette.wheelie_black, palette.black, palette.steel, "其他垃圾")
	build_wheeled_trash_bin(Vector3(120.78, walk_y, 16.28), PI, palette.wheelie_green, palette.wheelie_green, palette.black, palette.steel, "厨余垃圾")
	_black_bag_trash_pile(Vector3(121.62, walk_y, 16.18), 6, false)
	# Old-style concrete utility streetlamp poles plastered with small ads along BOTH curbs
	var north_poles: Array[Vector3] = [
		Vector3(68.00, walk_y, -0.45),
		Vector3(77.80, walk_y, -0.45),
		Vector3(87.00, walk_y, -0.45),
		Vector3(100.60, walk_y, -0.45),
		Vector3(110.00, walk_y, -0.45),
		Vector3(119.00, walk_y, -0.45),
	]
	var south_poles: Array[Vector3] = [
		Vector3(72.40, walk_y, 9.35),
		Vector3(83.00, walk_y, 9.35),
		Vector3(98.20, walk_y, 9.35),
		Vector3(108.00, walk_y, 9.35),
		Vector3(117.80, walk_y, 9.35),
	]
	for i in range(north_poles.size()):
		_old_street_lamp_pole(north_poles[i], Vector3.BACK, 10 + i)
	for i in range(south_poles.size()):
		_old_street_lamp_pole(south_poles[i], Vector3.FORWARD, 20 + i)
	# Dense overhead cable bundles along North poles, South poles, building feeder drops & slim cross-road spans
	var top_h := 4.48
	for i in range(1, north_poles.size()):
		_service_span(north_poles[i - 1] + Vector3.UP * top_h, north_poles[i] + Vector3.UP * top_h, 0.34, 4)
	for i in range(1, south_poles.size()):
		_service_span(south_poles[i - 1] + Vector3.UP * top_h, south_poles[i] + Vector3.UP * top_h, 0.34, 4)
	# Feeder drops from poles to building eaves
	for p: Vector3 in north_poles:
		if p.x < 85.0 or p.x > 100.0:
			_service_span(p + Vector3.UP * (top_h - 0.22), Vector3(p.x + 0.65, 3.00, -6.45), 0.20, 2)
	for p: Vector3 in south_poles:
		if p.x > 91.5:
			_service_span(p + Vector3.UP * (top_h - 0.22), Vector3(p.x - 0.55, 2.85, 16.90), 0.20, 2)
	# Cross-avenue cables connecting North & South utility lines
	_service_span(north_poles[0] + Vector3.UP * (top_h + 0.05), south_poles[0] + Vector3.UP * (top_h + 0.05), 0.22, 2)
	_service_span(north_poles[1] + Vector3.UP * (top_h + 0.05), south_poles[1] + Vector3.UP * (top_h + 0.05), 0.22, 2)
	_service_span(north_poles[3] + Vector3.UP * (top_h + 0.05), south_poles[2] + Vector3.UP * (top_h + 0.05), 0.22, 2)
	_service_span(north_poles[5] + Vector3.UP * (top_h + 0.05), south_poles[4] + Vector3.UP * (top_h + 0.05), 0.22, 2)
	finish_section()


func _west_lane_village_block(parent: Node3D) -> void:
	# Replaces the old open produce market behind 东巷平房区 with 2-story urban-village
	# buildings matching Dongxiang: closed roller shutter, vegetable shop, live-fish shop,
	# convenience store, plus a 2-story rear residential row preserving the chess courtyard.
	var buildings: Array[Array] = [
		# [name, pos, size(width, depth), yaw, Front, Roof, wall_style, floors, title, side_box]
		["WestLaneShop01", Vector2(67.95, -17.35), Vector2(4.15, 5.40), 0.0, Front.CLOSED_SHUTTER, Roof.CONCRETE, 4, 3, "", false],
		["WestLaneShop02", Vector2(72.30, -17.35), Vector2(4.50, 5.50), 0.0, Front.VEG_SHOP, Roof.TILES, 1, 1, "鲜蔬门店", false],
		["WestLaneShop03", Vector2(76.85, -17.35), Vector2(4.50, 5.45), 0.0, Front.FISH_SHOP, Roof.LEAN_TO, 5, 2, "鲜鱼水产", false],
		["WestLaneShop04", Vector2(81.45, -17.35), Vector2(4.60, 5.40), 0.0, Front.GROCERY, Roof.CONCRETE, 0, 3, "兴华便利店", true],
		["WestLaneBack01", Vector2(69.00, -27.10), Vector2(6.10, 5.20), 0.0, Front.HOME, Roof.TILES, 1, 3, "", false],
		["WestLaneBack02", Vector2(75.20, -27.10), Vector2(6.15, 5.20), 0.0, Front.STAIR, Roof.UPPER_ROOM, 4, 2, "", false],
	]
	for i in range(buildings.size()):
		var b: Array = buildings[i]
		begin_section(parent, b[0] as String)
		section.position = Vector3((b[1] as Vector2).x, 0.0, (b[1] as Vector2).y)
		section.rotation.y = float(b[3])
		_row_building(b[2] as Vector2, b[4] as Front, b[5] as Roof,
			int(b[6]), int(b[7]), i + 40, b[8] as String, bool(b[9]), false)
		finish_section()
	begin_section(parent, "WestLaneProps")
	# Granite curbstone framing the widened 1.71m North sidewalk along MARKET_LANE.
	emit_curb_run(65.53, 87.48, MARKET_LANE.position.y - 0.18, MARKET_LANE.position.y,
		ROAD_Y - 0.02, 0.160, 1.0, true, palette.curb, false, false)
	# Concrete shoulder linking MARKET_LANE south edge (-13.27) to rear wall of NW bungalow shops (-12.00)
	span(65.53, 87.55, 0.055, ROAD_Y, -13.27, -11.98, palette.margin)
	# Three weathered streetlamp poles along West Lane + two along each inner residential back alley
	var lane_poles: Array[Vector3] = [
		Vector3(66.05, ROAD_Y, -13.02),
		Vector3(74.80, ROAD_Y, -13.02),
		Vector3(82.80, ROAD_Y, -13.02),
	]
	for i in range(lane_poles.size()):
		_old_street_lamp_pole(lane_poles[i], Vector3.FORWARD, 32 + i)
	var top_h := 4.52
	for i in range(1, lane_poles.size()):
		_service_span(lane_poles[i - 1] + Vector3.UP * top_h, lane_poles[i] + Vector3.UP * top_h, 0.34, 3)
	_service_span(lane_poles.back() + Vector3.UP * top_h, Vector3(89.80, SHOULDER_Y + top_h, -21.15), 0.36, 3)
	for p: Vector3 in lane_poles:
		if p.x < 83.5:
			_service_span(p + Vector3.UP * (top_h - 0.24), Vector3(p.x + 0.55, 3.02, -17.20), 0.18, 2)
	var inner_poles: Array[Vector3] = [
		Vector3(66.20, 0.15, -23.05),
		Vector3(78.00, 0.15, -23.05),
		Vector3(93.90, 0.08, 23.62),
		Vector3(106.90, 0.08, 23.62),
	]
	for i in range(inner_poles.size()):
		_old_street_lamp_pole(inner_poles[i], Vector3.BACK if i >= 2 else Vector3.FORWARD, 36 + i)
	_service_span(inner_poles[0] + Vector3.UP * top_h, inner_poles[1] + Vector3.UP * top_h, 0.32, 2)
	_service_span(inner_poles[2] + Vector3.UP * top_h, inner_poles[3] + Vector3.UP * top_h, 0.32, 2)
	# Clothesline strung across the quiet inner alley between front & rear 2-story buildings
	_lane_clothes(Vector3(68.00, 0.15, -26.90), Vector3(70.40, 0.15, -26.90), 2.15, 2)
	finish_section()
