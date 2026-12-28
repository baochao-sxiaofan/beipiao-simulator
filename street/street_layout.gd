@tool
extends RefCounted

# Plan coordinates are shared by roads, lots, paths, interactions and the map.
# Only horizontal distances change. Heights and character rigs stay in metres.
const METRES_PER_UNIT := 0.82
const CITY_SCALE := Vector3(METRES_PER_UNIT, 1.0, METRES_PER_UNIT)
const LIMITS := Rect2(-172.0, -116.0, 308.0, 241.0)
const LEGACY_LIMITS := Rect2(-118.0, -48.0, 254.0, 106.0)
const SPAWN := Vector2(-10.4, -2.50)

const SHOPFRONT_LINE := -5.98
# The dining room separates the street door from the pass. Staff stand in the back aisle.
const DINER_PASS_DEPTH := 2.15
const DINER_STAFF_Z := SHOPFRONT_LINE - DINER_PASS_DEPTH - 1.27
const REAR_WALL_LINE := -18.20
const ROAD_NORTH_EDGE := 0.0
const ROAD_SOUTH_EDGE := 8.90
const SIDEWALK_BACK_EDGE := -6.30
const RIVER_STALL_X := {"RiverOrchard":15.75,"RiverCitrus":26.8}
const NIGHT_ROW_Z := 10.51
const NIGHT_PITCH := Vector2(5.1, 12.05)
const RIVER_TABLE_X := [-32.0,12.5]
const RIVER_NORTH_EDGE := 15.95
const RIVER_SOUTH_EDGE := 22.95
const WENMING_SHOP_REAR := 25.75
const WENMING_SHOP_FRONT := 32.95
const WENMING_ROAD_NORTH := 41.05
const WENMING_ROAD_SOUTH := 50.65
const WENMING_BAY_WIDTH := 5.20
const WENMING_ROW_START := -34.00
const WENMING_ROW_END := WENMING_ROW_START + 15 * WENMING_BAY_WIDTH
const WENMING_PHONE_DOOR_X := Vector2(
	WENMING_ROW_START + WENMING_BAY_WIDTH * 10.5,
	WENMING_ROW_START + WENMING_BAY_WIDTH * 11.5)
# Paired banquettes flank the central round tables. Keep the moon gate aisle at x=-26.2 clear.
const HOTPOT_BOOTHS := 8
const HOTPOT_TABLES: Array[Vector2] = [
	Vector2(-32.02,31.23), Vector2(-29.14,31.23), Vector2(-32.02,27.83), Vector2(-29.14,27.83),
	Vector2(-17.67,31.23), Vector2(-14.86,31.23), Vector2(-17.67,27.83), Vector2(-14.86,27.83),
	Vector2(-23.30,31.48), Vector2(-20.36,31.48), Vector2(-23.30,28.90), Vector2(-20.36,28.90),
]
const CENTRAL_BRIDGE_X := Vector2(-1.55, 2.35)
const EAST_BRIDGE_X := Vector2(38.95, 42.35)
const BAKERY_END := -1.20
const BAKERY_X := (WENMING_ROW_START + WENMING_BAY_WIDTH * 5 + BAKERY_END) * .5
const COFFEE_X := WENMING_ROW_START + WENMING_BAY_WIDTH * 12.5
const BRIDGE_BOOKSHOP := Rect2(WENMING_ROW_END-WENMING_BAY_WIDTH,WENMING_SHOP_REAR,WENMING_BAY_WIDTH,WENMING_SHOP_FRONT-WENMING_SHOP_REAR)
const NORTH_PASSAGE := Rect2(-2.2, -48.0, 4.4, 10.0)
const WEST_BRIDGE_X := Vector2(-39.50, -35.50)
const WEST_PARK_BRIDGE_X := Vector2(-72.00, -68.00)
const PARK_NORTH_X := (WEST_PARK_BRIDGE_X.x + WEST_PARK_BRIDGE_X.y) * .5
const PARK_EAST_X := -45.21
const PARK_SOUTH_X := -66.0
const PARK_PLAZA := Vector2(-68.5,31.95)
const PARK_COURT := Rect2(-89.,25.35,16.4,8.5)
const PARK_BRIDGE := Vector2(-61.7,33.5)
const PARK_PAVILION := Vector2(-45.3,28.9)
const PARK_PLAY := Rect2(-58.65,25.35,9.35,6.85)
const PARK_FIT := Rect2(-86.5,11.93,10.4,3.7)
const PARK_LAWN := Rect2(-87.47,35.14,11.35,4.03)
const PARK_EAST_BRIDGE := Vector2(-50.05,-47.25)
const PARK_DECK := Rect2(-64.75,12.4,10.5,5.28)
const PARK_RUN_Z := 10.98
const PARK_TABLE := Rect2(-50.5,35.15,7.2,3.7)
const WEST_SCHOOL_LEFT := -89.20
const WEST_SCHOOL_RIGHT := -54.65
const SCHOOL_ENTRY := Vector2(-79.22, -68.10)
const GYM_EAST := -60.80
const SCHOOL_REAR := -17.8
const SCHOOL_WING := -78.4
const SCHOOL_CENTER := (SCHOOL_ENTRY.x+SCHOOL_ENTRY.y)*.5
const PARK_SOUTH := Rect2(WEST_SCHOOL_LEFT, RIVER_SOUTH_EDGE, -40.50 - WEST_SCHOOL_LEFT,
	WENMING_ROAD_NORTH - RIVER_SOUTH_EDGE)
const RIVERSIDE_PARK := Rect2(WEST_SCHOOL_LEFT,ROAD_SOUTH_EDGE,PARK_SOUTH.size.x,
	WENMING_ROAD_NORTH-ROAD_SOUTH_EDGE)
const WEST_ROAD_WEST := -102.80
const WEST_ROAD_EAST := -93.80
const ROAD_END_WEST := -118.00
const DRIVEWAY_HALF_WIDTH := 4.97
const DISTRICT_EDGE := 49.0
const JUNCTION_WEST := 52.6
const JUNCTION_EAST := 61.5
const WENMING_EAST_JOIN := Rect2(JUNCTION_WEST - 3.8,WENMING_ROAD_NORTH,3.8,WENMING_ROAD_SOUTH-WENMING_ROAD_NORTH)
const ROAD_END_EAST := 136.0
const BRANCH_END_NORTH := -60.0
const BRANCH_END_SOUTH := 60.0
const CROSSING_WEST := JUNCTION_WEST - 1.81
const CROSSING_EAST := JUNCTION_EAST + 1.81
const CROSSING_NORTH := -2.68
const CROSSING_SOUTH := ROAD_SOUTH_EDGE + 2.48
const MARKET := Rect2(65.65, -34.0, 21.83, 18.36)
const FACTORY := Rect2(65.50, 17.35, 22.0, 20.6)
const FACTORY_GATE := Vector2(FACTORY.position.x + 8.05, FACTORY.end.y)
const FACTORY_GATE_APRON := Rect2(FACTORY_GATE.x - 3.82, FACTORY_GATE.y, 7.64, 3.40)

const EXPANSION_WALK_HEIGHT := 0.15
const EXPANSION_ROAD_HEIGHT := 0.018
const EXPANSION_WALK_WIDTH := 3.2
const NORTH_ROAD_END := -112.0
const WENMING_WALK_END := 56.10
const WEST_ROAD_X := Vector2(WEST_ROAD_WEST, WEST_ROAD_EAST)
const BRANCH_ROAD_X := Vector2(JUNCTION_WEST, JUNCTION_EAST)
const JIANSHE_ROAD_Z := Vector2(-59.0, -50.0)
const BINJIANG_SOUTH_ROAD_X := Vector2(-35.0, -26.0)
const XINCHENG_AVENUE_Z := Vector2(112.0, 121.0)
# 5.2 m carriageway and a 1.4 m footway on either side of the school.
const SCHOOL_ROAD := Rect2(WEST_SCHOOL_RIGHT + 1.4, JIANSHE_ROAD_Z.y, 5.2, -JIANSHE_ROAD_Z.y)
const SCHOOL_LINK := Rect2(WEST_SCHOOL_RIGHT, JIANSHE_ROAD_Z.y, 8., -JIANSHE_ROAD_Z.y)
const SCHOOL_NORTH_WALK := Rect2(WEST_SCHOOL_LEFT,JIANSHE_ROAD_Z.y,SCHOOL_LINK.end.x-WEST_SCHOOL_LEFT,11.)
const JIANSHE_WALK_SOUTH := JIANSHE_ROAD_Z.y + EXPANSION_WALK_WIDTH
const NORTH_EXPANSION := Rect2(-107.60, LIMITS.position.y, 172.90, JIANSHE_WALK_SOUTH - LIMITS.position.y)
const SOUTH_EXPANSION := Rect2(-172.0, WENMING_WALK_END, 237.30, 68.90)
const WEST_NORTH_LINK := Rect2(-107.60, -50.0, 18.50, 11.0)
const JIANSHE_ROAD := Rect2(WEST_ROAD_EAST, JIANSHE_ROAD_Z.x, JUNCTION_WEST - WEST_ROAD_EAST, 9.0)
const WEST_NORTH_ROAD := Rect2(WEST_ROAD_WEST, NORTH_ROAD_END, 9.0, JIANSHE_WALK_SOUTH - NORTH_ROAD_END)
const BRANCH_NORTH_ROAD := Rect2(JUNCTION_WEST, NORTH_ROAD_END, JUNCTION_EAST - JUNCTION_WEST, JIANSHE_WALK_SOUTH - NORTH_ROAD_END)
const WEST_SOUTH_ROAD := Rect2(WEST_ROAD_WEST, WENMING_WALK_END, 9.0, XINCHENG_AVENUE_Z.x - WENMING_WALK_END)
const BRANCH_SOUTH_ROAD := Rect2(JUNCTION_WEST, WENMING_WALK_END, JUNCTION_EAST - JUNCTION_WEST, XINCHENG_AVENUE_Z.x - WENMING_WALK_END)
const BINJIANG_SOUTH_ROAD := Rect2(BINJIANG_SOUTH_ROAD_X.x, WENMING_ROAD_SOUTH, 9.0, XINCHENG_AVENUE_Z.x - WENMING_ROAD_SOUTH)
const XINCHENG_AVENUE := Rect2(-170.0, XINCHENG_AVENUE_Z.x, JUNCTION_EAST + 170.0, 9.0)
const NORTH_ROADS: Array[Rect2] = [WEST_NORTH_ROAD, JIANSHE_ROAD, BRANCH_NORTH_ROAD]
const SOUTH_ROADS: Array[Rect2] = [WEST_SOUTH_ROAD, BINJIANG_SOUTH_ROAD, BRANCH_SOUTH_ROAD, XINCHENG_AVENUE]
const SOUTH_JOIN := Rect2(ROAD_END_WEST, 55.30, JUNCTION_EAST + 3.80 - ROAD_END_WEST, 1.20)

class MarketPlan:
	static func booth_center(index: int) -> Vector2:
		return LABOR_HALL.position + Vector2(15.37 + (index % 2) * 3.81, 9.0 + floorf(index / 2.0) * 3.1)

	const LABOR_MARKET := Rect2(-10.0, -108.0, 59.0, 46.0)
	const LABOR_HALL := Rect2(24.0, -104.0, 24.0, 27.0)
	const LABOR_HALL_ENTRY := Vector2(36.0, LABOR_HALL.end.y)
	const LABOR_GATE := Vector2(LABOR_HALL_ENTRY.x, -63.95)
	const LABOR_JOB_BOARD := Vector2(6.0, -104.0)
	const LABOR_HALL_COUNTER := Vector2(36.0, -99.4)
	const LABOR_KIOSK := Vector2(15.5, -95.7)
	const LABOR_BREAKFAST := Vector2(-5.5, -74.0)
	const LABOR_SHELTER := Vector2(-4.2, -91.0)
	const LABOR_STORE_ROW := Rect2(-9.0, -69.0, 29.4, 5.8)

const MARKET_OFFSET := Vector2(76,0)
const MARKET_GROUND := Rect2(65.3,-116,65,56)
const LABOR_RESERVED_SITE := Rect2(-30,-108,79,46)
const SITE := Vector2(43,-60.5)
const LUNCH := Vector2(37,-60.5)
const LODGING := Vector2(95.6,-36)
const HOSPITAL := Vector2(-43,-60.5)
const LABOR_MARKET := Rect2(MarketPlan.LABOR_MARKET.position+MARKET_OFFSET,MarketPlan.LABOR_MARKET.size)
const LABOR_HALL := Rect2(MarketPlan.LABOR_HALL.position+MARKET_OFFSET,MarketPlan.LABOR_HALL.size)
const LABOR_HALL_ENTRY := MarketPlan.LABOR_HALL_ENTRY+MARKET_OFFSET
const LABOR_GATE := MarketPlan.LABOR_GATE+MARKET_OFFSET
const LABOR_JOB_BOARD := MarketPlan.LABOR_JOB_BOARD+MARKET_OFFSET
const LABOR_HALL_COUNTER := MarketPlan.LABOR_HALL_COUNTER+MARKET_OFFSET
const LABOR_KIOSK := MarketPlan.LABOR_KIOSK+MARKET_OFFSET
const LABOR_BREAKFAST := MarketPlan.LABOR_BREAKFAST+MARKET_OFFSET
const LABOR_SHELTER := MarketPlan.LABOR_SHELTER+MARKET_OFFSET
const LABOR_STORE_ROW := Rect2(MarketPlan.LABOR_STORE_ROW.position+MARKET_OFFSET,MarketPlan.LABOR_STORE_ROW.size)
const NIGHTLIFE_QUARTER := Rect2(-24.0, 58.0, 74.0, 52.0)
const NIGHTLIFE_CENTER_X := 11.0
const NIGHTLIFE_WALK := Rect2(5.5, WENMING_WALK_END, 11.0, XINCHENG_AVENUE_Z.x - WENMING_WALK_END)
const NIGHTLIFE_NORTH_APPROACH := Rect2(8.0, WENMING_ROAD_SOUTH, 6.0, 12.45)
const NIGHTLIFE_NORTH_GATE := Vector2(NIGHTLIFE_CENTER_X, 59.9)
const NIGHTLIFE_SOUTH_GATE := Vector2(NIGHTLIFE_CENTER_X, 106.6)
const NIGHTLIFE_HOTEL := Rect2(38.0, 58.0, 12.0, 18.0)
const NIGHTLIFE_SQUARE := Rect2(3.5, 80.0, 15.0, 9.5)
const NIGHTLIFE_SOUTH_PLAZA := Rect2(-4.0, 105.4, 30.0, XINCHENG_AVENUE_Z.x - 105.4)
const NIGHTLIFE_AVENUE_CROSSING := Vector2(8.8, 13.2)
const NIGHTLIFE_GATE_PIER_X := 5.65
const NIGHTLIFE_STOREFRONTS := [
	["MOON 慢摇吧", Rect2(-8.5, 63.0, 12.0, 10.0), 2, 1.0, "moon", "MOON\n慢摇吧"],
	["老木烧烤 · 精酿", Rect2(-10.0, 75.4, 13.5, 10.0), 2, 1.0, "barbecue", "老木\n烧烤"],
	["邻里优选 24h", Rect2(18.5, 63.0, 11.0, 10.0), 2, -1.0, "convenience", "邻里\n24H"],
	["照野咖啡", Rect2(-8.0, 87.4, 11.5, 9.6), 2, 1.0, "coffee", "照野\n咖啡"],
	["ECHO 夜店", Rect2(-10.0, 98.4, 13.5, 7.0), 2, 1.0, "echo", "ECHO\n夜店"],
	["星光量贩 KTV", Rect2(18.5, 75.6, 15.0, 12.3), 4, -1.0, "ktv", "星光\nKTV"],
	["星际电玩", Rect2(18.5, 90.7, 11.5, 13.6), 2, -1.0, "arcade", "星际\n电玩"],
]

const LUXURY_TOWERS := Rect2(-92.0, 58.0, 55.0, 52.0)
const LUXURY_VILLAS := Rect2(-168.0, 58.0, 63.0, 52.0)
const LUXURY_GATE_WIDTH := 15.0
const LUXURY_MAIN_GATE := Vector2(-64.5, LUXURY_TOWERS.end.y - 5.6)
const LUXURY_GATE_FORECOURT := Rect2(LUXURY_MAIN_GATE.x - LUXURY_GATE_WIDTH * 0.5, LUXURY_MAIN_GATE.y,
	LUXURY_GATE_WIDTH, LUXURY_TOWERS.end.y - LUXURY_MAIN_GATE.y)
const LUXURY_CAR_GATE := Vector2(LUXURY_TOWERS.end.x, 83.0)
const LUXURY_VILLA_GATE := Vector2(LUXURY_VILLAS.end.x, 84.0)
const WENMING_HEDGE_OPENINGS: Array[Vector2] = [
	Vector2(-68.0, -61.0),
	BINJIANG_SOUTH_ROAD_X,
	Vector2(NIGHTLIFE_NORTH_APPROACH.position.x, NIGHTLIFE_NORTH_APPROACH.end.x),
]

# Rental plots set back from the road, shared by the world, collision and minimap.
const VILLAGE_INFILL := [ # footprint, storeys
	[Rect2(65.96, -50.88, 5.75, 5.82), 3],
	[Rect2(72.18, -51.44, 5.25, 6.91), 4],
	[Rect2(77.74, -50.60, 4.86, 5.58), 2],
	[Rect2(82.36, -59.10, 6.67, 5.44), 4],
	[Rect2(96.25, -59.24, 6.42, 5.76), 3],
	[Rect2(103.83, -52.15, 5.77, 5.83), 2],
	[Rect2(110.12, -51.72, 6.23, 6.77), 4],
	[Rect2(103.79, -45.22, 5.67, 5.08), 3],
	[Rect2(112.36, -42.57, 5.85, 5.86), 2],
	[Rect2(118.76, -43.73, 5.64, 6.85), 4],
	[Rect2(115.16, -34.38, 5.79, 6.71), 3],
	[Rect2(121.31, -34.19, 5.43, 6.14), 3],
	[Rect2(117.42, -25.36, 6.04, 6.63), 2],
	[Rect2(109.25, -16.25, 5.64, 3.91), 4],
	[Rect2(115.29, -16.59, 5.61, 4.13), 3],
	[Rect2(123.06, -16.61, 5.23, 6.29), 2],
	[Rect2(113.95, 27.08, 6.57, 6.39), 3],
]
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
const BUNGALOW_SOUTH_BACK := 17.05
const BUNGALOW_SOUTH_APRON := Rect2(90.80, 22.05, 30.10, 4.50)
const BUNGALOW_DINING_SE := Vector2(93.05, 24.05)
const BUNGALOW_STALL_VENDOR_NW := Vector2(72.10, -1.76)
const BUNGALOW_STALL_VENDOR_NE := Vector2(105.70, -1.76)
const BUNGALOW_HARDWARE_FRONT := Vector2(79.45, -6.60)
const BUNGALOW_HARDWARE_WIDTH := 8.60
const BUNGALOW_HARDWARE_APRON := Rect2(BUNGALOW_HARDWARE_FRONT - Vector2(BUNGALOW_HARDWARE_WIDTH * 0.5, 0),
	Vector2(BUNGALOW_HARDWARE_WIDTH, 1.50))
const VILLAGE_WELDER_OFFSET := Vector2(-2.36, 0.76)
const VILLAGE_WELD_REACH := 0.52
const VILLAGE_WELD_SEAM_Y := 0.244
const BUNGALOW_ROOM_WOMAN_SE_PINK := Vector2(98.81, 21.37)
const CHESS_TABLE := Vector2(81.25, -32.36)
const CHESS_SEAT_DISTANCE := 0.65


enum SignalPhase { EAST_GREEN, EAST_AMBER, ALL_RED_AFTER_EAST, NORTH_GREEN, NORTH_AMBER, ALL_RED_AFTER_NORTH }

# Keep these entrance axes aligned with the stair bays in build_residences.py.
const WEST_BAYS := [
	[-46.65, -41.55, "春兰理发", "barber", "#917971"],
	[-41.55, -35.05, "安居房产", "realty", "#3b6957"],
	[-35.05, -32.4, "1 单元", "unit", "#37576b"],
	[-32.4, -26.4, "王记炒货铺", "roastery", "#94473c"],
	[-26.4, -19.30, "蜜雪冰城", "tea", "#b83f3a"],
	[-19.30, -16.65, "2 单元", "unit", "#37576b"],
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
	[37.45, 40.10, "2 单元", "unit", "#37576b"],
	[40.10, 47.25, "李记盖浇饭", "food", "#a45c43"]
]

const TEA_X := (WEST_BAYS[4][0]+WEST_BAYS[4][1])*.5
const REALTY_X := (WEST_BAYS[1][0]+WEST_BAYS[1][1])*.5
const RICE_X := (EAST_BAYS[7][0]+EAST_BAYS[7][1])*.5
const INNER_UNITS := [-34.6, -15.2, 15.2, 34.6]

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
	"兴华县人力资源市场": {"open": 8.5, "close": 17.0, "hours": "08:30-17:00"},
	"零工驿站": {"sign_id": "labor_kiosk", "open": 5.5, "close": 12.0, "hours": "05:30-12:00"},
	"早点摊": {"open": 5.0, "close": 10.0, "hours": "05:00-10:00"},
	"鑫诚劳务": {"open": 6.0, "close": 17.0},
	"众发人力": {"open": 6.0, "close": 18.0},
	"快印证件照": {"open": 8.0, "close": 20.0},
	"老王修鞋": {"open": 7.0, "close": 18.0},
	"禾兴小吃": {"open": 6.0, "close": 21.0},
	"手机贴膜": {"open": 8.0, "close": 20.0},
	"MOON 慢摇吧": {"sign_id": "starlight_moon", "open": 18.0, "close": 2.0},
	"ECHO 夜店": {"sign_id": "starlight_echo", "open": 21.0, "close": 4.0},
	"星光量贩 KTV": {"sign_id": "starlight_ktv", "open": 12.0, "close": 3.0},
	"邻里优选 24h": {"sign_id": "starlight_convenience", "open": 0.0, "close": 24.0},
	"老木烧烤 · 精酿": {"sign_id": "starlight_barbecue", "open": 17.0, "close": 3.0},
	"照野咖啡": {"open": 9.0, "close": 23.0},
	"星际电玩": {"open": 10.0, "close": 23.5},
	"星光国际酒店": {"open": 0.0, "close": 24.0},
}


# X is the inward normal. The second map coordinate is world Z.
static func nightlife_door(shop: Array) -> Vector2:
	var bounds: Rect2 = shop[1]
	return Vector2(bounds.end.x if shop[3] > 0.0 else bounds.position.x, bounds.get_center().y)


static func nightlife_yaw(shop: Array) -> float:
	return PI * 0.5 * float(shop[3])


static func nightlife_forecourt(shop: Array, distance: float = 3.0) -> Vector2:
	return nightlife_door(shop) + Vector2(float(shop[3]) * distance, 0.0)


# The western terraces share the same table/seat origins as the Blender patio.
static func terrace_center(index: int, offset: float) -> Vector2:
	return nightlife_forecourt(NIGHTLIFE_STOREFRONTS[index],1.76) + Vector2(0,offset)


static func playable(at: Vector2, radius: float) -> bool:
	if not LIMITS.grow(-radius).has_point(at):
		return false
	# Join overlapping surfaces before shrinking the outline for the player's radius.
	if SCHOOL_LINK.grow(-radius).has_point(at) or SCHOOL_NORTH_WALK.grow(-radius).has_point(at):
		return true
	if Rect2(64,-113,66,67).grow(-radius).has_point(at): return true
	if NORTH_EXPANSION.grow(-radius).has_point(at) or WEST_NORTH_LINK.grow(-radius).has_point(at) or NORTH_PASSAGE.grow(-radius).has_point(at):
		return true
	if SOUTH_EXPANSION.grow(-radius).has_point(at) or NIGHTLIFE_NORTH_APPROACH.grow(-radius).has_point(at):
		return true
	if SOUTH_JOIN.position.x + radius <= at.x and at.x <= SOUTH_JOIN.end.x - radius:
		if SOUTH_JOIN.position.y <= at.y and at.y <= SOUTH_EXPANSION.position.y + radius:
			return true
	return LEGACY_LIMITS.grow(-radius).has_point(at) and (at.x >= DISTRICT_EDGE + radius
		or (at.y >= -39.8 + radius and at.y <= 55.8 - radius))


static func expansion_ground_height(at: Vector2) -> float:
	if SCHOOL_ROAD.has_point(at):
		return EXPANSION_ROAD_HEIGHT
	for road: Rect2 in NORTH_ROADS + SOUTH_ROADS:
		if road.has_point(at):
			return EXPANSION_ROAD_HEIGHT
	if WEST_NORTH_LINK.has_point(at) and at.x >= WEST_ROAD_WEST and at.x <= WEST_ROAD_EAST:
		return EXPANSION_ROAD_HEIGHT
	if MARKET_GROUND.has_point(at) or NORTH_EXPANSION.has_point(at) or WEST_NORTH_LINK.has_point(at) or SOUTH_EXPANSION.has_point(at):
		return EXPANSION_WALK_HEIGHT
	return -1.0


static func shop_hours(name: String) -> Vector2:
	var shop: Dictionary = SHOP_SCHEDULES[name]
	return Vector2(shop.open, shop.close)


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
	if MARKET_GROUND.has_point(at): return "兴华人力资源市场"
	if SITE.distance_to(at)<5: return "客运站工地"
	if HOSPITAL.distance_to(at)<5: return "兴华医院"
	if SCHOOL_LINK.has_point(at):
		return "学文路"
	if NORTH_EXPANSION.has_point(at) or WEST_NORTH_LINK.has_point(at):
		if JIANSHE_ROAD.has_point(at):
			return "建设北路"
		if LABOR_MARKET.grow(1.5).has_point(at):
			return "兴华人力资源市场"
		if WEST_NORTH_ROAD.grow(1.5).has_point(at) or WEST_NORTH_LINK.has_point(at):
			return "西环路"
		if BRANCH_NORTH_ROAD.grow(1.5).has_point(at):
			return "兴华路北段"
		return "建设北路"
	if NORTH_PASSAGE.has_point(at):
		return "兴华北巷"
	if BINJIANG_SOUTH_ROAD.has_point(at):
		return "滨江南路"
	if NIGHTLIFE_NORTH_APPROACH.has_point(at) or NIGHTLIFE_SOUTH_PLAZA.has_point(at):
		return "星光里"
	if SOUTH_EXPANSION.has_point(at):
		if XINCHENG_AVENUE.grow(1.2).has_point(at):
			return "新城大道"
		if LUXURY_TOWERS.grow(1.5).has_point(at):
			return "滨江华府"
		if LUXURY_VILLAS.grow(1.7).has_point(at):
			return "滨江华府·御墅"
		if WEST_SOUTH_ROAD.grow(1.0).has_point(at):
			return "西环路"
		if BRANCH_SOUTH_ROAD.grow(1.0).has_point(at) and not NIGHTLIFE_WALK.has_point(at):
			return "兴华路南段"
		return "星光里" if at.x >= BINJIANG_SOUTH_ROAD.end.x else "新城大道"
	if RIVERSIDE_PARK.has_point(at):
		return "兴华河滨公园"
	if at.x >= WEST_ROAD_WEST and at.x < WEST_ROAD_EAST:
		return "西环路"
	if WENMING_EAST_JOIN.has_point(at):
		return "文明路"
	if at.x < -48.5:
		if at.y >= RIVER_NORTH_EDGE - 0.35 and at.y < RIVER_SOUTH_EDGE:
			return "河滨桥"
		if at.y < -1.0 and at.x >= WEST_SCHOOL_LEFT - 3.5:
			return "兴华职业技术学校"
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

# Furniture and ambient diners share a single seat transform. Local +Z faces the table.
static func hotpot_seat(table: int, seat: int) -> Transform3D:
	var center := HOTPOT_TABLES[table]
	var booth := table < HOTPOT_BOOTHS
	var yaw: float = (PI if seat%2 else 0.) if booth else [0.,PI,PI*.5,-PI*.5][seat]
	var facing := Basis(Vector3.UP,yaw)
	var pos := Vector3(center.x,.24,center.y) - facing.z*(.91 if booth else 1.)
	if booth:
		pos.x += .38 if seat in [0,3] else -.38
	return Transform3D(facing,pos)
