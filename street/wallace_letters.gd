@tool
extends RefCounted
## Sculpted 3D channel lettering and emblem for Wallace (华莱士).
## Coordinates use a 100-unit cap height, y down.
## Separate surfaces let the opal acrylic faces glow cleanly at night while the
## brushed metallic returns and outer bezels stay dark and crisp in 3D relief.

const TITLE_STROKES := [
	# 华
	[
		[11, 35, 9, 25, 24, 15, 36, 9, 43],
		[11, 26, 26, 26, 52],
		[10, 86, 17, 72, 24, 58, 30, 48, 34],
		[11, 56, 8, 56, 39, 57, 45, 62, 48, 82, 48, 88, 46, 90, 39, 90, 34],
		[11, 8, 67, 92, 67],
		[11, 50, 52, 50, 94],
	],
	# 莱
	[
		[10, 10, 16, 90, 16],
		[10, 32, 6, 32, 27],
		[10, 68, 6, 68, 27],
		[10, 18, 36, 82, 36],
		[9, 24, 45, 33, 55],
		[9, 76, 44, 67, 55],
		[10, 9, 63, 91, 63],
		[11, 50, 27, 50, 94],
		[10, 48, 64, 37, 76, 23, 86, 10, 92],
		[10, 52, 64, 63, 76, 77, 86, 90, 92],
	],
	# 士
	[
		[12, 9, 44, 91, 44],
		[12, 50, 10, 50, 86],
		[12, 20, 87, 80, 87],
	],
]

const WORDMARK_STROKES := [
	# W
	[[16.5, 10, 12, 27, 88, 50, 34, 73, 88, 90, 12]],
	# A
	[[16.5, 14, 88, 50, 12, 86, 88], [15, 27, 63, 73, 63]],
	# L
	[[16.5, 22, 12, 22, 88, 82, 88]],
	# L
	[[16.5, 22, 12, 22, 88, 82, 88]],
	# A
	[[16.5, 14, 88, 50, 12, 86, 88], [15, 27, 63, 73, 63]],
	# C
	[[16.5, 82, 25, 70, 14, 52, 11, 33, 16, 20, 31, 16, 50, 20, 69, 33, 84, 52, 89, 70, 86, 82, 75]],
	# E
	[[16.5, 80, 12, 22, 12, 22, 88, 82, 88], [15, 22, 49, 71, 49]],
]

const W_EMBLEM_STROKES := [
	[13, 15, 22, 30, 80, 50, 34, 70, 80, 85, 22],
]


static func build_title() -> ArrayMesh:
	## Surface 0: Opal acrylic face + proud blister edge
	## Surface 1: Brushed metallic channel returns + crisp outer bezel flange
	var faces := SurfaceTool.new()
	var metal := SurfaceTool.new()
	faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	metal.begin(Mesh.PRIMITIVE_TRIANGLES)
	var scale_x := 0.0063
	var scale_y := 0.0063
	var pitch := 0.77
	var ret_depth := 0.062
	var cap_step := 0.011
	var rim_extra := 1.45
	var stroke_id := 0
	for glyph in TITLE_STROKES.size():
		var ox := (glyph - 1.0) * pitch
		for stroke: Array in TITLE_STROKES[glyph]:
			var path := _to_path(stroke)
			var z_jit := stroke_id * 0.00012
			# Metallic return + slightly wider bezel flange behind the acrylic cap
			var rim_polys := Geometry2D.offset_polyline(path, stroke[0] * 0.5 + rim_extra,
				Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
			for pts in rim_polys:
				_extrude_solid(metal, metal, pts, ox, scale_x, scale_y, 0.0, ret_depth + z_jit)
			# Proud opal acrylic cap in front of the metallic bezel
			var cap_polys := Geometry2D.offset_polyline(path, stroke[0] * 0.5,
				Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
			for pts in cap_polys:
				_extrude_solid(faces, faces, pts, ox, scale_x, scale_y, ret_depth + z_jit, ret_depth + cap_step + z_jit)
			stroke_id += 1
	var mesh := faces.commit()
	metal.commit(mesh)
	return mesh


static func build_wordmark() -> ArrayMesh:
	## 3D extruded "WALLACE" subtitle wordmark.
	## Surface 0: Warm-gold backlit acrylic face
	## Surface 1: Brushed gold metallic returns
	var faces := SurfaceTool.new()
	var sides := SurfaceTool.new()
	faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	var scale_x := 0.00138
	var scale_y := 0.00140
	var pitch := 0.144
	var depth := 0.026
	var stroke_id := 0
	for glyph in WORDMARK_STROKES.size():
		var ox := (glyph - 3.0) * pitch
		for stroke: Array in WORDMARK_STROKES[glyph]:
			var path := _to_path(stroke)
			var z_jit := stroke_id * 0.00008
			var polys := Geometry2D.offset_polyline(path, stroke[0] * 0.5,
				Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
			for pts in polys:
				_extrude_solid(faces, sides, pts, ox, scale_x, scale_y, 0.0, depth + z_jit)
			stroke_id += 1
	var mesh := faces.commit()
	sides.commit(mesh)
	return mesh


static func build_emblem(size: float = 0.68) -> ArrayMesh:
	## Sculpted 3D Wallace "W" rounded-square crest badge.
	## Surface 0: Warm cream-ivory backlit opal acrylic plaque
	## Surface 1: Brushed champagne-gold outer bezel frame + W metallic returns
	## Surface 2: Glossy crimson-red acrylic "W" monogram face
	var opal := SurfaceTool.new()
	var gold := SurfaceTool.new()
	var crimson := SurfaceTool.new()
	opal.begin(Mesh.PRIMITIVE_TRIANGLES)
	gold.begin(Mesh.PRIMITIVE_TRIANGLES)
	crimson.begin(Mesh.PRIMITIVE_TRIANGLES)

	var half := size * 0.5
	var radius := size * 0.19
	var outer_pts := _rounded_rect(half + 0.020, half + 0.020, radius + 0.014, 8)
	var inner_pts := _rounded_rect(half, half, radius, 8)
	# Outer metallic gold bezel casing (z = 0.0 .. 0.056)
	_extrude_world_poly(gold, gold, outer_pts, 0.0, 0.056)
	# Inner luminous opal plaque sitting proud at z = 0.056 .. 0.068
	_extrude_world_poly(opal, opal, inner_pts, 0.056, 0.068)

	# Bold sculpted 3D crimson "W" mounted on the opal plaque (z = 0.068 .. 0.094)
	var w_scale := (size * 0.78) / 100.0
	for stroke: Array in W_EMBLEM_STROKES:
		var path := _to_path(stroke)
		var rim_polys := Geometry2D.offset_polyline(path, stroke[0] * 0.5 + 1.3,
			Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
		for pts in rim_polys:
			_extrude_solid(gold, gold, pts, 0.0, w_scale, w_scale, 0.068, 0.086)
		var cap_polys := Geometry2D.offset_polyline(path, stroke[0] * 0.5,
			Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
		for pts in cap_polys:
			_extrude_solid(crimson, crimson, pts, 0.0, w_scale, w_scale, 0.086, 0.094)

	var mesh := opal.commit()
	gold.commit(mesh)
	crimson.commit(mesh)
	return mesh


static func _to_path(stroke: Array) -> PackedVector2Array:
	var path := PackedVector2Array()
	for i in range(1, stroke.size(), 2):
		path.append(Vector2(stroke[i], stroke[i + 1]))
	return path


static func _rounded_rect(hx: float, hy: float, r: float, segs: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var rr := minf(r, minf(hx, hy))
	var corners := [
		Vector2(hx - rr, hy - rr),
		Vector2(-hx + rr, hy - rr),
		Vector2(-hx + rr, -hy + rr),
		Vector2(hx - rr, -hy + rr),
	]
	for c in 4:
		var start_a := c * PI * 0.5
		for s in range(segs + 1):
			var a := start_a + (float(s) / float(segs)) * PI * 0.5
			pts.append(corners[c] + Vector2(cos(a), sin(a)) * rr)
	return pts


static func _extrude_solid(front_st: SurfaceTool, side_st: SurfaceTool, points: PackedVector2Array,
		ox: float, sx: float, sy: float, z0: float, z1: float) -> void:
	var pts := points.duplicate()
	if Geometry2D.is_polygon_clockwise(pts):
		pts.reverse()
	var world_pts := PackedVector2Array()
	for p in pts:
		world_pts.append(Vector2((p.x - 50.0) * sx + ox, (50.0 - p.y) * sy))
	_emit_extrusion(front_st, side_st, pts, world_pts, z0, z1)


static func _extrude_world_poly(front_st: SurfaceTool, side_st: SurfaceTool, world_ccw: PackedVector2Array,
		z0: float, z1: float) -> void:
	# Convert Y-up CCW to Y-down CCW (i.e. CW in Y-up) for Godot front-face convention.
	var tri_pts := PackedVector2Array()
	var cw_world := PackedVector2Array()
	for i in range(world_ccw.size() - 1, -1, -1):
		var p := world_ccw[i]
		cw_world.append(p)
		tri_pts.append(Vector2(p.x, -p.y))
	_emit_extrusion(front_st, side_st, tri_pts, cw_world, z0, z1)


static func _emit_extrusion(front_st: SurfaceTool, side_st: SurfaceTool, tri_2d: PackedVector2Array,
		ring_xy: PackedVector2Array, z0: float, z1: float) -> void:
	var rim := PackedVector3Array()
	for p in ring_xy:
		rim.append(Vector3(p.x, p.y, z1))
	var indices := Geometry2D.triangulate_polygon(tri_2d)
	for index in indices:
		front_st.set_normal(Vector3.BACK)
		front_st.add_vertex(rim[index])
	var d := Vector3(0.0, 0.0, z0 - z1)
	for i in rim.size():
		var a := rim[i - 1]
		var b := rim[i]
		var edge := b - a
		if edge.length_squared() < 1e-10:
			continue
		var normal := Vector3.BACK.cross(edge).normalized()
		for vertex in [a, a + d, b, b, a + d, b + d]:
			side_st.set_normal(normal)
			side_st.add_vertex(vertex)
