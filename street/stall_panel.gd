extends "chalk_board.gd"

signal requested(item: Array, price: int, minutes: float)
const Trade = preload("night_trade.gd")
var goods: Array
var index := 0
var price := 1
var minutes := 0.0
var limit := 0.0
var stamina := 0.0
var sale := {}
var start: Button
var controls: Array[Button] = []

func _ready() -> void:
	name = "StallPanel"
	setup_board()
	_button("离开 Esc",Vector2(626,41),Vector2(124,39),closed.emit,22)
	for i in 3:
		for step in [-1,1]:
			var pos := Vector2(230 if step<0 else 555,104+i*66)
			controls.append(_button(("上一种" if step<0 else "下一种") if i==0 else ("−" if step<0 else "+"),
				pos,Vector2(68,43),adjust.bind(i,step),19 if i==0 else 24))
	_button("到打烊",Vector2(645,236),Vector2(105,43),adjust.bind(3,0),22)
	_button("参考价",Vector2(645,170),Vector2(105,43),adjust.bind(4,0),22)
	start = _button("开始摆摊",Vector2(490,406),Vector2(260,61),_submit)

func open(items: Array, energy: float) -> void:
	goods = items
	index = 0
	stamina = energy
	limit = Trade.CLOSE-get_parent().minutes_of_day
	minutes = minf(60,limit)
	price = Trade.suggested(goods[0])
	show()
	_refresh()

func adjust(row: int, step: int) -> void:
	match row:
		0:
			index = posmod(index+step,goods.size())
			price = Trade.suggested(goods[index])
		1: price = clampi(price+step,1,999)
		2:
			if step<0: minutes = maxf(minf(15,limit),ceilf(minutes/15.-1.)*15.)
			else: minutes = minf(limit,minutes+15.)
		3: minutes = limit
		4: price = Trade.suggested(goods[index])
	_refresh()

func _refresh() -> void:
	sale = Trade.quote(get_parent(),goods[index],price,minutes)
	for i in 2: controls[i].disabled = goods.size()==1
	controls[2].disabled = price==1
	controls[3].disabled = price==999
	controls[4].disabled = minutes<=15
	controls[5].disabled = minutes>=limit
	start.disabled = sale.is_empty() or sale.stamina>stamina
	start.text = "体力不足" if start.disabled else "开始摆摊"
	queue_redraw()

func _submit() -> void:
	if visible and not start.disabled: requested.emit(goods[index],price,minutes)

func _draw() -> void:
	if sale.is_empty(): return
	var item: Array = goods[index]
	_text("商贸街夜市",54,77,37,GOLD)
	_text("18:00 — 22:00",275,74,24)
	_text("出售商品",56,135)
	_text(item[0],318,135,25,GOLD)
	_text("%d / %d 类"%[index+1,goods.size()],646,134,19)
	_text("每件售价",56,201)
	_text("¥%d   进价 ¥%d"%[price,item[2]],318,201,25,GOLD)
	_text("摆摊时间",56,267)
	var end := floori(get_parent().minutes_of_day+minutes)
	_text("%s — %02d:%02d"%[get_parent().time_text(),floori(end/60.),end%60],318,267,25,GOLD)
	_stroke(self,Vector2(55,301),Vector2(750,301),Color(WHITE,.5))
	_text("库存 %d 件    每小时 %.1f 件    预计卖出 %d 件"%[sale.sold+sale.remaining,sale.rate,sale.sold],56,336,24)
	_text("收款 ¥%d   净收益 ¥%d"%[sale.gross,sale.profit],56,381,30,GOLD)
	_text("售价越高，卖得越慢",531,376,20)
	for i in 3:
		var x := 56+i*143
		draw_texture_rect(Icons.icon(["体力","整洁","饥饿值"][i],0,"#fffef6"),Rect2(x,417,32,32),false)
		_text(["体力","整洁","饱食"][i],x+38,429,20)
		_text("−%s"%str(snappedf([sale.stamina,sale.hygiene,sale.food][i],.01)),x+38,458,21,GOLD)
