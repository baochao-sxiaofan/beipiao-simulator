extends "chalk_board.gd"

const Listings = preload("recruitment.gd")
const GREEN := Color("#19b36b")
var outline := StyleBoxFlat.new()
var fill := StyleBoxFlat.new()
var loss := StyleBoxFlat.new()
const PULSE_SECONDS := 1.6
var elapsed := 0.0
var vitals: Vector3
var booth := -1
var selected := 0
var close_button: Button
var tabs: Array[Button] = []

func _ready() -> void:
	name = "RecruitmentPanel"
	setup_board()
	outline.draw_center = false
	outline.border_color = WHITE
	outline.set_border_width_all(2)
	outline.set_corner_radius_all(12)
	fill.bg_color = WHITE
	fill.set_corner_radius_all(6)
	loss.bg_color = GREEN
	loss.corner_radius_top_right = 6
	loss.corner_radius_bottom_right = 6
	set_process(false)
	hidden.connect(set_process.bind(false))
	close_button = _button("离开 Esc",Vector2(628,42),Vector2(122,40),closed.emit,22)
	for i in 2:
		var tab := _button("",Vector2(55+i*359,112),Vector2(336,53),select.bind(i))
		tab.toggle_mode = true
		tabs.append(tab)

func open(index: int, current: Vector3) -> void:
	vitals = current
	booth = index
	var jobs: Array = Listings.BOOTHS[index].jobs
	for i in tabs.size():
		tabs[i].visible = jobs.size() > 1
		if tabs[i].visible:
			tabs[i].text = jobs[i].title
	show()
	select(0)
	(tabs[0] if jobs.size()>1 else close_button).grab_focus()

func _process(delta: float) -> void:
	elapsed = fmod(elapsed + delta,PULSE_SECONDS)
	loss.bg_color = GREEN.lerp(WHITE,0.5 - 0.5*cos(TAU*elapsed/PULSE_SECONDS))
	queue_redraw()

func select(index: int) -> void:
	elapsed = 0.
	loss.bg_color = GREEN
	set_process(true)
	selected = index
	for i in tabs.size():
		tabs[i].set_pressed_no_signal(i==index)
		tabs[i].queue_redraw()
	queue_redraw()

func _draw() -> void:
	if booth < 0: return
	var listing: Dictionary = Listings.BOOTHS[booth]
	var job: Dictionary = listing.jobs[selected]
	_text(Listings.store_name(booth),54,80,40,GOLD)
	_text("%s   /   B%02d 展位"%[listing.street,booth+1],310,76,24)
	if listing.jobs.size()==1:
		_text("招聘岗位",56,149,24)
		_text(job.title,190,151,32,GOLD)
		_stroke(self,Vector2(55,170),Vector2(750,170),Color(WHITE,.5),1.)
	_text("日薪",56,224,28)
	_draw_yuan(Vector2(137,191))
	_text(str(job.pay),177,229,48,GOLD)
	_text("招 %d 人"%job.count,622,222,27)
	for y in [244,301,426]:
		_stroke(self,Vector2(55,y),Vector2(750,y),Color(WHITE,.5),1.)
	_text("工作时间",56,281,21)
	_text("%02d:00 — %02d:00"%[job.start,job.end],154,282,24,GOLD)
	_text("食宿",364,281,21)
	_text(job.benefits,423,282,24,GOLD)
	_text("结算",577,281,21)
	_text("按日结算",637,282,24,GOLD)
	var costs := Listings.shift_costs(job)
	for i in 3:
		var y := 325.0 + i*39
		var icon := Icons.icon(["健康","饥饿值","整洁"][i])
		draw_texture_rect(icon,Rect2(55,y-17,34,34),false)
		_cost_bar(y,vitals[i],costs[i])
	_text("岗位要求",56,467,24,GOLD)
	_text(job.requirement,193,467,24)

# Empty space is already missing. Only the projected loss changes colour.
func _cost_bar(y: float, current: float, cost: float) -> void:
	const LEFT := 116.0
	const WIDTH := 626.0
	var level := clampf(current,0.,100.)
	var remaining := maxf(0.,level-cost)
	var end_x := LEFT + WIDTH*level/100.
	var split := LEFT + WIDTH*remaining/100.
	draw_style_box(outline,Rect2(LEFT-6,y-12,WIDTH+12,24))
	for i in range(1,20):
		var x := LEFT + WIDTH*i/20.
		draw_line(Vector2(x,y-11),Vector2(x,y-(7 if i%2==0 else 9)),WHITE,1.2,true)
	if level <= 0.: return
	draw_style_box(fill,Rect2(LEFT,y-6,end_x-LEFT,12))
	if end_x > split:
		var left_radius := clampi(roundi(6.-(split-LEFT)),0,6)
		loss.corner_radius_top_left = left_radius
		loss.corner_radius_bottom_left = left_radius
		draw_style_box(loss,Rect2(split,y-6,end_x-split,12))

# Keep the two crossbars and the first digit distinct at small UI scales.
func _draw_yuan(at: Vector2) -> void:
	var fork := at + Vector2(14,17)
	draw_polyline(PackedVector2Array([at, fork, at+Vector2(28,0)]),GOLD,4,true)
	draw_line(fork,at+Vector2(14,38),GOLD,4,true)
	for y in [19,28]:
		draw_line(at+Vector2(2,y),at+Vector2(26,y),GOLD,3.5,true)
