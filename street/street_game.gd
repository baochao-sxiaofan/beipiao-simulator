extends Node3D

const Layout = preload("res://street/street_layout.gd")
const Frontages = preload("res://street/street_frontages.gd")
const Furniture = preload("res://street/street_furniture.gd")
const Actor = preload("res://street/street_actor.gd")
const StreetHud = preload("res://street/street_hud.gd")
const StreetLife = preload("res://street/street_life.gd")
const EastDistrict = preload("res://street/street_east_district.gd")
const WenmingRoad = preload("res://street/street_wenming_road.gd")
const WestDistrict = preload("res://street/street_west_district.gd")
const Dialogue = preload("res://street/street_dialogue.gd")
const Interactions = preload("res://street/street_interactions.gd")
const NPC = preload("res://street/street_npc.gd")

const BODY_RADIUS := 0.21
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

@onready var buildings := $Frontages as Frontages
@onready var street := $Roadside as Furniture
@onready var life := $StreetLife as StreetLife
@onready var district := $EastDistrict as EastDistrict
@onready var wenming := $WenmingRoad as WenmingRoad
@onready var west_district := $WestDistrict as WestDistrict
@onready var actor := $Walker as Actor
@onready var camera := $FollowCamera as Camera3D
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
var room_bounds: Array[Rect2] = []
var ink_material: ShaderMaterial
var cutaway_shown := false
var dialogue: Dialogue
var talkers: Array[NPC] = []
var clerks_by_name: Dictionary = {}
var door_profiles: Array[Dictionary] = []
var active_talker: NPC
var active_talker_yaw := 0.0
var qiao_shop_walk_active := false
var qiao_shop_camera_blend := 0.0
var hunger := 80.0
var stamina := 105.0
var stamina_exhausted := false
var rented_shared_bike := false


func _ready() -> void:
	sky_res.sky_material = sky_mat
	ambient.sky = sky_res
	($WorldEnvironment as WorldEnvironment).environment = ambient
	ink_material = depth_ink.mesh.surface_get_material(0).duplicate() as ShaderMaterial
	depth_ink.material_override = ink_material
	room_bounds.append_array(buildings.obstruction)
	room_bounds.append_array(street.obstruction)
	room_bounds.append_array(district.obstruction)
	room_bounds.append_array(wenming.obstruction)
	room_bounds.append_array(west_district.obstruction)
	life.populate(street, _static_ground_clear, _ground_height)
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
	dialogue = Dialogue.new()
	dialogue.name = "StreetDialogue"
	hud.add_child(dialogue)
	dialogue.talk_requested.connect(_try_talk)
	dialogue.dialogue_closed.connect(_on_dialogue_closed)
	dialogue.time_changed.connect(_on_time_changed)
	dialogue.outfit_changed.connect(_on_outfit_changed)
	dialogue.food_eaten.connect(_on_food_eaten)
	dialogue.hunger_shifted.connect(_on_hunger_shifted)
	dialogue.qiao_overnight_walk = _walk_into_qiao_shop
	var init_night_glow := _night_glow_at_period()
	buildings.update_shop_schedules(dialogue.hour_of_day(), init_night_glow, clerks_by_name, null)
	wenming.update_schedules(dialogue.hour_of_day(), 0.0, clerks_by_name, null, true, init_night_glow)
	life.update_hotpot_diners(wenming.is_shop_open("hotpot", dialogue.hour_of_day()), dialogue.hour_of_day(), dialogue.day, true)
	actor.rotation.y = PI - 0.45
	actor.reset_pose()
	stamina = _current_max_stamina()
	_sync_vitals_ui()
	_update_view()
	_update_interaction_prompt()


func _physics_process(delta: float) -> void:
	if not qiao_shop_walk_active:
		_step_player(delta)
	if not dialogue.is_open():
		dialogue.advance_minutes(delta * 1.5)
	var cur_night_glow := _night_glow_at_period()
	var hour := dialogue.hour_of_day()
	for zone in [buildings, district, wenming, west_district]:
		zone.update_storefront_signs(hour, cur_night_glow)
	buildings.update_shop_schedules(hour, cur_night_glow, clerks_by_name, active_talker)
	wenming.update_schedules(hour, delta, clerks_by_name, active_talker, false, cur_night_glow)
	life.update_hotpot_diners(wenming.is_shop_open("hotpot", hour), hour, dialogue.day, false)
	life.step(delta, ground_point, BODY_RADIUS, camera)
	district.update_signals(Layout.signal_at(life.elapsed))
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
		_walk((sideways * keys.x + down * keys.y).normalized() * speed * delta)
	var motion := ground_point - start
	var actual_speed := motion.length() / maxf(delta, 0.0001)
	_update_vitals(delta, actual_speed > 0.12, sprinting and actual_speed > 2.5)
	actor.animate(motion, actual_speed, delta)
	if motion.length_squared() > 0.000001:
		_update_view()


func _current_max_stamina() -> float:
	return lerpf(STAMINA_MIN_CAP, STAMINA_MAX_CAP, clampf(hunger / HUNGER_MAX, 0.0, 1.0))


func _current_stamina_regen() -> float:
	# Fuller stomach = much faster stamina recovery (3/s when starving -> 24/s when full)
	return lerpf(3.0, 24.0, pow(clampf(hunger / HUNGER_MAX, 0.0, 1.0), 1.15))


func _update_vitals(delta: float, moving: bool, sprinting: bool) -> void:
	if not dialogue.is_open():
		var hunger_drain := 0.10
		if sprinting:
			hunger_drain = 0.72
		elif actor.ride_mode == Actor.RideMode.BICYCLE and moving:
			hunger_drain = 0.42
		elif actor.ride_mode == Actor.RideMode.EBIKE and moving:
			hunger_drain = 0.18
		elif moving:
			hunger_drain = 0.28
		hunger = clampf(hunger - hunger_drain * delta, 0.0, HUNGER_MAX)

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
	hud.update_vitals(hunger, stamina, max_stam, STAMINA_MAX_CAP, regen, stamina_exhausted, int(actor.ride_mode))
	dialogue.sync_vitals_display(hunger, max_stam)


func _on_food_eaten(item_name: String, restore: float) -> void:
	var old_max := _current_max_stamina()
	hunger = clampf(hunger + restore, 0.0, HUNGER_MAX)
	var new_max := _current_max_stamina()
	stamina = clampf(stamina + maxf(0.0, new_max - old_max) + restore * 0.35, 0.0, new_max)
	stamina_exhausted = false
	_sync_vitals_ui()
	hud.show_toast("享用了%s · 饱食 +%d（体力上限 %d）" % [item_name, roundi(restore), roundi(new_max)])


func _on_hunger_shifted(delta_hunger: float) -> void:
	hunger = clampf(hunger + delta_hunger, 12.0, HUNGER_MAX)
	stamina = minf(stamina, _current_max_stamina())
	_sync_vitals_ui()


func _toggle_vehicle(target_mode: Actor.RideMode) -> void:
	if qiao_shop_walk_active or dialogue.is_open():
		return
	var was_rented := rented_shared_bike
	var next_mode := Actor.RideMode.FOOT if actor.ride_mode == target_mode else target_mode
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
	if dialogue.is_open() and event.is_action_pressed(&"ui_cancel"):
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


func _update_interaction_prompt() -> void:
	hud.show_movement_controls(not dialogue.is_open())
	if dialogue.is_open():
		dialogue.show_prompt("")
		return
	var nearby := _nearby_talker()
	if nearby != null:
		var profile: Dictionary = Interactions.PEOPLE[String(nearby.name)]
		var is_open_now := dialogue.is_profile_open(profile)
		var anchor: Vector3 = profile.door_point if profile.has("door_point") else (nearby.global_position + Vector3.UP * 1.92)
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
		var anchor: Vector3 = door_prof.door_point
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
		var anchor := Vector3(bp.x, 1.38, bp.y)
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
	if dialogue.is_open():
		return
	var nearby := _nearby_talker()
	if nearby != null:
		var profile: Dictionary = Interactions.PEOPLE[String(nearby.name)]
		var facing := nearby.position - actor.position
		actor.rotation.y = atan2(facing.x, facing.z)
		active_talker = nearby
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
		actor.rotation.y = atan2(facing.x, facing.z)
		dialogue.talk_to(door_prof)
		_update_interaction_prompt()
		return
	var near_bike := _nearby_shared_bike()
	if not near_bike.is_empty():
		var brand := String(near_bike.get("brand", "共享单车"))
		if dialogue.cash < SHARED_BIKE_COST:
			hud.show_toast("现金不足，扫码骑%s需要 ¥%d" % [brand, SHARED_BIKE_COST])
			return
		dialogue.cash -= SHARED_BIKE_COST
		dialogue._show_balance()
		rented_shared_bike = true
		var style := String(near_bike.get("style", "hello"))
		actor.set_ride_mode(Actor.RideMode.BICYCLE, style)
		_sync_vitals_ui()
		_update_interaction_prompt()
		hud.show_toast("扫码成功（-¥%d）· 已骑上%s！按 1 下车还车" % [SHARED_BIKE_COST, brand])


func _on_dialogue_closed() -> void:
	if active_talker != null:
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


func _on_time_changed(day_idx: int, _period: int) -> void:
	life.update_hotpot_diners(wenming.is_shop_open("hotpot", dialogue.hour_of_day()), dialogue.hour_of_day(), day_idx, true)
	_update_view()


func _on_outfit_changed(shirt: Color, pants: Color) -> void:
	actor.set_outfit_colors(shirt, pants)


func _movement_input() -> Vector2:
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")
	var up := Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")
	var down := Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")
	return Vector2(int(right) - int(left), int(down) - int(up)).normalized()


func _walk(motion: Vector2) -> void:
	var steps := maxi(1, ceili(motion.length() / 0.14))
	var step := motion / float(steps)
	for i in range(steps):
		var x_move := ground_point + Vector2(step.x, 0)
		if _can_stand(x_move):
			ground_point = x_move
		var z_move := ground_point + Vector2(0, step.y)
		if _can_stand(z_move):
			ground_point = z_move


func _can_stand(at: Vector2) -> bool:
	return (Layout.playable(at, BODY_RADIUS) and _static_ground_clear(at, BODY_RADIUS)
		and not life.blocks_staff(at, BODY_RADIUS) and not life.blocks_walkers(at, BODY_RADIUS)
		and not life.blocks_traffic(at, BODY_RADIUS))


func _static_ground_clear(at: Vector2, radius: float) -> bool:
	for room in room_bounds:
		var closest := at.clamp(room.position, room.end)
		if at.distance_squared_to(closest) < radius * radius:
			return false
	return not street.blocks_parked_vehicle(at, radius) and not west_district.blocks_parked_vehicle(at, radius)


func _ground_height(at: Vector2) -> float:
	if at.x >= Layout.DISTRICT_EDGE:
		return district.ground_height(at)
	if at.x >= Layout.WEST_ROAD_WEST and at.x <= Layout.WEST_ROAD_EAST:
		return 0.018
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
	return 0.07 if at.y < 0.0 else 0.018


func _update_view() -> void:
	actor.position = Vector3(ground_point.x, _ground_height(ground_point), ground_point.y)
	var focus := actor.position + Vector3(0, CAMERA_FOCUS_HEIGHT, 0)
	var offset := CAMERA_OFFSET
	var east_cutaway_target := focus
	if qiao_shop_walk_active and is_instance_valid(active_talker):
		focus += (active_talker.position - actor.position) * (0.5 * qiao_shop_camera_blend)
		var door := Layout.VILLAGE_SALON_FRONT
		var distance := Vector2(focus.x, focus.z).distance_to(door + Vector2(0.20, 0.10))
		var doorway_blend := 1.0 - smoothstep(0.32, 1.24, distance)
		var close_offset := SHOP_WALK_CAMERA_OFFSET.lerp(SHOP_DOOR_CAMERA_OFFSET, doorway_blend)
		offset = CAMERA_OFFSET.lerp(close_offset, qiao_shop_camera_blend)
		# Keep the storefront visible as the camera watches from the alley.
		east_cutaway_target = Vector3(focus.x, focus.y, maxf(focus.z, door.y + 0.32))
	camera.position = focus - Vector3.UP * CAMERA_FOCUS_HEIGHT + offset
	camera.look_at(focus, Vector3.UP)
	var revealing := buildings.update_cutaway(camera.position, focus)
	var revealing_east := district.update_cutaway(camera.position, east_cutaway_target)
	var revealing_wm := wenming.update_cutaway(camera.position, focus)
	var revealing_west := west_district.update_cutaway(camera.position, focus)
	revealing = revealing or revealing_east or revealing_wm or revealing_west
	if revealing != cutaway_shown:
		cutaway_shown = revealing
		ink_material.set_shader_parameter("cutaway_active", 1.0 if revealing else 0.0)
	hud.show_location(Layout.location_name(ground_point))
	var village_light := smoothstep(76.0, 85.4, ground_point.x) * (1.0 - smoothstep(-5.1, -0.8, ground_point.y))
	var period_idx := dialogue.period if dialogue != null else 1
	var sun_scale: float = [0.92, 1.00, 0.56, 0.26][period_idx]
	var sun_tint: Color = [Color("#cfc0a6"), daylight_color, Color("#d47e49"), Color("#8fa7c8")][period_idx]
	var sun_shadow_op: float = [1.0, 1.0, 0.88, 0.40][period_idx]
	var amb_scale: float = [1.04, 1.00, 0.86, 1.05][period_idx]
	var amb_tint: Color = [Color("#9b9380"), daylight_ambient_color, Color("#6e5f6a"), Color("#5c7292")][period_idx]
	var sky_scale: float = [0.94, 1.00, 0.58, 0.44][period_idx]
	var sky_top: Color = [Color("#4b5762"), Color(0.36, 0.35, 0.31), Color("#232b3f"), Color("#1c2838")][period_idx]
	var sky_hor: Color = [Color("#87806e"), Color(0.56, 0.50, 0.40), Color("#7d5240"), Color("#2e4056")][period_idx]
	var ground_bot: Color = [Color("#393730"), Color(0.24, 0.22, 0.19), Color("#1e1a1b"), Color("#17202c")][period_idx]
	var ground_hor: Color = [Color("#6e6756"), Color(0.46, 0.41, 0.33), Color("#463532"), Color("#273547")][period_idx]
	var fog_tint: Color = [Color("#8c8674"), Color("#877c61"), Color("#544345"), Color("#223145")][period_idx]
	var fog_energy: float = [0.82, 0.82, 0.66, 0.56][period_idx]
	var night_glow := _night_glow_at_period()
	var night_mix: float = [0.0, 0.0, 0.32, 1.0][period_idx]
	sky_light.light_energy = daylight_energy * sun_scale * (lerpf(1.0, 0.86, village_light) if period_idx == 3 else lerpf(1.0, 0.85, village_light))
	sky_light.light_color = sun_tint if period_idx == 3 else sun_tint.lerp(Color("#e5cbb6"), village_light * 0.45)
	sky_light.shadow_opacity = sun_shadow_op
	ambient.ambient_light_energy = daylight_ambient_energy * amb_scale * (lerpf(1.0, 0.84, village_light) if period_idx == 3 else lerpf(1.0, 0.88, village_light))
	ambient.ambient_light_color = amb_tint if period_idx == 3 else amb_tint.lerp(Color("#bfc6d4"), village_light * 0.40)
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
	for zone in [buildings, street, district, wenming, west_district]:
		zone.set_night_lighting(night_glow)
		zone.update_storefront_signs(dialogue.hour_of_day(), night_glow)
	buildings.update_shop_schedules(dialogue.hour_of_day(), night_glow, clerks_by_name, active_talker)
	wenming.update_schedules(dialogue.hour_of_day(), 0.0, clerks_by_name, active_talker, true, night_glow)


func _night_glow_at_period() -> float:
	var period_idx := dialogue.period if dialogue != null else 1
	return [0.0, 0.0, 0.58, 1.0][period_idx]
