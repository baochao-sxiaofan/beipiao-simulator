@tool
extends RefCounted
## Rounded channel lettering. Coordinates use a 100-unit cap height, y down.
## Keeping the returns separate lets only the milk glass light up after dark.
const STROKES := [
	[
		[10,50,5,50,12], [9,8,23,8,18,11,14,16,13,84,13,89,14,92,18,92,23],
		[8,14,32,8,39], [9,30,29,30,40,32,44,37,46,66,46,71,44,74,39],
		[8,44,24,49,29], [9,69,24,55,33,38,41,23,47,10,50], [9,84,31,93,40],
		[9,13,76,13,66,15,62,19,61,81,61,85,62,87,66,87,76],
		[9,13,77,87,77], [10,50,54,50,92],
		[9,7,94,55,93,86,91], [9,82,86,93,95]
	], [
		[10,10,6,90,6], [10,50,6,50,44],
		[9,6,38,6,28,7,24,11,22,89,22,93,24,94,28,94,38],
		[8,24,33,29,43], [8,70,33,75,43],
		[10,10,57,83,57,88,58,90,62,90,94,9,94], [9,14,75,88,75]
	], [
		[10,6,12,15,25], [11,14,55,11,69,7,81,4,88],
		[10,29,35,43,35,41,50,36,64,31,77,26,84],
		[11,57,6,57,85,56,91,52,94,44,94],
		[11,91,23,82,35,68,47], [11,58,26,64,45,71,63,81,77,94,89]
	], [
		[10,15,11,15,79], [10,5,34,25,34], [10,5,84,23,76],
		[10,29,94,36,78,39,59,39,28,41,24,45,23,94,23],
		[9,39,46,56,46,56,70,55,76,50,78,46,78],
		[10,68,5,69,29,71,46,75,63,82,79,94,94],
		[10,91,42,86,59,78,73,67,85,55,94], [9,85,6,89,12]
	]
]

static func build() -> ArrayMesh:
	var faces := SurfaceTool.new()
	var sides := SurfaceTool.new()
	faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	for glyph in STROKES.size():
		for stroke: Array in STROKES[glyph]:
			var path := PackedVector2Array()
			for i in range(1,stroke.size(),2):
				path.append(Vector2(stroke[i],stroke[i+1]))
			var polys := Geometry2D.offset_polyline(path,stroke[0]*.5,
				Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
			for points in polys:
				_extrude(faces,sides,points,glyph)
	var mesh := faces.commit()
	sides.commit(mesh)
	return mesh

static func _extrude(faces: SurfaceTool, sides: SurfaceTool, points: PackedVector2Array, glyph: int) -> void:
	var rim := PackedVector3Array()
	if Geometry2D.is_polygon_clockwise(points):
		points.reverse()
	for p in points:
		rim.append(Vector3((p.x-50)*.00675+(glyph-1.5)*.731,(50-p.y)*.00786,.068))
	var indices := Geometry2D.triangulate_polygon(points)
	for index in indices:
		faces.set_normal(Vector3.BACK)
		faces.add_vertex(rim[index])
	for i in rim.size():
		var a := rim[i-1]
		var b := rim[i]
		var d := Vector3.FORWARD*.068
		var normal := Vector3.BACK.cross(b-a).normalized()
		for vertex in [a,a+d,b,b,a+d,b+d]:
			sides.set_normal(normal)
			sides.add_vertex(vertex)
