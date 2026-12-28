extends RefCounted

# Display-only listings shared by the foam boards and their inspection panel.
const Progress = preload("player_progress.gd")
const Shops = preload("street_interactions.gd")
const BOOTHS := [
	{staff="MixueClerk", street="商贸街", jobs=[
		{title="茶饮店员", pay=145, start=10, end=18, health_cost=2, hygiene_cost=12, count=2, benefits="有餐补", requirement="持健康证，接受轮班"}]},
	{staff="ClothingClerk", street="商贸街", jobs=[
		{title="服装导购", pay=150, start=12, end=21, health_cost=1, hygiene_cost=8, count=1, benefits="有餐补", requirement="善于沟通，能上晚班"}]},
	{staff="WallacePromoter", street="商贸街", jobs=[
		{title="前台收银员", pay=145, start=10, end=18, health_cost=1, hygiene_cost=10, count=2, benefits="包午餐", requirement="持健康证，会操作收银机"},
		{title="后厨帮工", pay=160, start=15, end=23, health_cost=4, hygiene_cost=24, count=2, benefits="包晚餐", requirement="持健康证，接受晚班"}]},
	{staff="NoodleOwner", street="商贸街", jobs=[
		{title="后厨帮工", pay=155, start=7, end=15, health_cost=4, hygiene_cost=22, count=1, benefits="包两餐", requirement="持健康证，能上早班"}]},
	{staff="LaneGroceryOwner", street="东巷", jobs=[
		{title="理货员", pay=135, start=8, end=16, health_cost=3, hygiene_cost=16, count=1, benefits="包午餐", requirement="能搬运整箱饮料"}]},
	{staff="WenmingHotpotStaff", street="文明路", jobs=[
		{title="服务员", pay=150, start=14, end=22, health_cost=3, hygiene_cost=18, count=3, benefits="包晚餐", requirement="持健康证，能轮班"},
		{title="配菜员", pay=175, start=11, end=19, health_cost=4, hygiene_cost=23, count=2, benefits="包两餐", requirement="持健康证，有后厨经验"}]},
]

static func store_name(index: int) -> String:
	return Shops.PEOPLE[BOOTHS[index].staff].place

static func titles(index: int) -> String:
	var names := PackedStringArray()
	for job in BOOTHS[index].jobs:
		names.append(job.title)
	return "   ".join(names)

static func shift_costs(job: Dictionary) -> Array:
	var duration: int = (job.end - job.start) * 60
	return [job.health_cost, Progress.food_cost(duration), job.hygiene_cost]
