@tool
extends "res://street/labor_facilities.gd"

const Listings = preload("recruitment.gd")
const SiteFinish = preload("site_finish.gd")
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
var applicants := Node3D.new()
var hall_shutter: Node3D
var morning_workers: Node3D
var cart_cover: Node3D
var hall_lamps: Array[Light3D] = []
var hall_closed := false
var call_display: ShaderMaterial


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
		"oil": ink("LaborPavementStain", Color("#78766b"), 3, 0.45),
	}
	materials[paint.blue].set_shader_parameter("patina_strength", 0.60)
	_materials()
	_yard()
	_plaza()
	_outdoor_fair()
	_hall()
	_shops_and_vans()
	_waiting_workers()
	# The architectural drawings use local coordinates. Place all market features together.
	var shift := Vector3(Layout.MARKET_OFFSET.x,0,0)
	for group in get_children():
		if group in [hall_people,applicants,morning_workers,fair_staff]:
			for child in group.get_children():
				child.position += shift
		else:
			group.position += shift
	for i in obstruction.size():
		obstruction[i].position += Layout.MARKET_OFFSET
	for space in parking_spaces:
		space.world_to_vehicle = space.world_to_vehicle * Transform2D(0,-Layout.MARKET_OFFSET)
	for row in camera_covers:
		camera_covers[row].position += shift
	_north_roads()
	_reserved_site()
	_services()


func update_operations(hour: float, player_at: Vector2) -> void:
	var hours := Layout.shop_hours("兴华县人力资源市场")
	var open := hour >= hours.x and hour < hours.y
	hall_closed = not open and not Layout.LABOR_HALL.grow(0.7).has_point(player_at)
	hall_shutter.visible = hall_closed
	hall_people.visible = open
	if call_display:
		call_display.set_shader_parameter("powered", open)
	fair_staff.visible = open
	for lamp in hall_lamps:
		lamp.visible = open
	for item in office_lights:
		item.lamp.visible = hour>=item.hours.x and hour<item.hours.y
	var breakfast := Layout.shop_hours("早点摊")
	cart_cover.visible = hour < breakfast.x or hour >= breakfast.y
	applicants.visible = hour >= breakfast.x and hour < hours.y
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
		street_lamp(Vector2(48.3 if absf(x-Layout.SITE.x)<4. else x, north_south.x - 0.68), PI, i in [2, 5, 7, 9])
		if i % 2 == 0:
			street_lamp(Vector2(x, north_south.y + 0.68), 0.0)
	for x: float in [Layout.WEST_ROAD_EAST + 1.25, Layout.JUNCTION_WEST - 1.3]:
		street_trees([Vector2(x, -70.0), Vector2(x, -85.0), Vector2(x, -101.0)], "Jianshe")
	street_trees([Vector2(-78, -61), Vector2(-51, -61), Vector2(-27, -61), Vector2(28, -61)], "Jianshe")
	finish_section()


func _reserved_site() -> void:
	materials["Hoarding"] = SiteFinish.steel(Color("#476275"),1.7,.25)
	materials["Footing"] = SiteFinish.surface("dirty_concrete",Color("#a9a496"),2.45,.25)
	materials["Portal"] = SiteFinish.steel(Color("#15518a"),1.64,.12)
	materials["GateIron"] = SiteFinish.steel(Color("#898981"),.83,.59)
	var bounds := Layout.LABOR_RESERVED_SITE
	begin_section(self, "CoachStationConstruction")
	materials["Excavation"] = SiteFinish.surface("dirt_floor",Color("#99866d"),4.,.32)
	slab(bounds, PAVEMENT, PAVEMENT + 0.025, "Excavation")
	# Temporary cabins and the storage lane on the adjoining plot.
	for i in 4:
		var cabin := Vector3(-.33,1.65,-67.8-i*6.47)
		block(cabin,Vector3(3.17,2.87,6.08),paint.cream)
		block(cabin+Vector3.UP*1.47,Vector3(3.41,.14,6.31),"Portal")
		for rib in 19:
			block(cabin+Vector3(-1.58+rib*.175,1.569,0),Vector3(.045,.056,6.25),"Hoarding")
		for side in [-1,1]:
			block(cabin+Vector3(1.6,0,side*2.94),Vector3(.09,2.88,.11),"Portal")
			block(cabin+Vector3(1.6,.25,side*1.86),Vector3(.055,1.08,1.33),paint.window)
			block(cabin+Vector3(1.64,.25,side*1.86),Vector3(.044,1.1,.052),"GateIron")
		block(cabin+Vector3(1.605,-.37,0),Vector3(.066,2.1,.94),"Hoarding")
		block(cabin+Vector3(1.79,-1.36,0),Vector3(.49,.15,1.21),"Footing")
	for i in 7:
		for j in 3:
			var p := Vector3(19.6+i*4.14,.52,-96.5-j*3.57)
			block(p,Vector3(3.37,.67,2.7),"Footing")
			for k in 4:
				tube(p+Vector3(-1.41,.64,k*.63-.95),p+Vector3(1.41,.64,k*.63-.95),.57,"Footing")
	for z in [bounds.position.y, bounds.end.y]:
		var runs := [Vector2(bounds.position.x,bounds.end.x)]
		if z == bounds.end.y:
			runs = [Vector2(bounds.position.x,36.3),Vector2(46.16,bounds.end.x)]
		for run in runs:
			span(run.x,run.y,PAVEMENT,2.65,z-.055,z+.055,"Hoarding")
			for i in ceili((run.y-run.x)/2.1):
				block(Vector3(run.x+i*2.1,1.42,z),Vector3(.075,2.58,.17),road.silver)
			block(Vector3((run.x+run.y)*.5,.48,z),Vector3(run.y-run.x,.19,.13),paint.wall)
			if z==bounds.end.y:
				var width: float = run.y-run.x
				block(Vector3(run.x+width*.5,.36,z),Vector3(width,.42,.24),"Footing")
				block(Vector3(run.x+width*.5,2.65,z),Vector3(width,.098,.22),"GateIron")
				for i in int(width/.152):
					block(Vector3(run.x+i*.152,.5+1.054,z+.066),Vector3(.046,2.106,.037),"Hoarding")
	for x in [bounds.position.x, bounds.end.x]:
		span(x - 0.055, x + 0.055, PAVEMENT, 2.65, bounds.position.y, bounds.end.y, paint.blue)
	text_front("兴华县长途客运站建设项目  ·  文明施工  安全第一",
		world(Vector2(bounds.get_center().x, bounds.end.y + 0.102), 1.63), 0.64, Color("#ebe6d6"))
	square_solid(bounds.grow(0.055))
	for i in range(2):
		var mast := world(bounds.position + Vector2(24 + 34 * i, 13 + 10 * i))
		var end := mast + Vector3.UP * (14.0 + i * 3.5)
		for j in range(4):
			var corner := Basis(Vector3.UP, j * PI * 0.5) * Vector3(0.38, 0, 0.38)
			bar(mast + corner, end + corner, 0.085, road.yellow)
		for j in 13:
			var rise: float = (end.y-mast.y)/13.
			var level := mast+Vector3.UP*rise*j
			for face in 4:
				var rot := Basis(Vector3.UP,face*PI/2)
				bar(level+rot*Vector3(-.38,0,.38),level+rot*Vector3(.38,0,.38),.053,road.yellow)
				bar(level+rot*Vector3(-.38,0,.38),level+rot*Vector3(.38,rise,.38),.052,road.yellow)
		for i_arm in 24:
			var start := end+Vector3(-5.6+i_arm*.81,0,0)
			for side in [-1,1]:
				var low := start+Vector3(0,0,side*.34)
				bar(low,low+Vector3.RIGHT*.81,.075,road.yellow)
				bar(low,start+Vector3(.405,.68,0),.05,road.yellow)
				bar(low+Vector3.RIGHT*.81,start+Vector3(.405,.68,0),.05,road.yellow)
		bar(end+Vector3(-5.6,.68,0),end+Vector3(13.88,.68,0),.085,road.yellow)
		block(end+Vector3(-4.74,-.31,0),Vector3(1.65,.96,.92),"Footing")
		block(end+Vector3(.85,-.79,.46),Vector3(1.19,1.64,1.08),road.yellow)
		block(end+Vector3(.85,-.67,1.01),Vector3(1.07,1.04,.04),paint.window)
		block(end+Vector3(10,-5,0),Vector3(.33,.44,.23),road.yellow)
		bar(end + Vector3(-5.6, 0, 0), end + Vector3(14, 0, 0), 0.41, road.yellow)
		bar(end + Vector3(-5.6, 0, 0), end + Vector3(0, 2.5, 0), 0.065, road.iron)
		bar(end + Vector3(0, 2.5, 0), end + Vector3(12, 0, 0), 0.065, road.iron)
		bar(end + Vector3(10, 0, 0), end + Vector3(10, -5.0, 0), 0.026, road.iron)
	var north_edge := Layout.NORTH_ROAD_END - 1.0
	span(Layout.NORTH_EXPANSION.position.x, Layout.MARKET_GROUND.end.x, PAVEMENT, 2.2, north_edge - 0.12, north_edge + 0.12, paint.blue)
	solid(Layout.NORTH_EXPANSION.position.x, Layout.MARKET_GROUND.end.x, north_edge - 0.12, north_edge + 0.12)
	finish_section()


func _plaza() -> void:
	var bounds := Layout.MarketPlan.LABOR_MARKET
	var board := Layout.MarketPlan.LABOR_JOB_BOARD
	var shelter := Layout.MarketPlan.LABOR_SHELTER
	begin_section(self, "OutdoorJobsPlaza")
	upper_cover(Rect2(-8.7,-95.3,9.,8.6),2.41,4.25)
	slab(Rect2(bounds.position, Vector2(Layout.MarketPlan.LABOR_HALL.position.x - bounds.position.x, bounds.size.y)),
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
	var kiosk := Layout.MarketPlan.LABOR_KIOSK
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
	var bounds := Layout.MarketPlan.LABOR_HALL
	var entry := Layout.MarketPlan.LABOR_HALL_ENTRY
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
	var entry := Layout.MarketPlan.LABOR_HALL_ENTRY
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
	var bounds := Layout.MarketPlan.LABOR_HALL
	var counter := Layout.MarketPlan.LABOR_HALL_COUNTER
	var labels := ["求职登记", "职业介绍", "技能培训", "社保咨询", "岗位推荐", "档案查询", "合同咨询", "就业援助"]
	for i in range(8):
		var at := counter + Vector2((i - 3.5) * 2.5, 0)
		block(world(at, 1.02), Vector3(2.38, 0.74, 0.79), paint.wall)
		block(world(at, 1.425), Vector3(2.42, 0.071, 0.88), paint.laminate)
		block(world(at,1.463),Vector3(2.412,.005,.875),paint.clear)
		block(world(at + Vector2(0, -0.27), 2.82), Vector3(2.26, 0.42, 0.14), paint.blue)
		text_front("%d号窗口  %s" % [i + 1, labels[i]], world(at + Vector2(0, -0.192), 2.82), 0.21, Color("#ece4d7"))
		square_solid(center_rect(at, Vector2(2.42, 0.88)))
	for i in Listings.BOOTHS.size():
		var booth := Layout.MarketPlan.booth_center(i)
		block(world(booth - Vector2(0, 0.62), 1.94), Vector3(2.414, 2.488, 0.012), paint.panel)
		for h: float in [.702,2.613,3.19]:
			block(world(booth,h)+Vector3(0,0,-.62),Vector3(2.484,.032,.036),paint.brushed)
		var poster := world(booth,2.054)+Vector3(.623,0,-.611)
		block(poster,Vector3(.82,.984,.006),paint.blue_sheet if i%2 else paint.cream_sheet)
		block(poster+Vector3(0,.361,.005),Vector3(.82,.192,.006),paint.navy)
		text_front("现场招聘",poster+Vector3(0,.36,.011),.127,MILK)
		text_front(Listings.BOOTHS[i].street,poster+Vector3(0,.144,.011),.092,NAVY)
		text_front("应聘流程"+ "\n填写简历  ·  现场面谈"+ "\n登记后请等候通知",poster+Vector3(0,-.152,.011),.061,NAVY)
		block(world(booth, 1.44), Vector3(1.60, 0.041, 0.64), paint.laminate)
		block(world(booth,1.462),Vector3(1.592,.003,.633),paint.clear)
		block(world(booth,1.44)+Vector3(0,0,.321),Vector3(1.60,.038,.003),paint.laminate)
		block(world(booth,1.397),Vector3(1.56,.04,.6),paint.brushed)
		text_front(Listings.store_name(i), world(booth - Vector2(0, 0.603), 2.92), 0.25, MILK)
		var pos := world(booth,0.)
		block(pos+Vector3(0,2.916,-.61),Vector3(2.382,.476,.006),paint.teal)
		text_front("B%02d  招聘岗位"%(i+1),pos+Vector3(-.563,2.288,-.61),.156,NAVY)
		text_front(Listings.titles(i),pos+Vector3(-.52,1.98,-.61),.117,NAVY)
		for side: float in [-1.,1.]:
			block(pos+Vector3(side*1.211,1.935,-.62),Vector3(.035,2.54,.036),paint.brushed)
			block(pos+Vector3(side*1.22,1.935,-.6),Vector3(.005,2.53,.005),paint.edge)
			block(pos+Vector3(side*1.211,.669,-.62),Vector3(.082,.039,.419),paint.brushed)
			block(pos+Vector3(side*.71,1.03,0),Vector3(.042,.752,.042),paint.brushed)
			for end: float in [-1.,1.]:
				var foot := pos+Vector3(side*.71,.672,end*.244)
				bar(foot,pos+Vector3(side*.71,1.36,-end*.244),.028,paint.brushed)
				block(foot,Vector3(.061,.044,.074),paint.rubber)
		rounded_block(pos+Vector3(0,1.084,.309),Vector3(1.55,.664,.008),.003,paint.acrylic)
		for sx: float in [-.711,.711]:
			for y: float in [.808,1.353]:
				var fix := pos+Vector3(sx,y,.313)
				tube(fix,fix+Vector3(0,0,.009),.029,paint.edge)
		block(pos+Vector3(0,1.411,.314),Vector3(1.544,.004,.003),paint.clear)
		text_front("面 试 登 记",pos+Vector3(0,1.13,.318),.157,MILK)
		block(pos+Vector3(-.31,1.47,.064),Vector3(.37,.014,.29),paint.sheet)
		for j in 3:
			block(pos+Vector3(-.31+j*.006,1.478+j*.002,.064),Vector3(.297,.001,.21),paint.sheet,Basis(Vector3.UP,.04*j))
		tube(pos+Vector3(.045,1.469,.083),pos+Vector3(.119,1.469,.204),.011,paint.abs)
		block(pos+Vector3(.48,1.475,.078),Vector3(.303,.018,.104),paint.brushed)
		block(pos+Vector3(.48,1.55,.078),Vector3(.286,.143,.006),paint.acrylic)
		text_front("招聘咨询",pos+Vector3(.48,1.55,.085),.048,MILK)
		_chair(pos+Vector3(.14,.65,.922),-1.)
		square_solid(center_rect(booth, Vector2(2.55, 1.40)))
	var notice := bounds.position + Vector2(0.339, 16.8)
	block(world(notice, 2.42), Vector3(0.04, 1.45, 3.75), paint.blue)
	text_front("诚信招聘  拒绝收费\n谨防求职诈骗", world(notice + Vector2(0.027, 0), 2.42),
		0.34, Color("#ece1ce"), PI * 0.5)
	var number_screen := counter + Vector2(0, -0.70)
	for dx: float in [-3.,3.]:
		tube(world(number_screen+Vector2(dx,0),3.72),world(number_screen+Vector2(dx,0),4.7),.041,road.iron)
	call_display = _led_strip(world(number_screen,3.47),7.48,preload("res://street/textures/labor/queue.png"),false)
	var counter_anchor := Marker3D.new()
	counter_anchor.name = "LaborHallCounter"
	counter_anchor.position = world(counter + Vector2(0, 1.35), HALL_BASE)
	section.add_child(counter_anchor)


func _shops_and_vans() -> void:
	var row := Layout.MarketPlan.LABOR_STORE_ROW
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
	var cart := Layout.MarketPlan.LABOR_BREAKFAST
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
	applicants.name = "DayApplicants"
	add_child(applicants)
	var shelter := Layout.MarketPlan.LABOR_SHELTER
	var clusters := [
		[Vector2(-.68,1.1),Vector2(.24,.93),Vector2(.91,1.58),Vector2(-.36,2.02)],
		[Vector2(-.8,1.35),Vector2(.08,1.06),Vector2(.76,1.49)],
		[Vector2(-.87,1.3),Vector2(.03,.93),Vector2(.87,1.21),Vector2(.41,1.98)],
		[Vector2(-.65,1.14),Vector2(.31,1.04),Vector2(-.19,1.96),Vector2(.91,1.74)],
	]
	for i in ENTRY_BOARDS.size():
		for offset: Vector2 in clusters[i]:
			_applicant(ENTRY_BOARDS[i]+offset, ENTRY_BOARDS[i]+Vector2(offset.x*.53,0), applicants)
	for x: float in [-11.3,-7.9,-6.92,-.76,4.83,5.73,11.51]:
		_applicant(Layout.MarketPlan.LABOR_JOB_BOARD+Vector2(x,1.3+.32*sin(x)),Layout.MarketPlan.LABOR_JOB_BOARD+Vector2(x+.3,0),applicants)
	for i in 2:
		for offset: Vector2 in [Vector2(-.52,1.66),Vector2(.58,1.89)]:
			_applicant(_tent_center(i)+offset,_tent_center(i),fair_staff)
	for offset: Vector2 in [Vector2(-8.7,1.3),Vector2(-5.3,1.9),Vector2(-2.5,1.1),Vector2(2.4,2.2),Vector2(8.5,1.7)]:
		_applicant(Layout.MarketPlan.LABOR_JOB_BOARD+offset,Layout.MarketPlan.LABOR_JOB_BOARD+Vector2(offset.x,0),morning_workers)
	for offset: Vector2 in [Vector2(5.2,.7),Vector2(4.57,1.8),Vector2(5.51,2.28)]:
		_applicant(shelter+offset,shelter+Vector2(5.12,1.61),morning_workers)
	for offset: Vector2 in [Vector2(.2,1.7),Vector2(1.4,1.5)]:
		_applicant(Layout.MarketPlan.LABOR_BREAKFAST+offset,Layout.MarketPlan.LABOR_BREAKFAST,morning_workers)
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

func _applicant(at: Vector2, target: Vector2, group: Node3D) -> void:
	var i := group.get_child_count()
	var worker := NPC.new()
	worker.name = "Applicant%d" % i
	worker.role = NPC.Role.PHONE if i%4==2 else NPC.Role.JOB_SEEKER
	worker.young_woman = i%5 in [1,3]
	worker.avatar_model = (Avatar.Model.WOMAN_1 if worker.young_woman else Avatar.Model.MAN_1)+i%3
	worker.avatar_age = Avatar.Age.MIDDLE_AGED if i%3==0 else Avatar.Age.YOUNG_ADULT
	worker.outfit = ["#7d837e","#904f41","#436078","#957656","#565e52","#a19886","#636576"][i%7]
	worker.trousers = "#575754" if i%2==0 else "#404856"
	worker.skin_color = "#ad9079" if i%3==0 else "#b39a82"
	worker.carries_bag = i%3==1
	worker.scale = Vector3.ONE*(.93+.024*(i%5))
	worker.position = world(at)
	worker.rotation.y = atan2(target.x-at.x,target.y-at.y)
	group.add_child(worker)

func _services() -> void:
	begin_section(self,"VillageEmploymentServices")
	slab(Layout.MARKET_GROUND,0,PAVEMENT,road.walk)
	slab(Rect2(65.3,-60,65,5),0,.075,road.walk)
	# Registration booth beside the existing guest rooms, facing the lane.
	var sign := Vector3(96.8,1.54,-36)
	var blade := Vector3(96.02,2.96,-36.95)
	block(blade,Vector3(2.47,.88,.12),paint.red)
	text_front("东巷住宿",blade+Vector3(0,.13,.07),.36,MILK)
	text_front("日 租   ·   月 租",blade+Vector3(0,-.23,.07),.17,Color("#ffda8a"))
	block(sign,Vector3(.14,1.46,2.32),paint.red)
	text_front("东巷住宿",sign+Vector3(-.08,.29,0),.40,MILK,-PI/2)
	text_front("日租 50 起 · 月租 600 起",sign+Vector3(-.08,-.27,0),.157,MILK,-PI/2)
	for z in [-36.94,-35.06]:
		block(Vector3(96.8,.54,z),Vector3(.08,.84,.08),road.iron)
	solid(96.7,96.9,-37.16,-34.84)
	_station_gate()
	for j in 3:
		var x := 46.55+.83*j
		block(Vector3(x,1.56,-61.899),Vector3(.813,1.249,.062),"GateIron")
		block(Vector3(x,1.56,-61.854),Vector3(.78,1.18,.046),paint.paper)
		block(Vector3(x,2.02,-61.823),Vector3(.76,.221,.031),paint.navy)
		text_front(["作业须知","安全公示","维权电话"][j],Vector3(x,2.02,-61.8),.112,MILK)
		var rules := [["正确佩戴安全帽","严禁酒后作业","高处系好安全带"],["施工车辆限速","进场登记身份","非作业人员止步"],["实名登记考勤","工资按时结算","项目部受理投诉"]]
		for k in 3:
			text_front(rules[j][k],Vector3(x,1.73-k*.267,-61.82),.073,Color("#283038"))
			block(Vector3(x,1.61-k*.267,-61.823),Vector3(.65,.008,.008),paint.blue)
	var vendor := NPC.new()
	vendor.name = "LunchVendor"
	vendor.role = NPC.Role.VENDOR
	vendor.outfit = "#915448"
	vendor.position = Vector3(38.47,PAVEMENT,-61.26)
	vendor.rotation.y = -.65
	add_child(vendor)
	solid(38.27,38.67,-61.46,-61.06)
	finish_section()
	begin_section(self,"LunchTrike")
	section.set_meta("local_lighting",true)
	_lunch_trike()
	finish_section()
	begin_section(self,"HospitalFront")
	var clinic := Vector3(Layout.HOSPITAL.x,0,-62)
	block(clinic+Vector3(0,4.1,-6),Vector3(20,8,12),paint.wall)
	for x in [-8,-5,-2,2,5,8]:
		for y in [2,6]:
			block(clinic+Vector3(x,y,.06),Vector3(2.2,2.7,.11),paint.window)
	block(clinic+Vector3(0,2,.13),Vector3(5,3.8,.12),paint.navy)
	block(clinic+Vector3(0,4.1,.57),Vector3(11,1.1,1.33),paint.teal)
	text_front("兴 华 医 院    ·    急 诊",clinic+Vector3(0,4.1,1.25),.71,MILK)
	solid(-53,-33,-74,-62)
	finish_section()


func _lunch_trike() -> void:
	var at := Vector3(Layout.LUNCH.x,PAVEMENT,-61.39)
	var frame := Basis(Vector3.UP,PI*.5)
	var xform := Transform3D(frame,at)
	# Reuse the modeled market cart and its authored canvas material.
	model_batch("village_trike",at,frame,43.)
	var sign_face := ink("LunchStallSign",Color("#86433a"),5,.22)
	var menu_face := ink("LunchMenuBoard",Color("#dfd2ae"),5,.19)
	var header := xform*Vector3(-.505,1.646,-.51)
	block(header,Vector3(.033,.222,1.292),sign_face,frame)
	for side: float in [-1.,1.]:
		block(header+Vector3.UP*side*.099,Vector3(.036,.012,1.294),paint.paper,frame)
	text_front("两荤一素 · 热盒饭",header+frame*Vector3(-.022,0,0),.122,Color("#f2ddae"),0.)
	var menu := xform*Vector3(-.552,.677,-.517)
	block(menu,Vector3(.019,.178,.904),menu_face,frame)
	text_front("米饭套餐   12元",menu+frame*Vector3(-.013,0,0),.095,Color("#762921"),0.)
	# Set the food directly into the cart's authored serving well.
	var steel := ink("LunchPanBrushedSteel",Color("#95968d"),5,.16)
	var rice := ink("LunchCookedRice",Color("#ddd2b3"),2,.18)
	var greens := ink("LunchStirFryGreens",Color("#64794d"),2,.24)
	var meat := ink("LunchBraisedMeat",Color("#8a4d38"),2,.21)
	var veg := ink("LunchPickledVegetables",Color("#b28245"),2,.2)
	for i in 4:
		var pan := xform*Vector3(-.298+i*.19,.856,-.88)
		tube(pan,pan+Vector3.UP*.129,.173,steel)
		tube(pan+Vector3.UP*.129,pan+Vector3.UP*.134,.157,[meat,greens,veg,rice][i])
		for side: float in [-1.,1.]:
			tube(pan+Vector3.UP*.127,pan+frame*Vector3(side*.053,.239,.041),.014,steel)
	for i in 4:
		var box := xform*Vector3(-.369,.856,-.614+i*.139)
		tube(box,box+Vector3.UP*.171,.089,[rice,veg,meat,greens][i])
		tube(box+Vector3.UP*.171,box+Vector3.UP*.194,.093,paint.paper)
	# Stainless counter and the small fluorescent tube are carried by the canopy frame.
	tube(xform*Vector3(-.23,1.868,-.964),xform*Vector3(-.23,1.868,-.043),.034,paint.paper)
	solid(35.75,38.25,-61.82,-60.88)
	solid(34.77,36.14,-61.71,-61.07)


func _station_gate() -> void:
	var gate := Vector3(Layout.SITE.x,PAVEMENT,-62.22)
	var enamel := "Portal"
	# Six-metre vehicle entrance with a boxed steel portal.
	for side in [-1,1]:
		var foot := gate+Vector3(side*2.88,0,0)
		block(foot+Vector3.UP*2.2,Vector3(.56,4.4,.64),enamel)
		block(foot+Vector3.UP*.39,Vector3(.64,.78,.72),road.iron)
		for i in 3:
			block(foot+Vector3(0,.15+i*.22,.369),Vector3(.59,.103,.02),road.yellow,Basis(Vector3.BACK,side*.27))
		for y in [.84,4.23]:
			block(foot+Vector3.UP*y,Vector3(.58,.09,.68),paint.cream)
		for i in 6:
			text_front(("安 全 文 明 施 工" if side<0 else "质 量 重 于 泰 山").split(" ")[i],foot+Vector3(0,3.83-i*.49,.332),.29,MILK)
		var strip := Vector3(43+side*1.03,.204,-66)
		block(strip,Vector3(1.07,.05,5.8),road.iron)
		for i in 26:
			block(strip+Vector3(0,.036,i*.21-2.65),Vector3(1,.041,.068),road.silver)
		for i in 2:
			var lamp := foot+Vector3(-side*(.6+i*1.3),5.36,.44)
			bar(lamp-Vector3(0,.21,.42),lamp,.044,road.iron)
			block(lamp,Vector3(.32,.1,.21),road.iron,Basis(Vector3.RIGHT,.45))
	block(gate+Vector3.UP*4.77,Vector3(6.46,.92,.76),enamel)
	for h in [4.31,5.23]:
		block(gate+Vector3.UP*h,Vector3(6.53,.06,.82),road.silver)
	text_front("兴华县长途客运站建设项目",gate+Vector3(0,4.77,.392),.398,MILK)
	# Hinged profiled-steel leaves folded into the wash lane.
	for side in [-1,1]:
		var hinge := gate+Vector3(side*2.6,0,-.33)
		var turn := Basis(Vector3.UP,-side*1.17)
		var leaf := hinge+turn*Vector3(-side*1.29,1.26,0)
		block(leaf,Vector3(2.57,2.27,.06),enamel,turn)
		for j in 21:
			block(leaf+turn*Vector3(-1.2+j*.12,0,.041),Vector3(.045,2.22,.032),enamel,turn)
		for h in [-1.13,0.,1.13]:
			block(leaf+turn*Vector3(0,h,.062),Vector3(2.58,.081,.065),"GateIron",turn)
			tube(hinge+Vector3.UP*(h+1.18),hinge+Vector3.UP*(h+1.38),.09,"GateIron")
		block(leaf+turn*Vector3(0,.24,.083),Vector3(2.56,.53,.036),paint.cream,turn)
		text_front("施 工 重 地" if side<0 else "闲 人 免 进",leaf+turn*Vector3(0,.24,.11),.32,Color("#204875"),-side*1.17)
		for j in 4:
			block(gate+Vector3(side*2.89,1.27+j*.85,.325),Vector3(.54,.014,.012),"GateIron")
		var cctv := gate+Vector3(side*2.48,4.06,.52)
		bar(cctv,cctv-Vector3(0,0,.37),.07,"GateIron")
		var tilt := Basis(Vector3.UP,-side*.66)*Basis(Vector3.RIGHT,.41)
		rounded_block(cctv,Vector3(.202,.181,.41),.036,paint.cream,tilt)
		tube(cctv+tilt*Vector3(0,0,.201),cctv+tilt*Vector3(0,0,.244),.154,road.iron)
	var motor := gate+Vector3(2.09,.61,.06)
	rounded_block(motor,Vector3(.36,1.21,.41),.04,road.yellow)
	block(motor+Vector3.UP*.55,Vector3(.37,.13,.42),road.iron)
	for i in 18:
		block(motor+Vector3(-.25*i,.44,.236),Vector3(.25,.103,.058),paint.red if i%2 else paint.cream)
	var stop := motor+Vector3(-1.41,.44,.28)
	tube(stop,stop+Vector3.BACK*.044,.48,paint.cream)
	tube(stop+Vector3.BACK*.045,stop+Vector3.BACK*.052,.426,paint.red)
	text_front("停",stop+Vector3.BACK*.061,.27,MILK)
	# Paired spray rails, grated drains and reflective guide bollards.
	for side in [-1,1]:
		for j in 4:
			var p := Vector3(43+side*1.85,.196,-64.29-j*1.23)
			tube(p,p+Vector3.UP*.91,.057,"GateIron")
			for h in [.27,.63]:
				tube(p+Vector3.UP*h,p+Vector3(-side*.096,h+.047,0),.046,road.yellow)
		for h in [.27,.63,.91]:
			tube(Vector3(43+side*1.85,h+.196,-64.29),Vector3(43+side*1.85,h+.196,-67.98),.051,"GateIron")
	# Pedestrian access, card reader and glazed security booth.
	var hut := Vector3(37.38,1.56,-63.6)
	block(hut,Vector3(2.2,2.8,3.1),paint.cream)
	for j in 13:
		block(hut+Vector3(-1.03+j*.17,-.88,1.568),Vector3(.039,.98,.033),"GateIron")
	for x in [-1.07,1.07]:
		block(hut+Vector3(x,0,1.564),Vector3(.084,2.76,.1),enamel)
	block(hut+Vector3(.71,1.44,0),Vector3(3.97,.18,3.56),enamel)
	for i in 22:
		block(hut+Vector3(-1.22+.18*i,1.55,0),Vector3(.04,.05,3.56),enamel)
	for i in 3:
		block(hut+Vector3(-.64+.64*i,.26,1.56),Vector3(.6,1.08,.055),paint.window)
		block(hut+Vector3(1.11,.26,-.96+.96*i),Vector3(.04,1.08,.91),paint.window)
	block(hut+Vector3(0,-.32,1.6),Vector3(2.09,.075,.19),road.silver)
	block(hut+Vector3(.66,1.08,1.59),Vector3(3.69,.45,.085),enamel)
	text_front("门 卫 室　　　　 实名通道",hut+Vector3(.66,1.08,1.64),.21,MILK)
	for x in [38.67,39.71]:
		block(Vector3(x,.68,-62.63),Vector3(.25,1.04,1.18),road.silver)
		block(Vector3(x,1.21,-62.63),Vector3(.26,.06,1.19),road.iron)
		if x>39: continue
		for i in 3:
			var pivot := Vector3(x+.14,.91,-62.61)
			tube(pivot,pivot+Vector3(.48,0,0)+Vector3(0,-.57,0).rotated(Vector3.RIGHT,i*TAU/3),.043,road.silver)
	block(Vector3(39.71,1.43,-62.23),Vector3(.064,.58,.058),road.iron)
	block(Vector3(39.71,1.72,-62.23),Vector3(.23,.35,.065),road.iron)
	block(Vector3(39.71,1.72,-62.19),Vector3(.18,.23,.015),paint.window)
