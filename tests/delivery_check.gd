extends SceneTree
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Actor = preload("res://street/street_actor.gd")
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	print("PASS " if ok else "FAIL ",description)
	if not ok: failures+=1

func tap(control: Control) -> void:
	for frame in 4: await process_frame
	var pos := control.get_global_transform_with_canvas()*(control.size*.5)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = pos
		event.pressed = pressed
		root.push_input(event,true)
	for frame in 4: await process_frame

func tap_text(phone: Control, title: String) -> void:
	for child in phone.find_children("*","Button",true,false):
		if child.is_visible_in_tree() and (child.text==title or child.tooltip_text==title):
			await tap(child)
			return
	check(false,"missing button "+title)

func run() -> void:
	var g: Game = Map.instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var d := g.dialogue
	var phone := d.phone
	var rider := phone.delivery
	g._toggle_vehicle(Actor.RideMode.EBIKE)
	check(g.actor.ride_mode==Actor.RideMode.FOOT and not phone.rider_tile.visible,"locked at start")
	d.toggle_phone()
	phone.open_app(phone.App.CITY)
	await tap_text(phone,"外卖骑手")
	check(phone.app==phone.App.RIDER,"85 city position opens orders")
	phone._accept_order(0,rider.orders[0].id,true)
	check(not rider.unlocked and rider.active_count()==0,"ownership required")
	await tap_text(phone,"购入二手电瓶车  ¥600")
	phone._buy_ebike(true)
	check(d.cash==400 and d.progress.vehicle==2,"purchase once")
	await tap_text(phone,"接单")
	phone.go_home()
	check(phone.rider_tile.visible and rider.active_count()==1,"first acceptance unlocks app")
	d.dismiss()
	g.ground_point=g.Layout.LABOR_GATE+Vector2(0,2)
	g._try_talk()
	d.choices.get_child(0).pressed.emit()
	check(phone.visible and phone.app==phone.App.RIDER,"market board")
	phone._accept_order(1,rider.orders[1].id,false)
	phone.go_home()
	await tap(phone.rider_tile)
	check(phone.app==phone.App.RIDER,"rider launcher")
	phone._accept_order(2,rider.orders[2].id,false)
	check(rider.active_count()==3 and not rider.accept(0,rider.orders[0].id,d.progress),"three unique orders")
	phone._rider_map()
	check(g.hud.minimap.expanded and not d.is_open(),"map from orders")
	g.hud.minimap.set_expanded(false)
	g.ground_point=rider.orders[0].drop
	check(rider.nearby(g.ground_point)==-1,"cannot deliver before pickup")
	for i in rider.STORES.size():
		var at: Vector2 = rider._new_order(0,i).pickup
		check(g._can_occupy(at,Actor.RideMode.EBIKE,0),"ride to pickup "+str(at))
	for order in rider.orders:
		g.ground_point=order.pickup
		g._try_talk()
		check(order.stage==rider.Stage.DROP and d.cash==400,"pickup "+order.store)
	g.ground_point=rider.orders[1].drop
	g._try_talk()
	check(d.cash==400 and rider.completed==0,"no delivery on foot")
	g._toggle_vehicle(Actor.RideMode.EBIKE)
	check(g.actor.ride_mode==Actor.RideMode.EBIKE,"ride purchased bike")
	var total := 0
	for i in [1,2,0]:
		var order := rider.orders[i]
		var old := rider.orders.duplicate(true)
		g.ground_point=order.drop
		check(g._can_occupy(g.ground_point,Actor.RideMode.EBIKE,0),"ride to "+order.address)
		g._try_talk()
		total+=order.pay
		check(d.cash==400+total and d.progress.earnings==total and rider.income==total,"pay "+order.address)
		var fresh := rider.orders[i]
		check(fresh.id!=order.id and fresh.stage==rider.Stage.AVAILABLE and fresh.pay>=10 and fresh.pay<=30,"replace only delivered order")
		check(not rider.accept(i,order.id,d.progress) and rider.interact(g.ground_point,true,d)=="","ignore stale acceptance and duplicate delivery")
		for j in 3:
			if j!=i: check(old[j]==rider.orders[j],"other slot unchanged")
	check(rider.completed==3 and rider.active_count()==0,"all done")
	g.queue_free()
	await process_frame
	quit(failures)
