@tool
extends RefCounted

# One rooted clump fits an 80 × 60 cm patch. Reuse the mesh at different
# rotations so that the leaf scale stays similar even on long planting strips.
static var variants := {}

static func clump(variant: int) -> ArrayMesh:
	if variants.has(variant):
		return variants[variant]
	var rng := RandomNumberGenerator.new()
	rng.seed = 36517+variant*107
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var twig := Color("54462e")
	var leaf := Color(["586639","475c3c","687341","7d703e"][variant])
	var tip := Color(["a5a951","859047","a39e51","b47a38"][variant])
	for i in 68:
		var angle := i*2.39996
		var outward := Vector3(cos(angle),0,sin(angle))
		var reach := sqrt(rng.randf())*.34
		var base := outward*reach*.48
		var crown := outward*reach
		crown.z *= .73
		crown.y = .53-reach*reach*1.85+rng.randf_range(-.062,.035)
		var side := outward.cross(Vector3.UP)
		st.set_color(twig)
		_triangle(st,base-side*.006,base+side*.006,crown)
		for j in 10:
			var t := rng.randf_range(.39,1.)
			var start := base.lerp(crown,t)
			var a := angle+j*2.58
			var blade := Vector3(cos(a),rng.randf_range(-.42,.74),sin(a))*rng.randf_range(.061,.117)
			var normal := Vector3(-sin(a),rng.randf_range(-.56,.56),cos(a))*rng.randf_range(.023,.045)
			var mid := start+blade*.56
			var shade := leaf.lerp(tip,smoothstep(.32,.55,start.y)*rng.randf_range(.03,.81))
			st.set_color(shade.darkened(clampf(.55-start.y+rng.randf_range(-.16,.19),.02,.59)))
			var fold := mid+Vector3.UP*.012
			for edge in [mid-normal,mid+normal]:
				_triangle(st,start,edge,fold)
				_triangle(st,fold,edge,start+blade)
	# Clumps of mondo grass around the soil line and scattered fallen leaves.
	for i in 16:
		var point := Vector3(rng.randf_range(-.36,.36),0,.23*(-1. if i%2 else 1.))
		for j in 10:
			var across := Vector3(cos(j*2.4),0,sin(j*2.4))
			var w := across.cross(Vector3.UP)*.009
			var bend := point+across*.044+Vector3.UP*rng.randf_range(.061,.15)
			st.set_color(leaf.lightened(rng.randf_range(.0,.17)) if j%6 else Color("9c844b"))
			_triangle(st,point-w,point+w,bend-w)
			_triangle(st,bend-w,point+w,bend+w)
			_triangle(st,bend-w,bend+w,bend+across*.067+Vector3.UP*rng.randf_range(-.03,.065))
		st.set_color(Color("9e723e"))
		_triangle(st,point+Vector3(0,.011,0),point+Vector3(-.04,.007,.012),point+Vector3(.025,.007,.038))
	st.index()
	st.generate_normals()
	var result := st.commit()
	variants[variant] = result
	return result

static func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
