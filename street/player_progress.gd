extends RefCounted

const DEGREES := ["职高","专科","本科","硕士","博士"]
const FEES := [3000,8000,20000,50000]
const MAJORS := ["餐饮管理","物流调度","软件工程"]
const POSTS := ["餐厅主管","物流专员","软件工程师"]
const STAGES := ["躺平人生","得过且过","积极进取","奋斗人生","享受人生"]
const RENT := [0,0,14,70,125]
const AREA := [14,29,18,70,125,285]
const VEHICLES := ["无要求","自行车","电动车","家用轿车","豪华轿车"]
const PRICES := [0,0,600,12000,60000]
const CLOTHES := [0,0,25,128,589]
const CLEAN_DAYS := [0,0,3,2,1]

const SITE_STAMINA := 30
const PHYSICAL_HYGIENE := 30

static func site_pay(skilled: bool, groups: int) -> int:
	return (200 if skilled else 100) + groups * (20 if skilled else 10)

static func food_cost(duration: float) -> float:
	return duration/24.

var strength := 0.0
var mood := 80.0
var health := 90.0
var hygiene := 100.0
var labor_shifts := 0
var site_day := 0
var site_shifts := 0
# One personal best per trade, for this playthrough. Equal scores favour quicker shifts.
var site_best: Array[Vector2i] = [Vector2i.ZERO,Vector2i.ZERO]

func remember_shift(skilled: bool, groups: int, elapsed: int) -> bool:
	var best := site_best[int(skilled)]
	if elapsed<=0 or groups<best.x or (best.y>0 and groups==best.x and elapsed>=best.y): return false
	site_best[int(skilled)] = Vector2i(groups,elapsed)
	return true

func sick() -> bool:
	return health < 80.0 - 0.0000001

# Integrate each threshold separately, including when a single sleep spans all three.
func elapse(food: float, duration: float, food_rate := 1.0) -> void:
	var minutes_per_point := 24.0 / food_rate
	var high := clampf((food-80.0)*minutes_per_point,0.0,duration)
	var low := clampf((food-60.0)*minutes_per_point,high,duration)
	var hygiene_rate := 1 if hygiene>80 else (-1 if hygiene<60 else 0)
	mood = clampf(mood + (1+hygiene_rate)*high/144.0,0,100)
	mood = clampf(mood + hygiene_rate*(low-high)/144.0,0,100)
	mood = clampf(mood + (hygiene_rate-1)*(duration-low)/144.0,0,100)
	health = maxf(0,health-maxf(0,duration-food*minutes_per_point)/72.0)

func wash() -> void:
	hygiene = 100
	dirty.clear()

var degree := 0
var study := 0
var major := -1
var abilities: Array[String] = []
var offers: Array[Dictionary] = []
var minutes := 0
var earnings := 0
var shifts := 0
var history := {}
var vehicle := 1
var debt := 0
var gear := ""
var dirty := {}
var new_outfits: Array[String] = []
var report := ""

func assets(d) -> int:
	var value: int = d.cash + PRICES[vehicle] - debt
	for i in d.phone.rental.owned:
		value += d.phone.rental.ROOMS[i].sale
	for item in d.purchases:
		if d.item_tags.get(item,"") in ["digital","phone","outfit"]:
			value += d.item_prices.get(item,0) * d.purchases[item]
	return value

func income(day: int) -> int:
	return history.get(day,0) + history.get(day-1,0) + history.get(day-2,0)

func stage(d) -> int:
	var score := degree + minf(2.0,income(d.day)/600.0) + clampf(assets(d)/12000.0,0,3)
	return clampi(floori(score),0,4)

func gain(d, base: int) -> int:
	return roundi(base * (0.6 + 0.2 * stage(d)))

func experience() -> int:
	return floori(minutes/120.0 + shifts*0.5 + earnings/500.0)

func work(d, job: Dictionary) -> void:
	minutes += job.minutes
	shifts += 1
	earnings += job.pay
	history[d.day] = history.get(d.day,0) + job.pay
	if job.get("physical",false):
		strength += job.minutes / 240.0
		hygiene = maxf(0,hygiene-PHYSICAL_HYGIENE)

func train(d, gym: bool) -> void:
	var price := 40 if gym else 0
	if d.cash < price or d.current_hunger_display < 15: return
	d.cash -= price
	strength += gain(d,5 if gym else 2)
	health = minf(100, health+3)
	mood = minf(100,mood+4)
	d.advance_minutes(90 if gym else 60)

func learn(d, library: bool) -> void:
	if degree >= FEES.size() or major < 0 or study >= 100: return
	study = mini(100,study+gain(d,24 if library else 14))
	d.advance_minutes(90 if library else 60)

func grant(d, index: int) -> void:
	if MAJORS[index] in abilities: return
	abilities.append(MAJORS[index])
	d._add_note("第%d天  获得专业能力 · %s" % [d.day,MAJORS[index]])

func graduate(d) -> void:
	if degree >= FEES.size() or major < 0 or study < 100 or d.cash < FEES[degree]: return
	d.cash -= FEES[degree]
	degree += 1
	grant(d,major)
	offers.append({"title":POSTS[major]+" · "+DEGREES[degree],"place":"校园招聘","minutes":240,
		"pay":240+degree*120,"cost":22,"skill":-1,"level":0})
	d._add_note("第%d天  通过考试，取得%s学历。校招开放 · %s" % [d.day,DEGREES[degree],POSTS[major]])
	major = -1
	study = 0
	d.advance_minutes(180)

func area(d) -> int:
	var best := 0
	for i in AREA.size():
		if d.phone.rental.can_live(i): best = maxi(best, AREA[i])
	return best

func cleanliness(_d) -> int:
	return roundi(hygiene)

func clean(d, level: int) -> bool:
	return CLOTHES[level]==0 or (d.item_prices.get(d.worn_outfit,0)>=CLOTHES[level] and dirty.get(d.worn_outfit,0)<CLEAN_DAYS[level])

func settle(d) -> void:
	var level := stage(d)
	var lines: Array[String] = []
	history.erase(d.day-2)
	if area(d)<RENT[level]:
		mood = maxf(0,mood-12)
		lines.append("住房不够宽敞，情绪 −12")
	if vehicle<level:
		mood = maxf(0,mood-10)
		lines.append("出行条件不足，情绪 −10")
	if not clean(d,level):
		for item in new_outfits:
			if d.item_prices.get(item,0)>=CLOTHES[level]:
				d._equip_outfit(item)
				lines.append("换上新衣 · "+item)
				break
	if not clean(d,level):
		var price: int = CLOTHES[level]
		var loan := maxi(0,price-d.cash)
		debt += loan
		d.cash += loan
		var name := "日常新装 · ¥%d" % price
		d.buy_item([name,"",price,"outfit",{"slot":"上衣","style":["","","tee","jacket","coat"][level],"color":["","","#6486af","#4a5968","#a77953"][level]}],1)
		d._equip_outfit(name)
		lines.append("自动购衣 ¥%d" % price + ("，新增网贷 ¥%d" % loan if loan else ""))
	new_outfits.clear()
	for piece in d.worn.values():
		dirty[piece] = dirty.get(piece,0)+1
	report = "第%d天夜间结算" % d.day + "  ·  " + ("健康 %.1f、情绪 %.1f" % [health,mood] if lines.is_empty() else " / ".join(lines))
	d._add_note(report)

func buy_vehicle(d, index: int) -> bool:
	if index!=vehicle+1 or index>=PRICES.size() or d.cash<PRICES[index]: return false
	d.cash -= PRICES[index]
	vehicle = index
	d._show_balance()
	return true
