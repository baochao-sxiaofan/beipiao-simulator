extends RefCounted
## Separate stock, carts and receipts for the two apps. Use the street shops' item format.
const Device = preload("device.gd")
const PIN := Device.App.PIN
const TAO := Device.App.TAO
const WHITE := Color.WHITE
const INK := Device.INK
const MUTED := Device.MUTED
const STOCK := {
	PIN: [
		["鲜橙气泡水", "双罐装 · 330 ml × 2", 4, "drink", {}, "食品", preload("art/soda.png")],
		["云柔抽纸", "三层加厚 · 120 抽 × 3 包", 6, "grocery", {}, "百货", preload("art/tissue.png")],
		["红烧牛肉杯面", "香辣双杯装 · 105 g × 2", 7, "food", {}, "食品", preload("art/noodles.png")],
		["撞色纯棉短袖", "雾蓝色 · 宽松圆领", 25, "outfit", {"slot":"上衣","style":"tee","color":"#6486af"}, "穿搭", preload("art/shirt.png")],
		["可可夹心饼干", "香草奶油夹心 · 180 g", 5, "food", {}, "食品", preload("art/cookies.png")],
		["双色陶瓷杯", "杏黄与珊瑚红 · 2 只装", 12, "grocery", {}, "百货", preload("art/cup.png")],
	],
	TAO: [
		["云感降噪耳机", "燕麦白 · 头戴式无线耳机", 699, "digital", {}, "数码", preload("art/headset.png")],
		["双面羊毛大衣", "暖驼色 · 翻领长款", 589, "outfit", {"slot":"上衣","style":"coat","color":"#a77953"}, "穿搭", preload("art/coat.png")],
		["机械键盘 K60", "深海蓝 · 茶轴 · 三模连接", 359, "digital", {}, "数码", preload("art/keyboard.png")],
		["八号冷萃礼盒", "中深烘焙 · 2 瓶礼装", 89, "drink", {}, "食品", preload("art/coffee.png")],
		["越野运动手表", "熔岩橙 · 钛合金表壳", 1280, "digital", {}, "数码", preload("art/watch.png")],
		["S19 智能手机", "暮光紫 · 12 GB + 256 GB", 2499, "phone", {}, "数码", preload("art/phone.png")],
	]
}
var ui: Device
var shop := PIN
var carts := {PIN:{}, TAO:{}}
var orders := {PIN:[], TAO:[]}
var category := "全部"
var query := ""
var results: VBoxContainer
var search: LineEdit
var filters: HBoxContainer
var pending := {}
var from_cart := false


static func for_stall(item: Array) -> bool:
	return item[3] in ["grocery","food","drink"] or (item[3]=="outfit" and item[2]<100)


func open(index: Device.App) -> void:
	shop = index
	category = "全部"
	query = ""
	catalog()


func _page(heading := "", back := Callable()) -> void:
	pending = {}
	ui.page(shop,heading if heading else Device.NAMES[shop],back,
		Color("#f6f5f3") if shop==TAO else Color("#f5f5f7"))


func _navigation(selected: int) -> void:
	var count := 0
	for n: int in carts[shop].values():
		count += n
	ui.navigation([
		["store","首页",catalog],
		["bag",("购物袋" if shop==TAO else "购物车")+(" (%d)" % count if count else ""),cart],
		["order","我的订单",receipts]
	],selected)


func catalog() -> void:
	_page()
	var top := ui.card(ui.toolbar,Color.TRANSPARENT,14,7,0,6)
	var bar := ui.row(top,4)
	search = ui.field(bar,"搜索商品")
	search.text = query
	search.clear_button_enabled = true
	search.add_theme_color_override("clear_button_color",MUTED)
	search.text_changed.connect(_search)
	search.text_submitted.connect(func(_text): search.release_focus())
	var magnifier := ui.glyph(search,"search",MUTED,19)
	magnifier.position = Vector2(12,12)
	for mode in ["normal","focus"]:
		var style := ui.box(WHITE,24,38,9,ui.accent,2 if shop==PIN else 1)
		style.content_margin_right = 9
		search.add_theme_stylebox_override(mode,style)
	filters = ui.row(top,3)
	for value in (["全部","食品","百货","穿搭"] if shop==PIN else ["全部","数码","穿搭","食品"]):
		var b := ui.button(filters,value,_filter.bind(value),Color.TRANSPARENT,INK,16,9,6,5)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	results = ui.card(ui.list,Color.TRANSPARENT,12,4,0,10)
	_goods()
	_navigation(0)


func _search(value: String) -> void:
	query = value
	_goods()


func _filter(value: String) -> void:
	category = value
	_goods()


func _goods() -> void:
	ui.clear(results)
	ui.scroll.scroll_vertical = 0
	for b: Button in filters.get_children():
		var color := ui.accent if b.text==category else MUTED
		b.add_theme_color_override("font_color",color)
		b.add_theme_color_override("font_focus_color",color)
		b.add_theme_stylebox_override("normal",ui.box(ui.accent.lightened(.91) if b.text==category else Color.TRANSPARENT,12,6,5))
	var needle := query.strip_edges().to_lower()
	var featured := category=="全部" and needle.is_empty()
	if featured and shop==PIN:
		var promo := ui.row(ui.card(results,ui.accent,13,8,12))
		ui.label(promo,"夜市进货",19,WHITE,true)
		ui.label(promo,"商贸街南侧 18–22 点",14,Color("#ffdfb0"),true)
		promo.add_spacer(false)
		ui.label(promo,"¥ 4 起",18,WHITE,true)
	elif featured:
		var hero := ui.card(results,Color("#322923"),0,0,14,0)
		var group := ui.row(hero,0)
		var text := ui.card(group,Color.TRANSPARENT,16,14)
		text.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui.label(text,"TAOXI   /   本期甄选",13,Color("#eac9a2"),true)
		ui.label(text,"云感降噪耳机",21,WHITE,true)
		ui.label(text,"燕麦白   ¥699    ›",15,Color("#ffe0b9"))
		ui.picture(group,STOCK[TAO][0][6],157,124)
		ui.tap_area(hero.get_parent(),detail.bind(0))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	results.add_child(grid)
	for i in STOCK[shop].size():
		var item: Array = STOCK[shop][i]
		if featured and shop==TAO and i==0:
			continue
		if category!="全部" and category!=item[5]:
			continue
		if not needle.is_empty() and needle not in (item[0]+item[1]+item[5]).to_lower():
			continue
		var panel := ui.card(grid,WHITE,0,0,12,0)
		panel.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui.picture(panel,item[6],186,131 if shop==PIN else 145)
		var info := ui.card(panel,WHITE,9,7,12,2)
		ui.fit(ui.label(info,item[0],17,INK,true))
		ui.fit(ui.label(info,item[1],13,MUTED))
		var cost := ui.row(info)
		ui.label(cost,"¥%d" % item[2],21,ui.accent,true)
		cost.add_spacer(false)
		ui.label(cost,"包邮" if shop==PIN else "自营",13,ui.accent,true)
		ui.tap_area(panel.get_parent(),detail.bind(i),item[0])
	if grid.get_child_count()==1:
		grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if grid.get_child_count()==0:
		ui.paragraph(results,"没有匹配的商品，试试其他分类或关键词。")


func detail(i: int) -> void:
	var item: Array = STOCK[shop][i]
	_page("商品详情",catalog)
	ui.picture(ui.list,item[6],412,317)
	var body := ui.card(ui.list,WHITE,20,15,0,9)
	ui.label(body,"¥%d" % item[2],29,ui.accent,true)
	ui.label(body,item[0],23,INK,true)
	ui.label(body,item[1],16,MUTED)
	ui.divider(body)
	ui.label(body,"免运费    ·    付款后直接放入背包",15)
	var usage := "可在背包的物品页查看"
	if item[3] in ["drink","food"]:
		usage = "每份可恢复 %d 点饱食" % roundi(ui.state.hunger_restore_for(item[0],item[3],item[2]))
	elif item[3]=="outfit":
		usage = "可在背包的衣橱页换装"
	ui.label(body,usage,15,MUTED)
	if for_stall(item):
		ui.label(body,"可摆摊  ·  商贸街南侧 18:00–22:00",15,Color("#a34a12"))
	var buttons := ui.row(ui.card(ui.footer,WHITE,15,9,0))
	ui.button(buttons,"加入购物袋" if shop==TAO else "加入购物车",add.bind(i),ui.accent.lightened(.88),ui.accent,16,24).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.action(buttons,"立即购买",checkout.bind({i:1},false)).size_flags_horizontal = Control.SIZE_EXPAND_FILL


func add(i: int) -> void:
	var items: Dictionary = carts[shop]
	items[i] = mini(99,items.get(i,0)+1)
	cart()


func _line(parent: Control, i: int, count: int, edit := false) -> void:
	var item: Array = STOCK[shop][i]
	var line := ui.row(parent,13)
	var img := ui.picture(line,item[6],96,78)
	img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var info := ui.column(line,3)
	ui.label(info,item[0],17,INK,true)
	ui.fit(ui.label(info,item[1],13,MUTED))
	var price := ui.row(info)
	ui.label(price,"¥%d" % item[2],17,ui.accent,true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if edit:
		ui.button(price,"移除" if count==1 else "−",_change.bind(i,-1),Device.PAPER,INK,14,8,8,4)
		ui.label(price,str(count),15)
		ui.button(price,"＋",_change.bind(i,1),Device.PAPER,INK,14,8,8,4).disabled = count>=99
	else:
		ui.label(price,"× %d" % count,16,MUTED)


func _change(i: int, delta: int) -> void:
	var items: Dictionary = carts[shop]
	items[i] = clampi(items[i]+delta,0,99)
	if items[i]==0:
		items.erase(i)
	cart()


func _total(items: Dictionary) -> int:
	var total := 0
	for i: int in items:
		total += STOCK[shop][i][2]*items[i]
	return total


func cart() -> void:
	_page()
	var body := ui.card(ui.list,Color.TRANSPARENT,14,10,0,11)
	ui.label(body,"购物袋" if shop==TAO else "购物车",22,INK,true)
	var items: Dictionary = carts[shop]
	if items.is_empty():
		ui.paragraph(body,"还没有商品")
		ui.action(body,"去逛逛",catalog)
	else:
		for i: int in items:
			_line(ui.card(body),i,items[i],true)
		ui.action(ui.card(ui.footer,WHITE,16,9,0),"合计 ¥%d      去结算" % _total(items),checkout.bind(items,true))
	_navigation(1)


func checkout(items: Dictionary, basket: bool) -> void:
	_page("确认订单",cart if basket else detail.bind(items.keys()[0]))
	pending = items.duplicate()
	from_cart = basket
	var body := ui.card(ui.list,Color.TRANSPARENT,14,10,0,12)
	var delivery := ui.row(ui.card(body))
	ui.glyph(delivery,"bag",ui.accent)
	ui.label(delivery,"即时送达   ·   我的背包",17,INK,true)
	for i: int in items:
		_line(ui.card(body),i,items[i])
	var total := _total(items)
	var bill := ui.card(body)
	ui.label(bill,"商品金额    ¥%d" % total)
	ui.label(bill,"运费           ¥0",15,MUTED)
	ui.divider(bill)
	ui.label(bill,"实付款       ¥%d" % total,19,ui.accent,true)
	var enough: bool = ui.state.cash >= total
	ui.action(ui.card(ui.footer,WHITE,16,10,0),"确认支付  ¥%d" % total if enough else "余额不足",pay).disabled = not enough


func pay() -> void:
	if pending.is_empty() or ui.app!=shop or not ui.visible:
		return
	var total := _total(pending)
	if ui.state.cash<total:
		return
	# Check the full bill and every quantity before changing cash or inventory.
	for i: int in pending:
		if pending[i]<1 or pending[i]>99:
			return
	for i: int in pending:
		ui.state.buy_item(STOCK[shop][i],pending[i])
	if from_cart:
		carts[shop].clear()
	var stamp := "第%d天  %s" % [ui.state.day,ui.state.time_text()]
	orders[shop].push_front({"stamp":stamp,"items":pending,"total":total})
	pending = {}
	ui.state._add_note("%s  %s  订单 %04d   −¥%d" % [stamp,Device.NAMES[shop],orders[shop].size(),total])
	ui.message = "支付成功，商品已送达背包。"
	receipts()


func receipts() -> void:
	_page()
	var body := ui.card(ui.list,Color.TRANSPARENT,14,10,0,12)
	ui.label(body,"我的订单",22,INK,true)
	if orders[shop].is_empty():
		ui.paragraph(body,"还没有订单")
		ui.action(body,"去逛逛",catalog)
	for order: Dictionary in orders[shop]:
		var receipt := ui.card(body,WHITE,13,12,14,10)
		var head := ui.row(receipt)
		ui.label(head,order.stamp,14,MUTED).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui.label(head,"已送达",15,ui.accent,true)
		for i: int in order.items:
			_line(receipt,i,order.items[i])
		ui.divider(receipt)
		ui.label(receipt,"实付 ¥%d" % order.total,17,INK,true).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_navigation(2)
