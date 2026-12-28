extends Node3D

const Layout = preload("res://street/street_layout.gd")
const Tour = preload("res://street/homes/tour.gd")
const Frontages = preload("res://street/street_frontages.gd")
const Furniture = preload("res://street/street_furniture.gd")
const Actor = preload("res://street/street_actor.gd")
const StreetHud = preload("res://street/street_hud.gd")
const StreetAudio = preload("res://street/street_audio.gd")
const StreetLife = preload("res://street/street_life.gd")
const EastDistrict = preload("res://street/street_east_district.gd")
const WenmingRoad = preload("res://street/street_wenming_road.gd")
const WestDistrict = preload("res://street/street_west_district.gd")
const ExpansionGround = preload("res://street/street_expansion_ground.gd")
const LaborMarket = preload("res://street/street_labor_market.gd")
const Dialogue = preload("res://street/street_dialogue.gd")
const Interactions = preload("res://street/street_interactions.gd")
const NPC = preload("res://street/street_npc.gd")

const BODY_RADIUS := 0.21
const OBSTRUCTION_CELL := 4.0
# Local x/z sample centres plus circle radius. End caps cover the GLB tire
# extremes, and the front and grip samples include steering and lean clearance.
const BICYCLE_CONTACTS := [
	Vector3(0,-0.81,.11), Vector3(0,-0.62,.15), Vector3(0,-0.40,.16),
	Vector3(0,-0.17,.19), Vector3(0,.08,.20), Vector3(-.24,.20,.22),
	Vector3(.24,.20,.22), Vector3(0,.48,.235), Vector3(0,.71,.22),
]
const EBIKE_CONTACTS := [
	Vector3(0,-0.80,.12), Vector3(0,-0.62,.16), Vector3(0,-0.40,.23),
	Vector3(0,-0.14,.245), Vector3(0,.10,.24), Vector3(-.25,.25,.23),
	Vector3(.25,.25,.23), Vector3(0,.53,.22), Vector3(0,.69,.19),
]
const WALK_SPEED := 2.22
const RUN_SPEED := 5.82
const BICYCLE_SPEED := RUN_SPEED * 1.5 # 骑自行车比跑步快 0.5 倍 (8.73 m/s)
const EBIKE_SPEED := RUN_SPEED * 2.0   # 骑电动车比跑步快 1 倍 (11.64 m/s)
const HUNGER_MAX := 100.0
const STAMINA_MIN_CAP := 45.0
const STAMINA_MAX_CAP := 120.0
const SHARED_BIKE_COST := 2
const SHARED_BIKE_DISTANCE := 2.15
const CAMERA_HEIGHT := 6.0
const CAMERA_FOCUS_HEIGHT := 0.94
const CAMERA_PITCH := PI / 4.0
const CAMERA_REACH := (CAMERA_HEIGHT - CAMERA_FOCUS_HEIGHT) / tan(CAMERA_PITCH)
const CAMERA_OFFSET := Vector3(0.0, CAMERA_HEIGHT, CAMERA_REACH)
const TALK_DISTANCE := 2.35
const SHOP_WALK_SPEED := 1.23
const SHOP_WALK_CAMERA_OFFSET := Vector3(2.65, 3.25, 3.75)
const SHOP_DOOR_CAMERA_OFFSET := Vector3(0.65, 2.45, 2.68)
const SOUTH_FRONT_CAMERA_OFFSET := Vector3(0.0, 8.7, 8.8)
const STARLIGHT_CAMERA_OFFSET := Vector3(0.0, 7.65, 7.30)
const STARLIGHT_CAMERA_AREA := Rect2(4.5, 59.0, 13.0, 55.0)
const STREET_CAMERA_FAR := 77.0
const STARLIGHT_CAMERA_FAR := 54.0

var tour: Tour
@onready var buildings := $Frontages as Frontages
@onready var street := $Roadside as Furniture
var interaction_near := false
var interaction_focus := 0.0
var street_audio := StreetAudio.new()
@onready var life := $StreetLife as StreetLife
@onready var district := $EastDistrict as EastDistrict
@onready var wenming := $WenmingRoad as WenmingRoad
@onready var west_district := $WestDistrict as WestDistrict
@onready var labor_market := $LaborMarket as LaborMarket
@onready var expansion_zones: Array[ExpansionGround] = [labor_market, $NightlifeQuarter, $LuxuryEstate]
@onready var actor := $Walker as Actor
@onready var camera := $FollowCamera as Camera3D
@onready var walking_fov := camera.fov
@onready var depth_ink := $FollowCamera/DepthInk as MeshInstance3D
@onready var hud := $StreetHUD as StreetHud
@onready var sky_light := $OvercastSun as DirectionalLight3D
@onready var ambient := ($WorldEnvironment as WorldEnvironment).environment.duplicate() as Environment
@onready var sky_res := ambient.sky.duplicate() as Sky
@onready var sky_mat := sky_res.sky_material.duplicate() as ProceduralSkyMaterial
@onready var post_grade := ($ColorGrade/Grade as ColorRect).material as ShaderMaterial
@onready var daylight_energy := sky_light.light_energy
@onready var daylight_color := sky_light.light_color
@onready var daylight_ambient_energy := ambient.ambient_light_energy
@onready var daylight_ambient_color := ambient.ambient_light_color

var ground_point := Layout.SPAWN
var last_slide := Vector2.ZERO
var room_bounds: Array[Rect2] = []
var obstruction_grid: Dictionary[Vector2i, Array] = {}
var parking_grid: Dictionary[Vector2i, Array] = {}
var ink_material: ShaderMaterial
var cutaway_shown := false
var dialogue: Dialogue
var talkers: Array[NPC] = []
var clerks_by_name: Dictionary = {}
var door_profiles: Array[Dictionary] = []
var active_talker: NPC
var active_talker_yaw := 0.0
var diner_door := Vector3.ZERO
var diner_view := 0.0
var qiao_shop_walk_active := false
var qiao_shop_camera_blend := 0.0
const Shift = preload("site_shift.gd")
var inspected_booth := -1
var shift: Shift
var pack_before_shift := false
var work_yard := preload("site_yard.gd").new()
var work_layer := CanvasLayer.new()
const Trade = preload("night_trade.gd")
var market := preload("night_market.gd").new()
var hunger := 80.0
const EBIKE_SHOP := Vector2(-84,-3.3)
const SERVICES := {
	EBIKE_SHOP:"捷达电动车  ·  购车",
	Layout.LODGING:"东巷住宿  ·  日租 / 月租",
	Layout.SITE:"客运站工地  ·  查看打工面板",
	Layout.LUNCH:"三轮车盒饭摊  ·  ¥12",
	Layout.HOSPITAL:"兴华医院  ·  急诊",
	Layout.LABOR_GATE+Vector2(0,2):"招工市场  ·  今日岗位",
	Layout.LABOR_JOB_BOARD+Vector2(0,1.4):"招工市场  ·  今日岗位"
}
var stamina := 105.0
var stamina_exhausted := false
var rented_shared_bike := false
var time_key := Vector2i(-1, -1)
var environment_period := -1
var village_band := -1
var hall_access := -1
var geometry_zones: Array[Node3D] = []
var zone_bounds: Dictionary = {}
var last_vitals := Vector4i(-1,-1,-1,-1)
var _last_zone_cull_pos := Vector2(INF, INF)


func _ready() -> void:
	sky_res.sky_material = sky_mat
	ambient.sky = sky_res
	($WorldEnvironment as WorldEnvironment).environment = ambient
	camera.far = STREET_CAMERA_FAR
	geometry_zones = [buildings, street, district, wenming, west_district]
	geometry_zones.append_array(expansion_zones)
	for zone in geometry_zones:
		zone.prepare_cutaways()
		zone.optimize_static_geometry()
		var b: Rect2 = zone.compute_world_bounds()
		if b.has_area():
			zone_bounds[zone] = b
	ink_material = depth_ink.mesh.surface_get_material(0).duplicate() as ShaderMaterial
	depth_ink.material_override = ink_material
	room_bounds.append_array(buildings.obstruction)
	room_bounds.append_array(street.obstruction)
	room_bounds.append_array(district.obstruction)
	room_bounds.append_array(wenming.obstruction)
	room_bounds.append_array(west_district.obstruction)
	for zone in expansion_zones:
		room_bounds.append_array(zone.obstruction)
	_index_obstructions()
	life.populate(street, _static_ground_clear, _ground_height)
	add_child(street_audio)
	street_audio.setup(life)
	for zone in expansion_zones:
		for node in zone.find_children("*","Node3D",true,false):
			if node is NPC:
				life.register_resident(node)
				node.work(life.residents.size()*1.29)
	for staff in life.clerks:
		var sname := String(staff.name)
		clerks_by_name[sname] = staff
		if Interactions.PEOPLE.has(sname) and not bool(Interactions.PEOPLE[sname].get("door_only", false)):
			talkers.append(staff)
	for key: String in Interactions.PEOPLE:
		var prof: Dictionary = Interactions.PEOPLE[key]
		if not bool(prof.get("door_only", false)):
			continue
		if prof.has("doors"):
			for door: Dictionary in prof.doors:
				door_profiles.append(prof.merged(door))
		else:
			door_profiles.append(prof)
	work_yard.name = "StationYard"
	add_child(work_yard)
	add_child(market)
	# Keep the lens and sun independent of the horizontal city transform.
	camera.top_level = true
	sky_light.top_level = true
	scale = Layout.CITY_SCALE
	actor.scale /= Layout.CITY_SCALE
	for node in find_children("*", "Node3D", true, false):
		if node is NPC:
			node.scale /= Layout.CITY_SCALE
	work_layer.layer = 7
	add_child(work_layer)
	dialogue = Dialogue.new()
	dialogue.name = "StreetDialogue"
	hud.add_child(dialogue)
	hud.move_child(hud.minimap, -1)
	var sync_board := func(): hud.board.visible = not (dialogue.dialogue.visible or dialogue.bag.visible or dialogue.stall_panel.visible or dialogue.site_panel.visible or dialogue.recruitment_panel.visible)
	dialogue.dialogue.visibility_changed.connect(sync_board)
	dialogue.bag.visibility_changed.connect(sync_board)
	dialogue.recruitment_panel.visibility_changed.connect(sync_board)
	dialogue.site_panel.visibility_changed.connect(sync_board)
	dialogue.stall_panel.visibility_changed.connect(sync_board)
	dialogue.stall_panel.requested.connect(_start_stall)
	dialogue.site_panel.requested.connect(_select_shift)
	dialogue.map_requested.connect(_open_map)
	dialogue.rested.connect(func():
		stamina = _current_max_stamina()
		stamina_exhausted = false
		_sync_vitals_ui()
	)
	dialogue.talk_requested.connect(_try_talk)
	dialogue.dialogue_closed.connect(_on_dialogue_closed)
	dialogue.time_changed.connect(_on_time_changed)
	dialogue.outfit_changed.connect(_on_outfit_changed)
	dialogue.food_eaten.connect(_on_food_eaten)
	dialogue.hunger_shifted.connect(_on_hunger_shifted)
	dialogue.qiao_overnight_walk = _walk_into_qiao_shop
	dialogue.rest_at_home = _rest_at_home
	dialogue.phone.rental.view_home = _open_home
	hud.minimap.delivery = dialogue.phone.delivery
	dialogue.phone.delivery.changed.connect(hud.minimap.queue_redraw)
	var init_night_glow := _night_glow_at_period()
	buildings.update_shop_schedules(dialogue.hour_of_day(), init_night_glow, clerks_by_name, null)
	wenming.update_schedules(dialogue.hour_of_day(), 0.0, clerks_by_name, null, true, init_night_glow)
	life.update_hotpot_diners(wenming.is_shop_open("hotpot", dialogue.hour_of_day()), dialogue.hour_of_day(), dialogue.day, true)
	hud.minimap.open_requested.connect(_open_map)
	hud.minimap.teleport_requested.connect(_teleport_from_map)
	actor.rotation.y = PI - 0.45
	actor.reset_pose()
	stamina = _current_max_stamina()
	_sync_vitals_ui()
	_update_view()
	_update_interaction_prompt()
	call_deferred("_prepare_active_scene")


func _prepare_active_scene() -> void:
	if get_tree().current_scene != self or DisplayServer.get_name() == "headless":
		return
	set_physics_process(false)
	set_process_unhandled_input(false)
	var loading := CanvasLayer.new()
	loading.layer = 100
	add_child(loading)
	var screen := ColorRect.new()
	screen.color = Color("#1e2224")
	loading.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var label := Label.new()
	label.text = "正在载入街区…"
	label.add_theme_font_override("font",hud.regular)
	label.add_theme_font_size_override("font_size",20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	screen.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# A covered or minimized window can process frames without presenting them.
	# Warming up must not keep the player locked waiting on a draw notification.
	await get_tree().process_frame
	await prime_neighborhoods()
	await prime_starlight_rendering(true)
	loading.queue_free()
	set_process_unhandled_input(true)
	set_physics_process(true)


func prime_neighborhoods() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# The cover is still up. Draw material variants and allocate both rigs
	# once here, so the first nearby vehicle or key press doesn't trigger I/O.
	var preview := SubViewport.new()
	preview.size = Vector2i(336,210)
	preview.world_3d = get_viewport().find_world_3d()
	preview.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(preview)
	var probe := Camera3D.new()
	probe.far = STREET_CAMERA_FAR
	probe.fov = camera.fov
	preview.add_child(probe)
	probe.current = true
	if actor.ride_mode == Actor.RideMode.FOOT:
		for mode in [Actor.RideMode.BICYCLE,Actor.RideMode.EBIKE,Actor.RideMode.FOOT]:
			actor.set_ride_mode(mode)
			probe.global_transform = camera.global_transform
			preview.render_target_update_mode = SubViewport.UPDATE_ONCE
			await get_tree().process_frame
	var hidden: Array[Node3D] = []
	for zone in geometry_zones:
		if not zone.visible:
			hidden.append(zone)
			zone.show()
	for at: Vector2 in [Vector2(-74,-2),Vector2(-42,-2),Vector2(-16,5),
			Vector2(-6,-2),Vector2(6,-2),Vector2(18,-2),Vector2(29,-2),Vector2(41,-2),
			Vector2(55,3),Vector2(92,-14),Vector2(.44,-42),Vector2(.44,-30),Vector2(14,-82)+Layout.MARKET_OFFSET,Vector2(-62,103),
			Vector2(.44,19),Vector2(.44,27),Vector2(-24,35),Vector2(-6,35),Vector2(24,35),Vector2(38,35)]:
		var foot := to_global(Vector3(at.x,.15,at.y))
		probe.look_at_from_position(foot+CAMERA_OFFSET,foot+Vector3.UP*CAMERA_FOCUS_HEIGHT,Vector3.UP)
		preview.render_target_update_mode = SubViewport.UPDATE_ONCE
		await get_tree().process_frame
	for zone in hidden:
		zone.hide()
	preview.queue_free()
	# The main viewport picks different mesh LODs from the small probe.
	# Cover the busy tea shop and bike rack at the actual output size while
	# priming phone fonts. Restore the player's view before lifting the cover.
	var start := ground_point
	var prime_ui := not dialogue.is_open() and dialogue.phone.friends.is_empty()
	var storefronts := [Layout.TEA_X-4.3,Layout.TEA_X-1.8,Layout.TEA_X-.8]
	for i in storefronts.size():
		ground_point = Vector2(storefronts[i],-2.8)
		_update_view()
		if prime_ui:
			dialogue.phone.show()
			dialogue.phone.show_tab(i)
		await get_tree().process_frame
	if prime_ui:
		dialogue.phone.hide()
	ground_point = start
	_update_view()


func prime_starlight_rendering(prime_day_and_night: bool = false) -> void:
	if DisplayServer.get_name() == "headless":
		return
	# The portal lights affect the player as well as the buildings. Render
	# the moving actor in the actual view so the skin and clothing receive
	# the same combinations of lights as a live walk through the district.
	var start := ground_point
	var facing := actor.rotation.y
	actor.rotation.y = 0.0
	# A walker passing the edge of a shop light can need material variants
	# that the same model at its spawn point never draws. Sample the loop
	# without advancing any path progress, interaction or NPC timers.
	var visitors: Dictionary = {}
	for walker in life.walkers:
		if STARLIGHT_CAMERA_AREA.has_point(Vector2(walker.actor.position.x,walker.actor.position.z)):
			visitors[walker] = walker.actor.position
	var shadows := sky_light.shadow_enabled
	var current := Vector2(dialogue.hour_of_day(), _night_glow_at_period())
	var variants: Array[Vector2] = [current]
	if prime_day_and_night and dialogue.period != 3:
		variants.push_front(Vector2(22.0, 1.0))
	for variant in variants:
		if prime_day_and_night:
			sky_light.shadow_enabled = variant.y < 1.0
			for zone in geometry_zones:
				zone.set_night_lighting(variant.y)
				zone.update_storefront_signs(variant.x, variant.y)
			buildings.update_shop_schedules(variant.x, variant.y, clerks_by_name)
		var sample_time := 0.0
		for z: float in [78.0,83.5,87.6,88.25,96.4,99.7,104.0,109.6,117.7]:
			for visitor: StreetLife.Pedestrian in visitors:
				var progress := fposmod(visitor.progress+sample_time*visitor.pace,visitor.path.get_baked_length())
				var at := visitor.path.sample_baked(progress)
				visitor.actor.position = Vector3(at.x,visitor.actor.position.y,at.y)
			sample_time += 1.45
			if actor.ride_mode == Actor.RideMode.FOOT:
				actor.animate(Vector2.DOWN,WALK_SPEED,.12)
			ground_point = Vector2(Layout.NIGHTLIFE_CENTER_X,z)
			_update_view()
			await get_tree().process_frame
	for visitor: StreetLife.Pedestrian in visitors:
		visitor.actor.position = visitors[visitor]
	ground_point = start
	actor.rotation.y = facing
	if actor.ride_mode == Actor.RideMode.FOOT:
		actor.reset_pose()
	_update_view()
	sky_light.shadow_enabled = shadows
	if prime_day_and_night:
		_update_world_time(true)


func _physics_process(delta: float) -> void:
	if shift!=null or market.active>=0: return
	market.animate_sellers(ground_point,delta,life.elapsed)
	if dialogue.progress.sick() and not dialogue.transitioning:
		if not dialogue.admitted: _admit()
		return
	_update_interaction_focus(delta)
	if tour!=null or hud.minimap.expanded:
		street_audio.step(delta, life, actor.position, camera, dialogue.hour_of_day(), false, true)
		return
	if not qiao_shop_walk_active:
		_step_player(delta)
	if not dialogue.is_open():
		dialogue.advance_minutes(delta * 1.5)
	_update_world_time()
	wenming.update_schedules(dialogue.hour_of_day(), delta, clerks_by_name, active_talker,
		false, _night_glow_at_period())
	life.step(delta, ground_point, BODY_RADIUS, camera)
	street_audio.step(delta, life, actor.position, camera, dialogue.hour_of_day(), dialogue.is_open(), false)
	var phase := Layout.signal_at(life.elapsed)
	district.update_signals(phase)
	for zone in expansion_zones:
		zone.update_signals(phase)
	_update_interaction_prompt()
	_update_hotpot_callout()


func _step_player(delta: float) -> void:
	var keys := Vector2.ZERO if dialogue.is_open() else _movement_input()
	var start := ground_point
	var moving := keys != Vector2.ZERO
	var wants_sprint := Input.is_action_pressed(&"sprint") and actor.ride_mode == Actor.RideMode.FOOT
	var sprinting := moving and wants_sprint and not stamina_exhausted and stamina > 0.5
	if moving:
		var sideways := Vector2(camera.global_basis.x.x, camera.global_basis.x.z).normalized()
		var down := Vector2(camera.global_basis.z.x, camera.global_basis.z.z).normalized()
		var speed := WALK_SPEED
		if actor.ride_mode == Actor.RideMode.EBIKE:
			speed = EBIKE_SPEED
		elif actor.ride_mode == Actor.RideMode.BICYCLE:
			speed = BICYCLE_SPEED if not stamina_exhausted else (RUN_SPEED * 1.15)
		elif sprinting:
			speed = RUN_SPEED
		_walk((sideways * keys.x + down * keys.y).normalized() * speed * delta / Layout.METRES_PER_UNIT, delta)
	if not moving:
		last_slide = Vector2.ZERO
	var motion := ground_point - start
	var actual_speed := motion.length() * Layout.METRES_PER_UNIT / maxf(delta, 0.0001)
	_update_vitals(delta, actual_speed > 0.12, sprinting and actual_speed > 2.5)
	if not moving and actor.ride_mode != Actor.RideMode.FOOT:
		actor.ride_steer = actor.ride_controls(Vector2.ZERO, delta).y
	actor.animate(motion, actual_speed, delta, false)
	# Approach the indoor pass during conversation, then ease back to the walking camera.
	var ordering := active_talker != null and active_talker.visible and not diner_door.is_zero_approx()
	var previous := diner_view
	diner_view = move_toward(diner_view,1.0 if ordering else 0.0,delta*2.6)
	if diner_view == 0.0:
		diner_door = Vector3.ZERO
	if motion.length_squared() > 0.000001 or previous != diner_view:
		_update_view()


func _current_max_stamina() -> float:
	return lerpf(STAMINA_MIN_CAP, STAMINA_MAX_CAP, clampf(hunger / HUNGER_MAX, 0.0, 1.0)) + dialogue.progress.strength


func _current_stamina_regen() -> float:
	# Fuller stomach = much faster stamina recovery (3/s when starving -> 24/s when full)
	return lerpf(3.0, 24.0, pow(clampf(hunger / HUNGER_MAX, 0.0, 1.0), 1.15))


func _update_vitals(delta: float, moving: bool, sprinting: bool) -> void:
	if not dialogue.is_open():
		var max_stam := _current_max_stamina()
		var regen := _current_stamina_regen()
		if sprinting:
			stamina -= 18.0 * delta
			if stamina <= 0.0:
				stamina = 0.0
				stamina_exhausted = true
		elif actor.ride_mode == Actor.RideMode.BICYCLE and moving:
			stamina -= 4.5 * delta
			if stamina <= 0.0:
				stamina = 0.0
				stamina_exhausted = true
		else:
			stamina = minf(max_stam, stamina + regen * delta)
			if stamina_exhausted and stamina >= max_stam * 0.28:
				stamina_exhausted = false
		stamina = clampf(stamina, 0.0, max_stam)
	_sync_vitals_ui()


func _sync_vitals_ui() -> void:
	var max_stam := _current_max_stamina()
	var regen := _current_stamina_regen()
	dialogue.sync_vitals_display(hunger, max_stam)
	var key := Vector4i(roundi(hunger*5),roundi(stamina*5),roundi(max_stam*5),
		int(actor.ride_mode)*1000 + int(stamina_exhausted)*100 + roundi(regen))
	if last_vitals == key:
		return
	last_vitals = key
	hud.update_vitals(hunger, stamina, max_stam, STAMINA_MAX_CAP + dialogue.progress.strength, regen, stamina_exhausted, int(actor.ride_mode))


func _on_food_eaten(item_name: String, restore: float) -> void:
	var old_max := _current_max_stamina()
	hunger = clampf(hunger + restore, 0.0, HUNGER_MAX)
	var new_max := _current_max_stamina()
	stamina = clampf(stamina + maxf(0.0, new_max - old_max) + restore * 0.35, 0.0, new_max)
	stamina_exhausted = false
	_sync_vitals_ui()
	hud.show_toast("享用了%s · 饱食 +%d（耐力上限 %d）" % [item_name, roundi(restore), roundi(new_max)])


func _on_hunger_shifted(delta_hunger: float) -> void:
	hunger = clampf(hunger + delta_hunger, 0.0, HUNGER_MAX)
	stamina = minf(stamina, _current_max_stamina())
	_sync_vitals_ui()


func _open_home(i:int) -> void:
	var rental := dialogue.phone.rental
	if tour!=null or i<0 or i>=rental.ROOMS.size() or not dialogue.phone.visible: return
	var state := "免费实勘   ·   仅供看房"
	if i in rental.owned:
		state = "自有住宅"
	elif rental.can_live(i):
		state = "租住中   ·   第 %d 天到期"%rental.end_day
	tour = Tour.new()
	add_child(tour)
	hud.hide()
	tour.open(i,rental.ROOMS[i].name,state,rental.can_live(i),dialogue.hour_of_day()>=6 and dialogue.hour_of_day()<19,
		dialogue.outfit_specs())
	tour.finished.connect(_close_home.bind(i),CONNECT_ONE_SHOT)


func _close_home(sleep:bool,i:int) -> void:
	tour = null
	hud.show()
	var rental := dialogue.phone.rental
	if sleep and rental.can_live(i):
		rental.rest(i)
	else:
		rental.detail(i)


func _rest_at_home(door: Vector2) -> bool:
	for offset in [Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN,Vector2.UP]:
		var destination: Vector2 = door+offset
		if not _can_occupy(destination,Actor.RideMode.FOOT,actor.rotation.y):
			continue
		ground_point = destination
		rented_shared_bike = false
		actor.set_ride_mode(Actor.RideMode.FOOT)
		var until_morning := 480.0-dialogue.minutes_of_day
		dialogue.advance_minutes(until_morning if until_morning>0 else until_morning+1440)
		dialogue.progress.wash()
		stamina = _current_max_stamina()
		stamina_exhausted = false
		_sync_vitals_ui()
		_update_view()
		_update_interaction_prompt()
		return true
	return false


func _toggle_vehicle(target_mode: Actor.RideMode) -> void:
	if qiao_shop_walk_active or dialogue.is_open():
		return
	if target_mode==Actor.RideMode.EBIKE and dialogue.progress.vehicle<2:
		hud.show_toast("尚未拥有电瓶车，可在 85同城的外卖骑手岗位购车")
		return
	var was_rented := rented_shared_bike
	var next_mode := Actor.RideMode.FOOT if actor.ride_mode == target_mode else target_mode
	if not _can_occupy(ground_point, next_mode, actor.rotation.y):
		hud.show_toast("这里空间不足，请移到空旷处切换车辆")
		return
	rented_shared_bike = false
	actor.set_ride_mode(next_mode, "default")
	_sync_vitals_ui()
	if next_mode == Actor.RideMode.BICYCLE:
		hud.show_toast("骑上自行车（速度为奔跑的 1.5 倍）")
	elif next_mode == Actor.RideMode.EBIKE:
		hud.show_toast("骑上电动车（速度为奔跑的 2.0 倍）")
	elif was_rented:
		hud.show_toast("已停放并归还共享单车")
	else:
		hud.show_toast("已下车步行")


func _unhandled_input(event: InputEvent) -> void:
	if shift!=null or dialogue.progress.sick(): return
	if tour!=null: return
	var key_event := event as InputEventKey
	var toggles_map := key_event != null and key_event.pressed and not key_event.echo and key_event.physical_keycode == KEY_M
	if hud.minimap.expanded:
		if toggles_map or event.is_action_pressed(&"ui_cancel"):
			hud.minimap.set_expanded(false)
		get_viewport().set_input_as_handled()
		return
	if key_event != null and key_event.pressed and not key_event.echo and key_event.physical_keycode == KEY_P:
		dialogue.toggle_phone()
	elif toggles_map and not dialogue.is_open():
		_open_map()
	elif dialogue.is_open() and event.is_action_pressed(&"ui_cancel"):
		if dialogue.phone.visible:
			dialogue.phone.go_back()
		else:
			dialogue.dismiss()
	elif event.is_action_pressed(&"street_bag"):
		dialogue.toggle_bag()
	elif event.is_action_pressed(&"street_interact") and not dialogue.is_open():
		_try_talk()
	elif event is InputEventKey and not (event as InputEventKey).echo and (event as InputEventKey).pressed and not dialogue.is_open():
		var key := (event as InputEventKey).physical_keycode
		if key == KEY_1:
			_toggle_vehicle(Actor.RideMode.BICYCLE)
		elif key == KEY_2:
			_toggle_vehicle(Actor.RideMode.EBIKE)
		else:
			return
	else:
		return
	get_viewport().set_input_as_handled()


func _open_map() -> void:
	if not dialogue.is_open() and not qiao_shop_walk_active:
		actor.reset_pose()
		hud.minimap.set_expanded(true)


func _teleport_from_map(destination: Vector2) -> bool:
	if not OS.is_debug_build() or not hud.minimap.expanded or dialogue.is_open() or qiao_shop_walk_active:
		return false
	if not _can_stand(destination):
		hud.show_toast("传送点被占用，请稍后重试")
		hud.minimap.set_expanded(false)
		return false
	ground_point = destination
	hud.minimap.set_expanded(false)
	actor.reset_pose()
	_update_view()
	_update_interaction_prompt()
	return true


func _nearby_talker() -> NPC:
	var target: NPC
	var closest := INF
	for staff in talkers:
		var profile: Dictionary = Interactions.PEOPLE[String(staff.name)]
		if not staff.visible and not profile.has("counter"):
			continue
		var at := Vector2(staff.position.x, staff.position.z)
		var distance := ground_point.distance_squared_to(at)
		if distance >= closest:
			continue
		if profile.has("counter"):
			# These existing storefronts serve the player from the sidewalk.
			var counter: Rect2 = profile.counter
			if not counter.has_point(ground_point):
				continue
		elif distance > TALK_DISTANCE * TALK_DISTANCE:
			continue
		elif staff.role != NPC.Role.VENDOR and staff.role != NPC.Role.ROOM_WOMAN and staff.role != NPC.Role.GRILL_COOK and not _clear_talk_path(at):
			continue
		target = staff
		closest = distance
	return target


func _clear_talk_path(at: Vector2) -> bool:
	return _clear_ground_segment(ground_point, at, 0.045)


func _clear_ground_segment(start: Vector2, end: Vector2, radius: float) -> bool:
	var steps := ceili(start.distance_to(end) / 0.08)
	for i in range(1, steps + 1):
		if not _static_ground_clear(start.lerp(end, float(i) / steps), radius):
			return false
	return true


func _nearby_door_profile() -> Dictionary:
	for prof: Dictionary in door_profiles:
		if prof.has("counter") and (prof.counter as Rect2).has_point(ground_point):
			return prof
	return {}


func _nearby_shared_bike() -> Dictionary:
	if actor.ride_mode != Actor.RideMode.FOOT:
		return {}
	var best: Dictionary = {}
	var best_sq := SHARED_BIKE_DISTANCE * SHARED_BIKE_DISTANCE
	for bike: Dictionary in street.shared_bikes:
		var pos: Vector2 = bike["pos"]
		var d_sq := ground_point.distance_squared_to(pos)
		if d_sq < best_sq:
			best_sq = d_sq
			best = bike
	return best


func _update_interaction_focus(delta: float) -> void:
	var target := 0.0
	if tour == null and not hud.minimap.expanded:
		if dialogue.dialogue.visible:
			target = 1.0
		elif interaction_near and not dialogue.is_open():
			target = 0.22
	if interaction_focus == target:
		return
	interaction_focus = lerpf(interaction_focus, target, 1.0 - exp(-delta * 11.0))
	if absf(target - interaction_focus) < 0.001:
		interaction_focus = target
	camera.fov = walking_fov - interaction_focus * 11.0
	post_grade.set_shader_parameter("interaction_focus", interaction_focus)


func _nearby_booth() -> int:
	if not Layout.LABOR_HALL.has_point(ground_point) or actor.ride_mode != Actor.RideMode.FOOT:
		return -1
	for i in LaborMarket.Listings.BOOTHS.size():
		var offset := ground_point - Layout.MARKET_OFFSET - Layout.MarketPlan.booth_center(i)
		# Only the visitor side of the table. Allow a little drift after dismissal.
		var margin := .18 if inspected_booth == i else 0.
		if absf(offset.x) <= 1.2 + margin and offset.y >= .7 and offset.y <= 1.68 + margin:
			return i
	return -1


func _inspect_booth(index: int) -> void:
	inspected_booth = index
	dialogue.show_prompt("")
	hud.show_movement_controls(false)
	dialogue.shade.modulate.a = 1.
	dialogue.shade.show()
	dialogue.recruitment_panel.open(index,Vector3(dialogue.progress.health,hunger,dialogue.progress.hygiene))


func _update_interaction_prompt() -> void:
	interaction_near = false
	hud.show_movement_controls(not dialogue.is_open())
	if dialogue.is_open():
		dialogue.show_prompt("")
		return
	var booth := _nearby_booth()
	if booth < 0:
		inspected_booth = -1
	elif not dialogue.progress.sick() and shift == null:
		if inspected_booth != booth:
			_inspect_booth(booth)
		else:
			var center := Layout.MarketPlan.booth_center(booth) + Layout.MARKET_OFFSET
			var marker := to_global(Vector3(center.x,3.3,center.y-.62))
			dialogue.show_prompt("",camera.unproject_position(marker),"E    查看招聘信息")
		return
	var pitch := market.nearby(ground_point)
	if pitch>=0 and Trade.is_open(dialogue.minutes_of_day):
		var kind: int = market.KINDS[pitch]
		var anchor := to_global(Vector3(market.X[pitch],1.1,market.Z+.66))
		dialogue.show_prompt("",camera.unproject_position(anchor),"E   "+("摆摊" if kind<0 else market.TITLES[pitch]),Color("#ddceaf"))
		return
	var rider := dialogue.phone.delivery
	var slot := rider.nearby(ground_point)
	if slot>=0:
		var order := rider.orders[slot]
		var at := rider.target(order)
		var action := "取餐 · "+str(order.store) if order.stage==rider.Stage.PICKUP else "送达 · "+str(order.address)
		dialogue.show_prompt("",camera.unproject_position(to_global(Vector3(at.x,2.2,at.y))),"E   %d 号 %s"%[slot+1,action])
		return
	var point := _service_point()
	if point!=Vector2.INF:
		dialogue.show_prompt("",camera.unproject_position(to_global(Vector3(point.x,2.2,point.y))),"E    "+SERVICES[point])
		return
	var nearby := _nearby_talker()
	if nearby != null:
		var profile: Dictionary = Interactions.PEOPLE[String(nearby.name)]
		var is_open_now := dialogue.is_profile_open(profile)
		interaction_near = is_open_now
		var anchor: Vector3 = to_global(profile.door_point) if profile.has("door_point") else (nearby.global_position + Vector3.UP * 1.92)
		if not is_open_now:
			var hours_str := String(profile.get("hours_text", ""))
			dialogue.show_prompt("", camera.unproject_position(anchor),
				"E    %s已打烊（%s）" % [String(profile.place), hours_str])
		elif profile.has("door_prompt"):
			dialogue.show_prompt("", camera.unproject_position(anchor), String(profile.door_prompt))
		else:
			dialogue.show_prompt(String(profile.name), camera.unproject_position(anchor))
		return
	var door_prof := _nearby_door_profile()
	if not door_prof.is_empty():
		interaction_near = dialogue.is_profile_open(door_prof)
		var anchor: Vector3 = to_global(door_prof.door_point)
		if not dialogue.is_profile_open(door_prof):
			var hours_str := String(door_prof.get("hours_text", ""))
			dialogue.show_prompt("", camera.unproject_position(anchor),
				"E    %s已打烊（%s）" % [String(door_prof.place), hours_str])
		else:
			dialogue.show_prompt("", camera.unproject_position(anchor), String(door_prof.get("door_prompt", "E    进入" + String(door_prof.place))))
		return
	var near_bike := _nearby_shared_bike()
	if not near_bike.is_empty():
		var bp: Vector2 = near_bike["pos"]
		var anchor := to_global(Vector3(bp.x, 1.38, bp.y))
		var brand := String(near_bike.get("brand", "共享单车"))
		dialogue.show_prompt("", camera.unproject_position(anchor),
			"E    扫码骑%s（¥%d）" % [brand, SHARED_BIKE_COST])
		return
	dialogue.show_prompt("")


func _update_hotpot_callout() -> void:
	if dialogue.is_open() or not clerks_by_name.has("WenmingHotpotStaff"):
		dialogue.show_callout("")
		return
	var hp_state: Dictionary = wenming.get_shop_state("hotpot")
	if hp_state.is_empty() or float(hp_state.get("choreo", 0.0)) < 0.90:
		dialogue.show_callout("")
		return
	var greeter: NPC = clerks_by_name["WenmingHotpotStaff"]
	if not greeter.visible:
		dialogue.show_callout("")
		return
	var dist := ground_point.distance_to(Vector2(greeter.position.x, greeter.position.z))
	if dist < 4.9:
		var marker := greeter.global_position + Vector3.UP * 2.28
		dialogue.show_callout("“欢迎光临，正宗川渝火锅欢迎您。”", camera.unproject_position(marker))
	else:
		dialogue.show_callout("")


func _try_talk() -> void:
	if dialogue.is_open() or shift!=null or dialogue.progress.sick(): return
	var booth := _nearby_booth()
	if booth >= 0:
		_inspect_booth(booth)
		return
	var pitch := market.nearby(ground_point)
	if pitch>=0 and Trade.is_open(dialogue.minutes_of_day):
		_market_menu(pitch)
		return
	var notice := dialogue.phone.delivery.interact(ground_point,actor.ride_mode==Actor.RideMode.EBIKE,dialogue)
	if not notice.is_empty():
		hud.show_toast(notice)
		_update_interaction_prompt()
		return
	var point := _service_point()
	if point!=Vector2.INF:
		_service(point)
		return
	var nearby := _nearby_talker()
	if nearby != null:
		var profile: Dictionary = Interactions.PEOPLE[String(nearby.name)]
		var facing := nearby.position - actor.position
		_face_interaction(facing)
		if profile.has("counter") and profile.has("door_point") and actor.ride_mode == Actor.RideMode.FOOT:
			diner_door = profile.door_point
		else:
			diner_door = Vector3.ZERO
		active_talker = nearby
		nearby.talking = true
		active_talker_yaw = nearby.rotation.y
		if nearby.visible and not profile.has("door_point") and nearby.role != NPC.Role.ROOM_WOMAN and nearby.role != NPC.Role.QIAO_YA and nearby.role != NPC.Role.FLORIST:
			nearby.rotation.y = atan2(-facing.x, -facing.z)
		dialogue.talk_to(profile)
		_update_interaction_prompt()
		return
	var door_prof := _nearby_door_profile()
	if not door_prof.is_empty():
		var dp: Vector3 = door_prof.door_point
		var facing := dp - actor.position
		_face_interaction(facing)
		dialogue.talk_to(door_prof)
		_update_interaction_prompt()
		return
	var near_bike := _nearby_shared_bike()
	if not near_bike.is_empty():
		var brand := String(near_bike.get("brand", "共享单车"))
		if dialogue.cash < SHARED_BIKE_COST:
			hud.show_toast("现金不足，扫码骑%s需要 ¥%d" % [brand, SHARED_BIKE_COST])
			return
		if not _can_occupy(ground_point, Actor.RideMode.BICYCLE, actor.rotation.y):
			hud.show_toast("这里空间不足，请移到空旷处骑车")
			return
		dialogue.cash -= SHARED_BIKE_COST
		dialogue._show_balance()
		rented_shared_bike = true
		var style := String(near_bike.get("style", "hello"))
		actor.set_ride_mode(Actor.RideMode.BICYCLE, style)
		_sync_vitals_ui()
		_update_interaction_prompt()
		hud.show_toast("扫码成功（-¥%d）· 已骑上%s！按 1 下车还车" % [SHARED_BIKE_COST, brand])


func _face_interaction(facing: Vector3) -> void:
	if actor.ride_mode == Actor.RideMode.FOOT:
		actor.rotation.y = atan2(facing.x, facing.z)


func _on_dialogue_closed() -> void:
	if active_talker != null:
		active_talker.talking = false
		active_talker.rotation.y = active_talker_yaw
		active_talker = null
	_update_interaction_prompt()


func _walk_into_qiao_shop() -> Callable:
	if actor.ride_mode != Actor.RideMode.FOOT:
		actor.set_ride_mode(Actor.RideMode.FOOT)
		_sync_vitals_ui()
	var qiao := active_talker
	if not is_instance_valid(qiao) or qiao.role != NPC.Role.QIAO_YA:
		return Callable()

	var qiao_home := qiao.position
	var walk_plan := _plan_qiao_shop_walk(ground_point, Vector2(qiao_home.x, qiao_home.z))
	if walk_plan.is_empty():
		return Callable()
	var player_route: Curve2D = walk_plan.player
	var qiao_route: Curve2D = walk_plan.qiao
	var player_delay: float = walk_plan.delays.x
	var qiao_delay: float = walk_plan.delays.y
	var duration := maxf(qiao_delay + qiao_route.get_baked_length() / SHOP_WALK_SPEED,
		player_delay + player_route.get_baked_length() / SHOP_WALK_SPEED) + 0.18

	qiao_shop_walk_active = true
	qiao.set_meta("choreo_walking", true)
	var phone_was_visible := qiao.prop.visible
	qiao.prop.hide()
	var step := func(elapsed: float) -> void:
		var delta := get_physics_process_delta_time()
		_shop_walk_step(qiao, qiao_route, elapsed - qiao_delay, delta)
		ground_point = _shop_walk_step(actor, player_route, elapsed - player_delay, delta)
		qiao_shop_camera_blend = smoothstep(0.0, 0.75, elapsed)
		_update_view()
	var walk := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	walk.tween_method(step, 0.0, duration, duration)
	await walk.finished
	return _leave_qiao_shop.bind(qiao, qiao_home, phone_was_visible)


func _plan_qiao_shop_walk(player: Vector2, qiao: Vector2) -> Dictionary:
	var shop := Layout.VILLAGE_SALON_FRONT
	var meeting := shop + Vector2(0.20, 0.48)
	var doorway := shop + Vector2(0.20, 0.0)
	var near := shop + Vector2(0.01, -0.23)
	var far := shop + Vector2(0.36, -0.55)
	# Try a direct approach first. A second approach along the lane gives two
	# actors room to pass if the player starts between Qiao Ya and the door.
	for approach: PackedVector2Array in _shop_walk_approaches(player, meeting):
		var player_route := Curve2D.new()
		for point in approach:
			player_route.add_point(point)
		var qiao_route := Curve2D.new()
		qiao_route.add_point(qiao)
		qiao_route.add_point(Vector2(qiao.x, meeting.y))
		qiao_route.add_point(meeting)
		var arrival_gap := (player_route.get_baked_length() - qiao_route.get_baked_length()) / SHOP_WALK_SPEED
		player_route.add_point(doorway)
		qiao_route.add_point(doorway)
		var player_closer := arrival_gap < -0.10
		for player_leads: bool in [player_closer, not player_closer]:
			player_route.add_point(far if player_leads else near)
			qiao_route.add_point(near if player_leads else far)
			for interval: float in [0.48, 0.70, 0.94, 1.18]:
				var gap := arrival_gap + (interval if player_leads else -interval)
				var delays := Vector2(maxf(-gap, 0.0), maxf(gap, 0.0))
				if _shop_walk_has_space(player_route, qiao_route, delays):
					return {"player": player_route, "qiao": qiao_route, "delays": delays}
			player_route.remove_point(player_route.point_count - 1)
			qiao_route.remove_point(qiao_route.point_count - 1)
	return {}


func _shop_walk_approaches(start: Vector2, meeting: Vector2) -> Array[PackedVector2Array]:
	var lane_z := meeting.y + 0.75
	var result: Array[PackedVector2Array] = []
	var options := [
		[start, meeting],
		[start, Vector2(meeting.x, start.y), meeting],
		[start, Vector2(start.x, meeting.y), meeting],
		[start, Vector2(start.x, lane_z), Vector2(meeting.x, lane_z), meeting],
	]
	for points: Array in options:
		var clear := true
		for i in range(1, points.size()):
			if not _clear_ground_segment(points[i - 1], points[i], BODY_RADIUS):
				clear = false
				break
		if clear:
			result.append(PackedVector2Array(points))
	return result


func _shop_walk_has_space(player_route: Curve2D, qiao_route: Curve2D, delays: Vector2) -> bool:
	var limit := maxf(player_route.get_baked_length() / SHOP_WALK_SPEED + delays.x,
		qiao_route.get_baked_length() / SHOP_WALK_SPEED + delays.y)
	var clearance := BODY_RADIUS + StreetLife.PEDESTRIAN_RADIUS
	for frame in range(ceili(limit / 0.04) + 1):
		var elapsed := frame * 0.04
		var player := player_route.sample_baked(maxf(0.0, elapsed - delays.x) * SHOP_WALK_SPEED)
		var qiao := qiao_route.sample_baked(maxf(0.0, elapsed - delays.y) * SHOP_WALK_SPEED)
		if player.distance_squared_to(qiao) < clearance * clearance:
			return false
	return true


func _shop_walk_step(walker: Actor, route: Curve2D, elapsed: float, delta: float) -> Vector2:
	var previous := Vector2(walker.position.x, walker.position.z)
	var next := route.sample_baked(clampf(elapsed * SHOP_WALK_SPEED, 0.0, route.get_baked_length()))
	var motion := next - previous
	walker.position = Vector3(next.x, _ground_height(next), next.y)
	walker.animate(motion, motion.length() / delta, delta)
	return next


func _leave_qiao_shop(qiao: NPC, home: Vector3, phone_was_visible: bool) -> void:
	# Restore street positions behind the fully opaque morning transition.
	qiao.position = home
	qiao.rotation.y = active_talker_yaw
	qiao.prop.visible = phone_was_visible
	qiao.reset_pose()
	qiao.work(life.elapsed)
	qiao.set_meta("choreo_walking", false)
	ground_point = Layout.VILLAGE_SALON_FRONT + Vector2(0.20, 0.53)
	actor.rotation.y = 0.0
	actor.reset_pose()
	qiao_shop_walk_active = false
	qiao_shop_camera_blend = 0.0
	_update_view()


func _on_time_changed(_day_idx: int, _period: int) -> void:
	_update_world_time(true)
	_update_view()


func _on_outfit_changed(slot: String, spec: Dictionary) -> void:
	actor.equip_piece(slot,spec)


func _movement_input() -> Vector2:
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")
	var up := Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")
	var down := Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")
	return Vector2(int(right) - int(left), int(down) - int(up)).normalized()


func _walk(motion: Vector2, delta := 1.0 / 60.0) -> void:
	if actor.ride_mode != Actor.RideMode.FOOT:
		_walk_riding(motion, delta)
		return
	var steps := maxi(1, ceili(motion.length() / 0.14))
	var step := motion / float(steps)
	for i in range(steps):
		if _foot_step_clear(ground_point + step):
			ground_point += step
			last_slide = Vector2.ZERO
		else:
			var next := StreetLife.slide_step(ground_point, step, _foot_step_clear, last_slide)
			last_slide = next - ground_point
			ground_point = next


func _walk_riding(motion: Vector2, delta: float) -> void:
	if motion.is_zero_approx():
		return
	var start_yaw := actor.rotation.y
	var control := actor.ride_controls(motion, delta)
	var sweep := angle_difference(start_yaw, control.x)
	# Sample the total travel of a tire tip during translation and rotation.
	var steps := maxi(1, ceili((motion.length() + absf(sweep)) / 0.06))
	var step := motion / float(steps)
	var start := ground_point
	for i in range(steps):
		var next_yaw := start_yaw + sweep * (float(i + 1) / steps)
		if _can_occupy(ground_point + step, actor.ride_mode, next_yaw):
			ground_point += step
			actor.rotation.y = next_yaw
			continue
		if _can_occupy(ground_point, actor.ride_mode, next_yaw):
			actor.rotation.y = next_yaw
		for slide: Vector2 in [Vector2(step.x, 0), Vector2(0, step.y)]:
			if not slide.is_zero_approx() and _can_stand(ground_point + slide):
				ground_point += slide
	actor.ride_steer = control.y if not ground_point.is_equal_approx(start) else actor.ride_controls(Vector2.ZERO, delta).y


func _can_stand(at: Vector2) -> bool:
	return _can_occupy(at, actor.ride_mode, actor.rotation.y)


func _can_occupy(at: Vector2, mode: Actor.RideMode, yaw: float) -> bool:
	if mode == Actor.RideMode.FOOT:
		return _contact_clear(at, BODY_RADIUS)
	var contacts := BICYCLE_CONTACTS if mode == Actor.RideMode.BICYCLE else EBIKE_CONTACTS
	for part: Vector3 in contacts:
		if not _contact_clear(at + Vector2(part.x, part.y).rotated(-yaw) / Layout.METRES_PER_UNIT, part.z / Layout.METRES_PER_UNIT):
			return false
	return true


func _foot_step_clear(at: Vector2) -> bool:
	# Allow separation if a scheduled crowd appears around the player.
	return _contact_clear(at, BODY_RADIUS, ground_point)


func _contact_clear(at: Vector2, radius: float, origin := Vector2.INF) -> bool:
	return (Layout.playable(at, radius) and _static_ground_clear(at, radius)
		and not life.blocks_staff(at, radius, origin) and not life.blocks_walkers(at, radius, origin)
		and not life.blocks_traffic(at, radius))


func _obstruction_cell(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / OBSTRUCTION_CELL), floori(at.y / OBSTRUCTION_CELL))


func _index_obstructions() -> void:
	obstruction_grid.clear()
	parking_grid.clear()
	for room in room_bounds:
		_index_rect(obstruction_grid,room,room)
	for zone in geometry_zones:
		for space: Dictionary in zone.parking_spaces:
			var local: Transform2D = space.world_to_vehicle
			var half_size: Vector2 = space.half_size
			var bounds := local.affine_inverse() * Rect2(-half_size,2*half_size)
			_index_rect(parking_grid,bounds,space)


func _index_rect(grid: Dictionary, bounds: Rect2, value: Variant) -> void:
	var low := _obstruction_cell(bounds.position)
	var high := _obstruction_cell(bounds.end)
	for x in range(low.x, high.x + 1):
		for z in range(low.y, high.y + 1):
			var cell := Vector2i(x, z)
			if not grid.has(cell):
				grid[cell] = []
			grid[cell].append(value)


func _static_ground_clear(at: Vector2, radius: float) -> bool:
	if market.blocks(at,radius): return false
	var extent := Vector2.ONE * radius
	var low := _obstruction_cell(at - extent)
	var high := _obstruction_cell(at + extent)
	for x in range(low.x, high.x + 1):
		for z in range(low.y, high.y + 1):
			var cell := Vector2i(x,z)
			if obstruction_grid.has(cell):
				for room: Rect2 in obstruction_grid[cell]:
					if at.distance_squared_to(at.clamp(room.position, room.end)) < radius * radius:
						return false
			if parking_grid.has(cell):
				for space: Dictionary in parking_grid[cell]:
					var to_vehicle: Transform2D = space.world_to_vehicle
					var half_size: Vector2 = space.half_size
					var outside := ((to_vehicle * at).abs() - half_size).max(Vector2.ZERO)
					if outside.length_squared() < radius * radius:
						return false
	return not (wenming.blocks_door_leaf(at, radius) or labor_market.blocks_closed_hall(at, radius))


func _ground_height(at: Vector2) -> float:
	var labor_y := labor_market.ground_height(at)
	if labor_y >= 0.0:
		return labor_y
	var expansion_y := Layout.expansion_ground_height(at)
	if expansion_y >= 0.0:
		return expansion_y
	if Layout.SCHOOL_LINK.has_point(at):
		return .15
	if at.x >= Layout.WEST_SCHOOL_LEFT and at.x < Layout.WEST_SCHOOL_RIGHT and at.y < Layout.SHOPFRONT_LINE:
		if at.y < Layout.SCHOOL_REAR:
			return .15
		var arc := Vector2(WestDistrict.CORNER_CX,WestDistrict.CORNER_CZ)
		if at.x < arc.x and at.y > arc.y and arc.distance_to(at)>WestDistrict.R_CORNER:
			return .15
		if at.x >= Layout.SCHOOL_ENTRY.x and at.x <= Layout.SCHOOL_ENTRY.y:
			return .175
		return .19
	if at.x >= Layout.DISTRICT_EDGE:
		return district.ground_height(at)
	if at.x >= Layout.WEST_ROAD_WEST and at.x <= Layout.WEST_ROAD_EAST:
		return 0.018
	var park_y := west_district.park_ground_height(at)
	if park_y >= 0.0:
		return park_y
	if at.y >= Layout.RIVER_NORTH_EDGE - 0.15:
		var wm_y := wenming.ground_height(at)
		if wm_y > 0.0:
			return wm_y
	var on_paving := at.y > Layout.ROAD_SOUTH_EDGE or (
		at.y > Layout.SIDEWALK_BACK_EDGE and at.y < Layout.ROAD_NORTH_EDGE
		and absf(at.x) > Layout.DRIVEWAY_HALF_WIDTH
	) or (at.x < Layout.WEST_SCHOOL_LEFT + 0.05 and at.y < Layout.ROAD_NORTH_EDGE)
	if on_paving:
		return buildings.pavement_height(at)
	if at.y < Layout.SIDEWALK_BACK_EDGE and at.y >= Layout.SHOPFRONT_LINE-1.48 and absf(at.x)>5.:
		if at.x >= Layout.WEST_BAYS.front()[0] and at.x <= Layout.EAST_BAYS.back()[1]:
			return .15
	if at.y >= -28. and at.y < -18.2 and absf(at.x)<45.:
		if Rect2(-32.75,-22.15,11.1,3.4).has_point(at):
			return .131
		return .086 if at.y < -24.95 else .078
	return 0.07 if at.y < 0.0 else 0.018


func _update_view() -> void:
	actor.position = Vector3(ground_point.x, _ground_height(ground_point), ground_point.y)
	var focus := actor.position + Vector3(0, CAMERA_FOCUS_HEIGHT, 0)
	var offset := CAMERA_OFFSET / Layout.CITY_SCALE
	var east_cutaway_target := focus
	var starlight_profile := _starlight_profile(ground_point)
	var district_view := starlight_profile.x
	var starlight_view := starlight_profile.y
	# From the 45-degree game camera this reaches the opposite portal and façades.
	# Draw the farther street grid only as the camera leaves the pedestrian district.
	var view_distance := lerpf(STREET_CAMERA_FAR, STARLIGHT_CAMERA_FAR, district_view)
	if not is_equal_approx(camera.far, view_distance):
		camera.far = view_distance
	offset = offset.lerp(STARLIGHT_CAMERA_OFFSET / Layout.CITY_SCALE, starlight_view)
	focus.x = lerpf(focus.x, Layout.NIGHTLIFE_CENTER_X, 0.22 * district_view)
	var frontage := _south_front_camera_weight(Layout.LUXURY_GATE_FORECOURT.grow_individual(0.0, 0.0, 0.0, 1.6))
	frontage = maxf(frontage, _south_front_camera_weight(Layout.FACTORY_GATE_APRON) * 0.67)
	offset = offset.lerp(SOUTH_FRONT_CAMERA_OFFSET / Layout.CITY_SCALE, frontage)
	# Stay on the courtyard side of the shop backs when walking along the inner lane.
	var yard_gap := Layout.REAR_WALL_LINE - ground_point.y
	var yard_x := absf(ground_point.x)
	if yard_gap > 0. and yard_gap < 6.6 and yard_x > 3.4 and yard_x < 48.:
		var yard_weight := smoothstep(3.4, 5., yard_x) * (1.-smoothstep(45.,48.,yard_x))
		yard_weight *= 1.-smoothstep(5.,6.6,yard_gap)
		var reach := clampf(yard_gap-.54,.24,CAMERA_REACH)
		offset = offset.lerp(Vector3(0., minf(5.6,3.9+reach*.42),reach),yard_weight)
	# Pull in before reaching the facing buildings, below the crossing wires.
	var lane_x := smoothstep(63., 67., ground_point.x) * (1. - smoothstep(82., 86., ground_point.x))
	if lane_x > 0.:
		for wall_z: float in [-12.1, -22.88]:
			var gap := wall_z - ground_point.y
			var blend := lane_x * smoothstep(.05, 1.42, gap) * (1. - smoothstep(4.5, 6.3, gap))
			var shoulder := smoothstep(1.5, 3., gap) if wall_z > -20. else 0.
			var lane_eye := Vector3(1.39 * shoulder, 3.04 - .59 * shoulder, clampf(gap - .49, 1.12, 4.31))
			offset = offset.lerp(lane_eye, blend)
			focus.y += .34 * blend
	if qiao_shop_walk_active and is_instance_valid(active_talker):
		focus += (active_talker.position - actor.position) * (0.5 * qiao_shop_camera_blend)
		var door := Layout.VILLAGE_SALON_FRONT
		var distance := Vector2(focus.x, focus.z).distance_to(door + Vector2(0.20, 0.10))
		var doorway_blend := 1.0 - smoothstep(0.32, 1.24, distance)
		var close_offset := SHOP_WALK_CAMERA_OFFSET.lerp(SHOP_DOOR_CAMERA_OFFSET, doorway_blend)
		offset = (CAMERA_OFFSET / Layout.CITY_SCALE).lerp(close_offset, qiao_shop_camera_blend)
		# Keep the storefront visible as the camera watches from the alley.
		east_cutaway_target = Vector3(focus.x, focus.y, maxf(focus.z, door.y + 0.32))
	var eye := focus - Vector3.UP * CAMERA_FOCUS_HEIGHT + offset
	focus.y += 2.15 * frontage + 1.43 * starlight_view
	if diner_view > 0.0 and not diner_door.is_zero_approx():
		var amount := smoothstep(0.,1.,diner_view)
		eye = eye.lerp(diner_door+Vector3(.18,.283,1.71),amount)
		focus = focus.lerp(diner_door+Vector3(0,-1.31,-2.72),amount)
	var entry := 1.-smoothstep(1.6,6.4,ground_point.distance_to(Layout.SITE))
	if entry>0:
		eye = eye.lerp(actor.position+Vector3(1.35,3.36,8.55),entry)
		focus = focus.lerp(actor.position+Vector3(-.7,2.32,-1.5),entry)
	camera.look_at_from_position(to_global(eye), to_global(focus), Vector3.UP)
	var revealing_east := district.update_cutaway(eye, east_cutaway_target)
	var revealing_wm := wenming.update_cutaway(eye, focus)
	var revealing_west := west_district.update_cutaway(eye, focus)
	var revealing_street := street.update_cutaway(eye, focus)
	var revealing := revealing_street or revealing_east or revealing_wm or revealing_west
	for zone in expansion_zones:
		var revealing_expansion := zone.update_cutaway(eye, focus)
		revealing = revealing or revealing_expansion
	if revealing != cutaway_shown:
		cutaway_shown = revealing
		ink_material.set_shader_parameter("cutaway_active", 1.0 if revealing else 0.0)
	_update_zone_culling()
	hud.show_location(Layout.location_name(ground_point))
	hud.minimap.set_player(ground_point)
	_update_world_time()
	_update_local_environment()
	var hall_inside := int(Layout.LABOR_HALL.grow(0.7).has_point(ground_point))
	if hall_inside != hall_access:
		hall_access = hall_inside
		labor_market.update_operations(dialogue.hour_of_day(), ground_point)


func _update_zone_culling(force: bool = false) -> void:
	var local_eye := to_local(camera.global_position)
	var cam_xz := Vector2(local_eye.x, local_eye.z)
	if not force and cam_xz.distance_squared_to(_last_zone_cull_pos) < 4.0:
		return
	_last_zone_cull_pos = cam_xz
	var reach := camera.far / scale.x + 16.0
	var reach_sq := reach * reach
	for zone: Node3D in zone_bounds:
		var rect: Rect2 = zone_bounds[zone]
		var closest := cam_xz.clamp(rect.position, rect.end)
		var want_visible := cam_xz.distance_squared_to(closest) <= reach_sq
		if zone.visible != want_visible:
			zone.visible = want_visible


func _update_world_time(force: bool = false) -> void:
	if dialogue == null:
		return
	var current := Vector2i(dialogue.day, floori(dialogue.minutes_of_day))
	if current == time_key and not force:
		return
	var hour := dialogue.hour_of_day()
	var night := _night_glow_at_period()
	var changed_period := dialogue.period != environment_period
	time_key = current
	var opening := Trade.is_open(dialogue.minutes_of_day) and not market.visible
	market.visible = Trade.is_open(dialogue.minutes_of_day)
	if opening and market.blocks(ground_point,1.2) and not _can_stand(ground_point):
		# A pitch can be occupied at the instant the vendor arrives.
		for x in [0.,.7,-.7,1.4,-1.4]:
			var exit_point := Vector2(ground_point.x+x,12.55)
			if _can_stand(exit_point):
				ground_point = exit_point
				_update_view()
				break
	for zone in geometry_zones:
		if changed_period or force:
			zone.set_night_lighting(night)
		zone.update_storefront_signs(hour, night)
	labor_market.update_operations(hour, ground_point)
	life.update_market_walkers(labor_market.hall_people.visible)
	buildings.update_shop_schedules(hour, night, clerks_by_name, active_talker)
	wenming.update_schedules(hour, 0.0, clerks_by_name, active_talker, force or changed_period, night)
	for key in ["StarlightGrill","StarlightClerk","StarlightBarista"] + Layout.RIVER_STALL_X.keys():
		clerks_by_name[key].visible = dialogue.is_profile_open(Interactions.PEOPLE[key])
	for guest: NPC in life.terrace_guests:
		var hours := Layout.shop_hours(life.terrace_guests[guest])
		guest.visible = Dialogue.is_open_at_hour(hour,hours.x,hours.y)
	life.update_hotpot_diners(wenming.is_shop_open("hotpot", hour), hour, dialogue.day, force)
	_update_local_environment()


func _update_local_environment() -> void:
	var influence := smoothstep(76.0, 85.4, ground_point.x) * (1.0 - smoothstep(-5.1, -0.8, ground_point.y))
	var step := roundi(influence * 24.0)
	var period_idx := dialogue.period if dialogue != null else 1
	if period_idx == environment_period and step == village_band:
		return
	village_band = step
	var village_light := float(step) / 24.0
	var sun_scale: float = [0.92, 1.00, 0.56, 0.26][period_idx]
	var sun_tint: Color = [Color("#d8e0e7"), daylight_color, Color("#e0b095"), Color("#8fa7c8")][period_idx]
	var sun_shadow_op: float = [.86, .92, 0.84, 0.40][period_idx]
	var amb_scale: float = [1.04, 1.00, 0.97, 1.72][period_idx]
	var amb_tint: Color = [Color("#a9b4c2"), daylight_ambient_color, Color("#867d89"), Color("#778ca9")][period_idx]
	var sky_scale: float = [0.94, 1.00, 0.58, 0.44][period_idx]
	var sky_top: Color = [Color("#4b5762"), Color(0.49, 0.57, 0.66), Color("#232b3f"), Color("#1c2838")][period_idx]
	var sky_hor: Color = [Color("#aab5bd"), Color("#d2c8b5"), Color("#7d5240"), Color("#2e4056")][period_idx]
	var ground_bot: Color = [Color("#363c43"), Color(0.32, 0.35, 0.37), Color("#1e1a1b"), Color("#17202c")][period_idx]
	var ground_hor: Color = [Color("#616973"), Color(0.52, 0.55, 0.57), Color("#463532"), Color("#273547")][period_idx]
	var fog_tint: Color = [Color("#a0acb6"), Color("#d1c7b2"), Color("#625964"), Color("#223145")][period_idx]
	var fog_energy: float = [0.82, 0.82, 0.66, 0.56][period_idx]
	var night_mix: float = [0.0, 0.0, 0.32, 1.0][period_idx]
	sky_light.light_energy = daylight_energy * sun_scale * (lerpf(1.0, 0.86, village_light) if period_idx == 3 else lerpf(1.0, 0.85, village_light))
	sky_light.light_color = sun_tint if period_idx == 3 else sun_tint.lerp(Color("#e1e4e8"), village_light * 0.45)
	ambient.ambient_light_energy = daylight_ambient_energy * amb_scale * (lerpf(1.0, 0.84, village_light) if period_idx == 3 else lerpf(1.0, 0.88, village_light))
	ambient.ambient_light_color = amb_tint if period_idx == 3 else amb_tint.lerp(Color("#bfc6d4"), village_light * 0.40)
	if period_idx == environment_period:
		return
	environment_period = period_idx
	sky_light.shadow_opacity = sun_shadow_op
	# Keep moonlight diffuse. Narrow lamps have their own capped, shadowless spill.
	sky_light.shadow_enabled = period_idx != 3
	sky_light.directional_shadow_max_distance = 26.0
	ambient.background_energy_multiplier = sky_scale
	sky_mat.sky_top_color = sky_top
	sky_mat.sky_horizon_color = sky_hor
	sky_mat.ground_bottom_color = ground_bot
	sky_mat.ground_horizon_color = ground_hor
	ambient.fog_light_color = fog_tint
	ambient.fog_light_energy = fog_energy
	ambient.glow_intensity = [0.45, 0.45, 0.56, 0.68][period_idx]
	ambient.glow_bloom = [0.18, 0.18, 0.22, 0.26][period_idx]
	if post_grade != null:
		post_grade.set_shader_parameter("night_mix", night_mix)


func _starlight_profile(at: Vector2) -> Vector2:
	var closest := at.clamp(STARLIGHT_CAMERA_AREA.position, STARLIGHT_CAMERA_AREA.end)
	var lateral := 1.0 - smoothstep(0.0, 15.0, at.distance_to(closest))
	var zoom := lateral * lerpf(0.32, 1.0, smoothstep(87.0, 116.0, at.y))
	return Vector2(lateral, zoom)


func _south_front_camera_weight(apron: Rect2) -> float:
	var closest := ground_point.clamp(apron.position, apron.end)
	return 1.0 - smoothstep(0.0, 3.0, ground_point.distance_to(closest))


func _night_glow_at_period() -> float:
	var period_idx := dialogue.period if dialogue != null else 1
	return [0.0, 0.0, 0.58, 1.0][period_idx]

func _service_point() -> Vector2:
	for point: Vector2 in SERVICES:
		if ground_point.distance_to(point)<2.5: return point
	return Vector2.INF

func _service(point: Vector2) -> void:
	var d := dialogue
	if point==EBIKE_SHOP:
		var price := d.progress.PRICES[2]
		var owned := d.progress.vehicle>=2
		d.service("捷达电动车","商贸街西口","电瓶车已购入，按 2 骑车。" if owned else "二手电瓶车 ¥%d。买车后可在 85同城或人才市场接外卖单。"%price)
		if not owned and d.cash>=price:
			d._option("购买电瓶车  ¥%d"%price,func():
				if d.progress.buy_vehicle(d,2):
					d.dismiss()
					hud.show_toast("已购入电瓶车，按 2 骑车")
			)
		d._option("离开",d.dismiss)
		d._focus_first()
	elif point==Layout.LODGING:
		d.toggle_phone()
		d.phone.show_tab(d.Phone.Section.RENT)
	elif point==Layout.LUNCH:
		d.talk_to({"id":"service","name":"盒饭摊主","place":"客运站工地","hello":"两荤一素，十二块一份。吃一份补 30 点饱食，也能带走。",
			"items":[["工地盒饭","1 份",12,"food",{}]]})
		d._generic_show_menu()
	elif point==Layout.HOSPITAL:
		hud.show_toast("健康 %.1f  ·  低于 80 时须到急诊留院一天。"%d.progress.health)
	else:
		_site_menu(point==Layout.SITE)

func _market_menu(pitch: int) -> void:
	var d := dialogue
	var kind: int = market.KINDS[pitch]
	if kind>=0:
		d.service(market.TITLES[pitch],"商贸街南侧   ·   18:00–22:00","看看有什么喜欢的，晚上十点收摊。")
		d.person.items = Trade.selection(pitch,kind)
		d._add_item_menu_options(_market_purchase.bind(pitch))
	elif actor.ride_mode!=Actor.RideMode.FOOT:
		d.service("空摊位","商贸街夜市","先下车，再来摆摊。")
		d._option("下车摆摊",func():
			d.dismiss()
			_toggle_vehicle(actor.ride_mode)
			if actor.ride_mode==Actor.RideMode.FOOT: _market_menu(pitch))
	else:
		var items := Trade.stock(d)
		if not items.is_empty():
			d.prompt.hide()
			d.shade.show()
			d.stall_panel.open(items,stamina)
			return
		d.service("空摊位","商贸街南侧   ·   18:00–22:00","还没有能卖的货。去拼夕夕买些食品、百货或短袖，购物车里能加数量。穿在身上的衣服会留给自己。")
		d._option("打开拼夕夕进货",func():
			d.dismiss()
			d.toggle_phone()
			d.phone.open_app(d.Phone.App.PIN))
	d._option("离开",d.dismiss)
	d._focus_first()

func _market_purchase(item: Array, pitch: int) -> void:
	var d := dialogue
	d._clear_options()
	var product: String = item[0]
	d.line.text = "%s 已放入背包，花费 ¥%d。"%[product,item[2]]
	if item[3]=="outfit":
		d._option("现在穿上",func():
			d._equip_outfit(product)
			d.dismiss())
	elif item[3] in ["food","drink"]:
		var food := d.hunger_restore_for(product,item[3])
		d._option(("现在喝" if item[3]=="drink" else "趁热吃")+"   ·   饱食 +%d"%food,func():
			if d._consume_item(product): d.food_eaten.emit(product,food)
			d.dismiss())
	d._option("继续挑选",_market_menu.bind(pitch))
	d._option("离开",d.dismiss)
	d._focus_first()

func _start_stall(item: Array, price: int, duration: float) -> void:
	var d := dialogue
	var pitch := market.nearby(ground_point)
	if not d.stall_panel.visible or d.transitioning or pitch<0 or market.KINDS[pitch]>=0: return
	if d.progress.sick() or item not in Trade.stock(d): return
	var sale := Trade.quote(d,item,price,duration)
	if sale.is_empty() or sale.stamina>stamina: return
	var start := d.time_text()
	d.dismiss()
	d.transitioning = true
	hud.hide()
	await market.play(self,pitch,sale)
	stamina = maxf(0,stamina-sale.stamina)
	stamina_exhausted = stamina<=0
	Trade.settle(d,sale)
	d.transitioning = false
	hud.show()
	_sync_vitals_ui()
	_update_view()
	d.service("夜市收摊","商贸街南侧   ·   "+start+" — "+d.time_text(),
		"%s　单价 ¥%d　售出 %d 件　剩余 %d 件\n收款 ¥%d　进货成本 ¥%d　净收益 ¥%d"%[item[0],price,sale.sold,sale.remaining,sale.gross,sale.gross-sale.profit,sale.profit])
	d._option("收好钱离开" if sale.sold else "收好货离开",d.dismiss)
	d._focus_first()

func _site_menu(on_site: bool, skilled := false) -> void:
	var d := dialogue
	var p := d.progress
	if p.site_day!=d.day:
		p.site_day = d.day
		p.site_shifts = 0
	if not on_site:
		d.service("今日招工","建设北路","建设北路向西过路口，客运站工地 08:00—14:00 日结。小工保底 ¥100，每组另加 ¥10。做满六班可接技能工，保底 ¥200，每组另加 ¥20。")
		d._option("外卖骑手  ·  ¥10–30 / 单",func():
			d.dismiss()
			d.toggle_phone()
			d.phone.rider_orders()
		)
		d._option("查看地图",func(): d.dismiss(); _open_map())
		d._option("离开",d.dismiss)
		d._focus_first()
		return
	if d.dialogue.visible: d.dismiss()
	d.shade.modulate.a = 1.
	d.shade.show()
	d.site_panel.open([_site_offer(false),_site_offer(true)],skilled)

func _select_shift(skilled: bool, automatic: bool) -> void:
	if automatic: _auto_shift(skilled)
	else: _start_shift(skilled)

func _shift_blocker(skilled: bool, automatic: bool) -> String:
	var p := dialogue.progress
	if p.sick(): return "请先就医"
	if dialogue.minutes_of_day<480 or dialogue.minutes_of_day>=840: return "不在招工时段"
	if p.site_shifts>=2: return "今天已做满两班"
	if skilled and p.labor_shifts<6: return "小工还差 %d 班"%(6-p.labor_shifts)
	if stamina<p.SITE_STAMINA: return "体力不足"
	if automatic:
		var best := p.site_best[int(skilled)]
		if best.y<=0: return "暂无纪录"
		if dialogue.minutes_of_day+best.y>840: return "剩余工时不足"
	return ""

func _points(amount: float) -> String:
	return ("%.2f"%amount).trim_suffix("0").trim_suffix("0").trim_suffix(".")

func _site_offer(skilled: bool) -> Dictionary:
	var p := dialogue.progress
	var best := p.site_best[int(skilled)]
	var available := clampf(840-dialogue.minutes_of_day,0.,240.)
	var base := p.site_pay(skilled,0)
	var costs := ["≥ 80","−%d"%p.SITE_STAMINA,"−%d"%p.PHYSICAL_HYGIENE,"最多 −"+_points(p.food_cost(available))]
	return {"base":base,"bonus":p.site_pay(skilled,1)-base,"costs":costs,
		"record":{"pay":p.site_pay(skilled,best.x),"minutes":best.y} if best.y>0 else {},
		"requirement":"木工 / 瓦工" if skilled else "零基础 · 每车 2 组",
		"reason":_shift_blocker(skilled,false),"auto_reason":_shift_blocker(skilled,true)}

func _can_start_shift(skilled: bool, automatic := false) -> bool:
	return shift==null and dialogue.site_panel.visible and dialogue.progress.site_day==dialogue.day and _shift_blocker(skilled,automatic).is_empty()

func _auto_shift(skilled: bool) -> void:
	if not _can_start_shift(skilled,true): return
	# Automatic work is a single transaction at the gate. Leave the world and camera untouched.
	var best := dialogue.progress.site_best[int(skilled)]
	dialogue.dismiss()
	_pay_shift(skilled,best.x,best.y,true)

func _start_shift(skilled: bool) -> void:
	if not _can_start_shift(skilled): return
	dialogue.dismiss()
	hud.hide()
	pack_before_shift = actor.backpack_root.visible
	actor.backpack_root.hide()
	shift = Shift.new()
	work_layer.add_child(shift)
	shift.settled.connect(_settle_shift)
	if not skilled:
		rented_shared_bike = false
		actor.set_ride_mode(Actor.RideMode.FOOT)
		shift.yard = work_yard
		# The cart course uses metre-based stops, grips and camera paths.
		scale = Vector3.ONE
		actor.scale = Vector3.ONE
		work_yard.enter(actor,camera)
		_update_zone_culling(true)
	shift.start(skilled,minf(60,(840-dialogue.minutes_of_day)/4))

func _settle_shift(skilled: bool, count: int, minutes: int) -> void:
	actor.backpack_root.visible = pack_before_shift
	if not skilled:
		work_yard.leave()
		scale = Layout.CITY_SCALE
		actor.scale = Vector3.ONE / Layout.CITY_SCALE
		_update_view()
	shift = null
	hud.show()
	if minutes==0: return
	_pay_shift(skilled,count,minutes,false)

func _pay_shift(skilled: bool, count: int, minutes: int, automatic: bool) -> void:
	var d := dialogue
	var p := d.progress
	var duration := minf(minutes,840-d.minutes_of_day)
	var pay := p.site_pay(skilled,count)
	var base := p.site_pay(skilled,0)
	var before := Vector4(p.health,stamina,p.hygiene,hunger)
	stamina = maxf(0,stamina-p.SITE_STAMINA)
	stamina_exhausted = stamina<=0
	d.advance_minutes(duration)
	p.site_shifts += 1
	p.work(d,{"pay":pay,"minutes":ceili(duration),"physical":true})
	d.cash += pay
	var result := "%s%s　·　工资 +¥%d（保底 %d + %d 组奖励 %d）\n用时 %s 分钟，收工 %s" % [
		"自动打工 · " if automatic else "", "技能工" if skilled else "搬砖小工",pay,base,count,pay-base,_points(duration),d.time_text()]
	if not automatic and p.remember_shift(skilled,count,ceili(duration)):
		result += "  ·  新纪录，已可自动打工"
	if not skilled:
		p.labor_shifts += 1
		if p.labor_shifts==6: result += "  ·  已解锁木工 / 瓦工！"
	_sync_vitals_ui()
	var loss := before-Vector4(p.health,stamina,p.hygiene,hunger)
	result += "\n体能 −%s　饱食度 −%s　整洁 −%s"%[_points(loss.y),_points(loss.w),_points(loss.z)]
	if loss.x>0: result += "　健康 −"+_points(loss.x)
	d._add_note("第%d天  工地日结  "%d.day+result)
	d._show_balance()
	if p.sick():
		_admit()
		return
	d.service("日结工资","客运站工地",result)
	d._option("返回打工面板",_site_menu.bind(true,skilled))
	d._option("离开",d.dismiss)
	d._focus_first()

func _admit() -> void:
	var d := dialogue
	d.dismiss()
	hud.minimap.set_expanded(false)
	d.admitted = true
	d.service("兴华医院","急诊","健康低于 80，暂时不能参加其他活动。前往医院治疗并留院休息 24 小时，住院期间提供餐食。")
	d._option("前往医院并住院一天",_treatment)
	d._focus_first()

func _treatment() -> void:
	var d := dialogue
	if not d.admitted: return
	d.admitted = false
	d.dismiss()
	ground_point = Layout.HOSPITAL
	actor.set_ride_mode(Actor.RideMode.FOOT)
	rented_shared_bike = false
	hunger = 100
	_sync_vitals_ui()
	d.advance_minutes(1440)
	d.progress.health = 100
	d.progress.wash()
	hunger = 80
	stamina = _current_max_stamina()
	stamina_exhausted = false
	_sync_vitals_ui()
	_update_view()
	d._add_note("第%d天  已在兴华医院留院一天，健康恢复。"%d.day)
	hud.show_toast("已出院  ·  休息 24 小时，健康恢复至 100")
