extends "chalk_board.gd"

signal requested(skilled: bool, automatic: bool)
var skilled := false
var offers: Array = []
var tabs: Array[Button] = []
var manual: Button
var automatic: Button

func _ready() -> void:
	name = "SitePanel"
	setup_board()
	_button("离开 Esc",Vector2(628,42),Vector2(122,40),closed.emit,22)
	tabs.append(_button("搬砖小工",Vector2(55,112),Vector2(336,53),select.bind(false)))
	tabs.append(_button("技能工",Vector2(414,112),Vector2(336,53),select.bind(true)))
	manual = _button("",Vector2(55,406),Vector2(336,62),_request.bind(false))
	automatic = _button("",Vector2(414,406),Vector2(336,62),_request.bind(true))

func open(data: Array, trade: bool) -> void:
	offers = data
	show()
	select(trade)
	tabs[int(skilled)].grab_focus()

func select(trade: bool) -> void:
	skilled = trade
	var offer: Dictionary = offers[int(trade)]
	for tab in tabs:
		tab.toggle_mode = true
		tab.set_pressed_no_signal(tab==tabs[int(skilled)])
		tab.queue_redraw()
	manual.disabled = not offer.reason.is_empty()
	automatic.disabled = not offer.auto_reason.is_empty()
	manual.text = "手动打工" if not manual.disabled else "手动 · "+offer.reason
	automatic.text = "自动打工  ¥%d"%offer.record.pay if not automatic.disabled else "自动 · "+offer.auto_reason
	queue_redraw()

func _request(auto: bool) -> void:
	if not visible or (automatic if auto else manual).disabled: return
	requested.emit(skilled,auto)

func _draw() -> void:
	if offers.is_empty(): return
	var offer: Dictionary = offers[int(skilled)]
	_text("客运站工地",54,80,40,GOLD)
	_text("08:00 — 14:00",289,76,25)
	_text("保底",56,236,28)
	_text("¥%d"%offer.base,128,240,48,GOLD)
	_text("+  每组奖励 ¥%d"%offer.bonus,279,234,29)
	_text(offer.requirement,552,233,22)
	_stroke(self,Vector2(55,265),Vector2(750,265),Color(WHITE,.5),1.)
	for i in 4:
		var x := 57.+i*177
		var icon := Icons.icon(["健康","体力","整洁","饥饿值"][i],0,"#fffef6")
		draw_texture_rect(icon,Rect2(x,298,39,39),false)
		_text(["健康","体能","整洁度","饱食度"][i],x+51,310,23)
		_text(offer.costs[i],x+51,347,25,GOLD)
	_stroke(self,Vector2(55,371),Vector2(750,371),Color(WHITE,.5),1.)
