extends SceneTree

const MAP := preload("res://street/commercial_street.tscn")
const Layout := preload("res://street/street_layout.gd")
const Game := preload("res://street/street_game.gd")
const Minimap := preload("res://street/street_minimap.gd")
const RADIUS := Game.BODY_RADIUS

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAP.instantiate()
	root.add_child(game)
	game.dialogue.set_hour_for_test(14)
	game.set_process(false)
	var city_size := Layout.LIMITS.size * Vector2(game.global_basis.x.length(), game.global_basis.z.length())
	_expect(city_size.is_equal_approx(Vector2(252.56, 197.62)), "城市实际尺寸约 253 × 198 米")
	_expect(game.actor.global_basis.get_scale().is_equal_approx(Vector3.ONE), "人物和骑行模型保持原尺寸")
	for car in game.life.cars:
		_expect(car.body.global_basis.get_scale().is_equal_approx(Vector3.ONE), "行驶车辆保持原尺寸")
	var checks := [
		["旧商贸街起点", Layout.SPAWN, true, "商贸街"],
		["旧兴华河河心", Vector2(24, 19), false, "河滨桥"],
		["建设北路路面", Vector2(0, -54), true, "建设北路"],
		["西环路北延", Vector2(-98.3, -81), true, "西环路"],
		["支路北延", Vector2(56, -92), true, "兴华路北段"],
		["零工广场中心", Vector2(8, -87)+Layout.MARKET_OFFSET, true, "兴华人力资源市场"],
		["招聘大厅台阶", Vector2(36, -76.3)+Layout.MARKET_OFFSET, true, "兴华人力资源市场"],
		["招聘大厅入口", Vector2(36, -77.1)+Layout.MARKET_OFFSET, true, "兴华人力资源市场"],
		["招聘大厅室内", Vector2(36, -88)+Layout.MARKET_OFFSET, true, "兴华人力资源市场"],
		["招聘大厅侧墙", Vector2(24.12, -89)+Layout.MARKET_OFFSET, false, "兴华人力资源市场"],
		["建设工地内", Vector2(-18, -83), false, "建设北路"],
		["北侧施工围挡", Vector2(22, -113), false, "建设北路"],
		["滨江南路北端", Vector2(-30.5, 54.9), true, "滨江南路"],
		["星光里主步道", Layout.NIGHTLIFE_SQUARE.get_center(), true, "星光里"],
		["星光里南门洞", Layout.NIGHTLIFE_SOUTH_GATE, true, "星光里"],
		["星光里北门洞", Layout.NIGHTLIFE_NORTH_GATE, true, "星光里"],
		["星光里南门西柱墩", Layout.NIGHTLIFE_SOUTH_GATE - Vector2(Layout.NIGHTLIFE_GATE_PIER_X, 0), false, "星光里"],
		["星光里北门东柱墩", Layout.NIGHTLIFE_NORTH_GATE + Vector2(Layout.NIGHTLIFE_GATE_PIER_X, 0), false, "星光里"],
		["星光国际酒店边界", Layout.NIGHTLIFE_HOTEL.get_center(), false, "星光里"],
		["滨江华府大门外", Layout.LUXURY_MAIN_GATE + Vector2(0, 4.0), true, "滨江华府"],
		["滨江华府大门门洞", Layout.LUXURY_MAIN_GATE, false, "滨江华府"],
		["滨江华府车行门", Layout.LUXURY_CAR_GATE, false, "滨江华府"],
		["滨江华府围栏和园林", Vector2(-37, 72), false, "滨江华府"],
		["御墅东门外", Vector2(-104, 84), true, "滨江华府·御墅"],
		["御墅东门门洞", Layout.LUXURY_VILLA_GATE, false, "滨江华府·御墅"],
		["五金厂南门外", Layout.FACTORY_GATE + Vector2(0, 2.0), true, "旧五金厂外"],
		["五金厂南门门洞", Layout.FACTORY_GATE, false, "旧五金厂外"],
		["南入口广场", Vector2(15, 109.2), true, "星光里"],
		["新城大道南向车道", Vector2(-75, 119.5), true, "新城大道"],
		["新城大道隔离带", Vector2(-75, 116.5), false, "新城大道"],
		["新城区西侧地图外", Vector2(-172.2, 90), false, ""],
	]
	for check in checks:
		var at: Vector2 = check[1]
		var can_walk: bool = Layout.playable(at, RADIUS) and game._static_ground_clear(at, RADIUS)
		game.ground_point = at
		game._update_view()
		var location: String = game.hud.where.text
		_expect(can_walk == check[2] and (check[3].is_empty() or location == check[3]),
			"%s %s  %s  HUD=%s" % [check[0], at, "可走" if can_walk else "阻挡", location])
	for segment in [
		[Vector2(-98.3, -38.5), Vector2(-98.3, -86.0)],
		[Vector2(56.0, -44.0), Vector2(56.0, -94.0)],
		[Vector2(65.5, -45.0), Vector2(55.0, -45.0)],
		[Vector2(55.0, -45.0), Vector2(55.0, -55.0)],
		[Vector2(55.0, -60.5), Vector2(112.0, -60.5)],
		[Vector2(112.0, -60.5), Vector2(36.0, -70.0)+Layout.MARKET_OFFSET],
		[Vector2(36.0, -70.0)+Layout.MARKET_OFFSET, Vector2(22.0, -70.0)+Layout.MARKET_OFFSET],
		[Vector2(22.0, -70.0)+Layout.MARKET_OFFSET, Vector2(22.0, -84.0)+Layout.MARKET_OFFSET],
		[Vector2(22.0, -84.0)+Layout.MARKET_OFFSET, Vector2(10.0, -84.0)+Layout.MARKET_OFFSET],
		[Vector2(-30.5, 46.0), Vector2(-30.5, 91.0)],
		[Vector2(Layout.NIGHTLIFE_CENTER_X, 39.7), Vector2(Layout.NIGHTLIFE_CENTER_X, 111.8)],
		[Vector2(Layout.NIGHTLIFE_CENTER_X, 110.9), Vector2(Layout.NIGHTLIFE_CENTER_X, 122.4)],
		[Vector2(6.74, 65.0), Vector2(6.74, 103.0)],
		[Vector2(15.25, 65.0), Vector2(15.25, 103.0)],
		[Vector2(Layout.LUXURY_MAIN_GATE.x, 114.0), Layout.LUXURY_MAIN_GATE + Vector2(0, 1.4)],
		[Vector2(5.9, 109.9), Vector2(18.0, 109.9)],
		[Vector2(90.95, 16.50), Vector2(90.95, 25.25)],
		[Vector2(36.0, -74.0)+Layout.MARKET_OFFSET, Vector2(36.0, -98.0)+Layout.MARKET_OFFSET],
		[Vector2(41.6, -70)+Layout.MARKET_OFFSET, Vector2(41.6, -76.15)+Layout.MARKET_OFFSET],
		[Vector2(41.6, -76.15)+Layout.MARKET_OFFSET, Vector2(36, -76.15)+Layout.MARKET_OFFSET],
		[Vector2(8, -84)+Layout.MARKET_OFFSET, Vector2(8, -102.4)+Layout.MARKET_OFFSET],
	]:
		_check_path(game, segment[0], segment[1])
	for shop: Array in Layout.NIGHTLIFE_STOREFRONTS:
		var door := Layout.nightlife_door(shop)
		var up := Vector2(float(shop[3]), 0)
		var aisle := Vector2(Layout.NIGHTLIFE_CENTER_X, door.y)
		_check_path(game, aisle, door - up * 3.0)
		var glass := door + Vector2(0, 2.8)
		_expect(not game._static_ground_clear(glass, RADIUS), "%s 橱窗通行受阻" % shop[0])
	for sample in [
		[Vector2(0, -54), 0.018], [Vector2(0, -60), 0.15], [Vector2(-98.3, -43.0), 0.018],
		[Vector2(-30.5, 55), 0.018], [Vector2(13, 86), 0.15],
		[Vector2(40, -76.15)+Layout.MARKET_OFFSET, 0.65], [Vector2(36, -76.25)+Layout.MARKET_OFFSET, 0.45], [Vector2(36, -85.0)+Layout.MARKET_OFFSET, 0.65],
	]:
		_expect(is_equal_approx(game._ground_height(sample[0]), sample[1]),
			"地面标高 %s → %.3f" % [sample[0], game._ground_height(sample[0])])
	for pos: Vector2 in [Vector2(22,-63.95)+Layout.MARKET_OFFSET,Vector2(44,-63.95)+Layout.MARKET_OFFSET,Vector2(-9.82,-86)+Layout.MARKET_OFFSET,Vector2(48.82,-84)+Layout.MARKET_OFFSET,Vector2(22,-107.8)+Layout.MARKET_OFFSET]:
		_expect(not game._static_ground_clear(pos,RADIUS),"市场围栏阻挡 %s" % pos)
	_check_path(game,Layout.LABOR_GATE,Layout.LABOR_HALL_ENTRY)
	_expect(game.labor_market.hall_people.visible, "14:00 窗口有人值班")
	_expect(game.labor_market.hall_lamps[0].visible, "14:00 招聘大厅营业灯开启")
	_expect(game.labor_market.call_display.get_shader_parameter("powered") == true, "14:00 叫号屏电源状态")
	game.dialogue.minutes_of_day = 22.0 * 60.0
	game.dialogue._sync_period_from_clock()
	game._update_view()
	_expect(not game._static_ground_clear(Layout.LABOR_HALL_ENTRY, RADIUS), "22:00 招聘大厅入口关门")
	_expect(not game.labor_market.hall_people.visible, "22:00 工作人员下班")
	_expect(not game.labor_market.hall_lamps[0].visible, "22:00 招聘大厅营业灯关闭")
	_expect(game.labor_market.call_display.get_shader_parameter("powered") == false, "22:00 叫号屏电源状态")
	var nightlife := game.get_node("NightlifeQuarter")
	_expect(nightlife.shop_lamps["ECHO 夜店"].visible, "22:00 ECHO 营业灯开启")
	game.dialogue.minutes_of_day = 4.5 * 60.0
	game.dialogue._sync_period_from_clock()
	game._update_view()
	_expect(not nightlife.shop_lamps["ECHO 夜店"].visible and nightlife.shop_lamps["邻里优选 24h"].visible,
		"04:30 ECHO 收档，便利店灯光保持开启")
	game.ground_point = Vector2(36.0, -87.0)+Layout.MARKET_OFFSET
	game._update_view()
	_expect(not game.labor_market.ceiling.visible and not game.labor_market.upper_offices.visible, "跟随镜头进入大厅时移除楼层遮挡")
	game.ground_point = Vector2(36.0, -80.0)+Layout.MARKET_OFFSET
	game._update_view()
	_expect(game._static_ground_clear(Layout.LABOR_HALL_ENTRY, RADIUS), "闭馆时保留室内玩家的出口")
	game.ground_point = Vector2(36.0, -69.0)+Layout.MARKET_OFFSET
	game._update_view()
	_expect(game.labor_market.ceiling.visible and game.labor_market.upper_offices.visible, "离开大厅后恢复建筑")
	var school_front := Layout.SHOPFRONT_LINE
	var lane := Layout.SCHOOL_ROAD
	for offset: float in [-1.83,0.,1.83]:
		var cx := lane.get_center().x+offset
		_check_path(game,Vector2(cx,1.),Vector2(cx,-52.))
		for z: float in [-2.,-12.,-42.,-49.5]:
			_expect(is_equal_approx(game._ground_height(Vector2(cx,z)),Layout.EXPANSION_ROAD_HEIGHT),"支路全段标高 %s" % Vector2(cx,z))
	_check_path(game,Vector2(-51.,-43.),Vector2(-88.,-43.))
	_check_path(game,Vector2(-54.14,-3.),Vector2(-54.14,-52.))
	_check_path(game,Vector2(-47.32,-3.),Vector2(-47.32,-52.))
	_expect(Layout.location_name(lane.get_center())=="学文路","支路名称")
	_expect(not game._static_ground_clear(Vector2(Layout.WEST_SCHOOL_RIGHT,-29.),RADIUS),"球场铁栏")
	var gym := Layout.SCHOOL_ENTRY.y
	_check_path(game, Vector2(gym+.91, school_front + 0.44), Vector2(gym+.91, school_front - 1.05))
	_expect(not game._static_ground_clear(Vector2(gym+4.75, school_front), RADIUS),
		"力健健身房橱窗保持阻挡")
	_expect(not game._static_ground_clear(Vector2(gym+4.85, school_front - 1.52), RADIUS),
		"跑步机脚座占地保持阻挡")
	_check_facing(game)
	_check_minimap(game)
	_check_passing(game)
	print("Map checks completed with %d failure(s)." % failures)
	quit(1 if failures else 0)


func _check_path(game: Node3D, from: Vector2, to: Vector2) -> void:
	var steps := ceili(from.distance_to(to) / 0.10)
	for i in range(steps + 1):
		var point := from.lerp(to, float(i) / steps)
		if not Layout.playable(point, RADIUS) or not game._static_ground_clear(point, RADIUS):
			_expect(false, "连续通行 %s → %s 在 %s 阻挡" % [from, to, point])
			return
	_expect(true, "连续通行 %s → %s" % [from, to])


func _check_facing(game: Node3D) -> void:
	var gate := game.get_node("LuxuryEstate/BinjiangMansionMainEntranceSouth")
	var factory := game.get_node("EastDistrict/ShutteredHardwareWorks")
	var east_village := game.get_node("EastDistrict/Dongxiang")
	var nightlife := game.get_node("NightlifeQuarter")
	for i in range(Layout.NIGHTLIFE_STOREFRONTS.size()):
		var shop: Array = Layout.NIGHTLIFE_STOREFRONTS[i]
		var section: Node3D = nightlife.get_node("ShopGround_%02d" % i)
		var inward := Vector3(float(shop[3]), 0, 0)
		var asset_name := "blade_" + String(shop[4])
		var blade_model := section.find_child(asset_name, false, false) as Node3D
		var lamp_model := section.find_child("wall_lamp", false, false) as Node3D
		_expect(blade_model != null and lamp_model != null, "%s 独立侧招与檐下壁灯" % shop[0])
		var blade_faces: Array[Node] = []
		for label: Label3D in section.find_children("*", "Label3D", false, false):
			if label.text == shop[5]:
				blade_faces.append(label)
		_expect(section.global_basis.z.normalized().dot(inward) > 0.99
			and not section.find_children("*", "MeshInstance3D", true, false).is_empty(),
			"%s 立面朝向步行街，模型已载入" % shop[0])
		_expect(blade_faces.size() == 2
			and absf((blade_faces[0] as Node3D).global_basis.z.normalized().z) > 0.99
			and (blade_faces[0] as Node3D).global_basis.z.normalized().dot((blade_faces[1] as Node3D).global_basis.z.normalized()) < -0.99,
			"%s 双面侧招沿南北可读" % shop[0])
	for spec in [["SouthPortal", 1.0], ["NorthPortal", -1.0]]:
		var portal: Node3D = nightlife.get_node(spec[0])
		_expect(portal.global_basis.z.normalized().z * float(spec[1]) > 0.99
			and not portal.find_children("Letters_*", "MeshInstance3D", true, false).is_empty(),
			"%s 门楼朝向与 Blender 实体字" % spec[0])
	var south_portal: Node3D = nightlife.get_node("SouthPortal")
	var canopy := south_portal.find_child("Canopy_PowderCoat", true, false) as MeshInstance3D
	game.ground_point = Layout.NIGHTLIFE_SOUTH_GATE + Vector2(0, 4.6)
	game._update_view()
	_expect(canopy != null and canopy.visible, "南侧进场时跟随相机可见门楼")
	game.ground_point = Layout.nightlife_forecourt(Layout.NIGHTLIFE_STOREFRONTS[4])
	game._update_view()
	_expect(canopy != null and not canopy.visible, "走过南门后门楼顶棚让出到 ECHO 的视线")
	_expect(_south_label(gate, "BINJIANG MANSION"), "滨江华府南门铭牌朝南")
	_expect(_south_label(factory, "厂区封闭") and _south_label(factory, "兴华五金厂"), "五金厂大门与厂名朝南")
	for index in range(9, 15):
		var building: Node3D = east_village.get_node("BungalowShop%02d" % index)
		_expect(building.global_basis.z.normalized().z > 0.99, "东巷南排第 %d 间店铺朝南" % (index - 8))


func _south_label(parent: Node, title: String) -> bool:
	for label: Label3D in parent.find_children("*", "Label3D", true, false):
		if label.text == title:
			return label.global_basis.z.normalized().z > 0.99
	return false


func _check_minimap(game: Node3D) -> void:
	var map: Minimap = game.hud.minimap
	var start: Vector2 = game.ground_point
	_expect(not game._teleport_from_map(Layout.SPAWN) and game.ground_point == start, "地图收起时禁止开发传送")
	game._open_map()
	_expect(map.expanded, "打开地图面板")
	for waypoint: Array in Minimap.WAYPOINTS:
		var at: Vector2 = waypoint[1]
		game._open_map()
		var arrived: bool = game._teleport_from_map(at)
		_expect(arrived and not map.expanded and map.player_at == at
			and Vector2(game.actor.position.x, game.actor.position.z) == at,
			"从地图传送到 %s" % waypoint[0])
	game._open_map()
	var sign_in_front: Vector2 = Minimap.WAYPOINTS.back()[1]
	var map_area := map._map_rect(map._panel_rect())
	var marker := map._map_point(sign_in_front, map_area)
	_expect(map._waypoint_at(marker) == Minimap.WAYPOINTS.size() - 1, "地图标记命中正确的开发传送点")
	_expect(not game._teleport_from_map(Layout.LUXURY_MAIN_GATE), "对封闭门洞拒绝传送")


func _expect(result: bool, description: String) -> void:
	print("%s %s" % ["PASS" if result else "FAIL", description])
	if not result:
		failures += 1

func _check_passing(game: Game) -> void:
	var market := game.labor_market
	game.ground_point = Vector2(37.25,-62.)+Layout.MARKET_OFFSET
	game._update_view()
	market.update_operations(14.,game.ground_point)
	_expect(market.applicants.is_visible_in_tree() and not market.morning_workers.visible,"下午仍有求职者看公告")
	for group in [market.applicants,market.morning_workers,market.fair_staff]:
		for person in group.get_children():
			if person.role == Game.NPC.Role.CHESS:
				continue
			var pos := Vector2(person.position.x,person.position.z)
			if not game._static_ground_clear(pos,.17):
				_expect(false,"求职者与设施重叠 %s" % pos)
	var starts := [Vector2(37.25,-62.)+Layout.MARKET_OFFSET]
	for board: Vector2 in Game.LaborMarket.ENTRY_BOARDS:
		starts.append(board + Layout.MARKET_OFFSET + Vector2.DOWN*3.)
	for start: Vector2 in starts:
		game.ground_point = start
		var clear := true
		for i in 110:
			game._walk(Vector2.UP*Game.RUN_SPEED/60.)
			clear = clear and game._can_stand(game.ground_point)
		_expect(clear and game.ground_point.y < start.y-4.3,"直跑绕过路桩或看板人群 %s → %s" % [start,game.ground_point])
	var reader := market.applicants.get_child(0) as Node3D
	game.ground_point = Vector2(reader.position.x,reader.position.z)
	_expect(not game._can_stand(game.ground_point),"看板人群有碰撞")
	for i in 10:
		game._walk(Vector2.LEFT*.06)
	_expect(game._can_stand(game.ground_point),"人群出现时允许重叠的玩家走出")
	_check_crowd(game,reader)
	market.update_operations(22.,game.ground_point)
	game.life.update_market_walkers(false)
	_expect(not market.applicants.visible,"晚间散场")
	var life := game.life
	var a := life.walkers[0]
	var b := life.walkers[1]
	var center := Vector2(8,-87)+Layout.MARKET_OFFSET
	for walker in [a,b]:
		var direction := Vector2.UP if walker == a else Vector2.DOWN
		walker.path = Curve2D.new()
		walker.path.add_point(center-direction*1.5)
		walker.path.add_point(center+direction*5.)
		walker.pace = 1.25
		walker.progress = 0.
		var pos: Vector2 = walker.path.sample_baked(0.)
		walker.actor.position = Vector3(pos.x,.15,pos.y)
	var gap := INF
	for i in 180:
		life._walk_pedestrian(a,0,1./60.,center+Vector2.RIGHT*2.,RADIUS,[])
		life._walk_pedestrian(b,1,1./60.,center+Vector2.RIGHT*2.,RADIUS,[])
		gap = minf(gap,a.actor.position.distance_to(b.actor.position))
	_expect(gap >= .34 and a.actor.position.z < -88. and b.actor.position.z > -86.,"路人迎面错身且不穿人")
	a.progress = 1.08
	a.actor.position = Vector3(center.x,.15,-86.58)
	var nearest := INF
	for i in 120:
		life._walk_pedestrian(a,0,1./60.,center,RADIUS,[])
		nearest = minf(nearest,Vector2(a.actor.position.x,a.actor.position.z).distance_to(center))
	_expect(nearest >= .38 and a.actor.position.z < -88.,"贴近玩家的路人绕行后继续前进")

func _check_crowd(game: Game, reader: Node3D) -> void:
	var life := game.life
	var paths := []
	life.update_market_walkers(true)
	for visitor in life.market_walkers:
		if visitor.path in paths:
			continue
		paths.append(visitor.path)
		for j in ceili(visitor.path.get_baked_length()*10.):
			var at := visitor.path.sample_baked(j*.1)
			if not game._static_ground_clear(at,.17):
				_expect(false,"人流路线撞到设施 %s" % at)
				break
	var home := reader.position
	game.ground_point = Vector2(home.x,home.z+1.43)
	var x := game.ground_point.x
	var moved := 0.
	var nearest := INF
	for i in 24:
		game._walk(Vector2.UP*Game.RUN_SPEED/60.)
		life.step(1./60.,game.ground_point,RADIUS)
		moved = maxf(moved,reader.position.distance_to(home))
		nearest = minf(nearest,game.ground_point.distance_to(Vector2(reader.position.x,reader.position.z)))
	_expect(moved>.12 and absf(game.ground_point.x-x)>.1 and nearest>=.379,"看板人和玩家相互避让 %.2f / %.2f 距离 %.2f"%[moved,absf(game.ground_point.x-x),nearest])
	var initial := []
	for w in life.market_walkers:
		initial.append(w.progress)
	for i in 240:
		life.step(1./60.,Vector2(32,-69)+Layout.MARKET_OFFSET,RADIUS)
	_expect(reader.position.distance_to(home)<.05,"让行后返回看板位置")
	var moving := 0
	for i in initial.size():
		var visitor := life.market_walkers[i]
		if fposmod(visitor.progress-initial[i],visitor.path.get_baked_length()) > 2.:
			moving += 1
		else:
			print("stuck ",visitor.actor.position)
	_expect(paths.size()==3 and moving==initial.size(),"三条路线行人持续走动 %d/%d"%[moving,initial.size()])
