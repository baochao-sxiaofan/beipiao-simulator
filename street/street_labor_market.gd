@tool
extends "res://street/labor_facilities.gd"

const HALL_BASE := 0.65
const HALL_FIRST_TOP := 4.82
const HALL_TOP := 11.35
const HALL_DOOR_HALF := 2.0
const HALL_STEP_DEPTH := 0.33
const HALL_STEP_COUNT := 5
const NPC = preload("res://street/street_npc.gd")
const Avatar = preload("res://street/street_avatar.gd")

var ceiling: Node3D
var upper_offices: Node3D
var hall_people := Node3D.new()
var fair_staff := Node3D.new()
var hall_shutter: Node3D
var morning_workers: Node3D
var cart_cover: Node3D
var hall_lamps: Array[Light3D] = []
var hall_closed := false


func _ready() -> void:
	prepare_expansion()
	paint = {
		"stone": ink("LaborGranite", Color("#aca79b"), 10, 0.30),
		"wall": ink("LaborHallLimestone", Color("#c3bcae"), 10, 0.22),
		"dark": ink("LaborGraniteDark", Color("#6e6b65"), 10, 0.25),
		"blue": ink("LaborCorrugatedBlue", Color("#536d80"), 9, 0.33),
		"red": ink("LaborBanner", Color("#a2433a"), 6, 0.21),
		"paper": ink("LaborJobsPaper", Color("#d9d1b9"), 11, 0.24),
		"paving": ink("LaborPermeablePavers", Color("#96938a"), 2, 0.32),
		"cedar": ink("LaborWornSeat", Color("#8a7862"), 5, 0.25),
		"screen": ink("LaborDotMatrix", Color("#9f3e30"), 8, 0.14),
		"oil": ink("LaborPavementStain", Color("#78766b"), 3, 0.45),
	}
	materials[paint.blue].set_shader_parameter("patina_strength", 0.60)
	register_night_glow(paint.screen, 0.06, 0.58)
	_materials()
	_north_roads()
	_yard()
	_reserved_site()
	_plaza()
	_outdoor_fair()
	_hall()
	_shops_and_vans()
	_waiting_workers()


func update_operations(hour: float, player_at: Vector2) -> void:
	var hours := Layout.shop_hours("兴华县人力资源市场")
	var open := hour >= hours.x and hour < hours.y
	hall_closed = not open and not Layout.LABOR_HALL.grow(0.7).has_point(player_at)
	hall_shutter.visible = hall_closed
	hall_people.visible = open
	fair_staff.visible = open
	for lamp in hall_lamps:
		lamp.visible = open
	for item in office_lights:
		item.lamp.visible = hour>=item.hours.x and hour<item.hours.y
	var breakfast := Layout.shop_hours("早点摊")
	cart_cover.visible = hour < breakfast.x or hour >= breakfast.y
	morning_workers.visible = hour >= breakfast.x and hour < 12.0


func blocks_closed_hall(at: Vector2, radius: float) -> bool:
	if not hall_closed:
		return false
	var doorway := center_rect(Layout.LABOR_HALL_ENTRY, Vector2(HALL_DOOR_HALF * 2.0, 0.24))
	return at.distance_squared_to(at.clamp(doorway.position, doorway.end)) < radius * radius


func _north_roads() -> void:
	var old_walks: Array[Rect2] = [
		Layout.SCHOOL_ROAD,
		Rect2(Layout.NORTH_EXPANSION.position.x, Layout.BRANCH_END_NORTH, 4.8, Layout.NORTH_EXPANSION.end.y - Layout.BRANCH_END_NORTH),
		Rect2(Layout.WEST_ROAD_EAST, Layout.BRANCH_END_NORTH, 4.7, 1.0),
		Rect2(Layout.WEST_ROAD_EAST, Layout.JIANSHE_ROAD_Z.y, 4.7, Layout.NORTH_EXPANSION.end.y - Layout.JIANSHE_ROAD_Z.y),
		Rect2(Layout.JUNCTION_EAST, Layout.BRANCH_END_NORTH, 3.8, Layout.NORTH_EXPANSION.end.y - Layout.BRANCH_END_NORTH),
		Rect2(Layout.JUNCTION_WEST - 3.8, Layout.BRANCH_END_NORTH, 3.8, 1.0),
		Rect2(Layout.JUNCTION_WEST - 3.8, Layout.JIANSHE_ROAD_Z.y, 3.8, Layout.NORTH_EXPANSION.end.y - Layout.JIANSHE_ROAD_Z.y),
	]
	var old_lanes: Array[Rect2] = [
		Rect2(Layout.WEST_ROAD_WEST, Layout.BRANCH_END_NORTH, 9.0, Layout.NORTH_EXPANSION.end.y - Layout.BRANCH_END_NORTH),
		Rect2(Layout.JUNCTION_WEST, Layout.BRANCH_END_NORTH, Layout.BRANCH_ROAD_X.y - Layout.BRANCH_ROAD_X.x,
			Layout.NORTH_EXPANSION.end.y - Layout.BRANCH_END_NORTH),
	]
	lay_ground("NorthPavement", Layout.NORTH_EXPANSION, Layout.NORTH_ROADS, old_walks, old_lanes)
	begin_section(self, "JiansheJunctions")
	var east_west := Vector2(Layout.WEST_ROAD_EAST, Layout.JUNCTION_WEST)
	var north_south := Layout.JIANSHE_ROAD_Z
	curb_run(east_west, north_south.x, -1., true, true, true)
	curb_run(Vector2(east_west.x,Layout.SCHOOL_ROAD.position.x),north_south.y,1.,true,true,true)
	curb_run(Vector2(Layout.SCHOOL_ROAD.end.x,east_west.y),north_south.y,1.,true,true,true)
	center_line(Layout.JIANSHE_ROAD.grow_individual(-4.0, 0.0, -4.0, 0.0), true)
	for lane in [Layout.WEST_NORTH_ROAD, Layout.BRANCH_NORTH_ROAD]:
		var road_x := Vector2(lane.position.x, lane.end.x)
		var west_junction: bool = lane == Layout.WEST_NORTH_ROAD
		var inside := road_x.y if west_junction else road_x.x
		var side := 1.0 if west_junction else -1.0
		curb_run(Vector2(Layout.NORTH_ROAD_END, north_south.x), inside, side, false, false, true)
		curb_run(Vector2(Layout.NORTH_ROAD_END, Layout.BRANCH_END_NORTH), road_x.x if west_junction else road_x.y, -side, false)
		center_line(Rect2(lane.position, Vector2(lane.size.x, north_south.x - 4.0 - lane.position.y)), false)
		crossing(road_x, north_south.x - 1.22, true, -1.0)
		crossing(road_x, north_south.y + 1.22, true, 1.0)
		crossing(north_south, inside + side * 1.22, false, side)
		junction_signals(Vector2(inside + side * 0.63, north_south.x - 0.64), -side, 1.0, "建设北路")
	finish_section()
	begin_section(self, "JiansheStreetFurniture")
	for i in range(10):
		var x := lerpf(east_west.x + 9.0, east_west.y - 8.0, float(i) / 9.0)
		street_lamp(Vector2(x, north_south.x - 0.68), PI, i in [2, 5, 7, 9])
		if i % 2 == 0:
			street_lamp(Vector2(x, north_south.y + 0.68), 0.0)
	for x: float in [Layout.WEST_ROAD_EAST + 1.25, Layout.JUNCTION_WEST - 1.3]:
		street_trees([Vector2(x, -70.0), Vector2(x, -85.0), Vector2(x, -101.0)], "Jianshe")
	street_trees([Vector2(-78, -61), Vector2(-51, -61), Vector2(-27, -61), Vector2(32, -61)], "Jianshe")
	finish_section()


func _reserved_site() -> void:
	var bounds := Layout.LABOR_RESERVED_SITE
	begin_section(self, "CoachStationConstruction")
	slab(bounds, PAVEMENT, PAVEMENT + 0.025, road.soil)
	for z in [bounds.position.y, bounds.end.y]:
		span(bounds.position.x, bounds.end.x, PAVEMENT, 2.65, z - 0.055, z + 0.055, paint.blue)
		for x in range(ceili(bounds.size.x / 2.1)):
			var post_x := minf(bounds.end.x, bounds.position.x + x * 2.1)
			block(Vector3(post_x, 1.42, z), Vector3(0.075, 2.58, 0.17), road.silver)
		block(Vector3(bounds.get_center().x, 0.48, z), Vector3(bounds.size.x, 0.19, 0.13), paint.wall)
	for x in [bounds.position.x, bounds.end.x]:
		span(x - 0.055, x + 0.055, PAVEMENT, 2.65, bounds.position.y, bounds.end.y, paint.blue)
	text_front("兴华县长途客运站建设项目  ·  文明施工  安全第一",
		world(Vector2(bounds.get_center().x, bounds.end.y + 0.064), 1.63), 0.64, Color("#ebe6d6"))
	square_solid(bounds.grow(0.055))
	for i in range(2):
		var mast := world(bounds.position + Vector2(24 + 34 * i, 13 + 10 * i))
		var end := mast + Vector3.UP * (14.0 + i * 3.5)
		for j in range(4):
			var corner := Basis(Vector3.UP, j * PI * 0.5) * Vector3(0.38, 0, 0.38)
			bar(mast + corner, end + corner, 0.085, road.yellow)
		for j in range(12):
			var y := j * (end.y - mast.y) / 12.0
			bar(mast + Vector3(-0.39, y, 0.39), mast + Vector3(0.39, y + 1.1, 0.39), 0.055, road.yellow)
		bar(end + Vector3(-5.6, 0, 0), end + Vector3(14, 0, 0), 0.41, road.yellow)
		bar(end + Vector3(-5.6, 0, 0), end + Vector3(0, 2.5, 0), 0.065, road.iron)
		bar(end + Vector3(0, 2.5, 0), end + Vector3(12, 0, 0), 0.065, road.iron)
		bar(end + Vector3(10, 0, 0), end + Vector3(10, -5.0, 0), 0.026, road.iron)
	var north_edge := Layout.NORTH_ROAD_END - 1.0
	span(Layout.NORTH_EXPANSION.position.x, Layout.NORTH_EXPANSION.end.x, PAVEMENT, 2.2, north_edge - 0.12, north_edge + 0.12, paint.blue)
	solid(Layout.NORTH_EXPANSION.position.x, Layout.NORTH_EXPANSION.end.x, north_edge - 0.12, north_edge + 0.12)
	finish_section()


func _plaza() -> void:
	var bounds := Layout.LABOR_MARKET
	var board := Layout.LABOR_JOB_BOARD
	var shelter := Layout.LABOR_SHELTER
	begin_section(self, "OutdoorJobsPlaza")
	upper_cover(Rect2(-8.7,-95.3,9.,8.6),2.41,4.25)
	slab(Rect2(bounds.position, Vector2(Layout.LABOR_HALL.position.x - bounds.position.x, bounds.size.y)),
		PAVEMENT, PAVEMENT + 0.005, paint.paving)
	for i in range(7):
		block(world(Vector2(bounds.position.x + 2.5 + i * 4.9, bounds.get_center().y), PAVEMENT + 0.006),
			Vector3(0.13, 0.008, bounds.size.y - 2.0), paint.stone)
	for i in range(22):
		var at := bounds.position + Vector2(1.5 + fmod(i * 3.7, 30.0), 5.8 + fmod(i * 2.9, 36.0))
		block(world(at, PAVEMENT + 0.013), Vector3(0.12 + (i % 5) * 0.14, 0.009, 0.22),
			paint.oil if i % 4 != 0 else paint.paper, Basis(Vector3.UP, i * 0.53))
	_job_board()
	_waiting_roof()
	for row in range(2):
		for i in range(3):
			build_slatted_bench(world(shelter + Vector2((i - 1) * 2.38, (row - 0.5) * 3.65)),
				PI * row, paint.cedar, road.silver)
	var kiosk := Layout.LABOR_KIOSK
	var kiosk_plot := center_rect(kiosk, Vector2(6.4, 3.7))
	var k := world(kiosk,0.)
	block(k+Vector3(0,1.585,-1.77),Vector3(6.4,2.89,.16),paint.cream)
	for side: float in [-1.,1.]:
		block(k+Vector3(side*3.12,1.58,0),Vector3(.16,2.87,3.7),paint.wall)
		block(k+Vector3(side*2.91,1.58,1.83),Vector3(.39,2.87,.181),paint.teal)
	block(k+Vector3(0,3.08,0),Vector3(6.88,.22,4.36),paint.navy)
	block(k+Vector3(0,2.671,1.959),Vector3(6.41,.728,.18),paint.teal)
	text_front("兴 华 零 工 驿 站",k+Vector3(0,2.71,2.063),.408,MILK)
	block(k+Vector3(0,.674,1.61),Vector3(5.75,1.045,.45),paint.oak)
	block(k+Vector3(0,1.21,1.65),Vector3(5.84,.097,.77),paint.tile)
	for i in 3:
		block(k+Vector3(1.85*(i-1),.725,1.86),Vector3(1.62,.54,.052),paint.navy)
		text_front(["免费饮水","岗位咨询","手机充电"][i],k+Vector3(1.85*(i-1),.725,1.895),.208,MILK)
		block(k+Vector3(1.85*(i-1),1.85,1.512),Vector3(1.81,1.19,.033),paint.glass)
		block(k+Vector3(1.85*(i-1)+.91,1.85,1.512),Vector3(.068,1.19,.09),road.iron)
	_monitor(k+Vector3(-.27,1.264,1.42))
	for i in 9:
		block(k+Vector3(1.14+.124*i,1.423,1.49),Vector3(.114,.334,.25),paint.blue if i%2 else paint.red)
	for i in 2:
		tube(k+Vector3(-2.1+.36*i,1.25,1.42),k+Vector3(-2.1+.36*i,1.74,1.42),.306,road.silver)
	_light(k+Vector3(0,2.15,.71),"零工驿站")
	_add_night_lamp(k+Vector3(0,3.18,2.77),Color("#ffe3b2"),1.06,6.)
	square_solid(kiosk_plot)
	var interaction := Area3D.new()
	interaction.name = "LaborJobBoard"
	interaction.position = world(board + Vector2(0, 1.2), 1.25)
	interaction.monitoring = false
	var reach := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(28.5, 2.0, 1.8)
	reach.shape = shape
	interaction.add_child(reach)
	section.add_child(interaction)
	_add_night_lamp(world(board + Vector2(0, 2.5), 3.9), Color("#e6d2ac"), 1.3, 10.0)
	finish_section()


func _hall() -> void:
	var bounds := Layout.LABOR_HALL
	var entry := Layout.LABOR_HALL_ENTRY
	var front := entry.y
	var back := bounds.position.y
	var left := bounds.position.x
	var right := bounds.end.x
	begin_section(self, "RecruitmentHallGroundFloor")
	upper_cover(bounds.grow_individual(.6,0.,.6,2.74),2.32,5.1)
	slab(bounds, PAVEMENT, HALL_BASE, paint.stone)
	span(left, left + 0.32, HALL_BASE, HALL_FIRST_TOP, back, front, paint.wall)
	span(right - 0.32, right, HALL_BASE, HALL_FIRST_TOP, back, front, paint.wall)
	span(left, right, HALL_BASE, HALL_FIRST_TOP, back, back + 0.35, paint.wall)
	square_solid(Rect2(left, back, 0.32, bounds.size.y))
	square_solid(Rect2(right - 0.32, back, 0.32, bounds.size.y))
	square_solid(Rect2(left, back, bounds.size.x, 0.35))
	for wing in [Vector2(left, entry.x - HALL_DOOR_HALF), Vector2(entry.x + HALL_DOOR_HALF, right)]:
		solid(wing.x, wing.y, front - 0.16, front + 0.05)
	span(left,right,3.7,HALL_FIRST_TOP,front-.16,front+.087,paint.wall)
	_hall_face()
	for i in range(HALL_STEP_COUNT):
		var tread := Rect2(entry.x - 4.6, front + i * HALL_STEP_DEPTH, 9.2, HALL_STEP_DEPTH)
		slab(tread, PAVEMENT, HALL_BASE - i * 0.10, paint.stone)
	var rail_x := entry.x - 4.45
	tube(Vector3(rail_x, 1.43, front + 0.08), Vector3(rail_x, 0.97, front + 1.62), 0.052, road.silver)
	for i: int in [0, 4]:
		var z := front + i * HALL_STEP_DEPTH + 0.14
		tube(Vector3(rail_x, 0.67 - i * 0.10, z), Vector3(rail_x, 1.39 - i * 0.10, z), 0.042, road.silver)
	solid(rail_x-.04,rail_x+.04,front+.08,front+1.62)
	_build_hall_ramp()
	var led := world(Vector2(right - 4.9, front + 0.08), 3.28)
	block(led, Vector3(8.3, 0.57, 0.16), road.iron)
	block(led + Vector3(0, 0, 0.09), Vector3(8.12, 0.42, 0.019), paint.screen)
	text_front("今日岗位  电工 6 名  /  焊工 4 名  /  厨师 3 名", led + Vector3(0, 0, 0.108),
		0.25, Color("#ffd59f")).shaded = false
	finish_section()
	begin_section(self, "HallCeiling")
	ceiling = section
	upper_cover(bounds,4.51,4.82)
	var overhead := center_rect(bounds.get_center(), bounds.size - Vector2(0.75, 0.75))
	slab(overhead, HALL_FIRST_TOP - 0.14, HALL_FIRST_TOP, paint.wall)
	for i in 22:
		block(Vector3(36.,4.66,-103.1+i*1.2),Vector3(23.31,.048,.028),paint.dark)
	for i in 19:
		block(Vector3(25.23+i*1.2,4.66,-90.5),Vector3(.027,.048,26.26),paint.dark)
	for column in range(2):
		for row in range(3):
			var lamp_at := bounds.position + Vector2(5.0 + column * 12.6, 5.0 + row * 7.5)
			block(world(lamp_at, HALL_FIRST_TOP - 0.19), Vector3(3.40, 0.14, 0.56), road.silver)
			block(world(lamp_at, HALL_FIRST_TOP - 0.27), Vector3(3.19, 0.039, 0.44), paint.paper)
			hall_lamps.append(add_omni_light(world(lamp_at, 4.21), Color("#eceadc"), 1.46, 11.2, self))
	finish_section()
	begin_section(self, "HallFurnishings")
	_hall_interior()
	_inside()
	finish_section()
	begin_section(self, "RecruitmentHallClosingShutter")
	for i in range(24):
		block(Vector3(entry.x, HALL_BASE + 0.067 + i * 0.123, front - 0.028),
			Vector3(3.88, 0.127, 0.072), road.silver)
	hall_shutter = section
	hall_shutter.visible = false
	finish_section()
	begin_section(self, "RecruitmentHallUpperFloors")
	upper_offices = section
	slab(bounds, HALL_FIRST_TOP, HALL_TOP, paint.wall)
	_office_elevation()
	slab(bounds.grow(0.20), HALL_TOP - 0.22, HALL_TOP + 0.11, paint.dark)
	upper_cover(bounds.grow(0.20), HALL_FIRST_TOP, HALL_TOP + 0.11)
	finish_section()


func update_cutaway(eye: Vector3, target: Vector3) -> bool:
	var inside := Layout.LABOR_HALL.grow_individual(0.,0.,0.,2.7).has_point(Vector2(target.x,target.z))
	var covered := super.update_cutaway(eye,target)
	ceiling.visible = not inside
	upper_offices.visible = not inside
	return covered or inside


func _build_hall_ramp() -> void:
	var entry := Layout.LABOR_HALL_ENTRY
	var width := 1.65
	var length := 5.5-1.36
	var rise := HALL_BASE - PAVEMENT
	var x := entry.x + 5.6
	var ramp := world(Vector2(x, entry.y + 1.36 + length * 0.5), PAVEMENT + rise * 0.5 - 0.045)
	block(ramp, Vector3(width, 0.09, sqrt(length * length + rise * rise)), paint.stone, Basis(Vector3.RIGHT, atan2(rise, length)))
	for side in [-1, 1]:
		var inner := Vector3(x + side * width * 0.5, HALL_BASE + 0.83, entry.y+1.36)
		var outer := Vector3(inner.x, PAVEMENT + 0.83, entry.y + 1.36 + length)
		tube(inner, outer, 0.048, road.silver)
		for i in range(4):
			var top := inner.lerp(outer, i / 3.0)
			tube(top - Vector3.UP * 0.83, top, 0.034, road.silver)
		solid(inner.x - 0.07, inner.x + 0.07, inner.z, outer.z)
	# The ramp lands on a platform beside the staircase, connected to the entry.
	slab(Rect2(entry.x + 1.63, entry.y, 4.81, 1.36), PAVEMENT, HALL_BASE + 0.007, paint.stone)


func ground_height(at: Vector2) -> float:
	if Layout.LABOR_HALL.has_point(at):
		return HALL_BASE
	var relative := at - Layout.LABOR_HALL_ENTRY
	if relative.y >= 0.0:
		if relative.x >= 1.63 and relative.x <= 6.44 and relative.y < 1.36:
			return HALL_BASE
		if absf(relative.x) <= 4.6 and relative.y < HALL_STEP_COUNT * HALL_STEP_DEPTH:
			return HALL_BASE - floorf(relative.y / HALL_STEP_DEPTH) * 0.10
		if relative.x >= 4.775 and relative.x <= 6.425 and relative.y < 5.5:
			return lerpf(HALL_BASE, PAVEMENT, (relative.y-1.36) / (5.5-1.36))
	return -1.0


func _hall_interior() -> void:
	var bounds := Layout.LABOR_HALL
	var counter := Layout.LABOR_HALL_COUNTER
	var labels := ["求职登记", "职业介绍", "技能培训", "社保咨询", "岗位推荐", "档案查询", "合同咨询", "就业援助"]
	for i in range(8):
		var at := counter + Vector2((i - 3.5) * 2.5, 0)
		block(world(at, 1.02), Vector3(2.38, 0.74, 0.79), paint.wall)
		block(world(at, 1.425), Vector3(2.42, 0.071, 0.88), road.silver)
		block(world(at + Vector2(0, -0.27), 2.82), Vector3(2.26, 0.42, 0.14), paint.blue)
		text_front("%d号窗口  %s" % [i + 1, labels[i]], world(at + Vector2(0, -0.192), 2.82), 0.21, Color("#ece4d7"))
		square_solid(center_rect(at, Vector2(2.42, 0.88)))
	var vendors := ["兴华食品厂", "鑫源物业", "顺达物流", "兴华职校", "北辰机电", "禾兴餐饮"]
	for i in range(6):
		var booth := bounds.position + Vector2(15.37 + (i % 2) * 3.81, 9.0 + floorf(i / 2.0) * 3.1)
		block(world(booth - Vector2(0, 0.62), 1.94), Vector3(2.55, 2.56, 0.08), paint.wall)
		block(world(booth, 1.44), Vector3(1.60, 0.11, 0.64), paint.blue)
		text_front(vendors[i], world(booth - Vector2(0, 0.508), 2.92), 0.25, MILK)
		var pos := world(booth,0.)
		block(pos+Vector3(0,2.916,-.553),Vector3(2.535,.476,.039),paint.teal)
		text_front("B%02d  招聘岗位"%(i+1),pos+Vector3(-.563,2.288,-.546),.156,NAVY)
		text_front(["包装工   质检员","保安   保洁员","司机   分拣员","实训助教","焊工   学徒","服务员   厨师"][i],pos+Vector3(-.52,1.98,-.545),.117,NAVY)
		for side: float in [-1.,1.]:
			block(pos+Vector3(side*1.22,1.88,-.62),Vector3(.084,2.57,.148),road.silver)
			block(pos+Vector3(side*.71,1.03,0),Vector3(.071,.81,.551),road.silver)
		block(pos+Vector3(0,1.084,.309),Vector3(1.55,.664,.034),paint.navy)
		text_front("面 试 登 记",pos+Vector3(0,1.13,.339),.157,MILK)
		block(pos+Vector3(-.31,1.517,.064),Vector3(.37,.056,.29),paint.paper)
		_chair(pos+Vector3(.14,.65,.922),-1.)
		square_solid(center_rect(booth, Vector2(2.55, 1.40)))
	var notice := bounds.position + Vector2(0.339, 16.8)
	block(world(notice, 2.42), Vector3(0.04, 1.45, 3.75), paint.blue)
	text_front("诚信招聘  拒绝收费\n谨防求职诈骗", world(notice + Vector2(0.027, 0), 2.42),
		0.34, Color("#ece1ce"), PI * 0.5)
	var number_screen := counter + Vector2(0, -0.70)
	for dx: float in [-3.,3.]:
		tube(world(number_screen+Vector2(dx,0),3.72),world(number_screen+Vector2(dx,0),4.7),.041,road.iron)
	block(world(number_screen, 3.47), Vector3(7.65, 0.58, 0.13), road.iron)
	text_front("请 A013 号到 2 号窗口办理", world(number_screen + Vector2(0, 0.071), 3.48),
		0.29, Color("#e79874")).shaded = false
	var counter_anchor := Marker3D.new()
	counter_anchor.name = "LaborHallCounter"
	counter_anchor.position = world(counter + Vector2(0, 1.35), HALL_BASE)
	section.add_child(counter_anchor)


func _shops_and_vans() -> void:
	var row := Layout.LABOR_STORE_ROW
	var names := ["鑫诚劳务", "众发人力", "快印证件照", "老王修鞋", "禾兴小吃", "手机贴膜"]
	begin_section(self, "JiansheLaborStorefronts")
	upper_cover(row.grow(.47),2.11,4.)
	slab(row,2.78,3.8,paint.dark)
	slab(row.grow(.12),3.8,3.936,paint.wall)
	for i in 6:
		block(Vector3(-6.55+4.9*i,4.26,-67.1),Vector3(.93,.71,.46),road.silver)
	square_solid(row)
	for i in range(names.size()):
		var x := row.position.x + (i + 0.5) * row.size.x / names.size()
		var z := row.end.y
		_row_shop(i,names[i],x,z)
	finish_section()
	begin_section(self,"MarketPickup")
	for i in range(3):
		var at := Vector2(3.0 + i * 6.0, row.position.y - 8.8)
		build_van(world(at), paint.wall if i % 2 == 0 else paint.blue, road.iron, road.glass, road.white,
			road.red, road.blue, road.rubber, road.silver)
		_parked_hitbox(Transform3D(Basis.IDENTITY, world(at)), Vector2(2.11, 0.91))
		block(world(at + Vector2(0, 0.882), 1.38), Vector3(2.80, 0.35, 0.032), paint.red)
		text_front("招工 · 日结", world(at + Vector2(0, 0.904), 1.38), 0.22, Color("#efdbbb"))
	var cart := Layout.LABOR_BREAKFAST
	for i in 13:
		block(world(cart+Vector2((i-6)*.198,.76),2.398),Vector3(.197,.242,.034),paint.red if i%2 else paint.paper)
	for i in 3:
		for j in 4:
			var p := world(cart+Vector2(-.67+i*.62,.05),1.61+j*.108)
			tube(p,p+Vector3.UP*.094,.512,paint.oak)
			tube(p,p+Vector3.UP*.015,.522,paint.dark)
	block(world(cart, 1.09), Vector3(2.21, 0.96, 1.05), road.silver)
	block(world(cart, 2.55), Vector3(2.64, 0.12, 1.54), paint.red)
	for x in [-1.0, 1.0]:
		for z in [-0.49, 0.49]:
			tube(world(cart + Vector2(x, z), 1.28), world(cart + Vector2(x, z), 2.53), 0.043, road.silver)
			tube(world(cart + Vector2(x, z), 0.46), world(cart + Vector2(x, z + 0.1), 0.46), 0.52, road.rubber)
	for i in range(3):
		var at := world(cart + Vector2(-0.67 + i * 0.62, 0.05), 1.70)
		tube(at - Vector3.UP * 0.14, at + Vector3.UP * 0.14, 0.44, paint.cedar)
	var cart_light := storefront_sign_material("LaborBreakfastSign", paint.red, Layout.shop_hours("早点摊"))
	block(world(cart + Vector2(0, 0.785), 2.45), Vector3(2.25, 0.34, 0.034), cart_light)
	lightbox_lettering(cart_light, text_front("包子 · 豆浆 · 煎饼", world(cart + Vector2(0, 0.81), 2.45), 0.22, Color("#e9d7b7")))
	square_solid(center_rect(cart, Vector2(2.35, 1.16)))
	for i in range(5):
		_step_through_ebike(world(Vector2(row.end.x - 1.0 - i * 1.36, row.position.y - 2.0)), PI * 0.5,
			[Color("#6a7c75"), Color("#6c7a83"), Color("#827778")][i % 3])
	finish_section()
	begin_section(self, "BreakfastCartRainCover")
	block(world(cart, 1.716), Vector3(2.28, 1.02, 1.15), paint.blue)
	for i in range(4):
		block(world(cart + Vector2(-0.84 + i * 0.55, 0.58), 1.716), Vector3(0.035, 1.01, 0.031), paint.dark)
	cart_cover = section
	finish_section()


func _waiting_workers() -> void:
	hall_people.name = "HallVisitorsAndStaff"
	add_child(hall_people)
	fair_staff.name = "OutdoorRecruiters"
	add_child(fair_staff)
	for i in 2:
		_seated(_tent_center(i)+Vector2(.58,-.26),i,true,fair_staff)
	for i: int in [0,1,2,3,4,6,7]:
		_seated(Vector2(27.28+2.5*i,-100.52),i,true)
	_seated(Vector2(28.52,-83.68),9,true)
	for seat: Vector2 in [Vector2(1,0),Vector2(6,0),Vector2(3,1),Vector2(8,1),Vector2(2,2)]:
		_seated(Vector2(27.74+.62*seat.x,-94.96+2.*seat.y),int(seat.x),false)
	morning_workers = Node3D.new()
	morning_workers.name = "MorningJobSeekers"
	add_child(morning_workers)
	var clothing := ["#7d837e", "#655f52", "#626e77", "#85735f", "#5e665b"]
	var board := Layout.LABOR_JOB_BOARD
	var shelter := Layout.LABOR_SHELTER
	var poses: Array[Vector2] = [
		board + Vector2(-8.7, 1.3), board + Vector2(-5.3, 1.9), board + Vector2(-2.5, 1.1),
		board + Vector2(2.4, 2.2), board + Vector2(8.5, 1.7),
		shelter + Vector2(5.2, 0.7), shelter + Vector2(5.9, 1.8), shelter + Vector2(7.1, 0.4),
		Layout.LABOR_BREAKFAST + Vector2(0.2, 1.7), Layout.LABOR_BREAKFAST + Vector2(1.4, 1.5),
	]
	for i in range(poses.size()):
		var worker := NPC.new()
		worker.name = "Applicant%d" % i
		worker.role = NPC.Role.JOB_SEEKER if i % 3 != 0 else NPC.Role.PHONE
		worker.avatar_model = [Avatar.Model.MAN_1, Avatar.Model.MAN_2, Avatar.Model.MAN_3][i % 3]
		worker.outfit = clothing[i % clothing.size()]
		worker.trousers = "#575754" if i % 2 == 0 else "#4b4f54"
		worker.skin_color = "#ad9079" if i % 3 == 0 else "#b39a82"
		worker.position = world(poses[i])
		worker.rotation.y = PI + 0.19 * (i % 4) if i < 5 or i >= 8 else TAU * (i % 3) / 3.0
		morning_workers.add_child(worker)
	begin_section(self, "TradePlacards")
	var trade_names := ["木工", "电焊", "水电", "搬家", "刷墙"]
	for i in range(trade_names.size()):
		var at := shelter + Vector2(-3.2 + i * 1.53, 3.27)
		block(world(at, 0.51), Vector3(0.62, 0.53, 0.085), paint.cedar, Basis(Vector3.RIGHT, -0.14))
		text_front(trade_names[i], world(at + Vector2(0, 0.056), 0.51), 0.26, Color("#342b23"))
		square_solid(center_rect(at, Vector2(0.63, 0.13)))
	finish_section()


func _seated(at: Vector2, index: int, staff: bool, group: Node3D = hall_people) -> void:
	var person := NPC.new()
	person.role = NPC.Role.CHESS
	person.young_woman = index % 2 == 1
	person.avatar_model = (Avatar.Model.WOMAN_1 if person.young_woman else Avatar.Model.MAN_1) + index % 3
	person.outfit = "#9bb6c3" if staff else ["#8b5343","#73614b","#526975"][index%3]
	person.position = world(at,HALL_BASE if group == hall_people else PAVEMENT)
	person.rotation.y = 0. if staff else PI
	group.add_child(person)
