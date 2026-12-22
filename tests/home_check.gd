extends SceneTree
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Phone = preload("res://street/street_phone.gd")
const Plan = preload("res://street/homes/apartment.gd")
var fails := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok:bool,msg:String) -> void:
	checks += 1
	if not ok:
		print("FAIL ",msg)
		fails += 1

func navigate(plan:Plan) -> void:
	var desc := "%d-%d "%[plan.mode,plan.level]
	var start := plan.entry if plan.level==0 else plan.stairs
	check(plan.clear_at(start),desc+"spawn")
	check(plan.footprint.size()>6,desc+"articulated perimeter")
	check(not plan.on_floor(plan.bounds.end,.19),desc+"exterior blocked")
	for area in plan.obstruction:
		check(Geometry2D.is_point_in_polygon(area.get_center(),plan.footprint),desc+"fixture outside footprint "+str(area))
	var pending := [Vector2i.ZERO]
	var seen := {Vector2i.ZERO:true}
	var targets := plan.destinations.duplicate()
	while pending.size():
		var cell:Vector2i = pending.pop_back()
		var pos := start+Vector2(cell)*.096
		for key in targets.keys():
			if pos.distance_to(targets[key])<.14: targets.erase(key)
		for dir:Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var next := cell+dir
			if seen.has(next): continue
			seen[next] = true
			if plan.clear_at(start+Vector2(next)*.096):
				pending.append(next)
	for key in plan.destinations:
		check(not targets.has(key),desc+key+" is unreachable")
	for bed in plan.beds:
		check(plan.clear_at(bed+Vector2.DOWN*.34),desc+"foot of bed")
	check(seen.size()>350,desc+"walkable area")

func key(code:Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	root.push_input(e,true)
	e.pressed = false
	root.push_input(e,true)

func _run() -> void:
	var game := Map.instantiate() as Game
	root.add_child(game)
	game.set_physics_process(false)
	var d := game.dialogue
	var p := d.phone
	var rental := p.rental
	d.toggle_phone()
	p.show_tab(Phone.Section.RENT)
	var initial := d.cash
	check(rental.ROOMS.size()==6,"six homes")
	for i in 6:
		rental.detail(i)
		rental.buy_offer(i)
		rental.buy(i)
		check(not rental.can_live(i) and d.cash==initial,"no credit")
		rental.detail(i)
		rental.visit(i)
		await process_frame
		var v := game.tour
		check(v!=null and not game.hud.visible and not v.resident,"tour")
		check(v.world.world_3d!=root.world_3d,"separate space")
		v.offer_sleep()
		check(not v.confirming,"viewing cannot sleep")
		var start := v.cursor
		v.walk(Vector2.UP*.3,.16)
		check(start.distance_to(v.cursor)>.05,"walking "+str(i))
		v.walk(Vector2.DOWN*5.,1.)
		check(v.plan.clear_at(v.cursor),"collision")
		key(KEY_Q)
		check(v.zoom,"zoom")
		key(KEY_F)
		check(v.overview and not v.zoom and v.tags.size()>=2 and v.camera.projection==Camera3D.PROJECTION_ORTHOGONAL,"plan labels and camera")
		key(KEY_F)
		check(not v.overview and v.camera.projection==Camera3D.PROJECTION_PERSPECTIVE,"resume tour")
		navigate(v.plan)
		if i==5:
			for j in [1,2]:
				key(KEY_1+j)
				check(v.plan.level==j,"select floor "+str(j))
				navigate(v.plan)
			key(KEY_E)
			check(v.plan.level==1,"use stairs")
		key(KEY_ESCAPE)
		await process_frame
		check(game.tour==null and game.hud.visible and p.visible,"back to phone")
		check(d.cash==initial,"free visit")
	d.cash = 3000000
	for i in 6:
		var room:Dictionary = rental.ROOMS[i]
		rental.detail(i)
		rental.sign_lease(i)
		check(rental.can_live(i) and rental.active(),"lease "+str(i))
		rental.detail(i)
		rental.buy_offer(i)
		p.go_back()
		rental.buy(i)
		check(not i in rental.owned,"cancel purchase")
		var cash := d.cash
		rental.buy_offer(i)
		rental.buy(i)
		rental.buy(i)
		rental.detail(i)
		rental.sign_lease(i)
		check(i in rental.owned and d.cash==cash-room.sale and not rental.active(),"buy once "+str(i))
		rental.visit(i)
		await process_frame
		check(game.tour.resident,"owned home open")
		game.tour.offer_sleep()
		key(KEY_ESCAPE)
		check(not game.tour.confirming,"cancel sleep")
		game.tour.offer_sleep()
		key(KEY_E)
		await process_frame
		check(game.tour==null and d.time_text()=="08:00" and game.ground_point.distance_to(room.door)<=1.01,"sleep at "+str(i))
	d.advance_minutes(1440*90)
	for i in 6:
		check(rental.can_live(i),"owned beyond term")
	d.dismiss()
	game.queue_free()
	await process_frame
	print("Home checks: %d, failures: %d"%[checks,fails])
	quit(1 if fails else 0)
