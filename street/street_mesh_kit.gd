@tool
extends RefCounted

static var _cache: Dictionary = {}


static func _add_cw(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3,
		uva: Vector2 = Vector2.ZERO, uvb: Vector2 = Vector2.ZERO, uvc: Vector2 = Vector2.ZERO) -> void:
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_uv(uvb)
	st.add_vertex(b)
	st.set_uv(uvc)
	st.add_vertex(c)


static func _add_quad_cw(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		uva: Vector2 = Vector2(0, 0), uvb: Vector2 = Vector2(1, 0),
		uvc: Vector2 = Vector2(1, 1), uvd: Vector2 = Vector2(0, 1)) -> void:
	_add_cw(st, a, b, c, uva, uvb, uvc)
	_add_cw(st, a, c, d, uva, uvc, uvd)


static func steel_pipe_mesh() -> ArrayMesh:
	if _cache.has("steel_pipe"):
		return _cache["steel_pipe"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var half_length := Vector3.UP * 0.5
	for side in range(16):
		var a := TAU * float(side) / 16.0
		var b := TAU * float(side + 1) / 16.0
		var a_outer := Vector3(cos(a), 0.0, sin(a)) * 0.5
		var b_outer := Vector3(cos(b), 0.0, sin(b)) * 0.5
		var a_inner := a_outer * 0.79
		var b_inner := b_outer * 0.79
		_add_quad_cw(st, a_outer - half_length, b_outer - half_length, b_outer + half_length, a_outer + half_length)
		_add_quad_cw(st, a_inner - half_length, a_inner + half_length, b_inner + half_length, b_inner - half_length)
		_add_quad_cw(st, a_outer + half_length, b_outer + half_length, b_inner + half_length, a_inner + half_length)
		_add_quad_cw(st, b_outer - half_length, a_outer - half_length, a_inner - half_length, b_inner - half_length)
	st.generate_normals()
	var mesh := st.commit()
	_cache["steel_pipe"] = mesh
	return mesh


static func _loft_profile_x(stations: Array, sides: int = 24, power: float = 0.62) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var ring_pts: Array[PackedVector3Array] = []
	for s_var in stations:
		var s: Vector4 = s_var
		var pts := PackedVector3Array()
		for i in range(sides):
			var ang := TAU * float(i) / float(sides)
			var sy := sin(ang)
			var cz := cos(ang)
			var y := s.y - signf(sy) * pow(absf(sy), power) * s.z
			var z := signf(cz) * pow(absf(cz), power) * s.w
			pts.append(Vector3(s.x, y, z))
		ring_pts.append(pts)

	for r in range(ring_pts.size() - 1):
		var a_ring := ring_pts[r]
		var b_ring := ring_pts[r + 1]
		var u0 := float(r) / float(ring_pts.size() - 1)
		var u1 := float(r + 1) / float(ring_pts.size() - 1)
		for i in range(sides):
			var ni := (i + 1) % sides
			var v0 := float(i) / float(sides)
			var v1 := float(i + 1) / float(sides)
			_add_cw(st, a_ring[i], b_ring[i], a_ring[ni], Vector2(u0, v0), Vector2(u1, v0), Vector2(u0, v1))
			_add_cw(st, a_ring[ni], b_ring[i], b_ring[ni], Vector2(u0, v1), Vector2(u1, v0), Vector2(u1, v1))

	var rear: Vector4 = stations.front()
	var front: Vector4 = stations.back()
	var rear_center := Vector3(rear.x, rear.y, 0.0)
	var front_center := Vector3(front.x, front.y, 0.0)
	var rear_ring: PackedVector3Array = ring_pts.front()
	var front_ring: PackedVector3Array = ring_pts.back()
	for i in range(sides):
		var ni := (i + 1) % sides
		_add_cw(st, rear_center, rear_ring[i], rear_ring[ni])
		_add_cw(st, front_center, front_ring[ni], front_ring[i])

	st.index()
	st.generate_normals()
	return st.commit()


static func sedan_body_mesh() -> ArrayMesh:
	if _cache.has("sedan_body"):
		return _cache["sedan_body"]
	# Sculpted sedan lower hull (+X forward): nose taper, slight hood bulge, beltline, rear deck.
	var stations := [
		Vector4(-2.06, 0.54, 0.19, 0.72),
		Vector4(-1.95, 0.56, 0.27, 0.81),
		Vector4(-1.60, 0.58, 0.30, 0.845),
		Vector4(-1.05, 0.59, 0.31, 0.855),
		Vector4(-0.10, 0.59, 0.31, 0.855),
		Vector4(0.68, 0.60, 0.31, 0.850),
		Vector4(1.05, 0.58, 0.29, 0.840),
		Vector4(1.58, 0.55, 0.26, 0.820),
		Vector4(1.94, 0.51, 0.22, 0.785),
		Vector4(2.08, 0.47, 0.16, 0.690),
	]
	var mesh := _loft_profile_x(stations, 24, 0.58)
	_cache["sedan_body"] = mesh
	return mesh


static func sedan_cabin_mesh() -> ArrayMesh:
	if _cache.has("sedan_cabin"):
		return _cache["sedan_cabin"]
	# Tapered aerodynamic greenhouse from C-pillar up to roof and sloping A-pillar.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rings := [
		[Vector3(-1.55, 0.86, 0.77), Vector3(-1.55, 0.86, -0.77), Vector3(0.95, 0.85, -0.77), Vector3(0.95, 0.85, 0.77)],
		[Vector3(-1.32, 1.07, 0.72), Vector3(-1.32, 1.07, -0.72), Vector3(0.62, 1.07, -0.72), Vector3(0.62, 1.07, 0.72)],
		[Vector3(-1.02, 1.32, 0.65), Vector3(-1.02, 1.32, -0.65), Vector3(0.32, 1.33, -0.65), Vector3(0.32, 1.33, 0.65)],
		[Vector3(-0.88, 1.37, 0.59), Vector3(-0.88, 1.37, -0.59), Vector3(0.20, 1.38, -0.59), Vector3(0.20, 1.38, 0.59)],
	]
	for r in range(rings.size() - 1):
		var a: Array = rings[r]
		var b: Array = rings[r + 1]
		for i in range(4):
			var ni := (i + 1) % 4
			_add_quad_cw(st, a[i], a[ni], b[ni], b[i])
	var top: Array = rings.back()
	_add_quad_cw(st, top[0], top[1], top[2], top[3])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["sedan_cabin"] = mesh
	return mesh


static func sedan_roof_cap_mesh() -> ArrayMesh:
	if _cache.has("sedan_roof_cap"):
		return _cache["sedan_roof_cap"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var low := [Vector3(-1.00, 1.33, 0.64), Vector3(-1.00, 1.33, -0.64), Vector3(0.31, 1.34, -0.64), Vector3(0.31, 1.34, 0.64)]
	var high := [Vector3(-0.89, 1.40, 0.58), Vector3(-0.89, 1.40, -0.58), Vector3(0.21, 1.405, -0.58), Vector3(0.21, 1.405, 0.58)]
	for i in range(4):
		var ni := (i + 1) % 4
		_add_quad_cw(st, low[i], low[ni], high[ni], high[i])
	_add_quad_cw(st, high[0], high[1], high[2], high[3])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["sedan_roof_cap"] = mesh
	return mesh


static func van_body_mesh() -> ArrayMesh:
	if _cache.has("van_body"):
		return _cache["van_body"]
	var stations := [
		Vector4(-2.06, 1.12, 0.78, 0.80),
		Vector4(-1.95, 1.14, 0.84, 0.86),
		Vector4(0.55, 1.14, 0.84, 0.86),
		Vector4(0.95, 1.12, 0.82, 0.85),
		Vector4(1.38, 0.96, 0.66, 0.83),
		Vector4(1.75, 0.72, 0.42, 0.80),
		Vector4(1.94, 0.58, 0.28, 0.74),
	]
	var mesh := _loft_profile_x(stations, 24, 0.50)
	_cache["van_body"] = mesh
	return mesh


static func ceramic_pot_mesh(top_r: float = 0.22, bot_r: float = 0.145, height: float = 0.36) -> ArrayMesh:
	var key := "pot_%.3f_%.3f_%.3f" % [top_r, bot_r, height]
	if _cache.has(key):
		return _cache[key]
	# Turned ceramic planter profile with saucer lip and rolled upper rim.
	var profile: Array[Vector2] = [
		Vector2(bot_r * 1.12, 0.0),
		Vector2(bot_r * 1.16, 0.032),
		Vector2(bot_r * 0.96, 0.040),
		Vector2(bot_r * 1.02, height * 0.22),
		Vector2(lerpf(bot_r, top_r, 0.58), height * 0.56),
		Vector2(top_r * 0.97, height * 0.86),
		Vector2(top_r * 1.05, height * 0.92),
		Vector2(top_r * 1.03, height),
		Vector2(top_r * 0.89, height),
		Vector2(top_r * 0.87, height * 0.82),
	]
	var mesh := _lathe_y(profile, 22)
	_cache[key] = mesh
	return mesh


static func _lathe_y(profile: Array[Vector2], sides: int = 20) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rings: Array[PackedVector3Array] = []
	for pt in profile:
		var ring := PackedVector3Array()
		for i in range(sides):
			var ang := TAU * float(i) / float(sides)
			ring.append(Vector3(cos(ang) * pt.x, pt.y, sin(ang) * pt.x))
		rings.append(ring)

	for r in range(rings.size() - 1):
		var a := rings[r]
		var b := rings[r + 1]
		var v0 := float(r) / float(rings.size() - 1)
		var v1 := float(r + 1) / float(rings.size() - 1)
		for i in range(sides):
			var ni := (i + 1) % sides
			var u0 := float(i) / float(sides)
			var u1 := float(i + 1) / float(sides)
			_add_cw(st, a[i], a[ni], b[i], Vector2(u0, v0), Vector2(u1, v0), Vector2(u0, v1))
			_add_cw(st, a[ni], b[ni], b[i], Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1))

	var top_pt: Vector2 = profile.back()
	var top_c := Vector3(0.0, top_pt.y, 0.0)
	var top_r: PackedVector3Array = rings.back()
	var bot_pt: Vector2 = profile.front()
	var bot_c := Vector3(0.0, bot_pt.y, 0.0)
	var bot_r: PackedVector3Array = rings.front()
	for i in range(sides):
		var ni := (i + 1) % sides
		_add_cw(st, top_c, top_r[i], top_r[ni])
		_add_cw(st, bot_c, bot_r[ni], bot_r[i])

	st.index()
	st.generate_normals()
	return st.commit()


static func botanical_frond_crown_mesh(seed_val: int = 7731) -> ArrayMesh:
	var key := "frond_crown_%d" % seed_val
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	# Three tiers of naturally arching broad/lance leaves with central midrib crease.
	var tiers := [
		[6, 0.42, 0.56, 0.13, 0.34],
		[7, 0.70, 0.48, 0.115, 0.58],
		[5, 0.94, 0.36, 0.095, 0.85],
	]
	for t_idx in range(tiers.size()):
		var tier: Array = tiers[t_idx]
		var count: int = int(tier[0])
		var base_y: float = float(tier[1])
		var leaf_len: float = float(tier[2])
		var leaf_w: float = float(tier[3])
		var pitch_up: float = float(tier[4])
		for i in range(count):
			var yaw := (float(i) + float(t_idx) * 0.43) * TAU / float(count) + rng.randf_range(-0.16, 0.16)
			var basis := Basis(Vector3.UP, yaw)
			var len_v := leaf_len * rng.randf_range(0.86, 1.16)
			var wid_v := leaf_w * rng.randf_range(0.85, 1.15)
			var arch := pitch_up + rng.randf_range(-0.10, 0.12)
			var origin := Vector3(0.0, base_y, 0.0) + basis * Vector3(0.0, 0.0, 0.04)
			var segs := 5
			var prev_l := origin
			var prev_m := origin
			var prev_r := origin
			for s in range(1, segs + 1):
				var frac := float(s) / float(segs)
				var reach := frac * len_v
				var drop := sin(frac * PI) * len_v * 0.18 - pow(frac, 2.2) * len_v * (0.42 - arch * 0.30) + frac * arch * len_v * 0.52
				var profile_w := sin(pow(frac, 0.68) * PI) * wid_v
				var mid := origin + basis * Vector3(0.0, drop, reach)
				var v_fold := 0.018 * (1.0 - frac * 0.5)
				var left := mid + basis * Vector3(-profile_w, v_fold, 0.0)
				var right := mid + basis * Vector3(profile_w, v_fold, 0.0)
				if s == 1:
					_add_cw(st, prev_m, right, mid, Vector2(0.3, 0.0), Vector2(0.8, 0.2), Vector2(0.25, 0.2))
					_add_cw(st, prev_m, mid, left, Vector2(0.3, 0.0), Vector2(0.25, 0.2), Vector2(0.8, 0.2))
					_add_cw(st, prev_m, mid, right, Vector2(0.3, 0.0), Vector2(0.25, 0.2), Vector2(0.8, 0.2))
					_add_cw(st, prev_m, left, mid, Vector2(0.3, 0.0), Vector2(0.8, 0.2), Vector2(0.25, 0.2))
				else:
					var u_f := float(s) / float(segs)
					_add_quad_cw(st, prev_m, mid, right, prev_r, Vector2(0.25, u_f), Vector2(0.25, u_f), Vector2(0.85, u_f), Vector2(0.85, u_f))
					_add_quad_cw(st, prev_l, left, mid, prev_m, Vector2(0.85, u_f), Vector2(0.85, u_f), Vector2(0.25, u_f), Vector2(0.25, u_f))
					# Backface triangles so leaves look solid from all camera angles.
					_add_quad_cw(st, prev_r, right, mid, prev_m, Vector2(0.85, u_f), Vector2(0.85, u_f), Vector2(0.25, u_f), Vector2(0.25, u_f))
					_add_quad_cw(st, prev_m, mid, left, prev_l, Vector2(0.25, u_f), Vector2(0.25, u_f), Vector2(0.85, u_f), Vector2(0.85, u_f))
				prev_l = left
				prev_m = mid
				prev_r = right

	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func tied_sack() -> ArrayMesh:
	if _cache.has("tied_sack"):
		return _cache.tied_sack
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Bunched film pulling up from a flattened base. The last three rings
	# form a tied-off mouth with an uneven flared cut edge.
	var profile := [Vector2(.03,-.45),Vector2(.36,-.45),Vector2(.46,-.34),
		Vector2(.485,-.19),Vector2(.46,.025),Vector2(.39,.19),Vector2(.27,.316),
		Vector2(.14,.405),Vector2(.051,.474),Vector2(.076,.50),Vector2(.054,.56),
		Vector2(.128,.625),Vector2(.173,.68)]
	var sides := 40
	for row in profile.size():
		var radius: float = profile[row].x
		var y: float = profile[row].y
		for j in sides:
			var a := TAU*j/sides
			var t := a+.42*y+.14*sin(a*4.+y*6.)
			var fullness := .096*sin(3.*a+y*4.)+.071*cos(5.*a-y*4.)
			var fold := .36*sin(12.*t)+.69*sin(7.*t)
			var gather := .05+smoothstep(.07,.5,y)*.29
			var r := radius*(1.+fullness+fold*gather)
			var flare := .093*sin(2.*t) if row>10 else 0.
			var h := y+flare+(.019*sin(5.*t+y*3.) if row>1 else 0.)
			st.add_vertex(Vector3(r*cos(a)+.11*y,h,r*sin(a)-.093*y))
			if row>0:
				var low := (row-1)*sides
				var left := low+j
				var right := low+(j+1)%sides
				for idx in [left,right,right+sides,left,right+sides,left+sides]:
					st.add_index(idx)
	st.generate_normals()
	_cache.tied_sack = st.commit()
	return _cache.tied_sack


static func shrub_cluster_mesh(seed_val: int = 3319) -> ArrayMesh:
	var key := "shrub_%d" % seed_val
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	# Organic rounded dome of overlapping folded leaves instead of green cubes.
	for i in range(64):
		var theta := rng.randf_range(0.0, TAU)
		var elev := rng.randf_range(0.10, 1.38)
		var rad := rng.randf_range(0.14, 0.42) * cos(elev * 0.55)
		var c := Vector3(cos(theta) * rad, sin(elev) * 0.34 + 0.08, sin(theta) * rad)
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.9, 0.9), theta + rng.randf_range(-0.6, 0.6), rng.randf_range(-0.7, 0.7)))
		var l := rng.randf_range(0.09, 0.16)
		var w := l * 0.45
		var root := c + b * Vector3(0.0, 0.0, -l * 0.45)
		var tip := c + b * Vector3(0.0, -l * 0.08, l * 0.55)
		var fold := c + b * Vector3(0.0, l * 0.06, 0.0)
		var left := c + b * Vector3(-w, l * 0.02, 0.0)
		var right := c + b * Vector3(w, l * 0.02, 0.0)
		for side_pt: Vector3 in [left, right]:
			_add_cw(st, root, fold, side_pt, Vector2(0.25, 0.0), Vector2(0.30, 0.5), Vector2(0.82, 0.5))
			_add_cw(st, fold, tip, side_pt, Vector2(0.30, 0.5), Vector2(0.25, 1.0), Vector2(0.82, 0.5))
			_add_cw(st, root, side_pt, fold, Vector2(0.25, 0.0), Vector2(0.82, 0.5), Vector2(0.30, 0.5))
			_add_cw(st, fold, side_pt, tip, Vector2(0.30, 0.5), Vector2(0.82, 0.5), Vector2(0.25, 1.0))
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func curved_tree_trunk_mesh(height: float, lean_seed: float = 0.0) -> ArrayMesh:
	var key := "trunk_%.2f_%.2f" % [height, lean_seed]
	if _cache.has(key):
		return _cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var segs_y := 7
	var sides := 12
	var rings: Array[PackedVector3Array] = []
	for iy in range(segs_y + 1):
		var t := float(iy) / float(segs_y)
		var y := t * height
		# Natural root flare at base + gentle S-curve organic trunk growth.
		var flare := exp(-t * 10.0) * 0.065
		var rad := lerpf(0.138, 0.056, pow(t, 0.78)) + flare
		var bend_x := sin(t * PI + lean_seed) * 0.085
		var bend_z := cos(t * PI * 0.8 + lean_seed * 1.7) * 0.055 * t
		var ring := PackedVector3Array()
		for i in range(sides):
			var ang := TAU * float(i) / float(sides)
			var fluted := rad * (1.0 + sin(ang * 5.0 + lean_seed) * 0.14 * exp(-t * 6.0))
			ring.append(Vector3(bend_x + cos(ang) * fluted, y, bend_z + sin(ang) * fluted))
		rings.append(ring)

	for r in range(segs_y):
		var a := rings[r]
		var b := rings[r + 1]
		var v0 := float(r) / float(segs_y) * height * 0.45
		var v1 := float(r + 1) / float(segs_y) * height * 0.45
		for i in range(sides):
			var ni := (i + 1) % sides
			var u0 := float(i) / float(sides) * 2.0
			var u1 := float(i + 1) / float(sides) * 2.0
			_add_cw(st, a[i], a[ni], b[i], Vector2(u0, v0), Vector2(u1, v0), Vector2(u0, v1))
			_add_cw(st, a[ni], b[ni], b[i], Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1))

	var top_ring: PackedVector3Array = rings.back()
	var top_c := Vector3(sin(PI + lean_seed) * 0.085, height, cos(PI * 0.8 + lean_seed * 1.7) * 0.055)
	for i in range(sides):
		var ni := (i + 1) % sides
		_add_cw(st, top_c, top_ring[i], top_ring[ni])

	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func pavilion_curved_roof_mesh(half_span: float = 3.08, peak_h: float = 1.56, eave_lift: float = 0.24) -> ArrayMesh:
	var key := "pavilion_roof_%.2f_%.2f_%.2f" % [half_span, peak_h, eave_lift]
	if _cache.has(key):
		return _cache[key]
	# Four-sided Chinese hipped pyramidal roof with concave sweep, upturned corners, and corrugated tile ribs.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings := 10
	var per_side := 12
	var total_edge := per_side * 4
	var top_pts: Array[PackedVector3Array] = []
	var bot_pts: Array[PackedVector3Array] = []

	for r in range(rings + 1):
		var t := float(r) / float(rings)
		var ring_t := PackedVector3Array()
		var ring_b := PackedVector3Array()
		var span_r := lerpf(0.06, half_span, t)
		for edge in range(4):
			for s in range(per_side):
				var f := (float(s) / float(per_side)) * 2.0 - 1.0 # -1 .. +1
				var px := 0.0
				var pz := 0.0
				# Trace clockwise around +Y when viewed from above: (-Z)->(+X)->(+Z)->(-X)
				if edge == 0:
					px = f * span_r
					pz = -span_r
				elif edge == 1:
					px = span_r
					pz = f * span_r
				elif edge == 2:
					px = -f * span_r
					pz = span_r
				else:
					px = -span_r
					pz = -f * span_r
				var corner_factor := pow(absf(f), 2.4)
				var base_drop := pow(t, 1.52) * peak_h
				var lift := corner_factor * pow(t, 1.6) * eave_lift
				var hip_ridge := corner_factor * 0.055 * smoothstep(0.08, 0.9, t)
				var rib := sin(absf(f) * PI * 9.0) * 0.018 * smoothstep(0.15, 0.9, t) * (1.0 - corner_factor * 0.7)
				var y_top := peak_h - base_drop + lift + hip_ridge + rib
				var y_bot := peak_h - base_drop + lift - 0.11
				ring_t.append(Vector3(px, y_top, pz))
				ring_b.append(Vector3(px, y_bot, pz))
		top_pts.append(ring_t)
		bot_pts.append(ring_b)

	for r in range(rings):
		var ta := top_pts[r]
		var tb := top_pts[r + 1]
		var ba := bot_pts[r]
		var bb := bot_pts[r + 1]
		for i in range(total_edge):
			var ni := (i + 1) % total_edge
			# Top faces upward (+Y): CW viewed from +Y -> ta[i] -> tb[ni] -> ta[ni]
			_add_cw(st, ta[i], tb[ni], ta[ni])
			_add_cw(st, ta[i], tb[i], tb[ni])
			# Soffit faces downward (-Y)
			_add_cw(st, ba[i], ba[ni], bb[ni])
			_add_cw(st, ba[i], bb[ni], bb[i])

	# Eave fascia thickness along outer rim (facing outward: CW when viewed from outside)
	var outer_t := top_pts[rings]
	var outer_b := bot_pts[rings]
	for i in range(total_edge):
		var ni := (i + 1) % total_edge
		_add_cw(st, outer_t[i], outer_b[ni], outer_t[ni])
		_add_cw(st, outer_t[i], outer_b[i], outer_b[ni])

	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func sculpted_boulder_mesh(width: float = 2.45, height: float = 1.58, depth: float = 0.88) -> ArrayMesh:
	var key := "boulder_%.2f_%.2f_%.2f" % [width, height, depth]
	if _cache.has(key):
		return _cache[key]
	# Subdivided displaced stone slab with flattened front/back inscription faces.
	var base_sphere := SphereMesh.new()
	base_sphere.radius = 0.5
	base_sphere.height = 1.0
	base_sphere.radial_segments = 24
	base_sphere.rings = 14
	var arrays := base_sphere.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in range(verts.size()):
		var p := verts[i]
		# Organic multi-harmonic rock displacement
		var n1 := sin(p.x * 6.5 + 0.7) * cos(p.y * 5.2 - 0.3) * sin(p.z * 7.1)
		var n2 := sin(p.x * 13.0 - p.y * 9.0) * cos(p.z * 11.0)
		var disp := 1.0 + n1 * 0.14 + n2 * 0.045
		p *= Vector3(width * disp, height * disp, depth * disp)
		# Taper upper shoulder & level bottom base cleanly onto plinth
		if p.y > 0.0:
			p.x *= 1.0 - smoothstep(0.15, height * 0.55, p.y) * 0.24
		p.y = maxf(-height * 0.42, p.y) + height * 0.42
		# Gently flatten central front/back face so carved park title sits cleanly on the stone
		var center_mask := (1.0 - smoothstep(0.32, 0.95, absf(p.x))) * (1.0 - smoothstep(0.28, 0.72, absf(p.y - height * 0.48)))
		if center_mask > 0.0:
			p.z = lerpf(p.z, signf(p.z) * depth * 0.44, center_mask * 0.78)
		verts[i] = p
	arrays[Mesh.ARRAY_VERTEX] = verts
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func lamp_hood_mesh() -> ArrayMesh:
	if _cache.has("lamp_hood"):
		return _cache["lamp_hood"]
	# Streamlined cobra-head cast-aluminum streetlight housing along -Z.
	var stations := [
		Vector4(0.0, 0.02, 0.032, 0.075),
		Vector4(0.0, 0.045, 0.045, 0.145),
		Vector4(0.0, 0.048, 0.048, 0.155),
		Vector4(0.0, 0.032, 0.035, 0.125),
	]
	# Build along Z (reusing _loft_profile_x then rotating -PI/2 around Y)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var zs := [0.22, 0.06, -0.14, -0.26]
	var rings: Array[PackedVector3Array] = []
	var sides := 16
	for idx in range(stations.size()):
		var s: Vector4 = stations[idx]
		var z_at: float = zs[idx]
		var ring := PackedVector3Array()
		for i in range(sides):
			var ang := TAU * float(i) / float(sides)
			var vx := cos(ang) * s.w
			var vy := s.y + sin(ang) * s.z
			ring.append(Vector3(vx, vy, z_at))
		rings.append(ring)
	for r in range(rings.size() - 1):
		var a := rings[r]
		var b := rings[r + 1]
		for i in range(sides):
			var ni := (i + 1) % sides
			_add_cw(st, a[i], a[ni], b[i])
			_add_cw(st, a[ni], b[ni], b[i])
	var rear_c := Vector3(0.0, stations[0].y, zs[0])
	var front_c := Vector3(0.0, stations[3].y, zs[3])
	for i in range(sides):
		var ni := (i + 1) % sides
		_add_cw(st, rear_c, rings[0][ni], rings[0][i])
		_add_cw(st, front_c, rings[3][i], rings[3][ni])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["lamp_hood"] = mesh
	return mesh


static func leaf_cluster_card_mesh(seed_val: int = 2287) -> ArrayMesh:
	var key := "leaf_cards_%d" % seed_val
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	# Multi-angle crossed & arched botanical foliage branch cards for dense organic canopies.
	for i in range(7):
		var yaw := float(i) * TAU / 7.0 + rng.randf_range(-0.22, 0.22)
		var pitch := rng.randf_range(-0.46, 0.42)
		var roll := rng.randf_range(-0.32, 0.32)
		var card_b := Basis.from_euler(Vector3(pitch, yaw, roll))
		var center := card_b * Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(-0.08, 0.14), rng.randf_range(-0.08, 0.08))
		var half_w := rng.randf_range(0.36, 0.50)
		var half_h := rng.randf_range(0.38, 0.52)
		var bow := rng.randf_range(0.06, 0.12)
		var bl := center + card_b * Vector3(-half_w, -half_h * 0.85, 0.0)
		var bm := center + card_b * Vector3(0.0, -half_h * 0.90, bow)
		var br := center + card_b * Vector3(half_w, -half_h * 0.85, 0.0)
		var tl := center + card_b * Vector3(-half_w, half_h * 0.95, -bow * 0.35)
		var tm := center + card_b * Vector3(0.0, half_h, bow * 0.65)
		var tr := center + card_b * Vector3(half_w, half_h * 0.95, -bow * 0.35)
		var lo_shade := Color(0.76, 0.76, 0.76, 1.0)
		var hi_shade := Color(1.08, 1.08, 1.08, 1.0)
		_add_tinted_tri(st, bl, bm, tl, Vector2(0.0, 1.0), Vector2(0.5, 1.0), Vector2(0.0, 0.0), lo_shade, lo_shade, hi_shade)
		_add_tinted_tri(st, bm, tm, tl, Vector2(0.5, 1.0), Vector2(0.5, 0.0), Vector2(0.0, 0.0), lo_shade, hi_shade, hi_shade)
		_add_tinted_tri(st, bm, br, tm, Vector2(0.5, 1.0), Vector2(1.0, 1.0), Vector2(0.5, 0.0), lo_shade, lo_shade, hi_shade)
		_add_tinted_tri(st, br, tr, tm, Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.5, 0.0), lo_shade, hi_shade, hi_shade)
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func _add_tinted_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3,
		uva: Vector2, uvb: Vector2, uvc: Vector2, ca: Color, cb: Color, cc: Color) -> void:
	st.set_color(ca)
	st.set_uv(uva)
	st.add_vertex(a)
	st.set_color(cb)
	st.set_uv(uvb)
	st.add_vertex(b)
	st.set_color(cc)
	st.set_uv(uvc)
	st.add_vertex(c)


static func curved_guardrail_base_mesh() -> ArrayMesh:
	if _cache.has("guardrail_base"):
		return _cache["guardrail_base"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	# Heavy small-radius rounded concrete/polymer guardrail base block (X across sidewalk, Y height, Z length).
	var stations: Array[Array] = [
		[0.0, 0.120, 0.170, 0.028],
		[0.065, 0.110, 0.160, 0.028],
		[0.112, 0.082, 0.122, 0.024],
		[0.125, 0.068, 0.106, 0.018],
	]
	var rings: Array[PackedVector3Array] = []
	for s_info in stations:
		var y := float(s_info[0])
		var hx := float(s_info[1])
		var hz := float(s_info[2])
		var r := float(s_info[3])
		var ring := PackedVector3Array()
		var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
		var start_angles := [-PI * 0.5, 0.0, PI * 0.5, PI]
		for ci in range(4):
			var cx: float = float(corners[ci].x) * (hx - r)
			var cz: float = float(corners[ci].y) * (hz - r)
			var a0: float = float(start_angles[ci])
			for si in range(3):
				var ang: float = a0 + float(si) * (PI * 0.25)
				ring.append(Vector3(cx + sin(ang) * r, y, cz - cos(ang) * r))
		rings.append(ring)
	var ring_len := rings[0].size()
	for ri in range(rings.size() - 1):
		var r0 := rings[ri]
		var r1 := rings[ri + 1]
		for i in range(ring_len):
			var ni := (i + 1) % ring_len
			_add_quad_cw(st, r0[i], r0[ni], r1[ni], r1[i])
	var top_ring := rings[rings.size() - 1]
	var top_c := Vector3(0.0, 0.125, 0.0)
	for i in range(ring_len):
		var ni := (i + 1) % ring_len
		_add_cw(st, top_c, top_ring[i], top_ring[ni])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["guardrail_base"] = mesh
	return mesh


static func rounded_box_tag(extent: Vector3, radius: float) -> String:
	var r := clampf(radius, 0.002, minf(extent.x, minf(extent.y, extent.z)) * 0.44)
	return "rbox_%d_%d_%d_%d" % [
		roundi(extent.x * 1000.0), roundi(extent.y * 1000.0),
		roundi(extent.z * 1000.0), roundi(r * 1000.0)
	]


static func rounded_box_mesh(extent: Vector3, radius: float) -> ArrayMesh:
	var key := rounded_box_tag(extent, radius)
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var sx := maxf(extent.x, 0.006)
	var sy := maxf(extent.y, 0.006)
	var sz := maxf(extent.z, 0.006)
	var r := clampf(radius, 0.002, minf(sx, minf(sy, sz)) * 0.44)
	var half := Vector3(sx, sy, sz) * 0.5
	var inner := Vector3(maxf(0.0, half.x - r), maxf(0.0, half.y - r), maxf(0.0, half.z - r))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var faces := [
		[Vector3.RIGHT, Vector3.UP, Vector3.BACK],
		[Vector3.LEFT, Vector3.UP, Vector3.FORWARD],
		[Vector3.FORWARD, Vector3.UP, Vector3.RIGHT],
		[Vector3.BACK, Vector3.UP, Vector3.LEFT],
		[Vector3.RIGHT, Vector3.FORWARD, Vector3.UP],
		[Vector3.RIGHT, Vector3.BACK, Vector3.DOWN],
	]
	for face in faces:
		var u_dir: Vector3 = face[0]
		var v_dir: Vector3 = face[1]
		var w_dir: Vector3 = face[2]
		var hu := absf(u_dir.dot(half))
		var hv := absf(v_dir.dot(half))
		var hw := absf(w_dir.dot(half))
		var iu := maxf(0.0, hu - r)
		var iv := maxf(0.0, hv - r)
		var u_stops := [-hu, -iu - 0.50 * r, -iu, iu, iu + 0.50 * r, hu]
		var v_stops := [-hv, -iv - 0.50 * r, -iv, iv, iv + 0.50 * r, hv]
		var grid_pos: Array[PackedVector3Array] = []
		var grid_nrm: Array[PackedVector3Array] = []
		var grid_uv: Array[PackedVector2Array] = []
		for j in range(6):
			var vc: float = v_stops[j]
			var row_p := PackedVector3Array()
			var row_n := PackedVector3Array()
			var row_uv := PackedVector2Array()
			for i in range(6):
				var uc: float = u_stops[i]
				var p_raw := u_dir * uc + v_dir * vc + w_dir * hw
				var q := Vector3(
					clampf(p_raw.x, -inner.x, inner.x),
					clampf(p_raw.y, -inner.y, inner.y),
					clampf(p_raw.z, -inner.z, inner.z)
				)
				var d := p_raw - q
				var n := d.normalized() if d.length_squared() > 1e-10 else w_dir
				row_p.append(q + n * r)
				row_n.append(n)
				row_uv.append(Vector2(uc + hu, hv - vc))
			grid_pos.append(row_p)
			grid_nrm.append(row_n)
			grid_uv.append(row_uv)
		for j in range(5):
			for i in range(5):
				_add_normal_tri(st,
					grid_pos[j][i], grid_nrm[j][i], grid_uv[j][i],
					grid_pos[j + 1][i], grid_nrm[j + 1][i], grid_uv[j + 1][i],
					grid_pos[j + 1][i + 1], grid_nrm[j + 1][i + 1], grid_uv[j + 1][i + 1])
				_add_normal_tri(st,
					grid_pos[j][i], grid_nrm[j][i], grid_uv[j][i],
					grid_pos[j + 1][i + 1], grid_nrm[j + 1][i + 1], grid_uv[j + 1][i + 1],
					grid_pos[j][i + 1], grid_nrm[j][i + 1], grid_uv[j][i + 1])
	st.index()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func _add_normal_tri(st: SurfaceTool,
		pa: Vector3, na: Vector3, uva: Vector2,
		pb: Vector3, nb: Vector3, uvb: Vector2,
		pc: Vector3, nc: Vector3, uvc: Vector2) -> void:
	st.set_normal(na)
	st.set_uv(uva)
	st.add_vertex(pa)
	st.set_normal(nb)
	st.set_uv(uvb)
	st.add_vertex(pb)
	st.set_normal(nc)
	st.set_uv(uvc)
	st.add_vertex(pc)


static func _bin_contour_ring(y: float, hx: float, hz_back: float, hz_front: float,
		corner_r: float, barrel_relief: float, rim_swell: float = 0.0) -> PackedVector3Array:
	var r := clampf(corner_r, 0.015, minf(hx * 0.44, minf(hz_back, hz_front) * 0.44))
	var ix := maxf(0.01, hx - r)
	var izb := maxf(0.01, hz_back - r)
	var izf := maxf(0.01, hz_front - r)
	var pts2 := PackedVector2Array()
	# Build closed clockwise contour (viewed from +Y): Rear (-Z) -> Right (+X) -> Front (+Z) -> Left (-X)
	for tx: float in [-0.72, -0.35, 0.0, 0.35, 0.72]:
		var dz := (-0.008 * barrel_relief) if absf(tx) <= 0.40 else 0.0
		pts2.append(Vector2(tx * ix, -hz_back - dz))
	for ai in range(1, 5):
		var a := lerpf(0.0, PI * 0.5, float(ai) / 4.0)
		pts2.append(Vector2(ix + sin(a) * r, -izb - cos(a) * r))
	for tz: float in [-0.72, -0.45, 0.0, 0.45, 0.72]:
		var dx := (-0.010 * barrel_relief) if absf(tz) <= 0.46 else (0.005 * barrel_relief)
		pts2.append(Vector2(hx + dx, lerpf(-izb, izf, tz * 0.5 + 0.5)))
	for ai in range(1, 5):
		var a := lerpf(PI * 0.5, PI, float(ai) / 4.0)
		pts2.append(Vector2(ix + sin(a) * r, izf - cos(a) * r))
	# Front panel (+Z, right -> left): twin sculpted vertical pilasters & recessed central emblem dish
	for tx: float in [0.80, 0.62, 0.44, 0.0, -0.44, -0.62, -0.80]:
		var abs_t := absf(tx)
		var dz := rim_swell
		if barrel_relief > 0.01:
			if abs_t >= 0.56 and abs_t <= 0.84:
				dz += 0.011 * barrel_relief
			elif abs_t <= 0.46:
				dz -= 0.007 * barrel_relief
		pts2.append(Vector2(tx * ix, hz_front + dz))
	for ai in range(1, 5):
		var a := lerpf(PI, PI * 1.5, float(ai) / 4.0)
		pts2.append(Vector2(-ix + sin(a) * r, izf - cos(a) * r))
	for tz: float in [0.72, 0.45, 0.0, -0.45, -0.72]:
		var dx := (-0.010 * barrel_relief) if absf(tz) <= 0.46 else (0.005 * barrel_relief)
		pts2.append(Vector2(-hx - dx, lerpf(-izb, izf, tz * 0.5 + 0.5)))
	for ai in range(1, 5):
		var a := lerpf(PI * 1.5, TAU, float(ai) / 4.0)
		pts2.append(Vector2(-ix + sin(a) * r, -izb - cos(a) * r))
	var ring := PackedVector3Array()
	for p2 in pts2:
		ring.append(Vector3(p2.x, y, p2.y))
	return ring


static func wheeled_bin_body_mesh() -> ArrayMesh:
	if _cache.has("wheeled_bin_body_v2"):
		return _cache["wheeled_bin_body_v2"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	# Molded EN-840 240L HDPE silhouette: generous R~9.5cm curved corners, outward upward flare, front pilasters & comb-lift collar
	var specs: Array[Array] = [
		[0.018, 0.205, 0.240, 0.240, 0.078, 0.2, 0.0],
		[0.044, 0.226, 0.264, 0.264, 0.090, 0.5, 0.0],
		[0.072, 0.220, 0.258, 0.258, 0.088, 0.7, 0.0],
		[0.112, 0.228, 0.265, 0.265, 0.090, 1.0, 0.0],
		[0.440, 0.250, 0.288, 0.292, 0.095, 1.0, 0.0],
		[0.775, 0.272, 0.312, 0.320, 0.098, 1.0, 0.0],
		[0.840, 0.277, 0.318, 0.328, 0.098, 0.4, 0.0],
		[0.858, 0.300, 0.338, 0.372, 0.086, 0.0, 0.008],
		[0.916, 0.304, 0.342, 0.376, 0.084, 0.0, 0.010],
		[0.928, 0.286, 0.324, 0.354, 0.080, 0.0, 0.004],
	]
	var rings: Array[PackedVector3Array] = []
	for sp in specs:
		rings.append(_bin_contour_ring(float(sp[0]), float(sp[1]), float(sp[2]), float(sp[3]),
			float(sp[4]), float(sp[5]), float(sp[6])))
	var n_pts := rings[0].size()
	for ri in range(rings.size() - 1):
		var r0 := rings[ri]
		var r1 := rings[ri + 1]
		var v0 := float(ri) / float(rings.size() - 1)
		var v1 := float(ri + 1) / float(rings.size() - 1)
		for i in range(n_pts):
			var ni := (i + 1) % n_pts
			var u0 := float(i) / float(n_pts)
			var u1 := float(i + 1) / float(n_pts)
			_add_quad_cw(st, r0[i], r0[ni], r1[ni], r1[i],
				Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1))
	var bot_c := Vector3(0.0, 0.018, 0.0)
	var top_c := Vector3(0.0, 0.928, 0.014)
	var bot_r := rings[0]
	var top_r := rings[rings.size() - 1]
	for i in range(n_pts):
		var ni := (i + 1) % n_pts
		_add_cw(st, bot_c, bot_r[ni], bot_r[i])
		_add_cw(st, top_c, top_r[i], top_r[ni])
	# Under-collar triangular injection-molded gusset fins (front + sides)
	st.set_smooth_group(-1)
	for gi in range(6):
		var gx := lerpf(-0.185, 0.185, float(gi) / 5.0)
		_append_gusset_fin(st, Vector3(gx, 0.785, 0.320), Vector3(gx, 0.858, 0.328), Vector3(gx, 0.858, 0.372), 0.010)
	for side: float in [-1.0, 1.0]:
		for gi in range(5):
			var gz := lerpf(-0.21, 0.21, float(gi) / 4.0)
			_append_gusset_fin(st, Vector3(side * 0.272, 0.795, gz), Vector3(side * 0.277, 0.858, gz),
				Vector3(side * 0.300, 0.858, gz), 0.010, true)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["wheeled_bin_body_v2"] = mesh
	return mesh


static func _append_gusset_fin(st: SurfaceTool, wall_bot: Vector3, wall_top: Vector3,
		rim_edge: Vector3, half_thick: float, along_x: bool = false) -> void:
	var offset := Vector3(0.0, 0.0, half_thick) if along_x else Vector3(half_thick, 0.0, 0.0)
	var a0 := wall_bot - offset
	var b0 := wall_top - offset
	var c0 := rim_edge - offset
	var a1 := wall_bot + offset
	var b1 := wall_top + offset
	var c1 := rim_edge + offset
	_add_cw(st, a0, b0, c0)
	_add_cw(st, a1, c1, b1)
	_add_quad_cw(st, a0, c0, c1, a1)
	_add_quad_cw(st, b0, b1, c1, c0)


static func wheeled_bin_lid_mesh() -> ArrayMesh:
	if _cache.has("wheeled_bin_lid_v2"):
		return _cache["wheeled_bin_lid_v2"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	# Molded overlapping lid skirt + stepped central trapezoid crown & recessed dish
	var specs: Array[Array] = [
		[0.908, 0.312, 0.348, 0.386, 0.088, 0.0, 0.008],
		[0.916, 0.318, 0.354, 0.392, 0.090, 0.0, 0.010],
		[0.952, 0.316, 0.352, 0.390, 0.088, 0.0, 0.010],
		[0.964, 0.300, 0.336, 0.372, 0.082, 0.0, 0.006],
		[0.970, 0.195, 0.220, 0.245, 0.044, 0.0, 0.0],
		[1.020, 0.145, 0.165, 0.185, 0.036, 0.0, 0.0],
		[1.026, 0.125, 0.145, 0.162, 0.030, 0.0, 0.0],
		[1.016, 0.105, 0.125, 0.140, 0.024, 0.0, 0.0],
	]
	var rings: Array[PackedVector3Array] = []
	for sp in specs:
		rings.append(_bin_contour_ring(float(sp[0]), float(sp[1]), float(sp[2]), float(sp[3]),
			float(sp[4]), float(sp[5]), float(sp[6])))
	var n_pts := rings[0].size()
	for ri in range(rings.size() - 1):
		var r0 := rings[ri]
		var r1 := rings[ri + 1]
		for i in range(n_pts):
			var ni := (i + 1) % n_pts
			_add_quad_cw(st, r0[i], r0[ni], r1[ni], r1[i])
	var bot_c := Vector3(0.0, 0.908, 0.016)
	var top_c := Vector3(0.0, 1.016, 0.008)
	var bot_r := rings[0]
	var top_r := rings[rings.size() - 1]
	for i in range(n_pts):
		var ni := (i + 1) % n_pts
		_add_cw(st, bot_c, bot_r[ni], bot_r[i])
		_add_cw(st, top_c, top_r[i], top_r[ni])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["wheeled_bin_lid_v2"] = mesh
	return mesh


static func bin_canopy_hood_mesh(width: float = 0.88, radius: float = 0.21) -> ArrayMesh:
	var key := "bin_hood_%.2f_%.2f" % [width, radius]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var hw := width * 0.5
	var segs := 14
	var outer_l := PackedVector3Array()
	var outer_r := PackedVector3Array()
	var inner_l := PackedVector3Array()
	var inner_r := PackedVector3Array()
	for i in range(segs + 1):
		var ang := lerpf(PI, 0.0, float(i) / float(segs))
		var cz := cos(ang)
		var sy := sin(ang)
		outer_l.append(Vector3(-hw, sy * radius, cz * radius))
		outer_r.append(Vector3(hw, sy * radius, cz * radius))
		inner_l.append(Vector3(-hw, sy * (radius - 0.022), cz * (radius - 0.022)))
		inner_r.append(Vector3(hw, sy * (radius - 0.022), cz * (radius - 0.022)))
	for i in range(segs):
		_add_cw(st, outer_l[i], outer_r[i], outer_l[i + 1])
		_add_cw(st, outer_l[i + 1], outer_r[i], outer_r[i + 1])
		_add_cw(st, inner_l[i], inner_l[i + 1], inner_r[i])
		_add_cw(st, inner_l[i + 1], inner_r[i + 1], inner_r[i])
		_add_quad_cw(st, outer_l[i], outer_l[i + 1], inner_l[i + 1], inner_l[i])
		_add_quad_cw(st, outer_r[i + 1], outer_r[i], inner_r[i], inner_r[i + 1])
	_add_quad_cw(st, outer_l[0], inner_l[0], inner_r[0], outer_r[0])
	_add_quad_cw(st, outer_r[segs], inner_r[segs], inner_l[segs], outer_l[segs])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func _append_revolved_profile(st: SurfaceTool, stations: Array[Vector2], segs: int,
		close_bottom: bool, close_top: bool) -> void:
	var rings: Array[PackedVector3Array] = []
	for pt: Vector2 in stations:
		var ring := PackedVector3Array()
		for i in range(segs):
			var ang := TAU * float(i) / float(segs)
			ring.append(Vector3(sin(ang) * pt.x, pt.y, -cos(ang) * pt.x))
		rings.append(ring)
	for ri in range(rings.size() - 1):
		var r0 := rings[ri]
		var r1 := rings[ri + 1]
		for i in range(segs):
			var ni := (i + 1) % segs
			_add_quad_cw(st, r0[i], r0[ni], r1[ni], r1[i])
	if close_bottom:
		var bot_c := Vector3(0.0, stations[0].y, 0.0)
		var bot_r := rings[0]
		for i in range(segs):
			var ni := (i + 1) % segs
			_add_cw(st, bot_c, bot_r[ni], bot_r[i])
	if close_top:
		var top_c := Vector3(0.0, stations[stations.size() - 1].y, 0.0)
		var top_r := rings[rings.size() - 1]
		for i in range(segs):
			var ni := (i + 1) % segs
			_add_cw(st, top_c, top_r[i], top_r[ni])


static func sidewalk_bollard_post_mesh() -> ArrayMesh:
	if _cache.has("sidewalk_bollard_post"):
		return _cache["sidewalk_bollard_post"] as ArrayMesh
	# Flanged red delineator post with beveled base rim, gently tapered column, and rounded dome cap.
	var profile: Array[Vector2] = [
		Vector2(0.104, 0.000),
		Vector2(0.102, 0.012),
		Vector2(0.092, 0.022),
		Vector2(0.064, 0.036),
		Vector2(0.050, 0.052),
		Vector2(0.048, 0.140),
		Vector2(0.046, 0.400),
		Vector2(0.044, 0.720),
		Vector2(0.046, 0.734),
		Vector2(0.043, 0.752),
		Vector2(0.032, 0.772),
		Vector2(0.016, 0.783),
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	_append_revolved_profile(st, profile, 20, true, true)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["sidewalk_bollard_post"] = mesh
	return mesh


static func sidewalk_bollard_bands_mesh() -> ArrayMesh:
	if _cache.has("sidewalk_bollard_bands"):
		return _cache["sidewalk_bollard_bands"] as ArrayMesh
	# Two beveled white reflective collar rings matching the street delineator posts.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for band_y: Vector2 in [Vector2(0.425, 0.515), Vector2(0.575, 0.665)]:
		var r_mid := 0.0475 if band_y.x < 0.5 else 0.0465
		var prof: Array[Vector2] = [
			Vector2(r_mid - 0.004, band_y.x),
			Vector2(r_mid, band_y.x + 0.005),
			Vector2(r_mid, band_y.y - 0.005),
			Vector2(r_mid - 0.004, band_y.y),
		]
		_append_revolved_profile(st, prof, 20, false, false)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["sidewalk_bollard_bands"] = mesh
	return mesh


static func _signed_pow(v: float, p: float) -> float:
	return signf(v) * pow(absf(v), p)


static func _superellipse_ring_2d(cx: float, cy: float, rx: float, ry: float, exp_n: float,
		segs: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var p := 2.0 / exp_n
	for i in range(segs):
		var a := TAU * float(i) / float(segs)
		pts.append(Vector2(cx + _signed_pow(cos(a), p) * rx, cy + _signed_pow(sin(a), p) * ry))
	return pts


static func _append_extruded_disc_2d(st: SurfaceTool, center: Vector2, ring: PackedVector2Array,
		z0: float, z1: float) -> void:
	var n := ring.size()
	var cf := Vector3(center.x, center.y, z1)
	var cb := Vector3(center.x, center.y, z0)
	st.set_smooth_group(1)
	for i in range(n):
		var ni := (i + 1) % n
		var pf0 := Vector3(ring[i].x, ring[i].y, z1)
		var pf1 := Vector3(ring[ni].x, ring[ni].y, z1)
		var pb0 := Vector3(ring[i].x, ring[i].y, z0)
		var pb1 := Vector3(ring[ni].x, ring[ni].y, z0)
		_add_cw(st, cf, pf1, pf0)
		_add_cw(st, cb, pb0, pb1)
	st.set_smooth_group(0)
	for i in range(n):
		var ni := (i + 1) % n
		var pf0 := Vector3(ring[i].x, ring[i].y, z1)
		var pf1 := Vector3(ring[ni].x, ring[ni].y, z1)
		var pb0 := Vector3(ring[i].x, ring[i].y, z0)
		var pb1 := Vector3(ring[ni].x, ring[ni].y, z0)
		_add_quad_cw(st, pf0, pf1, pb1, pb0)


static func _offset_closed_loop_2d(centerline: PackedVector2Array, half_w: float) -> Array:
	var n := centerline.size()
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for i in range(n):
		var prev := centerline[(i - 1 + n) % n]
		var next := centerline[(i + 1) % n]
		var tang := (next - prev).normalized()
		# For CCW loops, outward normal is right of tangent: (tang.y, -tang.x)
		var nrm := Vector2(tang.y, -tang.x)
		outer.append(centerline[i] + nrm * half_w)
		inner.append(centerline[i] - nrm * half_w)
	return [inner, outer]


static func _append_extruded_loop_ribbon_2d(st: SurfaceTool, inner: PackedVector2Array,
		outer: PackedVector2Array, z0: float, z1: float) -> void:
	var n := inner.size()
	st.set_smooth_group(1)
	for i in range(n):
		var ni := (i + 1) % n
		var if0 := Vector3(inner[i].x, inner[i].y, z1)
		var if1 := Vector3(inner[ni].x, inner[ni].y, z1)
		var of0 := Vector3(outer[i].x, outer[i].y, z1)
		var of1 := Vector3(outer[ni].x, outer[ni].y, z1)
		_add_quad_cw(st, if0, if1, of1, of0)
		var ib0 := Vector3(inner[i].x, inner[i].y, z0)
		var ib1 := Vector3(inner[ni].x, inner[ni].y, z0)
		var ob0 := Vector3(outer[i].x, outer[i].y, z0)
		var ob1 := Vector3(outer[ni].x, outer[ni].y, z0)
		_add_quad_cw(st, ob0, ob1, ib1, ib0)
	st.set_smooth_group(0)
	for i in range(n):
		var ni := (i + 1) % n
		var if0 := Vector3(inner[i].x, inner[i].y, z1)
		var if1 := Vector3(inner[ni].x, inner[ni].y, z1)
		var ib0 := Vector3(inner[i].x, inner[i].y, z0)
		var ib1 := Vector3(inner[ni].x, inner[ni].y, z0)
		var of0 := Vector3(outer[i].x, outer[i].y, z1)
		var of1 := Vector3(outer[ni].x, outer[ni].y, z1)
		var ob0 := Vector3(outer[i].x, outer[i].y, z0)
		var ob1 := Vector3(outer[ni].x, outer[ni].y, z0)
		_add_quad_cw(st, of0, of1, ob1, ob0)
		_add_quad_cw(st, ib0, ib1, if1, if0)


static func _append_extruded_open_stroke_2d(st: SurfaceTool, pts: PackedVector2Array,
		half_w: float, z0: float, z1: float, cap_segs: int = 8) -> void:
	var n := pts.size()
	var left_pts := PackedVector2Array()
	var right_pts := PackedVector2Array()
	var tangs: Array[Vector2] = []
	for i in range(n):
		var prev := pts[maxi(0, i - 1)]
		var next := pts[mini(n - 1, i + 1)]
		var tang := (next - prev).normalized()
		tangs.append(tang)
		var n_left := Vector2(-tang.y, tang.x)
		left_pts.append(pts[i] + n_left * half_w)
		right_pts.append(pts[i] - n_left * half_w)

	st.set_smooth_group(1)
	for i in range(n - 1):
		_add_quad_cw(st,
			Vector3(right_pts[i].x, right_pts[i].y, z1),
			Vector3(left_pts[i].x, left_pts[i].y, z1),
			Vector3(left_pts[i + 1].x, left_pts[i + 1].y, z1),
			Vector3(right_pts[i + 1].x, right_pts[i + 1].y, z1))
		_add_quad_cw(st,
			Vector3(left_pts[i].x, left_pts[i].y, z0),
			Vector3(right_pts[i].x, right_pts[i].y, z0),
			Vector3(right_pts[i + 1].x, right_pts[i + 1].y, z0),
			Vector3(left_pts[i + 1].x, left_pts[i + 1].y, z0))

	st.set_smooth_group(0)
	for i in range(n - 1):
		_add_quad_cw(st,
			Vector3(left_pts[i].x, left_pts[i].y, z1),
			Vector3(left_pts[i].x, left_pts[i].y, z0),
			Vector3(left_pts[i + 1].x, left_pts[i + 1].y, z0),
			Vector3(left_pts[i + 1].x, left_pts[i + 1].y, z1))
		_add_quad_cw(st,
			Vector3(right_pts[i].x, right_pts[i].y, z0),
			Vector3(right_pts[i].x, right_pts[i].y, z1),
			Vector3(right_pts[i + 1].x, right_pts[i + 1].y, z1),
			Vector3(right_pts[i + 1].x, right_pts[i + 1].y, z0))

	# Rounded semicircular end caps (sweeping clockwise around cap center on +Z)
	for cap_idx: int in [0, n - 1]:
		var c := pts[cap_idx]
		var tang := tangs[cap_idx] if cap_idx == n - 1 else -tangs[0]
		var n_left := Vector2(-tang.y, tang.x)
		var cap_ring := PackedVector2Array()
		for k in range(cap_segs + 1):
			var a := PI * float(k) / float(cap_segs)
			cap_ring.append(c + (n_left * cos(a) + tang * sin(a)) * half_w)
		var cf := Vector3(c.x, c.y, z1)
		var cb := Vector3(c.x, c.y, z0)
		st.set_smooth_group(1)
		for k in range(cap_segs):
			var pf0 := Vector3(cap_ring[k].x, cap_ring[k].y, z1)
			var pf1 := Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z1)
			var pb0 := Vector3(cap_ring[k].x, cap_ring[k].y, z0)
			var pb1 := Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z0)
			_add_cw(st, cf, pf0, pf1)
			_add_cw(st, cb, pb1, pb0)
		st.set_smooth_group(0)
		for k in range(cap_segs):
			var pf0 := Vector3(cap_ring[k].x, cap_ring[k].y, z1)
			var pf1 := Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z1)
			var pb0 := Vector3(cap_ring[k].x, cap_ring[k].y, z0)
			var pb1 := Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z0)
			_add_quad_cw(st, pf1, pf0, pb0, pb1)


static func _append_vivo_v(st: SurfaceTool, cx: float, half_w: float, z0: float, z1: float) -> void:
	# Wide smooth rounded-apex lowercase 'v' (height ~0.41m, width ~0.58m)
	var arc_r := 0.088
	var cy := half_w + arc_r
	var dx := 0.515
	var dy := 0.857
	var n_left := Vector2(-dy, -dx)
	var n_right := Vector2(dy, -dx)
	var t_left := Vector2(cx, cy) + n_left * arc_r
	var t_right := Vector2(cx, cy) + n_right * arc_r
	var leg_len := (0.368 - t_left.y) / dy
	var p_top_l := t_left + Vector2(-dx, dy) * leg_len
	var p_top_r := t_right + Vector2(dx, dy) * leg_len

	var pts := PackedVector2Array()
	for s in range(5):
		pts.append(p_top_l.lerp(t_left, float(s) / 4.0))
	var a0 := atan2(n_left.y, n_left.x)
	var a1 := atan2(n_right.y, n_right.x)
	for s in range(1, 10):
		var ang := lerpf(a0, a1, float(s) / 10.0)
		pts.append(Vector2(cx + cos(ang) * arc_r, cy + sin(ang) * arc_r))
	for s in range(5):
		pts.append(t_right.lerp(p_top_r, float(s) / 4.0))
	_append_extruded_open_stroke_2d(st, pts, half_w, z0, z1, 8)


static func _append_oppo_p(st: SurfaceTool, cx: float, cy: float, rx: float, ry: float,
		exp_n: float, half_w: float, z0: float, z1: float) -> void:
	var cl := _superellipse_ring_2d(cx, cy, rx, ry, exp_n, 44)
	var bands := _offset_closed_loop_2d(cl, half_w)
	var inner: PackedVector2Array = bands[0]
	var outer: PackedVector2Array = bands[1]
	_append_extruded_loop_ribbon_2d(st, inner, outer, z0, z1)

	# Seamless bottom-left vertical stem joining outer edge [x_l .. x_r] downward without overlap
	var x_l := cx - rx - half_w
	var x_r := cx - rx + half_w
	var top_chain := PackedVector2Array([Vector2(x_l, cy)])
	for p in outer:
		if p.y < cy and p.x > x_l + 0.001 and p.x < x_r - 0.001:
			top_chain.append(p)
	# Interpolate exact outer oval y where x crosses x_r
	var y_right := cy - 0.015
	for i in range(outer.size()):
		var a := outer[i]
		var b := outer[(i + 1) % outer.size()]
		if a.y <= cy and b.y <= cy and a.x <= x_r and b.x >= x_r and absf(b.x - a.x) > 1e-5:
			var t := (x_r - a.x) / (b.x - a.x)
			y_right = lerpf(a.y, b.y, t)
			break
	top_chain.append(Vector2(x_r, y_right))

	var cap_y := -0.105
	var m := top_chain.size()
	st.set_smooth_group(1)
	for j in range(m - 1):
		var tl := top_chain[j]
		var tr := top_chain[j + 1]
		var bl := Vector2(tl.x, cap_y)
		var br := Vector2(tr.x, cap_y)
		_add_quad_cw(st, Vector3(bl.x, bl.y, z1), Vector3(tl.x, tl.y, z1),
			Vector3(tr.x, tr.y, z1), Vector3(br.x, br.y, z1))
		_add_quad_cw(st, Vector3(br.x, br.y, z0), Vector3(tr.x, tr.y, z0),
			Vector3(tl.x, tl.y, z0), Vector3(bl.x, bl.y, z0))

	st.set_smooth_group(0)
	_add_quad_cw(st, Vector3(x_l, cy, z1), Vector3(x_l, cap_y, z1),
		Vector3(x_l, cap_y, z0), Vector3(x_l, cy, z0))
	_add_quad_cw(st, Vector3(x_r, cap_y, z1), Vector3(x_r, y_right, z1),
		Vector3(x_r, y_right, z0), Vector3(x_r, cap_y, z0))

	# Semicircular rounded bottom cap (CCW from PI to TAU on bottom half)
	var cap_c := Vector2(cx - rx, cap_y)
	var cap_ring := PackedVector2Array()
	var cap_segs := 10
	for k in range(cap_segs + 1):
		var ang := lerpf(PI, TAU, float(k) / float(cap_segs))
		cap_ring.append(cap_c + Vector2(cos(ang), sin(ang)) * half_w)
	var cf := Vector3(cap_c.x, cap_c.y, z1)
	var cb := Vector3(cap_c.x, cap_c.y, z0)
	st.set_smooth_group(1)
	for k in range(cap_segs):
		_add_cw(st, cf, Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z1),
			Vector3(cap_ring[k].x, cap_ring[k].y, z1))
		_add_cw(st, cb, Vector3(cap_ring[k].x, cap_ring[k].y, z0),
			Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z0))
	st.set_smooth_group(0)
	for k in range(cap_segs):
		_add_quad_cw(st,
			Vector3(cap_ring[k].x, cap_ring[k].y, z1),
			Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z1),
			Vector3(cap_ring[k + 1].x, cap_ring[k + 1].y, z0),
			Vector3(cap_ring[k].x, cap_ring[k].y, z0))


static func brand_vivo_logo_mesh() -> ArrayMesh:
	if _cache.has("brand_vivo_logo"):
		return _cache["brand_vivo_logo"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := 0.043
	var z0 := 0.0
	var z1 := 0.048
	# Lowercase 'v', 'i', 'v', 'o' (~2.22m wide x 0.49m tall, local baseline y = 0)
	_append_vivo_v(st, -0.78, hw, z0, z1)
	var i_pts := PackedVector2Array([Vector2(-0.37, 0.043), Vector2(-0.37, 0.258)])
	_append_extruded_open_stroke_2d(st, i_pts, hw, z0, z1, 8)
	var dot_ring := _superellipse_ring_2d(-0.37, 0.440, 0.048, 0.043, 2.2, 18)
	_append_extruded_disc_2d(st, Vector2(-0.37, 0.440), dot_ring, z0, z1)
	_append_vivo_v(st, 0.03, hw, z0, z1)
	var o_cl := _superellipse_ring_2d(0.75, 0.205, 0.285, 0.162, 2.45, 44)
	var o_bands := _offset_closed_loop_2d(o_cl, hw)
	_append_extruded_loop_ribbon_2d(st, o_bands[0] as PackedVector2Array, o_bands[1] as PackedVector2Array, z0, z1)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["brand_vivo_logo"] = mesh
	return mesh


static func brand_oppo_logo_mesh() -> ArrayMesh:
	if _cache.has("brand_oppo_logo"):
		return _cache["brand_oppo_logo"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := 0.031
	var rx := 0.172
	var ry := 0.088
	var cy := 0.120
	var exp_n := 2.65
	var z0 := 0.0
	var z1 := 0.045
	# Compact wide-oval lowercase 'o p p o' (~1.84m wide x 0.37m total height)
	var o1_cl := _superellipse_ring_2d(-0.715, cy, rx, ry, exp_n, 44)
	var o1_b := _offset_closed_loop_2d(o1_cl, hw)
	_append_extruded_loop_ribbon_2d(st, o1_b[0] as PackedVector2Array, o1_b[1] as PackedVector2Array, z0, z1)
	_append_oppo_p(st, -0.240, cy, rx, ry, exp_n, hw, z0, z1)
	_append_oppo_p(st, 0.240, cy, rx, ry, exp_n, hw, z0, z1)
	var o2_cl := _superellipse_ring_2d(0.715, cy, rx, ry, exp_n, 44)
	var o2_b := _offset_closed_loop_2d(o2_cl, hw)
	_append_extruded_loop_ribbon_2d(st, o2_b[0] as PackedVector2Array, o2_b[1] as PackedVector2Array, z0, z1)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["brand_oppo_logo"] = mesh
	return mesh


static func chinese_eave_roof_mesh(width: float = 5.2, depth: float = 1.25, drop_h: float = 0.42,
		eave_lift: float = 0.22, wing_spread: float = 0.10, with_crest_ribs: bool = true) -> ArrayMesh:
	var key := "cn_eave_%.2f_%.2f_%.2f_%.2f_%.2f_%d" % [width, depth, drop_h, eave_lift, wing_spread, int(with_crest_ribs)]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var tile_count := maxi(8, roundi(width / 0.24))
	var nx := tile_count * 6
	var nz := 10
	var half_w := width * 0.5
	var top_grid: Array[PackedVector3Array] = []
	var bot_grid: Array[PackedVector3Array] = []
	for iz in range(nz + 1):
		var tz := float(iz) / float(nz)
		var base_y := pow(1.0 - tz, 1.42) * drop_h
		var row_t := PackedVector3Array()
		var row_b := PackedVector3Array()
		for ix in range(nx + 1):
			var fx := (float(ix) / float(nx)) * 2.0 - 1.0 # -1 .. +1
			var corner_t := smoothstep(0.64, 1.0, absf(fx))
			var wing_lift := corner_t * tz * tz * eave_lift
			var x_flare := signf(fx) * pow(corner_t, 1.5) * pow(tz, 1.35) * wing_spread
			var tile_profile := 0.5 - 0.5 * cos(TAU * float(ix) / 6.0)
			var rib := tile_profile * 0.045 * smoothstep(0.0, 0.25, tz) if with_crest_ribs else 0.0
			var ridge_lip := smoothstep(0.88, 1.0, tz) * 0.018
			var px := fx * half_w + x_flare
			var pz := tz * depth + pow(corner_t, 2.0) * pow(tz, 1.4) * (wing_spread * 0.55)
			var py_t := base_y + wing_lift + rib + ridge_lip
			var py_b := base_y + wing_lift - 0.075
			row_t.append(Vector3(px, py_t, pz))
			row_b.append(Vector3(px, py_b, pz))
		top_grid.append(row_t)
		bot_grid.append(row_b)

	for iz in range(nz):
		var ta := top_grid[iz]
		var tb := top_grid[iz + 1]
		var ba := bot_grid[iz]
		var bb := bot_grid[iz + 1]
		for ix in range(nx):
			_add_quad_cw(st, ta[ix], ta[ix + 1], tb[ix + 1], tb[ix])
			_add_quad_cw(st, ba[ix + 1], ba[ix], bb[ix], bb[ix + 1])

	# Front (+Z), back (-Z), left (-X), right (+X) fascia edges
	for ix in range(nx):
		_add_quad_cw(st, bot_grid[nz][ix], top_grid[nz][ix], top_grid[nz][ix + 1], bot_grid[nz][ix + 1])
		_add_quad_cw(st, bot_grid[0][ix + 1], top_grid[0][ix + 1], top_grid[0][ix], bot_grid[0][ix])
	for iz in range(nz):
		_add_quad_cw(st, bot_grid[iz][0], top_grid[iz][0], top_grid[iz + 1][0], bot_grid[iz + 1][0])
		_add_quad_cw(st, bot_grid[iz + 1][nx], top_grid[iz + 1][nx], top_grid[iz][nx], bot_grid[iz][nx])

	# Molded barrel tile eave-end bosses (瓦当) along the upturned front eave edge
	if with_crest_ribs:
		for bi in range(tile_count):
			var end_tile := top_grid[nz][bi * 6 + 3]
			var tile_center := Vector2(end_tile.x, end_tile.y - 0.045)
			var disc := _superellipse_ring_2d(tile_center.x, tile_center.y, 0.049, 0.049, 2.0, 12)
			_append_extruded_disc_2d(st, tile_center, disc, end_tile.z - 0.03, end_tile.z + 0.023)

	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func hotpot_moon_gate_frame_mesh(outer_w: float = 3.56, outer_h: float = 2.66,
		gate_cy: float = 1.24, radius: float = 1.02, depth: float = 0.36) -> ArrayMesh:
	var key := "moon_gate_%.2f_%.2f_%.2f_%.2f_%.2f" % [outer_w, outer_h, gate_cy, radius, depth]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var hw := outer_w * 0.5
	var top_h := outer_h - gate_cy
	var bot_h := gate_cy
	# Collect exact outer corner angles + uniform samples sorted CCW (-PI .. PI)
	var angs: Array[float] = [
		atan2(top_h, hw), atan2(top_h, -hw), atan2(-bot_h, -hw), atan2(-bot_h, hw)
	]
	for i in range(44):
		angs.append(-PI + TAU * (float(i) + 0.5) / 44.0)
	angs.sort()
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	for a: float in angs:
		var ca := cos(a)
		var sa := sin(a)
		inner.append(Vector2(ca * radius, gate_cy + sa * radius))
		var tx := hw / maxf(absf(ca), 1e-5)
		var ty := (top_h / maxf(sa, 1e-5)) if sa >= 0.0 else (bot_h / maxf(-sa, 1e-5))
		var t := minf(tx, ty)
		outer.append(Vector2(ca * t, gate_cy + sa * t))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_extruded_loop_ribbon_2d(st, inner, outer, -depth * 0.5, depth * 0.5)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func hotpot_moon_gate_rim_mesh(gate_cy: float = 1.24, radius: float = 1.02,
		rim_w: float = 0.095, depth: float = 0.42) -> ArrayMesh:
	var key := "moon_rim_%.2f_%.2f_%.2f_%.2f" % [gate_cy, radius, rim_w, depth]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var cl := _superellipse_ring_2d(0.0, gate_cy, radius + rim_w * 0.45, radius + rim_w * 0.45, 2.0, 48)
	var bands := _offset_closed_loop_2d(cl, rim_w * 0.52)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_extruded_loop_ribbon_2d(st, bands[0] as PackedVector2Array, bands[1] as PackedVector2Array, -depth * 0.5, depth * 0.5)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func hotpot_lantern_body_mesh() -> ArrayMesh:
	if _cache.has("hotpot_lantern_body"):
		return _cache["hotpot_lantern_body"] as ArrayMesh
	# Ribbed traditional Chinese silk lantern envelope (y = -0.20 .. +0.20)
	var profile: Array[Vector2] = []
	for row in 41:
		var y := (row-20)*.01
		var r := .201*sqrt(1.-pow(y/.225,2.))
		profile.append(Vector2(r+(.0037 if row%2 else -.0037),y))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	_append_revolved_profile(st, profile, 28, false, false)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["hotpot_lantern_body"] = mesh
	return mesh


static func hotpot_lantern_trim_mesh() -> ArrayMesh:
	if _cache.has("hotpot_lantern_trim"):
		return _cache["hotpot_lantern_trim"] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	# Top lacquer/gold collar + hanging loop ferrule
	var top_cap: Array[Vector2] = [
		Vector2(0.095, 0.195),
		Vector2(0.104, 0.212),
		Vector2(0.076, 0.228),
		Vector2(0.022, 0.236),
		Vector2(0.010, 0.280),
	]
	_append_revolved_profile(st, top_cap, 16, true, true)
	# Bottom collar + tiered tassel pendant
	var bot_cap: Array[Vector2] = [
		Vector2(0.008, -0.365),
		Vector2(0.028, -0.340),
		Vector2(0.018, -0.255),
		Vector2(0.036, -0.238),
		Vector2(0.098, -0.212),
		Vector2(0.092, -0.195),
	]
	_append_revolved_profile(st, bot_cap, 16, true, true)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["hotpot_lantern_trim"] = mesh
	return mesh


static func hotpot_pot_mesh() -> ArrayMesh:
	if _cache.has("hotpot_pot"):
		return _cache["hotpot_pot"] as ArrayMesh
	# Flared Yuanyang divided hotpot bowl + internal S-baffle wall + twin side handles
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var wall_prof: Array[Vector2] = [
		Vector2(0.175, 0.000),
		Vector2(0.205, 0.015),
		Vector2(0.228, 0.055),
		Vector2(0.244, 0.102),
		Vector2(0.264, 0.114),
		Vector2(0.264, 0.122),
		Vector2(0.235, 0.114),
		Vector2(0.214, 0.060),
		Vector2(0.185, 0.016),
		Vector2(0.004, 0.014),
	]
	_append_revolved_profile(st, wall_prof, 24, true, false)
	# Internal S-curve Yuanyang baffle divider along Z = [-0.21 .. +0.21]
	var pts := PackedVector2Array()
	for s in range(13):
		var t := float(s) / 12.0 * 2.0 - 1.0
		pts.append(Vector2(sin(t * PI) * 0.042, t * 0.215))
	# Extrude baffle vertically y = 0.014 .. 0.116 in XZ plane
	var b_pts := PackedVector2Array()
	var b_z0 := 0.014
	var b_z1 := 0.114
	for p in pts:
		b_pts.append(p)
	var n := b_pts.size()
	var hw := 0.006
	for i in range(n - 1):
		var seg := (b_pts[i + 1] - b_pts[i]).normalized()
		var nrm := Vector2(-seg.y, seg.x) * hw
		var al := Vector3(b_pts[i].x + nrm.x, b_z1, b_pts[i].y + nrm.y)
		var ar := Vector3(b_pts[i].x - nrm.x, b_z1, b_pts[i].y - nrm.y)
		var bl := Vector3(b_pts[i + 1].x + nrm.x, b_z1, b_pts[i + 1].y + nrm.y)
		var br := Vector3(b_pts[i + 1].x - nrm.x, b_z1, b_pts[i + 1].y - nrm.y)
		_add_quad_cw(st, al, ar, br, bl)
		_add_quad_cw(st, Vector3(ar.x, b_z0, ar.z), Vector3(ar.x, b_z1, ar.z), Vector3(br.x, b_z1, br.z), Vector3(br.x, b_z0, br.z))
		_add_quad_cw(st, Vector3(bl.x, b_z0, bl.z), Vector3(bl.x, b_z1, bl.z), Vector3(al.x, b_z1, al.z), Vector3(al.x, b_z0, al.z))
	# Side loop ears at +/- X
	for sx: float in [-1.0, 1.0]:
		var ex := sx * 0.268
		for ring_ang in range(6):
			var a0 := lerpf(-0.55, 0.55, float(ring_ang) / 5.0)
			var a1 := lerpf(-0.55, 0.55, float(ring_ang + 1) / 5.0)
			var r_h := 0.024
			var p0 := Vector3(ex + sx * (1.0 - absf(a0)) * 0.025, 0.095, sin(a0) * 0.065)
			var p1 := Vector3(ex + sx * (1.0 - absf(a1)) * 0.025, 0.095, sin(a1) * 0.065)
			_add_quad_cw(st, p0 + Vector3(0, r_h * 0.35, 0), p1 + Vector3(0, r_h * 0.35, 0),
				p1 + Vector3(0, -r_h * 0.35, 0), p0 + Vector3(0, -r_h * 0.35, 0))
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["hotpot_pot"] = mesh
	return mesh


static func hotpot_plate_mesh(radius: float = 0.135, depth: float = 0.028) -> ArrayMesh:
	var key := "hp_plate_%.3f_%.3f" % [radius, depth]
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var prof: Array[Vector2] = [
		Vector2(radius * 0.56, 0.000),
		Vector2(radius * 0.86, depth * 0.45),
		Vector2(radius, depth),
		Vector2(radius * 0.96, depth + 0.004),
		Vector2(radius * 0.78, depth * 0.42),
		Vector2(radius * 0.48, depth * 0.18),
		Vector2(0.003, depth * 0.16),
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	_append_revolved_profile(st, prof, 18, true, false)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


static func hotpot_wine_jug_mesh() -> ArrayMesh:
	if _cache.has("hotpot_wine_jug"):
		return _cache["hotpot_wine_jug"] as ArrayMesh
	# Authentic globular celadon liquor bottle from Sichuan hotpot table photo
	var prof: Array[Vector2] = [
		Vector2(0.036, 0.000),
		Vector2(0.056, 0.042),
		Vector2(0.058, 0.088),
		Vector2(0.040, 0.125),
		Vector2(0.018, 0.152),
		Vector2(0.020, 0.178),
		Vector2(0.026, 0.192),
		Vector2(0.018, 0.194),
		Vector2(0.012, 0.160),
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	_append_revolved_profile(st, prof, 16, true, true)
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["hotpot_wine_jug"] = mesh
	return mesh


static func hotpot_meat_rolls_mesh() -> ArrayMesh:
	if _cache.has("hotpot_meat_rolls"):
		return _cache["hotpot_meat_rolls"] as ArrayMesh
	# 5 curled sliced beef/mutton cylinders fanned over an oblong platter bed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rolls: Array[Array] = [
		[Vector3(-0.052, 0.018, -0.024), 0.18, 0.095],
		[Vector3(-0.026, 0.022, 0.008), 0.08, 0.105],
		[Vector3(0.000, 0.026, -0.016), -0.04, 0.105],
		[Vector3(0.026, 0.022, 0.010), -0.14, 0.102],
		[Vector3(0.052, 0.018, -0.020), -0.22, 0.092],
	]
	for roll: Array in rolls:
		var rc: Vector3 = roll[0]
		var yaw: float = roll[1]
		var r_len: float = roll[2]
		var basis_r := Basis(Vector3.UP, yaw)
		var segs := 10
		var half_l := r_len * 0.5
		var rr := 0.0145
		var f_ring := PackedVector3Array()
		var b_ring := PackedVector3Array()
		for i in range(segs):
			var a := TAU * float(i) / float(segs)
			var lx := cos(a) * rr
			var ly := sin(a) * rr
			f_ring.append(rc + basis_r * Vector3(lx, ly, half_l))
			b_ring.append(rc + basis_r * Vector3(lx, ly, -half_l))
		var cf := rc + basis_r * Vector3(0.0, 0.0, half_l)
		var cb := rc + basis_r * Vector3(0.0, 0.0, -half_l)
		for i in range(segs):
			var ni := (i + 1) % segs
			_add_quad_cw(st, f_ring[i], f_ring[ni], b_ring[ni], b_ring[i])
			_add_cw(st, cf, f_ring[ni], f_ring[i])
			_add_cw(st, cb, b_ring[i], b_ring[ni])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache["hotpot_meat_rolls"] = mesh
	return mesh


static func hotpot_broth_half_mesh(is_left_side: bool = true) -> ArrayMesh:
	var key := "hotpot_broth_%d" % int(is_left_side)
	if _cache.has(key):
		return _cache[key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var r := 0.214
	var y := 0.088
	var steps := 24
	var s_pts := PackedVector3Array()
	var r_pts := PackedVector3Array()
	var sign_x := -1.0 if is_left_side else 1.0
	for i in range(steps + 1):
		var a := lerpf(-PI * 0.5, PI * 0.5, float(i) / float(steps))
		var pz := sin(a) * r
		var sx := sin(pz / r * PI) * 0.042
		var rx := sign_x * cos(a) * r
		s_pts.append(Vector3(sx, y, pz))
		r_pts.append(Vector3(rx, y, pz))
	for i in range(steps):
		if is_left_side:
			_add_quad_cw(st, r_pts[i], s_pts[i], s_pts[i + 1], r_pts[i + 1])
		else:
			_add_quad_cw(st, s_pts[i], r_pts[i], r_pts[i + 1], s_pts[i + 1])
	st.index()
	st.generate_normals()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh
	return mesh


static func starlight_pavers(size: Vector2, pitch: Vector2, staggered: bool = false) -> ArrayMesh:
	var cache_key := "starlight_pavers_%s_%s_%s" % [size, pitch, staggered]
	if _cache.has(cache_key):
		return _cache[cache_key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for row in range(ceili(size.y / pitch.y)):
		var z := row * pitch.y
		var start := -pitch.x * 0.5 if staggered and (row % 2) else 0.0
		for column in range(ceili((size.x - start) / pitch.x)):
			var x := start + column * pitch.x
			var a := Vector2(maxf(0.0, x), z) + Vector2.ONE * 0.012
			var b := Vector2(minf(size.x, x + pitch.x), minf(size.y, z + pitch.y)) - Vector2.ONE * 0.012
			if b.x - a.x < 0.025 or b.y - a.y < 0.025:
				continue
			var trim := Vector2.ONE * 0.009
			var rim := [Vector2(a.x, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y), Vector2(a.x, b.y)]
			var top := [a + trim, Vector2(b.x - trim.x, a.y + trim.y), b - trim,
				Vector2(a.x + trim.x, b.y - trim.y)]
			var tone := 0.84 + 0.16 * fposmod(sin(row * 55.13 + column * 26.17) * 134.51, 1.0)
			st.set_color(Color(tone, tone, tone, 1))
			_add_quad_cw(st, _paver_vertex(top[0], 0.026), _paver_vertex(top[1], 0.026),
				_paver_vertex(top[2], 0.026), _paver_vertex(top[3], 0.026), top[0], top[1], top[2], top[3])
			for k in range(4):
				var n := (k + 1) % 4
				_add_quad_cw(st, _paver_vertex(top[n], 0.026), _paver_vertex(top[k], 0.026),
					_paver_vertex(rim[k], 0.012), _paver_vertex(rim[n], 0.012))
	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()
	_cache[cache_key] = mesh
	return mesh


static func _paver_vertex(at: Vector2, y: float) -> Vector3:
	return Vector3(at.x, y, at.y)
