extends SceneTree

const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Layout = preload("res://street/street_layout.gd")
var failed := 0


func _initialize() -> void:
	call_deferred("_run")


func check(condition: bool, title: String) -> void:
	if not condition:
		failed += 1
	print("PASS " if condition else "FAIL ",title)


func _run() -> void:
	var game: Game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.dialogue.set_hour_for_test(13.)
	game._update_view()
	for name in ["鲜蔬门店","鲜鱼水产","沃全鲜超市","鲜蔬食品仓库"]:
		var face: ShaderMaterial = game.district.materials["SignPrint_"+name]
		check(face.shader == preload("res://street/market_canvas.gdshader") and
			face.get_shader_parameter("prints") != null,"喷绘布门头 "+name)
	for name in ["周家果园","小林鲜果"]:
		check(game.street.materials.has("SignPrint_"+name+"_Side"),"水果摊招牌 "+name)
	for key in ["PoleCement","PoleSteel","BinGreen","BinCharcoal","SignWaste0","SignWaste1","RoadsideFoliage"]:
		check(game.district.materials.has(key),"东巷路边材质 "+key)
	check(game.street.materials.has("BinBlue") and game.street.materials.has("SignWaste2"),"双格分类桶贴印")
	check(game.street.materials.has("PoleCement"),"商贸街高压线杆")
	for building: Array in Layout.VILLAGE_INFILL:
		var lot: Rect2 = building[0]
		check(not game._static_ground_clear(lot.get_center(),Game.BODY_RADIUS), "住宅有碰撞 %s" % lot)
	for route in [
			[Vector2(92.5,-3.),Vector2(92.5,-47.)],
			[Vector2(80.,-2.36),Vector2(90.,-2.36)],
			[Vector2(99.,11.72),Vector2(116.,11.72)],
			[Vector2(90.59,-5.),Vector2(90.59,-44.8)],
			[Vector2(65.6,-14.68),Vector2(92.5,-14.68)],
			[Vector2(65.6,-24.68),Vector2(82.62,-24.68)],
			[Vector2(82.62,-24.68),Vector2(82.62,-32.36)],
			[Vector2(74.,-14.68),Vector2(74.,-16.41)],
			[Vector2(76.9,-14.68),Vector2(76.9,-16.18)]]:
		check(game._clear_ground_segment(route[0],route[1],Game.BODY_RADIUS),"通行 %s" % [route])
	for interaction in [
			[Vector2(72.33,-16.41),"VegShopOwner"],
			[Vector2(76.79,-16.12),"FishShopOwner"],
			[Vector2(94.43,-5.06),"VillageSnackStallVendor"]]:
		game.ground_point = interaction[0]
		game._update_view()
		var talker := game._nearby_talker()
		check(game._can_stand(game.ground_point) and talker != null and talker.name == interaction[1],
			"摊前对话 " + interaction[1])
	for point: Vector2 in [Vector2(72.33,-17.35),Vector2(76.8,-17.35),Layout.FACTORY_GATE,
			Vector2(82.,-.6),Vector2(89.43,-8.72),Vector2(96.88,-21.72),Vector2(89.80,-21.15),
			Vector2(68.,-16.5),Vector2(88.94,-36.8),Vector2(95.7,-5.05)]:
		check(not game._static_ground_clear(point,Game.BODY_RADIUS),"不能穿过 %s" % point)
	for hour: float in [13.,19.,21.,2.,6.]:
		game.dialogue.set_hour_for_test(hour)
		game._update_world_time(true)
		var open := hour>=6. and hour<20.
		var lit := hour>=17.5 or hour<6.
		var district := game.district
		check(district.market_lights.size()==2 and district.market_lights.all(
			func(entry): return entry[0].visible==open),"生鲜营业灯 %s 时" % hour)
		for name in ["鲜蔬门店","鲜鱼水产"]:
			var cloth := district.storefront_signs[district.materials["SignPrint_"+name]]
			check((cloth.glow>0.)==(lit and open),"布面灯箱 %s %s 时" % [name,hour])
		var bulbs := district.night_lamps.filter(func(e): return e.light.light_color.g<.3)
		check(not bulbs.is_empty() and bulbs.all(func(e): return e.light.visible==lit),
			"巷口灯 %s 时" % hour)
		var curtains := district.storefront_signs[district.materials[district.palette.home_glow]]
		check((curtains.glow>0.)==(hour>=17.5 or hour<.5),"住户窗灯 %s 时" % hour)
	print("Village checks completed with ",failed," failure(s).")
	quit(int(failed>0))
