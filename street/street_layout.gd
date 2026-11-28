@tool
extends RefCounted

const LIMITS := Rect2(-112.0, -43.0, 222.0, 93.0)
const SPAWN := Vector2(-10.4, -1.16)

const SHOPFRONT_LINE := -4.38
const REAR_WALL_LINE := -16.60
const ROAD_NORTH_EDGE := 0.0
const ROAD_SOUTH_EDGE := 8.90
const SIDEWALK_BACK_EDGE := -4.70
const RIVER_NORTH_EDGE := 14.35
const RIVER_SOUTH_EDGE := 21.35
const WENMING_SHOP_REAR := 23.15
const WENMING_SHOP_FRONT := 30.35
const WENMING_ROAD_NORTH := 36.85
const WENMING_ROAD_SOUTH := 46.45
const WENMING_BAY_WIDTH := 5.20
const WENMING_ROW_START := -34.00
const WENMING_ROW_END := 38.80
const WEST_BRIDGE_X := Vector2(-39.50, -35.50)
const WEST_PARK_BRIDGE_X := Vector2(-72.00, -68.00)
const WEST_SCHOOL_LEFT := -89.20
const WEST_SCHOOL_RIGHT := -50.00
const WEST_ROAD_WEST := -101.00
const WEST_ROAD_EAST := -92.00
const ROAD_END_WEST := -116.00
const DRIVEWAY_HALF_WIDTH := 4.97
const DISTRICT_EDGE := 49.5
const JUNCTION_WEST := 52.6
const JUNCTION_EAST := 61.5
const ROAD_END_EAST := 130.0
const BRANCH_END_NORTH := -57.0
const BRANCH_END_SOUTH := 55.0
const CROSSING_WEST := JUNCTION_WEST - 1.81
const CROSSING_EAST := JUNCTION_EAST + 1.81
const CROSSING_NORTH := -2.68
const CROSSING_SOUTH := ROAD_SOUTH_EDGE + 2.48
const MARKET := Rect2(64.05, -30.5, 18.15, 16.1)
const FACTORY := Rect2(63.90, 15.75, 22.0, 20.6)

const VILLAGE_ROAD := Rect2(87.05, -53.0, 4.90, 53.0)
const VILLAGE_MARKET_LANE := Rect2(63.93, -13.64, 23.12, 2.37)
const VILLAGE_ROAD_HEIGHT := 0.079
const VILLAGE_SHOULDER_HEIGHT := 0.127
const VILLAGE_GRILL_COOK := Vector2(92.81, -8.72)
const VILLAGE_CORNER_RESIDENT := Vector2(86.33, -12.21)
const VILLAGE_TABLE := Vector2(92.68, -6.65)
const VILLAGE_STALL_VENDOR := Vector2(93.12, -4.35)
const VILLAGE_STREET_WOMAN_A := Vector2(85.42, -13.66)
const VILLAGE_STREET_WOMAN_B := Vector2(86.48, -22.58)
const VILLAGE_SALON_FRONT := Vector2(84.35, -13.85)
const BUNGALOW_DINING_NW := Vector2(72.10, -4.18)
const BUNGALOW_DINING_SE := Vector2(88.65, 14.52)
const BUNGALOW_STALL_VENDOR_NW := Vector2(70.50, -1.76)
const BUNGALOW_STALL_VENDOR_NE := Vector2(101.30, -1.76)
const BUNGALOW_ROOM_WOMAN_NW_PINK := Vector2(75.71, -5.78)
const BUNGALOW_ROOM_WOMAN_NW_PURPLE := Vector2(80.08, -5.78)
const BUNGALOW_ROOM_WOMAN_SE_PINK := Vector2(94.09, 16.23)
const CHESS_TABLE := Vector2(79.65, -28.86)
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


static func playable(at: Vector2, radius: float) -> bool:
	return LIMITS.grow(-radius).has_point(at) and (at.x >= DISTRICT_EDGE + radius
		or (at.y >= -38.2 + radius and at.y <= 49.4 - radius))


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
		if at.y < -7.2:
			return "兴华小区"
		if at.y >= WENMING_SHOP_REAR:
			return "文明路"
		if at.y >= RIVER_NORTH_EDGE - 0.35:
			return "河滨桥"
		return "商贸街"
	if at.y > 12.75 and at.x < FACTORY.end.x + 1.0:
		return "旧五金厂外"
	if MARKET.grow(0.72).has_point(at):
		return "东巷西支巷"
	if VILLAGE_MARKET_LANE.has_point(at):
		return "东巷西支巷"
	if VILLAGE_ROAD.grow(3.1).has_point(at) and at.y < -1.9:
		return "东巷主街"
	if at.y < -9.5:
		return "北街平房区"
	if at.x > JUNCTION_EAST + 4.1:
		return "东巷平房区"
	return "兴华路口"
