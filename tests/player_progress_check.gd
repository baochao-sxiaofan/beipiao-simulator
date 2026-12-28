extends SceneTree
const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok: failures += 1

func click_button(button: Button) -> void:
	var point := button.get_global_transform_with_canvas() * (button.size*0.5)
	var mouse := InputEventMouseMotion.new()
	mouse.position = point
	root.push_input(mouse,true)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
	await process_frame

func run() -> void:
	var game: Game = Map.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	var d := game.dialogue
	var p := d.progress
	var bar := d.shortcuts
	check(bar.position.x>d.size.x/2 and bar.position.y>d.wallet.position.y,"upper right shortcuts")
	for score in [70,69,40,39]:
		check(d.Icons.tier(score)==(0 if score==70 else (2 if score==39 else 1)),"status tier "+str(score))
	for kind in ["饥饿值","情绪","健康","整洁"]:
		for stage in 3:
			check(d.Icons.icon(kind,stage).get_width()>0,kind+str(stage))
	await click_button(bar.get_child(0))
	await process_frame
	check(d.bag.visible and d.bag_tab==5 and not bar.visible,"status")
	for i in range(5,9):
		d._switch_tab(i)
		for frame in 4: await process_frame
		print("panel ",i," ",d.bag.size," body ",d.bag_body.size)
		check(d.bag_body.size.x<=d.bag_scroll.size.x,"panel fits")
	d._switch_tab(7)
	var cash := d.cash
	var start := d.minutes_of_day
	d.bag_body.get_child(3).pressed.emit()
	check(d.cash==cash and d.minutes_of_day==start+60 and p.strength>0,"outdoor")
	var gain := p.strength
	p.train(d,true)
	check(p.strength>2*gain and d.cash==cash-40 and d.minutes_of_day==start+150,"gym")
	d.dismiss()
	await click_button(bar.get_child(1))
	check(d.bag.visible and d.bag_tab==0,"bag")
	d.buy_item(["测试衬衣","",0,"outfit",{"shirt":"#123456","pants":"#456789"}],1)
	d._switch_tab(1)
	for frame in 4: await process_frame
	var grid := d.bag_body.get_child(3)
	await click_button(grid.get_child(1))
	check(d.worn_outfit=="测试衬衣" and d.preview.model.wardrobe.jacket.get_shader_parameter("tint")==Color("#123456"),"grid changes fitting model")
	p.dirty[d.worn_outfit]=2
	check(p.dirty[d.worn_outfit]==2 and p.cleanliness(d)==100,"clothes wear and personal hygiene tracked separately")
	d._wash(d.worn_outfit)
	check(p.dirty[d.worn_outfit]==0 and p.cleanliness(d)==100,"washing restores clothing")
	d._select_item("")
	d._switch_tab(0)
	d.buy_item(["手表","",15,"digital"],1)
	d._toggle_gear("手表")
	check(p.gear=="手表","equipment")
	d.dismiss()
	await click_button(bar.get_child(2))
	check(game.hud.minimap.expanded,"map")
	await click_button(bar.get_child(3))
	check(not d.transitioning,"map blocks accidental rest")
	game.hud.minimap.set_expanded(false)
	d.toggle_phone()
	d.phone.complete_job(0)
	check(p.minutes==90 and p.experience()>0 and p.strength>gain*2 and p.earnings==48,"shift")
	p.major=1
	d.phone._phone_study()
	check(p.study>0,"phone study")
	for i in 15: p.learn(d,true)
	p.graduate(d)
	check(p.degree==0 and p.study==100,"tuition gate")
	d.cash=3000
	p.graduate(d)
	check(p.degree==1 and p.abilities==["物流调度"] and p.study==0 and p.offers.size()==1,"graduation")
	check(d.phone.qualified(d.phone.JOBS[3]),"professional qualification")
	d.phone.complete_job(d.phone.JOBS.size())
	check(d.cash==360 and p.shifts==2,"campus job")
	d.dismiss()
	p.degree=4
	d.cash=10
	var day := d.day
	await click_button(bar.get_child(3))
	await click_button(bar.get_child(3))
	await create_timer(3.6).timeout
	check(not d.transitioning and d.day==day+1 and d.time_text()=="09:30","rest once")
	check(p.debt==579 and d.cash==0 and d.worn_outfit!="" and p.mood<70,"night purchase and penalties")
	d._wash(d.worn_outfit)
	d.advance_to_next_morning()
	check(p.debt==579,"clean outfit")
	d.cash = 600
	d.buy_item(["新大衣","",590,"outfit",{"shirt":"#333333","pants":"#544421"}],1)
	d.advance_to_next_morning()
	check(p.debt==579 and d.worn_outfit=="新大衣" and d.cash==10,"wear today's purchase without duplicate debit")
	var garments: Array = d.People.PEOPLE.ClothingClerk.items.duplicate()
	for stock in d.Phone.Store.STOCK.values():
		for product in stock:
			if product[3]=="outfit": garments.append(product)
	d.cash=0
	for product in garments: d.cash += product[2]
	d.toggle_bag()
	d._switch_tab(1)
	var cuts := {}
	var finishes := {}
	var icons := {}
	for product in garments:
		var slot: String = product[4].slot
		check(d.buy_item(product,1),"buy "+product[0])
		d._show_clothing(slot)
		var previous := {}
		for key in d.worn:
			var piece: MeshInstance3D = game.actor.clothing.parts[key]
			previous[key] = [piece.mesh,piece.get_active_material(0)]
		d._select_item(product[0])
		for key in d.worn:
			var piece: MeshInstance3D = game.actor.clothing.parts[key]
			var preview: MeshInstance3D = d.preview.model.clothing.parts[key]
			var matching_material := piece.get_active_material(0)==preview.get_active_material(0)
			if key=="裤子" and d.worn[key]=="旧长裤":
				# Original woven clothing uses a distinct duplicate of each actor's shader material.
				var a := piece.get_active_material(0) as ShaderMaterial
				var b := preview.get_active_material(0) as ShaderMaterial
				matching_material = a.shader==b.shader and a.get_shader_parameter("garment_weave") and b.get_shader_parameter("garment_weave") and a.get_shader_parameter("avatar_trousers")==b.get_shader_parameter("avatar_trousers")
			check(piece.mesh==preview.mesh and matching_material and piece.skin==game.actor.avatar.find_child("H_DDS_HighRes",true,false).skin,"matching "+key)
			if key==slot:
				var spec: Dictionary = product[4]
				var style: String = spec.style
				var finish := [style,spec.color,spec.get("pattern","")]
				var icon := d.outfit_icons.icon_for(slot,spec)
				if cuts.has(style):
					check(piece.mesh==cuts[style],"reuse pattern "+product[0])
				else:
					check(not cuts.values().has(piece.mesh),"unique cut "+product[0])
					cuts[style] = piece.mesh
				if not finishes.has(finish):
					check(not finishes.values().has(piece.get_active_material(0)) and not icons.values().has(icon),"variant "+product[0])
					finishes[finish] = piece.get_active_material(0)
					icons[finish] = icon
				if slot=="上衣":
					var tags := {}
					var shell := piece.mesh.surface_get_arrays(1)
					var colors: PackedColorArray = shell[Mesh.ARRAY_COLOR]
					var points: PackedVector3Array = shell[Mesh.ARRAY_VERTEX]
					var ends := Vector2.ZERO
					for i in colors.size():
						tags[colors[i].b8] = true
						if colors[i].b8==4:
							ends.x = maxf(ends.x,points[i].x)
							ends.y = maxf(ends.y,-points[i].x)
					var expected := Vector2(.364,.364)
					if style not in ["tee","polo"]:
						expected.x = piece.skin.get_bind_pose(19).affine_inverse().origin.x
						expected.y = -piece.skin.get_bind_pose(57).affine_inverse().origin.x
					check(ends.distance_to(expected)<.001,"left and right sleeve length "+product[0])
					check(tags.has(1) and tags.has(2) and tags.has(3) and tags.has(4),"shell lining binding sleeves "+product[0])
			else:
				check([piece.mesh,piece.get_active_material(0)]==previous[key],"preserved "+key)
	for slot in d.Clothing.SLOTS:
		d._show_clothing(slot)
		d._select_item(d.Clothing.DEFAULTS[d.Clothing.SLOTS.find(slot)])
	check(d.outfit_specs().is_empty(),"restore all originals")
	root.remove_child(game)
	game.free()
	quit(int(failures>0))
