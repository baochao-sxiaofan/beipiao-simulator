extends SceneTree
## Exercise pointer routing through the real launcher, app pages, and the street's economy.
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Phone = preload("res://street/street_phone.gd")
const People = preload("res://street/street_interactions.gd")
const Actor = preload("res://street/street_actor.gd")
const PIN = Phone.App.PIN
const TAO = Phone.App.TAO
var game: Game
var p: Phone
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, what: String) -> void:
	print("PASS " if ok else "FAIL ",what)
	failures += int(not ok)


func settle() -> void:
	for i in 4:
		await process_frame


func click(x: int, y: int, code := MOUSE_BUTTON_LEFT) -> void:
	var pos := p.screen.get_global_transform_with_canvas()*Vector2(x,y)
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	root.push_input(motion,true)
	var event := InputEventMouseButton.new()
	event.button_index = code
	event.position = pos
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)
	await settle()


func _run() -> void:
	game = Map.instantiate()
	root.add_child(game)
	game.dialogue.set_hour_for_test(14)
	game.set_physics_process(false)
	await settle()
	var d := game.dialogue
	p = d.phone
	var store := p.store
	var rental := p.rental
	d.toggle_phone()
	await settle()
	check(p.clock.text==d.time_text() and p.app==Phone.App.HOME and not p.we_badge.visible,"clock and launcher")
	await click(68,700)
	check(p.app==Phone.App.WE and p.people_rows.is_empty(),"We inbox has no strangers")
	await click(386,72)
	check(p.tab==Phone.Section.NEW and p.people_rows.is_empty(),"plus cannot reveal strangers")
	await click(205,811)
	check(p.app==Phone.App.HOME,"gesture bar returns to desktop")
	await click(-80,450)
	check(not d.is_open(),"outside tap closes device")
	d.set_hour_for_test(18)
	d.talk_to(People.PEOPLE.RiverOrchard)
	d._generic_reply(d.person.chat)
	d.dismiss()
	d.set_hour_for_test(14)
	d.toggle_phone()
	await settle()
	check(p.we_badge.visible and p.we_badge.text=="1","only met characters are counted")
	await click(70,703)
	await click(388,70)
	check(p.people_rows.keys()==["RiverOrchard"],"story-only list")
	await click(365,200)
	check(p.current=="RiverOrchard" and p.friends.has("RiverOrchard"),"tap to add and open conversation")
	if p.current.is_empty():
		quit(1)
		return
	p.editor.text = "你在哪儿？"
	await click(365,765)
	check(p.friends.RiverOrchard.size()==3 and "果园" in p.friends.RiverOrchard.back().text,"message and reply")
	p.editor.text = "明天几点开门"
	await click(24,70)
	check(p.people_rows.size()==1 and p.drafts.RiverOrchard=="明天几点开门","back to inbox with draft")
	p._search_contacts("不在这里")
	check(not p.people_rows.RiverOrchard.visible,"no match")
	p._search_contacts("")
	check(p.people_rows.RiverOrchard.visible,"clear search")
	await click(102,196)
	check(p.current=="RiverOrchard" and p.editor.text=="明天几点开门","tap conversation to resume")
	await click(210,808)
	check(not p.we_badge.visible,"accepted invitation clears badge")
	await click(251,698)
	check(p.app==PIN and store.results.get_child(-1).get_child_count()==6,"budget storefront")
	if p.app!=PIN:
		quit(1)
		return
	await click(103,510,MOUSE_BUTTON_WHEEL_DOWN)
	check(p.scroll.scroll_vertical>0,"store scrolls over product tiles")
	await click(340,173)
	check(store.category=="穿搭" and store.results.get_child(-1).get_child_count()==1,"filter category")
	await click(57,176)
	store.search.text_changed.emit("气泡")
	check(store.results.get_child(-1).get_child_count()==1,"search catalogue")
	store.search.text_changed.emit("")
	await settle()
	await click(81,346)
	check(p.back_action.is_valid(),"open product")
	await click(306,758)
	check(store.pending=={0:1} and d.cash==d.STARTING_CASH,"confirm before charging")
	await click(200,765)
	check(d.cash==d.STARTING_CASH-4 and d.purchases.get("鲜橙气泡水",0)==1,"payment to backpack")
	store.pay()
	check(d.cash==d.STARTING_CASH-4 and store.orders[PIN].size()==1,"no duplicate payment")
	store.add(0)
	store._change(0,1)
	store.add(3)
	check(store.carts[PIN]=={0:2,3:1},"two SKUs and quantity")
	store.checkout(store.carts[PIN],true)
	store.pay()
	check(d.cash==d.STARTING_CASH-37 and d.purchases.get("鲜橙气泡水",0)==3 and
		d.owned_outfits.has("撞色纯棉短袖") and store.carts[PIN].is_empty(),"multi-item payment and clothing")
	store.add(5)
	await settle()
	await click(200,810)
	await click(342,702)
	check(p.app==TAO and store.orders[TAO].is_empty() and store.carts[TAO].is_empty() and
		store.carts[PIN]=={5:1},"stores keep separate carts and receipts")
	await click(256,262)
	check(p.back_action.is_valid(),"featured product opens")
	await click(310,767)
	await click(213,767)
	check(d.cash==d.STARTING_CASH-736 and d.purchases.has("云感降噪耳机"),"premium order")
	store.checkout({5:1},false)
	store.pay()
	check(not d.purchases.has("S19 智能手机") and d.cash==d.STARTING_CASH-736,"insufficient cash")
	p.go_back()
	store.pay()
	check(store.pending.is_empty() and store.orders[TAO].size()==1,"back cancels payment")
	d.dismiss()
	d.toggle_bag()
	d._switch_tab(1)
	d._equip_outfit_from_bag("撞色纯棉短袖")
	d.dismiss()
	var updated := false
	for part: MeshInstance3D in game.actor.avatar.find_children("*","MeshInstance3D",true,false):
		for slot in part.get_surface_override_material_count():
			var material := part.get_surface_override_material(slot) as ShaderMaterial
			if material and material.get_shader_parameter("avatar_shirt")==Color("#6486af"):
				updated = true
	check(updated,"purchased colour reaches the avatar")
	d.talk_to(People.PEOPLE.ClothingClerk)
	check(d.worn_outfit=="撞色纯棉短袖" and "随便看看" in d.line.text and d.friend_button.disabled,"online clothing doesn't trigger Shen")
	d._purchase_item(d.person.items[0],d._shen_after_buy)
	d._equip_outfit("简约休闲夹克")
	d.dismiss()
	d.talk_to(People.PEOPLE.ClothingClerk)
	check("是上次" in d.line.text and not d.can_add_friend("ClothingClerk"),"store purchase enables story without auto-add")
	d.choices.get_child(0).pressed.emit()
	d.dismiss()
	d.toggle_phone()
	p._open_contact("ClothingClerk")
	check(p.current=="ClothingClerk" and d.shen_wechat,"invite accepted through We")
	p.go_home()
	await settle()
	await click(158,706)
	check(p.app==Phone.App.CITY and p.tab==Phone.Section.JOBS,"85 city")
	await click(208,174)
	check(p.back_action.is_valid(),"open job")
	p.go_back()
	await settle()
	await click(200,757)
	check(p.tab==Phone.Section.RENT and not rental.active(),"rental list")
	await click(250,170)
	check(rental.pending==0,"rental detail")
	await click(212,535)
	check(game.tour!=null and not game.hud.visible,"free 3D tour via real tap")
	if game.tour!=null:
		var escape := InputEventKey.new()
		escape.physical_keycode = KEY_ESCAPE
		escape.pressed = true
		root.push_input(escape,true)
		await settle()
	check(game.tour==null and game.hud.visible and p.visible and rental.pending==0,"tour returns to listing detail")
	var purchase_button: Button
	for b: Button in p.list.find_children("*","Button",true,false):
		if b.text=="购买房屋": purchase_button=b
	if purchase_button:
		p.scroll.ensure_control_visible(purchase_button)
		await settle()
		var center := p.screen.get_global_transform_with_canvas().affine_inverse() * (purchase_button.get_global_transform_with_canvas() * (purchase_button.size*.5))
		await click(roundi(center.x),roundi(center.y))
	check(p.list.find_children("*","Button",true,false).any(
		func(b:Button) -> bool: return "还差" in b.text and b.disabled),"purchase confirmation when funds are low")
	p.go_back()
	await settle()
	d.cash = 1000
	var before := d.cash
	rental.sign_lease(0)
	rental.sign_lease(0)
	check(rental.active() and d.cash==before-600 and rental.end_day==31,"rent once, no duplicate charge")
	rental.detail(1)
	rental.sign_lease(1)
	check(d.cash==before-600 and rental.unit==0,"no overlapping rentals")
	rental.detail(0)
	rental.sign_lease(0)
	check(rental.end_day==31 and d.cash==before-600,"no credit for renewals")
	d.cash = 6000
	rental.detail(0)
	rental.sign_lease(0)
	check(rental.end_day==61 and d.cash==5400,"renew remaining term")
	game.stamina = 0
	game.stamina_exhausted = true
	game.actor.set_ride_mode(Actor.RideMode.BICYCLE)
	game.rented_shared_bike = true
	await settle()
	var hunger := game.hunger
	var slept := 1920.0-d.minutes_of_day
	rental._rest_offer()
	rental.rest()
	check(d.day==2 and d.time_text()=="08:00" and is_equal_approx(game.hunger,hunger-slept/24.0) and
		game.stamina==game._current_max_stamina() and not game.stamina_exhausted,"rest until morning")
	check(game.actor.ride_mode==Actor.RideMode.FOOT and not game.rented_shared_bike and
		game.ground_point.distance_to(rental.ROOMS[0].door)<=1,"return to Dongxiang on foot")
	for i in [1,2]:
		d.advance_minutes((rental.end_day-d.day)*1440)
		before = d.cash
		rental.rest()
		check(not rental.active() and d.cash==before and d.day==rental.end_day,"lease expires with no debit")
		rental.detail(i)
		rental.sign_lease(i)
		d.set_hour_for_test(2)
		var day := d.day
		rental._rest_offer()
		rental.rest()
		check(rental.unit==i and game.ground_point.distance_to(rental.ROOMS[i].door)<=1 and
			d.day==day and d.time_text()=="08:00" and d.cash==before-rental.ROOMS[i].price,"new home and early rest "+str(i))
	d.dismiss()
	d.toggle_bag()
	d._study_on_phone()
	check(p.app==Phone.App.CITY and p.tab==Phone.Section.STUDY,"skills tab deep link")
	d.dismiss()
	await settle()
	print("Phone checks completed with %d failure(s)." % failures)
	quit(int(failures>0))
