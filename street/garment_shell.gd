extends RefCounted

# Coordinates and skin binds are in the MAN_3 T-pose. Surface tags are
# consumed by player_fabric.gdshader. Each grid carries a separate UV chart.
enum Part { BODY = 1, LINING, BINDING, SLEEVE, COLLAR, LAPEL, CORD, POCKET, TIE, HOOD, SHIRT_COLLAR, VEST }
const ARC := 32
# MAN_3 wrist centre in bind space, mirrored across X.
const WRIST := Vector3(.68035,1.47508,.00977)
const SHORT_END := .364
const DOWN = ["puffer","long_down","shell"]
var cursor := 0
var st := SurfaceTool.new()
var style: String
var hem: float
var loft: float
var thickness: float
var short: bool
var down: bool
var tailored: bool

func build(mesh: ArrayMesh, cut: String) -> void:
	style = "jacket" if cut=="work_vest" else cut
	down = style in DOWN
	short = style in ["tee","polo"]
	tailored = style in ["coat","suit"]
	hem = {"coat":.635,"suit":.907,"knit":.984,"tee":1.014,"polo":1.026,"shirt":1.018,
		"jacket":1.046,"hoodie":.968,"wool":1.012,"puffer":.976,"long_down":.675,"shell":.921}[style]
	loft = .022 if down else (.011 if style in ["hoodie","coat"] else 0.)
	thickness = .024 if down else (.012 if style in ["coat","hoodie","wool","knit"] else .006)
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		_body(side)
		if cut=="work_vest": _vest(side)
		_sleeve(side,cut=="work_vest")
		if tailored: _lapel(side)
		if style in ["shirt","polo","suit"]: _points(side)
		if style=="suit": _tie(side)
		if style in ["hoodie","shell"]: _draped_hood(side)
		if down or style in ["hoodie","wool","tee","jacket"]: _neck(side)
		if style=="hoodie":
			_drawstring(side)
			_pouch(side)
	st.commit(mesh)

# x=height, y=half width, z=front depth, w=front opening (radians).
func _profile(y: float) -> Vector4:
	var rows := [Vector4(.62,.225,.220,.18),Vector4(.78,.212,.211,.085),
		Vector4(.90,.205,.205,.026),Vector4(.98,.187,.187,0),Vector4(1.055,.177,.179,0),
		Vector4(1.16,.171,.185,0),Vector4(1.26,.178,.19,0),Vector4(1.38,.19,.178,.38),
		Vector4(1.46,.195,.159,.56),Vector4(1.51,.161,.121,.72),Vector4(1.547,.088,.104,.85)]
	var r: Vector4 = rows[-1]
	for i in range(1,rows.size()):
		var a: Vector4 = rows[i-1]
		var b: Vector4 = rows[i]
		if y<=b.x:
			r = a.lerp(b,inverse_lerp(a.x,b.x,y))
			break
	if style=="knit": r.w = maxf(.18,r.w)
	elif style=="suit": r.w = maxf(.02,(y-1.185)*2.26)
	elif style!="coat":
		r.w = 0. if down else .66*smoothstep(1.49,1.547,y)
	if style=="suit":
		r.y -= .007*(1-smoothstep(1.23,1.35,y))
		r.z -= .006
	elif style=="hoodie":
		# Keep the shoulder and hood joins fixed. The pouch follows this profile.
		var taper := 1.0-smoothstep(1.30,1.49,y)
		r.y -= .013*taper
		r.z -= .008*taper
	return r

func _body(side: int) -> void:
	var heights: Array[float] = [hem,hem+.008,hem+.039,hem+.047]
	if down:
		var count := 8 if style=="long_down" else 5
		for j in count:
			for f in [0.,.09,.32,.56,.82,.95]:
				heights.append(lerpf(hem+.05,1.461,(j+f)/count))
		heights.append(1.461)
	else:
		for y in [.74,.82,.90,.965,1.018,1.066,1.12,1.19,1.26,1.32,1.38,1.425,1.46]:
			if y>heights[-1]+.006: heights.append(y)
	heights.append_array([1.492,1.51,1.531,1.547])
	var shell := []
	var lining := []
	for y in heights:
		var row := _profile(y)
		var outside := []
		var inside := []
		for k in ARC+1:
			var u := float(k)/ARC
			var a := lerpf(row.w,PI,u)
			var n := Vector3(side*sin(a),0,cos(a))
			var pos := Vector3(n.x*row.y,y,.026+n.z*(row.z-.026))
			var extra := loft*(1-smoothstep(1.46,1.55,y))
			var distance := y-hem
			if down:
				var phase := (y-hem-.05)/(1.461-hem)*(8 if style=="long_down" else 5)
				if distance>=.049 and y<=1.461:
					var quilt := pow(absf(sin(PI*phase)),.62)
					extra += (.018 if style!="shell" else .008)*quilt*smoothstep(0.,.06,u)
				extra *= .66+.34*smoothstep(.0,.05,u)
			elif style in ["hoodie","jacket","wool","knit"]:
				extra += .009*smoothstep(.035,.06,distance)*(1-smoothstep(.07,.20,distance))
			if down and style!="long_down" and y<1.12:
				extra -= .009*(1.-smoothstep(hem,1.10,y))
			if y<.96:
				extra += .006*sin(22*a+side*.6)*(1-smoothstep(.64,.96,y))
			if style=="shirt": pos.y += .026*sin(a)*sin(a)*(1-smoothstep(.0,.075,distance))
			pos += n*extra
			outside.append(pos)
			inside.append(pos-n*thickness)
		shell.append(outside)
		lining.append(inside)
	_grid(shell,Part.BODY,side)
	_grid(lining,Part.LINING,side,true)
	_grid([lining[0],shell[0]],Part.BINDING,side)
	_grid([shell[-1],lining[-1]],Part.BINDING,side)
	if tailored or style=="knit":
		var placket := []
		for i in shell.size(): placket.append([lining[i][0],shell[i][0]])
		_grid(placket,Part.BINDING,side)

# Front and back meet at the side below the armhole and across the shoulder.
# Use the jacket spine weights so the tape stays aligned during a shovel stroke.
func _vest(side: int) -> void:
	for front in [true,false]:
		var rows := []
		for y in [1.002,1.014,1.046,1.09,1.12,1.19,1.26,1.29,1.32,1.36,1.38,1.425,1.46,1.492,1.51,1.531,1.547]:
			var r := _profile(y)
			var ease := .014+.011*(1.-smoothstep(1.14,1.29,y))
			var opening := .77*smoothstep(1.345,1.55,y) if front else 0.
			var armhole := .78*sqrt(smoothstep(1.29,1.435,y))
			var row := []
			for i in 21:
				var u := i/20.
				var a := lerpf(opening,PI*.5-armhole,u)
				var point := Vector3(side*sin(a)*(r.y+ease),y,.026+(1 if front else -1)*cos(a)*(r.z-.026+ease))
				var shoulder := smoothstep(1.46,1.547,y)
				var cap := Vector3(side*lerpf(.078,.157,u),1.559-.026*u,.026)
				cap.z += (.092 if front else -.092)*(1.-smoothstep(1.492,1.547,y))
				if not front:
					cap.x = side*lerpf(.078*smoothstep(1.51,1.547,y),.157,u)
					cap.z -= .023*(1.-u)*(1.-smoothstep(1.51,1.547,y))
				row.append(point.lerp(cap,shoulder))
			rows.append(row)
		_grid(rows,Part.VEST,side,not front)

func _sleeve(side: int, workwear: bool) -> void:
	var end := SHORT_END if short else WRIST.x
	var rows := []
	var bulk := .023 if down else (.01 if style in ["coat","knit","wool"] else .005)
	var rings := [Vector2(.155,.049),Vector2(.184,.069),Vector2(.218,.072),Vector2(.249,.067)]
	if down:
		for i in 4:
			for f in [.0,.12,.43,.7,.92]:
				var t: float = (i+f)/4.
				var puff := (.012 if style!="shell" else .006)*sin(f*PI)
				rings.append(Vector2(.26+.368*t,.056-.018*t+puff))
	elif not short:
		rings.append_array([Vector2(.30,.063),Vector2(.36,.057),Vector2(.407,.05),Vector2(.438,.054),
			Vector2(.458,.05),Vector2(.493,.052),Vector2(.542,.046),Vector2(.568,.047)])
	var radius := .059 if short else (.039 if down else .037)
	if tailored or style=="shirt":
		rings.pop_back()
		rings.append(Vector2(.57,.041))
		radius = .048 if style=="coat" else .044
		bulk *= .71
	if not short and not down:
		rings.append(Vector2(.604,.04 if tailored else .042))
		rings.append(Vector2(.629,.04 if tailored else .044))
	rings.append_array([Vector2(end-.038,radius+(.0 if tailored else .004)),Vector2(end-.032,radius),
		Vector2(end-.006,radius),Vector2(end,radius-.002)])
	for ring: Vector2 in rings:
		var x := ring.x
		var r := ring.y+bulk*(1-smoothstep(end-.06,end-.031,x))
		if workwear:
			# Allow room for the bent elbow around the cart handles.
			r += .009*smoothstep(.35,.407,x)*(1.-smoothstep(.458,.53,x))
		rows.append(_ring(x,r,side))
	# Roll the end of the cuff back into the sleeve.
	var inner := radius-.007
	rows.append(_ring(end,inner,side))
	rows.append(_ring(end-.024,inner,side))
	_grid(rows,Part.SLEEVE,side)

func _ring(x: float,r: float,side: int) -> Array:
	var row := []
	for i in 25:
		var a := TAU*i/24
		var rr := r*(1+.024*sin(5*a+17*x))
		var centre := Vector3(x*side,1.476,-.005)
		var follow := smoothstep(.49,WRIST.x,x)
		centre.y = lerpf(centre.y,WRIST.y,follow)
		centre.z = lerpf(centre.z,WRIST.z,follow)
		row.append(centre+Vector3(0,cos(a)*rr,sin(a)*rr))
	return row

func _neck(side: int) -> void:
	var rows := []
	var hood := style in ["hoodie","shell"]
	var high := down or style=="jacket"
	var rise := .067 if high else (.048 if hood else .023)
	for shape in [Vector2(-.014,.005),Vector2(.0,.016),Vector2(rise*.68,.018),
			Vector2(rise,.01),Vector2(rise,-.004),Vector2(.0,-.01)]:
		var row := []
		for j in 25:
			var t := j/24.
			var angle := lerpf(.14 if high or hood else 0.,PI,t)
			var radius: float = .088+shape.y+(.015 if high else 0.)
			var back := smoothstep(.14,.83,t)
			var y: float = 1.49+.036*smoothstep(.0,.49,t)+shape.x
			if hood:
				radius += .035*sin(t*PI)+.052*back
				y -= .079*back+.028*(1-smoothstep(.0,.36,t))
			row.append(Vector3(side*sin(angle)*radius,y,.031+cos(angle)*radius))
		rows.append(row)
	_grid(rows,Part.HOOD if hood else Part.COLLAR,side)

# Notched lapels fold away from the chest. The doubled outer edge is
# a separate return so the facing remains visible in profile.
func _lapel(side: int) -> void:
	var rows := []
	for pair in [Vector2(1.191 if style=="suit" else 1.266,.005),Vector2(1.33,.034),Vector2(1.40,.06),Vector2(1.444,.071),
			Vector2(1.451,.038),Vector2(1.472,.063),Vector2(1.51,.041),Vector2(1.544,.017)]:
		var r := _profile(pair.x)
		var row := []
		for u in [.0,.26,.71,1.,1.01]:
			var a: float = r.w+pair.y*u/r.y
			var z: float = .026+cos(a)*(r.z-.026)+loft+.006+.009*sin(u*PI)
			if u>1.: z -= .012
			row.append(Vector3(side*sin(a)*r.y,pair.x,z))
		rows.append(row)
	_grid(rows,Part.LAPEL,side)

func _points(side: int) -> void:
	var rows := []
	var suit := style=="suit"
	for v in [Vector4(1.436,.058,.061,.147),Vector4(1.491,.014,.083,.14),
			Vector4(1.534,.036,.082,.111),Vector4(1.545,.044,.075,.096)]:
		var z: float = v.w-(.011 if suit else 0.)
		rows.append([Vector3(side*v.y,v.x,z+.016),Vector3(side*v.z,v.x,z),Vector3(side*v.z,v.x,z-.009)])
	_grid(rows,Part.SHIRT_COLLAR if suit else Part.COLLAR,side)

func _tie(side: int) -> void:
	var rows := []
	for v in [Vector3(1.20,.009,.176),Vector3(1.29,.024,.18),Vector3(1.39,.017,.154),
			Vector3(1.465,.011,.147),Vector3(1.469,.015,.156),Vector3(1.499,.024,.15)]:
		rows.append([Vector3(0,v.x,v.z+.004),Vector3(side*v.y,v.x,v.z),Vector3(side*v.y,v.x,v.z-.009)])
	_grid(rows,Part.TIE,side)

func _draped_hood(side: int) -> void:
	# Folded hood resting between the shoulder blades.
	var rows := []
	for v in [Vector3(1.257,.022,-.098),Vector3(1.31,.091,-.145),Vector3(1.39,.143,-.174),
			Vector3(1.438,.161,-.156),Vector3(1.474,.148,-.176),Vector3(1.508,.139,-.144),
			Vector3(1.513,.119,-.092),Vector3(1.457,.103,-.057)]:
		var row := []
		for i in 17:
			var t := i/16.
			row.append(Vector3(side*t*v.y,v.x+.056*t*t*(1-smoothstep(1.33,1.5,v.x)),lerpf(v.z,-.015,t*t)))
		rows.append(row)
	_grid(rows,Part.HOOD,side,true)

func _drawstring(side: int) -> void:
	var rows := []
	for j in 12:
		var t := j/11.
		var y := lerpf(1.375+.013*side,1.51,t)
		var row := []
		for i in 9:
			var a := TAU*i/8
			row.append(Vector3(side*(.037-.016*t+.003*sin(6*t))+.0035*sin(a),y,
				_profile(y).z+.019+.0035*cos(a)))
		rows.append(row)
	_grid(rows,Part.CORD,side)

func _pouch(side: int) -> void:
	var rows := []
	for v in [Vector2(1.022,.125),Vector2(1.028,.128),Vector2(1.084,.126),Vector2(1.155,.085),Vector2(1.16,.082),Vector2(1.161,.082)]:
		var row := []
		var r := _profile(v.x)
		for i in 13:
			var x: float = .94*v.y*i/12.
			var z := .026+sqrt(1.-pow(x/r.y,2))*(r.z-.026)+(.011 if v.x<1.025 or v.x>1.16 else .026)
			row.append(Vector3(side*x,v.x,z))
		rows.append(row)
	_grid(rows,Part.POCKET,side)

func _grid(rows: Array,tag: int,side: int,reverse := false) -> void:
	var start := cursor
	var width: int = rows[0].size()
	var height := rows.size()
	var flip := (side>0)!=reverse
	for j in height:
		for i in width:
			var p: Vector3 = rows[j][i]
			var du: Vector3 = rows[j][mini(i+1,width-1)]-rows[j][maxi(i-1,0)]
			var dv: Vector3 = rows[mini(j+1,height-1)][i]-rows[maxi(j-1,0)][i]
			var n := du.cross(dv).normalized()*(1 if flip else -1)
			var u := float(i)/(width-1)
			if tag==Part.SLEEVE: _arm(p,side)
			else: _spine(p,side,u)
			st.set_normal(n)
			var distance := p.y-hem
			if tag==Part.SLEEVE: distance = (SHORT_END if short else WRIST.x)-absf(p.x)
			st.set_uv(Vector2(u,distance))
			st.set_uv2(Vector2(p.x,p.y))
			st.set_color(Color(p.z+.5,1,tag/255.))
			st.add_vertex(p)
			cursor += 1
			if i>0 and j>0:
				var b := start+j*width+i
				var a := b-width-1
				for idx in ([a,b,a+1,a,b-1,b] if flip else [a,a+1,b,a,b,b-1]): st.add_index(idx)

func _arm(p: Vector3,side: int) -> void:
	var x := absf(p.x)
	var arm := 17 if side>0 else 55
	if x>.55:
		var wrist := .34*smoothstep(.615,WRIST.x,x)
		st.set_bones(PackedInt32Array([arm+1,arm+2,0,0]))
		st.set_weights(PackedFloat32Array([1.-wrist,wrist,0.,0.]))
		return
	var shoulder := 1.-smoothstep(.145,.287,x)
	var elbow := smoothstep(.336,.49,x)
	st.set_bones(PackedInt32Array([15,arm-1,arm,arm+1]))
	st.set_weights(PackedFloat32Array([shoulder*.23,shoulder*.77,1.-shoulder-elbow,elbow]))

func _spine(p: Vector3,side: int,u: float) -> void:
	var thigh := .98*(1-smoothstep(.815,1.005,p.y))*(1-smoothstep(.8,1.0,u))
	var lower := smoothstep(.91,1.09,p.y)
	var middle := smoothstep(1.13,1.26,p.y)
	var upper := smoothstep(1.25,1.39,p.y)
	if p.y<1.12:
		st.set_bones(PackedInt32Array([1 if side>0 else 7,0,13,14]))
		st.set_weights(PackedFloat32Array([thigh,(1-thigh)*(1-lower),(1-thigh)*lower,0]))
	else:
		st.set_bones(PackedInt32Array([13,14,15,0]))
		st.set_weights(PackedFloat32Array([1-middle,middle*(1-upper),middle*upper,0]))
