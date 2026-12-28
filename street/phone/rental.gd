extends RefCounted
const Device = preload("device.gd")
const Layout = preload("res://street/street_layout.gd")
const TERM := 30
const ESTATE := Layout.LUXURY_MAIN_GATE + Vector2(0,4.05)
const ROOMS := [
	{"name":"城中村 · 半地下室","spec":"单间   14 m²   半地下","price":600,"daily":50,"sale":28000,"door":Layout.LODGING,
	"desc":"东巷临街，高窗采光。铁架床、旧衣柜和小书桌，厨卫共用。","image":preload("../homes/unit0.png")},
	{"name":"城中村 · 独卫单间","spec":"独卫   29 m²   2 层","price":1500,"daily":100,"sale":45000,"door":Layout.LODGING,
	"desc":"东巷自建房，水电已通。水泥地面未装修，带独立卫浴和生活阳台。","image":preload("../homes/unit1.png")},
	{"name":"兴华小区 · 合租单间","spec":"主卧   18 m²   3 层","price":680,"sale":62000,"door":Vector2(Layout.INNER_UNITS[1],-26.61),
	"desc":"卧室带飘窗、双门衣柜和写字台，厨卫与室友共用。购买仅含本间。","image":preload("../homes/unit2.png")},
	{"name":"兴华小区 · 两室一厅","spec":"整租   70 m²   4 层","price":1100,"sale":139000,"door":Vector2(Layout.INNER_UNITS[2],-26.61),
	"desc":"两卧分居两侧，独立厨卫，客厅连阳台。北门通往建设北路。","image":preload("../homes/unit3.png")},
	{"name":"滨江华府 · 三室两厅","spec":"精装   125 m²   16 层","price":1980,"sale":398000,"door":ESTATE,
	"desc":"河畔高档住宅，转角大窗、三卧双卫、独立餐厅和观景阳台，主卧自带卫浴。","image":preload("../homes/unit4.png")},
	{"name":"滨江华府 · 三层别墅","spec":"独栋   285 m²   共 3 层","price":5200,"sale":1080000,"door":ESTATE+Vector2(.8,0),
	"desc":"一层钢琴、会客厅与餐厨，二层双卧和浴室，三层书房、茶席与露台。","image":preload("../homes/unit5.png")}
]
var ui: Device
var unit := -1
var end_day := 0
var daily_term := false
var pending := -1
var purchase := -1
var owned: Array[int] = []
var back: Callable
var view_home: Callable

func active() -> bool:
	return unit>=0 and (ui.state.day<end_day or (daily_term and ui.state.day==end_day and ui.state.minutes_of_day<480))

func can_live(i:int) -> bool:
	return i in owned or (active() and i==unit)

func listings(parent: Control, return_to_list: Callable) -> void:
	back = return_to_list
	ui.label(parent,"兴华县租售   ·   6 套可看",21,Device.INK,true)
	if active():
		var lease := ui.card(parent,Color("#fff0df"),15,13,14,8)
		ui.label(lease,"我的租约   ·   "+ROOMS[unit].name,17,Device.INK,true)
		ui.label(lease,"第 %d 天 %s 到期" % [end_day,"08:00" if daily_term else "00:00"],15,Device.MUTED)
		var actions := ui.row(lease)
		ui.action(actions,"进入住处",visit.bind(unit)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui.button(actions,"休息",_rest_offer,Color.WHITE,ui.accent,16,20,16)
		ui.button(actions,"续租",detail.bind(unit),Color.WHITE,ui.accent,16,20,16)
	elif unit>=0:
		ui.paragraph(parent,"上一份租约已到期，可重新签约。")
	for i in owned:
		ui.button(parent,"自有  ·  "+ROOMS[i].name+"     进入 ›",visit.bind(i),Color("#fff0df"),ui.accent,16)
	for i in ROOMS.size():
		var room: Dictionary = ROOMS[i]
		var card := ui.card(parent,Color.WHITE,12,12)
		var line := ui.row(card,11)
		ui.picture(line,room.image,131,106)
		var text := ui.column(line,5)
		ui.fit(ui.label(text,room.name,17,Device.INK,true))
		ui.label(text,room.spec,14,Device.MUTED)
		ui.label(text,"已购买" if i in owned else ("%d 元/天 · %d 元/月" % [room.daily,room.price] if i<2 else "%d 元/月   ·   %s 万" % [room.price,str(room.sale/10000.)]),16,ui.accent,true)
		ui.tap_area(card.get_parent(),detail.bind(i))

func detail(i: int) -> void:
	var room: Dictionary = ROOMS[i]
	ui.page(Device.App.CITY,"房源详情",back)
	ui.picture(ui.list,room.image,412,248)
	var body := ui.card(ui.list,Color.WHITE,20,15,0,8)
	ui.label(body,room.name,22,Device.INK,true)
	ui.label(body,room.spec,16,Device.MUTED)
	ui.paragraph(body,room.desc)
	ui.action(body,"进入住处" if can_live(i) else "免费 3D 看房",visit.bind(i))
	if i in owned:
		ui.label(body,"已购房   ·   本局可一直入住",17,ui.accent,true)
		return
	ui.divider(body)
	var renewal := active() and i==unit
	var expiry: int = (end_day if renewal else ui.state.day)+TERM
	ui.label(body,"¥%d / 月    ·    售 %s 万" % [room.price,str(room.sale/10000.)],20,ui.accent,true)
	ui.paragraph(body,"月付 30 天，免押金。第 %d 天到期，不自动扣费。" % expiry)
	if room.has("daily") and (renewal or not active()):
		pending = i
		ui.action(body,"日租  ¥%d  ·  至第 %d 天 08:00" % [room.daily,expiry-TERM+1],sign_lease.bind(i,true)).disabled = ui.state.cash<room.daily
	var reason := ""
	if active() and not renewal:
		reason = "已有租约"
	elif room.price>ui.state.cash:
		reason = "租金不足"
	var line := ui.row(body)
	if reason.is_empty():
		pending = i
		ui.action(line,("确认续租" if renewal else "确认签约")+"  ¥%d" % room.price,sign_lease.bind(i))
	else:
		ui.action(line,reason,back).disabled = true
	ui.button(line,"购买房屋",buy_offer.bind(i),Color("#fff0df"),ui.accent,17,23,18,10).size_flags_horizontal = Control.SIZE_EXPAND_FILL

func visit(i:int) -> void:
	if view_home.is_valid() and ui.visible:
		view_home.call(i)

func buy_offer(i:int) -> void:
	if not ui.visible or i in owned: return
	var room: Dictionary = ROOMS[i]
	ui.page(Device.App.CITY,"购房确认",detail.bind(i))
	ui.picture(ui.list,room.image,412,248)
	var body := ui.card(ui.list,Color.WHITE,20,19,0,13)
	ui.label(body,room.name,21,Device.INK,true)
	ui.label(body,"全款 ¥%d"%room.sale,23,ui.accent,true)
	ui.paragraph(body,"一次付清，本局长期持有，可以随时进屋休息。暂不支持出售。")
	if active() and unit==i:
		ui.paragraph(body,"购买即结束该房租约，剩余租金不退。")
	if ui.state.cash<room.sale:
		ui.action(body,"还差 ¥%d"%(room.sale-ui.state.cash),back).disabled = true
	else:
		purchase = i
		ui.action(body,"确认购买   ¥%d"%room.sale,buy.bind(i))
	ui.button(body,"返回详情",detail.bind(i))

func buy(i:int) -> void:
	if i<0 or purchase!=i or i in owned or not ui.visible: return
	var room: Dictionary = ROOMS[i]
	if ui.state.cash<room.sale: return
	purchase = -1
	if unit==i:
		unit = -1
		end_day = 0
	owned.append(i)
	ui.state.cash -= room.sale
	ui.state._show_balance()
	ui.state._add_note("第%d天  购买%s  −¥%d" % [ui.state.day,room.name,room.sale])
	ui.message = "购房成功，可在租售页进入住处。"
	back.call()

func sign_lease(i: int, daily := false) -> void:
	if pending!=i or i<0 or i in owned or not ui.visible or (active() and i!=unit):
		return
	var room: Dictionary = ROOMS[i]
	if daily and not room.has("daily"): return
	var price: int = room.daily if daily else room.price
	if ui.state.cash<price: return
	var verb := ("续租" if active() else "签约")+("（日租）" if daily else "（月租）")
	end_day = (end_day if active() else ui.state.day)+(1 if daily else TERM)
	daily_term = daily
	unit = i
	pending = -1
	ui.state.cash -= price
	ui.state._show_balance()
	ui.state._add_note("第%d天  %s%s  −¥%d  第%d天到期" % [ui.state.day,verb,room.name,price,end_day])
	ui.message = verb+"成功，租约已生效。"
	back.call()

func _rest_offer() -> void:
	if not active(): return
	ui.page(Device.App.CITY,"回家休息",back)
	var room: Dictionary = ROOMS[unit]
	ui.picture(ui.list,room.image,412,240)
	var body := ui.card(ui.list,Color.WHITE,19,19,0,15)
	ui.label(body,room.name,22,Device.INK,true)
	var morning := "今天" if ui.state.minutes_of_day<480 else "明天"
	ui.paragraph(body,"结束骑行，回到住处。一觉睡到%s早上 08:00，按时间消耗饱食，洗澡洗衣，整洁和耐力恢复至上限。醒来后会出现在住处附近。" % morning)
	ui.action(body,"确认休息",rest)

func rest(i:int = -1) -> void:
	if i<0: i = unit
	if not can_live(i) or not ui.state.rest_at_home.is_valid(): return
	if ui.state.rest_at_home.call(ROOMS[i].door):
		ui.message = "早上好，耐力已恢复。"
	else:
		ui.message = "住处入口暂时被占用，请稍后再试。"
	back.call()
