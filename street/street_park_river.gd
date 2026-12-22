@tool
extends "res://street/street_park_recreation.gd"

# Between the two stone bridges the park owns the bank edges and the water collision.
func _north_garden() -> void:
	begin_section(self,"XinghuaWaterfront")
	var x0 := Layout.WEST_ROAD_EAST+2.6
	var x1 := Layout.WEST_BRIDGE_X.x
	var rn := Layout.RIVER_NORTH_EDGE
	var rs := Layout.RIVER_SOUTH_EDGE
	var wb := Layout.WEST_PARK_BRIDGE_X
	var eb := Layout.PARK_EAST_BRIDGE
	var deck := Layout.PARK_DECK
	var water := PlaneMesh.new()
	water.size = Vector2(x1-x0,rs-rn)
	primitive(water,Vector3((x0+x1)*.5,-.94,(rn+rs)*.5),"Brook")
	for run: Vector2 in [Vector2(x0,wb.x),Vector2(wb.y,deck.position.x),
			Vector2(deck.position.x,deck.end.x),Vector2(deck.end.x,eb.x),Vector2(eb.y,x1)]:
		var at_deck := run.x==deck.position.x
		var top := deck.end.y if at_deck else rn
		solid(run.x,run.y,top,rs)
		_river_rail(Vector2(run.x,top),Vector2(run.y,top))
		_river_rail(Vector2(run.x,rs),Vector2(run.y,rs))
		# Gravel shelves planted in irregular groups, below the flood wall.
		for side: float in [-1.,1.]:
			for i in floori((run.y-run.x-.96)/.45):
				var x := run.x+.62+.45*i
				var width := .49+.28*cos(x*.71+side*1.45)+.18*sin(x*2.6)
				if width<.21 or (at_deck and side>0):
					continue
				var p := Vector3(x,-.989,(rn if side>0 else rs)+side*(width*.57+.12))
				_oval(p,Vector3(.86,.52+width*.49,width*1.55),wd.pebble_a if i%3 else wd.boulder,Vector3(0,x*.17,.15))
				if width>.53:
					_plant_clump(p+Vector3.UP*.23,width*1.43,i%3)
				if i%4==0:
					for j in 6:
						var stem := p+Vector3(.076*j-.19,.17,.22*side)
						var tip := stem+Vector3(.092*sin(j),.63+.23*cos(x+j),side*.095)
						tube(stem,tip,.027,garden.reed)
						tube(tip,tip+Vector3.UP*.138,.046,garden.beam)
	for x: float in [deck.position.x,deck.end.x]:
		_river_rail(Vector2(x,rn),Vector2(x,deck.end.y))
	_river_bridge()
	finish_section()
	begin_section(self,"LookoutPergola")
	camera_covers[section] = AABB(Vector3(deck.position.x,2.21,12.1),Vector3(deck.size.x,1.6,3.86))
	_waterfront_pergola()
	finish_section()
	begin_section(self,"ShangmaoPromenade")
	_running_track()
	_park_fitness_zone(Vector3(Layout.PARK_FIT.get_center().x,.17,Layout.PARK_FIT.get_center().y))
	for x: float in [-88.12,-66.56,-52.63,-42.77]:
		build_slatted_bench(Vector3(x,.15,13.45),0.,paint.wood,paint.iron)
	for x: float in [-86.74,-75.67,-67.58,-51.28,-41.52]:
		var p := Vector3(x,.15,15.47)
		tube(p,p+Vector3.UP*3.58,.082,garden.wire)
		_cyl(p+Vector3.UP*3.52,.228,.148,.34,garden.light)
		_cyl(p+Vector3.UP*3.76,.04,.337,.152,garden.wire)
		_add_night_lamp(p+Vector3.UP*3.16,Color("#ffdcaa"),2.,8.25)
		solid(x-.105,x+.105,15.37,15.57)
	for bed: Rect2 in [Rect2(-74.83,12.67,2.51,2.64),Rect2(-46.75,12.39,1.86,3.02),
			Rect2(-89.1,9.32,16.33,.58),Rect2(-67.5,9.32,14.,.58),Rect2(-43.48,9.32,1.71,.58)]:
		planted_strip(bed,.202,.60,true)
		solid(bed.position.x,bed.end.x,bed.position.y,bed.end.y)
	finish_section()


func _plant_clump(p: Vector3, size: float, style: int) -> void:
	if not materials.has("RoadsideFoliage"):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://street/roadside_plants.gdshader")
		materials["RoadsideFoliage"] = mat
	mesh_batch(RoadsidePlants.clump(style),"Thicket%d"%style,p,"RoadsideFoliage",
		Basis(Vector3.UP,p.x*.84+p.z).scaled_local(Vector3.ONE*size))


func _river_rail(a: Vector2,b: Vector2) -> void:
	var start := Vector3(a.x,.15,a.y)
	var end := Vector3(b.x,.15,b.y)
	var n := ceili(a.distance_to(b)/1.65)
	solid(minf(a.x,b.x)-.07,maxf(a.x,b.x)+.07,minf(a.y,b.y)-.07,maxf(a.y,b.y)+.07)
	for i in n+1:
		var p := start.lerp(end,float(i)/n)
		block(p+Vector3.UP*.518,Vector3(.098,1.09,.098),garden.wire)
		block(p+Vector3.UP*.081,Vector3(.173,.167,.173),wd.park_stone)
		block(p+Vector3.UP*1.069,Vector3(.15,.066,.15),garden.bronze)
	for h: float in [.17,.86,1.026]:
		bar(start+Vector3.UP*h,end+Vector3.UP*h,.078 if h>1. else .048,garden.cedar if h>1. else garden.wire)
	for i in n*10:
		if i%10==0: continue
		var foot := start.lerp(end,float(i)/(n*10))
		bar(foot+Vector3.UP*.17,foot+Vector3.UP*.86,.022,garden.wire)


func _river_deck_y(z: float) -> float:
	var t := inverse_lerp(Layout.RIVER_NORTH_EDGE,Layout.RIVER_SOUTH_EDGE,z)
	return .15+.29*sin(t*PI)


func _river_bridge() -> void:
	var ends := Layout.PARK_EAST_BRIDGE
	var x := (ends.x+ends.y)*.5
	var rn := Layout.RIVER_NORTH_EDGE
	var rs := Layout.RIVER_SOUTH_EDGE
	for i in 50:
		var z := rn+(i+.5)*.14
		var tilt := -atan((_river_deck_y(z+.07)-_river_deck_y(z-.07))/.14)
		var basis := Basis(Vector3.RIGHT,tilt)
		var p := Vector3(x,_river_deck_y(z),z)
		block(p-basis.y*.056,Vector3(2.91,.112,.137),garden.cedar if i%4 else paint.wood,basis)
	for sx: float in [ends.x,ends.y]:
		solid(sx-.08,sx+.08,rn,rs)
		for i in 7:
			var z := rn+i*(rs-rn)/6.
			var p := Vector3(sx,_river_deck_y(z),z)
			block(p+Vector3.UP*.42,Vector3(.14,1.49,.14),garden.wire)
			block(p+Vector3.UP*1.12,Vector3(.192,.073,.192),garden.bronze)
			if i%2==0:
				block(p+Vector3.UP*1.27,Vector3(.156,.22,.156),garden.light)
				block(p+Vector3.UP*1.4,Vector3(.204,.053,.204),garden.wire)
			if i==6: continue
			var next_z := z+(rs-rn)/6.
			var q := Vector3(sx,_river_deck_y(next_z),next_z)
			bar(p-Vector3.UP*.228,q-Vector3.UP*.228,.27,garden.wire)
			for h: float in [.167,.91,1.063]:
				bar(p+Vector3.UP*h,q+Vector3.UP*h,.086 if h>1 else .049,garden.cedar)
			for j in range(1,8):
				var mid := p.lerp(q,j*.125)
				bar(mid+Vector3.UP*.167,mid+Vector3.UP*.91,.038,garden.wire)
		for z: float in [rn+.68,rs-.68]:
			block(Vector3(sx,-.62,z),Vector3(.34,1.27,.44),wd.park_stone)
	_add_night_lamp(Vector3(x,2.31,(rn+rs)*.5),Color("#ffd597"),1.5,5.75)


func _waterfront_pergola() -> void:
	var d := Layout.PARK_DECK
	var x := d.get_center().x
	var z := d.get_center().y
	block(Vector3(x,.04,z),Vector3(d.size.x,.193,d.size.y),garden.beam)
	for i in 60:
		block(Vector3(d.position.x+(i+.5)*.175,.16,z),Vector3(.169,.05,d.size.y),garden.cedar if i%5 else paint.wood)
	for i in 5:
		var sx := x+(i-2)*2.32
		for sz: float in [12.72,15.36]:
			if i==2:
				continue
			var foot := Vector3(sx,.18,sz)
			block(foot+Vector3.UP*1.28,Vector3(.163,2.56,.163),garden.beam)
			block(foot+Vector3.UP*.17,Vector3(.263,.34,.263),paint.base)
			for sign_x: float in [-1.,1.]:
				bar(foot+Vector3.UP*1.98,foot+Vector3(sign_x*.53,2.51,0),.11,garden.cedar)
			solid(sx-.13,sx+.13,sz-.13,sz+.13)
		block(Vector3(sx,-.476,17.35),Vector3(.216,1.29,.216),garden.beam)
		block(Vector3(sx,2.86,14.),Vector3(.145,.213,3.54),garden.cedar)
		if i in [0,3]:
			build_slatted_bench(Vector3(sx+1.16,.185,12.95),0.,paint.wood,paint.iron)
		if i<4:
			block(Vector3(sx+1.16,2.581,12.72),Vector3(.89,.063,.094),garden.light)
			_add_night_lamp(Vector3(sx+1.16,2.4,13.62),Color("#ffe1b1"),1.08,6.87)
	for sz: float in [12.72,15.36]:
		block(Vector3(x,2.709,sz),Vector3(10.54,.212,.181),garden.beam)
	for i in 32:
		var sx := x-5.115+i*.33
		block(Vector3(sx,3.014,14.),Vector3(.095,.144,3.74),garden.cedar)
		if i%9<6:
			_plant_clump(Vector3(sx,2.934,12.47+.31*sin(i)),1.,i%3)
			_plant_clump(Vector3(sx,2.951,15.57+.11*cos(i)),1.01,i%3)
	for sx: float in [x-2.32,x+2.32]:
		block(Vector3(sx,2.562,15.36),Vector3(1.06,.08,.129),garden.light)
		_add_night_lamp(Vector3(sx,2.43,15.71),Color("#ffdb9b"),.83,5.72)
	var sign_at := Vector3(x,2.581,15.51)
	block(sign_at,Vector3(1.74,.44,.097),garden.wire)
	text_front("望 江 廊",sign_at+Vector3.BACK*.052,.286,Color("#e6c68e"),0.,Brush)
	# Orange life ring, white tape and bracket on the waterside railing.
	var buoy := Vector3(x+3.74,.96,d.end.y+.098)
	for i in 24:
		var a := TAU*i/24.
		var b := TAU*(i+1)/24.
		tube(buoy+Vector3(sin(a),cos(a),0)*.277,buoy+Vector3(sin(b),cos(b),0)*.277,
			.117,garden.chalk if i%6<2 else garden.coral)


func _running_track() -> void:
	var p := Layout.RIVERSIDE_PARK
	var z := Layout.PARK_RUN_Z
	span(p.position.x,p.end.x,.146,.164,z-.83,z+.83,garden.terra)
	for sign_z: float in [-1.,1.]:
		block(Vector3(p.get_center().x,.167,z+.74*sign_z),Vector3(p.size.x,.007,.042),garden.chalk)
		for i in 6:
			var arrow := Vector3(-86.+8.*i,.168,z+sign_z*.309)
			for side: float in [-1.,1.]:
				bar(arrow,arrow+Vector3(-.27*sign_z,0,side*.137),.033,garden.chalk)
	for i in 47:
		block(Vector3(-88.+i,.166,z),Vector3(.44,.005,.032),garden.sand)
	for x: float in [-89.2,-40.5]:
		for i in 3:
			block(Vector3(x+(.08+.11*i)*signf(-65.-x),.17,z),Vector3(.054,.009,1.43),garden.chalk)


func _meadow() -> void:
	var r := Layout.PARK_LAWN
	var c := r.get_center()
	var lawn := ink("ParkMeadow",Color("#788753"),3,.54)
	block(Vector3(c.x,.161,c.y),Vector3(r.size.x,.038,r.size.y),lawn)
	for i in 16:
		var x := r.position.x+.28+i*.722
		var z := c.y+.69*sin(.64*(x+81.))
		rounded_block(Vector3(x,.185,z),Vector3(.654,.045,.98),.022,wd.park_stone if i%3 else wd.curb,
			Basis(Vector3.UP,-.365*cos(.64*(x+81.))))
	for i in 41:
		var x := r.position.x+.18+i*.27
		for side: float in [-1.,1.]:
			var z := c.y+side*(1.72+.17*sin(x*1.45))
			_plant_clump(Vector3(x,.179,z),.82+.22*cos(x*2.94),i%4)
	for i in 320:
		var x := random.randf_range(r.position.x,r.end.x)
		var z := c.y+random.randf_range(-1.73,1.73)
		if absf(z-c.y-.69*sin(.64*(x+81.)))<.61:
			continue
		var root := Vector3(x,.18,z)
		for j in 5:
			var angle := i*3.12+j*1.26
			var tip := root+Vector3(cos(angle)*.048,random.randf_range(.05,.164),sin(angle)*.048)
			bar(root,tip,.013,garden.reed if j%2 else wd.hedge)
		if i%7==1:
			_oval(root+Vector3.UP*.11,Vector3(.058,.04,.058),wd.flower_gold)
	for x: float in [-85.52,-78.99]:
		build_slatted_bench(Vector3(x,.18,38.28),PI,paint.wood,paint.iron)
