extends SceneTree
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Trade = preload("res://street/night_trade.gd")
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, title: String) -> void:
	print("PASS " if ok else "FAIL ",title)
	if not ok: failures+=1

func run() -> void:
	var g: Game = Map.instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var m := g.market
	var d := g.dialogue
	var panel := d.stall_panel
	d.set_hour_for_test(17,59)
	g.ground_point = Vector2(m.X[0],m.Z)
	check(not m.visible and m.nearby(g.ground_point)<0 and g._can_stand(g.ground_point),"daytime sidewalk")
	d.set_hour_for_test(18)
	check(m.visible and g._can_stand(g.ground_point),"opening clears player")
	for i in m.X.size():
		g.ground_point = Vector2(m.X[i],12.1)
		check(m.nearby(g.ground_point)==i and g._static_ground_clear(g.ground_point,.21),"approach %d"%i)
		check(m.blocks(Vector2(m.X[i],m.Z),.21)==(m.KINDS[i]>=0),"pitch collision %d"%i)
	for i in [0,2,3,5,6,7]:
		g.ground_point = Vector2(m.X[i],12.1)
		g._update_view()
		g._try_talk()
		var item: Array = Trade.selection(i,m.KINDS[i])[0]
		var cash := d.cash
		d.choices.get_child(0).pressed.emit()
		check(d.cash==cash-item[2] and d.purchases[item[0]]==1,"purchase "+item[0])
		if i==0:
			d.choices.get_child(0).pressed.emit()
			check(d.worn_outfit==item[0],"wear immediately")
		if i==2 or i==5:
			var before := g.hunger
			d.choices.get_child(0).pressed.emit()
			check(g.hunger==minf(100,before+(10 if i==2 else 30)) and not d.purchases.has(item[0]),"eat immediately")
		d.dismiss()
	g.ground_point = g.Layout.NIGHT_PITCH
	g._update_view()
	g._update_interaction_prompt()
	check(d.prompt.visible and "摆摊" in d.prompt.text,"clickable empty pitch")
	d.prompt.pressed.emit()
	d.choices.get_child(0).pressed.emit()
	check(d.phone.visible and d.phone.app==d.phone.App.PIN,"link to phone")
	var store := d.phone.store
	var price_before := d.cash
	store.checkout({1:25,3:1},false)
	store.pay()
	check(d.cash==price_before-175,"pay supplier")
	d.dismiss()
	var shirt: Array = store.STOCK[store.PIN][3]
	d._equip_outfit(shirt[0])
	check(Trade.stock(d).size()==1,"protect worn item")
	g._try_talk()
	check(panel.visible and panel.sale.sold==4,"one hour estimate")
	panel.adjust(3,0)
	check(panel.sale.sold==16 and panel.minutes==240,"until close")
	var item: Array = panel.goods[0]
	check(Trade.quote(d,item,20,240).sold==8 and Trade.quote(d,item,5,240).sold==25,"inverse speed and stock limit")
	check(Trade.quote(d,item,999,240).sold==0 and Trade.quote(d,item,0,240).is_empty(),"high and invalid price")
	var cash := d.cash
	var energy := g.stamina
	var food := g.hunger
	panel.start.pressed.emit()
	check(d.transitioning and m.active>=0 and m.booth.visible,"animated sale")
	d.dismiss()
	panel.start.pressed.emit()
	var frames := 0
	while d.transitioning and frames<400:
		await process_frame
		frames+=1
	check(not d.transitioning and d.dialogue.visible and not m.booth.visible,"return to receipt")
	check(d.cash==cash+160 and d.purchases[item[0]]==9 and d.progress.earnings==64,"settle once, retain stock")
	check(d.time_text()=="22:00" and not m.visible,"close at 22")
	check(is_equal_approx(g.stamina,energy-15) and is_equal_approx(g.hunger,food-5) and d.progress.hygiene==85,"half of site shift")
	d.dismiss()
	d.set_hour_for_test(21,53)
	g._try_talk()
	check(panel.minutes==7 and Trade.quote(d,item,5,8).is_empty(),"late start")
	var remaining: int = d.purchases[item[0]]
	var wallet := d.cash
	panel.adjust(1,989)
	panel.start.pressed.emit()
	for i in 300:
		if not d.transitioning: break
		await process_frame
	check(d.dialogue.visible and d.cash==wallet and d.purchases[item[0]]==remaining,"no phantom sales")
	check(d.time_text()=="22:00" and is_equal_approx(d.progress.hygiene,85.-7./16.),"partial costs")
	d.dismiss()
	d.set_hour_for_test(22)
	check(Trade.quote(d,item,5,1).is_empty() and m.nearby(g.ground_point)<0,"no overtime")
	print("Night market failures ",failures)
	quit(int(failures>0))
