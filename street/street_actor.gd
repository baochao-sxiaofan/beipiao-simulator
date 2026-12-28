extends Node3D

const Surface = preload("res://street/graphite_surface.gdshader")
const Patina = preload("res://street/textures/painted-patina.png")
const CharacterInk = preload("res://street/character_ink.gdshader")
const Avatar = preload("res://street/street_avatar.gd")
const PlayerVehicles = preload("res://street/street_player_vehicles.gd")

enum RideMode { FOOT, BICYCLE, EBIKE }

# (pelvis pitch, torso pitch, pelvis bank) for braced and active contact poses.
const BICYCLE_SEATED := [Vector3(0.045, 0.258, 0.024), Vector3(0.070, 0.313, 0.0)]
const EBIKE_SEATED := [Vector3(0.028, 0.161, 0.033), Vector3(0.042, 0.206, 0.0)]

const HIP_HEIGHT := 0.925
const THIGH := 0.433
const SHIN := 0.421
const UPPER_ARM := 0.265
const FOREARM := 0.247
const ANKLE_HEIGHT := 0.078
const TOE_REACH := 0.171
const HEEL_REACH := 0.067
const RUN_CADENCE := 1.67
const WALK_CONTACT := 0.61
const RUN_CONTACT := 0.265
const TORSO_CLOTH := "#7e6554"
const WOVEN_MATERIALS := ["jacket", "pants", "skirt", "apron", "bag", "bag_front"]

var avatar_model := Avatar.Model.MAN_3
var arm_clearance := 0.0
var avatar_age := Avatar.Age.YOUNG_ADULT
var avatar: Avatar
var player_rig := true
var backpack_root: Node3D
var harness: Node3D
var thick_outerwear := false
var padded_coat := false

var wears_backpack := true
var short_sleeves := false
var rolled_sleeves := true
var wears_skirt := false
var young_woman := false
var shoe_length_scale := 1.0
var shoe_width_scale := 1.0
var jacket_textile := 1
var face_shape := Vector3.ONE
var hair_part := -0.32
var wardrobe: Dictionary
var body: Node3D
var head: Node3D
var hips: Array[Node3D] = []
var knees: Array[Node3D] = []
var feet: Array[Node3D] = []
var shoulders: Array[Node3D] = []
var elbows: Array[Node3D] = []
var trouser_skins: Array[Skeleton3D] = []
var sleeve_skins: Array[Skeleton3D] = []
var phase := 0.0
var idle_time := 0.0
var idle_phase := 0.0
var turn_lean := 0.0
var stride_weight := 0.0
var run_weight := 0.0
var gait_speed := 0.0
var torso_euler := Vector3.ZERO
var ride_mode := RideMode.FOOT
var vehicles: PlayerVehicles
var ride_steer := 0.0
var ride_move_blend := 0.0
var covered_leg_ink: ShaderMaterial
static var contour: ShaderMaterial


func _palette() -> Dictionary:
	return {
		"jacket": TORSO_CLOTH, "jacket_seam": "#51483e", "lining": "#938778", "thread": "#ad9780",
		"pants": "#586673", "denim_seam": "#414750", "shoes": "#4b433b", "sole": "#332f2c",
		"shoe_edge": "#9a8d7a", "shoe_lace": "#b4a68e",
		"skin": "#ad9079", "skin_shade": "#826551", "lips": "#84675c", "lower_lip": "#a08072",
		"hair": "#403632", "hair_light": "#5a4a41", "eyes": "#443830", "eyelid": "#695346", "sclera": "#b7ab9c",
		"bag": "#83775d", "bag_edge": "#514a3a", "bag_front": "#918268", "straps": "#5c5241",
		"bag_patch": "#a68e73", "hardware": "#a19887",
		"stitch": "#8b7a67"
	}


func _ready() -> void:
	player_rig = player_rig and avatar_model in [Avatar.Model.MAN_3, Avatar.Model.PLAYER_H35]
	# Leave room for the overshirt and the two wrap aprons when arms swing.
	match avatar_model:
		Avatar.Model.QIAO_YA: arm_clearance = .24
		Avatar.Model.SUN_WENWEN: arm_clearance = .20
		Avatar.Model.YANG_ZIWEN: arm_clearance = .13
		Avatar.Model.SHEN_QINGHE: arm_clearance = .055
	idle_phase = fposmod(absf(float(name.hash())) * 0.00137, TAU)
	if contour == null:
		contour = ShaderMaterial.new()
		contour.shader = CharacterInk
	if wears_skirt:
		covered_leg_ink = contour.duplicate() as ShaderMaterial
	var palette := _palette()
	for key in palette:
		var material := ShaderMaterial.new()
		material.shader = Surface
		material.set_shader_parameter("patina_texture", Patina)
		material.set_shader_parameter("tint", Color(palette[key]))
		material.set_shader_parameter("finish", 13 if key in ["skin", "leg_skin", "skin_shade", "lips", "lower_lip", "sclera"] else 6)
		material.set_shader_parameter("local_patina", true)
		material.set_shader_parameter("vertex_tone", true)
		material.set_shader_parameter("garment_weave", key in WOVEN_MATERIALS)
		if key == "jacket":
			material.set_shader_parameter("textile", jacket_textile)
		elif key in ["bag", "bag_front", "straps", "bag_edge", "apron", "skirt"]:
			material.set_shader_parameter("textile", 1)
		elif key == "pants":
			material.set_shader_parameter("textile", 2)
		material.set_shader_parameter("grain", 0.13 if key == "skin" else 0.18)
		wardrobe[key] = material

	body = _joint(self, "PelvisAndTorso", Vector3.ZERO)
	_attach_avatar(palette)
	if avatar != null:
		if player_rig: clothing.attach(avatar)
		_build_driver_joints()
		if wears_backpack:
			_build_backpack()
		_add_character_fill()
		reset_pose()
	else:
		_build_torso()
		_build_head()
		for side_sign in [-1.0, 1.0]:
			_build_arm(float(side_sign))
			_build_leg(float(side_sign))
		_add_character_fill()
		reset_pose()


func _use_shadow_proxy() -> bool:
	return false


func _build_driver_joints() -> void:
	head = _joint(body, "Head", Vector3(0, 0.602, 0.011))
	head.scale = face_shape
	var shoulder_x := 0.172 if young_woman else 0.189
	var hip_x := 0.101 if young_woman else 0.094
	for side_sign in [-1.0, 1.0]:
		var side := float(side_sign)
		var shoulder := _joint(body, "Shoulder", Vector3(side * shoulder_x, 0.442, 0.006))
		var elbow := _joint(shoulder, "Elbow", Vector3(0, -UPPER_ARM, 0))
		shoulder.rotation.z = side * 0.112
		shoulders.append(shoulder)
		elbows.append(elbow)
		var hip := _joint(self, "Hip", Vector3(side * hip_x, HIP_HEIGHT, 0))
		var knee := _joint(hip, "Knee", Vector3(0, -THIGH, 0))
		var foot := _joint(knee, "Ankle", Vector3(0, -SHIN, 0))
		hips.append(hip)
		knees.append(knee)
		feet.append(foot)


func _attach_avatar(palette: Dictionary) -> void:
	var rig := Avatar.new()
	rig.name = "ImportedCharacter"
	rig.player_rig = player_rig
	add_child(rig)
	if not rig.setup(avatar_model, avatar_age, Color(palette.jacket), Color(palette.pants), HIP_HEIGHT, _use_shadow_proxy()):
		rig.queue_free()
		return
	avatar = rig


var clothing := preload("player_clothing.gd").new()

func equip_piece(slot: String, spec: Dictionary) -> void:
	if avatar == null: return
	if clothing.parts.is_empty(): clothing.attach(avatar)
	clothing.change(slot,spec)
	if slot=="上衣":
		thick_outerwear = spec.get("style","") in ["coat","knit","jacket","tee","puffer","long_down","shell","hoodie","wool","suit"]
		padded_coat = spec.get("style","") in ["puffer","long_down","shell"]
		if harness:
			harness.position = Vector3.ZERO
			harness.scale = Vector3.ONE
			if padded_coat: harness.scale = Vector3(1.06,1.064,1.82)
			elif not spec.is_empty(): harness.scale = Vector3(1.04,1.058,1.57)
	var key: String = {"上衣":"jacket","裤子":"pants","鞋子":"shoes"}[slot]
	wardrobe[key].set_shader_parameter("tint",Color(spec.get("color",_palette()[key])))


func _sync_avatar(hands: Avatar.Hands = Avatar.Hands.RELAXED, use_arm_angles: bool = true) -> void:
	if avatar != null:
		var arm_blend := 1.0 if use_arm_angles else stride_weight
		avatar.follow(body, head, feet, elbows, ANKLE_HEIGHT, FOREARM, body.position.y < 0.69,
			hands, arm_blend, run_weight * stride_weight * 0.82, torso_euler, [], [], (1.0-stride_weight) if player_rig else 0.0)


func set_ride_mode(mode: RideMode, bike_style: String = "default") -> void:
	if ride_mode != mode:
		ride_mode = mode
		ride_steer = 0.0
		ride_move_blend = 0.0
	if ride_mode != RideMode.FOOT and vehicles == null:
		vehicles = PlayerVehicles.new()
		vehicles.name = "PlayerVehicles"
		add_child(vehicles)
	if vehicles != null:
		vehicles.set_mode(int(mode))
		if ride_mode == RideMode.BICYCLE:
			vehicles.set_bicycle_style(bike_style)
	if ride_mode == RideMode.FOOT:
		reset_pose()
	else:
		_pose_riding(0.0, 0.016)


func reset_pose() -> void:
	phase = 0.0
	stride_weight = 0.0
	run_weight = 0.0
	gait_speed = 0.0
	torso_euler = Vector3.ZERO
	_pose()


func ride_controls(direction: Vector2, delta: float) -> Vector2:
	var target_yaw := rotation.y
	var steer_target := 0.0
	if not direction.is_zero_approx():
		var heading := atan2(direction.x, direction.y)
		steer_target = clampf(angle_difference(rotation.y, heading) * 2.2, -1.0, 1.0)
		var turn_rate := 8.5 if ride_mode == RideMode.BICYCLE else 9.5
		target_yaw = lerp_angle(rotation.y, heading, 1.0 - exp(-delta * turn_rate))
	return Vector2(target_yaw, lerpf(ride_steer, steer_target, 1.0 - exp(-delta * 10.0)))


func animate(direction: Vector2, speed: float, delta: float, resolve_ride_heading := true) -> void:
	idle_time += delta
	if ride_mode != RideMode.FOOT:
		gait_speed = move_toward(gait_speed, speed, delta * 30.0)
		if resolve_ride_heading:
			var control := ride_controls(direction if speed > 0.07 else Vector2.ZERO, delta)
			rotation.y = control.x
			ride_steer = control.y
		_pose_riding(gait_speed, delta)
		return
	gait_speed = move_toward(gait_speed, speed, delta * 25.0)
	stride_weight = move_toward(stride_weight, smoothstep(0.05, 1.07, speed), delta * 8.5)
	run_weight = move_toward(run_weight, smoothstep(2.72, 5.30, gait_speed), delta * 8.5)
	var bank_target := 0.0
	if speed > 0.07:
		var heading := atan2(direction.x, direction.y)
		var delta_yaw := angle_difference(rotation.y, heading)
		bank_target = clampf(delta_yaw * lerpf(0.28, 0.55, run_weight), -0.15, 0.15)
		var turn_rate := lerpf(11.0, 18.0, run_weight)
		rotation.y = lerp_angle(rotation.y, heading, 1.0 - exp(-delta * turn_rate))
	turn_lean = lerpf(turn_lean, bank_target, 1.0 - exp(-delta * 9.0))
	if gait_speed > 0.07:
		phase = fposmod(phase + delta * _cadence(), 1.0)
	_pose()


func _pose_riding(speed: float, delta: float) -> void:
	if vehicles == null:
		return
	var is_bike := ride_mode == RideMode.BICYCLE
	vehicles.step_vehicle(int(ride_mode), speed, ride_steer, delta)
	ride_move_blend = move_toward(ride_move_blend, 1.0 if speed > 0.25 else 0.0, delta * 6.5)
	var lean := vehicles.lean_angle
	var pedal_sway := sin(vehicles.crank_angle) * 0.016 * ride_move_blend if is_bike else 0.0
	var key: Vector3 = BICYCLE_SEATED[0].lerp(BICYCLE_SEATED[1], ride_move_blend) if is_bike \
		else EBIKE_SEATED[0].lerp(EBIKE_SEATED[1], ride_move_blend)
	var modeled_seat := vehicles.get_seat(int(ride_mode))
	var padding := -0.027 if is_bike else -0.018
	body.position = modeled_seat + Vector3(pedal_sway * 0.34 - (1.0 - ride_move_blend) * 0.023,
		padding, 0.033 if is_bike else 0.046)
	body.rotation = Vector3(key.x, vehicles.steer_angle * 0.087, lean + pedal_sway - key.z)
	torso_euler = Vector3(key.y, vehicles.steer_angle * 0.11, pedal_sway * 0.38)
	head.rotation = Vector3(-(torso_euler.x * 0.67 + body.rotation.x * 0.58),
		vehicles.steer_angle * 0.24, -(body.rotation.z * 0.50))
	if backpack_root != null and avatar != null:
		backpack_root.rotation = torso_euler * 0.62
		backpack_root.position = Vector3(0, 0.035, -0.018 + clampf(torso_euler.x, 0.0, 0.35) * 0.16)

	var pelvis_half_width := 0.101 if young_woman else 0.094
	var grips := vehicles.get_grip_targets(int(ride_mode))
	for i in range(2):
		var side := float(i * 2 - 1) # 0 = Right (-1), 1 = Left (+1)
		hips[i].position = body.transform * Vector3(side * pelvis_half_width, 0.0, 0.0)
		var ankle_target: Vector3
		var foot_pitch := 0.08
		if is_bike:
			var pedal_pt := vehicles.get_pedal_world_local(i)
			var on_pedal := pedal_pt + Vector3(0.0, ANKLE_HEIGHT + 0.012, -0.066)
			if i == 0:
				var on_ground := Vector3(-0.275, ANKLE_HEIGHT, -0.18)
				ankle_target = on_ground.lerp(on_pedal, ride_move_blend)
				foot_pitch = lerpf(0.0, 0.14 + cos(vehicles.crank_angle) * 0.12, ride_move_blend)
			else:
				ankle_target = on_pedal
				foot_pitch = 0.14 + cos(vehicles.crank_angle + PI) * 0.12
		else:
			var deck_pt := vehicles.get_deck(i) + Vector3(0, ANKLE_HEIGHT, -0.068)
			if i == 0:
				var on_ground := Vector3(-0.273, ANKLE_HEIGHT, -0.167)
				ankle_target = on_ground.lerp(deck_pt, ride_move_blend)
			else:
				ankle_target = deck_pt
			foot_pitch = 0.06
		_bend_leg(i, ankle_target - hips[i].position, foot_pitch, side * (0.17 if is_bike else 0.28))
		_aim_arm_to_grip(i, side, grips[i])
		if i < trouser_skins.size():
			trouser_skins[i].set_bone_pose_rotation(1, knees[i].quaternion)
		if i < sleeve_skins.size():
			sleeve_skins[i].set_bone_pose_rotation(1, elbows[i].quaternion)
	if avatar != null:
		avatar.follow(body, head, feet, elbows, ANKLE_HEIGHT, FOREARM, true,
			Avatar.Hands.UPRIGHT_GRIP, 0.0, 0.82, torso_euler, grips, vehicles.get_grip_axes(int(ride_mode)))


func _aim_arm_to_grip(i: int, side: float, grip_in_actor: Vector3) -> void:
	var sh_pos := body.transform * shoulders[i].position
	var to_grip := grip_in_actor - sh_pos
	var dist := to_grip.length()
	var max_reach := UPPER_ARM + FOREARM - 0.012
	var clamped_dist := clampf(dist, 0.14, max_reach)
	var dir := to_grip / maxf(dist, 0.0001)
	# Pole vector bends elbow naturally downward, outward, and slightly backward
	var elbow_open := lerpf(0.30, 0.22, ride_move_blend)
	var pole := (Basis.from_euler(torso_euler) * body.basis * Vector3(side * elbow_open, -0.93, -0.09)).normalized()
	var bend_dir := (pole - dir * pole.dot(dir)).normalized()
	var cos_a := clampf((UPPER_ARM * UPPER_ARM + clamped_dist * clamped_dist - FOREARM * FOREARM)
		/ (2.0 * UPPER_ARM * clamped_dist), -0.99, 0.99)
	var sin_a := sqrt(maxf(0.0, 1.0 - cos_a * cos_a))
	var upper_dir := (dir * cos_a + bend_dir * sin_a).normalized()
	var elbow_pos := sh_pos + upper_dir * UPPER_ARM
	var lower_dir := (grip_in_actor - elbow_pos).normalized()
	var inv_body := body.basis.transposed()
	var sh_basis := Basis(Quaternion(Vector3.DOWN, (inv_body * upper_dir).normalized()))
	var lo_basis := Basis(Quaternion(Vector3.DOWN, (inv_body * lower_dir).normalized()))
	shoulders[i].basis = sh_basis
	elbows[i].basis = sh_basis.transposed() * lo_basis


func _cadence() -> float:
	# Cycles per second (two steps per cycle). Casual street walk & light jogging cadence.
	var walking := 0.72 + minf(gait_speed / scale.z, 2.22) * 0.33
	return lerpf(walking, 1.95, run_weight)


func _stance_fraction() -> float:
	var walking := lerpf(WALK_CONTACT, 0.555, smoothstep(1.15, 2.22, gait_speed))
	return lerpf(walking, 0.295, run_weight)


func _pose() -> void:
	var stride_angle := phase * TAU
	var footfall := fposmod(2.0 * phase, 1.0)
	var breath := sin(idle_time * 1.85 + idle_phase)
	var sway := sin(idle_time * 0.58 + idle_phase) * 0.68 + sin(idle_time * 0.34 + idle_phase * 1.4) * 0.32
	var glance := sin(idle_time * 0.42 + idle_phase * 2.1)
	var idle_mix := 1.0 - stride_weight

	# Hold the supporting leg between shifts. Pause between head turns
	# and keep breathing in the chest instead of bobbing both knees.
	var support_side := 0.0
	if player_rig:
		var clock := idle_time + idle_phase
		support_side = clampf(sin(clock*.41+1.08)*2.3,-1,1)
		support_side = support_side*(1.5-.5*support_side*support_side)
		breath = sin(clock*1.56+.29*sin(clock*.63))
		var look := fposmod(clock,16.7)
		glance = smoothstep(3.4,4.15,look)-smoothstep(5.85,6.9,look)
		glance -= .77*(smoothstep(11.6,12.3,look)-smoothstep(13.15,14.0,look))
	var idle_hip_y := HIP_HEIGHT - 0.008 + breath * 0.0018
	if player_rig: idle_hip_y = HIP_HEIGHT-.011+.003*support_side*support_side
	var walk_hip := 0.908 - 0.022 * cos((footfall - 0.06) * TAU)
	var run_hip := 0.892 - 0.034 * cos((footfall - 0.26) * TAU)
	var hip_y := lerpf(idle_hip_y, lerpf(walk_hip, run_hip, run_weight), stride_weight)

	# Runners stay aligned over the centerline (vertical bounce, minimal side waddle);
	# walking transfers subtle weight laterally over the wider stance.
	var stride_sway := -sin(stride_angle) * stride_weight
	var idle_shift_x := (0.016 + sway * 0.014) * idle_mix
	if player_rig: idle_shift_x = (.037*support_side+.003*sway)*idle_mix
	var shift_x := idle_shift_x + stride_sway * lerpf(0.020, 0.008, run_weight)
	var shift_z := stride_weight * lerpf(0.014, 0.038, run_weight)
	var shift := Vector3(shift_x, 0.0, shift_z)

	var idle_hip_rot := Vector3(-0.010, 0.032 + sway * 0.018, -0.020 + sway * 0.015)
	if player_rig: idle_hip_rot = Vector3(-.018,.079+.012*sway,.047*support_side)
	var move_hip_rot := Vector3(
		lerpf(0.025, 0.055 + sin(footfall * TAU) * 0.014, run_weight),
		cos(stride_angle) * lerpf(0.070, 0.085, run_weight),
		stride_sway * lerpf(0.032, 0.022, run_weight) - turn_lean * 0.40
	)
	body.rotation = idle_hip_rot.lerp(move_hip_rot, stride_weight)

	var stance := _stance_fraction()
	var span := gait_speed * stance / (_cadence() * scale.z)
	var pelvis_half_width := 0.101 if young_woman else 0.094
	var step_half_width := (0.074 if young_woman else 0.087) * lerpf(1.0, 0.68, run_weight)
	if player_rig: step_half_width += .034*idle_mix
	var ankle_targets: Array[Vector3] = []
	var hips_on_ground: Array[Vector3] = []
	var foot_pitches: Array[float] = []
	var foot_headings: Array[float] = []
	var reach := THIGH + SHIN - 0.004
	var height_limit := hip_y

	for i in range(2):
		var side := float(i * 2 - 1)
		var leg_phase := fposmod(phase + 0.5 * i, 1.0)
		var step := _footfall(leg_phase, stance, span)
		var pitch := step.z * stride_weight
		var toe_out := side * lerpf(0.112, 0.048, stride_weight)
		var idle_foot_z := (0.045 if i == 0 else -0.022) * idle_mix
		if player_rig:
			idle_foot_z = (.084 if i==0 else .002)*idle_mix
			toe_out = lerpf(-.207 if i==0 else .141,toe_out,stride_weight)
		var ankle_height := ANKLE_HEIGHT
		var toe_reach := TOE_REACH * shoe_length_scale
		var hip := shift + body.basis * Vector3(side * pelvis_half_width, 0.0, 0.0)
		var ankle_z := 0.0
		if avatar != null:
			var leg := avatar.legs[i]
			var bind_ankle := avatar.rest[leg.end].origin
			ankle_height = bind_ankle.y
			ankle_z = bind_ankle.z * stride_weight
			hip.z += ankle_z
			if avatar.toe_ids[i] >= 0:
				toe_reach = avatar.rest[avatar.toe_ids[i]].origin.z - bind_ankle.z
		var contact_edge := toe_reach if pitch >= 0.0 else -HEEL_REACH * shoe_length_scale
		var elevation := ANKLE_HEIGHT + ankle_height * (cos(pitch) - 1.0) + contact_edge * sin(pitch) + step.y * stride_weight
		var roll_offset := ankle_height * sin(pitch) + contact_edge * (1.0 - cos(pitch))
		var ankle := Vector3(side * step_half_width, elevation, ankle_z + step.x * stride_weight + idle_foot_z)
		ankle += (Basis(Vector3.UP, toe_out) * Vector3.BACK) * roll_offset
		var reachable_y := _reachable_hip_height(ankle - hip, reach)
		if avatar != null:
			var leg := avatar.legs[i]
			var pelvis := avatar.rest[avatar.hips_id].origin
			var hip_offset := pelvis - Vector3.UP * HIP_HEIGHT + body.basis * (avatar.rest[leg.upper].origin - pelvis)
			var separation := ankle + Vector3.UP * (ankle_height - ANKLE_HEIGHT) - hip_offset - shift
			reachable_y = minf(reachable_y, _reachable_hip_height(separation, leg.top_length + leg.lower_length - 0.004))
		var support := 1.0 - smoothstep(stance, stance + 0.07, leg_phase)
		support += smoothstep(0.90, 1.0, leg_phase)
		height_limit = minf(height_limit, lerpf(hip_y, reachable_y, support))
		ankle_targets.append(ankle)
		hips_on_ground.append(hip)
		foot_pitches.append(pitch)
		foot_headings.append(toe_out)

	hip_y = lerpf(hip_y, height_limit, stride_weight)
	body.position = Vector3(shift_x, hip_y, shift_z)
	if avatar != null:
		var idle_torso := Vector3(0.022 + breath * 0.016, -sway * 0.022, -sway * 0.014)
		if player_rig:
			idle_torso = Vector3(-.018-.009*breath,-.105+.027*glance,-.082*support_side)
		var move_torso := Vector3(
			lerpf(0.045, 0.125 + sin(footfall * TAU - 0.30) * 0.018, run_weight),
			-cos(stride_angle) * lerpf(0.130, 0.215, run_weight),
			-stride_sway * lerpf(0.024, 0.018, run_weight) + turn_lean * 0.58
		)
		torso_euler = idle_torso.lerp(move_torso, stride_weight)
		head.rotation = Vector3(
			lerpf(0.020 - breath * 0.012, -(move_hip_rot.x + move_torso.x * 0.84), stride_weight),
			lerpf(glance * 0.085, cos(stride_angle) * lerpf(0.045, 0.115, run_weight) + turn_lean * 0.85, stride_weight),
			lerpf(-idle_hip_rot.z * 0.45, -body.rotation.z * 0.50, stride_weight)
		)
		if player_rig:
			var rest_head := Vector3(.061+.006*breath+.018*absf(glance),.018+.184*glance+.009*sway,.027*support_side-.028*glance)
			head.rotation = rest_head.lerp(head.rotation,stride_weight)
	else:
		torso_euler = Vector3.ZERO
		head.rotation.x = -stride_weight * lerpf(0.030, 0.100, run_weight)
		head.rotation.y = lerpf(glance * 0.07, -body.rotation.y * 0.74, stride_weight)
		head.rotation.z = -body.rotation.z * 0.50

	if backpack_root != null and avatar != null:
		var pack_lag := sin((footfall - 0.25) * TAU)
		backpack_root.rotation = Vector3(
			torso_euler.x * 0.85 + pack_lag * 0.032 * run_weight * stride_weight,
			torso_euler.y * 0.85,
			torso_euler.z * 0.65
		)
		backpack_root.position = Vector3(0, 0.035 + pack_lag * 0.020 * stride_weight,
			-0.018 + clampf(torso_euler.x, 0.0, 0.28) * 0.17)
		if player_rig:
			backpack_root.position.z += .035*idle_mix
			if harness and harness.scale.z>1.:
				harness.position.z = -.031*idle_mix

	var inv_body := body.basis.transposed()
	var chest_turn := Basis.from_euler(torso_euler)
	var walk_arc := lerpf(0.22, 0.36, smoothstep(0.7, 2.22, gait_speed))
	for i in range(2):
		var side := float(i * 2 - 1)
		hips[i].position = hips_on_ground[i] + Vector3.UP * hip_y
		_bend_leg(i, ankle_targets[i] - hips[i].position, foot_pitches[i], foot_headings[i])
		var arm_phase := stride_angle + PI * i
		var swing := cos(arm_phase)
		var arm_breath := sin(idle_time * 1.85 + idle_phase + float(i) * 0.25)
		var upper_pitch := lerpf(walk_arc * swing, 0.08 + 0.36 * swing, run_weight)
		var elbow_flex := lerpf(0.24 - 0.14 * cos(arm_phase - 0.45),
			1.36 - 0.48 * cos(arm_phase - 0.55), run_weight)
		var arm_yaw := -side * lerpf(0.03, 0.11 - 0.04 * clampf(-swing, 0.0, 1.0), run_weight)
		var arm_roll := side * (lerpf(0.115, 0.108 + 0.022 * maxf(swing, 0.0), run_weight) + (.107 if padded_coat else (.053 if thick_outerwear else .0)))
		var drape := arm_clearance
		arm_roll += side*drape
		var moving_upper := chest_turn * Basis.from_euler(Vector3(upper_pitch, arm_yaw, arm_roll))
		var moving_lower := moving_upper * Basis(Vector3.RIGHT, -elbow_flex)
		var idle_upper := Basis(Quaternion(Vector3.DOWN, (inv_body * Vector3(side * (0.145 + drape + arm_breath * 0.010), -0.985, -side * 0.03 + arm_breath * 0.012)).normalized()))
		var idle_lower := Basis(Quaternion(Vector3.DOWN, (inv_body * Vector3(-side * (0.01 - drape*.56), -0.982, 0.17 + arm_breath * 0.02)).normalized()))
		if player_rig:
			var lag := sin((idle_time+idle_phase)*1.56-.38+side*.15)
			var ease := side*support_side
			var clearance := .087 if thick_outerwear else .012
			var upper := Vector3(side*(.206+clearance+.018*ease+.008*lag),-1,-.086-.026*side+.012*lag)
			var lower := Vector3(-side*(.021+.016*ease-clearance*.45),-1,.298-.050*side+.018*lag)
			idle_upper = Basis(Quaternion(Vector3.DOWN,(inv_body*upper).normalized()))
			idle_lower = Basis(Quaternion(Vector3.DOWN,(inv_body*lower).normalized()))
		shoulders[i].basis = idle_upper.slerp(moving_upper, stride_weight)
		elbows[i].basis = shoulders[i].basis.transposed() * idle_lower.slerp(moving_lower, stride_weight)
		if i < trouser_skins.size():
			trouser_skins[i].set_bone_pose_rotation(1, knees[i].quaternion)
		if i < sleeve_skins.size():
			sleeve_skins[i].set_bone_pose_rotation(1, elbows[i].quaternion)
	_sync_avatar()


func _running_hip_height(footfall: float) -> float:
	# Lowest during loading, highest in flight after push-off.
	return 0.871 - 0.036 * cos((footfall - RUN_CONTACT) * TAU)


func _reachable_hip_height(ankle_from_hip: Vector3, reach: float) -> float:
	var horizontal_sq := Vector2(ankle_from_hip.x, ankle_from_hip.z).length_squared()
	return ankle_from_hip.y + sqrt(maxf(0.0, reach * reach - horizontal_sq))


# The result stores forward reach, clearance above the ground, and shoe pitch.
func _footfall(leg_phase: float, stance: float, distance: float) -> Vector3:
	var landing := distance * lerpf(0.415, 0.38, run_weight)
	var release := landing - distance
	var heel := lerpf(-0.25, -0.16, run_weight)
	var push := lerpf(0.64, 0.68, run_weight)
	if leg_phase <= stance:
		var contact := leg_phase / stance
		var pitch := heel * (1.0 - smoothstep(0.0, 0.22, contact))
		pitch += push * smoothstep(0.50, 1.0, contact)
		return Vector3(lerpf(landing, release, contact), 0.0, pitch)

	var swing := (leg_phase - stance) / (1.0 - stance)
	# Match ground velocity at both contacts with relaxed casual jogging clearance (low knee lift).
	var swing_distance := distance * (1.0 - stance) / stance
	var brake := maxf(0.0, 1.0 - swing / 0.30)
	var retract := maxf(0.0, 1.0 - (1.0 - swing) / 0.30)
	var forward := lerpf(release, landing, smoothstep(0.0, 1.0, swing))
	forward += swing_distance * ((1.0 - swing) * retract * retract - swing * brake * brake)
	var walk_lift := smoothstep(0.0, 0.32, swing) * (1.0 - smoothstep(0.32, 1.0, swing))
	var jog_lift := smoothstep(0.0, 0.28, swing) * (1.0 - smoothstep(0.34, 1.0, swing))
	var clearance := lerpf(walk_lift * 0.075, jog_lift * 0.135, run_weight)
	var pitch := lerpf(push, heel, smoothstep(0.16, 0.84, swing))
	return Vector3(forward, clearance, pitch)


func _bend_leg(index: int, ankle: Vector3, pitch: float, toe_out: float) -> void:
	var max_reach := THIGH + SHIN - 0.003
	var max_horizontal := sqrt(maxf(0.001, max_reach * max_reach - ankle.y * ankle.y))
	var flat := Vector2(ankle.x, ankle.z).limit_length(max_horizontal)
	var target := Vector3(flat.x, ankle.y, flat.y)
	var distance := clampf(target.length(), 0.10, max_reach)
	var direction := target.normalized()
	var forward := Basis(Vector3.UP, toe_out) * Vector3.BACK
	var knee_axis := (forward - direction * forward.dot(direction)).normalized()
	var along := (THIGH * THIGH - SHIN * SHIN + distance * distance) / (2.0 * distance)
	var knee := direction * along + knee_axis * sqrt(maxf(0.0, THIGH * THIGH - along * along))
	var upper := _leg_basis(knee, forward)
	var lower := _leg_basis(target - knee, forward)
	hips[index].basis = upper
	knees[index].basis = upper.transposed() * lower
	feet[index].basis = lower.transposed() * Basis(Vector3.UP, toe_out) * Basis(Vector3.RIGHT, pitch)


func _leg_basis(segment: Vector3, forward: Vector3) -> Basis:
	var up := -segment.normalized()
	var across := up.cross(forward).normalized()
	return Basis(across, up, across.cross(up))


func _build_torso() -> void:
	_shell(body, "DenimWaist", [
		Vector4(-0.116, 0.119, 0.082, -0.004), Vector4(-0.071, 0.153, 0.091, 0),
		Vector4(0.073, 0.148, 0.086, -0.003), Vector4(0.134, 0.143, 0.087, 0)
	], "pants")
	if short_sleeves:
		_build_uniform_shirt()
		return
	_shell(body, "FittedWorkJacket", [
		Vector4(-0.022, 0.182, 0.114, 0), Vector4(-0.004, 0.186, 0.120, 0.001),
		Vector4(0.031, 0.183, 0.117, 0), Vector4(0.062, 0.179, 0.111, 0.001),
		Vector4(0.087, 0.179, 0.119, -0.001), Vector4(0.108, 0.171, 0.109, 0.002),
		Vector4(0.122, 0.168, 0.111, 0), Vector4(0.224, 0.159, 0.106, -0.006),
		Vector4(0.301, 0.167, 0.116, -0.002), Vector4(0.370, 0.186, 0.120, 0.001),
		Vector4(0.422, 0.200, 0.116, -0.004), Vector4(0.472, 0.194, 0.108, -0.006),
		Vector4(0.506, 0.168, 0.094, -0.008), Vector4(0.557, 0.073, 0.066, 0.003)
	], "jacket", "jacket")
	_shell(body, "JacketHem", [Vector4(-0.021, 0.183, 0.115, 0), Vector4(-0.005, 0.188, 0.122, 0.001),
		Vector4(0.011, 0.186, 0.121, 0)], "jacket_seam", "jacket")
	_shell(body, "ShirtCollar", [
		Vector4(0.505, 0.091, 0.077, 0.005), Vector4(0.564, 0.070, 0.067, 0.007),
		Vector4(0.578, 0.054, 0.052, 0.007)
	], "lining")
	_shell(body, "TurnedJacketCollar", [
		Vector4(0.507, 0.106, 0.076, -0.030), Vector4(0.557, 0.091, 0.069, -0.025),
		Vector4(0.588, 0.065, 0.051, -0.016)
	], "jacket_seam", "jacket")
	_stitch_line(body, [Vector3(-0.166, 0.438, -0.062), Vector3(-0.090, 0.449, -0.101),
		Vector3(0, 0.457, -0.114), Vector3(0.090, 0.449, -0.101), Vector3(0.166, 0.438, -0.062)],
		0.009, "jacket_seam")
	_stitch_line(body, [
		Vector3(0.005, 0.065, 0.112), Vector3(0.002, 0.226, 0.107),
		Vector3(0.0, 0.373, 0.124), Vector3(0.003, 0.452, 0.112)
	], 0.009, "jacket_seam")
	_box(body, Vector3(0.005, 0.422, 0.120), Vector3(0.014, 0.031, 0.013), "hardware")
	for y in [0.12, 0.164, 0.208, 0.253, 0.295, 0.341, 0.384]:
		_box(body, Vector3(0.003, y, 0.118 if y > 0.24 else 0.111), Vector3(0.012, 0.006, 0.005),
			"stitch")
	_box(body, Vector3(-0.065, 0.351, 0.118), Vector3(0.084, 0.073, 0.011), "jacket")
	_trim(body, Vector3(-0.105, 0.375, 0.113), Vector3(-0.032, 0.381, 0.126), 0.012, "jacket_seam")
	for sign_x in [-1.0, 1.0]:
		var side := float(sign_x)
		_stitch_line(body, [
			Vector3(side * 0.061, 0.294, 0.112), Vector3(side * 0.096, 0.263, 0.091),
			Vector3(side * 0.113, 0.190, 0.073)
		], 0.009, "jacket_seam")
		_stitch_line(body, [Vector3(side * 0.052, 0.535, 0.061), Vector3(side * 0.080, 0.500, 0.090),
			Vector3(side * 0.059, 0.465, 0.108), Vector3(side * 0.011, 0.421, 0.124)], 0.014, "lining")
	if wears_backpack:
		_shell(body, "FoldedJacketHood", [
			Vector4(0.389, 0.076, 0.097, -0.044), Vector4(0.437, 0.128, 0.087, -0.065),
			Vector4(0.489, 0.118, 0.067, -0.065), Vector4(0.525, 0.093, 0.049, -0.053),
			Vector4(0.560, 0.060, 0.038, -0.040)
		], "lining", "jacket")
		_build_backpack()


func _build_uniform_shirt() -> void:
	_shell(body, "FittedPoloShirt", [
		Vector4(0.013, 0.157, 0.103, 0.004), Vector4(0.072, 0.166, 0.110, 0.003),
		Vector4(0.169, 0.158, 0.107, 0), Vector4(0.262, 0.154, 0.104, -0.004),
		Vector4(0.346, 0.177, 0.117, 0.002), Vector4(0.428, 0.201, 0.117, -0.004),
		Vector4(0.469, 0.195, 0.107, -0.003), Vector4(0.513, 0.158, 0.088, -0.007),
		Vector4(0.551, 0.071, 0.060, 0.002)
	], "jacket", "jacket")
	_trim(body, Vector3(0.001, 0.412, 0.119), Vector3(0.001, 0.498, 0.098), 0.025, "jacket_seam")
	for side in [-1.0, 1.0]:
		_stitch_line(body, [Vector3(side * 0.058, 0.553, 0.047), Vector3(side * 0.072, 0.522, 0.081),
			Vector3(side * 0.060, 0.477, 0.109), Vector3(side * 0.015, 0.500, 0.105)], 0.027, "lining")
		_trim(body, Vector3(side * 0.171, 0.440, 0.069), Vector3(side * 0.163, 0.493, 0.044), 0.008, "jacket_seam")


func _build_backpack() -> void:
	backpack_root = _joint(body, "Backpack", Vector3(0, 0.035, -0.018))
	if player_rig:
		harness = _joint(backpack_root,"ShoulderStraps",Vector3.ZERO)
		for side in [-1.0,1.0]: _padded_strap(side)
	else:
		_backpack_strap(-1.0)
		_backpack_strap(1.0)
	_shell(backpack_root, "CanvasBackpack", [
		Vector4(0.095, 0.104, 0.068, -0.172), Vector4(0.116, 0.139, 0.083, -0.182),
		Vector4(0.159, 0.160, 0.091, -0.193), Vector4(0.274, 0.160, 0.093, -0.201),
		Vector4(0.389, 0.157, 0.090, -0.200), Vector4(0.459, 0.140, 0.072, -0.185),
		Vector4(0.499, 0.096, 0.054, -0.170), Vector4(0.508, 0.063, 0.040, -0.165)
	], "bag", "rucksack")
	_shell(backpack_root, "BackpackFrontPocket", [
		Vector4(0.126, 0.087, 0.023, -0.254), Vector4(0.159, 0.117, 0.043, -0.265),
		Vector4(0.208, 0.130, 0.050, -0.282), Vector4(0.276, 0.126, 0.045, -0.282),
		Vector4(0.308, 0.099, 0.036, -0.277), Vector4(0.321, 0.077, 0.025, -0.269)
	], "bag_front", "rucksack")
	_stitch_line(backpack_root, [
		Vector3(-0.122, 0.254, -0.296), Vector3(-0.100, 0.299, -0.302), Vector3(0, 0.318, -0.305),
		Vector3(0.100, 0.299, -0.302), Vector3(0.122, 0.254, -0.296)
	], 0.012, "bag_edge")
	_stitch_line(backpack_root, [Vector3(-0.081, 0.273, -0.318), Vector3(-0.053, 0.281, -0.323),
		Vector3(0.049, 0.281, -0.323), Vector3(0.087, 0.270, -0.318)], 0.007, "thread")
	_stitch_line(backpack_root, [Vector3(-0.124, 0.341, -0.252), Vector3(-0.097, 0.426, -0.248),
		Vector3(-0.052, 0.467, -0.246), Vector3(0.051, 0.467, -0.246),
		Vector3(0.100, 0.420, -0.250), Vector3(0.125, 0.342, -0.252)], 0.010, "bag_edge")
	_stitch_line(backpack_root, [
		Vector3(-0.054, 0.487, -0.188), Vector3(-0.047, 0.528, -0.185),
		Vector3(0.042, 0.532, -0.184), Vector3(0.054, 0.487, -0.188)
	], 0.018, "straps")
	for side in [-1.0, 1.0]:
		_stitch_line(backpack_root, [
			Vector3(side * 0.109, 0.123, -0.227), Vector3(side * 0.146, 0.179, -0.242),
			Vector3(side * 0.150, 0.351, -0.236), Vector3(side * 0.127, 0.437, -0.224),
			Vector3(side * 0.081, 0.485, -0.207), Vector3(0, 0.501, -0.200)
		], 0.009, "bag_edge")
		_box(backpack_root, Vector3(side * 0.137, 0.183, -0.250), Vector3(0.026, 0.042, 0.012), "bag_edge")
	_box(backpack_root, Vector3(0.083, 0.287, -0.316), Vector3(0.015, 0.028, 0.012), "hardware")
	_box(backpack_root, Vector3(-0.051, 0.388, -0.288), Vector3(0.090, 0.049, 0.015), "bag_patch")
	for i in range(4):
		_box(backpack_root, Vector3(-0.074 + i * 0.015, 0.389, -0.297), Vector3(0.010, 0.008, 0.003), "bag_edge")


# A continuous flat ribbon over each shoulder, with the webbing narrowing
# below the buckle. The pack rotates with the spine, not with the upper arm.
func _padded_strap(side: float) -> void:
	var path: Array[Vector3] = [
		Vector3(.097,.456,-.162),Vector3(.115,.507,-.105),
		Vector3(.122,.539,-.057),Vector3(.124,.550,-.016),
		Vector3(.123,.546,.023),Vector3(.119,.533,.068),
		Vector3(.111,.505,.109),Vector3(.108,.442,.127),
		Vector3(.112,.371,.135),Vector3(.122,.298,.127),
		Vector3(.143,.216,.091),Vector3(.16,.164,.036),
		Vector3(.166,.146,-.048),Vector3(.143,.166,-.155)]
	var ribbon := SurfaceTool.new()
	ribbon.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in path.size()-1:
		for corner in [0,1,2,0,2,3,2,1,0,3,2,0]:
			var j := i+int(corner>=2)
			var p := path[j]
			p.x *= side
			var edge := (1.0 if corner in [1,2] else -1.0)*(.019 if j<=8 else .012)
			var roll := smoothstep(8,11,j)*PI*.5
			p.x += edge*cos(roll)
			p.y += edge*sin(roll)
			ribbon.set_uv(Vector2(p.x,p.y))
			ribbon.set_color(Color.WHITE)
			ribbon.add_vertex(p)
	ribbon.generate_normals()
	_piece(harness,Vector3.ZERO,Vector3.ONE,"straps",ribbon.commit())
	var clip := Vector3(side*.112,.37,.136)
	_box(harness,clip,Vector3(.043,.03,.009),"hardware")
	_box(harness,clip+Vector3(0,0,.005),Vector3(.031,.017,.004),"bag_edge")


func _backpack_strap(side: float) -> void:
	_stitch_line(backpack_root, [
		Vector3(side * 0.105, 0.461, -0.148), Vector3(side * 0.126, 0.515, -0.088),
		Vector3(side * 0.137, 0.528, -0.020), Vector3(side * 0.141, 0.507, 0.054),
		Vector3(side * 0.137, 0.440, 0.092), Vector3(side * 0.124, 0.342, 0.108)
	], 0.034, "straps")
	_stitch_line(backpack_root, [
		Vector3(side * 0.124, 0.344, 0.109), Vector3(side * 0.134, 0.226, 0.094),
		Vector3(side * 0.154, 0.144, 0.063), Vector3(side * 0.157, 0.135, -0.137)
	], 0.022, "bag_edge")
	var clasp := Vector3(side * 0.126, 0.332, 0.122)
	_box(backpack_root, clasp, Vector3(0.037, 0.033, 0.013), "hardware")
	_box(backpack_root, clasp + Vector3(0, 0, 0.007), Vector3(0.024, 0.017, 0.004), "bag_edge")


func _build_head() -> void:
	_shell(body, "Neck", [
		Vector4(0.519, 0.061, 0.050, 0.005), Vector4(0.594, 0.048, 0.051, 0.017),
		Vector4(0.658, 0.055, 0.054, 0.016)
	], "skin")
	head = _joint(body, "Head", Vector3(0, 0.602, 0.011))
	head.scale = face_shape
	_shell(head, "JawCheeksAndSkull", [
		Vector4(0.001, 0.027, 0.032, 0.044), Vector4(0.012, 0.043, 0.043, 0.034),
		Vector4(0.024, 0.054, 0.052, 0.025), Vector4(0.038, 0.059, 0.061, 0.018),
		Vector4(0.048, 0.064, 0.064, 0.015), Vector4(0.060, 0.068, 0.065, 0.012),
		Vector4(0.073, 0.075, 0.067, 0.009), Vector4(0.088, 0.079, 0.067, 0.009),
		Vector4(0.100, 0.081, 0.071, 0.007), Vector4(0.113, 0.082, 0.075, 0.005),
		Vector4(0.128, 0.083, 0.075, 0.005), Vector4(0.143, 0.083, 0.077, 0.003),
		Vector4(0.163, 0.082, 0.078, 0), Vector4(0.183, 0.078, 0.073, -0.004),
		Vector4(0.205, 0.062, 0.061, -0.009), Vector4(0.226, 0.025, 0.029, -0.010)
	], "skin", "face")
	_shell(head, "CloseCroppedHair", [
		Vector4(0.096, 0.075, 0.063, -0.020), Vector4(0.126, 0.083, 0.076, -0.009),
		Vector4(0.151, 0.085, 0.078, -0.009),
		Vector4(0.182, 0.086, 0.080, -0.006), Vector4(0.207, 0.076, 0.079, -0.009),
		Vector4(0.232, 0.058, 0.061, -0.013), Vector4(0.244, 0.025, 0.037, -0.015),
		Vector4(0.246, 0.011, 0.014, -0.015)
	], "hair", "hairline")
	for side_sign in [-1.0, 1.0]:
		var side := float(side_sign)
		_volume(head, Vector3(side * 0.079, 0.098, -0.001), Vector3(0.022, 0.047, 0.030), "skin")
		_volume(head, Vector3(side * 0.088, 0.100, 0.005), Vector3(0.008, 0.031, 0.018), "skin_shade")
		_volume(head, Vector3(side * 0.089, 0.085, 0.010), Vector3(0.009, 0.015, 0.011), "skin")
		_stitch_line(head, [
			Vector3(side * 0.022, 0.130, 0.081), Vector3(side * 0.037, 0.133, 0.076),
			Vector3(side * 0.053, 0.129, 0.063)
		], 0.0048, "hair_light")
		_stitch_line(head, [
			Vector3(side * 0.023, 0.111, 0.075), Vector3(side * 0.037, 0.113, 0.069),
			Vector3(side * 0.050, 0.111, 0.060)
		], 0.0037, "eyelid")
		_volume(head, Vector3(side * 0.035, 0.108, 0.070), Vector3(0.025, 0.007, 0.006), "sclera")
		_volume(head, Vector3(side * 0.034, 0.109, 0.074), Vector3(0.009, 0.007, 0.0045), "eyes")
		_volume(head, Vector3(side * 0.011, 0.078, 0.089), Vector3(0.009, 0.005, 0.004), "skin_shade")
		_volume(head, Vector3(side * 0.016, 0.080, 0.084), Vector3(0.016, 0.011, 0.016), "skin")
	_stitch_line(head, [
		Vector3(-0.019, 0.050, 0.077), Vector3(0, 0.048, 0.082), Vector3(0.019, 0.050, 0.077)
	], 0.0034, "lips")
	_volume(head, Vector3(0, 0.0445, 0.079), Vector3(0.030, 0.008, 0.008), "lower_lip")


func _build_leg(side: float) -> void:
	var hip := _joint(self, "Hip", Vector3(side * (0.101 if young_woman else 0.094), HIP_HEIGHT, 0))
	var knee := _joint(hip, "Knee", Vector3(0, -THIGH, 0))
	var foot := _joint(knee, "Ankle", Vector3(0, -SHIN, 0))
	hips.append(hip)
	knees.append(knee)
	feet.append(foot)
	var leg_profile: Array[Vector4] = [
		Vector4(-0.848, 0.047, 0.049, 0.006), Vector4(-0.828, 0.052, 0.056, 0.006),
		Vector4(-0.796, 0.054, 0.053, 0.005), Vector4(-0.773, 0.050, 0.051, 0.001),
		Vector4(-0.718, 0.053, 0.056, -0.005), Vector4(-0.647, 0.056, 0.064, -0.013),
		Vector4(-0.548, 0.061, 0.070, -0.012), Vector4(-0.497, 0.060, 0.068, -0.004),
		Vector4(-0.465, 0.058, 0.066, 0.003), Vector4(-0.435, 0.062, 0.073, 0.007),
		Vector4(-0.406, 0.062, 0.068, 0.007), Vector4(-0.376, 0.066, 0.071, 0.006),
		Vector4(-0.317, 0.069, 0.075, 0.009), Vector4(-0.208, 0.077, 0.080, -0.001),
		Vector4(-0.094, 0.083, 0.086, -0.005), Vector4(0.047, 0.083, 0.091, 0)
	]
	if young_woman:
		for i in range(leg_profile.size()):
			var ring := leg_profile[i]
			var hip_fullness := smoothstep(-0.36, -0.03, ring.x)
			var lower_fit := 0.78 if wears_skirt else 0.91
			var width := lerpf(lower_fit, 1.05, hip_fullness)
			var depth := lerpf(lower_fit, 1.13, hip_fullness)
			leg_profile[i] = Vector4(ring.x, ring.y * width, ring.z * depth, ring.w - hip_fullness * 0.017)
	var leg := _bent_shell(hip, knee, "ContinuousTrouserLeg", leg_profile,
		"leg_skin" if wears_skirt else "pants", "" if wears_skirt else "denim", 0.080)
	trouser_skins.append(leg)
	if wears_skirt:
		(leg.get_node("ContinuousTrouserLeg") as MeshInstance3D).material_overlay = covered_leg_ink
	if not wears_skirt:
		_stitch_line(hip, [Vector3(side * 0.025, -0.056, 0.087), Vector3(side * 0.050, -0.099, 0.075),
			Vector3(side * 0.074, -0.128, 0.053)], 0.007, "denim_seam")
		_trim(hip, Vector3(side * 0.080, -0.070, 0.008), Vector3(side * 0.069, -0.331, 0.005), 0.007, "denim_seam")
		_stitch_line(knee, [Vector3(side * 0.061, -0.101, -0.011), Vector3(side * 0.059, -0.193, -0.011),
			Vector3(side * 0.052, -0.327, 0.001), Vector3(side * 0.053, -0.397, 0.008)], 0.006, "denim_seam")
	_build_shoe(foot)


func _build_shoe(ankle: Node3D) -> void:
	var shoe := _joint(ankle, "Footwear", Vector3.ZERO)
	shoe.scale = Vector3(shoe_width_scale, 1.0, shoe_length_scale)
	_shell(shoe, "ShoeUppers", [
		Vector4(-0.064, 0.051, 0.118, 0.052), Vector4(-0.046, 0.051, 0.117, 0.050),
		Vector4(-0.025, 0.049, 0.107, 0.049), Vector4(-0.004, 0.045, 0.088, 0.033),
		Vector4(0.026, 0.043, 0.063, 0.007), Vector4(0.049, 0.040, 0.049, -0.005)
	], "shoes", "shoe")
	_shell(shoe, "RubberSoles", [
		Vector4(-ANKLE_HEIGHT, 0.049, 0.119, 0.052), Vector4(-0.073, 0.053, 0.119, 0.052),
		Vector4(-0.065, 0.052, 0.118, 0.051)
	], "sole", "shoe")
	_shell(shoe, "SneakerSidewall", [
		Vector4(-0.067, 0.052, 0.119, 0.052), Vector4(-0.055, 0.052, 0.118, 0.052),
		Vector4(-0.050, 0.051, 0.117, 0.051)
	], "shoe_edge", "shoe")
	for i in range(4):
		var y := 0.027 - i * 0.009
		var z := 0.057 + i * 0.016
		_trim(shoe, Vector3(-0.027, y, z), Vector3(0.027, y - 0.004, z + 0.011), 0.0045, "shoe_lace")
		_trim(shoe, Vector3(0.027, y, z), Vector3(-0.027, y - 0.004, z + 0.011), 0.0035, "shoe_lace")
	_trim(shoe, Vector3(0, 0.009, -0.050), Vector3(0, 0.040, -0.053), 0.014, "shoe_edge")
	_stitch_line(shoe, [
		Vector3(-0.045, -0.031, 0.104), Vector3(-0.032, -0.032, 0.140),
		Vector3(0, -0.033, 0.159), Vector3(0.032, -0.032, 0.140), Vector3(0.045, -0.031, 0.104)
	], 0.003, "stitch")


func _build_arm(side: float) -> void:
	var shoulder_x := 0.172 if young_woman else 0.189
	var shoulder := _joint(body, "Shoulder", Vector3(side * shoulder_x, 0.442, 0.006))
	var elbow := _joint(shoulder, "Elbow", Vector3(0, -UPPER_ARM, 0))
	shoulder.rotation.z = side * 0.112
	shoulders.append(shoulder)
	elbows.append(elbow)
	if short_sleeves or rolled_sleeves:
		sleeve_skins.append(_bent_shell(shoulder, elbow, "ExposedForearm", [
			Vector4(-0.519, 0.027, 0.031, 0.005), Vector4(-0.445, 0.032, 0.036, 0.004),
			Vector4(-0.374, 0.038, 0.042, 0.001), Vector4(-0.300, 0.043, 0.044, 0.003),
			Vector4(-0.265, 0.042, 0.047, 0.001), Vector4(-0.229, 0.043, 0.044, 0.001),
			Vector4(-0.158, 0.049, 0.049, 0.004), Vector4(-0.122, 0.049, 0.051, 0.002)
		], "skin", "", 0.065))
		var hem := -0.217 if rolled_sleeves else -0.166
		_shell(shoulder, "ShortSleeve", [
			Vector4(hem, 0.052, 0.054, 0.005), Vector4(hem + 0.016, 0.054, 0.057, 0.003),
			Vector4(-0.083, 0.057, 0.061, 0.001), Vector4(-0.038, 0.063, 0.067, -0.001),
			Vector4(0.031, 0.057, 0.060, 0)
		], "jacket", "jacket")
		_shell(shoulder, "TurnedSleeveHem", [Vector4(hem + 0.003, 0.054, 0.055, 0.005),
			Vector4(hem + 0.025, 0.057, 0.058, 0.003)], "lining")
	else:
		sleeve_skins.append(_bent_shell(shoulder, elbow, "ContinuousJacketSleeve", [
			Vector4(-0.516, 0.036, 0.041, 0.005), Vector4(-0.477, 0.040, 0.045, 0.005),
			Vector4(-0.450, 0.037, 0.042, 0.004), Vector4(-0.415, 0.042, 0.046, 0.003),
			Vector4(-0.364, 0.044, 0.047, 0.002), Vector4(-0.310, 0.048, 0.051, 0.001),
			Vector4(-0.280, 0.047, 0.050, -0.002), Vector4(-0.255, 0.049, 0.054, -0.005),
			Vector4(-0.229, 0.050, 0.051, 0.001), Vector4(-0.173, 0.053, 0.058, 0.001),
			Vector4(-0.093, 0.061, 0.063, -0.002), Vector4(-0.035, 0.066, 0.068, -0.002),
			Vector4(0.035, 0.058, 0.060, 0)
		], "jacket", "jacket", 0.066))
		_shell(elbow, "RibbedCuff", [
			Vector4(-0.253, 0.033, 0.039, 0.006), Vector4(-0.233, 0.038, 0.043, 0.006),
			Vector4(-0.209, 0.038, 0.044, 0.006)
		], "jacket_seam")
	_hand(elbow, side)


func _hand(elbow: Node3D, side: float) -> void:
	var hand := _joint(elbow, "RelaxedHand", Vector3(0, -FOREARM, 0.006))
	hand.rotation.y = side * -0.22
	if wears_backpack and side < 0.0:
		_shell(elbow, "WristwatchBand", [Vector4(-0.238, 0.032, 0.037, 0.005),
			Vector4(-0.216, 0.033, 0.038, 0.005)], "bag_edge")
		_box(elbow, Vector3(-0.034, -0.227, 0.005), Vector3(0.013, 0.033, 0.031), "hardware")
		_box(elbow, Vector3(-0.042, -0.227, 0.005), Vector3(0.005, 0.025, 0.025), "eyes")
	_shell(hand, "PalmAndKnuckles", [
		Vector4(-0.073, 0.025, 0.022, 0.008), Vector4(-0.058, 0.031, 0.022, 0.003),
		Vector4(-0.030, 0.028, 0.021, 0.001), Vector4(0.004, 0.022, 0.019, 0.002)
	], "skin")
	for i in range(4):
		var x := side * (-0.022 + i * 0.015)
		var curl := 0.035 - absf(i - 1.3) * 0.005
		_volume(hand, Vector3(x, -0.066 - curl * 0.24, 0.010), Vector3(0.014, curl, 0.024), "skin")
		_volume(hand, Vector3(x, -0.080 - curl * 0.17, 0.019), Vector3(0.013, 0.020, 0.019), "skin")
	_volume(hand, Vector3(-side * 0.026, -0.040, 0.024), Vector3(0.019, 0.052, 0.024), "skin")
	_volume(hand, Vector3(-side * 0.023, -0.060, 0.034), Vector3(0.018, 0.027, 0.020), "skin")


func _joint(parent: Node3D, title: String, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = title
	pivot.position = at
	parent.add_child(pivot, true)
	return pivot


func _add_character_fill() -> void:
	var fill := OmniLight3D.new()
	fill.name = "CharacterFill"
	fill.position = Vector3(0.54, 1.87, 1.04)
	fill.light_color = Color("#ded5c7")
	fill.light_energy = 0.12
	fill.light_cull_mask = 2
	fill.omni_range = 2.65
	add_child(fill)


func _bent_shell(parent: Node3D, joint: Node3D, title: String, rings: Array[Vector4], fabric: String,
		shape: String, blend_width: float) -> Skeleton3D:
	var rig := Skeleton3D.new()
	rig.name = title + "Rig"
	parent.add_child(rig)
	rig.add_bone("Upper")
	rig.add_bone("Lower")
	rig.set_bone_parent(1, 0)
	rig.set_bone_rest(1, Transform3D(Basis.IDENTITY, joint.position))
	rig.reset_bone_poses()
	var piece := _shell(rig, title, rings, fabric, shape, joint.position.y, blend_width)
	piece.skin = rig.create_skin_from_rest_transforms()
	piece.skeleton = NodePath("..")
	return rig


# Each ring gives height, half-width, half-depth and center depth in metres.
func _shell(parent: Node3D, title: String, rings: Array[Vector4], fabric: String, shape: String = "",
		bend_y: float = 0.0, blend_width: float = 0.0) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	var sides := 40 if not shape.is_empty() else 22
	if blend_width > 0.0:
		sides = 30
	var circumference := 0.0
	for ring in rings:
		circumference += PI * (ring.y + ring.z)
	circumference /= rings.size()
	var back_seam := floori(sides * 0.5)
	for row in range(rings.size() - 1):
		for i in range(sides):
			var a := _ring_point(rings[row], i + back_seam, sides, shape)
			var b := _ring_point(rings[row], i + back_seam + 1, sides, shape)
			var c := _ring_point(rings[row + 1], i + back_seam + 1, sides, shape)
			var d := _ring_point(rings[row + 1], i + back_seam, sides, shape)
			var u0 := circumference * float(i) / sides
			var u1 := circumference * float(i + 1) / sides
			_shell_vertex(surface, a, Vector2(u0, a.y), shape, bend_y, blend_width)
			_shell_vertex(surface, d, Vector2(u0, d.y), shape, bend_y, blend_width)
			_shell_vertex(surface, b, Vector2(u1, b.y), shape, bend_y, blend_width)
			_shell_vertex(surface, b, Vector2(u1, b.y), shape, bend_y, blend_width)
			_shell_vertex(surface, d, Vector2(u0, d.y), shape, bend_y, blend_width)
			_shell_vertex(surface, c, Vector2(u1, c.y), shape, bend_y, blend_width)
	for i in range(sides):
		var bottom := rings.front() as Vector4
		var top := rings.back() as Vector4
		for vertex in [Vector3(0, bottom.x, bottom.w), _ring_point(bottom, i, sides, shape),
				_ring_point(bottom, i + 1, sides, shape), Vector3(0, top.x, top.w),
				_ring_point(top, i + 1, sides, shape), _ring_point(top, i, sides, shape)]:
			_shell_vertex(surface, vertex, Vector2(vertex.x, vertex.z), shape, bend_y, blend_width)
	surface.index()
	surface.generate_normals()
	var instance := _piece(parent, Vector3.ZERO, Vector3.ONE, fabric, surface.commit())
	instance.name = title
	if (blend_width > 0.0 or shape in ["face", "hairline", "jacket", "fitted_top", "denim", "rucksack", "skirt"]
			or title in ["ShoeUppers", "PalmAndKnuckles", "ApronSkirt", "ApronBib", "UniformCap"]):
		instance.material_overlay = contour
	return instance


func _shell_vertex(surface: SurfaceTool, at: Vector3, yarn_uv: Vector2, shape: String, bend_y: float,
		blend_width: float) -> void:
	var tone := Color.WHITE
	match shape:
		"face":
			var cheek := _soft_peak(absf(at.x) - 0.050, 0.031) * _soft_peak(at.y - 0.088, 0.032)
			cheek *= smoothstep(0.027, 0.069, at.z)
			var jaw := _soft_peak(at.y - 0.015, 0.030) * (1.0 - smoothstep(0.019, 0.075, at.z))
			tone = Color(1.0 + cheek * 0.045 - jaw * 0.09, 1.0 - cheek * 0.05 - jaw * 0.105,
				1.0 - cheek * 0.05 - jaw * 0.098)
		"hairline":
			var sweep := _soft_peak(at.x - hair_part * 0.069 - at.z * 0.24, 0.024)
			var glint := 0.11 * sin(at.x * 180.0 + at.z * 71.0 + at.y * 39.0)
			tone = Color(1.0, 0.99, 0.97) * (0.97 + smoothstep(0.13, 0.24, at.y) * (0.14 + glint) + sweep * 0.12)
			tone.a = 1.0
		"jacket", "fitted_top", "denim", "rucksack", "skirt":
			var folds := cos(at.y * 48.0 + at.x * 31.0) * sin(at.y * 29.0 - at.z * 18.0)
			var value := 0.995 + folds * 0.024
			tone = Color(value, value, value)
	surface.set_color(tone)
	surface.set_uv(yarn_uv)
	if blend_width > 0.0:
		var lower := 1.0 - smoothstep(bend_y - blend_width, bend_y + blend_width, at.y)
		surface.set_bones(PackedInt32Array([0, 1, 0, 0]))
		surface.set_weights(PackedFloat32Array([1.0 - lower, lower, 0.0, 0.0]))
	surface.add_vertex(at)


func _ring_point(ring: Vector4, index: int, sides: int, shape: String) -> Vector3:
	var angle := TAU * (index % sides) / sides
	var forward := cos(angle)
	var p := Vector3(sin(angle) * ring.y, ring.x, forward * ring.z + ring.w)
	if shape == "face" and forward > 0.0:
		var nose := _soft_peak(p.x, 0.015) * (0.028 * _soft_peak(p.y - 0.086, 0.014)
			+ 0.017 * _soft_peak(p.y - 0.111, 0.033))
		var socket := _soft_peak(absf(p.x) - 0.035, 0.020) * _soft_peak(p.y - 0.110, 0.014)
		var cheek := _soft_peak(absf(p.x) - 0.050, 0.021) * _soft_peak(p.y - 0.083, 0.024)
		var chin := _soft_peak(p.x, 0.032) * _soft_peak(p.y - 0.027, 0.015)
		p.z += forward * (nose - 0.011 * socket + 0.009 * cheek + 0.009 * chin)
	elif shape == "hairline":
		var front := smoothstep(-0.25, 0.90, forward)
		var roots := 1.0 - smoothstep(0.120, 0.210, p.y)
		p.y += roots * front * (0.071 + sin(angle + hair_part) * 0.022 + cos(angle * 9.0) * 0.0028)
		p.y += smoothstep(0.16, 0.240, p.y) * _soft_peak(p.x - hair_part * 0.063, 0.039) * 0.012
		var strand := cos(angle * 17.0 + p.y * 42.0) * (0.0019 + front * 0.0015)
		p.x += sin(angle) * strand
		p.z += forward * strand
		p.z += front * roots * 0.011
	elif shape == "rucksack":
		p.x = signf(p.x) * pow(absf(sin(angle)), 0.69) * ring.y
		p.z = signf(forward) * pow(absf(forward), 0.71) * ring.z + ring.w
	elif shape == "shoe":
		# The heel is tapered and the widest point sits behind the toes.
		p.x *= 0.90 + _soft_peak(forward - 0.45, 0.52) * 0.21 - smoothstep(0.24, 1.0, -forward) * 0.17
	elif shape == "skirt":
		var fold := sin(angle * 9.0 + p.y * 8.0) * 0.012 * (1.0 - smoothstep(-0.37, 0.10, p.y))
		p.x += sin(angle) * fold
		p.z += forward * fold
	elif shape == "fitted_top":
		var chest := _soft_peak(absf(p.x) - 0.070, 0.062) * _soft_peak(p.y - 0.368, 0.060)
		p.z += 0.014 * chest * smoothstep(0.12, 0.89, forward)
		p.z += forward * 0.0036 * sin(p.y * 111.0 + p.x * 31.0) * _soft_peak(p.y - 0.192, 0.075)
	elif shape == "jacket" or shape == "denim":
		var fold := sin(angle * 4.0 + p.y * 29.0) * 0.0025
		if shape == "denim":
			var gathers := _soft_peak(p.y + 0.425, 0.065) + _soft_peak(p.y + 0.784, 0.041)
			fold += sin(p.y * 150.0 + cos(angle) * 2.5) * gathers * 0.0045
		else:
			fold += cos(angle * 6.0 + p.y * 23.0) * 0.0022
		p.x += sin(angle) * fold
		p.z += forward * fold
	return p


func _soft_peak(delta: float, width: float) -> float:
	var offset := delta / width
	return exp(-offset * offset)


func _volume(parent: Node3D, at: Vector3, size: Vector3, fabric: String) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 9
	_piece(parent, at, size, fabric, mesh)


func _box(parent: Node3D, at: Vector3, size: Vector3, fabric: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	return _piece(parent, at, size, fabric, mesh)


func _trim(parent: Node3D, from: Vector3, to: Vector3, width: float, fabric: String) -> void:
	var axis := to - from
	var seam := _box(parent, (from + to) * 0.5, Vector3(width, width, axis.length()), fabric)
	var up := Vector3.RIGHT if absf(axis.normalized().dot(Vector3.UP)) > 0.94 else Vector3.UP
	seam.quaternion = Basis.looking_at(axis.normalized(), up, true).get_rotation_quaternion()


func _stitch_line(parent: Node3D, points: Array[Vector3], width: float, fabric: String) -> void:
	for i in range(points.size() - 1):
		_trim(parent, points[i], points[i + 1], width, fabric)


func _piece(parent: Node3D, at: Vector3, size: Vector3, fabric: String, mesh: Mesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = wardrobe[fabric]
	part.layers = 2
	part.position = at
	part.scale = size
	parent.add_child(part)
	return part
