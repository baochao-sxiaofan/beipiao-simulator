extends SceneTree
## Usage: godot --path . --script tests/street_renewal_capture.gd -- /tmp/output
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const People = preload("res://street/street_interactions.gd")
var game: Game
var output: String

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1360, 850)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	output = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	if "--orders" in OS.get_cmdline_user_args():
		game.dialogue.set_hour_for_test(13.)
		for key in ["NoodleOwner","DumplingOwner","RiceBowlOwner"]:
			var door: Vector3 = People.PEOPLE[key].door_point
			game.ground_point = Vector2(door.x,door.z+.87)
			game._update_view()
			game._try_talk()
			for i in 28:
				game._step_player(1./60)
			await snap(key+"-order")
			game.dialogue.dismiss()
			for i in 28:
				game._step_player(1./60)
		quit()
		return
	if "--wenming" in OS.get_cmdline_user_args():
		await wenming_screens()
		quit()
		return
	if "--shangmao" in OS.get_cmdline_user_args():
		await shangmao_screens()
		quit()
		return
	if "--mixue" in OS.get_cmdline_user_args():
		await mixue_screens()
		quit()
		return
	if "--wallace" in OS.get_cmdline_user_args():
		await wallace_screens()
		quit()
		return
	if "--housing" in OS.get_cmdline_user_args():
		await housing_screens()
		quit()
		return
	if "--phone" in OS.get_cmdline_user_args():
		await phone_screens()
		quit()
		return
	var default_fov := game.camera.fov
	for i in 10:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	await snap("spawn")
	game.ground_point = Vector2(.44,28.0)
	game._update_view()
	await snap("passage")
	game.ground_point = Vector2(.44,30.8)
	game._update_view()
	await snap("exit")
	game.ground_point = Vector2(.44,18.9)
	game._update_view()
	await snap("crossing")
	game.hud.hide()
	game.actor.hide()
	game.ground_point = Vector2(-14,4)
	game._update_view()
	for car in game.life.cars:
		car.body.hide()
	for i in [4,3,1,0,2]:
		var body := game.life.cars[i].body
		var original := body.transform
		body.show()
		body.position = Vector3(-14,.015,4)
		body.rotation.y = 0
		var focus := body.position + Vector3.UP * .77
		for side in [1,-1]:
			game.camera.look_at_from_position(focus + Vector3(4.7 * side,1.53,4.45),focus,Vector3.UP)
			game.camera.fov = 32
			await snap("car%d_%d" % [i,side])
		if i==3:
			game.camera.look_at_from_position(focus + Vector3(4.2,.67,5.3),focus,Vector3.UP)
			game.camera.fov = 30
			await snap("sport")
		body.transform = original
		body.hide()
	game.actor.show()
	game.actor.rotation.y = 0
	for i in [1,2]:
		game.actor.set_ride_mode(i)
		for tick in 22:
			game.actor.animate(Vector2(0,.14),8.4,1.0/60)
		var focus := game.actor.position + Vector3.UP * .93
		game.camera.look_at_from_position(focus + Vector3(3,.47,1.54),focus,Vector3.UP)
		game.camera.fov = 39
		await snap("ride%d" % i)
	game.actor.set_ride_mode(0)
	game.actor.hide()
	game.camera.look_at_from_position(Vector3(-10.8,2.6,1.5),Vector3(-12,1.85,-6),Vector3.UP)
	game.camera.fov = 57
	await snap("shop")
	game.camera.look_at_from_position(Vector3(-12.78,1.83,-5.95),Vector3(-10,1.22,-9.15),Vector3.UP)
	await snap("inside")
	game.camera.look_at_from_position(Vector3(Game.Layout.TEA_X-.64,1.97,-1.5),Vector3(Game.Layout.TEA_X-.51,1.54,-6.2),Vector3.UP)
	await snap("tea")
	game.camera.look_at_from_position(Vector3(-1.5,6.14,9.24),Vector3(-17,1.38,-4.45),Vector3.UP)
	for car in game.life.cars:
		car.body.show()
	await snap("street")
	game.ground_point = Vector2(-18,12)
	game._update_view()
	game.camera.look_at_from_position(Vector3(-17,5.7,5),Vector3(-19,1,14),Vector3.UP)
	await snap("river")
	game.ground_point = Vector2(-6,12.0)
	game._update_view()
	for i in 6:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	game.camera.look_at_from_position(Vector3(-8.1,2.04,11.7),Vector3(-6,1.42,14.62),Vector3.UP)
	await snap("market")
	game.camera.look_at_from_position(Vector3(10.84,2.35,11.3),Vector3(12.5,1.12,14.5),Vector3.UP)
	await snap("lunch")
	game.ground_point = Vector2(.52,36.0)
	game._update_view()
	game.camera.look_at_from_position(Vector3(.4,3.2,39),Vector3(.22,2.1,31.8),Vector3.UP)
	game.camera.fov = 54
	await snap("arcade")
	game.ground_point = Vector2(.52,13.0)
	game._update_view()
	game.camera.look_at_from_position(Vector3(5,4.1,10.0),Vector3(.39,1.2,20),Vector3.UP)
	await snap("bridge")
	game.ground_point = Vector2(.52,-34.0)
	game._update_view()
	game.camera.look_at_from_position(Vector3(-.7,3.08,-28.6),Vector3(.22,1.03,-38.1),Vector3.UP)
	await snap("north")
	game.ground_point = Vector2(11,81.0)
	game.dialogue.set_hour_for_test(21.5)
	game._update_view()
	game.camera.look_at_from_position(Vector3(11.7,3.15,86),Vector3(10.8,2.4,66),Vector3.UP)
	game.camera.fov = 68
	for i in 6:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	await snap("night")
	game.camera.look_at_from_position(Vector3(8.9,1.92,74.1),Vector3(5.26,1.45,77.25),Vector3.UP)
	game.camera.fov = 44
	for i in 40:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	await snap("terrace")
	game.dialogue.set_hour_for_test(14)
	game.camera.fov = default_fov
	game.actor.show()
	game.hud.show()
	game.ground_point = Vector2(Game.Layout.TEA_X-.6,-4.9)
	game._update_view()
	for i in 8:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	await phone_screens()
	quit()


func phone_screens() -> void:
	var d := game.dialogue
	d.talk_to(People.PEOPLE.MixueClerk)
	await snap("dialogue")
	d.dismiss()
	d.toggle_bag()
	await snap("bag")
	d.dismiss()
	d.toggle_phone()
	await snap("phone")
	var phone := d.phone
	phone.open_app(phone.App.WE)
	await snap("empty")
	d.dismiss()
	d.talk_to(People.PEOPLE.MixueClerk)
	for i in 3:
		d._purchase_item(People.PEOPLE.MixueClerk.items[0],d._yang_after_buy)
	d._yang_stage1_part1()
	d._yang_stage1_part2()
	d.dismiss()
	for profile in [People.PEOPLE.RealtyAgent, People.PEOPLE.RiverOrchard, People.PEOPLE.DumplingOwner]:
		d.talk_to(profile)
		d._generic_reply(profile.chat)
		d.dismiss()
	d.toggle_phone()
	phone.show_tab(phone.Section.NEW)
	await snap("new")
	for key in ["RealtyAgent","RiverOrchard","DumplingOwner"]:
		phone.add_friend(key)
	phone._open_contact("MixueClerk")
	phone.send_text("最近有兼职吗？")
	phone.send_text("你在哪儿？")
	await snap("chat")
	phone.go_back()
	await snap("we")
	phone.open_app(phone.App.CITY)
	await snap("jobs")
	phone.show_tab(phone.Section.STUDY)
	await snap("study")
	phone.show_tab(phone.Section.RENT)
	await snap("rent")
	phone.rental.detail(1)
	await snap("room")
	phone.open_app(phone.App.PIN)
	await snap("pin")
	phone.store.detail(0)
	await snap("product")
	phone.store.add(0)
	phone.store.add(2)
	await snap("basket")
	phone.store.checkout(phone.store.carts[phone.App.PIN],true)
	await snap("checkout")
	phone.store.pay()
	await snap("receipt")
	phone.open_app(phone.App.TAO)
	await snap("tao")


func snap(title: String) -> void:
	# A SceneTree script can still be launched with the dummy renderer when
	# --headless is present. Wait for a real rendered frame and fail clearly
	# instead of calling save_png on a null viewport texture.
	await RenderingServer.frame_post_draw
	var viewport_texture := root.get_texture()
	if viewport_texture == null:
		push_error("Screenshot '%s' needs a graphical renderer. Run without --headless and use --display-driver macos --rendering-driver opengl3." % title)
		return
	var capture := viewport_texture.get_image()
	if capture == null or capture.is_empty():
		push_error("Screenshot '%s' produced an empty viewport image." % title)
		return
	var error := capture.save_png(output.path_join(title + ".png"))
	if "--phone" in OS.get_cmdline_user_args() and game.dialogue.phone.visible:
		var p := game.dialogue.phone
		var bounds := root.get_final_transform()*p.get_global_transform_with_canvas()
		var rect := Rect2i(Rect2(bounds.origin-Vector2(12,10),p.size*bounds.get_scale()+Vector2(24,20)))
		capture.get_region(rect).save_png(output.path_join(title + "-detail.png"))
		print(p.name, " ",bounds," ", p.content.size," ",p.list.size)
	print(title," ",error_string(error))

func housing_screens() -> void:
	await snap("spawn")
	game.hud.hide()
	game.actor.hide()
	game.camera.look_at_from_position(Vector3(-1.5,6.14,9.24),Vector3(-17,1.38,-4.45),Vector3.UP)
	await snap("street")
	game.dialogue.set_hour_for_test(17.5)
	game.camera.look_at_from_position(Vector3(-1.5,6.14,9.24),Vector3(-17,1.38,-4.45),Vector3.UP)
	await snap("evening")
	game.dialogue.set_hour_for_test(14.)
	game.ground_point = Vector2(.52,-34.)
	game._update_view()
	game.camera.look_at_from_position(Vector3(-.7,3.08,-28.6),Vector3(.22,1.03,-38.1),Vector3.UP)
	game.camera.fov = 54
	await snap("north")
	game.ground_point = Vector2(11,81)
	game.dialogue.set_hour_for_test(21.5)
	game._update_view()
	game.camera.look_at_from_position(Vector3(11.7,3.15,86),Vector3(10.8,2.4,66),Vector3.UP)
	game.camera.fov = 68
	await snap("night")
	game.hud.show()
	game.actor.show()
	game.ground_point = game.Layout.SPAWN
	game.camera.fov = 63
	game._update_view()
	var d := game.dialogue
	var p := d.phone
	d.set_hour_for_test(14)
	d.toggle_phone()
	p.show_tab(p.Section.RENT)
	await snap("rent")
	p.rental.detail(4)
	await snap("room")
	d.set_hour_for_test(21.5)
	p.rental.detail(0)
	p.rental.sign_lease(0)
	await snap("lease")
	p.rental.visit(0)
	await snap("sleep")
	game.tour._leave(false)
	d.set_hour_for_test(14)
	p.rental.detail(5)
	p.rental.buy_offer(5)
	await snap("purchase")
	p.rental.detail(5)
	p.rental.visit(5)
	await snap("tour")
	game.tour._leave(false)
	d.dismiss()

func mixue_screens() -> void:
	game.ground_point = Vector2(Game.Layout.TEA_X-.65,-5.14)
	for i in 10:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	game.hud.hide()
	game.actor.hide()
	for car in game.life.cars:
		car.body.hide()
	for hour in [13.0,20.5,23.0]:
		game.dialogue.set_hour_for_test(hour)
		game._update_view()
		var suffix := "day" if hour == 13 else ("night" if hour < 22 else "closed")
		var focus := Vector3(Game.Layout.TEA_X,1.93,-5.98)
		game.camera.fov = 40
		game.camera.look_at_from_position(Vector3(Game.Layout.TEA_X-.05,1.8,.85),focus,Vector3.UP)
		await snap("front-"+suffix)
		if hour > 22:
			break
		game.camera.fov = 51
		game.camera.look_at_from_position(Vector3(Game.Layout.TEA_X+3.46,2.09,-1.26),focus+Vector3(.48,0,0),Vector3.UP)
		await snap("angle-"+suffix)
		game.camera.fov = 41
		game.camera.look_at_from_position(Vector3(Game.Layout.TEA_X-.96,1.65,-2.67),Vector3(Game.Layout.TEA_X-.38,1.38,-7.14),Vector3.UP)
		await snap("counter-"+suffix)
		game.camera.fov = 63
		game.actor.show()
		game._update_view()
		await snap("play-"+suffix)
		game.actor.hide()


func wallace_screens() -> void:
	game.ground_point = Vector2(22.55,-4.95)
	for i in 10:
		game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
	game.hud.hide()
	game.actor.hide()
	for car in game.life.cars:
		car.body.hide()
	for hour in [13.0,20.5,23.5]:
		game.dialogue.set_hour_for_test(hour)
		game._update_view()
		var suffix := "day" if hour == 13 else ("night" if hour < 23 else "closed")
		var focus := Vector3(22.55,1.93,-5.98)
		game.camera.fov = 40
		game.camera.look_at_from_position(Vector3(22.55,1.8,0.85),focus,Vector3.UP)
		await snap("front-"+suffix)
		if hour >= 23:
			break
		game.camera.fov = 50
		game.camera.look_at_from_position(Vector3(26.15,2.09,-1.26),focus+Vector3(-0.35,0,0),Vector3.UP)
		await snap("angle-"+suffix)
		game.camera.fov = 34
		game.camera.look_at_from_position(Vector3(21.40,2.85,-1.55),Vector3(22.55,3.05,-5.82),Vector3.UP)
		await snap("sign-"+suffix)
		game.camera.fov = 44
		game.camera.look_at_from_position(Vector3(22.55,1.62,-2.40),Vector3(22.55,1.42,-8.20),Vector3.UP)
		await snap("counter-"+suffix)
		game.camera.fov = 63
		game.actor.show()
		game._update_view()
		await snap("play-"+suffix)
		game.actor.hide()

func shangmao_screens() -> void:
	game.hud.hide()
	game.actor.hide()
	for car in game.life.cars:
		car.body.hide()
	var layout = game.Layout
	for hour in [13.0, 20.0, 2.0]:
		var suffix := "-day" if hour == 13 else ("-night" if hour == 20 else "-late")
		var sheet := Image.create_empty(1440, 1200, false, Image.FORMAT_RGB8)
		var idx := 0
		game.dialogue.set_hour_for_test(hour)
		for bay in layout.WEST_BAYS + layout.EAST_BAYS:
			if bay[3] == "unit":
				continue
			var id: String = layout.SHOP_SCHEDULES[bay[2]].sign_id
			var x: float = (bay[0]+bay[1])*.5
			game.ground_point = Vector2(x,-4.96)
			game._update_view()
			for i in 4:
				game.life.step(1.0/60,game.ground_point,game.BODY_RADIUS,game.camera)
			var aim := Vector3(x,1.91,layout.SHOPFRONT_LINE)
			var distance := maxf(5.5,(bay[1]-bay[0])*.96)
			var factor := .66 if id == "realty_anju" else (.54 if id == "conv_shunxin" else (.75 if id == "barber_ajun" else 1.))
			game.camera.fov = rad_to_deg(2*atan(tan(deg_to_rad(20.5))/factor))
			game.camera.look_at_from_position(aim + Vector3(.19,-.14,distance*factor),aim,Vector3.UP)
			await snap(id+suffix)
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(480,300,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(shot,Rect2i(0,0,480,300),Vector2i(idx%3 *480,idx/3 *300))
			idx += 1
			if hour == 13 and "--details" in OS.get_cmdline_user_args():
				game.camera.fov = 62
				game.camera.look_at_from_position(aim+Vector3(-.55,-.26,1.82),aim+Vector3(.23,-.57,-1.1),Vector3.UP)
				await snap(id+"-detail")
			if hour != 2 and "--details" in OS.get_cmdline_user_args() and bay[3] in ["food","banmian","clothes","realty","roastery"]:
				game.actor.show()
				game.camera.fov = 63
				game.ground_point = Vector2(x,-3.73)
				game._update_view()
				await snap(id+"-play"+suffix)
				game.actor.hide()
		sheet.save_png(output.path_join("row"+suffix+".png"))

func wenming_screens() -> void:
	game.hud.hide()
	game.actor.hide()
	for car in game.life.cars:
		car.body.hide()
	# Store, facade centre, width, inside camera x, interior focus x.
	var stores := [
		["hotpot",-23.6,21.,-26.1,-21.],["florist",-10.6,5.5,-10.6,-10.5],
		["bakery",-4.6,7.,-4.6,-4.],["huaiyang",10.2,16.,10.35,13.3],
		["phone",23.2,10.9,20.8,23.9],["coffee",31.,5.5,31.,31.65],
		["diner",36.2,5.5,36.45,36.2],["corner",41.4,5.5,41.4,41.7],
		["bridge",39.8,14.,0.,0.]]
	for hour: float in [13.,20.,3.]:
		var suffix := "-day" if hour==13 else ("-night" if hour==20 else "-late")
		game.dialogue.set_hour_for_test(hour)
		var sheet := Image.create_empty(1440,900,false,Image.FORMAT_RGB8)
		var idx := 0
		for storefront in stores:
			var id: String = storefront[0]
			var x: float = storefront[1]
			var w: float = storefront[2]
			game.ground_point = Vector2(x,34.51)
			game._update_view()
			for i in 4:
				game.life.step(1./60.,game.ground_point,game.BODY_RADIUS,game.camera)
			var aim := Vector3(x,minf(3.56,1.14+w*.177),32.95)
			if id=="bridge": aim.y=3.45
			if id=="hotpot": aim.y=4.23
			var distance := minf(6.43,w*1.06)
			game.camera.fov = rad_to_deg(2*atan(w*.344/distance))
			game.camera.look_at_from_position(Vector3(x+.12,aim.y*.86,distance+32.95),aim,Vector3.UP)
			await snap(id+suffix)
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(480,300,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(shot,Rect2i(0,0,480,300),Vector2i(idx%3*480,idx/3*300))
			idx+=1
			if hour!=3 and id!="bridge" and "--details" in OS.get_cmdline_user_args():
				game.camera.fov=69
				game.camera.look_at_from_position(Vector3(storefront[3],1.72,32.49),Vector3(storefront[4],1.35,28.95),Vector3.UP)
				await snap(id+"-inside"+suffix)
				if id=="hotpot":
					game.camera.fov=73
					game.camera.look_at_from_position(Vector3(-27.89,2.42,32.53),Vector3(-30.93,1.08,29.64),Vector3.UP)
					await snap("hotpot-booth"+suffix)
					game.camera.look_at_from_position(Vector3(-25.52,2.88,32.53),Vector3(-21.97,1.08,29.85),Vector3.UP)
					await snap("hotpot-round"+suffix)
					for diner in game.life.hotpot_diners: diner.hide()
					game.camera.look_at_from_position(Vector3(-27.99,2.31,32.53),Vector3(-30.32,1.09,30.47),Vector3.UP)
					await snap("hotpot-seat"+suffix)
					game.camera.look_at_from_position(Vector3(-25.98,2.09,32.49),Vector3(-21.46,1.22,30.27),Vector3.UP)
					await snap("hotpot-hall"+suffix)
					game.life.update_hotpot_diners(true,hour,game.dialogue.day,true)
				if id in ["huaiyang","hotpot"]:
					var u := 10.2 if id=="huaiyang" else -26.2
					game.camera.fov=53
					game.camera.look_at_from_position(Vector3(u-.99,1.902,39.11),Vector3(u,2.382,32.93),Vector3.UP)
					await snap(id+"-gate"+suffix)
				game.actor.show()
				game.camera.fov=63
				game.ground_point=Vector2(-26.2 if id=="hotpot" else x,35.39)
				game._update_view()
				await snap(id+"-play"+suffix)
				game.actor.hide()
		sheet.save_png(output.path_join("row"+suffix+".png"))
