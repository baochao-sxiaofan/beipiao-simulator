@tool
extends RefCounted

const LIMITS := Rect2(-118.0, -48.0, 250.0, 106.0)
const SPAWN := Vector2(-10.4, -2.50)

const SHOPFRONT_LINE := -5.98
const REAR_WALL_LINE := -18.20
const ROAD_NORTH_EDGE := 0.0
const ROAD_SOUTH_EDGE := 8.90
const SIDEWALK_BACK_EDGE := -6.30
const RIVER_NORTH_EDGE := 15.95
const RIVER_SOUTH_EDGE := 22.95
const WENMING_SHOP_REAR := 25.75
const WENMING_SHOP_FRONT := 32.95
const WENMING_ROAD_NORTH := 41.05
const WENMING_ROAD_SOUTH := 50.65
const WENMING_BAY_WIDTH := 5.20
const WENMING_ROW_START := -34.00
const WENMING_ROW_END := 38.80
const WENMING_PHONE_DOOR_X := Vector2(
	WENMING_ROW_START + WENMING_BAY_WIDTH * 10.5,
	WENMING_ROW_START + WENMING_BAY_WIDTH * 11.5)
const HOTPOT_TABLES: Array[Vector2] = [
	Vector2(-31.40, 30.80),
	Vector2(-31.40, 28.05),
	Vector2(-21.00, 30.80),
	Vector2(-15.80, 30.80),
	Vector2(-15.80, 28.05),
]
const WEST_BRIDGE_X := Vector2(-39.50, -35.50)
const WEST_PARK_BRIDGE_X := Vector2(-72.00, -68.00)
const WEST_SCHOOL_LEFT := -89.20
const WEST_SCHOOL_RIGHT := -50.00
const WEST_ROAD_WEST := -102.80
const WEST_ROAD_EAST := -93.80
const ROAD_END_WEST := -118.00
const DRIVEWAY_HALF_WIDTH := 4.97
const DISTRICT_EDGE := 49.0
const JUNCTION_WEST := 52.6
const JUNCTION_EAST := 61.5
const ROAD_END_EAST := 136.0
const BRANCH_END_NORTH := -60.0
const BRANCH_END_SOUTH := 60.0
const CROSSING_WEST := JUNCTION_WEST - 1.81
const CROSSING_EAST := JUNCTION_EAST + 1.81
const CROSSING_NORTH := -2.68
const CROSSING_SOUTH := ROAD_SOUTH_EDGE + 2.48
const MARKET := Rect2(65.65, -34.0, 21.83, 18.36)
const FACTORY := Rect2(65.50, 17.35, 22.0, 20.6)

const VILLAGE_ROAD := Rect2(90.05, -56.5, 4.90, 56.5)
const VILLAGE_MARKET_LANE := Rect2(65.53, -15.64, 24.52, 2.37)
const VILLAGE_ROAD_HEIGHT := 0.079
const VILLAGE_SHOULDER_HEIGHT := 0.127
const VILLAGE_GRILL_COOK := Vector2(97.21, -10.32)
const VILLAGE_CORNER_RESIDENT := Vector2(88.20, -14.21)
const VILLAGE_TABLE := Vector2(97.08, -8.25)
const VILLAGE_STALL_VENDOR := Vector2(96.45, -5.05)
const VILLAGE_STREET_WOMAN_A := Vector2(87.02, -17.16)
const VILLAGE_STREET_WOMAN_B := Vector2(88.10, -26.08)
const VILLAGE_SALON_FRONT := Vector2(85.95, -17.35)
const BUNGALOW_DINING_NW := Vector2(73.70, -5.78)
const BUNGALOW_DINING_SE := Vector2(93.05, 16.12)
const BUNGALOW_STALL_VENDOR_NW := Vector2(72.10, -1.76)
const BUNGALOW_STALL_VENDOR_NE := Vector2(105.70, -1.76)
const BUNGALOW_ROOM_WOMAN_NW_PINK := Vector2(77.31, -7.38)
const BUNGALOW_ROOM_WOMAN_NW_PURPLE := Vector2(81.68, -7.38)
const BUNGALOW_ROOM_WOMAN_SE_PINK := Vector2(98.49, 17.83)
const CHESS_TABLE := Vector2(81.25, -32.36)
const CHESS_SEAT_DISTANCE := 0.65


enum SignalPhase { EAST_GREEN, EAST_AMBER, ALL_RED_AFTER_EAST, NORTH_GREEN, NORTH_AMBER, ALL_RED_AFTER_NORTH }

const WEST_BAYS := [
	[-46.65, -44.0, "1 单元", "unit", "#37576b"],
	[-44.0, -38.9, "春兰理发", "barber", "#917971"],
	[-38.9, -32.4, "安居房产", "realty", "#3b6957"],
	[-32.4, -26.4, "王记炒货铺", "roastery", "#94473c"],
	[-26.4, -23.75, "2 单元", "unit", "#37576b"],
	[-23.75, -16.65, "蜜雪冰城", "tea", "#b83f3a"],
	[-16.65, -8.6, "顺心便利", "convenience", "#496556"],
	[-8.6, -5.0, "安徽牛肉板面", "banmian", "#8b443b"]
]
const EAST_BAYS := [
	[5.0, 10.95, "老街水饺", "food", "#a08466"],
	[10.95, 16.60, "金燕服饰", "clothes", "#8e7054"],
	[16.60, 19.25, "1 单元", "unit", "#37576b"],
	[19.25, 25.85, "华莱士", "chicken", "#a54c3b"],
	[25.85, 30.85, "阿军理发", "barber", "#8b695c"],
	[30.85, 37.45, "菜鸟驿站", "parcels", "#48677b"],
	[37.45, 44.60, "李记盖浇饭", "food", "#a45c43"],
	[44.60, 47.25, "2 单元", "unit", "#37576b"]
]

# Shop sign textures and daily operating schedules for Shangmao Street storefronts.
const SHOP_SCHEDULES := {
	"春兰理发": {"sign_id": "barber_chunlan", "open": 10.0, "close": 21.5, "hours": "10:00-21:30", "staff": ""},
	"安居房产": {"sign_id": "realty_anju", "open": 9.0, "close": 20.5, "hours": "09:00-20:30", "staff": "RealtyAgent"},
	"王记炒货铺": {"sign_id": "roastery_wangji", "open": 9.0, "close": 22.0, "hours": "09:00-22:00", "staff": ""},
	"蜜雪冰城": {"sign_id": "tea_mixue", "open": 10.0, "close": 22.5, "hours": "10:00-22:30", "staff": "MixueClerk"},
	"顺心便利": {"sign_id": "conv_shunxin", "open": 0.0, "close": 24.0, "hours": "24小时营业", "staff": ""},
	"安徽牛肉板面": {"sign_id": "banmian_anhui", "open": 6.5, "close": 23.5, "hours": "06:30-23:30", "staff": "NoodleOwner"},
	"老街水饺": {"sign_id": "food_dumpling", "open": 9.0, "close": 22.5, "hours": "09:00-22:30", "staff": "DumplingOwner"},
	"金燕服饰": {"sign_id": "clothes_jinyan", "open": 9.5, "close": 21.0, "hours": "09:30-21:00", "staff": "ClothingClerk"},
	"华莱士": {"sign_id": "chicken_wallace", "open": 9.5, "close": 23.0, "hours": "09:30-23:00", "staff": "WallacePromoter"},
	"阿军理发": {"sign_id": "barber_ajun", "open": 10.0, "close": 21.5, "hours": "10:00-21:30", "staff": ""},
	"菜鸟驿站": {"sign_id": "parcels_cainiao", "open": 8.5, "close": 20.5, "hours": "08:30-20:30", "staff": ""},
	"李记盖浇饭": {"sign_id": "rice_liji", "open": 10.0, "close": 23.5, "hours": "10:00-23:30", "staff": "RiceBowlOwner"},
}


static func playable(at: Vector2, radius: float) -> bool:
	return LIMITS.grow(-radius).has_point(at) and (at.x >= DISTRICT_EDGE + radius
		or (at.y >= -39.8 + radius and at.y <= 55.8 - radius))


static func signal_at(time: float) -> SignalPhase:
	var cycle := fposmod(time, 24.0)
	if cycle < 10.0:
		return SignalPhase.EAST_GREEN
	if cycle < 11.4:
		return SignalPhase.EAST_AMBER
	if cycle < 12.4:
		return SignalPhase.ALL_RED_AFTER_EAST
	if cycle < 21.6:
		return SignalPhase.NORTH_GREEN
	if cycle < 23.0:
		return SignalPhase.NORTH_AMBER
	return SignalPhase.ALL_RED_AFTER_NORTH


static func location_name(at: Vector2) -> String:
	if at.x < -48.5:
		if at.y >= RIVER_SOUTH_EDGE - 0.35 and at.y < WENMING_ROAD_NORTH + 0.5 and at.x >= WEST_SCHOOL_LEFT - 1.5 and at.x <= -39.5:
			return "河滨小公园"
		if at.y >= RIVER_NORTH_EDGE - 0.35 and at.y < RIVER_SOUTH_EDGE:
			return "河滨桥"
		if at.y < -1.0 and at.x >= WEST_SCHOOL_LEFT - 3.5:
			return "兴华技工学校"
		if at.y >= WENMING_ROAD_NORTH:
			return "文明路西段"
		return "商贸街西段"
	if at.x < DISTRICT_EDGE:
		if at.y < -8.8:
			return "兴华小区"
		if at.y >= WENMING_SHOP_REAR:
			return "文明路"
		if at.y >= RIVER_NORTH_EDGE - 0.35:
			return "河滨桥"
		return "商贸街"
	if at.y > 14.35 and at.x < FACTORY.end.x + 1.0:
		return "旧五金厂外"
	if MARKET.grow(0.72).has_point(at):
		return "东巷西支巷"
	if VILLAGE_MARKET_LANE.has_point(at):
		return "东巷西支巷"
	if VILLAGE_ROAD.grow(4.2).has_point(at) and at.y < -2.2:
		return "东巷主街"
	if at.y < -9.5:
		return "北街平房区"
	if at.x > JUNCTION_EAST + 4.1:
		return "东巷平房区"
	return "兴华路口"
