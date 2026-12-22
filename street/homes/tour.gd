extends CanvasLayer
## A separate World3D keeps house lights, camera and geometry out of the street.
const Apartment = preload("apartment.gd")
const Actor = preload("res://street/street_actor.gd")
const Typeface = preload("res://scripts/typeface.gd")
const Depth = preload("res://street/depth_ink.gdshader")
const Grade = preload("res://street/street_finish.gdshader")
signal finished(sleep:bool)

var world: SubViewport
var camera: Camera3D
var plan: Apartment
var visitor: Actor
var title: Label
var caption: Label
var hint: Label
var controls: Control
var sleep_button: Button
var zoom_button: Button
var overview := false
var plan_button: Button
var tags: Dictionary = {}
var floor_buttons: Array[Button] = []
var unit: int
var resident: bool
var daytime: bool
var zoom := false
var confirming := false
var cursor: Vector2
var close_up := Vector3(.21,.87,1.0).normalized()

func open(index:int,room_name:String,status:String,can_rest:bool,day:bool,outfit:Dictionary) -> void:
	layer = 10
	unit = index
	resident = can_rest
	daytime = day
	var viewport_panel := SubViewportContainer.new()
	add_child(viewport_panel)
	viewport_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_panel.stretch = true
	world = SubViewport.new()
	world.own_world_3d = true
	world.msaa_3d = Viewport.MSAA_4X
	viewport_panel.add_child(world)
	world.size_changed.connect(_reframe)
	camera = Camera3D.new()
	camera.fov = 28
	camera.near = .18
	camera.far = 70
	world.add_child(camera)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#292e34")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d0dce6") if day else Color("#c7b6ac")
	env.ambient_light_energy = .39 if day else .32
	camera.environment = env
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-34,0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 42
	sun.shadow_opacity = .73
	sun.light_color = Color("#ffe8cd") if day else Color("#ffce90")
	sun.light_energy = .52 if day else .49
	world.add_child(sun)
	var screen := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	screen.mesh = quad
	screen.extra_cull_margin = 100.
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := ShaderMaterial.new()
	shader.shader = Depth
	shader.set_shader_parameter("reach_scale",2.0)
	screen.material_override = shader
	camera.add_child(screen)
	var grade := ColorRect.new()
	add_child(grade)
	grade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var finish := ShaderMaterial.new()
	finish.shader = Grade
	grade.material = finish
	visitor = Actor.new()
	world.add_child(visitor)
	if not outfit.is_empty():
		visitor.set_outfit_colors(Color(outfit.shirt),Color(outfit.pants))
	controls = Control.new()
	add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var top := _bar(false)
	var heading := VBoxContainer.new()
	_plate(top).add_child(heading)
	_spacer(top)
	title = _label(heading,room_name,22,"#fff4df")
	caption = _label(heading,status,15,"#e4bd85")
	if index==5:
		for i in 3:
			floor_buttons.append(_button(top,"%d 层"%(i+1),select_floor.bind(i)))
	plan_button = _button(top,"户型   F",toggle_plan)
	zoom_button = _button(top,"近看   Q",toggle_view)
	_button(top,"返回房源   Esc",_leave.bind(false))
	var bottom := _bar(true)
	hint = _label(_plate(bottom),"",17,"#f0e7d8")
	_spacer(bottom)
	sleep_button = _button(bottom,"回家休息",offer_sleep)
	sleep_button.visible = resident
	select_floor(0)

func _plate(parent:Control) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#212a30da")
	style.set_corner_radius_all(9)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel",style)
	parent.add_child(panel)
	return panel

func _spacer(parent:Control) -> void:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)

func _bar(bottom:bool) -> HBoxContainer:
	var bar := HBoxContainer.new()
	controls.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
	bar.offset_left = 36
	bar.offset_right = -36
	bar.offset_top = -83 if bottom else 24
	bar.offset_bottom = -24 if bottom else 83
	bar.add_theme_constant_override("separation",12)
	return bar

func _label(parent:Control,value:String,sz:int,color:String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_override("font",Typeface.at_weight(560))
	label.add_theme_font_size_override("font_size",sz)
	label.add_theme_color_override("font_color",Color(color))
	label.add_theme_color_override("font_shadow_color",Color("#a0101518"))
	label.add_theme_constant_override("shadow_offset_y",2)
	parent.add_child(label)
	return label

func _button(parent:Control,value:String,action:Callable) -> Button:
	var b := Button.new()
	b.text = value
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_override("font",Typeface.at_weight(580))
	b.add_theme_font_size_override("font_size",17)
	for id in ["normal","hover","pressed","disabled"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(9)
		style.bg_color = Color("#e1ba84") if id=="disabled" else (Color("#394246") if id=="normal" else Color("#596465"))
		style.content_margin_left = 18
		style.content_margin_right = 18
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		b.add_theme_stylebox_override(id,style)
	b.add_theme_color_override("font_disabled_color",Color("#272b2c"))
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func select_floor(i:int) -> void:
	if i<0 or i>(2 if unit==5 else 0) or (plan!=null and plan.level==i): return
	var first := plan==null
	if not first:
		plan.free()
	for tag in tags:
		tag.queue_free()
	tags.clear()
	plan = Apartment.new()
	world.add_child(plan)
	plan.build(unit,i,daytime)
	for key:String in plan.labels:
		var badge := _plate(controls)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_label(badge,key,16,"#fff3d2")
		tags[badge] = plan.labels[key]
	for j in floor_buttons.size():
		floor_buttons[j].disabled = i==j
	cursor = plan.entry if first else plan.stairs
	visitor.rotation.y = PI
	visitor.reset_pose()
	confirming = false
	_update_hint()
	_reframe()

func _reframe() -> void:
	if plan==null: return
	visitor.position = Vector3(cursor.x,.043,cursor.y)
	var dim := plan.bounds.size
	var center := plan.bounds.get_center()
	var focus := Vector3(center.x,.91,center.y)
	var aspect := float(world.size.x)/maxi(1,world.size.y)
	var diameter := maxf(dim.y*.66+dim.x*.138+2.12,(dim.x+dim.y*.21+.84)/aspect)
	var distance := 1.31*diameter/(2.*tan(deg_to_rad(camera.fov*.5)))
	for badge in tags: badge.visible = overview
	if overview:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = maxf(dim.y+.55,(dim.x+.55)/aspect)*1.27
		camera.look_at_from_position(focus+Vector3.UP*20.,focus,Vector3.FORWARD)
		for badge:PanelContainer in tags:
			var pt:Vector2 = tags[badge]
			var target := camera.unproject_position(Vector3(pt.x,0,pt.y))
			badge.reset_size()
			badge.position = target*controls.size/Vector2(world.size)-badge.size*.5
		return
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	if zoom:
		focus = visitor.position + Vector3.UP*.86
		distance = minf(10.8,distance*.69)
	camera.look_at_from_position(focus+close_up*distance,focus,Vector3.UP)

func toggle_plan() -> void:
	overview = not overview
	zoom = false
	plan_button.text = "全景   F" if overview else "户型   F"
	zoom_button.text = "近看   Q"
	_update_hint()
	_reframe()

func toggle_view() -> void:
	overview = false
	plan_button.text = "户型   F"
	zoom = not zoom
	zoom_button.text = "全景   Q" if zoom else "近看   Q"
	_update_hint()
	_reframe()

func _physics_process(delta:float) -> void:
	if plan==null or confirming or overview: return
	var motion := Vector2(
		int(Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"))-int(Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")),
		int(Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"))-int(Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")))
	walk(motion.normalized().rotated(-.207)*1.83*delta,delta)

func walk(motion:Vector2,delta:float) -> void:
	var start := cursor
	var steps := maxi(1,ceili(motion.length()/.08))
	for i in steps:
		var next := cursor+Vector2(motion.x/steps,0)
		if plan.clear_at(next): cursor = next
		next = cursor+Vector2(0,motion.y/steps)
		if plan.clear_at(next): cursor = next
	visitor.animate(cursor-start,cursor.distance_to(start)/maxf(.001,delta),delta,false)
	if start!=cursor:
		_reframe()
		_update_hint()

func _near_bed() -> bool:
	for at in plan.beds:
		if cursor.distance_to(at)<1.26: return true
	return false

func _by_stairs() -> bool:
	return unit==5 and cursor.distance_to(plan.stairs)<1.28

func _update_hint() -> void:
	if confirming: return
	var instructions := "WASD  走动     Q  切换视角"
	if unit==5:
		instructions += "      %s   ·   1 / 2 / 3  换层"%plan.FLOOR_NAMES[plan.level]
	if _by_stairs():
		instructions += "      E  "+("上楼" if plan.level<2 else "下楼")
	elif resident and _near_bed():
		instructions += "      E  睡觉"
	hint.text = "户型总览    F  返回全景     Q  近看" if overview else instructions
	sleep_button.text = "回家休息"

func offer_sleep() -> void:
	if not resident: return
	if confirming:
		_leave(true)
		return
	confirming = true
	hint.text = "睡到下一个早上 08:00，饱食 −16，体力回满。醒来后回到楼下。   Esc 取消"
	sleep_button.text = "确认休息   E"

func _input(event:InputEvent) -> void:
	if is_queued_for_deletion(): return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ESCAPE:
				if confirming:
					confirming = false
					_update_hint()
				else: _leave(false)
			KEY_Q: toggle_view()
			KEY_F: toggle_plan()
			KEY_1,KEY_2,KEY_3:
				if unit==5: select_floor(event.physical_keycode-KEY_1)
			KEY_E:
				if confirming: offer_sleep()
				elif _by_stairs(): select_floor(plan.level+1 if plan.level<2 else 1)
				elif _near_bed(): offer_sleep()
		get_viewport().set_input_as_handled()

func _leave(sleep:bool) -> void:
	if is_queued_for_deletion(): return
	queue_free()
	finished.emit(sleep and resident)
