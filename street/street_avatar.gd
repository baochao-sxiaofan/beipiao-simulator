extends Node3D

const Surface = preload("res://street/graphite_surface.gdshader")
const Patina = preload("res://street/textures/painted-patina.png")
const Ink = preload("res://street/character_ink.gdshader")
const DIRECTORY := "res://street/avatars/"
const SIDES := ["Right", "Left"]

enum Model { MAN_1, MAN_2, MAN_3, WOMAN_1, WOMAN_2, WOMAN_3, QIAO_YA, YANG_ZIWEN, SHEN_QINGHE, SUN_WENWEN, PLAYER_H35 }
enum Age { YOUNG_ADULT, MIDDLE_AGED, ELDERLY }
enum Hands { RELAXED, UPRIGHT_GRIP, OVER_TABLE, PHONE_LEFT }

const FILES := [
	"asian_m_1_casual.glb", "asian_m_2_casual.glb", "asian_m_3_casual.glb",
	"asian_f_1_casual.glb", "asian_f_2_casual.glb", "asian_f_3_casual.glb",
	"h35/qiao_ya.glb", "h35/yang_ziwen.glb", "h35/shen_qinghe.glb", "h35/sun_wenwen.glb", "h35/player.glb"
]

class Limb:
	var upper: int
	var lower: int
	var end: int
	var top_length: float
	var lower_length: float
	var top_axes: Basis
	var lower_axes: Basis
	var relaxed: Basis

static var sources: Dictionary = {}
static var material_cache: Dictionary = {}
static var aged_faces: Dictionary = {}
static var outline: ShaderMaterial
static var two_sided_hair: Shader
static var shadow_proxy_mesh: CapsuleMesh

var skeleton: Skeleton3D
var shadow_proxy: MeshInstance3D
var rest: Array[Transform3D] = []
var legs: Array[Limb] = []
var arms: Array[Limb] = []
var hips_id: int
var head_id: int
var neck_id := -1
var spine_ids: Array[int] = []
var clavicle_ids: Array[int] = []
var toe_ids: Array[int] = []
var from_skeleton: Transform3D
var to_skeleton: Transform3D
var elder_face := 0.0
var default_pelvis: float
var lower_clavicles := true
var player_rig := false
var finger_flex: Dictionary[int, Array] = {}
var finger_phone: Dictionary[int, Quaternion] = {}
var finger_side: Dictionary[int, int] = {}
var last_grip := -1.0
var last_grip_left := -1.0
var last_phone_grip := false


func setup(model: Model, age: Age, shirt: Color, trousers: Color, driver_hip: float,
		use_shadow_proxy: bool = false) -> bool:
	var path: String = DIRECTORY + FILES[model]
	if not sources.has(model):
		sources[model] = load(path) as PackedScene
	var scene: PackedScene = sources[model]
	if scene == null:
		return false
	var imported := scene.instantiate() as Node3D
	add_child(imported)
	var rigs := imported.find_children("*", "Skeleton3D", true, false)
	if rigs.size() != 1:
		push_error("Expected one character skeleton in " + path)
		return false
	skeleton = rigs[0]
	from_skeleton = global_transform.affine_inverse() * skeleton.global_transform
	to_skeleton = from_skeleton.affine_inverse()
	for id in range(skeleton.get_bone_count()):
		rest.append(from_skeleton * skeleton.get_bone_global_rest(id))
	hips_id = skeleton.find_bone("Hips")
	head_id = skeleton.find_bone("Head")
	if hips_id == -1 or head_id == -1:
		push_error("Character is missing pelvis or head bones in " + path)
		return false
	neck_id = skeleton.find_bone("Neck")
	for spine_name: String in ["Spine", "Spine1", "Spine2"]:
		var spine_id := skeleton.find_bone(spine_name)
		if spine_id >= 0:
			spine_ids.append(spine_id)
	default_pelvis = driver_hip
	for side: String in SIDES:
		legs.append(_limb(side + "UpLeg", side + "Leg", side + "Foot", Vector3.BACK))
		arms.append(_arm(side))
		clavicle_ids.append(skeleton.find_bone(side + "Shoulder"))
		toe_ids.append(skeleton.find_bone(side + "ToeBase"))
	for i in range(2):
		if legs[i] == null or arms[i] == null:
			push_error("Character is missing limb bones in " + path)
			return false
	elder_face = 1.0 if age == Age.ELDERLY else 0.07 if age == Age.MIDDLE_AGED else 0.0
	# H3.5 characters have a relaxed A-pose and their own baked clothing.
	var custom := model in [Model.QIAO_YA, Model.YANG_ZIWEN, Model.SHEN_QINGHE, Model.SUN_WENWEN, Model.PLAYER_H35]
	lower_clavicles = not custom
	_cache_finger_poses()
	_set_running_grip(0.0)
	_materials(imported, shirt, trousers, custom, use_shadow_proxy)
	if use_shadow_proxy:
		_add_shadow_proxy()
	return true


func _add_shadow_proxy() -> void:
	if shadow_proxy_mesh == null:
		shadow_proxy_mesh = CapsuleMesh.new()
		shadow_proxy_mesh.radius = 0.175
		shadow_proxy_mesh.height = 1.64
		shadow_proxy_mesh.radial_segments = 8
		shadow_proxy_mesh.rings = 2
	shadow_proxy = MeshInstance3D.new()
	shadow_proxy.name = "ShadowProxy"
	shadow_proxy.mesh = shadow_proxy_mesh
	shadow_proxy.position = Vector3(0.0, 0.84, 0.0)
	shadow_proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shadow_proxy.visibility_range_end = 28.0
	add_child(shadow_proxy)


func _limb(upper: String, lower: String, ending: String, facing: Vector3) -> Limb:
	var limb := Limb.new()
	limb.upper = skeleton.find_bone(upper)
	limb.lower = skeleton.find_bone(lower)
	limb.end = skeleton.find_bone(ending)
	if mini(limb.upper, mini(limb.lower, limb.end)) < 0:
		return null
	var top_direction := rest[limb.lower].origin - rest[limb.upper].origin
	var lower_direction := rest[limb.end].origin - rest[limb.lower].origin
	limb.top_length = top_direction.length()
	limb.lower_length = lower_direction.length()
	limb.top_axes = _segment_axes(top_direction, facing).inverse() * rest[limb.upper].basis
	limb.lower_axes = _segment_axes(lower_direction, facing).inverse() * rest[limb.lower].basis
	return limb


func _arm(side: String) -> Limb:
	var arm := _limb(side + "Arm", side + "ForeArm", side + "Hand", Vector3.FORWARD)
	if arm == null:
		return null
	var index := skeleton.find_bone(side + "HandIndex1")
	var pinky := skeleton.find_bone(side + "HandPinky1")
	var middle := skeleton.find_bone(side + "HandMiddle1")
	if index < 0 or pinky < 0 or middle < 0:
		return null
	var thumbward := (rest[index].origin - rest[pinky].origin).normalized()
	var forearm := rest[arm.end].origin - rest[arm.lower].origin
	var neutral := _segment_axes(forearm, thumbward).inverse()
	arm.lower_axes = neutral * rest[arm.lower].basis
	var palm_ray := (neutral * (rest[middle].origin - rest[arm.end].origin)).normalized()
	var ease_wrist := Quaternion(palm_ray, palm_ray.slerp(Vector3.UP, 0.64))
	arm.relaxed = Basis(ease_wrist) * neutral * rest[arm.end].basis
	return arm


func follow(body: Node3D, head: Node3D, ankles: Array[Node3D], elbows: Array[Node3D],
		driver_ankle: float, driver_forearm: float, seated: bool, hands: Hands, gait_blend: float,
		running_grip: float, torso_euler: Vector3 = Vector3.ZERO, ride_grips: Array[Vector3] = [],
		ride_axes: Array[Vector3] = [], idle: float = 0.0) -> void:
	var body_pose := body.transform
	var pelvis := rest[hips_id]
	pelvis.origin += body_pose.origin - Vector3.UP * default_pelvis
	if seated:
		pelvis.origin.y -= maxf(0.0, rest[hips_id].origin.y - default_pelvis - 0.018)
	if shadow_proxy != null:
		shadow_proxy.position.y = 0.62 if seated else 0.84
		shadow_proxy.scale.y = 0.72 if seated else 1.0
	pelvis.basis = body_pose.basis * pelvis.basis
	_set_pose(hips_id, pelvis)

	var parent_id := hips_id
	var parent_pose := pelvis
	var chest_basis := body_pose.basis
	var spine_weights: Array[float] = [0.24, 0.34, 0.42]
	for s_idx in range(spine_ids.size()):
		var sid := spine_ids[s_idx]
		var w: float = spine_weights[s_idx] if s_idx < spine_weights.size() else 0.0
		chest_basis = chest_basis * Basis.from_euler(torso_euler * w)
		var sp_offset := rest[parent_id].basis.inverse() * (rest[sid].origin - rest[parent_id].origin)
		var sp_pose := Transform3D(chest_basis * rest[sid].basis, parent_pose.origin + parent_pose.basis * sp_offset)
		_set_pose(sid, sp_pose)
		parent_id = sid
		parent_pose = sp_pose

	var head_rot := head.basis.orthonormalized()
	if neck_id >= 0:
		var neck_rot := chest_basis * Basis.IDENTITY.slerp(head_rot, 0.42)
		var nk_offset := rest[parent_id].basis.inverse() * (rest[neck_id].origin - rest[parent_id].origin)
		var nk_pose := Transform3D(neck_rot * rest[neck_id].basis, parent_pose.origin + parent_pose.basis * nk_offset)
		_set_pose(neck_id, nk_pose)
		parent_id = neck_id
		parent_pose = nk_pose

	var hd_offset := rest[parent_id].basis.inverse() * (rest[head_id].origin - rest[parent_id].origin)
	var head_pose := Transform3D(chest_basis * head_rot * rest[head_id].basis, parent_pose.origin + parent_pose.basis * hd_offset)
	head_pose.origin -= chest_basis.z * (.013*idle)
	_set_pose(head_id, head_pose)

	var spine_top_id: int = hips_id if spine_ids.is_empty() else spine_ids[spine_ids.size() - 1]
	var spine_top_pose := _pose(spine_top_id)
	var actor_space := global_transform.affine_inverse()
	var using_bars := ride_grips.size() == 2 and ride_axes.size() == 2
	for i in range(2):
		var leg := legs[i]
		var foot := actor_space * ankles[i].global_transform
		var driver_foot_y := foot.origin.y
		foot.origin.y += rest[leg.end].origin.y - driver_ankle
		var foot_delta := foot.basis.orthonormalized()
		var forward := foot_delta.z.normalized()
		var foot_pitch := asin(clampf(-forward.y, -0.98, 0.98))
		var ground_weight := 1.0 - smoothstep(driver_ankle + 0.06, driver_ankle + 0.16, driver_foot_y)
		var toe_bend := clampf(foot_pitch - 0.03, 0.0, 0.70) * 0.85 * ground_weight
		_follow_leg(leg, foot.origin, forward, foot_delta, toe_ids[i], toe_bend)

		var elbow := actor_space * elbows[i].global_transform
		var arm := arms[i]
		var driver_shoulder := actor_space * (elbows[i].get_parent() as Node3D).global_position
		var clav_id := clavicle_ids[i]
		if clav_id >= 0:
			var side_sign := -1.0 if i == 0 else 1.0
			var arm_rel := chest_basis.transposed() * (elbow.origin - driver_shoulder)
			var arm_fwd := clampf(arm_rel.z / 0.25, -1.0, 1.0)
			var arm_elev := clampf((arm_rel.y + 0.18) / 0.28, 0.0, 1.0)
			# Compensate for T-pose rest clavicles & add anatomical scapular elevation + protraction.
			var roll := (-side_sign * 0.26 if lower_clavicles else 0.0) - side_sign * arm_elev * (0.05 if using_bars else 0.15)
			var drop := (-0.010 if lower_clavicles else 0.0) + arm_elev * 0.014 - (0.016 if using_bars else 0.0)
			drop -= idle*(.009+side_sign*torso_euler.z*.038)
			roll -= side_sign*.035*idle
			var clav_local := Basis.from_euler(Vector3(0.0, -side_sign * arm_fwd * 0.12, roll))
			var cl_offset := rest[spine_top_id].basis.inverse() * (rest[clav_id].origin - rest[spine_top_id].origin)
			_set_pose(clav_id, Transform3D(chest_basis * clav_local * rest[clav_id].basis,
				spine_top_pose.origin + spine_top_pose.basis * cl_offset + chest_basis.y * drop))
		var shoulder := _pose(arm.upper).origin
		var reach: Array[Vector3] = []
		if using_bars:
			var fallback := ride_grips[i] - shoulder
			var inward := ride_axes[i].normalized() * (1.0 if i == 0 else -1.0)
			var pole := chest_basis * Vector3(-0.20 if i == 0 else 0.20, -0.95, -0.04)
			var wrist := ride_grips[i] - fallback.normalized() * 0.052 + chest_basis.y * 0.005
			reach = _two_bone_reach(arm, wrist - shoulder, pole)
			wrist = ride_grips[i] - reach[1].normalized() * 0.052 + chest_basis.y * 0.005
			reach = _two_bone_reach(arm, wrist - shoulder, pole)
			_follow_arm(i, shoulder, reach, chest_basis, hands, (inward + chest_basis.y * 0.20).normalized())
			continue
		if gait_blend < 1.0:
			var target := elbow * Vector3(0, -driver_forearm, 0.006)
			reach = _two_bone_reach(arm, target - shoulder, elbow.origin - shoulder)
		if gait_blend > 0.0:
			# Retain the authored joint angles on bodies with different arm lengths.
			var animated: Array[Vector3] = [(elbow.origin - driver_shoulder).normalized() * arm.top_length,
				-elbow.basis.y.normalized() * arm.lower_length]
			if gait_blend == 1.0:
				reach = animated
			else:
				reach[0] = reach[0].slerp(animated[0], gait_blend)
				reach[1] = reach[1].slerp(animated[1], gait_blend)
		_follow_arm(i, shoulder, reach, chest_basis, hands,Vector3.ZERO,idle)
	if hands == Hands.PHONE_LEFT:
		_set_hand_grips(0.10, 0.0, true)
	else:
		_set_running_grip(running_grip)


func head_frame() -> Transform3D:
	var pose := _pose(head_id)
	return Transform3D(pose.basis * rest[head_id].basis.inverse(), pose.origin)


func head_attachment() -> Vector3:
	return _pose(head_id).origin


func _cache_finger_poses() -> void:
	for side_idx in range(SIDES.size()):
		var side: String = SIDES[side_idx]
		var pinky := skeleton.find_bone(side + "HandPinky1")
		var index := skeleton.find_bone(side + "HandIndex1")
		var middle := skeleton.find_bone(side + "HandMiddle2")
		var thumb := skeleton.find_bone(side + "HandThumb1")
		if mini(pinky, mini(index, mini(middle, thumb))) < 0:
			continue
		var along := (rest[middle].origin - rest[index].origin).normalized()
		var across := (rest[pinky].origin - rest[index].origin).normalized()
		var palm := across.cross(along).normalized()
		if not lower_clavicles:
			# Lowered A-pose rest hands (Qiao Ya) face inward toward the torso (+X on right, -X on left).
			var inward := Vector3.RIGHT if side_idx == 0 else Vector3.LEFT
			if palm.dot(inward) < 0.0:
				palm = -palm
		elif palm.dot(rest[thumb].origin - rest[index].origin) < 0.0:
			palm = -palm
		for digit: String in ["Index", "Middle", "Ring", "Pinky"]:
			var is_pinky := digit == "Pinky"
			for i in range(1, 4):
				var bone := skeleton.find_bone(side + "Hand" + digit + str(i))
				var next := skeleton.find_bone(side + "Hand" + digit + str(i + 1))
				if bone < 0 or next < 0:
					continue
				var direction := (rest[next].origin - rest[bone].origin).normalized()
				var axis := rest[bone].basis.inverse() * direction.cross(palm).normalized()
				if axis.length_squared() > 0.05:
					var flex: float = [0.16, 0.29, 0.17][i - 1]
					if player_rig:
						flex = [.19,.32,.135][i-1]*{"Index":.92,"Middle":1.09,"Ring":1.24,"Pinky":1.35}[digit]
					var grip: float = [1.38, 1.52, 1.15][i - 1]
					# Phone-cradle curl: wrap 4 fingers snugly around the back and outer edge of the phone.
					var phone_ang: float = ([0.48, 1.12, 0.72] if is_pinky else [0.38, 1.08, 0.76])[i - 1]
					_cache_finger_rotation(bone, axis.normalized(), flex, grip, side_idx, phone_ang)
					if player_rig and i==1:
						# Bring the relaxed fingertips toward the middle finger.
						# Leave the phone and grip targets untouched.
						var inward: float = {"Index":.051,"Middle":.0,"Ring":-.045,"Pinky":-.112}[digit]
						var spread_axis := rest[bone].basis.inverse()*direction.cross(across).normalized()
						finger_flex[bone][0] = finger_flex[bone][0]*Quaternion(spread_axis.normalized(),inward)
		var thumb2 := skeleton.find_bone(side + "HandThumb2")
		var thumb3 := skeleton.find_bone(side + "HandThumb3")
		var thumb4 := skeleton.find_bone(side + "HandThumb4")
		if thumb2 >= 0:
			var thumb_ray := (rest[thumb2].origin - rest[thumb].origin).normalized()
			var thumb_in := (rest[index].origin - rest[thumb].origin).normalized() if lower_clavicles else (palm * 0.92 + Vector3.BACK * 0.39).normalized()
			var thumb_axis := rest[thumb].basis.inverse() * thumb_ray.cross(thumb_in)
			if thumb_axis.length_squared() > 0.05:
				_cache_finger_rotation(thumb, thumb_axis.normalized(), .38 if player_rig else .04, 0.56, side_idx, 1.08)
		if thumb2 >= 0 and thumb3 >= 0:
			var t2_dir := (rest[thumb3].origin - rest[thumb2].origin).normalized()
			var t2_in := (rest[middle].origin - rest[thumb2].origin).normalized() if lower_clavicles else palm
			var t2_axis := rest[thumb2].basis.inverse() * t2_dir.cross(t2_in)
			if t2_axis.length_squared() > 0.05:
				_cache_finger_rotation(thumb2, t2_axis.normalized(), .12 if player_rig else .06, 0.65, side_idx, 0.42)
		if thumb3 >= 0 and thumb4 >= 0:
			var t3_dir := (rest[thumb4].origin - rest[thumb3].origin).normalized()
			var t3_in := (rest[middle].origin - rest[thumb3].origin).normalized() if lower_clavicles else palm
			var t3_axis := rest[thumb3].basis.inverse() * t3_dir.cross(t3_in)
			if t3_axis.length_squared() > 0.05:
				_cache_finger_rotation(thumb3, t3_axis.normalized(), .10 if player_rig else .06, 0.72, side_idx, 0.20)


func _cache_finger_rotation(bone: int, axis: Vector3, relaxed_angle: float, grip_angle: float,
		side_idx: int = 0, phone_angle: float = 0.0) -> void:
	var neutral := skeleton.get_bone_rest(bone).basis.get_rotation_quaternion()
	finger_flex[bone] = [neutral * Quaternion(axis, relaxed_angle), neutral * Quaternion(axis, grip_angle)]
	finger_phone[bone] = neutral * Quaternion(axis, phone_angle)
	finger_side[bone] = side_idx


func _set_running_grip(weight: float) -> void:
	_set_hand_grips(weight, weight, false)


func _set_hand_grips(right_weight: float, left_weight: float, left_phone: bool = false) -> void:
	if is_equal_approx(right_weight, last_grip) and is_equal_approx(left_weight, last_grip_left) and left_phone == last_phone_grip:
		return
	last_grip = right_weight
	last_grip_left = left_weight
	last_phone_grip = left_phone
	for bone in finger_flex:
		var side_idx: int = finger_side.get(bone, 0)
		if left_phone and side_idx == 1 and finger_phone.has(bone):
			skeleton.set_bone_pose_rotation(bone, finger_phone[bone])
			continue
		var relaxed: Quaternion = finger_flex[bone][0]
		var grip: Quaternion = finger_flex[bone][1]
		var w := left_weight if side_idx == 1 else right_weight
		skeleton.set_bone_pose_rotation(bone, relaxed.slerp(grip, w))


func _follow_leg(limb: Limb, target: Vector3, forward: Vector3, foot_delta: Basis,
		toe_id: int = -1, toe_bend: float = 0.0) -> void:
	var top := _pose(limb.upper)
	var reach := _two_bone_reach(limb, target - top.origin, forward)
	var ankle_pos := top.origin + reach[0] + reach[1]
	_set_pose(limb.upper, Transform3D(_segment_axes(reach[0], forward) * limb.top_axes, top.origin))
	_set_pose(limb.lower, Transform3D(_segment_axes(reach[1], forward) * limb.lower_axes, top.origin + reach[0]))
	_set_pose(limb.end, Transform3D(foot_delta * rest[limb.end].basis, ankle_pos))
	if toe_id >= 0:
		var toe_pos := ankle_pos + (foot_delta * (rest[toe_id].origin - rest[limb.end].origin))
		var toe_basis := Basis(foot_delta.x, -toe_bend) * foot_delta * rest[toe_id].basis
		_set_pose(toe_id, Transform3D(toe_basis, toe_pos))


func _follow_arm(side: int, shoulder: Vector3, reach: Array[Vector3], chest: Basis, hands: Hands,
		grip_axis: Vector3 = Vector3.ZERO, idle: float = 0.0) -> void:
	var arm := arms[side]
	var across := lerpf(1.0, -1.0, float(side))
	var direction := reach[1].normalized()
	var local_ray := chest.transposed() * direction
	# Transport the forward thumb from a relaxed arm to the new forearm angle.
	# Projecting the old elbow axis directly had reversed the palm and the back of the hand.
	var neutral_thumb := chest * (Quaternion(Vector3.DOWN, local_ray) * Vector3.BACK)
	var thumbward := neutral_thumb
	if not grip_axis.is_zero_approx():
		var usable := grip_axis - direction * grip_axis.dot(direction)
		thumbward = neutral_thumb.lerp(grip_axis, smoothstep(0.18, 0.78, usable.length()) * 0.82)
	elif hands == Hands.PHONE_LEFT:
		if side == 1:
			# Hold the left forearm naturally upright-angled so the phone stays portrait and tilted toward her face.
			var phone_thumb := (chest.x * 0.34 + chest.y * 0.92 - chest.z * 0.18).normalized()
			var usable := phone_thumb - direction * phone_thumb.dot(direction)
			thumbward = neutral_thumb.lerp(phone_thumb, smoothstep(0.15, 0.55, usable.length()))
	elif hands != Hands.RELAXED:
		var grip := chest.y if hands == Hands.UPRIGHT_GRIP else chest.x * across
		var usable := grip - direction * grip.dot(direction)
		thumbward = neutral_thumb.lerp(grip, smoothstep(0.17, 0.68, usable.length()))
	thumbward = Basis(direction,-across*.19*idle)*thumbward
	var forearm := _segment_axes(reach[1], thumbward)
	var upper_arm := _segment_axes(reach[0], -chest.z)
	_set_pose(arm.upper, Transform3D(upper_arm * arm.top_axes, shoulder))
	_set_pose(arm.lower, Transform3D(forearm * arm.lower_axes, shoulder + reach[0]))
	var wrist_basis := forearm * arm.relaxed
	if idle>0.0:
		wrist_basis = Basis(chest.x,.14*idle)*Basis(chest.z,-across*.058*idle)*wrist_basis
	if hands == Hands.PHONE_LEFT and side == 1:
		# Turn the left wrist gently inward toward her face so the screen faces her eyes cleanly.
		wrist_basis = Basis(forearm.z, -0.26) * wrist_basis
	_set_pose(arm.end, Transform3D(wrist_basis, shoulder + reach[0] + reach[1]))


func _two_bone_reach(limb: Limb, ray: Vector3, bend: Vector3) -> Array[Vector3]:
	var length := clampf(ray.length(), absf(limb.top_length - limb.lower_length) + 0.002,
		limb.top_length + limb.lower_length - 0.002)
	var direction := ray.normalized() if ray.length_squared() > 0.000001 else Vector3.DOWN
	var perpendicular := bend - direction * bend.dot(direction)
	if perpendicular.length_squared() < 0.0001:
		perpendicular = Vector3.BACK - direction * direction.z
	if perpendicular.length_squared() < 0.0001:
		perpendicular = Vector3.UP - direction * direction.y
	var reach := (limb.top_length * limb.top_length - limb.lower_length * limb.lower_length + length * length) / (2.0 * length)
	var hinge := direction * reach + perpendicular.normalized() * sqrt(maxf(0.0, limb.top_length * limb.top_length - reach * reach))
	return [hinge, direction * length - hinge]


func _segment_axes(direction: Vector3, facing: Vector3) -> Basis:
	var up := direction.normalized()
	var side := up.cross(facing)
	if side.length_squared() < 0.001:
		side = up.cross(Vector3.RIGHT)
	if side.length_squared() < 0.001:
		side = up.cross(Vector3.UP)
	side = side.normalized()
	return Basis(side, up, side.cross(up))


func _pose(id: int) -> Transform3D:
	return from_skeleton * skeleton.get_bone_global_pose(id)


func _set_pose(id: int, pose: Transform3D) -> void:
	skeleton.set_bone_global_pose(id, to_skeleton * pose)


func _materials(imported: Node3D, shirt: Color, trousers: Color, use_imported_materials: bool,
		use_shadow_proxy: bool = false) -> void:
	if outline == null:
		outline = ShaderMaterial.new()
		outline.shader = Ink
		outline.set_shader_parameter("ink_width", 0.0021)
	for part: MeshInstance3D in imported.find_children("*", "MeshInstance3D", true, false):
		# ufbx adds small bind-pose bounds to skinned submeshes. Include reaching and seated poses.
		part.extra_cull_margin = 0.90
		part.layers = 2
		if use_shadow_proxy:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.visibility_range_end = 34.0
		# Keep the character's own skin and outfit atlas.
		if use_imported_materials:
			continue
		if part.name.begins_with("H_DDS"):
			part.material_overlay = outline
			if player_rig:
				part.material_overlay = outline.duplicate()
				part.material_overlay.set_shader_parameter("ink_width",.00105)
			if elder_face == 1.0:
				part.mesh = _older_face(part.mesh as ArrayMesh)
		_apply_palette(part,shirt,trousers)


func _apply_palette(part: MeshInstance3D, shirt: Color, trousers: Color) -> void:
	var hair := part.name.begins_with("h_wig")
	if hair and two_sided_hair == null:
		two_sided_hair = Shader.new()
		two_sided_hair.code = Surface.code.replace("render_mode diffuse_burley, specular_schlick_ggx;",
			"render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;")
	for slot in range(part.mesh.get_surface_count()):
		var original := part.mesh.surface_get_material(slot) as BaseMaterial3D
		if original == null or original.albedo_texture == null:
			continue
		var key := [original, shirt, trousers, elder_face, player_rig]
		var material: ShaderMaterial
		if material_cache.has(key):
			material = material_cache[key]
		else:
			material = ShaderMaterial.new()
			material.shader = two_sided_hair if hair else Surface
			material.set_shader_parameter("tint", Color.WHITE)
			material.set_shader_parameter("finish", 6)
			material.set_shader_parameter("grain", .07 if player_rig else .14)
			material.set_shader_parameter("patina_strength", .36 if player_rig else .65)
			material.set_shader_parameter("shadow_hatching", 0.58)
			material.set_shader_parameter("patina_texture", Patina)
			material.set_shader_parameter("local_patina", true)
			material.set_shader_parameter("avatar_albedo_enabled", true)
			material.set_shader_parameter("avatar_albedo", original.albedo_texture)
			material.set_shader_parameter("avatar_clip_alpha", original.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED)
			material.set_shader_parameter("avatar_shirt", shirt)
			material.set_shader_parameter("avatar_trousers", trousers)
			material.set_shader_parameter("avatar_age", elder_face)
			material_cache[key] = material
		part.set_surface_override_material(slot, material)


func _older_face(source: ArrayMesh) -> ArrayMesh:
	if aged_faces.has(source):
		return aged_faces[source]
	var shaped := ArrayMesh.new()
	var scalp_top := source.get_aabb().end.y
	for i in range(source.get_surface_count()):
		var arrays := source.surface_get_arrays(i)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for j in range(vertices.size()):
			var p := vertices[j]
			var height := p.y - scalp_top
			if height < -0.27:
				continue
			var cheek := smoothstep(-0.240, -0.199, height) * (1.0 - smoothstep(-0.153, -0.12, height))
			var temple := smoothstep(-0.168, -0.138, height) * (1.0 - smoothstep(-0.092, -0.047, height))
			var side := smoothstep(0.033, 0.063, absf(p.x))
			var front := smoothstep(0.062, 0.147, p.z)
			p.x -= signf(p.x) * side * (temple * 0.0071 + cheek * 0.0034)
			p.z -= front * side * cheek * 0.0067
			p.y -= front * cheek * 0.0072
			vertices[j] = p
		arrays[Mesh.ARRAY_VERTEX] = vertices
		var flags := source.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		shaped.add_surface_from_arrays(source.surface_get_primitive_type(i), arrays, [], {}, flags)
		shaped.surface_set_material(i, source.surface_get_material(i))
	aged_faces[source] = shaped
	return shaped
