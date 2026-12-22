@tool
extends "res://street/street_village.gd"


func _rental_floor(plan: Rect2, y: float, h: float, wall: String, seed_id: int, glazed: bool) -> void:
	var mid := plan.get_center().x
	var w := plan.size.x
	var front := plan.end.y
	var rear := plan.position.y
	span(plan.position.x,plan.end.x,y,y+h,rear,front,wall)
	block(Vector3(mid,y+.035,plan.get_center().y),Vector3(w+.12,.115,plan.size.y+.14),palette.patched)
	var bays := maxi(2,roundi(w/2.22))
	var bay := (w-.46)/bays
	for face: float in [-1.,1.]:
		if face>0. and glazed: continue
		var z := front if face>0. else rear
		for i in bays:
			var x := mid+(i-(bays-1)*.5)*bay
			var code := seed_id*5 + i*3 + int(face+1)
			var width := minf(1.55,bay*(.62 if code%3==0 else .72))
			var height := h*.49
			var at := Vector3(x,y+h*.576,z+.048*face)
			_window(at,Vector2(width,height),face,false)
			if code%7 in [0,1,4]:
				var curtain: String = palette.home_glow if code%7!=1 else palette.home_cool
				for side: float in [-1.,1.]:
					block(at+Vector3(side*width*.25,.0,face*.081),Vector3(width*.5-.046,height-.047,.012),curtain)
					block(at+Vector3(side*width*.25,height*.23,face*.096),Vector3(width*.5,.028,.021),palette.steel)
			if code%4==1:
				_burglar_bars(at+Vector3(0,0,face*.20),width+.04,height+.09)
				for side: float in [-1.,1.]:
					for dy: float in [-.5,.5]:
						var base := at+Vector3(side*width*.49,dy*height,0)
						bar(base,base+Vector3.BACK*face*.21,.024,palette.steel)
			if code%5==0:
				block(at+Vector3(0,height*.5+.13,.13*face),Vector3(width+.20,.042,.48),palette.iron,Basis(Vector3.RIGHT,face*.15))
	if not glazed and seed_id%4 in [0,2]:
		_balcony(Vector3(mid,y,front),w*.68,seed_id)


func _balcony(at: Vector3, w: float, seed_id: int) -> void:
	block(at+Vector3(0,.04,.365),Vector3(w,.132,.78),palette.mortar)
	var rail: String = palette.iron if seed_id%3 else palette.maroon
	for y: float in [.24,1.04]:
		block(at+Vector3(0,y,.713),Vector3(w,.044,.041),rail)
		for side: float in [-1.,1.]:
			block(at+Vector3(side*(w*.5-.02),y,.36),Vector3(.042,.044,.735),rail)
	var bars := ceili(w/.145)
	for i in bars+1:
		block(at+Vector3((float(i)/bars-.5)*(w-.04),.56,.713),Vector3(.023,.95,.024),rail)
	for edge: float in [-1.,1.]:
		for j in 4:
			block(at+Vector3(edge*(w*.5-.02),.56,.14*(j+1)),Vector3(.022,.95,.022),rail)
	if seed_id%3!=0:
		_lane_clothes(at+Vector3(-w*.46,.1,.56),at+Vector3(w*.46,.1,.56),1.68,seed_id)
	else:
		model_batch("flowerbox",at+Vector3(.24,.11,.39),Basis.from_scale(Vector3(.86,.82,.74)),32.,false)


# Back buildings follow the lot boundaries. Leave a staggered route around the chess court.
func _infill(parent: Node3D) -> void:
	for i in Layout.VILLAGE_INFILL.size():
		var lot: Rect2 = Layout.VILLAGE_INFILL[i][0]
		var levels: int = Layout.VILLAGE_INFILL[i][1]
		var wall: String = [palette.lime,palette.old_red,palette.mortar,palette.sky_plaster][i%4]
		begin_section(parent,"RentalCourt%02d"%i)
		var width := lot.size.x
		var dep := lot.size.y
		section.position=Vector3(lot.get_center().x,0,lot.end.y)
		var plot := Rect2(-width*.5,-dep,width,dep)
		var y := 2.78
		span(-width*.5,width*.5,.06,y,-dep,0.,wall)
		block(Vector3(0,.332,-dep*.5),Vector3(width+.062,.53,dep+.078),palette.patched)
		_home_door(Vector3(-width*.26,1.19,.065),1.,i+52)
		_window(Vector3(width*.22,1.56,.063),Vector2(1.39,1.11),1.,false)
		_burglar_bars(Vector3(width*.22,1.56,.213),1.42,1.14)
		for level in range(1,levels):
			_rental_floor(plot,y,2.67,wall,i*7+level,false)
			y+=2.67
		_flat_roof(plot,y)
		if i%2==0:
			_solar_water_heater(Vector3(.7,y+.084,-dep*.5),.18)
		else:
			_rooftop_tank(Vector3(-.83,y+.46,-dep*.65),.88)
		_irregular_building_pipes(-width*.5,width*.5,0.,1.,2.78,y,i+51,true)
		if i%3!=1:
			var lamp:=Vector3(-width*.26,2.46,.17)
			block(lamp,Vector3(.31,.086,.156),palette.sodium_lamp)
			_add_night_lamp(lamp+Vector3(0,-.22,.38),Color("#ffb266"),1.05,3.8)
		camera_covers[section]=AABB(Vector3(lot.position.x-.08,.06,lot.position.y-.19),Vector3(width+.16,y+.97,dep+1.))
		obstruction.append(lot)
		finish_section()
