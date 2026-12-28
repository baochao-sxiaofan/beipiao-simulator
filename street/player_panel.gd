extends RefCounted

const Progress = preload("player_progress.gd")
var d
var p: Progress
var level: int

func draw(dialog, tab: int) -> void:
	d = dialog
	p = d.progress
	level = p.stage(d)
	match tab:
		5: overview()
		6: education()
		7: training()
		8: living()

func text(value: String, bright := false) -> void:
	d._add_bag_text(value,16,d.ACCENT if bright else d.MUTED)

func action(value: String, callback: Callable, enabled := true) -> void:
	var button: Button = d._button(value,func():
		callback.call()
		if d.bag.visible: d._rebuild_bag_contents()
	)
	button.disabled = not enabled
	button.custom_minimum_size.y = 42
	d.bag_body.add_child(button)

const Icons = preload("player_icons.gd")

func stat_row(data: Array, short_term: bool) -> void:
	var row: HBoxContainer = d._bag_card()
	for entry in data:
		var group := HBoxContainer.new()
		group.add_theme_constant_override("separation",10)
		group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(group)
		var stage := Icons.tier(entry[1]) if short_term else 0
		var color: Color = [d.INK,d.ACCENT,Color("#ff8767")][stage] if short_term else d.ACCENT
		var image := TextureRect.new()
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = Vector2(60,68)
		image.texture = Icons.icon(entry[0],stage,"#"+color.to_html(false))
		group.add_child(image)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		group.add_child(info)
		info.add_child(d._label("饱食度" if entry[0]=="饥饿值" else entry[0],15,d.MUTED))
		var value: Label = d._label(str(entry[1]),20,color,true)
		value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		value.tooltip_text = str(entry[1])
		info.add_child(value)
		if short_term:
			var bar := ProgressBar.new()
			bar.value = entry[1]
			bar.custom_minimum_size.y = 5
			bar.show_percentage = false
			bar.add_theme_stylebox_override("background",d._frame(d.BORDER,d.BORDER,Vector2.ZERO))
			bar.add_theme_stylebox_override("fill",d._frame(color,color,Vector2.ZERO))
			info.add_child(bar)

func overview() -> void:
	text("状态",true)
	stat_row([["饥饿值",floori(d.current_hunger_display)],["情绪",floori(p.mood)],["健康",floori(p.health)],["整洁",p.cleanliness(d)]],true)
	text("长期属性",true)
	stat_row([["体力","%.1f" % p.strength],["学历",p.DEGREES[p.degree]],["工作经验",p.experience()],["专业能力",p.abilities.front() if p.abilities.size()==1 else "%d 项" % p.abilities.size()]],false)
	if p.abilities.size()>1: text("专业能力    "+"、".join(p.abilities))
	var skills := PackedStringArray()
	for course in d.phone.COURSES:
		if d.get(course.field)>0: skills.append("%s %d 级" % [course.name,d.get(course.field)])
	text("已学技能    "+("尚未学习" if skills.is_empty() else "、".join(skills)))
	text("工地    搬砖小工 %d 班    ·    %s" % [p.labor_shifts,"已解锁技能工（木工 / 瓦工）" if p.labor_shifts>=6 else "再做 %d 班解锁技能工"%(6-p.labor_shifts)])
	var jobs := PackedStringArray()
	for job in d.phone.jobs():
		if d.phone.qualified(job): jobs.append(job.title)
	if d.chen_truck_job: jobs.append("长途卡车")
	if d.yang_startup_started: jobs.append("软件工作室")
	text("已解锁工作    "+"、".join(jobs),true)
	action("打开手机找工作",d._open_jobs)
	if p.report: text(p.report)

func education() -> void:
	if p.degree == p.FEES.size():
		text("已获博士学历。可通过人物剧情继续拓展专业能力。",true)
		action("查看校招岗位",d._open_jobs)
		return
	text("%s  →  %s      学习进度 %d%%      学费 ¥%d" % [p.DEGREES[p.degree],p.DEGREES[p.degree+1],p.study,p.FEES[p.degree]],true)
	text("选择本次升学专业，开始学习后锁定。通过考试可获得专业能力和校招岗位，直接胜任对应兼职。")
	var row: HBoxContainer = d._bag_card()
	for i in p.MAJORS.size():
		var btn: Button = d._button(p.MAJORS[i],select_major.bind(i))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = p.study>0 and i!=p.major
		if p.major==i: btn.add_theme_color_override("font_color",d.ACCENT)
		row.add_child(btn)
	action("去图书馆学习    90 分钟    +%d%%" % p.gain(d,24),p.learn.bind(d,true),p.major>=0 and p.study<100)
	action("打开手机学习",d._study_on_phone)
	action("参加考试并入学    3 小时    ¥%d" % p.FEES[p.degree],p.graduate.bind(d),p.study==100 and d.cash>=p.FEES[p.degree])
	if p.degree: action("查看校招岗位",d._open_jobs)

func select_major(index: int) -> void:
	if p.study==0:
		p.major = index
		d._rebuild_bag_contents()

func training() -> void:
	text("体力 %.1f    ·    当前耐力上限 %d    ·    锻炼效率 %d%%" % [p.strength,roundi(d.current_max_stamina_display),60+level*20],true)
	text("每次消耗 12 点饱食，健康 +3，情绪 +4。饱食不足 15 时请先吃东西。")
	action("户外锻炼    60 分钟    免费    体力 +%d" % p.gain(d,2),p.train.bind(d,false),d.current_hunger_display>=15)
	action("力健健身房    90 分钟    ¥40    体力 +%d" % p.gain(d,5),p.train.bind(d,true),d.cash>=40 and d.current_hunger_display>=15)
	text("打包、分拣、后厨和配送也能提升体力。工作经验随工时、完成班次和报酬累积。")

func living() -> void:
	text("饱食每天 −60，空腹每天健康 −20。健康低于 80 须住院一天。")
	text("饱食和整洁各自影响情绪，低于 60 每天 −10，高于 80 每天 +10。体力活整洁 −30，回家睡觉洗净。")
	text("%s    ·    近三日收入 ¥%d    ·    净资产 ¥%d    ·    网贷 ¥%d" % [p.STAGES[level],p.income(d.day),p.assets(d),p.debt],true)
	text("收入、资产和学历提高心态。当前学习与锻炼效率为 %d%%。" % (60+20*level))
	text("住房    %d / %d ㎡       出行    %s / %s" % [p.area(d),p.RENT[level],p.VEHICLES[p.vehicle],p.VEHICLES[level]])
	if p.CLOTHES[level]:
		text("穿着    %s    ·    至少 ¥%d，每 %d 天换洗。缺少合身干净的衣服将自动购买，差额借网贷。" % ["达标" if p.clean(d,level) else "未达标",p.CLOTHES[level],p.CLEAN_DAYS[level]],true)
	else: text("穿着    暂无要求")
	text("过夜时住房、出行未达标分别扣 12、10 点情绪。可在手机租房。")
	if p.vehicle<4:
		var i := p.vehicle+1
		action("购置%s    ¥%d" % [p.VEHICLES[i],p.PRICES[i]],buy_car.bind(i),d.cash>=p.PRICES[i])
	if p.debt: action("偿还网贷    ¥%d" % mini(d.cash,p.debt),repay,d.cash>0)
	if p.report: text(p.report)

func buy_car(i: int) -> void:
	p.buy_vehicle(d,i)

func repay() -> void:
	var amount := mini(d.cash,p.debt)
	d.cash -= amount
	p.debt -= amount
	d._show_balance()
