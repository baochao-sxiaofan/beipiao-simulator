extends SceneTree

const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Layout = preload("res://street/street_layout.gd")
const Rental = preload("res://street/phone/rental.gd")
var errors := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, title: String) -> void:
	if not ok:
		errors += 1
	print("PASS " if ok else "FAIL ",title)


func _run() -> void:
	var game: Game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.dialogue.set_hour_for_test(13.)
	game._update_view()
	for pair in [[Layout.WEST_BAYS,"xinghua_1"],[Layout.EAST_BAYS,"xinghua_2"]]:
		var row: Array = pair[0]
		var start: float = row.front()[0]
		var end: float = row.back()[1]
		var building := game.buildings.find_child(pair[1],true,false) as Node3D
		var glass := building.find_child("*XinghuaLandingGlass*",true,false) as MeshInstance3D
		var cursor := start
		var unit := 0
		for bay in row:
			check(is_equal_approx(cursor,bay[0]) and bay[1]>cursor,"沿街连续 "+bay[2])
			cursor = bay[1]
			if bay[3]!="unit": continue
			var x: float = (bay[0]+bay[1])*.5
			var t := (x-start)/(end-start)
			check(absf(t-(.25+.5*unit))<.10,"单元位于对应半栋的中段 %s" % x)
			unit+=1
			var bounds := glass.global_transform*glass.get_aabb()
			var axis := bounds.position.x+.75 if unit==1 else bounds.end.x-.75
			check(absf(axis-x)<.015,"门洞与 Blender 楼梯窗对齐 %s" % x)
			check(game._clear_ground_segment(Vector2(x,-2.91),Vector2(x,-7.12),Game.BODY_RADIUS)
				and not game._static_ground_clear(Vector2(x,-7.53),Game.BODY_RADIUS),
				"门厅到台阶 %s" % x)
			check(is_equal_approx(game._ground_height(Vector2(x,-6.89)),.15),"门槛与室内地坪齐平 %s" % x)
		check(unit==2,"每楼两个单元 "+pair[1])
	for x in Layout.INNER_UNITS:
		check(game._clear_ground_segment(Vector2(x,-23.49),Vector2(x,-27.62),Game.BODY_RADIUS),
			"楼前没有花坛或垃圾桶阻挡 %s" % x)
	for index in [2,3]:
		var door: Vector2 = Rental.ROOMS[index].door
		check(is_equal_approx(door.x,Layout.INNER_UNITS[index-1]) and game._can_stand(door),
			"回家落点在单元门前 "+Rental.ROOMS[index].name)
	for route in [[Vector2(0,-3.1),Vector2(0,-47.2),.56],
			[Vector2(-2.34,-3.1),Vector2(-2.34,-18.),.39],
			[Vector2(-44.5,-23.39),Vector2(44.5,-23.39),.56]]:
		check(game._clear_ground_segment(route[0],route[1],route[2]),"通行 %s" % [route])
	for at in [Vector2(-4.37,-7.24),Vector2(-3.27,-7.55),Vector2(3.,-9.),Vector2(1.85,-8.14),
			Vector2(9.3,-27.),Vector2(-13.,-20.4),Vector2(22.5,-20.),Vector2(37.8,-20.)]:
		check(not game._static_ground_clear(at,Game.BODY_RADIUS),"设施碰撞 %s" % at)
	for npc in [[Layout.REALTY_X+1., "RealtyAgent"],[Layout.TEA_X-.65,"MixueClerk"],[Layout.RICE_X,"RiceBowlOwner"]]:
		game.ground_point=Vector2(npc[0],-4.79)
		game._update_view()
		check(game._nearby_talker()==game.clerks_by_name[npc[1]],"原店铺交互 "+npc[1])
	for view in [[Vector2(0.,-4.),false],[Vector2(0.,-10.9),true],[Vector2(0.,-15.),false],
			[Vector2(-27.72,-21.68),true]]:
		game.ground_point=view[0]
		game._update_view()
		check(game.street.cutaway_state.is_empty()!=view[1],"通过门楼及车棚时保持视野 %s" % view[0])
	for hour: float in [13.,21.,7.]:
		game.dialogue.set_hour_for_test(hour)
		game._update_world_time(true)
		var lamps := game.street.get_node("XinghuaCompoundEntrance").find_children("*","Light3D",false,false)
		check(lamps.size()>=6 and lamps.all(func(light): return light.visible==(hour==21.)),
			"南门灯光 %s" % hour)
	print("Xinghua checks completed with ",errors," failure(s).")
	quit(int(errors>0))
