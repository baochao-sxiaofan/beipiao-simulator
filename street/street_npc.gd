extends "res://street/street_actor.gd"

const Typeface = preload("res://scripts/typeface.gd")

enum Role { PEDESTRIAN, TEA_CLERK, PROMOTER, BOUTIQUE_CLERK, REALTY_AGENT, FLORIST, VENDOR, GRILL_COOK, PHONE, DINER, CHESS, STREET_WOMAN, ROOM_WOMAN, NOODLE_OWNER, QIAO_YA, WELDER, JOB_SEEKER, GUARD, FRUIT_SELLER, PATIO_GUEST }

const Layout = preload("res://street/street_layout.gd")
const WELD_ROD_TIP := Vector3(0.0, -0.14, 0.18)

var role := Role.PEDESTRIAN
var outfit := "#737e78"
var trousers := "#595850"
var hair_color := "#37312c"
var skin_color := "#ad9079"
var long_hair := false
var tied_hair := false
var carries_bag := false
var prop: Node3D
var eyewear_anchor: Node3D
var skirt: MeshInstance3D
var weld_arc: Node3D
var weld_flash: MeshInstance3D
var weld_light: OmniLight3D
var weld_sparks: CPUParticles3D
var _render_culled := false
var talking := false
var attention := 0.0
var glance_target := 0.0
var glance := 0.0
var tempo := 1.0


func look_toward(player: Vector2, delta: float) -> void:
	var ray := player - Vector2(position.x,position.z)
	var yaw := angle_difference(rotation.y, atan2(ray.x,ray.y))
	var interested := talking or (ray.length_squared() < 10.0 and absf(yaw) < 1.15)
	glance_target = clampf(yaw,-.52,.52) if interested else 0.0
	glance = lerpf(glance,glance_target,1.0-exp(-delta*6.0))
	attention = move_toward(attention,1.0 if talking else 0.0,delta*3.6)


func set_render_culled(culled: bool) -> void:
	if _render_culled == culled:
		return
	_render_culled = culled
	for child in get_children():
		if child is Node3D:
			(child as Node3D).visible = not culled


func _ready() -> void:
	player_rig = false
	tempo = .91 + float(posmod(hash(name), 21)) * .009
	wears_backpack = false
	short_sleeves = role in [Role.TEA_CLERK, Role.PROMOTER]
	rolled_sleeves = rolled_sleeves and role == Role.PEDESTRIAN and not short_sleeves
	if role == Role.VENDOR:
		face_shape = Vector3(1.04, 0.97, 0.93)
		jacket_textile = 3
		shoe_width_scale = 0.92
		shoe_length_scale = 0.94
	elif young_woman:
		face_shape *= Vector3(0.95, 1.03, 0.94)
		jacket_textile = 3
		shoe_width_scale = 0.88
		shoe_length_scale = 0.92
	super._ready()
	var custom_avatar := avatar != null and avatar_model in [Avatar.Model.QIAO_YA, Avatar.Model.YANG_ZIWEN, Avatar.Model.SUN_WENWEN, Avatar.Model.SHEN_QINGHE]
	if not custom_avatar and role in [Role.TEA_CLERK, Role.PROMOTER, Role.FLORIST, Role.VENDOR, Role.GRILL_COOK, Role.NOODLE_OWNER, Role.FRUIT_SELLER]:
		_build_apron()
	if role == Role.PROMOTER:
		_build_cap()
	elif not custom_avatar and role in [Role.TEA_CLERK, Role.CHESS]:
		_build_reading_glasses()
	match role:
		Role.TEA_CLERK:
			_build_shaker()
		Role.PROMOTER:
			_build_leaflets()
		Role.BOUTIQUE_CLERK:
			if not custom_avatar: _box(body, Vector3(-0.088, 0.376, 0.127), Vector3(0.055, 0.025, 0.008), "paper")
		Role.REALTY_AGENT:
			_box(body, Vector3(-0.088, 0.370, 0.128), Vector3(0.056, 0.032, 0.009), "paper")
		Role.FLORIST:
			prop = _joint(body, "FloristShears", Vector3.ZERO)
			_box(prop, Vector3(0, 0.035, 0.055), Vector3(0.016, 0.012, 0.12), "steel")
			_box(prop, Vector3(0, 0.015, -0.025), Vector3(0.032, 0.022, 0.065), "apron")
		Role.NOODLE_OWNER:
			if name == &"NoodleOwner" or name == &"RiceBowlOwner" or name == &"WenmingBarista":
				prop = _joint(body,"ServingBowl",Vector3.ZERO)
				_shell(prop,"GlazedCeramic",[Vector4(-.045,.049,.049,0),Vector4(-.036,.06,.06,0),
					Vector4(.025,.096,.096,0),Vector4(.038,.097,.097,0)],"paper")
				_shell(prop,"Rim",[Vector4(.029,.098,.098,0),Vector4(.036,.098,.098,0)],"hardware")
		Role.PATIO_GUEST:
			prop = _joint(body,"PaperCup",Vector3.ZERO)
			_shell(prop,"Cup",[Vector4(-.053,.031,.031,0),Vector4(.056,.042,.042,0)],"paper")
			_shell(prop,"Sleeve",[Vector4(-.033,.035,.035,0),Vector4(.028,.041,.041,0)],"bag_edge")
			_shell(prop,"Lid",[Vector4(.053,.044,.044,0),Vector4(.067,.043,.043,0)],"hardware")
		Role.DINER:
			prop = _joint(body,"Chopsticks",Vector3.ZERO)
			for side in [-1.0,1.0]:
				_trim(prop,Vector3(side*.009,.046,-.056),Vector3(side*.003,-.084,.107),.005,"bag_edge")
		Role.JOB_SEEKER:
			prop = _joint(body,"JobSlip",Vector3.ZERO)
			_box(prop,Vector3.ZERO,Vector3(.162,.207,.005),"paper")
			for i in 4:
				_box(prop,Vector3(-.01,.072-i*.025,-.003),Vector3(.105,.006,.001),"bag_edge")
		Role.VENDOR, Role.GRILL_COOK:
			_build_tongs()
		Role.PHONE:
			prop = _joint(body, "Phone", Vector3.ZERO)
			_box(prop, Vector3.ZERO, Vector3(0.071, 0.124, 0.014), "hair")
			_box(prop, Vector3(0, 0.005, -0.009), Vector3(0.063, 0.109, 0.004), "hardware")
		Role.QIAO_YA:
			_build_qiao_ya_phone()
		Role.WELDER:
			_build_welding_gear()
	if carries_bag:
		_build_shoulder_bag()
	# Keep only ShadowProxy casting the character shadow; disable shadows on tiny hand props/accessories.
	for item in find_children("*", "MeshInstance3D", true, false):
		var mi := item as MeshInstance3D
		if mi.name != "ShadowProxy" and mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _palette() -> Dictionary:
	var palette := super._palette()
	palette.merge({
		"jacket": outfit, "jacket_seam": Color(outfit).darkened(0.27).to_html(false),
		"lining": Color(outfit).lightened(0.26).to_html(false), "pants": trousers,
		"denim_seam": Color(trousers).darkened(0.22).to_html(false),
		"skin": skin_color, "skin_shade": Color(skin_color).darkened(0.24).to_html(false),
		"hair": hair_color, "hair_light": Color(hair_color).lightened(0.13).to_html(false),
		"shoe_edge": "#897b6c" if long_hair else "#665c52",
		"skirt": trousers,
		"apron": "#9b3b3b" if role == Role.TEA_CLERK else "#3e4647" if role == Role.PROMOTER else "#687366",
		"paper": "#d7c7a7", "badge_red": "#a0463c", "steel": "#a6a9a3"
	}, true)
	if wears_skirt:
		palette["leg_skin"] = skin_color
	if role == Role.NOODLE_OWNER:
		palette["apron"] = "#705647"
	elif role == Role.FLORIST:
		palette["apron"] = "#4f6855"
	return palette


func _use_shadow_proxy() -> bool:
	return true


func _piece(parent: Node3D, at: Vector3, size: Vector3, fabric: String, mesh: Mesh) -> MeshInstance3D:
	var part := super._piece(parent, at, size, fabric, mesh)
	if avatar != null:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.visibility_range_end = 34.0
	return part


func _add_character_fill() -> void:
	pass


func _build_torso() -> void:
	if not young_woman:
		super._build_torso()
		return
	_build_fitted_top()
	if not wears_skirt:
		_shell(body, "FittedTrouserWaist", [
			Vector4(-0.141, 0.126, 0.086, -0.013), Vector4(-0.090, 0.172, 0.105, -0.023),
			Vector4(-0.019, 0.184, 0.118, -0.027), Vector4(0.034, 0.174, 0.107, -0.019),
			Vector4(0.080, 0.158, 0.101, -0.009), Vector4(0.118, 0.140, 0.087, -0.002)
		], "pants", "denim")
		return
	skirt = _shell(body, "CottonSkirt", [
		Vector4(-0.395, 0.226, 0.186, -0.004), Vector4(-0.381, 0.225, 0.183, -0.003),
		Vector4(-0.302, 0.212, 0.168, -0.011), Vector4(-0.174, 0.201, 0.142, -0.027),
		Vector4(-0.079, 0.193, 0.125, -0.029), Vector4(-0.013, 0.185, 0.117, -0.022),
		Vector4(0.058, 0.159, 0.104, -0.010), Vector4(0.119, 0.138, 0.096, -0.002),
		Vector4(0.154, 0.130, 0.092, 0.002)
	], "skirt", "skirt")
	skirt.material_overlay = contour.duplicate()
	_shell(body, "SewnSkirtWaistband", [Vector4(0.127, 0.138, 0.097, 0),
		Vector4(0.145, 0.134, 0.095, 0.002), Vector4(0.156, 0.132, 0.094, 0.002)], "denim_seam")


func _build_fitted_top() -> void:
	var rows: Array[Vector4] = []
	if wears_skirt:
		rows.append(Vector4(0.135, 0.129, 0.090, 0.001))
	else:
		rows.append_array([
			Vector4(0.004, 0.184, 0.121, -0.024), Vector4(0.035, 0.179, 0.115, -0.021),
			Vector4(0.078, 0.161, 0.104, -0.011), Vector4(0.133, 0.140, 0.094, -0.002)
		])
	rows.append_array([
		Vector4(0.177, 0.126, 0.087, 0.001), Vector4(0.226, 0.128, 0.086, 0.005),
		Vector4(0.270, 0.138, 0.091, 0.008), Vector4(0.306, 0.149, 0.099, 0.013),
		Vector4(0.341, 0.162, 0.113, 0.020), Vector4(0.381, 0.170, 0.118, 0.020),
		Vector4(0.409, 0.176, 0.112, 0.012), Vector4(0.451, 0.176, 0.103, 0.001),
		Vector4(0.495, 0.155, 0.086, -0.004), Vector4(0.533, 0.109, 0.069, 0.002),
		Vector4(0.553, 0.067, 0.057, 0.003)
	])
	_shell(body, "FittedKnitTop", rows, "jacket", "fitted_top")
	_shell(body, "BoundNeckline", [Vector4(0.540, 0.090, 0.065, 0.003),
		Vector4(0.553, 0.071, 0.060, 0.004), Vector4(0.570, 0.059, 0.053, 0.007)], "lining")
	for sign_x in [-1.0, 1.0]:
		var side := float(sign_x)
		_stitch_line(body, [Vector3(side * 0.070, 0.492, 0.067), Vector3(side * 0.120, 0.499, 0.048),
			Vector3(side * 0.154, 0.476, 0.034)], 0.004, "lining")


func _pose() -> void:
	super._pose()
	if skirt != null:
		var torso_to_local := body.transform.affine_inverse()
		var left := torso_to_local * (hips[0].transform * knees[0].position)
		var right := torso_to_local * (hips[1].transform * knees[1].position)
		var front := maxf(0.190, maxf(left.z, right.z) + 0.104)
		var back := maxf(0.190, -minf(left.z, right.z) + 0.104)
		var fit := Vector2((front - back) * 0.52, (front + back) / 0.372 - 1.0)
		(skirt.material_override as ShaderMaterial).set_shader_parameter("garment_fit", fit)
		(skirt.material_overlay as ShaderMaterial).set_shader_parameter("garment_fit", fit)
		skirt.rotation.x = sin(phase * TAU * 2.0) * stride_weight * 0.025
		skirt.rotation.z = sin(phase * TAU) * stride_weight * 0.031
		# Keep the leg mesh underneath the cloth when the knee pushes into the skirt.
		var up := skirt.global_basis.y.normalized()
		var hem := skirt.to_global(Vector3(0, -0.389, 0))
		var fabric_cover := Vector4(up.x, up.y, up.z, up.dot(hem))
		wardrobe["leg_skin"].set_shader_parameter("skirt_cut_plane", fabric_cover)
		covered_leg_ink.set_shader_parameter("skirt_cut_plane", fabric_cover)


func _build_head() -> void:
	super._build_head()
	if role == Role.VENDOR:
		_volume(head, Vector3(0, 0.145, -0.100), Vector3(0.114, 0.111, 0.106), "hair")
		for i in range(3):
			_volume(head, Vector3(-0.020 + i * 0.019, 0.153 + i * 0.008, -0.132),
				Vector3(0.030, 0.075 - i * 0.011, 0.038), "hair_light")
		for side in [-1.0, 1.0]:
			_volume(head, Vector3(side * 0.076, 0.125, -0.015), Vector3(0.023, 0.086, 0.060), "hair_light")
			_trim(head, Vector3(side * 0.047, 0.100, 0.064), Vector3(side * 0.059, 0.093, 0.054), 0.003, "skin_shade")
			_trim(head, Vector3(side * 0.022, 0.068, 0.079), Vector3(side * 0.031, 0.053, 0.072), 0.003, "skin_shade")
	elif tied_hair:
		var tie := _joint(head, "LowPonytail", Vector3(0.0, 0.106, -0.081))
		_shell(tie, "TiedHair", [Vector4(-0.168, 0.010, 0.016, -0.049),
			Vector4(-0.124, 0.024, 0.030, -0.047), Vector4(-0.068, 0.039, 0.035, -0.030),
			Vector4(-0.013, 0.032, 0.031, -0.018), Vector4(0.031, 0.023, 0.023, -0.011)
		], "hair", "hairline")
		_volume(tie, Vector3(0, 0.022, -0.017), Vector3(0.048, 0.037, 0.039), "bag_edge")
	elif long_hair:
		_shell(head, "LayeredHairAtNape", [Vector4(-0.096, 0.042, 0.032, -0.094),
			Vector4(-0.043, 0.067, 0.045, -0.083), Vector4(0.023, 0.082, 0.052, -0.076),
			Vector4(0.106, 0.084, 0.052, -0.063), Vector4(0.175, 0.076, 0.048, -0.040),
			Vector4(0.207, 0.053, 0.028, -0.032)], "hair", "hairline")
		for side in [-1.0, 1.0]:
			var lock := _joint(head, "TempleLock", Vector3(side * 0.067, 0, -0.006))
			lock.rotation.z = side * 0.12
			_shell(lock, "HairLock", [Vector4(-0.035, 0.006, 0.008, -0.037),
				Vector4(0.001, 0.014, 0.017, -0.027), Vector4(0.060, 0.022, 0.030, -0.010),
				Vector4(0.117, 0.023, 0.033, 0.005), Vector4(0.176, 0.017, 0.015, 0.023)
			], "hair", "hairline")
			if role == Role.BOUTIQUE_CLERK:
				_volume(head, Vector3(side * 0.081, 0.074, 0.014), Vector3(0.011, 0.020, 0.013), "hardware")


func _build_apron() -> void:
	var apron := _joint(body, "WorkApron", Vector3(0, 0.025, 0.055 if role == Role.PROMOTER else 0.041))
	_shell(apron, "ApronSkirt", [
		Vector4(-0.308, 0.177, 0.022, 0.130), Vector4(-0.121, 0.180, 0.022, 0.124),
		Vector4(0.081, 0.170, 0.026, 0.101), Vector4(0.146, 0.143, 0.026, 0.107)
	], "apron")
	_shell(apron, "ApronBib", [
		Vector4(0.105, 0.146, 0.023, 0.108), Vector4(0.253, 0.128, 0.024, 0.108),
		Vector4(0.412, 0.103, 0.017, 0.125), Vector4(0.438, 0.093, 0.014, 0.123)
	], "apron")
	for side in [-1.0, 1.0]:
		_stitch_line(apron, [Vector3(side * 0.090, 0.420, 0.131), Vector3(side * 0.072, 0.506, 0.103),
			Vector3(side * 0.058, 0.536, 0.070)], 0.025, "apron")
		_stitch_line(apron, [Vector3(side * 0.141, 0.116, 0.123), Vector3(side * 0.177, 0.124, 0.009),
			Vector3(side * 0.143, 0.138, -0.101), Vector3(0, 0.143, -0.117)], 0.022, "apron")
	_box(apron, Vector3(0, -0.039, 0.151), Vector3(0.189, 0.118, 0.020), "apron")
	_trim(apron, Vector3(-0.096, 0.019, 0.161), Vector3(0.096, 0.019, 0.161), 0.009, "jacket_seam")
	if role in [Role.TEA_CLERK, Role.PROMOTER]:
		_box(apron, Vector3(-0.026, 0.351, 0.147), Vector3(0.091, 0.047, 0.010), "paper")
		_box(apron, Vector3(-0.051, 0.352, 0.154), Vector3(0.025, 0.026, 0.004), "badge_red")


func _build_cap() -> void:
	eyewear_anchor = _joint(self, "UniformCapAnchor", Vector3.ZERO)
	_shell(eyewear_anchor, "UniformCap", [
		Vector4(0.111, 0.097, 0.100, -0.015), Vector4(0.137, 0.097, 0.104, -0.014),
		Vector4(0.168, 0.091, 0.094, -0.017), Vector4(0.198, 0.067, 0.067, -0.018),
		Vector4(0.215, 0.033, 0.037, -0.014)
	], "badge_red")
	_volume(eyewear_anchor, Vector3(0, 0.114, 0.087), Vector3(0.163, 0.016, 0.116), "badge_red")
	_box(eyewear_anchor, Vector3(0, 0.147, 0.095), Vector3(0.033, 0.022, 0.007), "paper")
	_sync_avatar()


func _build_reading_glasses() -> void:
	eyewear_anchor = _joint(self, "ReadingGlassesAnchor", Vector3.ZERO)
	var rim := "hardware" if avatar_model == Avatar.Model.MAN_2 else "hair"
	for side: float in [-1.0, 1.0]:
		var frames: Array[Vector3] = []
		for i in range(13):
			var angle := float(i) / 12.0 * TAU
			frames.append(Vector3(side * 0.036 + cos(angle) * 0.031, 0.059 + sin(angle) * 0.017, 0.093))
		_stitch_line(eyewear_anchor, frames, 0.003, rim)
		_trim(eyewear_anchor, Vector3(side * 0.066, 0.067, 0.094), Vector3(side * 0.078, 0.058, -0.017), 0.003, rim)
	_trim(eyewear_anchor, Vector3(-0.006, 0.062, 0.094), Vector3(0.006, 0.062, 0.094), 0.003, rim)
	_sync_avatar()


func _sync_avatar(hands: Avatar.Hands = Avatar.Hands.RELAXED, use_arm_angles: bool = true) -> void:
	if role == Role.PEDESTRIAN and use_arm_angles:
		head.rotation.y += glance * .65
	super._sync_avatar(hands, use_arm_angles)
	if eyewear_anchor != null:
		eyewear_anchor.position = avatar.head_attachment() if avatar != null else body.transform * head.position
		eyewear_anchor.basis = (body.basis * head.basis).orthonormalized()


func _build_shoulder_bag() -> void:
	var upper := Vector3(-0.112, 0.507, -0.005) if young_woman else Vector3(-0.132, 0.511, -0.009)
	var chest_depth := 0.125 if young_woman else 0.111
	var waist_depth := 0.096 if young_woman else 0.112
	_bag_webbing([upper, Vector3(-0.110, 0.474, 0.073), Vector3(-0.084, 0.383, chest_depth),
		Vector3(-0.036, 0.285, 0.105), Vector3(0.011, 0.198, waist_depth),
		Vector3(0.087, 0.103, 0.082), Vector3(0.171, 0.015, 0.044)], Vector3.BACK)
	_bag_webbing([upper, Vector3(-0.104, 0.474, -0.073), Vector3(-0.078, 0.396, -0.093),
		Vector3(-0.018, 0.285, -0.093), Vector3(0.051, 0.177, -0.091),
		Vector3(0.171, 0.015, -0.059)], Vector3.FORWARD)
	_volume(body, Vector3(0.175, 0.011, -0.018), Vector3(0.168, 0.223, 0.114), "bag")
	_box(body, Vector3(0.207, 0.038, 0.036), Vector3(0.076, 0.055, 0.017), "bag_edge")


func _bag_webbing(points: Array[Vector3], face: Vector3) -> void:
	for i in range(1, points.size()):
		var axis := points[i] - points[i - 1]
		var segment := _box(body, points[i - 1] + axis * 0.5, Vector3(0.024, 0.004, axis.length() + 0.003), "bag_edge")
		segment.basis = Basis.looking_at(axis.normalized(), face, true).scaled_local(segment.scale)


func _build_shaker() -> void:
	prop = _joint(body, "StainlessTeaShaker", Vector3.ZERO)
	_shell(prop, "ShakerCup", [Vector4(-0.096, 0.038, 0.038, 0), Vector4(-0.085, 0.041, 0.041, 0),
		Vector4(0.060, 0.053, 0.053, 0), Vector4(0.073, 0.054, 0.054, 0)], "steel")
	_shell(prop, "ShakerLid", [Vector4(0.058, 0.052, 0.052, 0), Vector4(0.077, 0.052, 0.052, 0),
		Vector4(0.096, 0.036, 0.036, 0), Vector4(0.109, 0.034, 0.034, 0)], "hardware")


func _build_leaflets() -> void:
	prop = _joint(body, "WallacePromotionLeaflets", Vector3.ZERO)
	_box(prop, Vector3.ZERO, Vector3(0.152, 0.207, 0.020), "paper")
	_box(prop, Vector3(0, 0.062, 0.011), Vector3(0.152, 0.049, 0.005), "badge_red")
	for i in range(3):
		_box(prop, Vector3(-0.004, -0.013 - i * 0.027, 0.012), Vector3(0.113 - i * 0.012, 0.007, 0.004), "bag_edge")
	var title := Label3D.new()
	title.text = "今日套餐"
	title.font = Typeface.at_weight(700)
	title.font_size = 40
	title.outline_size = 0
	title.pixel_size = 0.00077
	title.shaded = true
	title.modulate = Color("#f2e8d1")
	title.position = Vector3(0, 0.062, 0.018)
	prop.add_child(title)


func _build_tongs() -> void:
	prop = _joint(body, "GrillTongs", Vector3.ZERO)
	for side in [-1.0, 1.0]:
		_trim(prop, Vector3(0, 0, -0.030), Vector3(side * 0.024, -0.046, 0.278), 0.013, "steel")
		_box(prop, Vector3(side * 0.023, -0.048, 0.246), Vector3(0.024, 0.014, 0.071), "steel")


func _build_qiao_ya_phone() -> void:
	var parent := body
	if avatar != null:
		var hand := BoneAttachment3D.new()
		hand.name = "PhoneGrip"
		hand.bone_name = "LeftHand"
		avatar.skeleton.add_child(hand)
		parent = hand
	prop = _joint(parent, "QiaoYaPhone", Vector3.ZERO)
	if avatar != null:
		# Seat the smartphone inside the left palm cavity so the 4 curled fingers wrap its back/right edge
		# and the opposed thumb rests on the front-left screen edge.
		prop.position = Vector3(-0.025, -0.056, 0.032)
		prop.basis = Basis.looking_at(Vector3(-0.97, 0.23, 0.0), Vector3(0.04, -0.06, 1.0))
	_box(prop, Vector3.ZERO, Vector3(0.064, 0.134, 0.008), "hair")
	var screen := MeshInstance3D.new()
	var quad := BoxMesh.new()
	quad.size = Vector3(0.059, 0.120, 0.002)
	screen.mesh = quad
	screen.position = Vector3(0.0, 0.002, -0.0045)
	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color("#1e242c")
	screen_mat.emission_enabled = true
	screen_mat.emission = Color("#8aa4be")
	screen_mat.emission_energy_multiplier = 0.28
	screen_mat.roughness = 0.25
	screen.material_override = screen_mat
	prop.add_child(screen)


func _build_welding_gear() -> void:
	eyewear_anchor = _joint(self, "WeldingHelmet", Vector3.ZERO)
	_volume(eyewear_anchor, Vector3(0.0, 0.103, 0.012), Vector3(0.202, 0.194, 0.204), "hair_light")
	var mask := _box(eyewear_anchor, Vector3(0.0, 0.014, 0.105), Vector3(0.195, 0.206, 0.075), "hair")
	mask.rotation.x = -0.17
	_box(eyewear_anchor, Vector3(0.0, 0.054, 0.148), Vector3(0.127, 0.067, 0.018), "hardware")
	_box(eyewear_anchor, Vector3(0.0, 0.053, 0.159), Vector3(0.108, 0.050, 0.009), "bag_edge")
	for side: float in [-1.0, 1.0]:
		_box(eyewear_anchor, Vector3(side * 0.097, 0.035, 0.034), Vector3(0.025, 0.092, 0.110), "hair")

	prop = _joint(body, "ElectrodeHolder", Vector3.ZERO)
	_trim(prop, Vector3(0.0, -0.026, -0.092), Vector3(0.0, 0.009, 0.066), 0.040, "bag_edge")
	_box(prop, Vector3(0.0, 0.005, 0.057), Vector3(0.044, 0.050, 0.045), "hardware")
	_trim(prop, Vector3(0.0, 0.004, 0.064), WELD_ROD_TIP, 0.010, "steel")

	weld_arc = _joint(self, "WeldArc", Vector3.ZERO)
	var arc_material := StandardMaterial3D.new()
	arc_material.albedo_color = Color("#c1edff")
	arc_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var core := SphereMesh.new()
	core.radius = 0.023
	core.height = 0.046
	core.material = arc_material
	weld_flash = MeshInstance3D.new()
	weld_flash.mesh = core
	weld_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weld_arc.add_child(weld_flash)
	weld_light = OmniLight3D.new()
	weld_light.light_color = Color("#a1d8ff")
	weld_light.omni_range = 1.55
	weld_light.omni_attenuation = 1.65
	weld_arc.add_child(weld_light)

	var spark_material := StandardMaterial3D.new()
	spark_material.albedo_color = Color("#ffd392")
	spark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var spark := BoxMesh.new()
	spark.size = Vector3(0.009, 0.043, 0.009)
	spark.material = spark_material
	weld_sparks = CPUParticles3D.new()
	weld_sparks.name = "WeldSparks"
	weld_sparks.amount = 28
	weld_sparks.lifetime = 0.29
	weld_sparks.direction = Vector3(0.06, 1.0, 0.10)
	weld_sparks.spread = 62.0
	weld_sparks.gravity = Vector3(0.0, -10.0, 0.0)
	weld_sparks.initial_velocity_min = 1.5
	weld_sparks.initial_velocity_max = 3.3
	weld_sparks.particle_flag_align_y = true
	weld_sparks.mesh = spark
	weld_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weld_sparks.emitting = false
	weld_arc.add_child(weld_sparks)


func _welding_pose(time: float) -> void:
	var cycle := fposmod(time, 4.8)
	var contact := smoothstep(0.55, 0.83, cycle) * (1.0 - smoothstep(2.88, 3.18, cycle))
	var travel := lerpf(-0.085, 0.08, smoothstep(0.83, 2.88, cycle))
	var tip := Vector3(travel, Layout.VILLAGE_WELD_SEAM_Y - position.y, Layout.VILLAGE_WELD_REACH)
	body.position = Vector3(-0.014, 0.366 - contact * 0.019, -0.105 + contact * 0.025)
	body.rotation = Vector3(0.55 + contact * 0.10, -0.04, 0.035)
	torso_euler = Vector3(0.10, -0.035, 0.0)
	head.rotation = Vector3(0.29 + contact * 0.08, travel * 0.52, -0.035)
	for i in range(2):
		var side := float(i * 2 - 1)
		hips[i].position = body.position + Vector3(side * 0.095, 0.0, 0.0)
		var ankle := Vector3(side * 0.164, ANKLE_HEIGHT, 0.115 + side * 0.035)
		_bend_leg(i, ankle - hips[i].position, 0.0, side * 0.30)
		if i < trouser_skins.size():
			trouser_skins[i].set_bone_pose_rotation(1, knees[i].quaternion)
	var tool_basis := Basis.from_euler(Vector3(0.72 - 0.17 * (1.0 - contact), -0.32, 0.02))
	var rod_at := tip + Vector3.UP * (1.0 - contact) * 0.08
	prop.transform = body.transform.affine_inverse() * Transform3D(tool_basis, rod_at - tool_basis * WELD_ROD_TIP)
	var brace := tip + Vector3(-0.19, 0.21 + contact * 0.022, -0.22)
	_reach(0, body.transform.affine_inverse() * brace)
	_reach(1, prop.transform * Vector3(0.024, -0.008, -0.052))
	var arc_strength := contact * (0.88 + 0.12 * sin(time * 24.0))
	weld_arc.position = tip + Vector3.UP * 0.020
	weld_flash.visible = arc_strength > 0.15
	weld_flash.scale = Vector3.ONE * arc_strength
	weld_light.light_energy = arc_strength * 1.72
	weld_sparks.emitting = contact > 0.80


func work(time: float) -> void:
	time *= tempo
	var idle_breath := sin(time * 1.85)
	var shift_weight := sin(time*.71)*.65 + sin(time*.31)*.35
	body.rotation = Vector3(0,.022*shift_weight,-.014*shift_weight)
	head.rotation = Vector3(.024,0,0)
	body.position.y = HIP_HEIGHT - 0.005 + idle_breath * 0.003
	torso_euler = Vector3(0.016 + idle_breath * 0.015, sin(time * 0.55) * 0.025, 0.0)
	match role:
		Role.TEA_CLERK:
			var cycle := fposmod(time, 4.3)
			var shaking := smoothstep(0.03, 0.27, cycle) * (1.0 - smoothstep(2.75, 3.15, cycle))
			var swing := sin(time * 18.0) * shaking * (1.0-attention)
			prop.position = Vector3(0.033 + swing * 0.082, 0.183 + shaking * 0.087 + swing * 0.049, 0.326)
			prop.rotation = Vector3(-0.26, 0.0, -0.35 - swing * 0.35)
			_reach(0, prop.position + Vector3(-0.097, -0.023, -0.029))
			_reach(1, prop.position + Vector3(0.098, 0.030, -0.030))
			head.rotation = Vector3(0.16, 0.06 + swing * 0.035, 0.0)
		Role.PROMOTER:
			var offer := pow(maxf(0.0, sin(time * 1.24)), 2.0)
			prop.position = Vector3(-0.146, 0.234 + offer * 0.034, 0.295)
			prop.rotation = Vector3(-0.49, 0.03, -0.16)
			_reach(0, prop.position + Vector3(-0.031, -0.061, -0.051))
			_reach(1, Vector3(0.29 + 0.064 * offer, 0.037 + 0.198 * offer, 0.16 + 0.237 * offer))
			head.rotation.y = 0.13 * sin(time * 1.12) + 0.18 * offer
		Role.BOUTIQUE_CLERK, Role.REALTY_AGENT:
			var glance_phase := fposmod(time, 7.5)
			var glance := smoothstep(2.4, 3.5, glance_phase) * (1.0 - smoothstep(4.6, 5.7, glance_phase))
			body.rotation.z = 0.016 + sin(time * 0.62) * 0.007
			head.rotation = Vector3(-0.02, 0.22 * glance - 0.05, -0.02)
			var gesture := maxf(attention,glance)
			_reach(0,Vector3(-.17,.018,.113))
			_reach(1,Vector3(.152+.15*gesture,.022+.23*gesture,.121+.21*gesture))
		Role.NOODLE_OWNER:
			var cycle := fposmod(time,6.4)
			var serve := smoothstep(.3,1.65,cycle)*(1.0-smoothstep(2.8,4.25,cycle))
			body.rotation.x = .025 + serve*.068
			head.rotation = Vector3(.19*(1.0-serve),sin(time*.65)*.19,0)
			if prop != null:
				prop.position = Vector3(.074*shift_weight,.205+.065*serve,.282+.193*serve)
				prop.rotation.x = -body.rotation.x
				for i in 2:
					_reach(i,prop.position+Vector3((2*i-1)*.102,-.034,-.039))
			else:
				_reach(0,Vector3(-.16,.04,.19))
				_reach(1,Vector3(.18+serve*.12,.06+serve*.22,.15+serve*.20))
		Role.FRUIT_SELLER:
			var reach := .5+.5*sin(time*1.61)
			body.rotation.x = .056 + reach*.16
			body.rotation.y = .25 * shift_weight
			head.rotation = Vector3(.27*reach, .21*shift_weight, .02)
			_reach(0,Vector3(-.23,.05,.21))
			_reach(1,Vector3(.17+.16*shift_weight,.16-.14*reach,.26+.25*reach))
		Role.JOB_SEEKER:
			var read := .5+.5*sin(time*.94)
			head.rotation = Vector3(.32*read-.09,(1.0-read)*shift_weight*.48,0)
			prop.position = Vector3(.05*shift_weight,.16+.14*read,.31)
			prop.rotation = Vector3(.42-.22*read,.08*shift_weight,-.10)
			for i in 2:
				_reach(i,prop.position+Vector3((2*i-1)*.085,-.038,-.025))
		Role.GUARD:
			body.rotation.y = .16*shift_weight
			head.rotation.y = .41*sin(.64*time)
			_reach(0,Vector3(-.09,.04,-.216))
			_reach(1,Vector3(.05,.075,-.227))
		Role.FLORIST:
			# Gently leaning toward the tiered flowers, trimming stems & adjusting bouquets
			var tend := sin(time * 1.65)
			var snip := maxf(0.0, sin(time * 3.1)) * 0.035
			body.rotation = Vector3(0.14 + tend * 0.03, 0.05 * tend, 0.02)
			head.rotation = Vector3(0.24 + tend * 0.05, -0.08 + sin(time * 0.85) * 0.16, 0.0)
			prop.position = Vector3(0.11 + tend * 0.055, 0.275 + snip, 0.365)
			prop.rotation = Vector3(-0.22 + snip * 2.2, -0.18 + tend * 0.20, 0.12)
			_reach(0, Vector3(-0.125, 0.285 - tend * 0.025, 0.355))
			_reach(1, prop.position + Vector3(0.022, -0.012, -0.032))
		Role.PHONE:
			var tap := maxf(0.0, sin(time * 3.25)) * 0.023
			prop.position = Vector3(-0.013, 0.294, 0.313)
			prop.rotation = Vector3(0.54 + tap, 0.05, -0.12)
			head.rotation.x = 0.30 + tap
			_reach(0, prop.position + Vector3(-0.048, -0.030, 0.013))
			_reach(1, prop.position + Vector3(0.039, -0.016 + tap, -0.033))
		Role.DINER:
			_dining_pose(time)
			var cycle := fposmod(time,5.7)
			var bite := smoothstep(.8,1.73,cycle)*(1.0-smoothstep(2.25,3.25,cycle))
			head.rotation.x += .105*bite
			prop.position = Vector3(.15,.196,.346).lerp(Vector3(.056,.494,.123),bite)
			prop.rotation.x = -.15 + bite*2.45
			_reach(1,prop.position)
		Role.PATIO_GUEST:
			_dining_pose(time)
			var cycle := fposmod(time,8.2)
			var sip := smoothstep(.7,2.1,cycle)*(1.0-smoothstep(2.8,4.1,cycle))
			var chat := smoothstep(4.6,5.8,cycle)*(1.0-smoothstep(6.4,7.7,cycle))
			var side := -1.0 if name.ends_with("B") else 1.0
			body.rotation.x = .08 + .09*chat
			head.rotation = Vector3(.14-.23*sip,side*(.23+.39*chat)*(1.0-sip),.028*shift_weight)
			prop.position = Vector3(.134,.283,.293).lerp(Vector3(.043,.547,.157),sip)
			prop.rotation.x = .42*sip-body.rotation.x
			_reach(1,prop.position+Vector3(.026,0,-.022))
			_reach(0,Vector3(-.187-.084*chat,.211+.129*chat,.219+.102*chat))
		Role.CHESS:
			_dining_pose(time)
			var consider := smoothstep(0.7, 1.8, fposmod(time, 4.9)) * (1.0 - smoothstep(2.10, 2.6, fposmod(time, 4.9)))
			body.rotation.x = 0.21 + consider * 0.094
			head.rotation.x = 0.28 + consider * 0.11
			_reach(0, Vector3(-0.143, 0.336, 0.210))
			_reach(1, Vector3(0.092 + consider * 0.048, 0.351 + consider * 0.073, 0.286 + consider * 0.108))
		Role.GRILL_COOK:
			var flip := sin(time * 2.15)
			body.rotation.x = 0.12 + flip * 0.029
			head.rotation.x = 0.24
			prop.position = Vector3(0.068 + flip * 0.116, 0.253 + absf(flip) * 0.029, 0.36)
			prop.rotation = Vector3(0.18 + flip * 0.12, -0.11, flip * 0.19)
			_reach(0, Vector3(-0.189, 0.18, 0.23))
			_reach(1, prop.position + Vector3(0.014, -0.017, -0.032))
		Role.WELDER:
			_welding_pose(time)
		Role.VENDOR:
			var turn := sin(time * 2.05)
			body.rotation.x = 0.16 + turn * 0.042
			head.rotation.x = 0.25 + turn * 0.08
			prop.position = Vector3(0.061 + turn * 0.089, 0.400 + turn * 0.038, 0.386)
			prop.rotation = Vector3(-0.13 + turn * 0.17, -0.28 + turn * 0.20, 0.0)
			_reach(0, Vector3(-0.197, 0.250, 0.314))
			_reach(1, prop.position + Vector3(0.033, 0.025, -0.041))
		Role.STREET_WOMAN:
			var shift := sin(time * 0.85)
			body.position = Vector3(0.024 + shift * 0.008, HIP_HEIGHT - 0.012, 0.0)
			body.rotation = Vector3(-0.025, 0.06 + sin(time * 0.52) * 0.05, 0.042 + shift * 0.010)
			head.rotation = Vector3(-0.02, sin(time * 0.63) * 0.34, -0.03)
			hips[0].position = Vector3(-0.095 + 0.024, HIP_HEIGHT - 0.012, 0.0)
			hips[1].position = Vector3(0.095 + 0.024, HIP_HEIGHT - 0.012, 0.0)
			_bend_leg(0, Vector3(-0.015, ANKLE_HEIGHT - (HIP_HEIGHT - 0.012), 0.115), 0.0, -0.18)
			_bend_leg(1, Vector3(0.006, ANKLE_HEIGHT - (HIP_HEIGHT - 0.012), -0.035), 0.0, 0.10)
			_reach(0, Vector3(-0.165, 0.085, 0.055))
			_reach(1, Vector3(0.142, 0.068 + shift * 0.012, 0.165))
		Role.ROOM_WOMAN:
			var sway := sin(time * 0.72)
			body.position = Vector3(0.0, 0.505, 0.0)
			body.rotation = Vector3(-0.04 + sway * 0.02, 0.08 + sin(time * 0.45) * 0.05, 0.025)
			head.rotation = Vector3(0.02, sin(time * 0.58) * 0.32, -0.02)
			for i in range(2):
				var side := float(i * 2 - 1)
				hips[i].position = Vector3(side * 0.086, 0.510, 0.0)
				_bend_leg(i, Vector3(side * 0.026, ANKLE_HEIGHT - 0.510, 0.370 + side * 0.035), 0.0, side * 0.08)
				if i < trouser_skins.size():
					trouser_skins[i].set_bone_pose_rotation(1, knees[i].quaternion)
			_reach(0, Vector3(-0.145, 0.055, 0.235))
			_reach(1, Vector3(0.125, 0.075 + sway * 0.015, 0.265))
		Role.QIAO_YA:
			var breath := sin(time * 1.35)
			var sway := sin(time * 0.42) * 0.55 + sin(time * 0.27 + 1.1) * 0.45
			var cycle := fposmod(time, 14.0)
			# Natural attention loop: browsing phone most of the time, occasionally lifting gaze to glance down the lane.
			var glance := smoothstep(7.4, 9.1, cycle) * (1.0 - smoothstep(12.2, 13.8, cycle))
			var browse := 1.0 - glance
			var hip_y := HIP_HEIGHT - 0.010 + breath * 0.0008
			body.position = Vector3(0.059 + sway * 0.004, hip_y, -0.006)
			body.rotation = Vector3(-0.012, 0.038 + sway * 0.008, 0.067 + sway * 0.004)
			torso_euler = Vector3(
				0.044 + breath * 0.008 - glance * 0.018,
				-0.024 - sway * 0.008,
				-0.082 - sway * 0.004
			)
			# Gaze tracks the phone when browsing, then smoothly scans the alley when looking up.
			var phone_yaw := 0.13 + sin(time * 0.62) * 0.025
			var street_pan := lerpf(0.10, -0.24, smoothstep(8.2, 11.4, cycle))
			head.rotation = Vector3(
				lerpf(0.27 + breath * 0.012, 0.02, glance),
				lerpf(phone_yaw, street_pan, glance),
				lerpf(-0.038, 0.022, glance)
			)
			# The left leg carries her weight. Keep the ankles planted in actor space as the pelvis shifts.
			hips[0].position = body.transform * Vector3(-0.088, 0.0, 0.0)
			hips[1].position = body.transform * Vector3(0.088, 0.0, 0.0)
			_bend_leg(0, Vector3(-0.082, ANKLE_HEIGHT, 0.065) - hips[0].position, 0.0, -0.11)
			_bend_leg(1, Vector3(0.108, ANKLE_HEIGHT, -0.004) - hips[1].position, 0.0, 0.055)
			# Right arm hangs softly outside her right hip/pocket (clear of the denim mesh).
			_reach(0,
				Vector3(-0.204 + sway * 0.005, -0.024 + breath * 0.004, 0.062 + sway * 0.005),
				Vector3(-0.30, -0.28, -0.92))
			# Left elbow stays relaxed by her waist; forearm lifts the phone to natural lower-chest height.
			var scroll_x := sin(time * 1.15) * 0.004 * browse
			var scroll_y := (sin(time * 1.85) * 0.003 + sin(time * 0.73) * 0.003) * browse
			var left_wrist := Vector3(
				lerpf(0.112, 0.132, glance) + scroll_x,
				lerpf(0.240, 0.198, glance) + scroll_y + breath * 0.003,
				lerpf(0.258, 0.232, glance)
			)
			_reach(1, left_wrist, Vector3(0.18, -1.0, -0.58))
			if avatar == null:
				prop.position = left_wrist + Vector3(-0.02, 0.05, 0.01)
				prop.rotation = Vector3(-0.34, -0.25, 0.10)
	if role != Role.WELDER:
		# Gaze leads the chest. Work gestures keep their wrist targets and slow
		# down when a customer is talking, without resetting the gait clock.
		head.rotation.y = lerpf(head.rotation.y,glance,attention) + glance*(1.0-attention)*.46
		head.rotation.x = lerpf(head.rotation.x,.035+.048*sin(time*4.5),attention)
		torso_euler.y += glance*.19
		torso_euler.z += .012*shift_weight
	var wrists := Avatar.Hands.RELAXED
	match role:
		Role.TEA_CLERK, Role.PROMOTER, Role.PHONE, Role.JOB_SEEKER, Role.PATIO_GUEST:
			wrists = Avatar.Hands.UPRIGHT_GRIP
		Role.QIAO_YA:
			wrists = Avatar.Hands.PHONE_LEFT
		Role.DINER, Role.CHESS, Role.VENDOR, Role.GRILL_COOK, Role.FLORIST, Role.WELDER:
			wrists = Avatar.Hands.OVER_TABLE
	_sync_avatar(wrists, false)


func _dining_pose(time: float) -> void:
	var lean := sin(time * 1.22)
	body.position = Vector3(0, 0.512, 0)
	body.rotation = Vector3(0.14 + 0.033 * lean, -0.082, -0.019)
	head.rotation = Vector3(0.15 + lean * 0.06, sin(time * 0.74) * 0.22, 0)
	for i in range(2):
		var side := float(i * 2 - 1)
		hips[i].position = Vector3(side * 0.090, 0.516, 0)
		_bend_leg(i, Vector3(side * 0.043, ANKLE_HEIGHT - 0.516, 0.380 + side * 0.033), 0, side * 0.12)
		if i < trouser_skins.size():
			trouser_skins[i].set_bone_pose_rotation(1, knees[i].quaternion)
	_reach(0, Vector3(-0.150, 0.165, 0.373))
	_reach(1, Vector3(0.115, 0.202 + lean * 0.039, 0.354))


func _reach(index: int, wrist: Vector3, bend_hint: Vector3 = Vector3.ZERO) -> void:
	var shoulder := shoulders[index]
	var elbow := elbows[index]
	var upper := -elbow.position.y
	var lower := FOREARM
	var ray := wrist - shoulder.position
	var direction := ray.normalized()
	var reach := clampf(ray.length(), 0.10, upper + lower - 0.008)
	var along := (upper * upper - lower * lower + reach * reach) / (2.0 * reach)
	var bend := bend_hint if bend_hint != Vector3.ZERO else Vector3(-0.64 if index == 0 else 0.64, -1.0, -0.02)
	var outside := (bend - direction * direction.dot(bend)).normalized()
	var upper_arm := direction * along + outside * sqrt(maxf(0.0, upper * upper - along * along))
	shoulder.basis = _arm_basis(upper_arm)
	elbow.basis = shoulder.basis.transposed() * _arm_basis(direction * reach - upper_arm)
	if index < sleeve_skins.size():
		sleeve_skins[index].set_bone_pose_rotation(1, elbow.quaternion)


func _arm_basis(bone: Vector3) -> Basis:
	var up := -bone.normalized()
	var reference := Vector3.RIGHT if absf(up.z) > 0.95 else Vector3.BACK
	var across := up.cross(reference).normalized()
	return Basis(across, up, across.cross(up))
