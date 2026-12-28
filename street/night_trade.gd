extends RefCounted

const Store = preload("phone/store.gd")
const Progress = preload("player_progress.gd")
const OPEN := 18*60
const CLOSE := 22*60
const FOOD_RATE := 0.5
const GOODS := [
	[["杏色短袖","上衣",18,"outfit",{"slot":"上衣","style":"tee","color":"#e7bc80"}],
	 ["靛蓝夹克","上衣",48,"outfit",{"slot":"上衣","style":"jacket","color":"#445679"}]],
	[["烤肠","小吃",4,"food"],["鸡蛋灌饼","主食",8,"food"],["冰酸梅汤","饮料",3,"drink"]],
	[["棉柔毛巾","一条",6,"grocery"],["折叠伞","一把",15,"grocery"],["洗衣皂","一块",3,"grocery"]]
]

static func selection(pitch: int, kind: int) -> Array:
	match pitch:
		2: return [GOODS[1][0],["烤肉串","小吃",5,"food"],GOODS[1][2]]
		5: return [GOODS[1][1],["烤冷面","主食",7,"food"],["手抓饼","主食",6,"food"],["双蛋煎饼","主食",10,"food"],GOODS[1][2]]
		6: return [GOODS[0][1],["砖红短袖","上衣",15,"outfit",{"slot":"上衣","style":"tee","color":"#b45036"}]]
		7: return [GOODS[2][2],["搪瓷杯","一只",8,"grocery"],["收纳盒","一个",10,"grocery"]]
	return GOODS[kind]

static func is_open(minutes: float) -> bool:
	return minutes>=OPEN and minutes<CLOSE

static func available(d, item: Array) -> int:
	# A worn shirt is never part of the stock on the table.
	return maxi(0,d.purchases.get(item[0],0)-int(item[0] in d.worn.values()))

static func stock(d) -> Array:
	var rows := []
	for shop in Store.STOCK:
		for item: Array in Store.STOCK[shop]:
			if Store.for_stall(item) and available(d,item)>0:
				rows.append(item)
	return rows

static func suggested(item: Array) -> int:
	return ceili(item[2]*1.6)

static func quote(d, item: Array, price: int, duration: float) -> Dictionary:
	if price<1 or price>999 or duration<=0 or not is_open(d.minutes_of_day) or duration>CLOSE-d.minutes_of_day+.00001:
		return {}
	var count := available(d,item)
	if count<=0: return {}
	var pace: float = {"food":6.0,"drink":6.0,"grocery":4.0,"outfit":2.0}[item[3]]
	var rate := pace*suggested(item)/price
	var sold := mini(count,floori(rate*duration/60.0+.000001))
	var fraction := duration/480.0
	return {"item":item,"price":price,"duration":duration,"rate":rate,"sold":sold,
		"gross":sold*price,"profit":sold*(price-item[2]),"remaining":count-sold,
		"hygiene":Progress.PHYSICAL_HYGIENE*fraction,"stamina":Progress.SITE_STAMINA*fraction,
		"food":Progress.food_cost(duration)*FOOD_RATE}

static func settle(d, sale: Dictionary) -> void:
	var product: String = sale.item[0]
	if sale.sold>0:
		d.purchases[product] -= sale.sold
		if d.purchases[product]==0:
			d.purchases.erase(product)
			d.owned_outfits.erase(product)
			d.progress.dirty.erase(product)
			while product in d.progress.new_outfits: d.progress.new_outfits.erase(product)
		d.cash += sale.gross
	d.progress.work(d,{"minutes":roundi(sale.duration),"pay":sale.profit})
	d.advance_minutes(sale.duration,FOOD_RATE)
	d.progress.hygiene = maxf(0,d.progress.hygiene-sale.hygiene)
	d._add_note("夜市 · %s × %d　收款 ¥%d　净收益 ¥%d" % [product,sale.sold,sale.gross,sale.profit])
