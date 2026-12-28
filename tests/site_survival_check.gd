extends SceneTree
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const L = Game.Layout
var failures := 0
func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures+=1

func run() -> void:
	var g: Game = Map.instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var d := g.dialogue
	var p := d.progress
	var r := d.phone.rental
	check(d.cash==1000 and d.time_text()=="08:00","opening")
	for point in g.SERVICES:
		check(g._static_ground_clear(point,.33) and L.playable(point,.33),"accessible "+str(point))
	for i in 48:
		var at := Vector2(92,-15-i)
		if not g._static_ground_clear(at,.33) or not L.playable(at,.33): check(false,"lane "+str(at))
	check(d.hunger_restore_for("泡面","food")==30 and d.hunger_restore_for("饼干","food")==10 and d.hunger_restore_for("水","drink")==5,"food groups")
	g.ground_point = L.LUNCH
	g._try_talk()
	d.choices.get_child(0).pressed.emit()
	check(d.cash==988 and d.purchases.has("工地盒饭"),"lunch")
	d.dismiss()
	g.ground_point = L.LODGING
	g._try_talk()
	r.detail(1)
	r.sign_lease(1,true)
	check(d.cash==888 and r.active() and r.end_day==2,"day room")
	p.hygiene = 40
	r.rest()
	check(not r.active() and d.day==2 and p.hygiene==100 and is_equal_approx(g.hunger,20),"day expires after sleep")
	r.detail(0)
	r.sign_lease(0)
	check(d.cash==288 and r.end_day==32,"month room")
	d.dismiss()
	g.hunger = 100
	g._sync_vitals_ui()
	p.mood=50
	p.hygiene=70
	d.advance_minutes(1440)
	check(is_equal_approx(g.hunger,40) and is_equal_approx(p.mood,50),"cross 80 and 60")
	p.hygiene=40
	d.advance_minutes(720)
	check(is_equal_approx(p.mood,40) and is_equal_approx(g.hunger,10),"stacked half day")
	d.advance_minutes(240)
	check(p.health==90 and g.hunger==0,"empty stomach")
	d.advance_minutes(720)
	check(not p.sick() and is_equal_approx(p.health,80),"health threshold")
	d.advance_minutes(1)
	g._physics_process(.01)
	d.dismiss()
	check(d.admitted and d.dialogue.visible,"forced hospital")
	var day := d.day
	g._treatment()
	check(d.day==day+1 and p.health==100 and g.ground_point==L.HOSPITAL,"discharge")
	for i in 6:
		if i%2==0:
			d.day+=1
			g.stamina=100 # Simulate resting overnight when skipping to the next morning.
			d.set_hour_for_test(8)
		g.ground_point=L.SITE
		g._try_talk()
		if i==0:
			g._auto_shift(false)
			check(g.shift==null and p.site_shifts==0 and p.earnings==0,"manual record required")
		check(d.site_panel.visible and not d.site_panel.manual.disabled,"gate opens panel")
		d.site_panel.manual.pressed.emit()
		var job := g.shift
		await process_frame
		var yard := g.work_yard
		job.set_process(false)
		check(not g.actor.backpack_root.is_visible_in_tree(),"backpack removed during labor")
		if i==0:
			for frame in 35: yard.step(1./60.,Vector2.RIGHT,true,false)
			check(yard.at.x<yard.MIX.x+.4,"wheelbarrow collision")
			for frame in 25: yard.step(1./60.,Vector2.DOWN,true,false)
			for frame in 62: yard.step(1./60.,Vector2.RIGHT,true,false)
			for frame in 200: yard.step(1./60.,Vector2.DOWN,true,false)
			check(yard.at.y>14 and yard.at.y<15,"cross yard to south fence")
			for frame in 320: yard.step(1./60.,Vector2.LEFT,true,false)
			check(yard.at.x< -29 and yard.at.x> -30,"walk along fence to extended west corner")
			yard.at = yard.STOPS[0]
		var travel := 0.
		var stages := {}
		for frame in 3600:
			if g.shift==null: break
			var offset: Vector2 = yard.target_point()-yard.at
			for key in ["ui_left","ui_right","ui_up","ui_down","street_interact"]:
				Input.action_release(key)
			Input.action_press("sprint")
			if offset.length()<=.43: Input.action_press("street_interact")
			else:
				if absf(offset.x)>.05: Input.action_press("ui_left" if offset.x<0 else "ui_right")
				if absf(offset.y)>.05: Input.action_press("ui_up" if offset.y<0 else "ui_down")
			var before := yard.at
			stages[yard.stage] = true
			job._process(1./60)
			if yard.stage>=2: travel+=before.distance_to(yard.at)
		check(stages.size()==6 and travel>187.,"loaded and empty trips %.1f m"%travel)
		for key in ["ui_left","ui_right","ui_up","ui_down","street_interact","sprint"]:
			Input.action_release(key)
		check(not yard.active and yard.delivered==10 and g.actor.backpack_root.visible,"physical deliveries and scene restoration")
		check(p.labor_shifts==i+1 and g.shift==null,"complete labor "+str(i))
		d.dismiss()
	check(p.earnings==1200 and p.hygiene==0,"wages and hygiene")
	d.talk_to(d.People.PEOPLE.NoodleOwner)
	check("皱" in d.line.text and d.choices.get_child_count()==2 and not d.can_add_friend("NoodleOwner"),"dirty story blocked, meals still available")
	d.dismiss()
	g._site_menu(true)
	g._start_shift(true)
	check(g.shift==null,"daily cap")
	d.dismiss()
	d.day+=1
	g.stamina=100
	d.set_hour_for_test(8)
	g._site_menu(true)
	g._start_shift(true)
	var trade := g.shift
	check(not g.actor.backpack_root.is_visible_in_tree(),"backpack removed during skilled work")
	await process_frame
	for i in 10:
		for entry in trade.PLANS[i%trade.PLANS.size()]:
			trade.selected=trade.pieces.find(entry[0])
			trade.place(Vector2i(entry[1],entry[2]))
	check(p.earnings==1600 and g.shift==null,"blueprints and skilled pay")
	d.dismiss()
	d.set_hour_for_test(13,55)
	g._site_menu(true)
	g._start_shift(false)
	g.shift._process(2)
	check(d.time_text()=="14:00" and p.earnings==1700 and p.site_shifts==2,"idle until closing earns base")
	var best := p.site_best.duplicate()
	check(best[0].x==10 and best[1].x==10,"manual personal best by job")
	check(not p.remember_shift(false,7,2) and not p.remember_shift(false,10,240),"ignore weaker and slower results")
	d.dismiss()
	d.day+=1
	g.stamina=100
	d.set_hour_for_test(13,59)
	g._site_menu(true)
	var cash := d.cash
	g._auto_shift(false)
	check(d.cash==cash and p.site_shifts==0,"record cannot fit before closing")
	d.dismiss()
	d.set_hour_for_test(8)
	p.wash()
	g.hunger=100
	g._sync_vitals_ui()
	g._site_menu(true)
	var before_work := g.actor.transform
	var energy := g.stamina
	var panel := d.site_panel
	check(panel.visible and not panel.automatic.disabled and panel.offers[0].record.pay==200,"automatic quote")
	panel.automatic.pressed.emit()
	check(not g.work_yard.active and g.actor.transform==before_work and g.actor.backpack_root.visible and not panel.visible,"instant work stays at gate")
	check(is_equal_approx(g.stamina,energy-p.SITE_STAMINA),"automatic stamina charged once")
	check(g.shift==null and d.cash==cash+200 and d.minutes_of_day==480+best[0].y and p.hygiene==70 and p.labor_shifts==8,"automatic labor pays record and consumes time")
	check(is_equal_approx(g.hunger,100-best[0].y/24.),"automatic shift consumes food")
	g._site_menu(true)
	panel.tabs[1].pressed.emit()
	check(panel.skilled and panel.offers[1].record.pay==400,"skilled panel")
	panel.automatic.pressed.emit()
	check(d.cash==cash+600 and p.hygiene==40 and p.site_shifts==2 and p.site_best==best,"skilled automatic pay and independent records")
	g._auto_shift(false)
	check(d.cash==cash+600,"automatic shift cap")
	d.dismiss()
	p.site_best[0]=Vector2i.ZERO
	for groups in [0,4]:
		for auto in [false,true]:
			d.day+=1
			d.set_hour_for_test(8)
			g.stamina=100
			p.wash()
			g.hunger=80
			g._sync_vitals_ui()
			var hp:=p.health
			cash=d.cash
			g._site_menu(true)
			if auto:
				check(not panel.automatic.disabled and panel.offers[0].record.pay==100+groups*10,"record includes base")
				panel.automatic.pressed.emit()
			else:
				panel.manual.pressed.emit()
				for n in range(groups/2): g.shift.complete_round()
				g.shift._process(60.1)
			check(g.shift==null and d.cash==cash+100+groups*10 and d.time_text()=="12:00","guarantee + %d groups, auto %s"%[groups,auto])
			check(p.health==hp and g.stamina==70 and p.hygiene==70 and g.hunger==70,"same shift costs")
			d.dismiss()
	g.queue_free()
	await process_frame
	quit(failures)
