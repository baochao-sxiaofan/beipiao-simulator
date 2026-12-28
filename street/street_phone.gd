extends "res://street/phone/device.gd"
const People = preload("res://street/street_interactions.gd")
const Store = preload("res://street/phone/store.gd")
const Rental = preload("res://street/phone/rental.gd")
enum Section { CHATS, JOBS, STUDY, RENT, CONTACTS, NEW }
const MAX_MESSAGES := 48
const MAX_LEVEL := 3
const JOBS := [
	{"physical":true,"title":"外卖打包","place":"老街水饺","minutes":90,"pay":48,"cost":12,"skill":-1,"level":0},
	{"physical":true,"title":"快递分拣","place":"菜鸟驿站","minutes":120,"pay":72,"cost":19,"skill":-1,"level":0},
	{"physical":true,"title":"后厨帮工","place":"安徽牛肉板面","minutes":120,"pay":102,"cost":16,"skill":0,"level":1},
	{"physical":true,"title":"同城配送","place":"兴华物流","minutes":150,"pay":148,"cost":18,"skill":1,"level":2},
	{"title":"维护点单系统","place":"照野咖啡","minutes":120,"pay":185,"cost":10,"skill":2,"level":3},
]
const COURSES := [
	{"name":"厨艺","field":"cooking_level","minutes":45,"fee":15,"lessons":[
		["面团醒发","想让揉好的面团更容易擀开，下一步怎么做？","盖好静置片刻","不停加干面粉"],
		["切配","怎样让一盘土豆丝熟得更均匀？","切成相近的粗细","粗细混在一起切"],
		["备餐","高峰期要连做十份盖饭，先做什么？","分份备好配菜","接一单洗一次菜"]]},
	{"name":"驾驶","field":"driving_level","minutes":60,"fee":25,"lessons":[
		["看路线","从兴华小区去建设北路，走哪个出口更近？","北门","商贸街南门"],
		["估算里程","往返两趟，单程 8 公里，总里程是多少？","32 公里","16 公里"],
		["配送排班","路程 40 分钟，另需装货 15 分钟，几点开始才能在 10 点到达？","09:05","09:20"]]},
	{"name":"软件开发","field":"software_dev_level","minutes":75,"fee":35,"lessons":[
		["变量","点单系统里，哪个值适合用整数记录？","饮料杯数","顾客姓名"],
		["条件","库存为 0 时应当怎么处理新订单？","提示售罄","继续扣减库存"],
		["测试","折扣满 30 元生效，哪组金额更适合测边界？","29、30、31 元","50、60、70 元"]]},
]
const PERSONAL := {
	"MixueClerk":["我刚封好最后一杯柠檬水，终于能喘口气了。","我在写点单小程序。等你软件开发到 3 级，来店里找我聊聊。","晚上收工我还得赶课程作业。你今天怎么样？"],
	"NoodleOwner":["今天的卤子熬了仨钟头。饿了来，给你多浇一勺。","后厨正缺人。厨艺学完第一课，就能在手机上接班了。","这两天风大，来吃面记得把汤也喝了。"],
	"ClothingClerk":["刚挂好一排新衬衫，还是你上次试的颜色好看。","以前在省城做销售，最累的就是站一天还得挤地铁。","你那件衣服洗过没？记得翻面晾。"],
	"VillageStreetWomanSalon":["我在巷口坐会儿，煎饼摊刚出锅，闻着可香了。","北边的零工广场早上人多，想找活得早点去。","我刚从菜场回来，今天的西红柿特别便宜。"],
	"VillageStreetWomanInn":["今天东巷挺热闹，楼下又有人下棋。","你先看看招工栏的分拣班，按次结钱。","最近那家小吃店生意不错，你去过吗？"],
}
const CHAT_BG := Color("#ededf0")
const RIDER_CREAM := Color("#ffedc6")
const RIDER_INK := Color("#412508")
const Delivery = preload("delivery.gd")
var delivery := Delivery.new()
var store := Store.new()
var rental := Rental.new()
var tab := Section.CHATS
var contacts_origin := Section.CHATS
var friends := {}
var drafts := {}
var recent: Array[String] = []
var current := ""
var last_stamp := ""
var editor: LineEdit
var bubbles: Array[HBoxContainer] = []
var people_rows := {}
var no_matches: Label


func _ready() -> void:
	super()
	store.ui = self
	rental.ui = self
	app_requested.connect(open_app)
	add_requested.connect(show_tab.bind(Section.NEW))
	leaving_page.connect(_leave_page)
	scroll.get_v_scroll_bar().changed.connect(_follow_chat)


func go_home() -> void:
	super()
	rider_tile.visible = delivery.unlocked
	var invites := available_contacts().size()
	we_badge.visible = invites>0
	we_badge.text = str(invites)


func open_app(index: App) -> void:
	match index:
		App.WE: show_tab(Section.CHATS)
		App.CITY: show_tab(Section.JOBS)
		App.RIDER:
			if delivery.unlocked: rider_orders()
		App.PIN,App.TAO: store.open(index)
		_: go_home()


func _leave_page() -> void:
	if not current.is_empty():
		drafts[current] = editor.text
		current = ""
		editor = null
		bubbles.clear()
	people_rows.clear()
	store.pending = {}
	rental.pending = -1
	rental.purchase = -1


func show_tab(index: Section) -> void:
	if index==Section.NEW:
		contacts_origin = Section.CONTACTS if tab==Section.CONTACTS else Section.CHATS
	tab = index
	match index:
		Section.CHATS,Section.CONTACTS,Section.NEW:
			_we(index)
		Section.JOBS,Section.RENT,Section.STUDY:
			page(App.CITY,"85同城")
			var body := card(list,Color.TRANSPARENT,14,8,0,11)
			match index:
				Section.JOBS: _jobs(body)
				Section.RENT: rental.listings(body,show_tab.bind(Section.RENT))
				Section.STUDY: _study(body)
			navigation([
				["job","找工作",show_tab.bind(Section.JOBS)],
				["home","租房子",show_tab.bind(Section.RENT)],
				["study","随身课堂",show_tab.bind(Section.STUDY)]],
				[Section.JOBS,Section.RENT,Section.STUDY].find(index))


func available_contacts() -> Array[String]:
	var keys: Array[String] = []
	for key: String in People.PEOPLE:
		if state.can_add_friend(key) and not friends.has(key):
			keys.append(key)
	return keys


func _we(index: Section) -> void:
	var new := index==Section.NEW
	var chats := index==Section.CHATS
	page(App.WE,"新的朋友" if new else "We信" if chats else "通讯录",
		show_tab.bind(contacts_origin) if new else Callable(),CHAT_BG,true)
	var available := available_contacts()
	var keys: Array = available if new else recent if chats else friends.keys()
	if keys.size()>0:
		var search := field(card(toolbar,CHAT_BG,13,9,0),"搜索昵称或地点")
		search.clear_button_enabled = true
		search.add_theme_color_override("clear_button_color",MUTED)
		search.text_changed.connect(_search_contacts)
	if not new:
		navigation([["chat","消息",show_tab.bind(Section.CHATS)],
			["people","通讯录",show_tab.bind(Section.CONTACTS)]],0 if chats else 1)
		if not chats or not available.is_empty():
			var invite := row(card(list,WHITE,16,12,0),14)
			var emblem := card(invite,Color("#ff9240"),10,10,10)
			glyph(emblem,"people",WHITE,25)
			label(invite,"新的朋友",17,INK,true).size_flags_horizontal = SIZE_EXPAND_FILL
			if not available.is_empty():
				label(invite,"%d 位待添加" % available.size(),14,BLUE)
			glyph(invite,"next",MUTED,18)
			tap_area(invite.get_parent().get_parent(),show_tab.bind(Section.NEW))
	if keys.is_empty():
		var empty := card(list,Color.TRANSPARENT,48,94,0,11)
		var logo := picture(empty,LOGOS[App.WE],77,77)
		logo.size_flags_horizontal = SIZE_SHRINK_CENTER
		label(empty,"暂时没有新朋友" if new else "还没有消息" if chats else "还没有好友",20,INK,true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var hint := "和街坊聊两句，或在剧情中相识后，就能在「新的朋友」里添加对方。"
		if not new and not available.is_empty():
			hint = "已经有认识的街坊了，去「新的朋友」添加他们吧。"
		paragraph(empty,hint).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if chats:
			action(empty,"添加朋友",show_tab.bind(Section.NEW))
		return
	var rows := column(list,1)
	for key: String in keys:
		var profile: Dictionary = People.PEOPLE[key]
		var body := card(rows,WHITE,15,12,0)
		var group := row(body,12)
		_avatar(group,key,51)
		var info := column(group,3)
		var head := row(info)
		fit(label(head,profile.name,17,INK,true))
		var preview: String = profile.place
		if chats:
			var last: Dictionary = friends[key].back()
			preview = last.text if drafts.get(key,"").is_empty() else "[草稿] "+drafts[key]
			label(head,last.stamp,12,MUTED)
		fit(label(info,preview,14,MUTED))
		if new:
			button(group,"添加",_open_contact.bind(key),BLUE,WHITE,15,8).size_flags_vertical = SIZE_SHRINK_CENTER
		else:
			tap_area(body.get_parent(),show_chat.bind(key))
		people_rows[key] = body.get_parent()
	no_matches = label(list,"没有匹配的联系人",15,MUTED)
	no_matches.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	no_matches.hide()


func _search_contacts(value: String) -> void:
	var needle := value.strip_edges().to_lower()
	var any := false
	for key in people_rows:
		var profile: Dictionary = People.PEOPLE[key]
		var match_found: bool = needle.is_empty() or needle in (profile.name+profile.place).to_lower()
		people_rows[key].visible = match_found
		any = any or match_found
	no_matches.visible = not any
	scroll.scroll_vertical = 0


func _avatar(parent: Control, key: String, side: int) -> void:
	if key.is_empty() or not People.PEOPLE[key].has("portrait"):
		var colors := ["#465ba9","#935f76","#285f85","#bd632e","#7262af"]
		var tint := Color(colors[key.hash()%colors.size()]) if key else Color("#232f4a")
		var badge := label(parent,People.PEOPLE[key].name.left(1) if key else "我",18,WHITE,true)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.custom_minimum_size = Vector2(side,side)
		badge.size_flags_vertical = SIZE_SHRINK_BEGIN
		badge.add_theme_stylebox_override("normal",box(tint,9))
	else:
		var pic := picture(parent,People.PEOPLE[key].portrait,side,side)
		pic.size_flags_vertical = SIZE_SHRINK_BEGIN


func add_friend(key: String) -> bool:
	if not state.can_add_friend(key):
		return false
	if not friends.has(key):
		friends[key] = []
		if key=="ClothingClerk":
			state.shen_wechat = true
			state._add_note("沈清河在省城做了两年销售，回老家后在金燕服饰上班。")
		state._add_note("第%d天  添加了%s为好友" % [state.day,People.PEOPLE[key].name])
		var place: String = People.PEOPLE[key].place
		var greeting := "我是%s，路过%s时记得来打个招呼。" % [People.PEOPLE[key].name,place]
		match key:
			"RealtyAgent": greeting = "我是安居房产的小赵。看中哪套房子，随时给我发消息。"
			"RiverOrchard": greeting = "刚才忘了跟你说，下回晚上到商贸街夜市来，尝尝我家新摘的梨。"
			"DumplingOwner": greeting = "忙完啦。下回来老街吃水饺，提前跟我说一声，给你留个位。"
		_record(key,false,"加上啦！"+PERSONAL[key][0] if PERSONAL.has(key) else greeting)
	return true


func _open_contact(key: String) -> void:
	if add_friend(key):
		tab = Section.CHATS
		show_chat(key)


func _record(key: String, mine: bool, value: String) -> void:
	var history: Array = friends[key]
	history.append({"mine":mine,"text":value,"stamp":"第%d天  %s" % [state.day,state.time_text()]})
	if history.size() > MAX_MESSAGES:
		history.pop_front()
	recent.erase(key)
	recent.push_front(key)


func show_chat(key: String) -> void:
	if not friends.has(key):
		return
	var returning := Section.CONTACTS if tab==Section.CONTACTS else Section.CHATS
	page(App.WE,People.PEOPLE[key].name,show_tab.bind(returning),CHAT_BG,true)
	current = key
	var composer := card(footer,Color("#f6f6f8"),12,9,0,9)
	var topics := row(composer,6)
	var ask := "有房源吗？" if key=="RealtyAgent" else "有工作吗？"
	for topic: String in ["忙什么呢？",ask,"你在哪儿？"]:
		button(topics,topic,send_text.bind(topic),WHITE,INK,14,16,9,6).size_flags_horizontal = SIZE_EXPAND_FILL
	var entry := row(composer)
	editor = field(entry,"发消息")
	editor.text = drafts.get(key,"")
	editor.text_submitted.connect(send_text)
	button(entry,"发送",func(): send_text(editor.text),BLUE,WHITE)
	last_stamp = ""
	for item in friends[key]:
		_bubble(item)
	_follow_chat()


func _follow_chat() -> void:
	if not current.is_empty():
		scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func _bubble(entry: Dictionary) -> void:
	if entry.stamp != last_stamp:
		last_stamp = entry.stamp
		label(list,last_stamp,13,MUTED).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var line := row(list,10)
	bubbles.append(line)
	var pad := Control.new()
	pad.custom_minimum_size.x = 4
	line.add_child(pad)
	if entry.mine:
		line.add_spacer(false)
	else:
		_avatar(line,current,40)
	var tint := Color("#ccdeff") if entry.mine else WHITE
	var bubble := card(line,tint,13,10,10)
	var tail := Control.new()
	tail.mouse_filter = MOUSE_FILTER_IGNORE
	var panel := bubble.get_parent() as Control
	panel.add_child(tail)
	tail.draw.connect(_bubble_tail.bind(tail,panel,entry.mine,tint))
	var text := paragraph(bubble,entry.text,INK,17)
	text.custom_minimum_size.x = clampf(text.get_theme_font("font").get_string_size(entry.text,
		HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+2,25,264)
	if entry.mine:
		_avatar(line,"",40)
		line.add_child(pad.duplicate())
	else:
		line.add_spacer(false)


func _bubble_tail(tail: Control, panel: Control, mine: bool, tint: Color) -> void:
	var x := panel.size.x-14 if mine else -12.0
	var end := x+7 if mine else x-7
	tail.draw_colored_polygon(PackedVector2Array([Vector2(x,4),Vector2(end,10),Vector2(x,16)]),tint)


func send_text(value: String) -> void:
	if state.progress.hygiene<60:
		message = "整洁不足，回住处洗漱后再聊天。"
		show_tab(Section.CHATS)
		return
	var text := value.strip_edges().left(120)
	if current.is_empty() or text.is_empty():
		return
	_record(current,true,text)
	var reply := _reply(current,text)
	_record(current,false,reply)
	editor.clear()
	_bubble(friends[current][-2])
	_bubble(friends[current][-1])
	# A timestamp precedes the first message in each minute. Reuse the rest
	# of the transcript when the bounded history drops its oldest message.
	while bubbles.size() > MAX_MESSAGES:
		var old: HBoxContainer = bubbles.pop_front()
		var index := old.get_index()
		list.remove_child(old)
		old.queue_free()
		if list.get_child(index) is Label:
			var stamp := list.get_child(index-1)
			list.remove_child(stamp)
			stamp.queue_free()
	_follow_chat()
	editor.grab_focus()


func _reply(key: String, text: String) -> String:
	var profile: Dictionary = People.PEOPLE[key]
	if "房租" in text or "房源" in text or "租房" in text:
		if key=="RealtyAgent":
			if rental.active():
				return "你那套%s租到第%d天。要续约的话，去85同城的租房页就行。" % [rental.ROOMS[rental.unit].name,rental.end_day]
			return "东巷半地下室日租50元、月租600元，独卫单间日租100元、月租1500元，兴华两室1100元。想进屋看看就上85同城，我把房源都挂上去了。"
		return "你去85同城看看吧，东巷租个单间还挺便宜的。"
	if "早安" in text or "早上好" in text:
		return "早啊！我今天还在%s，路过就来打个招呼。" % profile.place
	if "晚安" in text:
		return "晚安，明天见。"
	if "几点" in text or "在哪" in text or "地址" in text or "位置" in text or "怎么走" in text:
		return "我在%s。%s" % [profile.place, "营业时间是 "+profile.hours_text+"。" if profile.has("hours_text") else "到了给我发消息。"]
	if "工作" in text or "兼职" in text or "招" in text or "学习" in text or "找活" in text:
		if key=="MixueClerk" and state.software_dev_level >= 3:
			if state.yang_startup_started:
				return "我已经在联系室友了，咱们工作室的第一个程序你想做什么？"
			return "你能独立写程序了？来店里聊聊咱们一起做项目的事吧。"
		if key=="StarlightBarista":
			if state.software_dev_level>=3:
				return "正好，能接一下店里的点单系统维护吗？两小时 185 元，在85同城的找工作里。"
			return "店里的点单系统需要维护。软件开发学完三级，就可以在手机上接这个班。"
		if key=="DumplingOwner":
			return "店里缺人打包外卖，来做一个半小时吧。85同城里就有，做完给你结 48 元。"
		if key=="NoodleOwner" and state.cooking_level>0:
			return "你学过厨艺，来我店里帮厨正合适。手机上有两小时的班，做完给你 102 元。"
		if key=="WenmingPhoneClerk":
			return "85同城的随身课堂有软件开发课。学完三级，照野咖啡那边的系统维护就能接了。"
		if PERSONAL.has(key):
			return PERSONAL[key][1]
		return "我这边暂时没空缺。菜鸟驿站的分拣班两小时能挣 72 元，手机上就能接。"
	if ("吃" in text or "推荐" in text or "买" in text) and profile.has("items") and not profile.items.is_empty():
		var item: Array = profile.items[0]
		return "可以试试%s，%s 卖 %d 元。" % [item[0],item[1],item[2]]
	if "多少钱" in text or "价格" in text:
		if profile.has("items") and not profile.items.is_empty():
			var prices: PackedStringArray = []
			for item: Array in profile.items.slice(0,3):
				prices.append("%s %d 元" % [item[0],item[2]])
			return "今天有"+"、".join(prices)+"。"
	if "谢谢" in text or "再见" in text:
		return "回头见，路上慢点儿。"
	var count: int = friends[key].size()/2
	if PERSONAL.has(key):
		return PERSONAL[key][2 if count%2 else 0]
	if count%2 and profile.has("chat"):
		return profile.chat
	return "这会儿在%s忙着呢，等空了咱们再聊。" % profile.place if state.is_profile_open(profile) else "刚歇下来，明天再聊吧。"


func _level(i: int) -> int:
	return state.get(COURSES[i].field)


func qualified(job: Dictionary) -> bool:
	return job.skill<0 or _level(job.skill)>=job.level or state.progress.MAJORS[job.skill] in state.progress.abilities


func _job_blocker(job: Dictionary) -> String:
	if not qualified(job):
		return "需要%s %d 级" % [COURSES[job.skill].name,job.level]
	if state.progress.sick(): return "请先就医"
	return ""


func jobs() -> Array:
	return JOBS + state.progress.offers

func _jobs(body: Control) -> void:
	var heading := row(body)
	label(heading,"同城兼职" if state.progress.offers.is_empty() else "校园招聘与兼职",22,INK,true).size_flags_horizontal = SIZE_EXPAND_FILL
	glyph(heading,"pin",accent,18)
	label(heading,"兴华县   ·   饱食 %d" % roundi(state.current_hunger_display),15,MUTED)
	var courier := card(body,RIDER_CREAM,15,13,15,5)
	var line := row(courier)
	label(line,"外卖骑手",19,INK,true).size_flags_horizontal = SIZE_EXPAND_FILL
	label(line,"10–30 元 / 单",18,ACCENTS[App.RIDER],true)
	label(courier,"自备电瓶车   ·   最多同时接 3 单   ›",15,INK)
	tap_area(courier.get_parent(),rider_orders.bind(true),"外卖骑手")
	var available := jobs()
	var order := range(JOBS.size(),available.size())
	order.reverse()
	order.append_array(range(JOBS.size()))
	for i in order:
		var job: Dictionary = available[i]
		var panel := card(body,WHITE,15,9,15,4)
		var title := row(panel)
		label(title,job.title,19,INK,true).size_flags_horizontal = SIZE_EXPAND_FILL
		label(title,"%d 元 / 班" % job.pay,19,accent,true)
		label(panel,"%s    ·    %d 分钟    ·    饱食 −%.1f" % [job.place,job.minutes,job.minutes/24.0],15,MUTED)
		var tags := row(panel)
		var reason := _job_blocker(job)
		for value in ["日结",reason if reason else "可立即接班"]:
			var chip := label(tags,value,13,accent if reason.is_empty() else MUTED,true)
			chip.add_theme_stylebox_override("normal",box(Color("#fff3e9") if reason.is_empty() else PAPER,6,8,3))
		tags.add_spacer(false)
		glyph(tags,"next",MUTED,17)
		tap_area(panel.get_parent(),_job_offer.bind(i),job.title)


func _job_offer(i: int) -> void:
	var job: Dictionary = jobs()[i]
	page(App.CITY,"职位详情",show_tab.bind(Section.JOBS))
	var info := card(list,WHITE,24,23,0,14)
	label(info,job.title,24,INK,true)
	label(info,"%d 元 / 班" % job.pay,22,accent,true)
	label(info,job.place,17)
	divider(info)
	paragraph(info,"现在出工，工作 %d 分钟后自动结算工资。消耗 %.1f 点饱食，当前饱食 %d。" %
		[job.minutes,job.minutes/24.0,roundi(state.current_hunger_display)])
	if job.get("physical",false): paragraph(info,"体力工作会降低 30 点整洁，回住处睡觉可洗澡洗衣。")
	var reason := _job_blocker(job)
	action(info,"接班并完成工作" if not reason else reason,complete_job.bind(i)).disabled = not reason.is_empty()
	if not qualified(job):
		button(info,"去随身课堂学习",show_tab.bind(Section.STUDY),PAPER,accent)


func complete_job(i: int) -> void:
	var job: Dictionary = jobs()[i]
	if not _job_blocker(job).is_empty():
		return
	state.advance_minutes(job.minutes)
	state.progress.work(state,job)
	state.cash += job.pay
	message = "%s已完成，工资 ¥%d 已到账。" % [job.title,job.pay]
	state._add_note("第%d天 %s  %s  +¥%d" % [state.day,state.time_text(),job.title,job.pay])
	show_tab(Section.JOBS)


func _degree_page() -> void:
	state.dismiss()
	state.open_status(6)

func _phone_study() -> void:
	state.progress.learn(state,false)
	show_tab(Section.STUDY)

func _study(body: Control) -> void:
	var p = state.progress
	if p.degree < p.FEES.size():
		if p.major>=0 and p.study<100:
			action(body,"%s %d%% · 手机学习 60 分钟 +%d%%" % [p.MAJORS[p.major],p.study,p.gain(state,14)],_phone_study)
		button(body,"升学 · 选择专业 / 考试",_degree_page,PAPER,accent)
	label(body,"随身课堂",22,INK,true)
	paragraph(body,"答对练习后扣学费并升级，解锁更多高薪工作。",MUTED,15)
	for i in COURSES.size():
		var c: Dictionary = COURSES[i]
		var level := _level(i)
		var panel := card(body,WHITE,16,15,15,10)
		var title := row(panel)
		label(title,c.name,19,INK,true).size_flags_horizontal = SIZE_EXPAND_FILL
		label(title,"%d 级" % level,16,accent,true)
		var progress := row(panel,5)
		for j in MAX_LEVEL:
			var part := ColorRect.new()
			part.color = accent if j<level else LINE
			part.custom_minimum_size.y = 5
			part.size_flags_horizontal = SIZE_EXPAND_FILL
			progress.add_child(part)
		if level >= MAX_LEVEL:
			label(panel,"已结课",15,accent)
			continue
		var group := row(panel)
		label(group,"%s   ·   %d 分钟   ·   ¥%d" % [c.lessons[level][0],c.minutes,c.fee],15,MUTED)
		group.add_spacer(false)
		var enough: bool = state.cash >= c.fee
		button(group,"开始学习" if enough else "余额不足",_lesson.bind(i),accent,WHITE,15,18).disabled = not enough


func _lesson(i: int) -> void:
	var c: Dictionary = COURSES[i]
	var level := _level(i)
	var lesson: Array = c.lessons[level]
	page(App.CITY,c.name+"  /  "+lesson[0],show_tab.bind(Section.STUDY))
	var info := card(list,WHITE,24,24,0,18)
	label(info,"第 %d 课     ·     %d 分钟     ·     ¥%d" % [level+1,c.minutes,c.fee],15,accent,true)
	paragraph(info,lesson[1],INK,18)
	for choice in [2,3] if (i+level)%2==0 else [3,2]:
		button(info,lesson[choice],answer.bind(i,level,choice==2),PAPER,INK,16,14,12,14)


func answer(i: int, level: int, correct: bool) -> void:
	var c: Dictionary = COURSES[i]
	if level!=_level(i) or level>=MAX_LEVEL or state.cash<c.fee:
		return
	if not correct:
		message = "再想一想。这次没有扣学费。"
		_lesson(i)
		return
	state.cash -= c.fee
	state.set(c.field,level+1)
	state.advance_minutes(c.minutes)
	message = "答对了！%s升至 %d 级。" % [c.name,level+1]
	state._add_note("第%d天  学完「%s」，%s %d 级" % [state.day,c.lessons[level][0],c.name,level+1])
	show_tab(Section.STUDY)

func rider_orders(from_city := false) -> void:
	var back := show_tab.bind(Section.JOBS) if from_city else Callable()
	page(App.RIDER,"外卖骑手端" if delivery.unlocked else "外卖接单",back,Color("#fff7e9"))
	var body := card(list,Color.TRANSPARENT,14,9,0,10)
	var head := card(body,Color("#ffca42"),15,12,15,5)
	var totals := row(head)
	label(totals,"进行中  %d / 3"%delivery.active_count(),19,RIDER_INK,true).size_flags_horizontal = SIZE_EXPAND_FILL
	label(totals,"已送 %d 单   ¥%d"%[delivery.completed,delivery.income],15,RIDER_INK,true)
	if state.progress.vehicle<2:
		var price: int = state.progress.PRICES[2]
		label(head,"需要自备电瓶车，首次接单解锁骑手端",15,RIDER_INK)
		button(head,"购入二手电瓶车  ¥%d"%price if state.cash>=price else "购车需 ¥%d，余额不足"%price,
			_buy_ebike.bind(from_city),accent,WHITE).disabled = state.cash<price
	else:
		label(head,"M 看地图   ·   2 骑车   ·   E 取餐或送达",15,RIDER_INK)
	for i in delivery.orders.size():
		var order := delivery.orders[i]
		var panel := card(body,WHITE,15,10,15,6)
		var top := row(panel)
		var status: String = ["可接单","待取餐","配送中"][order.stage]
		label(top,"%d 号   %s"%[i+1,status],17,accent,true).size_flags_horizontal = SIZE_EXPAND_FILL
		label(top,"¥%d"%order.pay,21,Color("#c75019"),true)
		for entry in [["取",order.store,Color("#936000")],["送",order.address,accent]]:
			var line := row(panel,11)
			label(line,entry[0],14,entry[2],true)
			label(line,entry[1],16,INK,true)
		if order.stage==Delivery.Stage.AVAILABLE:
			var take := button(panel,"接单" if state.progress.vehicle>=2 else "需电瓶车",_accept_order.bind(i,order.id,from_city),Color("#ff9c30"),RIDER_INK,16,10,10,6)
			take.disabled = state.progress.vehicle<2 or state.progress.sick()
		else:
			button(panel,"查看地图",_rider_map,RIDER_CREAM,accent,16,10,10,6)

func _buy_ebike(from_city: bool) -> void:
	if state.progress.buy_vehicle(state,2):
		message = "已购入电瓶车，按 2 骑车。"
		rider_orders(from_city)

func _accept_order(slot: int, id: int, from_city: bool) -> void:
	var first := not delivery.unlocked
	if delivery.accept(slot,id,state.progress):
		rider_tile.show()
		if first: message = "已接单，手机桌面已解锁「外卖骑手端」。"
		rider_orders(from_city)

func _rider_map() -> void:
	state.dismiss()
	state.map_requested.emit()
