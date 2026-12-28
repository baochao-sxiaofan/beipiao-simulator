extends Control

const Progress = preload("player_progress.gd")

signal settled(skilled: bool, rounds: int, minutes: int)
var face := preload("res://scripts/typeface.gd").at_weight(620)
const INK := Color("#20282b")
const WHITE := Color("#f4eedc")
const GOLD := Color("#ffca57")
const BRICK := Color("#bf6144")
const MINT := Color("#9ddbc6")
const Yard = preload("site_yard.gd")
var yard: Yard
var action_pressed := false
const PIECES := [
	[Vector2i.ZERO,Vector2i.RIGHT],
	[Vector2i.ZERO,Vector2i.DOWN],
	[Vector2i.ZERO,Vector2i.DOWN,Vector2i(1,1)],
	[Vector2i.ZERO,Vector2i.RIGHT,Vector2i(2,0)]]
# Each blueprint is the union of legal placements, with no overlapping cells.
const PLANS := [
	[[2,0,0],[0,1,0],[1,2,1]],
	[[3,0,2],[1,1,0],[1,2,0]],
	[[2,0,1],[2,2,1],[0,1,0]],
	[[3,0,0],[0,0,1],[3,0,2],[1,3,1]],
	[[1,0,1],[2,1,0],[3,1,2]]]
const ORIGIN := Vector2(130,158)
const CELL := 81
var skilled := false
var duration := 60.0
var remaining := 60.0
var rounds := 0
var selected := -1
var pieces := []
var occupied := {}
var goal := {}
var running := false
var hint := ""
var offset := Vector2.ZERO
var zoom := 1.0

func start(trade: bool, seconds := 60.0) -> void:
	duration = seconds
	remaining = seconds
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	skilled = trade
	running = true
	if skilled: blueprint()
	queue_redraw()

func blueprint() -> void:
	goal.clear()
	occupied.clear()
	pieces.clear()
	for entry in PLANS[rounds%PLANS.size()]:
		pieces.append(entry[0])
		for step in PIECES[entry[0]]:
			goal[Vector2i(entry[1],entry[2])+step] = true
	pieces.shuffle()
	selected = 0
	hint = "选砖后点图纸落砖，按左上角对齐"

func fits(cell: Vector2i) -> bool:
	for step in PIECES[pieces[selected]]:
		if not goal.has(cell+step) or occupied.has(cell+step): return false
	return true

func place(cell: Vector2i) -> void:
	if selected<0 or not running: return
	var shape: Array = PIECES[pieces[selected]]
	if not fits(cell):
		hint = "超出轮廓或与已有的砖重叠，请换个位置"
		return
	for step in shape:
		occupied[cell+step] = selected
	pieces[selected] = -1
	selected = -1
	for i in pieces.size():
		if pieces[i]>=0:
			selected = i
			break
	hint = "继续砌砖，卡住可重摆本题"
	if occupied.size()==goal.size():
		complete_round()
		if running: blueprint()

func complete_round() -> void:
	rounds += 1 if skilled else Yard.LOAD
	if rounds>=10: finish()

func finish() -> void:
	if not running: return
	running = false
	hide()
	# Leaving before the quota skips the remaining play time, not the shift cost.
	var seconds := duration-remaining if rounds>=10 else duration
	settled.emit(skilled,rounds,clampi(ceili(seconds*4),1,240))
	queue_free()

func _process(delta: float) -> void:
	if not running: return
	var direction := Vector2.ZERO
	if not skilled:
		direction = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
		direction += Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
			int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
		yard.overview = move_toward(yard.overview,1. if Input.is_physical_key_pressed(KEY_TAB) else 0.,delta*2.)
	remaining = maxf(0,remaining-delta)
	if remaining<=0:
		finish()
		return
	if not skilled:
		if yard.step(delta,direction.limit_length(),Input.is_action_pressed("sprint"),action_pressed or Input.is_action_pressed("street_interact")):
			complete_round()
		action_pressed = false
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not running or not (event is InputEventKey and event.pressed): return
	get_viewport().set_input_as_handled()
	if event.echo: return
	if event.keycode==KEY_ESCAPE or event.physical_keycode==KEY_ESCAPE: finish()
	elif not skilled and event.is_action_pressed("street_interact"): action_pressed = true
	elif skilled:
		if event.keycode==KEY_R: blueprint()
		elif event.keycode>=KEY_1 and event.keycode<=KEY_3:
			var i: int = event.keycode-KEY_1
			if pieces[i]>=0: selected = i

func _gui_input(event: InputEvent) -> void:
	if not running or not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
	var at: Vector2 = (event.position-offset)/zoom
	if not skilled:
		if Rect2(size.x-132,24,108,44).has_point(event.position): finish()
		return
	if Rect2(687,464,120,48).has_point(at):
		finish()
	elif Rect2(529,378,247,48).has_point(at):
		blueprint()
	elif Rect2(529,146,247,222).has_point(at):
		var i := floori((at.y-146)/74)
		if pieces[i]>=0: selected = i
	elif Rect2(ORIGIN,Vector2(4,3)*CELL).has_point(at):
		place(Vector2i((at-ORIGIN)/CELL))

func caption(value: String,x: float,y: float,px := 18,tint := WHITE) -> void:
	draw_string(face,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func brick(at: Vector2,side: float,tint: Color) -> void:
	draw_rect(Rect2(at,Vector2.ONE*side),tint.darkened(.32))
	draw_rect(Rect2(at,Vector2(side,side*.88)),tint)
	draw_line(at,at+Vector2(side,0),tint.lightened(.35),2)

func _draw() -> void:
	if not skilled:
		_draw_site()
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101414dd"))
	zoom = minf(size.x/880,size.y/570)
	offset = (size-Vector2(840,540)*zoom)*.5
	draw_set_transform(offset,0,Vector2.ONE*zoom)
	draw_rect(Rect2(0,0,840,540),INK)
	draw_rect(Rect2(0,0,840,5),GOLD)
	caption("技能工   /   看图砌砖",34,53,26)
	caption("%02d / 10  组     ¥%d" % [rounds,Progress.site_pay(true,rounds)],418,51,22,MINT)
	caption("%02d 秒"%ceili(remaining),717,53,25,GOLD)
	draw_rect(Rect2(34,76,772,6),Color("#485255"))
	draw_rect(Rect2(34,76,772*remaining/duration,6),GOLD)
	draw_rect(Rect2(34,104,772,341),Color("#324246"))
	caption("施工图    %02d" % (rounds+1),66,139,17,MINT)
	for cell in goal:
		var at := ORIGIN+Vector2(cell)*CELL
		draw_rect(Rect2(at,Vector2.ONE*(CELL-3)),Color("#638087"))
		draw_rect(Rect2(at,Vector2.ONE*(CELL-3)),MINT,false,2)
		if occupied.has(cell): brick(at+Vector2.ONE*2,CELL-7,[BRICK,Color("#d49154"),Color("#ae7362")][occupied[cell]])
	var hover := Vector2i((((get_local_mouse_position()-offset)/zoom-ORIGIN)/CELL).floor())
	if selected>=0 and goal.has(hover):
		var outline := GOLD if fits(hover) else Color("#ff7759")
		for step in PIECES[pieces[selected]]:
			var rect := Rect2(ORIGIN+Vector2(hover+step)*CELL,Vector2.ONE*(CELL-3))
			draw_rect(rect,Color(outline,.3))
			draw_rect(rect,outline,false,4)
	caption("备料区   /   1 · 2 · 3 选砖",530,134,17,MINT)
	for i in pieces.size():
		var y := 146+i*74
		draw_rect(Rect2(529,y,247,67),GOLD if i==selected else INK)
		caption(str(i+1),550,y+40,18,INK if i==selected else WHITE)
		if pieces[i]<0: caption("已砌好",610,y+40,17,MINT)
		else:
			for step in PIECES[pieces[i]]:
				brick(Vector2(620,y+10)+Vector2(step)*24,22,BRICK)
	draw_rect(Rect2(529,378,247,48),INK)
	caption("重摆本题   R",592,410)
	caption(hint,34,496,18)
	draw_rect(Rect2(687,464,120,48),GOLD)
	caption("收工  Esc",705,496,18,INK)

func _draw_site() -> void:
	var projected := yard.marker()
	var marker := projected.clamp(Vector2(94,145),size-Vector2(94,164))
	var metres := yard.at.distance_to(yard.target_point())
	var near := yard.near_stop()
	var glow := GOLD if near else MINT
	var dark := Color("#182122ee")
	var center := size.x*.5
	if metres>1.:
		var delta := yard.target_point()-yard.at
		var arrow := delta.normalized()
		var tip := marker+arrow*26
		draw_line(marker-arrow*12,tip,glow,5,true)
		for side in [-1,1]:
			draw_line(tip,tip-arrow.rotated(.62*side)*16.,glow,5,true)
	draw_set_transform(marker,0,Vector2(1,.61))
	draw_circle(Vector2.ZERO,40,Color(glow,.12))
	draw_arc(Vector2.ZERO,39,0,TAU,48,glow,3,true)
	if yard.work>=0:
		draw_arc(Vector2.ZERO,46,-PI/2,TAU*yard.work-PI/2,48,GOLD,6,true)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	draw_rect(Rect2(24,24,338,76),dark)
	caption("客运站工地   /   搬砖小工",40,51,18)
	caption("%02d / 10 组      ¥%d" % [rounds,Progress.site_pay(false,rounds)],40,84,22,MINT)
	caption("%04.1f 秒"%remaining,249,84,21,GOLD)
	draw_rect(Rect2(24,99,338*remaining/duration,4),GOLD)
	draw_rect(Rect2(size.x-132,24,108,44),dark)
	caption("收工  Esc",size.x-118,53,17)
	var anchor := marker+Vector2(-89,32)
	anchor.y = minf(size.y-126,anchor.y)
	draw_rect(Rect2(anchor,Vector2(178,36)),dark)
	var action := "作业中" if yard.work>=0 else ("E" if near else "前往")
	var distance := "" if near else "  %.1fm"%metres
	caption(action+" "+yard.LABELS[yard.stage]+distance,anchor.x+10,anchor.y+25,16,glow)
	if yard.last_delivery>0:
		caption("交付 2 组  +¥20",center-77,132-42*(.74-yard.last_delivery),23,GOLD)
	draw_rect(Rect2(center-302,size.y-82,604,61),dark)
	var hint_text := ["在料槽边和水泥","把水泥铲进手推车","向右推车到料斗卸浆","向下推空车到砖垛装砖","向左推砖到砌墙点","向上推空车回搅拌机"][yard.stage] as String
	caption("%02d   %s"%[yard.stage+1,hint_text],center-284,size.y-44,18,GOLD)
	caption("WASD 移动  Shift 加速  E 操作  Tab 全景",center-8,size.y-44,16)
