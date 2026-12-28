extends Control

signal teleport_requested(destination: Vector2)
signal open_requested

const Layout := preload("res://street/street_layout.gd")
const Typeface := preload("res://scripts/typeface.gd")

const COMPACT_SIZE := Vector2(250, 218)
const MAP_PAPER := Color("#202524")
const PANEL := Color("#262522")
const INK := Color("#eee5d2")
const MUTED := Color("#b7b0a2")
const RULE := Color("#51534a")
const LAND := Color("#54594c")
const WATER := Color("#486575")
const ROAD := Color("#a4a094")
const MARKET := Color("#ab7c5d")
const RETAIL := Color("#aa8a58")
const ESTATE := Color("#728573")
const ACCENT := Color("#f4c475")
const PLAYER := Color("#f8eee0")

const WAYPOINTS := [
	["商贸街", Layout.SPAWN],
	["兴华职业技术学校", Vector2(Layout.SCHOOL_CENTER, -2.3)],
	["兴华小区", Vector2(0.0, -24.0)],
	["文明路", Vector2(3.0, 38.8)],
	["兴华河滨公园", Layout.PARK_PLAZA],
	["东巷主街", Vector2(92.2, -12.8)],
	["旧五金厂南门", Layout.FACTORY_GATE + Vector2(0.0, 2.6)],
	["零工广场", Vector2(8.0, -87.0)+Layout.MARKET_OFFSET],
	["招聘大厅", Layout.LABOR_HALL_ENTRY + Vector2(0.0, 2.8)],
	["星光里南门", Layout.NIGHTLIFE_SOUTH_GATE + Vector2(0, 3.2)],
	["ECHO 夜店", Vector2(5.5, 101.9)],
	["星光量贩 KTV", Vector2(16.5, 81.75)],
	["滨江华府南门", Layout.LUXURY_MAIN_GATE + Vector2(0.0, 4.05)],
	["御墅东门", Layout.LUXURY_VILLA_GATE + Vector2(2.0, 1.5)],
	["东巷住宿", Layout.LODGING],
	["工地日结", Layout.SITE],
	["盒饭摊", Layout.LUNCH],
	["商贸街夜市 18–22点", Layout.NIGHT_PITCH],
	["兴华医院", Layout.HOSPITAL],
]
const LANDMARKS := [
	["商贸街夜市", Layout.NIGHT_PITCH],
	["兴华人力市场", Vector2(24, -73)+Layout.MARKET_OFFSET],
	["兴华小区", Vector2(-19, -21)],
	["东巷", Vector2(106, -37)],
	["兴华河", Vector2(-52, 19.6)],
	["河滨公园",Vector2(-59.5,34.)],
	["文明路", Vector2(-22, 45.5)],
	["御墅", Vector2(-137, 82)],
	["滨江华府", Vector2(-68, 76)],
	["星光里", Vector2(11, 85)],
]

const Delivery = preload("delivery.gd")
var delivery: Delivery
var player_at := Layout.SPAWN
var expanded := false
var debug_teleports := OS.is_debug_build()
var hover_index := -1
var regular := Typeface.at_weight(480)
var bold := Typeface.at_weight(720)
var panel := StyleBoxFlat.new()


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel.bg_color = PANEL
	panel.border_color = RULE
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(7)
	set_expanded(false)


func set_player(at: Vector2) -> void:
	if player_at != at:
		player_at = at
		queue_redraw()


func set_expanded(value: bool) -> void:
	expanded = value
	hover_index = -1
	if expanded:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		offset_left = 39.0
		offset_right = offset_left + COMPACT_SIZE.x
		offset_bottom = -42.0
		offset_top = offset_bottom - COMPACT_SIZE.y
	queue_redraw()


func _panel_rect() -> Rect2:
	if not expanded:
		return Rect2(Vector2.ZERO, size)
	var width := minf(895, size.x - 64)
	var height := minf(638, size.y - 64)
	var extent := Vector2(width, height)
	return Rect2((size - extent) * 0.5, extent)


func _map_rect(shell: Rect2) -> Rect2:
	var region := shell.grow_individual(-13.0, -42.0, -13.0, -13.0)
	if expanded and debug_teleports:
		region.size.x -= 211.0
	var scale_factor := minf(region.size.x / Layout.LIMITS.size.x, region.size.y / Layout.LIMITS.size.y)
	var extent := Layout.LIMITS.size * scale_factor
	return Rect2(region.get_center() - extent * 0.5, extent)


func _map_point(at: Vector2, map_area: Rect2) -> Vector2:
	return map_area.position + (at - Layout.LIMITS.position) * (map_area.size / Layout.LIMITS.size)


func _draw_plot(plot: Rect2, map_area: Rect2, color: Color) -> void:
	var start := _map_point(plot.position, map_area)
	draw_rect(Rect2(start, _map_point(plot.end, map_area) - start), color)


func _draw() -> void:
	var shell := _panel_rect()
	var map_area := _map_rect(shell)
	if expanded:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.064, 0.064, 0.057, 0.72))
	draw_style_box(panel, shell)
	draw_string(bold, shell.position + Vector2(14, 26), "兴华县地图" if expanded else "小地图",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 19 if expanded else 15, INK)
	_draw_right("M / Esc 关闭" if expanded else "M 展开", shell.position + Vector2(shell.size.x - 15, 25), 13, MUTED)
	draw_rect(map_area.grow(1), RULE)
	draw_rect(map_area, MAP_PAPER)
	_draw_world(map_area)
	if expanded:
		for landmark: Array in LANDMARKS:
			var at := _map_point(landmark[1], map_area)
			var caption: String = landmark[0]
			var width := regular.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			draw_rect(Rect2(at + Vector2(-width * 0.5 - 4, -14.0), Vector2(width + 8, 19)), Color(0.12, 0.14, 0.13, 0.78))
			draw_string(regular, at + Vector2(-width * 0.5, 0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
		_draw_scale(map_area)
	var north := map_area.position + Vector2(map_area.size.x - 17, 18)
	draw_colored_polygon(PackedVector2Array([north + Vector2(0, -6), north + Vector2(4, 5), north + Vector2(-4, 5)]), INK)
	draw_string(bold, north + Vector2(-6, 20), "北", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)
	if expanded and debug_teleports:
		_draw_waypoints(shell, map_area)
	if delivery!=null and delivery.active_count()>0:
		_draw_orders(map_area)
	var marker := _map_point(player_at, map_area)
	draw_circle(marker, 7.5, Color("#272a26"), true, -1, true)
	draw_circle(marker, 4.5, PLAYER, true, -1, true)


func _draw_orders(area: Rect2) -> void:
	var reserved: Array[Rect2] = [Rect2(_map_point(player_at,area)-Vector2(8,8),Vector2(16,16))]
	for job in delivery.orders:
		if job.stage!=delivery.Stage.AVAILABLE:
			reserved.append(Rect2(_map_point(delivery.target(job),area)-Vector2(5,5),Vector2(10,10)))
	for i in delivery.orders.size():
		var o := delivery.orders[i]
		if o.stage==delivery.Stage.AVAILABLE: continue
		var pickup: bool = o.stage==delivery.Stage.PICKUP
		var color := Color("#ffdc55") if pickup else Color("#ff893c")
		var at := _map_point(delivery.target(o),area)
		var text := str(i+1)
		var offset: Vector2 = [Vector2(8,-15),Vector2(-8,-15),Vector2(0,16)][i]
		if expanded:
			text += (" 取 · "+str(o.store)) if pickup else (" 送 · "+str(o.address))
			offset *= 2.1
		var px := 14 if expanded else 11
		var w := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+10
		var extent := Vector2(w,px+6)
		var center := at+offset
		for dy in [0,-1,1,-2,2,-3,3]:
			center = (at+offset+Vector2(0,dy*(px+10))).clamp(area.position+extent*.5,area.end-extent*.5)
			var label_area := Rect2(center-extent*.5,extent).grow(2)
			if not reserved.any(label_area.intersects): break
		reserved.append(Rect2(center-extent*.5,extent))
		draw_line(at,center,color,2,true)
		draw_circle(at,5,Color("#152422"),true,-1,true)
		draw_circle(at,3.5,color,true,-1,true)
		var rect := Rect2(center-Vector2(w,px+6)*.5,Vector2(w,px+6))
		draw_rect(rect.grow(1),PANEL)
		draw_rect(rect,color)
		draw_string(bold,rect.position+Vector2(5,px+1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,PANEL)


func _draw_right(value: String, at: Vector2, font_size: int, color: Color) -> void:
	var width := regular.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(regular, at - Vector2(width, 0), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _draw_world(map_area: Rect2) -> void:
	_draw_plot(Layout.NORTH_EXPANSION, map_area, LAND)
	_draw_plot(Rect2(65,-116,65,70),map_area,LAND)
	_draw_plot(Rect2(-53,-74,20,12),map_area,RETAIL)
	_draw_plot(Rect2(Layout.LEGACY_LIMITS.position.x, -39.8, Layout.LEGACY_LIMITS.size.x, 95.6), map_area, LAND)
	_draw_plot(Rect2(Layout.DISTRICT_EDGE, Layout.LEGACY_LIMITS.position.y,
		Layout.LEGACY_LIMITS.end.x - Layout.DISTRICT_EDGE, Layout.LEGACY_LIMITS.size.y), map_area, LAND)
	_draw_plot(Layout.SOUTH_EXPANSION, map_area, LAND)
	_draw_plot(Layout.WEST_NORTH_LINK, map_area, LAND)
	_draw_plot(Layout.SOUTH_JOIN, map_area, LAND)
	for lane: Rect2 in Layout.NORTH_ROADS + Layout.SOUTH_ROADS:
		_draw_plot(lane, map_area, ROAD)
	_draw_plot(Rect2(Layout.ROAD_END_WEST, Layout.ROAD_NORTH_EDGE, Layout.LIMITS.end.x - Layout.ROAD_END_WEST,
		Layout.ROAD_SOUTH_EDGE - Layout.ROAD_NORTH_EDGE), map_area, ROAD)
	_draw_plot(Rect2(Layout.ROAD_END_WEST, Layout.WENMING_ROAD_NORTH, Layout.JUNCTION_WEST - Layout.ROAD_END_WEST,
		Layout.WENMING_ROAD_SOUTH - Layout.WENMING_ROAD_NORTH), map_area, ROAD)
	_draw_plot(Rect2(Layout.WEST_ROAD_WEST, Layout.NORTH_EXPANSION.end.y,
		Layout.WEST_ROAD_EAST - Layout.WEST_ROAD_WEST, Layout.SOUTH_EXPANSION.position.y - Layout.NORTH_EXPANSION.end.y), map_area, ROAD)
	_draw_plot(Rect2(Layout.JUNCTION_WEST, Layout.NORTH_EXPANSION.end.y,
		Layout.JUNCTION_EAST - Layout.JUNCTION_WEST, Layout.SOUTH_EXPANSION.position.y - Layout.NORTH_EXPANSION.end.y), map_area, ROAD)
	_draw_plot(Layout.SCHOOL_ROAD, map_area, ROAD)
	_draw_plot(Rect2(Layout.WEST_SCHOOL_LEFT,-40.,Layout.SCHOOL_WING-Layout.WEST_SCHOOL_LEFT,34.),map_area,RETAIL.darkened(.22))
	_draw_plot(Rect2(Layout.SCHOOL_WING,Layout.SCHOOL_REAR,Layout.WEST_SCHOOL_RIGHT-Layout.SCHOOL_WING,11.82),map_area,RETAIL.darkened(.22))
	_draw_plot(Layout.VILLAGE_ROAD.intersection(Layout.LEGACY_LIMITS), map_area, ROAD)
	_draw_plot(Rect2(Layout.ROAD_END_WEST, Layout.RIVER_NORTH_EDGE, Layout.JUNCTION_WEST - Layout.ROAD_END_WEST,
		Layout.RIVER_SOUTH_EDGE - Layout.RIVER_NORTH_EDGE), map_area, WATER)
	for bridge: Vector2 in [Layout.WEST_BRIDGE_X, Layout.WEST_PARK_BRIDGE_X, Layout.CENTRAL_BRIDGE_X, Layout.EAST_BRIDGE_X, Layout.WEST_ROAD_X]:
		_draw_plot(Rect2(bridge.x, Layout.RIVER_NORTH_EDGE, bridge.y - bridge.x,
			Layout.RIVER_SOUTH_EDGE - Layout.RIVER_NORTH_EDGE), map_area, ROAD)
	for zone in [Rect2(-46.65,-18.2,41.65,12.2),Rect2(5,-18.2,42.25,12.2),
			Rect2(-44.8,-38.8,39.8,10.8),Rect2(5,-38.8,39.8,10.8),
			Rect2(-34,25.75,32.8,7.2),Rect2(2.4,25.75,36.4,7.2),Layout.BRIDGE_BOOKSHOP]:
		_draw_plot(zone,map_area,RETAIL.darkened(.22))
	_draw_plot(Rect2(-1.15,Layout.NORTH_PASSAGE.position.y,3.3,89.05),map_area,ROAD.lightened(.18))
	# Behind the bookshop the walk turns east to reach its side passage.
	var walk := ROAD.lightened(.18)
	_draw_plot(Rect2(39.,8.9,3.3,16.85),map_area,walk)
	_draw_plot(Rect2(42.3,Layout.RIVER_SOUTH_EDGE,5.65,2.8),map_area,walk)
	_draw_plot(Rect2(44.4,25.75,3.55,15.3),map_area,walk)
	_draw_plot(Layout.PARK_SOUTH,map_area,Color("#6c895e"))
	_draw_plot(Rect2(Layout.WEST_SCHOOL_LEFT,Layout.ROAD_SOUTH_EDGE,Layout.PARK_SOUTH.size.x,Layout.RIVER_NORTH_EDGE-Layout.ROAD_SOUTH_EDGE),map_area,Color("#6c895e"))
	_draw_plot(Layout.PARK_DECK,map_area,Color("#b7916a"))
	_draw_plot(Rect2(Layout.WEST_SCHOOL_LEFT,Layout.PARK_RUN_Z-.7,Layout.PARK_SOUTH.size.x,1.4),map_area,Color("#ad644e"))
	_draw_plot(Rect2(Layout.PARK_EAST_BRIDGE.x,12.,2.8,12.5),map_area,walk)
	_draw_plot(Layout.PARK_COURT,map_area,Color("#417466"))
	_draw_plot(Layout.PARK_PLAY,map_area,Color("#bf915c"))
	_draw_plot(Rect2(-63.3,25.,3.2,14.25),map_area,WATER)
	_draw_plot(Rect2(Layout.PARK_NORTH_X-1.3,0.,2.6,32.9),map_area,walk)
	_draw_plot(Rect2(Layout.PARK_EAST_X-1.22,0.,2.44,12.5),map_area,walk)
	_draw_plot(Rect2(Layout.PARK_EAST_BRIDGE.x,11.9,Layout.PARK_EAST_X-Layout.PARK_EAST_BRIDGE.x,1.05),map_area,walk)
	_draw_plot(Rect2(Layout.PARK_SOUTH_X-1.5,32.,3.,18.65),map_area,walk)
	_draw_plot(Rect2(-70.,Layout.PARK_BRIDGE.y-1.,29.5,2.),map_area,walk)
	draw_circle(_map_point(Layout.PARK_PLAZA,map_area),4.*map_area.size.x/Layout.LIMITS.size.x,walk)
	_draw_plot(Layout.LABOR_MARKET, map_area, MARKET.darkened(0.33))
	_draw_plot(Rect2(Layout.LABOR_GATE.x-2.,Layout.LABOR_HALL_ENTRY.y,4.,15.),map_area,walk)
	_draw_plot(Layout.LABOR_HALL, map_area, MARKET)
	_draw_plot(Layout.LABOR_STORE_ROW, map_area, MARKET)
	_draw_plot(Rect2(Layout.LABOR_SHELTER - Vector2(4.5,4.3),Vector2(9,8.6)), map_area, MARKET)
	_draw_plot(Rect2(Layout.LABOR_KIOSK - Vector2(3,2),Vector2(6,4)), map_area, MARKET)
	_draw_plot(Layout.LABOR_RESERVED_SITE, map_area, Color("#53636a"))
	_draw_plot(Layout.MARKET, map_area, MARKET.darkened(0.18))
	for building: Array in Layout.VILLAGE_INFILL:
		var lot: Rect2 = building[0]
		if lot.intersects(Layout.LEGACY_LIMITS):
			_draw_plot(lot.intersection(Layout.LEGACY_LIMITS), map_area, RETAIL.darkened(.31))
	_draw_plot(Layout.VILLAGE_MARKET_LANE,map_area,ROAD)
	_draw_plot(Layout.FACTORY, map_area, Color("#857163"))
	_draw_plot(Layout.BUNGALOW_SOUTH_APRON, map_area, ROAD)
	_draw_plot(Layout.NIGHTLIFE_QUARTER, map_area, RETAIL.darkened(0.39))
	for shop: Array in Layout.NIGHTLIFE_STOREFRONTS:
		_draw_plot(shop[1], map_area, RETAIL)
	_draw_plot(Layout.NIGHTLIFE_WALK, map_area, ROAD.lightened(0.13))
	_draw_plot(Layout.NIGHTLIFE_NORTH_APPROACH, map_area, ROAD.lightened(0.13))
	_draw_plot(Layout.NIGHTLIFE_SQUARE, map_area, ROAD.lightened(0.17))
	_draw_plot(Layout.NIGHTLIFE_SOUTH_PLAZA, map_area, ROAD.lightened(0.13))
	for gate: Vector2 in [Layout.NIGHTLIFE_NORTH_GATE, Layout.NIGHTLIFE_SOUTH_GATE]:
		var piers := Vector2(Layout.NIGHTLIFE_GATE_PIER_X, 0)
		draw_line(_map_point(gate - piers, map_area), _map_point(gate + piers, map_area), ACCENT, 1.1)
	_draw_plot(Layout.NIGHTLIFE_HOTEL, map_area, RETAIL)
	_draw_plot(Layout.LUXURY_TOWERS, map_area, ESTATE)
	_draw_plot(Layout.LUXURY_VILLAS, map_area, ESTATE.darkened(0.15))
	_draw_plot(Layout.LUXURY_GATE_FORECOURT, map_area, ROAD.lightened(0.13))


func _draw_scale(map_area: Rect2) -> void:
	var at := map_area.end - Vector2(15, 18)
	var run := 30.0 / Layout.METRES_PER_UNIT * map_area.size.x / Layout.LIMITS.size.x
	draw_line(at - Vector2(run, 0), at, INK, 2)
	draw_line(at - Vector2(run, 0), at - Vector2(run, -4), INK, 1)
	draw_line(at, at + Vector2(0, 4), INK, 1)
	_draw_right("30 米", at - Vector2(0, 5), 11, INK)


func _waypoint_row(shell: Rect2, index: int) -> Rect2:
	var row_height := minf(35.0, (shell.size.y - 130) / WAYPOINTS.size())
	return Rect2(Vector2(shell.end.x - 205, shell.position.y + 83 + index * row_height),
		Vector2(192, row_height))


func _draw_waypoints(shell: Rect2, map_area: Rect2) -> void:
	var sidebar := shell.end.x - 215
	draw_line(Vector2(sidebar, shell.position.y + 42), Vector2(sidebar, shell.end.y - 13), RULE)
	draw_string(bold, Vector2(sidebar + 14, shell.position.y + 64), "开发传送", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ACCENT)
	for i in range(WAYPOINTS.size()):
		var line := _waypoint_row(shell, i)
		var marker := _map_point(WAYPOINTS[i][1], map_area)
		if i == hover_index:
			draw_rect(line, Color("#454235"))
			draw_arc(marker, 12, 0.0, TAU, 24, INK, 1.25, true)
		draw_circle(marker, 8.0, Color("#30342c"), true, -1, true)
		draw_circle(marker, 6.3, ACCENT, false, 1.4, true)
		var no := str(i + 1)
		var number_width := bold.get_string_size(no, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		draw_string(bold, marker + Vector2(-number_width * 0.5, 3), no, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, ACCENT)
		draw_string(regular, line.position + Vector2(6, line.size.y * 0.5 + 5), "%02d  %s" % [i + 1, WAYPOINTS[i][0]],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	draw_string(regular, Vector2(sidebar + 14, shell.end.y - 16), "点击编号或地点", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, MUTED)


func _waypoint_at(pointer: Vector2) -> int:
	if not debug_teleports:
		return -1
	var shell := _panel_rect()
	var map_area := _map_rect(shell)
	var shortest := 13.0
	var nearest := -1
	for i in range(WAYPOINTS.size()):
		if _waypoint_row(shell, i).has_point(pointer):
			return i
		var distance := pointer.distance_to(_map_point(WAYPOINTS[i][1], map_area))
		if distance < shortest:
			shortest = distance
			nearest = i
	return nearest


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and expanded:
		var waypoint := _waypoint_at(event.position)
		if hover_index != waypoint:
			hover_index = waypoint
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not expanded:
			open_requested.emit()
		else:
			var waypoint := _waypoint_at(event.position)
			if waypoint >= 0:
				teleport_requested.emit(WAYPOINTS[waypoint][1])
			elif not _panel_rect().has_point(event.position):
				set_expanded(false)
		accept_event()
