extends SceneTree

const MAP := preload("res://street/commercial_street.tscn")
const Game := preload("res://street/street_game.gd")
const Actor := preload("res://street/street_actor.gd")
const Layout := preload("res://street/street_layout.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAP.instantiate() as Game
	root.add_child(game)
	game.set_physics_process(false)
	_set_time(game, 14)
	_check_riding(game)
	_check_walkways(game)
	_check_wenming_doorways(game)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_check_historical_pose(load(args[0]) as GDScript)
	print("Street repair checks completed with %d failure(s)." % failures)
	quit(1 if failures else 0)


func _set_time(game: Game, hour: float) -> void:
	game.dialogue.minutes_of_day = hour * 60.0
	game.dialogue._sync_period_from_clock()
	game._update_view()
	game.wenming.update_schedules(hour, 0.0, game.clerks_by_name, null, true, 0.0)


func _check_riding(game: Game) -> void:
	var front := Layout.WENMING_SHOP_FRONT
	var x0 := Layout.WENMING_ROW_START
	var hotpot_glass := x0 + 2.60
	for mode: Actor.RideMode in [Actor.RideMode.BICYCLE, Actor.RideMode.EBIKE]:
		var speed := Game.BICYCLE_SPEED if mode == Actor.RideMode.BICYCLE else Game.EBIKE_SPEED
		var start := Vector2(hotpot_glass, front + 2.7)
		game.ground_point = start
		game.actor.rotation.y = PI
		game.actor.set_ride_mode(mode)
		game._update_view()
		_expect(game._can_stand(start), "%s initially fits in the sidewalk" % mode)
		for i in range(45):
			game._walk(Vector2(0,-speed / 60),1.0 / 60.0)
		var stopped := game.ground_point
		_expect(stopped.y > front + 0.95 and stopped.y < start.y - 0.55
			and game._can_stand(stopped), "%s tire stops before visual glass at %.3f" % [mode,stopped.y - front])
		for i in range(10):
			game._walk(Vector2(-0.065,-0.035),1.0 / 60.0)
		_expect(game.ground_point.x < stopped.x - 0.18 and game._can_stand(game.ground_point),
			"%s slides at a shallow angle while remaining clear" % mode)
		var stop := game.ground_point
		for i in range(5):
			game._walk(Vector2(-0.14,0),1.0 / 60.0)
		_expect(game.ground_point.x < stop.x - 0.12 and game._can_stand(game.ground_point),
			"%s turning near a wall stays clear" % mode)
		var forbidden := Vector2(hotpot_glass, front + 0.40)
		game.actor.rotation.y = PI
		_expect(game._can_occupy(forbidden,Actor.RideMode.FOOT,PI)
			and not game._can_occupy(forbidden,mode,PI), "%s considers more than the pedestrian disc" % mode)
		game.ground_point = forbidden
		game.actor.set_ride_mode(Actor.RideMode.FOOT)
		game._update_view()
		game._toggle_vehicle(mode)
		_expect(game.actor.ride_mode == Actor.RideMode.FOOT, "%s refuses to mount against a facade" % mode)
		game.ground_point = start
		game.actor.set_ride_mode(mode)
		game._update_view()
		game.hud.minimap.set_expanded(true)
		_expect(not game._teleport_from_map(forbidden) and game.ground_point == start,
			"%s map teleport preserves the rider footprint" % mode)
		game.actor.set_ride_mode(Actor.RideMode.FOOT)


func _check_walkways(game: Game) -> void:
	var front := Layout.WENMING_SHOP_FRONT
	for hour: float in [5.,14.]:
		_set_time(game,hour)
		_check_path(game,Vector2(Layout.WENMING_ROW_START,front+1.55),
			Vector2(Layout.WENMING_ROW_END,front+1.55),"continuous pavement at %.1f"%hour)
	for bridge: Vector2 in [Layout.WEST_BRIDGE_X, Layout.WEST_PARK_BRIDGE_X]:
		var mid := (bridge.x + bridge.y) * .5
		_check_path(game, Vector2(mid,Layout.RIVER_NORTH_EDGE - .35),
			Vector2(mid,Layout.RIVER_SOUTH_EDGE + .35), "walk across stone bridge")
		_expect(not game._static_ground_clear(Vector2(bridge.x + .1,19.3),Game.BODY_RADIUS),
			"stone bridge post and rail share the boundary")
	var school := Vector2(Layout.SCHOOL_CENTER, Layout.SHOPFRONT_LINE)
	_check_path(game, school + Vector2(0,.7), school + Vector2(0,-1.1), "walk into existing school entrance")
	for sample in [[Layout.PARK_PLAZA,.185],[Layout.PARK_COURT.get_center(),.196],
			[Layout.PARK_FIT.get_center(),.19],[Layout.PARK_TABLE.get_center(),.19],
			[Layout.PARK_PLAY.get_center(),.196],[Layout.PARK_PAVILION,.47],
			[Layout.PARK_PAVILION+Vector2(0,2.55),.31],[Layout.PARK_BRIDGE,.543]]:
		_expect(is_equal_approx(game._ground_height(sample[0]),sample[1]),"park surface %s" % sample[0])
	for path in [
		[Vector2(Layout.PARK_NORTH_X,-4),Vector2(Layout.PARK_NORTH_X,34)],
		[Vector2(Layout.PARK_SOUTH_X,32),Vector2(Layout.PARK_SOUTH_X,56.4)],
		[Vector2(-72.,33.5),Vector2(-38.,33.5)],
		[Vector2(-90.,24.18),Vector2(-38.,24.18)],
		[Vector2(-89.8,34.55),Vector2(-71.6,34.55)],
		[Vector2(-73.53,34.54),Vector2(-73.53,29.6)],
		[Vector2(-45.3,33.5),Vector2(-45.3,24.1)],
		[Vector2(-53.72,33.5),Vector2(-53.72,28.4)],
		[Vector2(-42.98,34.),Vector2(-42.98,36.4)],
		[Vector2(-71.,39.3),Vector2(-52.,39.3)],
		[Vector2(Layout.PARK_EAST_X,-3.4),Vector2(Layout.PARK_EAST_X,11.)],
		[Vector2(-90.,10.98),Vector2(-40.,10.98)],
		[Vector2(-48.65,10.98),Vector2(-48.65,33.5)],
		[Vector2(-59.5,10.98),Vector2(-59.5,17.2)],
		[Vector2(-63.56,16.42),Vector2(-55.12,16.42)],
	]:
		_check_path(game,path[0],path[1],"park link %s → %s" % path)
	for obstacle: Vector2 in [Vector2(-61.,28.),Vector2(-61.,36.),Layout.PARK_BRIDGE+Vector2(0,1.07),
			Layout.PARK_TABLE.get_center(),Layout.PARK_FIT.get_center(),Layout.PARK_COURT.get_center(),
			Vector2(-55.9,29.5),Vector2(-54.45,37.),Vector2(-59.5,18.),Vector2(-73.6,19.),Vector2(-47.,19.)]:
		_expect(not game._static_ground_clear(obstacle,Game.BODY_RADIUS),"water or equipment at %s"%obstacle)
	var last := game._ground_height(Layout.PARK_BRIDGE-Vector2(4.,0))
	var smooth := true
	for i in 81:
		var y := game._ground_height(Layout.PARK_BRIDGE+Vector2(-4.+i*.1,0))
		smooth = smooth and absf(y-last)<.027
		last = y
	_expect(smooth,"arched bridge joins both banks without a step")
	# Sample the two driving directions through each seam, including T-junctions.
	for pair in [
		[Vector2(-116.,4.45),Vector2(134.,4.45)],
		[Vector2(-116.,45.85),Vector2(56.,45.85)],
		[Vector2(-98.3,-54.5),Vector2(57.,-54.5)],
		[Vector2(-98.3,-110.),Vector2(-98.3,116.)],
		[Vector2(57.05,-110.),Vector2(57.05,116.)],
		[Vector2(-30.5,46.),Vector2(-30.5,116.)],
		[Vector2(-167.,116.5),Vector2(57.,116.5)],
	]:
		var dir: Vector2 = (pair[1]-pair[0]).normalized()
		for side: float in [-2.,2.]:
			var start: Vector2 = pair[0]+dir.orthogonal()*side
			var finish: Vector2 = pair[1]+dir.orthogonal()*side
			var steps := ceili(start.distance_to(finish)*5)
			var problem := ""
			for i in steps+1:
				var pt := start.lerp(finish,float(i)/steps)
				if not Layout.playable(pt,.25) or not game._static_ground_clear(pt,.25) or not is_equal_approx(game._ground_height(pt),Layout.EXPANSION_ROAD_HEIGHT):
					problem = " blocked or raised at %s (%.3f)" % [pt,game._ground_height(pt)]
					break
			_expect(problem.is_empty(),"road %s to %s%s" % [start,finish,problem])
	var walk := game.life.walkers.back().path as Curve2D
	var clear_loop := walk.get_point_count()>4 and walk.get_point_position(0).is_equal_approx(walk.get_point_position(walk.point_count-1))
	for i in ceili(walk.get_baked_length()*10):
		if not game._static_ground_clear(walk.sample_baked(i*.1),Game.BODY_RADIUS):
			clear_loop = false
			break
	_expect(clear_loop,"closed, walkable waterfront circuit")
	_expect(Layout.location_name(Layout.PARK_DECK.get_center())=="兴华河滨公园" and Layout.location_name(Layout.PARK_PAVILION)=="兴华河滨公园","both park banks share a location")
	var park_section: Node3D = game.west_district.get_node("RiversidePocketPark")
	_expect(not game.west_district.camera_covers.has(park_section), "park excluded from cutaway volumes")


func _check_wenming_doorways(game: Game) -> void:
	var front := Layout.WENMING_SHOP_FRONT
	for hour: float in [5.,14.,21.]:
		_set_time(game,hour)
		for id: String in game.wenming.shops:
			var shop := game.wenming.get_shop_state(id)
			var doors := [shop.door_pos.x]
			if id=="phone":
				doors = [Layout.WENMING_PHONE_DOOR_X.x,Layout.WENMING_PHONE_DOOR_X.y]
			for x: float in doors:
				_expect(not game._static_ground_clear(Vector2(x,front-.05),Game.BODY_RADIUS)
					and not game._static_ground_clear(Vector2(x,front-2.),Game.BODY_RADIUS),
					"%s street-only entrance %.2f at %.1f"%[id,x,hour])
	_set_time(game,14.)


func _check_path(game: Game, from: Vector2, to: Vector2, name: String) -> void:
	var count := ceili(from.distance_to(to)*10)
	for i in count+1:
		var at := from.lerp(to,float(i)/count)
		if not Layout.playable(at, Game.BODY_RADIUS) or not game._static_ground_clear(at, Game.BODY_RADIUS):
			_expect(false, "%s blocked at %s" % [name, at])
			return
	_expect(true, name)


func _check_historical_pose(baseline: GDScript) -> void:
	if baseline == null:
		_expect(false, "historical actor script loads")
		return
	var old: Node3D = baseline.new()
	var current := Actor.new()
	root.add_child(old)
	root.add_child(current)
	for speed: float in [0.0,Game.WALK_SPEED,Game.RUN_SPEED]:
		var same := true
		for i in range(24):
			for model in [old,current]:
				model.gait_speed = speed
				model.idle_time = 1.25
				model.idle_phase = 0.48
				model.stride_weight = 1.0 if speed > 0 else 0.0
				model.run_weight = 1.0 if speed == Game.RUN_SPEED else 0.0
				model.phase = float(i) / 24
				model._pose()
			same = same and old.body.transform.is_equal_approx(current.body.transform)
			same = same and old.head.transform.is_equal_approx(current.head.transform)
			for side in range(2):
				same = same and old.feet[side].transform.is_equal_approx(current.feet[side].transform)
				same = same and old.elbows[side].transform.is_equal_approx(current.elbows[side].transform)
		_expect(same, "historical player pose matches at %.2f m/s across 24 phases" % speed)
	old.queue_free()
	current.queue_free()


func _expect(ok: bool, description: String) -> void:
	if not ok:
		failures += 1
	print("%s %s" % ["PASS" if ok else "FAIL",description])
