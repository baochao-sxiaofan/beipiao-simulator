extends SceneTree

const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const Layout = preload("res://street/street_layout.gd")
const Profiles = preload("res://street/street_interactions.gd")
const Models = preload("res://street/street_model_library.gd")
const NPC = preload("res://street/street_npc.gd")
var errors := 0
var game: Game


func _initialize() -> void:
	call_deferred("_run")


func check(value: bool, title: String) -> void:
	print("PASS " if value else "FAIL ",title)
	errors += int(not value)


func route(x: float, start: float, finish: float) -> void:
	var steps := ceili(absf(finish-start)*10)
	for i in steps+1:
		var point := Vector2(x,lerpf(start,finish,float(i)/steps))
		if not Layout.playable(point,.24) or not game._static_ground_clear(point,.24):
			check(false,"blocked at %s" % point)
			return
	check(true,"passage x=%.2f  z=%.1f to %.1f" % [x,start,finish])


func _run() -> void:
	game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	route(.44,-55,41)
	route(40.58,-3,24.38)
	# Walk along the landing, then follow the east gable out to Wenming Road.
	var clear_landing := true
	for i in 57:
		var p := Vector2(40.58+i*.1,24.38)
		clear_landing = clear_landing and Layout.playable(p,.24) and game._static_ground_clear(p,.24)
	check(clear_landing,"east bridge to bookshop side lane")
	route(46.18,24.38,39)
	check(not game._static_ground_clear(Vector2(.44+2.4,19),.21),"river stays blocked beside bridge")
	check(not game._static_ground_clear(Vector2(-1.22,29),.21),"bakery partition")
	game.ground_point = Vector2(.44,28)
	game._update_view()
	var bakery := game.wenming.get_node("WenmingShops_FloristBakery") as Node3D
	var panels: Array = game.wenming.upper_windows[bakery]
	check(not panels.is_empty() and panels.all(func(win): return not win.visible),
		"second-floor lights do not cover the player in the passage")
	game.ground_point = Layout.SPAWN
	game._update_view()
	check(panels.all(func(win): return win.visible),"upper windows restored on exit")
	var parked := 0
	var blocked := true
	for zone in game.geometry_zones:
		for space: Dictionary in zone.parking_spaces:
			parked += 1
			var local: Transform2D = space.world_to_vehicle
			if game._static_ground_clear(local.inverse().origin,.20):
				blocked = false
	check(parked>0 and blocked,"all %d parked bodies indexed" % parked)
	var hall := game.labor_market.hall_people
	var fair := game.labor_market.fair_staff
	var indoor_count := 0
	var outdoor_count := 0
	for resident: NPC in game.life.residents:
		if resident.get_parent() == hall:
			indoor_count += 1
		elif resident.get_parent() == fair:
			outdoor_count += 1
	check(indoor_count == 13 and outdoor_count == 6, "hall staff, visitors and outdoor recruiters registered")
	check(game.life.residents.size()-indoor_count-outdoor_count == 33,"scheduled workers and guard")
	var moving := true
	for npc: NPC in game.life.residents + game.life.clerks:
		npc.work(1)
		var earlier := npc.avatar._pose(npc.avatar.head_id)
		npc.look_toward(Vector2(npc.position.x+.5,npc.position.z+1),.1)
		npc.work(3.25)
		var later := npc.avatar._pose(npc.avatar.head_id)
		if not later.is_finite() or earlier.is_equal_approx(later):
			moving = false
			print("Inspect NPC ",npc.name)
	check(moving,"all resident and storefront poses vary and stay finite")
	for asset in ["drinks_case","tea_flight","lunch_tray","fruit_stall"]:
		var parts := Models.templates(asset)
		var mesh: Mesh = parts[0].mesh
		check(parts.size()==1 and mesh.get_surface_count()==1 and
			mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]!=null and
			mesh.surface_get_material(0).vertex_color_use_as_albedo,asset+" uses one vertex-coloured surface")
	var d := game.dialogue
	var p := d.phone
	var clock := d.minutes_of_day
	var buildings := game.buildings
	check_wenming()
	check_shangmao()
	d.set_hour_for_test(clock/60.)
	var sign := buildings.find_child("MixueChannelLetters",true,false) as MeshInstance3D
	var door := buildings.find_child("MixueShutter",true,false) as MultiMeshInstance3D
	check(sign!=null and sign.mesh.get_surface_count()==2 and sign.get_aabb().size.z>.06,
		"Mixue sign has independent caps and returns")
	var caps: ShaderMaterial = buildings.materials.MixueOpal
	var backing: ShaderMaterial = buildings.materials.MixueScarlet
	var menu: ShaderMaterial = buildings.materials.MixuePoster
	var tea_staff: NPC = game.clerks_by_name.MixueClerk
	for hour: float in [9.99,10.,13.,20.,22.49,22.5,23.]:
		d.set_hour_for_test(hour)
		var serving := hour >= 10 and hour < 22.5
		check(door!=null and door.visible!=serving and tea_staff.visible==serving
			and (caps.get_shader_parameter("glow")>0)==(serving and hour>=20)
			and (backing.get_shader_parameter("glow")>0)==(serving and hour>=20)
			and (menu.get_shader_parameter("glow")>0)==serving,
			"Mixue shutter, lettering, menu and clerk at %.2f"%hour)
	d.set_hour_for_test(clock/60.)
	game.ground_point = Vector2(Layout.TEA_X-.65,-5.14)
	game._update_view()
	check(game._static_ground_clear(game.ground_point,game.BODY_RADIUS) and game._nearby_talker()==tea_staff,
		"Mixue order point reachable from sidewalk")
	var w_sign := buildings.find_child("WallaceChannelLetters",true,false) as MeshInstance3D
	var w_emblem := buildings.find_child("WallaceEmblem",true,false) as MeshInstance3D
	var w_door := buildings.find_child("WallaceShutter",true,false) as MultiMeshInstance3D
	check(w_sign!=null and w_sign.mesh.get_surface_count()==2 and w_sign.get_aabb().size.z>.06
		and w_emblem!=null and w_emblem.mesh.get_surface_count()==3,
		"Wallace sign and emblem have independent acrylic faces and metallic returns")
	var w_caps: ShaderMaterial = buildings.materials.WallaceOpalAcrylic
	var w_backing: ShaderMaterial = buildings.materials.WallaceCrimsonPanel
	var w_menu: ShaderMaterial = buildings.materials.WallacePoster
	var w_staff: NPC = game.clerks_by_name.WallacePromoter
	check(caps.get_shader_parameter("diffuser_wear") in [null,0.0],"clean Mixue opal")
	for key in ["OpalAcrylic","CreamOpal","CrimsonPanel","RedAcrylic","GoldAcrylic"]:
		var surface: ShaderMaterial = buildings.materials["Wallace"+key]
		check(surface.get_shader_parameter("diffuser_wear") in [null,0.0] and
			not surface.get_shader_parameter("use_detail_texture") and
			surface.get_shader_parameter("patina_strength")==0.0,"clean Wallace "+key)
	for hour: float in [9.49,9.5,13.,20.,22.99,23.,23.5]:
		d.set_hour_for_test(hour)
		var serving := hour >= 9.5 and hour < 23.0
		check(w_door!=null and w_door.visible!=serving and w_staff.visible==serving
			and (w_caps.get_shader_parameter("glow")>0)==(serving and hour>=20)
			and (w_backing.get_shader_parameter("glow")>0)==(serving and hour>=20)
			and (w_menu.get_shader_parameter("glow")>0)==serving,
			"Wallace shutter, lettering, menu and staff at %.2f"%hour)
	d.set_hour_for_test(clock/60.)
	game.ground_point = Vector2(23.10,-4.80)
	game._update_view()
	check(game._static_ground_clear(game.ground_point,game.BODY_RADIUS) and game._nearby_talker()==w_staff,
		"Wallace promoter reachable from sidewalk")
	game.ground_point = Layout.SPAWN
	game._update_view()
	d.phone_button.pressed.emit()
	Input.action_press(&"ui_down")
	game._physics_process(1.0/60.0)
	Input.action_release(&"ui_down")
	check(p.visible and d.is_open() and game.ground_point==Layout.SPAWN and d.minutes_of_day==clock,
		"phone pauses movement and passive time")
	d.toggle_bag()
	check(not d.bag.visible and not game.hud.minimap.visible,"menu exclusion")
	check(p.app==p.App.HOME and p.friends.is_empty() and p.available_contacts().is_empty(),"new game has only launcher and no contacts")
	for key in Profiles.PEOPLE:
		check(not p.add_friend(key),"locked before story "+key)
	d.dismiss()
	d.talk_to(Profiles.PEOPLE.MixueClerk)
	check(d.friend_button.disabled and not p.add_friend("MixueClerk"),"ordering is not the introduction")
	for i in 3:
		d._purchase_item(d.person.items[0],d._yang_after_buy)
	check(not p.add_friend("MixueClerk"),"three purchases do not bypass Yang's story")
	d._yang_stage1_part1()
	d._yang_stage1_part2()
	check(not d.friend_button.disabled and p.available_contacts()==["MixueClerk"],"job story enables Yang alone")
	d.dismiss()
	d.toggle_phone()
	check(p.add_friend("MixueClerk") and p.add_friend("MixueClerk") and p.friends.size()==1,"idempotent contact")
	p.show_chat("MixueClerk")
	p.send_text("   ")
	p.send_text("有兼职吗？")
	check(p.friends.MixueClerk.size()==3 and "程序" in p.friends.MixueClerk.back().text,"chat reply")
	for i in 26:
		p.send_text("最近忙什么？")
	check(p.friends.MixueClerk.size()==p.MAX_MESSAGES and p.bubbles.size()==p.MAX_MESSAGES,"chat history bound")
	for i in 26:
		d.advance_minutes(1)
		p.send_text("今天聊点什么？")
	check(p.bubbles.size()==p.MAX_MESSAGES and p.list.get_child_count()<=1+2*p.MAX_MESSAGES,"timestamps trimmed")
	p.editor.text = "还没发完的消息"
	var last_text: String = p.friends.MixueClerk.back().text
	d.dismiss()
	d.toggle_phone()
	check(p.app==p.App.HOME,"reopen on desktop")
	p.show_chat("MixueClerk")
	check(p.editor.text=="还没发完的消息" and p.friends.MixueClerk.back().text==last_text,"resume draft and transcript")
	d.minutes_of_day = clock
	p.show_tab(1)
	var money := d.cash
	var satiety := game.hunger
	p.complete_job(4)
	check(d.cash==money and game.hunger==satiety,"skill restriction")
	p.complete_job(0)
	check(d.cash==money+48 and is_equal_approx(game.hunger,satiety-12) and d.minutes_of_day==clock+90,"job settlement")
	p.show_tab(2)
	p.answer(2,0,false)
	check(d.cash==money+48 and d.software_dev_level==0,"wrong answer no charge")
	for level in 3:
		p.answer(2,level,true)
	p.answer(2,2,true)
	check(d.software_dev_level==3 and d.cash==money+48-105,"level and stale callback guard")
	d.set_hour_for_test(23.5)
	p.complete_job(4)
	check(d.day==2 and d.time_text()=="01:30" and d.cash==money+48-105+185,"midnight with skilled job")
	game.hunger = 12
	game._sync_vitals_ui()
	var prior := d.cash
	p.complete_job(0)
	check(d.cash==prior,"hunger restriction")
	d.cash = 0
	p.answer(0,0,true)
	check(d.cooking_level==0,"tuition restriction")
	d.dismiss()
	d.set_hour_for_test(14.0)
	d.talk_to(Profiles.PEOPLE.NoodleOwner)
	check(d.friend_button.disabled and not p.add_friend("NoodleOwner"),"Chen locked until backstory")
	d.chen_visits = 3
	d._chen_backstory()
	d.friend_button.pressed.emit()
	check(p.friends.has("NoodleOwner") and d.friend_button.disabled,"face-to-face contact")
	d.dismiss()
	d.talk_to(Profiles.PEOPLE.ClothingClerk)
	check(not p.add_friend("ClothingClerk"),"Shen locked until invitation")
	d._shen_add_wechat()
	check(not p.friends.has("ClothingClerk") and d.can_add_friend("ClothingClerk"),"Shen waits for acceptance")
	d._shen_wechat_done()
	check(p.friends.has("ClothingClerk") and d.shen_wechat,"story unlock")
	d.dismiss()
	d.toggle_bag()
	for i in 5:
		d._switch_tab(i)
		await process_frame
		check(d.bag.visible and d.bag.size.x<=d.BAG_MAX_SIZE.x+1,"bag tab %d" % i)
	d._switch_tab(0)
	d._eat_item_from_bag("便携面包","food",22.0)
	check(game.hunger==34.0 and d.purchases["便携面包"]==1,"food consumption")
	d.dismiss()
	d.set_hour_for_test(3)
	d.talk_to(Profiles.PEOPLE.RiverOrchard)
	check(not d.friend_button.visible and not p.add_friend("RiverOrchard"),"closed store never unlocks contact")
	d.dismiss()
	d.qiao_story_told = true
	d.xu_overnights = 1
	for key in Profiles.PEOPLE:
		var profile: Dictionary = Profiles.PEOPLE[key]
		if profile.has("chat"):
			d.set_hour_for_test(profile.get("open_hour",12.0)+.1)
			d.talk_to(profile)
			check(not p.add_friend(key),"greeting alone is insufficient "+key)
			d._generic_reply(profile.chat)
			d.dismiss()
	d.toggle_phone()
	for key in Profiles.PEOPLE:
		p.add_friend(key)
		p.show_chat(key)
		p.send_text("你在哪儿？")
		p.send_text("推荐什么？")
		p.send_text("有工作吗？")
		p.send_text("你好")
		await process_frame
	check(p.friends.size()==Profiles.PEOPLE.size(),"%d profiles support messages" % p.friends.size())
	p.show_tab(0)
	check(p.available_contacts().is_empty() and p.people_rows.size()==Profiles.PEOPLE.size(),
		"one row per friend without duplicates")
	d.dismiss()
	d.cash = 50
	d.set_hour_for_test(17.99)
	for x: float in Layout.RIVER_STALL_X.values():
		check(game._static_ground_clear(Vector2(x,Layout.NIGHT_ROW_Z),.21),"fruit pitch clear before opening")
	d.set_hour_for_test(18)
	for key in Layout.RIVER_STALL_X:
		var pitch := Vector2(Layout.RIVER_STALL_X[key],Layout.NIGHT_ROW_Z)
		check(game.clerks_by_name[key].visible and game.market.blocks(pitch,.21),key+" open")
		game.ground_point = pitch+Vector2(0,1.54)
		game._update_view()
		game._try_talk()
		check(d.contact_key==key and d.is_open() and game._static_ground_clear(game.ground_point,.21),key+" accessible")
		var item: Array = Profiles.PEOPLE[key].items[0]
		var cash_before := d.cash
		d._purchase_item(item,d._generic_after_buy)
		check(d.purchases.has(item[0]) and d.item_prices[item[0]]==item[2] and d.cash==cash_before-item[2],key+" fruit purchase")
		d.dismiss()
	d.set_hour_for_test(22)
	check(not game.market.visible and not game.clerks_by_name.RiverCitrus.visible and not game.clerks_by_name.RiverOrchard.visible,"stalls closed")
	check(game.life.terrace_guests.size()==6 and game.life.terrace_guests.keys().all(func(n):return n.visible),
		"evening guests seated")
	for key: String in ["StarlightBarista","StarlightClerk","StarlightGrill"]:
		var clerk: NPC = game.clerks_by_name[key]
		var outward := Vector2(1,0) if key!="StarlightClerk" else Vector2(-1,0)
		game.ground_point = Vector2(clerk.position.x,clerk.position.z) + outward*1.46
		game._update_view()
		game._try_talk()
		check(d.is_open() and d.contact_key==key and game._static_ground_clear(game.ground_point,.21),
			key+" accessible")
		d.dismiss()
	d.set_hour_for_test(4)
	check(game.life.terrace_guests.keys().all(func(n):return not n.visible) and
		game.clerks_by_name.StarlightClerk.visible and not game.clerks_by_name.StarlightBarista.visible
		and not game.clerks_by_name.StarlightGrill.visible,"closing time and 24-hour shop")
	check(not d.is_open() and game.hud.minimap.visible and d.phone_button.visible,"HUD restored")
	print("Renewal checks completed with %d failure(s)." % errors)
	quit(int(errors>0))


func check_shangmao() -> void:
	var shops := game.buildings
	check(shops.shop_schedules.size()==12,"complete Shangmao row")
	for bay in Layout.WEST_BAYS + Layout.EAST_BAYS:
		if bay[3] in ["unit","tea","chicken"]:
			continue
		var sched: Dictionary = Layout.SHOP_SCHEDULES[bay[2]]
		var id: String = sched.sign_id
		var caps := shops.find_child(id+"Letters",true,false) as MeshInstance3D
		var back := shops.find_child(id+"Returns",true,false) as MeshInstance3D
		var shutter := shops.find_child(id+"Shutter",true,false) as MultiMeshInstance3D
		var centre := (float(bay[0])+float(bay[1]))*.5
		check(caps!=null and back!=null and back.get_aabb().size.z>.05 and caps.position.z>back.position.z,
			id+" raised letters")
		var step_centre := false
		for tread: Rect2 in shops.entry_treads:
			if is_equal_approx(tread.get_center().x,centre):
				step_centre = true
		check(step_centre,id+" centred threshold")
		if id=="roastery_wangji":
			# Check the builder before batching. The headless renderer does not
			# retain instance transforms for the street-wide MultiMeshes.
			var probe := Game.Frontages.new()
			probe.paint = shops.paint
			probe.materials[shops.paint.shutter] = shops.materials[shops.paint.shutter]
			probe.materials["GlazedStorefront"] = shops.materials["GlazedStorefront"]
			probe.begin_section(probe,"OpenStall")
			probe._shop(bay[0],bay[1],Layout.SHOPFRONT_LINE,Layout.REAR_WALL_LINE,bay[2],bay[3])
			check(not probe.batches.has("RetailGlazing") and not probe.batches.has("GlazedStorefront")
				and probe.batches.has("RetailSeasonedIron"),"open roastery without glass doors or window glazing")
			probe.free()
		if id in ["conv_shunxin","realty_anju","barber_ajun","parcels_cainiao"]:
			var diffuser: ShaderMaterial = caps.material_override
			var color: Color = diffuser.get_shader_parameter("tint")
			var wear: float = diffuser.get_shader_parameter("diffuser_wear")
			check(wear>0. and wear<.32 and color.s<.035 and color.v<.79 and
				shops.storefront_signs[diffuser].night<.73,
				id+" subtle opal weathering and reduced lamp output")
		else:
			check(caps.material_override.get_shader_parameter("diffuser_wear")==0.,
				id+" preserve original coloured lettering")
		for hour: float in [2.,13.,18.5,20.,sched.close]:
			game.dialogue.set_hour_for_test(hour)
			var serving: bool = fposmod(hour,24.)>=sched.open and fposmod(hour,24.)<sched.close
			var glowing: bool = serving and (hour<6. or hour>=17.5)
			var lit := true
			for key in ["Panel","Acrylic"]:
				var mat: ShaderMaterial = shops.materials[id+key]
				lit = lit and (mat.get_shader_parameter("glow")>0)==glowing
			var light: ShaderMaterial = shops.materials[id+"Led"]
			lit = lit and (light.get_shader_parameter("glow")>0)==serving
			var door: bool = shutter==null if sched.open==0 else (shutter!=null and shutter.visible!=serving)
			check(door and lit,id+" light and grille %.2f"%hour)
		if bay[3] in ["banmian","food"]:
			game.dialogue.set_hour_for_test(13.)
			var npc: NPC = game.clerks_by_name[sched.staff]
			game.ground_point = Vector2(centre,Layout.SHOPFRONT_LINE+.83)
			game._update_view()
			check(npc.position.z<=Layout.SHOPFRONT_LINE-3. and npc.visible and
				game._static_ground_clear(game.ground_point,game.BODY_RADIUS) and game._nearby_talker()==npc,
				id+" indoor cook accessible at central doors")
			var walking := game.camera.transform
			game._try_talk()
			game._step_player(.41)
			check(game.active_talker==npc and game.dialogue.is_open() and game.camera.position.y < 2.5,
				id+" opens ordering dialogue at eye level")
			game.dialogue.dismiss()
			game._step_player(.41)
			check(game.camera.transform.is_equal_approx(walking),id+" restores walking camera")

func check_wenming() -> void:
	var road := game.wenming
	var front := Layout.WENMING_SHOP_FRONT
	var book: Rect2 = road.shops.corner.floor_area
	var cafe: Rect2 = road.shops.coffee.floor_area
	check(is_equal_approx(book.size.x,cafe.size.x) and
		is_equal_approx(book.get_center().x,cafe.get_center().x+Layout.WENMING_BAY_WIDTH*2.) and
		is_equal_approx(book.end.y,cafe.end.y),"bookshop adjoining diner on the same bay grid")
	var faces := {"hotpot":"Wenming_hotpotLettering","huaiyang":"Wenming_huaiyangGold",
		"coffee":"Wenming_coffeeLettering","florist":"Wenming_floristLettering",
		"corner":"Wenming_cornerLettering","phone":"WmPhoneLogoLit",
		"diner":"DinerSignFace","bakery":"Wenming_bakeryLettering"}
	for hour: float in [13.,20.,21.5,23.,1.,3.]:
		game.dialogue.set_hour_for_test(hour)
		for id: String in faces:
			var state: Dictionary = road.shops[id]
			var serving := road.is_shop_open(id,hour)
			var mat: ShaderMaterial = road.materials[faces[id]]
			var on := serving and hour!=13.
			var lit := false
			for fixture: Light3D in state.lights:
				if fixture.visible and fixture.light_energy>.01:
					lit = true
			check(lit==serving and (mat.get_shader_parameter("glow")>.001)==on and
				mat.get_shader_parameter("diffuser_wear") in [null,0.0] and
				is_equal_approx(state.door_prog,1. if serving else 0.),"Wenming %s lights and doors %.1f"%[id,hour])
		check((road.materials.HotpotSilk.get_shader_parameter("glow")>0.)==road.is_shop_open("hotpot",hour) and
			(road.shops.diner.door_tag.text=="营\n业\n中")==road.is_shop_open("diner",hour),
			"overnight lanterns and door notice %.1f"%hour)
	game.dialogue.set_hour_for_test(13.)
	for id: String in ["bakery","florist","coffee","corner","huaiyang","phone","hotpot"]:
		var state: Dictionary = road.shops[id]
		check(state.door_pivots.size()==(4 if id=="phone" else 2),id+" paired doors")
		var door: Vector3 = state.door_pos
		if id not in ["hotpot","phone"]:
			check(is_equal_approx(door.x,state.floor_area.get_center().x),id+" centred door")
		game.ground_point=Vector2(door.x,front+.91)
		game._update_view()
		if id=="phone":
			for x: float in [Layout.WENMING_PHONE_DOOR_X.x,Layout.WENMING_PHONE_DOOR_X.y]:
				game.ground_point.x=x
				check(game._nearby_door_profile().get("shop_id","")==id,"shared phone counter %.2f"%x)
		elif id!="corner":
			check(game._nearby_talker()==game.clerks_by_name[state.staff_name],id+" reachable interaction")
		check(not game._static_ground_clear(Vector2(door.x,front-.02),game.BODY_RADIUS)
			and not game._static_ground_clear(state.floor_area.get_center(),game.BODY_RADIUS),id+" window display only")
	check(game.life.hotpot_diners.size()==48 and Layout.HOTPOT_TABLES.size()==12,"8 booths and 4 round tables")
	for i in game.life.hotpot_diners.size():
		var seat := Layout.hotpot_seat(i/4,i%4)
		var diner := game.life.hotpot_diners[i]
		check(diner.position.is_equal_approx(seat.origin) and diner.basis.z.normalized().dot(seat.basis.z)>.99,
			"diner aligned to seat %d"%i)
	game.ground_point=Layout.SPAWN
	game._update_view()
