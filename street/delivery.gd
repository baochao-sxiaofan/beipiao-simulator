extends RefCounted

const Layout = preload("street_layout.gd")
const People = preload("street_interactions.gd")
const STORES := ["RiceBowlOwner","NoodleOwner","WenmingBakeryClerk","DumplingOwner","WenmingBarista"]
const HOMES := [
	["兴华小区南门",Vector2(0,-6.4)],
	["城中村 · 东巷主街",Vector2(92.2,-30)],
	["滨江华府南门",Layout.LUXURY_MAIN_GATE+Vector2(0,4.05)]
]
enum Stage { AVAILABLE, PICKUP, DROP }
signal changed
var orders: Array[Dictionary] = []
var unlocked := false
var serial := 0
var completed := 0
var income := 0

func _init() -> void:
	for i in HOMES.size():
		orders.append(_new_order(i,i))

func _new_order(slot: int, shop: int) -> Dictionary:
	serial += 1
	var profile: Dictionary = People.PEOPLE[STORES[shop]]
	var door: Vector3 = profile.door_point
	var pickup := Vector2(door.x,door.z+2.)
	var home: Array = HOMES[slot]
	var pay := clampi(10+roundi(pickup.distance_to(home[1])*.14)+randi_range(-2,3),10,30)
	return {"id":serial,"shop":shop,"store":profile.place,"pickup":pickup,
		"address":home[0],"drop":home[1],"pay":pay,"stage":Stage.AVAILABLE}

func active_count() -> int:
	var count := 0
	for order in orders:
		if order.stage!=Stage.AVAILABLE: count+=1
	return count

func accept(slot: int, id: int, progress) -> bool:
	if slot<0 or slot>=orders.size() or progress.vehicle<2 or progress.sick(): return false
	var order := orders[slot]
	if order.id!=id or order.stage!=Stage.AVAILABLE: return false
	order.stage = Stage.PICKUP
	unlocked = true
	changed.emit()
	return true

func target(order: Dictionary) -> Vector2:
	return order.pickup if order.stage==Stage.PICKUP else order.drop

func nearby(at: Vector2) -> int:
	for i in orders.size():
		var order := orders[i]
		if order.stage!=Stage.AVAILABLE and at.distance_to(target(order))<=2.7: return i
	return -1

func interact(at: Vector2, riding: bool, d) -> String:
	var slot := nearby(at)
	if slot<0 or d.progress.sick(): return ""
	var order := orders[slot]
	if order.stage==Stage.PICKUP:
		order.stage = Stage.DROP
		changed.emit()
		return "%d 号已取餐，骑电瓶车送到%s"%[slot+1,order.address]
	if not riding: return "按 2 骑上电瓶车，再按 E 送达"
	d.cash += order.pay
	d.progress.work(d,{"minutes":0,"pay":order.pay})
	d._add_note("第%d天 %s  外卖 · %s → %s  +¥%d"%[d.day,d.time_text(),order.store,order.address,order.pay])
	d._show_balance()
	completed += 1
	income += order.pay
	# Keep the other two jobs and avoid overlapping pickup markers.
	var available := range(STORES.size())
	for other in orders: available.erase(other.shop)
	orders[slot] = _new_order(slot,available.pick_random())
	changed.emit()
	return "%d 号已送达，到账 ¥%d　·　骑手端有新单"%[slot+1,order.pay]
