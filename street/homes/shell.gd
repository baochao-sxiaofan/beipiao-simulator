extends "furnishings.gd"
## Perimeter in plan order, each vertex describes the edge beginning there.
## The same polygon defines the floor, cut walls, circulation and camera fit.
var footprint := PackedVector2Array()
var bounds: Rect2
var labels: Dictionary = {}

func envelope(edges:Array,floor_key:String,wall:String) -> void:
	for edge:Array in edges:
		var point := Vector2(edge[0],edge[1])
		bounds = Rect2(point,Vector2.ZERO) if footprint.is_empty() else bounds.expand(point)
		footprint.append(point)
	deck(footprint,0.,floor_key,"Foundation")
	for i in footprint.size():
		var a := footprint[i]
		var b := footprint[(i+1)%footprint.size()]
		var direction := (b-a).normalized()
		var outer := Vector2(direction.y,-direction.x)
		var style:String = edges[i][2]
		var span_m := a.distance_to(b)
		var center := (a+b)*.5
		var base := center+outer*.076
		var yaw := -direction.angle()
		piece(base.x,-.184,base.y,span_m+.142,.365,.156,"graphite",.009,yaw)
		piece(base.x,-.069,base.y,span_m+.147,.047,.169,"teak" if mode>1 else "stone",0,yaw)
		if style=="door":
			entry = center-outer*.552
			var mat := center-outer*.34
			piece(mat.x,.017,mat.y,1.016,.025,.592,"kilim",0,yaw)
			piece(base.x,.006,base.y,span_m,.036,.168,"teak",0,yaw)
			for jamb:Vector2 in [a,b]:
				piece(jamb.x,.359,jamb.y,.129,.732,.149,"walnut",.01,yaw)
			continue
		if style=="rail":
			railing(a,b,.90)
			continue
		if style=="glass":
			picture_window(a,b)
			continue
		var h:float = {"back":2.39 if mode==0 else 2.85,"side":1.27,"low":.54,"cut":.389,"sill":.79}[style]
		piece(base.x,h/2,base.y,span_m+.135,h,.158,wall,0,yaw)
		if style!="back":
			piece(base.x,h+.014,base.y,span_m+.14,.033,.178,"walnut" if mode>=2 else "stone",0,yaw)
		elif mode>=2:
			piece(center.x,h-.068,center.y,span_m,.128,.121,"paper",0,yaw)
		if mode>=2:
			piece(center.x,.062,center.y,span_m,.124,.058,"teak",0,yaw)

func deck(points:PackedVector2Array,y:float,mat:String,tag:String) -> void:
	var indices := Geometry2D.triangulate_polygon(points)
	assert(indices.size()>=3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in indices:
		var pt := points[i]
		st.set_normal(Vector3.UP)
		st.set_uv(pt)
		st.add_vertex(Vector3(pt.x,y,pt.y))
	mesh_batch(st.commit(),tag,Vector3.ZERO,mat)

func railing(a:Vector2,b:Vector2,h:float) -> void:
	var count := maxi(1,ceili(a.distance_to(b)/.212))
	for j in count:
		var p := a.lerp(b,float(j)/count)
		post(p.x,p.y,0,h,.044 if j%5==0 else .021,"graphite")
	var start := Vector3(a.x,0,a.y)
	var end := Vector3(b.x,0,b.y)
	for height:float in [.118,h-.109,h]:
		bar(start+Vector3.UP*height,end+Vector3.UP*height,.057 if height==h else .025,"teak" if height==h else "graphite")

func picture_window(a:Vector2,b:Vector2) -> void:
	var mid := (a+b)/2
	var yaw := -(b-a).angle()
	var length := a.distance_to(b)
	var sill := .619 if mode==2 else .268
	piece(mid.x,sill*.5,mid.y,length+.04,sill,.151,"plaster",0,yaw)
	piece(mid.x,sill,mid.y,length+.049,.061,.238,"ash",0,yaw)
	piece(mid.x,(2.58+sill)/2,mid.y,length,2.58-sill,.029,"sky",0,yaw)
	piece(mid.x,2.704,mid.y,length+.049,.292,.152,"plaster",0,yaw)
	for y in [sill+.058,2.116,2.559]:
		piece(mid.x,y,mid.y,length+.041,.052,.088,"graphite",0,yaw)
	var divisions := ceili(length/1.15)
	for j in divisions+1:
		var at := a.lerp(b,float(j)/divisions)
		piece(at.x,1.426,at.y,.052,2.35,.086,"graphite",0,yaw)
	if absf(a.y-b.y)<.02 and windows.size()<4:
		windows.append(Vector4(mid.x,length,sill,2.58))
		window_depths[windows.size()-1] = mid.y

func on_floor(pos:Vector2,radius:float) -> bool:
	if not Geometry2D.is_point_in_polygon(pos,footprint): return false
	for i in footprint.size():
		var p := Geometry2D.get_closest_point_to_segment(pos,footprint[i-1],footprint[i])
		if p.distance_squared_to(pos)<radius*radius: return false
	return true

func screen_slats(a:Vector2,b:Vector2,h:float) -> void:
	var dir := (b-a).normalized()
	var count := ceili(a.distance_to(b)/.116)
	for j in count:
		var p := a.lerp(b,(j+.5)/count)
		piece(p.x,h/2,p.y,.052,h,.091,"teak",.005,-dir.angle())
		occupy(p.x,p.y,.091,.091)
	bar(Vector3(a.x,h,a.y),Vector3(b.x,h,b.y),.092,"walnut")

func balcony(x:float,z:float,w:float,depth:float) -> void:
	piece(x+w/2,.013,z+depth/2,w,.026,depth,"slats" if mode>3 else "sage")
	piece(x+w/2,.046,z,w,.046,.112,"steel")
	for i in [0.,.24,.76,1.]:
		post(x+i*w,z,.052,.939,.041,"graphite")
	for t in [0.,.76]:
		piece(x+w*(.12+t),.525,z,.24*w,.913,.047,"glazing")
		for side in [0.,.24]:
			post(x+w*(side+t),z,.06,.94,.052,"steel")
		piece(x+w*(.12+t),.987,z,.24*w,.041,.071,"graphite")
		occupy(x+w*(.12+t),z,.24*w,.076)
	flowers(x+.34,z+depth*.51,.026,1.11)
	flowers(x+w-.36,z+depth*.49,.026,1.49)
	flowers(x+w-.752,z+depth*.66,.026,.78)
