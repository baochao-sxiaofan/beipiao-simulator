extends Node3D

const NPC = preload("res://street/street_npc.gd")
const Furniture = preload("res://street/street_furniture.gd")
const Layout = preload("res://street/street_layout.gd")

const STREET_TRAFFIC := Vector2(-69.0, Layout.ROAD_END_EAST - 0.65)
const BRANCH_TRAFFIC := Vector2(Layout.BRANCH_END_NORTH + 0.65, Layout.BRANCH_END_SOUTH - 0.65)
const CAR_HALF_SIZE := Vector2(2.17, 0.94)
const CAR_BRAKE := 5.8
const ROUTE_CELL := 0.28
const ROUTE_WEST := -214
const ROUTE_EAST := 431
const PEDESTRIAN_RADIUS := 0.17

class Pedestrian:
	var actor: NPC
	var path: Curve2D
	var progress: float
	var pace: float
	var side: float
	var pending_motion := Vector2.ZERO
	var pending_delta := 0.0


class Car:
	var body: Node3D
	var wheels: Array[Node3D] = []
	var east_west := true
	var heading: float
	var cruise: float
	var speed: float
	var clearance: float

	func position_along() -> float:
		return body.position.x if east_west else body.position.z

	func position_across() -> float:
		return body.position.z if east_west else body.position.x

	func move_along(distance: float) -> void:
		if east_west:
			body.position.x = wrapf(body.position.x + distance, STREET_TRAFFIC.x, STREET_TRAFFIC.y)
		else:
			body.position.z = wrapf(body.position.z + distance, BRANCH_TRAFFIC.x, BRANCH_TRAFFIC.y)


var clerks: Array[NPC] = []
var walkers: Array[Pedestrian] = []
var cars: Array[Car] = []
var hotpot_diners: Array[NPC] = []
var _hotpot_table_groups: Array[Array] = []
var _last_diner_roll_key := -1
var _session_diner_seed := int(Time.get_unix_time_from_system())
var walkable: Callable
var surface_height: Callable
var elapsed := 0.0
var anim_tick := 0


func populate(furniture: Furniture, clear_ground: Callable, ground_height: Callable) -> void:
	walkable = clear_ground
	surface_height = ground_height
	_staff("MixueClerk", NPC.Role.TEA_CLERK, Vector3(-21.06, 0.23, -6.57), 0.12,
		"#ded4c1", "#515452", Vector3(0.98, 0.94, 0.98))
	_staff("WallacePromoter", NPC.Role.PROMOTER, Vector3(23.73, 0.15, -5.23), -0.38,
		"#98554d", "#474943", Vector3(1.01, 0.98, 0.99))
	_staff("RealtyAgent", NPC.Role.REALTY_AGENT, Vector3(-34.61, 0.15, -5.36), 0.28,
		"#d8d3c6", "#35383e", Vector3(0.99, 0.98, 0.98))
	_staff("ClothingClerk", NPC.Role.BOUTIQUE_CLERK, Vector3(13.45, 0.15, -5.36), 0.10,
		"#45413d", "#393736", Vector3(0.94, 0.96, 0.97))
	_staff("NoodleOwner", NPC.Role.NOODLE_OWNER, Vector3(-7.45, 0.216, -7.43), 0.05,
		"#746d63", "#4e4b45", Vector3(1.03, 0.98, 1.01))
	_staff("DumplingOwner", NPC.Role.VENDOR, Vector3(7.80, 0.22, -7.25), 0.02,
		"#8c6d63", "#4c4a48", Vector3(0.96, 0.95, 0.96))
	_staff("RiceBowlOwner", NPC.Role.NOODLE_OWNER, Vector3(41.00, 0.22, -7.25), -0.04,
		"#646d70", "#494d4c", Vector3(1.00, 0.97, 0.99))
	_staff("GrainOilOwner", NPC.Role.NOODLE_OWNER, Vector3(87.15, 0.17, -36.80), PI * 0.5,
		"#7c7361", "#4b4b48", Vector3(0.99, 0.96, 0.99))
	_staff("BungalowGrainOwner", NPC.Role.NOODLE_OWNER, Vector3(108.95, 0.17, -7.05), 0.0,
		"#6e7063", "#4e4c46", Vector3(0.98, 0.96, 0.98))
	_staff("VegShopOwner", NPC.Role.VENDOR, Vector3(72.42, 0.17, -18.20), 0.0,
		"#5c6f59", "#494b4a", Vector3(0.95, 0.94, 0.96))
	_staff("FishShopOwner", NPC.Role.NOODLE_OWNER, Vector3(77.16, 0.17, -18.25), 0.0,
		"#4d606c", "#3e4246", Vector3(1.01, 0.97, 0.99))
	_staff("LaneGroceryOwner", NPC.Role.NOODLE_OWNER, Vector3(81.35, 0.17, -18.15), 0.0,
		"#7e7262", "#4a4c4f", Vector3(0.97, 0.96, 0.98))
	_staff("RoastCartVendor", NPC.Role.VENDOR, Furniture.ROAST_CART + Vector3(-0.81, 0, -0.83), -0.11,
		"#766074", "#665a56", Vector3(0.97, 0.87, 0.98))
	_village_people()
	_chess_players()
	_wenming_people()

	var north := _sidewalk_route(-3.35, Vector2i(-20, -8))
	var north_return := _sidewalk_route(-4.85, Vector2i(-20, -8), north)
	var south := _sidewalk_route(12.25, Vector2i(39, 55))
	if north.get_point_count() > 1:
		for i in range(7):
			_pedestrian(north, 0.048 + i * 0.143, i if i < 5 else i + 8, 1.54 + (i % 3) * 0.09)
	if north_return.get_point_count() > 1:
		for i in range(7):
			_pedestrian(north_return, 0.102 + i * 0.141, i + 5 if i < 5 else i + 10, 1.42 + (i % 3) * 0.08)
	if south.get_point_count() > 1:
		for i in range(4):
			_pedestrian(south, 0.138 + i * 0.241, i + 10 if i < 3 else 17, 1.38 + i * 0.10)

	var colors := ["#a09b8f", "#746d65", "#696b78", "#8b9385", "#b4aea1", "#73655f", "#859086", "#92857e", "#aaa49b", "#697477"]
	for i in range(colors.size()):
		var car := Car.new()
		car.east_west = i < 6
		car.heading = 1.0 if i in [0, 1, 2, 6, 7] else -1.0
		car.cruise = (7.05 if car.east_west else 5.80) + (i % 3) * 0.38
		car.speed = car.cruise
		car.body = furniture.make_traffic_car(self, "TrafficCar%d" % (i + 1), Color(colors[i]), car.wheels)
		car.body.rotation.y = (0.0 if car.heading > 0.0 else PI) if car.east_west else (-car.heading * PI * 0.5)
		car.body.scale.y = [0.98, 1.10, 0.93][i % 3]
		var start: float = [-44.0, -1.5, 38.5, -51.8, -12.4, 81.2, -18.0, -49.6, 22.6, 50.7][i]
		if car.east_west:
			car.body.position = Vector3(start, 0.015, 5.56 if car.heading > 0.0 else 2.26)
		else:
			var lane_x := Layout.JUNCTION_WEST + 2.19 if car.heading > 0.0 else Layout.JUNCTION_EAST - 2.19
			car.body.position = Vector3(lane_x, 0.015, start)
		cars.append(car)


func _staff(title: String, role: NPC.Role, at: Vector3, yaw: float, jacket: String, pants: String,
		size: Vector3) -> void:
	var actor := NPC.new()
	actor.name = title
	actor.role = role
	actor.outfit = jacket
	actor.trousers = pants
	actor.long_hair = role in [NPC.Role.BOUTIQUE_CLERK, NPC.Role.FLORIST, NPC.Role.PHONE, NPC.Role.STREET_WOMAN, NPC.Role.ROOM_WOMAN, NPC.Role.QIAO_YA]
	actor.young_woman = actor.long_hair
	actor.tied_hair = role == NPC.Role.PHONE
	actor.wears_skirt = role in [NPC.Role.STREET_WOMAN, NPC.Role.ROOM_WOMAN]
	match role:
		NPC.Role.TEA_CLERK:
			actor.avatar_model = NPC.Avatar.Model.YANG_ZIWEN
		NPC.Role.PROMOTER:
			actor.avatar_model = NPC.Avatar.Model.MAN_2
		NPC.Role.BOUTIQUE_CLERK:
			actor.avatar_model = NPC.Avatar.Model.WOMAN_3
		NPC.Role.REALTY_AGENT:
			actor.avatar_model = NPC.Avatar.Model.MAN_2
			actor.avatar_age = NPC.Avatar.Age.YOUNG_ADULT
		NPC.Role.FLORIST:
			actor.avatar_model = NPC.Avatar.Model.WOMAN_1
			actor.avatar_age = NPC.Avatar.Age.YOUNG_ADULT
		NPC.Role.QIAO_YA:
			actor.avatar_model = NPC.Avatar.Model.QIAO_YA
		NPC.Role.STREET_WOMAN:
			actor.avatar_model = NPC.Avatar.Model.WOMAN_1 if yaw < 1.2 else NPC.Avatar.Model.WOMAN_3
			actor.carries_bag = true
			if title == "VillageStreetWomanInn":
				actor.avatar_age = NPC.Avatar.Age.MIDDLE_AGED
		NPC.Role.ROOM_WOMAN:
			var room_models := [NPC.Avatar.Model.WOMAN_1, NPC.Avatar.Model.WOMAN_2, NPC.Avatar.Model.WOMAN_3]
			actor.avatar_model = room_models[clerks.size() % room_models.size()]
		NPC.Role.PHONE:
			actor.avatar_model = NPC.Avatar.Model.WOMAN_2
			actor.avatar_age = NPC.Avatar.Age.MIDDLE_AGED
		NPC.Role.VENDOR:
			actor.avatar_model = NPC.Avatar.Model.WOMAN_3
			actor.avatar_age = NPC.Avatar.Age.ELDERLY
			actor.young_woman = true
		NPC.Role.CHESS:
			actor.avatar_model = NPC.Avatar.Model.MAN_2 if yaw < 1.0 else NPC.Avatar.Model.MAN_3
			actor.avatar_age = NPC.Avatar.Age.ELDERLY
		_:
			actor.avatar_model = NPC.Avatar.Model.MAN_3 if yaw < 1.0 else NPC.Avatar.Model.MAN_2
			actor.avatar_age = NPC.Avatar.Age.MIDDLE_AGED
	if role == NPC.Role.VENDOR:
		actor.hair_color = "#8b867f"
		actor.skin_color = "#a08873"
	elif role == NPC.Role.PROMOTER:
		actor.skin_color = "#b59982"
	actor.position = at
	actor.rotation.y = yaw
	actor.scale = size
	add_child(actor)
	actor.work(clerks.size() * 0.76)
	clerks.append(actor)


func _village_people() -> void:
	var cook := Layout.VILLAGE_GRILL_COOK
	_staff("VillageGrillCook", NPC.Role.GRILL_COOK, Vector3(cook.x, surface_height.call(cook), cook.y),
		-PI * 0.5, "#777a6c", "#534d44", Vector3(1.02, 1.0, 0.98))
	var stall_vendor := Layout.VILLAGE_STALL_VENDOR
	_staff("VillageSnackStallVendor", NPC.Role.VENDOR,
		Vector3(stall_vendor.x, surface_height.call(stall_vendor), stall_vendor.y),
		-1.75, "#6b6659", "#4f5054", Vector3(0.96, 0.94, 0.97))
	var woman_a := Layout.VILLAGE_STREET_WOMAN_A
	_staff("VillageStreetWomanSalon", NPC.Role.QIAO_YA,
		Vector3(woman_a.x, surface_height.call(woman_a), woman_a.y),
		0.05, "#1c1b1f", "#2c2e33", Vector3(0.92, 0.96, 0.94))
	var woman_b := Layout.VILLAGE_STREET_WOMAN_B
	_staff("VillageStreetWomanInn", NPC.Role.STREET_WOMAN,
		Vector3(woman_b.x, surface_height.call(woman_b), woman_b.y),
		1.48, "#9a5d76", "#3d3c44", Vector3(0.93, 0.95, 0.94))
	var table := Layout.VILLAGE_TABLE
	for side: float in [-1.0, 1.0]:
		var seat := table + Vector2(0.067 if side < 0.0 else -0.09, side * 0.67)
		_staff("VillageDinerNorth" if side < 0.0 else "VillageDinerSouth", NPC.Role.DINER,
			Vector3(seat.x, surface_height.call(seat), seat.y), 0.0 if side < 0.0 else PI,
			"#827b73" if side < 0.0 else "#65716e", "#4f514f", Vector3.ONE)

	var lane := Curve2D.new()
	for at: Vector2 in [Vector2(91.25, -8.2), Vector2(91.25, -41.1), Vector2(91.6, -42.7),
			Vector2(92.85, -42.7), Vector2(93.44, -41.1), Vector2(93.44, -8.2),
			Vector2(93.04, -7.03), Vector2(91.66, -7.03), Vector2(91.25, -8.2)]:
		lane.add_point(at)
	for i in range(4):
		_pedestrian(lane, 0.13 + i * 0.238, 24 + i, 1.20 + i * 0.067)

	# 东巷平房区 lively street life: tricycle stall vendors, street women, diners & sidewalk crowds
	var vendor_nw := Layout.BUNGALOW_STALL_VENDOR_NW
	_staff("BungalowStallVendorNW", NPC.Role.VENDOR,
		Vector3(vendor_nw.x, surface_height.call(vendor_nw), vendor_nw.y),
		0.05, "#7c6558", "#4d5256", Vector3(0.95, 0.94, 0.96))
	var vendor_ne := Layout.BUNGALOW_STALL_VENDOR_NE
	_staff("BungalowStallVendorNE", NPC.Role.VENDOR,
		Vector3(vendor_ne.x, surface_height.call(vendor_ne), vendor_ne.y),
		-0.08, "#6a7469", "#4f4e4b", Vector3(0.96, 0.95, 0.96))
	var rw_pink := Layout.BUNGALOW_ROOM_WOMAN_NW_PINK
	_staff("BungalowRoomWomanPink", NPC.Role.ROOM_WOMAN,
		Vector3(rw_pink.x, surface_height.call(rw_pink), rw_pink.y),
		0.08, "#b04c68", "#38363c", Vector3(0.92, 0.96, 0.94))
	var rw_purple := Layout.BUNGALOW_ROOM_WOMAN_NW_PURPLE
	_staff("BungalowRoomWomanPurple", NPC.Role.ROOM_WOMAN,
		Vector3(rw_purple.x, surface_height.call(rw_purple), rw_purple.y),
		-0.10, "#8d5878", "#3d3c44", Vector3(0.93, 0.95, 0.94))
	var rw_se := Layout.BUNGALOW_ROOM_WOMAN_SE_PINK
	_staff("BungalowRoomWomanSE", NPC.Role.ROOM_WOMAN,
		Vector3(rw_se.x, surface_height.call(rw_se), rw_se.y),
		PI - 0.08, "#b4596c", "#3a3840", Vector3(0.92, 0.95, 0.93))
	for tbl_idx in range(2):
		var tbl: Vector2 = Layout.BUNGALOW_DINING_NW if tbl_idx == 0 else Layout.BUNGALOW_DINING_SE
		for side: float in [-1.0, 1.0]:
			var seat := tbl + Vector2(side * 0.67, 0.06 if side < 0.0 else -0.07)
			_staff("BungalowDiner%d%s" % [tbl_idx, "W" if side < 0.0 else "E"], NPC.Role.DINER,
				Vector3(seat.x, surface_height.call(seat), seat.y),
				PI * 0.5 if side < 0.0 else -PI * 0.5,
				"#7b746b" if (tbl_idx + int(side > 0.0)) % 2 == 0 else "#626d6b",
				"#4e504f", Vector3.ONE)
	var north_bungalow_loop := Curve2D.new()
	for at: Vector2 in [
		Vector2(67.1, -3.55), Vector2(112.2, -3.55), Vector2(113.2, -3.95),
		Vector2(112.2, -4.35), Vector2(67.1, -4.35), Vector2(66.2, -3.95), Vector2(67.1, -3.55)
	]:
		north_bungalow_loop.add_point(at)
	for i in range(4):
		_pedestrian(north_bungalow_loop, 0.08 + i * 0.245, 28 + i, 1.28 + (i % 3) * 0.09)
	var south_bungalow_loop := Curve2D.new()
	for at: Vector2 in [
		Vector2(92.0, 12.25), Vector2(113.0, 12.25), Vector2(113.8, 12.75),
		Vector2(113.0, 13.25), Vector2(92.0, 13.25), Vector2(91.2, 12.75), Vector2(92.0, 12.25)
	]:
		south_bungalow_loop.add_point(at)
	for i in range(3):
		_pedestrian(south_bungalow_loop, 0.12 + i * 0.32, 32 + i, 1.24 + (i % 2) * 0.11)


func _chess_players() -> void:
	for side: float in [-1.0, 1.0]:
		var place := Layout.CHESS_TABLE + Vector2(0, side * Layout.CHESS_SEAT_DISTANCE)
		_staff("MarketChessNorth" if side < 0 else "MarketChessSouth", NPC.Role.CHESS,
			Vector3(place.x, surface_height.call(place), place.y), 0.0 if side < 0.0 else PI,
			"#85735f" if side < 0 else "#637068", "#4c5455", Vector3(0.97, 0.99, 0.99))


func _wenming_people() -> void:
	# 听风花语花店店员（10:00-22:00）：开门走出门口，在三层花架旁忙碌打理花束
	_staff("WenmingFlorist", NPC.Role.FLORIST, Vector3(-12.16, 0.15, 33.88), 0.72,
		"#ddd6c7", "#48494b", Vector3(0.92, 0.96, 0.94))
	# 正宗川渝桥洞火锅迎客店员（10:00-02:00）：开门站在主拱门外迎客
	_staff("WenmingHotpotStaff", NPC.Role.NOODLE_OWNER, Vector3(-24.90, 0.15, 33.52), -0.22,
		"#6d423e", "#3c3d40", Vector3(0.99, 0.97, 0.98))
	# 淮扬楼迎宾（10:00-24:00）：开门站在门旁迎客
	_staff("WenmingHuaiyangHost", NPC.Role.BOUTIQUE_CLERK, Vector3(11.45, 0.15, 33.50), -0.15,
		"#6c4045", "#383a3e", Vector3(0.92, 0.96, 0.94))
	# Bread Show 面包房店内店员（10:00-21:00）：站在店内展柜后，门口不站人
	_staff("WenmingBakeryClerk", NPC.Role.BOUTIQUE_CLERK, Vector3(-2.20, 0.24, 31.10), 0.0,
		"#dfd6c5", "#4c4a47", Vector3(0.91, 0.95, 0.94))
	# vivo / OPPO 手机专卖店内店员（10:00-22:00）：站在店内展台旁，门口不站人
	_staff("WenmingPhoneClerk", NPC.Role.REALTY_AGENT, Vector3(24.55, 0.24, 30.65), -0.15,
		"#e0ddd5", "#363b42", Vector3(0.99, 0.98, 0.98))
	# Lucky coffee 咖啡店内咖啡师（10:00-24:00）：站在店内吧台后，门口不站人
	_staff("WenmingBarista", NPC.Role.NOODLE_OWNER, Vector3(31.55, 0.24, 29.90), 0.0,
		"#dad3c5", "#3d3b39", Vector3(0.96, 0.97, 0.97))
	# 正宗川渝桥洞火锅随机堂食客人（按桌成组随时段、天数及每次开局随机入座）
	_populate_hotpot_diners()
	# 深夜食堂（12:00-02:00）：门口不设店员，直接靠近店门交互进入堂食


func _populate_hotpot_diners() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(_session_diner_seed, 48219))
	var jackets := ["#8d3f39", "#3c5f7a", "#cdc2ae", "#6f5342", "#4b6656", "#a8663a", "#6e4e68", "#474c54", "#b88446", "#837268"]
	var trousers_cols := ["#373a42", "#484540", "#2f363d", "#554b44", "#3d4240"]
	var skin_cols := ["#b89b82", "#ae8b72", "#a98776", "#b59b88"]
	var hair_cols := ["#272320", "#352e29", "#463932", "#52443b"]
	var men_models := [NPC.Avatar.Model.MAN_1, NPC.Avatar.Model.MAN_2, NPC.Avatar.Model.MAN_3]
	var women_models := [NPC.Avatar.Model.WOMAN_1, NPC.Avatar.Model.WOMAN_2, NPC.Avatar.Model.WOMAN_3]
	var seat_offsets: Array[Array] = [
		[Vector3(0.0, 0.0, -0.72), 0.0],
		[Vector3(0.0, 0.0, 0.72), PI],
		[Vector3(-0.96, 0.0, 0.0), PI * 0.5],
		[Vector3(0.96, 0.0, 0.0), -PI * 0.5],
	]
	_hotpot_table_groups.clear()
	hotpot_diners.clear()
	for ti in range(Layout.HOTPOT_TABLES.size()):
		var t2 := Layout.HOTPOT_TABLES[ti]
		var group: Array[NPC] = []
		for si in range(seat_offsets.size()):
			var off: Vector3 = seat_offsets[si][0]
			var yaw := float(seat_offsets[si][1]) + rng.randf_range(-0.08, 0.08)
			var d := NPC.new()
			d.name = "HotpotDiner_%d_%d" % [ti, si]
			d.role = NPC.Role.DINER
			var is_woman := rng.randf() < 0.48
			d.young_woman = is_woman
			d.long_hair = is_woman
			d.tied_hair = is_woman and rng.randf() < 0.45
			d.avatar_model = women_models[rng.randi() % women_models.size()] if is_woman else men_models[rng.randi() % men_models.size()]
			d.avatar_age = NPC.Avatar.Age.YOUNG_ADULT if rng.randf() < 0.65 else NPC.Avatar.Age.MIDDLE_AGED
			d.outfit = jackets[rng.randi() % jackets.size()]
			d.trousers = trousers_cols[rng.randi() % trousers_cols.size()]
			d.skin_color = skin_cols[rng.randi() % skin_cols.size()]
			d.hair_color = hair_cols[rng.randi() % hair_cols.size()]
			d.position = Vector3(t2.x + off.x, 0.24, t2.y + off.z)
			d.rotation.y = yaw
			d.scale = Vector3(0.95, 0.94, 0.95) if is_woman else Vector3(0.98, 0.97, 0.98)
			d.phase = rng.randf()
			add_child(d)
			d.work(hotpot_diners.size() * 0.93)
			clerks.append(d)
			hotpot_diners.append(d)
			group.append(d)
		_hotpot_table_groups.append(group)
	update_hotpot_diners(true, 14.0, 1, true)


func update_hotpot_diners(is_open: bool, hour: float, day: int = 1, force_reroll: bool = false) -> void:
	if _hotpot_table_groups.is_empty():
		return
	if not is_open:
		_last_diner_roll_key = -1
		for d: NPC in hotpot_diners:
			d.visible = false
		return
	var h := fposmod(hour, 24.0)
	var rush_bucket := 0
	var fill_prob := 0.55
	if (h >= 11.5 and h < 14.5) or (h >= 17.5 or h < 0.5):
		rush_bucket = 2
		fill_prob = 0.85
	elif h >= 0.5 and h < 2.0:
		rush_bucket = 1
		fill_prob = 0.62
	var roll_key := day * 10 + rush_bucket
	if not force_reroll and roll_key == _last_diner_roll_key:
		return
	_last_diner_roll_key = roll_key
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(_session_diner_seed, day, rush_bucket))
	var any_shown := false
	for ti in range(_hotpot_table_groups.size()):
		var group: Array = _hotpot_table_groups[ti]
		var table_busy := rng.randf() < fill_prob
		if not table_busy:
			for d: NPC in group:
				(d as NPC).visible = false
			continue
		var party_size := rng.randi_range(2, 4)
		var order := [0, 1, 2, 3]
		# Keep at least N/S pair prominent and randomize additional side diners
		if rng.randf() < 0.5:
			var tmp: int = order[0]
			order[0] = order[1]
			order[1] = tmp
		if rng.randf() < 0.5:
			var tmp2: int = order[2]
			order[2] = order[3]
			order[3] = tmp2
		for idx in range(order.size()):
			var seat_i: int = order[idx]
			var diner := group[seat_i] as NPC
			diner.visible = idx < party_size
			if diner.visible:
				any_shown = true
	# Guarantee at least two lively window tables visible during open hours
	if not any_shown and _hotpot_table_groups.size() >= 3:
		(_hotpot_table_groups[0][0] as NPC).visible = true
		(_hotpot_table_groups[0][1] as NPC).visible = true
		(_hotpot_table_groups[2][0] as NPC).visible = true
		(_hotpot_table_groups[2][1] as NPC).visible = true


func _sidewalk_route(desired_z: float, rows: Vector2i, opposing: Curve2D = null) -> Curve2D:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(ROUTE_WEST, rows.x, ROUTE_EAST - ROUTE_WEST + 1, rows.y - rows.x + 1)
	grid.cell_size = Vector2.ONE * ROUTE_CELL
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
	grid.update()
	for x in range(ROUTE_WEST, ROUTE_EAST + 1):
		for z in range(rows.x, rows.y + 1):
			var id := Vector2i(x, z)
			var at := Vector2(id) * ROUTE_CELL
			if not _sidewalk_clear(at, PEDESTRIAN_RADIUS + 0.036):
				grid.set_point_solid(id, true)
				continue
			var weight := 1.0 + absf(at.y - desired_z) * 1.65
			if opposing != null and opposing.get_point_count() > 1:
				var separation := at.distance_to(opposing.get_closest_point(at))
				weight += 32.0 * (1.0 - smoothstep(0.41, 0.65, separation))
			grid.set_point_weight_scale(id, weight)
	var from_x := ROUTE_EAST if opposing != null else ROUTE_WEST
	var to_x := ROUTE_WEST if opposing != null else ROUTE_EAST
	var row := roundi(desired_z / ROUTE_CELL)
	var points := grid.get_point_path(Vector2i(from_x, row), Vector2i(to_x, row))
	var path := Curve2D.new()
	path.bake_interval = ROUTE_CELL * 0.5
	for at in points:
		path.add_point(at)
	return path


func _sidewalk_clear(at: Vector2, radius: float) -> bool:
	return walkable.call(at, radius) and not blocks_staff(at, radius)


func blocks_staff(at: Vector2, radius: float) -> bool:
	var clearance := radius + PEDESTRIAN_RADIUS
	for clerk in clerks:
		if not clerk.visible:
			continue
		var base := Vector2(clerk.position.x, clerk.position.z)
		if at.distance_squared_to(base) < clearance * clearance:
			return true
	return false


func blocks_walkers(at: Vector2, radius: float) -> bool:
	var clearance := radius + PEDESTRIAN_RADIUS
	for walker in walkers:
		var base := Vector2(walker.actor.position.x, walker.actor.position.z)
		if at.distance_squared_to(base) < clearance * clearance:
			return true
	return false


func _pedestrian(path: Curve2D, start: float, look: int, pace: float) -> void:
	var jackets := ["#748079", "#9c8368", "#6e7484", "#9b7374", "#626a64", "#777267", "#8c8d7c"]
	var pants := ["#535960", "#776b50", "#55564d", "#6d665a", "#4d5057"]
	var actor := NPC.new()
	actor.name = "Pedestrian%02d" % (look + 1)
	actor.outfit = jackets[look % jackets.size()]
	actor.trousers = pants[look % pants.size()]
	actor.long_hair = look % 3 == 1 or look % 5 == 3
	actor.young_woman = look in [1, 3, 4, 7, 8, 10, 13, 16, 25, 27, 28, 30, 33]
	var models := [NPC.Avatar.Model.WOMAN_1, NPC.Avatar.Model.WOMAN_2, NPC.Avatar.Model.WOMAN_3] 		if actor.young_woman else [NPC.Avatar.Model.MAN_1, NPC.Avatar.Model.MAN_2, NPC.Avatar.Model.MAN_3]
	actor.avatar_model = models[(look + floori(look / 3.0)) % models.size()]
	actor.avatar_age = NPC.Avatar.Age.MIDDLE_AGED if look % 4 == 2 else NPC.Avatar.Age.YOUNG_ADULT
	actor.rolled_sleeves = look % 3 == 0 or look % 3 == 2
	actor.wears_skirt = look in [1, 4, 10]
	actor.tied_hair = look in [1, 7, 10]
	if actor.wears_skirt:
		actor.rolled_sleeves = true
		actor.outfit = ["#a9a094", "#726c73", "#8b776e"][look % 3]
		actor.trousers = ["#484c56", "#555052", "#646250"][look % 3]
	actor.carries_bag = look % 4 == 1 or look % 4 == 2
	actor.skin_color = ["#b89b82", "#ae8b72", "#a98776", "#b59b88"][look % 4]
	actor.hair_color = ["#322d29", "#373432", "#41352f", "#50423b", "#595550"][look % 5]
	actor.hair_part = 0.36 - (look % 5) * 0.18
	actor.face_shape = Vector3(0.96 + (look % 4) * 0.045, 0.95 + (look % 3) * 0.040, 0.98 + (look % 5) * 0.014)
	actor.scale = Vector3(0.96 if actor.young_woman else 1.0, 0.91 + (look % 5) * 0.024, 0.96)
	var route := Pedestrian.new()
	route.actor = actor
	route.path = path
	route.progress = path.get_baked_length() * start
	route.pace = pace * 0.92 if actor.wears_skirt else pace
	route.side = signf(path.get_point_position(path.point_count - 1).x - path.get_point_position(0).x)
	var at := path.sample_baked(route.progress)
	var direction := path.sample_baked(route.progress + 0.15) - at
	actor.position = Vector3(at.x, surface_height.call(at), at.y)
	actor.rotation.y = atan2(direction.x, direction.y)
	add_child(actor)
	actor.phase = fposmod(look * 0.327, 1.0)
	walkers.append(route)


func step(delta: float, player: Vector2, player_radius: float, camera: Camera3D = null) -> void:
	elapsed += delta
	anim_tick += 1
	var frustum: Array[Plane] = camera.get_frustum() if camera != null else []
	for i in range(clerks.size()):
		var clerk := clerks[i]
		if not clerk.visible:
			continue
		if clerk.has_meta("choreo_walking") and bool(clerk.get_meta("choreo_walking")):
			continue
		var dist_sq := _npc_view_dist_sq(frustum, clerk.position, player)
		if dist_sq < 0.0:
			continue
		var stride := 2 if dist_sq < 100.0 else 3
		if (anim_tick + i) % stride == 0:
			clerk.work(elapsed + i * 0.76)
	for i in range(walkers.size()):
		_walk_pedestrian(walkers[i], i, delta, player, player_radius, frustum)
	_drive_cars(delta, player, player_radius)


func _npc_view_dist_sq(frustum: Array[Plane], pos: Vector3, player: Vector2) -> float:
	var dx := pos.x - player.x
	var dz := pos.z - player.y
	var dist_sq := dx * dx + dz * dz
	if dist_sq < 9.0:
		return dist_sq
	if dist_sq > 625.0:
		return -1.0
	if frustum.is_empty():
		return dist_sq if (absf(dx) < 16.0 and absf(dz) < 18.0) else -1.0
	var center := pos + Vector3.UP * 0.9
	for plane in frustum:
		if plane.distance_to(center) > 1.0:
			return -1.0
	return dist_sq


func _walk_pedestrian(walker: Pedestrian, index: int, delta: float, player: Vector2,
		player_radius: float, frustum: Array[Plane]) -> void:
	var actor := walker.actor
	var before := Vector2(actor.position.x, actor.position.z)
	var length := walker.path.get_baked_length()
	var advance := walker.pace * delta
	for ahead in walkers:
		if ahead != walker and ahead.path == walker.path:
			var gap := fposmod(ahead.progress - walker.progress, length)
			advance = minf(advance, maxf(0.0, gap - 0.72))
	var next_progress := fposmod(walker.progress + advance, length)
	var at := walker.path.sample_baked(next_progress)
	var wrapped := next_progress < walker.progress
	if not wrapped:
		at = _give_room_to_oncoming(walker, at)
	var close_to_player := at.distance_squared_to(player) < 2.0 and not wrapped
	if close_to_player and absf(at.x - player.x) < 1.12:
		var side := -1.0 if at.y < player.y else 1.0
		var shift := 0.55 * (1.0 - smoothstep(0.26, 1.12, absf(at.x - player.x)))
		var side_step := at + Vector2(0, side * shift)
		var other_side := at - Vector2(0, side * shift)
		if _sidewalk_clear(side_step, PEDESTRIAN_RADIUS) and side_step.distance_to(player) > at.distance_to(player):
			at = side_step
		elif _sidewalk_clear(other_side, PEDESTRIAN_RADIUS) and other_side.distance_to(player) > at.distance_to(player):
			at = other_side
	if not wrapped:
		at = before.move_toward(at, walker.pace * delta * 1.24)
		if blocks_traffic(at, PEDESTRIAN_RADIUS) and not blocks_traffic(before, PEDESTRIAN_RADIUS):
			at = before
		if not _sidewalk_clear(at, PEDESTRIAN_RADIUS) and _sidewalk_clear(before, PEDESTRIAN_RADIUS):
			at = before
		var clearance := player_radius + PEDESTRIAN_RADIUS + 0.03
		if at.distance_squared_to(player) < clearance * clearance and at.distance_squared_to(player) < before.distance_squared_to(player):
			at = before
	if wrapped or (not at.is_equal_approx(before) and at.distance_to(walker.path.sample_baked(next_progress)) < 0.63):
		walker.progress = next_progress
	actor.position = Vector3(at.x, surface_height.call(at), at.y)
	var motion := Vector2.ZERO if wrapped else at - before
	var dist_sq := _npc_view_dist_sq(frustum, actor.position, player)
	if dist_sq >= 0.0:
		walker.pending_motion += motion
		walker.pending_delta += delta
		var stride := 1 if dist_sq < 81.0 else 2
		if (anim_tick + index) % stride == 0:
			var dt := maxf(walker.pending_delta, 0.0001)
			actor.animate(walker.pending_motion, walker.pending_motion.length() / dt, dt)
			walker.pending_motion = Vector2.ZERO
			walker.pending_delta = 0.0
	else:
		walker.pending_motion = Vector2.ZERO
		walker.pending_delta = 0.0
		if motion.length_squared() > 0.000001:
			actor.rotation.y = atan2(motion.x, motion.y)


func _give_room_to_oncoming(walker: Pedestrian, at: Vector2) -> Vector2:
	var passing_distance := PEDESTRIAN_RADIUS * 2.0 + 0.05
	for neighbor in walkers:
		if neighbor.side == walker.side:
			continue
		var gap := at - Vector2(neighbor.actor.position.x, neighbor.actor.position.z)
		if absf(gap.x) >= 1.05 or absf(gap.y) >= passing_distance:
			continue
		var side := signf(gap.y) if absf(gap.y) > 0.10 else walker.side
		var space := (passing_distance - absf(gap.y)) * (1.0 - smoothstep(0.25, 1.05, absf(gap.x)))
		var offset := at + Vector2(0, side * space)
		if _sidewalk_clear(offset, PEDESTRIAN_RADIUS):
			return offset
	return at


func _drive_cars(delta: float, player: Vector2, player_radius: float) -> void:
	var phase := Layout.signal_at(elapsed)
	for car in cars:
		var along := car.position_along()
		var limits := STREET_TRAFFIC if car.east_west else BRANCH_TRAFFIC
		var clearance := _yield_distance(car, player, player_radius)
		for ahead in cars:
			if ahead != car and ahead.east_west == car.east_west and ahead.heading == car.heading:
				var gap := fposmod((ahead.position_along() - along) * car.heading, limits.y - limits.x)
				clearance = minf(clearance, gap - CAR_HALF_SIZE.x * 2.0 - 2.2)
		if not car.east_west and along >= Layout.CROSSING_NORTH - 19.0 and along <= Layout.CROSSING_SOUTH + 19.0:
			clearance = minf(clearance, _crosswalk_clearance(car))
		var line := _stop_line(car)
		var gap_to_line := (line - along) * car.heading - CAR_HALF_SIZE.x
		var green := phase == (Layout.SignalPhase.EAST_GREEN if car.east_west else Layout.SignalPhase.NORTH_GREEN)
		if gap_to_line >= -0.04 and (not green or _cross_traffic_inside(car)):
			clearance = minf(clearance, gap_to_line - 0.21)
		car.clearance = maxf(0.0, clearance)
	for car in cars:
		var target := minf(car.cruise, sqrt(2.0 * CAR_BRAKE * car.clearance))
		car.speed = move_toward(car.speed, target, delta * (CAR_BRAKE if target < car.speed else 2.2))
		var travel := minf(car.speed * delta, car.clearance)
		car.move_along(travel * car.heading)
		for wheel in car.wheels:
			wheel.rotate_object_local(Vector3.UP, -travel / 0.31)


func _stop_line(car: Car) -> float:
	if car.east_west:
		return Layout.CROSSING_WEST - 1.80 if car.heading > 0.0 else Layout.CROSSING_EAST + 1.80
	return Layout.CROSSING_NORTH - 1.89 if car.heading > 0.0 else Layout.CROSSING_SOUTH + 1.89


func _yield_distance(car: Car, at: Vector2, radius: float) -> float:
	var along := at.x if car.east_west else at.y
	var across := at.y if car.east_west else at.x
	var ahead := (along - car.position_along()) * car.heading
	if ahead > 0.0 and absf(across - car.position_across()) < CAR_HALF_SIZE.y + radius + 0.26:
		return ahead - CAR_HALF_SIZE.x - radius - 0.75
	return INF


func _crosswalk_clearance(car: Car) -> float:
	var room := INF
	for crossing: float in [Layout.CROSSING_NORTH, Layout.CROSSING_SOUTH]:
		var near_edge := crossing - car.heading * 1.26
		var gap := (near_edge - car.position_along()) * car.heading - CAR_HALF_SIZE.x
		# Once the bumper is over the stripe, finish crossing so the two streams cannot lock each other.
		if gap < -0.03:
			continue
		for walker in walkers:
			var person := walker.actor.position
			if absf(person.z - crossing) <= 1.46 and absf(person.x - car.position_across()) <= 1.66:
				room = minf(room, gap - 0.27)
				break
	return room


func _cross_traffic_inside(car: Car) -> bool:
	var crossing := (Vector2(Layout.ROAD_NORTH_EDGE, Layout.ROAD_SOUTH_EDGE) if car.east_west
		else Vector2(Layout.JUNCTION_WEST, Layout.JUNCTION_EAST))
	for other in cars:
		if car.east_west == other.east_west:
			continue
		var at := other.position_along()
		if at >= crossing.x - CAR_HALF_SIZE.x and at <= crossing.y + CAR_HALF_SIZE.x:
			return true
	return false


func blocks_traffic(at: Vector2, radius: float) -> bool:
	for car in cars:
		var size := CAR_HALF_SIZE if car.east_west else Vector2(CAR_HALF_SIZE.y, CAR_HALF_SIZE.x)
		var offset := (at - Vector2(car.body.position.x, car.body.position.z)).abs() - size
		if offset.max(Vector2.ZERO).length_squared() < radius * radius:
			return true
	return false
