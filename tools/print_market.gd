extends SceneTree
# Run with godot --path . --script tools/print_market.gd after editing the shop copy.
const Prints = preload("res://street/market_prints.gd")
const Type = preload("res://scripts/typeface.gd")
const CELL := Vector2i(1536,224)
var page := Node2D.new()
var bold := Type.at_weight(950)
var regular := Type.at_weight(750)
var brush := preload("res://assets/MaShanZheng-Regular.ttf")

func _initialize() -> void:
	call_deferred("bake")

func bake() -> void:
	var viewport := SubViewport.new()
	viewport.size = CELL * Vector2i(2,Prints.rows())
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(page)
	page.draw.connect(typeset)
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var target := "res://street/textures/signs/market_prints.png"
	var err := viewport.get_texture().get_image().save_png(target)
	print("Print atlas ",target," ",error_string(err))
	quit(err)

func line(value: String, pos: Vector2, width: float, size: int, font: Font, color: Color, outline := 0) -> void:
	var step := width/value.length()
	for i in value.length():
		var offset := pos+Vector2(step*(i+.5)-width*.5,-.5*font.get_height(size)+font.get_ascent(size))
		var point := offset-Vector2(font.get_string_size(value[i],0,-1,size).x*.5,0)
		if outline:
			page.draw_string_outline(font,point,value[i],0,-1,size,outline,Color("f4e2ad"))
		page.draw_string(font,point,value[i],0,-1,size,color)

func oval(center: Vector2, radius: Vector2, tint: Color, tilt := 0.) -> void:
	var points := PackedVector2Array()
	for i in 36:
		points.append(center+(Vector2.from_angle(i*TAU/36.)*radius).rotated(tilt))
	page.draw_colored_polygon(points,tint)

func produce(veg: bool) -> void:
	for i in 10:
		var a := -.94+i*.22
		var v := Vector2(sin(a),-cos(a))
		var stem := Vector2(178,174)
		oval(stem+v*(75-i%3*12),Vector2(26,67),Color(["376335","728939","4c7d32"][i%3]),a)
		page.draw_line(stem,stem+v*113,Color("a6af53"),2.)
	for k in 3:
		var p := Vector2(94+k*81,134+sin(k*2.2)*13)
		var c := Color(["d75b20","b32818","dd8523"][k])
		oval(p,Vector2(47,40),c.darkened(.29))
		oval(p-Vector2(3,4),Vector2(43,35),c)
		oval(p-Vector2(22,17),Vector2(11,5),c.lightened(.45),-.46)
		for j in 5 if veg else 2:
			var angle := j*2.54
			oval(p+Vector2(0,-35)+Vector2.from_angle(angle)*12,Vector2(19,5),Color("365a25"),angle)

func typeset() -> void:
	for i in Prints.ART.size():
		var spec: Array = Prints.ART[i]
		var bg := Color(spec[1])
		var ink := Color(spec[2])
		page.draw_set_transform(Vector2(CELL*Vector2i(i%2,i/2)))
		page.draw_rect(Rect2(Vector2.ZERO,CELL),bg)
		if i < 4:
			if i==1:
				for k in 3:
					var path := PackedVector2Array()
					for x in range(0,1536,4):
						path.append(Vector2(x,181+k*10+10*sin(x*.029+k*.42)))
					page.draw_polyline(path,Color("74a7a9"),4.)
				oval(Vector2(153,108),Vector2(94,45),ink,-.21)
				page.draw_colored_polygon(PackedVector2Array([Vector2(211,96),Vector2(300,32),Vector2(274,90),Vector2(301,133)]),ink)
				oval(Vector2(91,110),Vector2(8,8),bg)
				page.draw_arc(Vector2(74,116),53,-.84,.95,28,bg,5.)
				oval(Vector2(161,121),Vector2(34,8),bg,.27)
			else:
				produce(i==0)
				for y in [17,196]:
					page.draw_rect(Rect2(0,y,1536,10),Color("476233") if i==0 else ink)
			line(spec[0],Vector2(742,108),825,164,bold if i in [0,3] else brush,ink,6 if i==0 else 0)
			page.draw_rect(Rect2(1181,51,4,118),ink)
			for j in range(3,spec.size()):
				line(spec[j],Vector2(1341,108+(j-3.5)*68 if spec.size()==5 else 108),243,55,regular,ink)
		else:
			var sub := spec.size()>3
			var center := 610 if sub else 768
			var width := mini(1070 if sub else 1340,spec[0].length()*221)
			line(spec[0],Vector2(center,107),width,160,brush if i in [10,11,13,18,20] else bold,ink)
			for y in [21,201]:
				page.draw_rect(Rect2(32,y,1472,4),ink)
			if sub:
				page.draw_rect(Rect2(1175,50,4,124),ink)
				for j in range(3,spec.size()):
					line(spec[j],Vector2(1340,108+(j-3.5)*68 if spec.size()==5 else 108),257,48 if i==23 else 57,regular,ink)
	# Last cell holds three municipal stencils and four layers of torn pole notices.
	page.draw_set_transform(Vector2(CELL.x,(Prints.rows()-1)*CELL.y))
	page.draw_rect(Rect2(0,0,1536,224),Color.BLACK)
	for k in 3:
		var x := 112.+224.*k
		var c := Color.WHITE
		var p := Vector2(x,77)
		page.draw_rect(Rect2(x-60,18,120,120),c,false,4.)
		if k==0:
			page.draw_rect(Rect2(x-24,66,48,45),c)
			page.draw_rect(Rect2(x-32,56,64,7),c)
			page.draw_rect(Rect2(x-11,48,22,8),c)
			for dx in [-13,0,13]:
				page.draw_rect(Rect2(x+dx-2,72,4,31),Color.BLACK)
		elif k==1:
			for side in [-1,1]:
				oval(p+Vector2(side*14,8),Vector2(21,26),c,side*.41)
			oval(p+Vector2(11,-26),Vector2(16,7),c,-.6)
			page.draw_line(p+Vector2(0,-14),p+Vector2(-6,-31),c,5.)
		else:
			for j in 3:
				var d := Vector2.from_angle(j*TAU/3.)
				var a := p+d.rotated(-PI*.5)*41.
				var b := p+d.rotated(TAU/3.-PI*.5)*41.
				page.draw_line(a,a.lerp(b,.67),c,12.)
				page.draw_colored_polygon(PackedVector2Array([a.lerp(b,.62)+d.rotated(.52)*15,a.lerp(b,.62)-d.rotated(.52)*15,b]),c)
		line(["其他垃圾","厨余垃圾","可回收物"][k],Vector2(x,166),180,39,bold,c)
		line(["OTHER WASTE","FOOD WASTE","RECYCLABLES"][k],Vector2(x,201),144,14,bold,c)
	for k in 4:
		var x := 784.+k*208
		var ink := Color("832e22") if k%2==0 else Color("243444")
		page.draw_rect(Rect2(x-99,0,198,224),Color(["e0bd69","ddd6b8","d49188","a2b6b3"][k]))
		page.draw_rect(Rect2(x-92,13,184,198),ink,false,3.)
		line(["通下水道","单间出租","家电维修","高价回收"][k],Vector2(x,54),166,40,bold,ink)
		line(["专业疏通","水电齐全","上门服务","旧家电"][k],Vector2(x,107),151,30,regular,ink)
		page.draw_line(Vector2(x-81,134),Vector2(x+81,134),ink,3.)
		line(["管道清洗","拎包入住","空调移机","家具电器"][k],Vector2(x,168),157,30,bold,ink)
