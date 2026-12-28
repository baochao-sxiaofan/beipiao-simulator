extends Control

const Phone = preload("res://street/street_phone.gd")
const People = preload("res://street/street_interactions.gd")
const Typeface = preload("res://scripts/typeface.gd")
const QIAO_OVERNIGHT_PICTURE = preload("res://street/cutscenes/qiao-ya-overnight-v5.png")

signal map_requested
signal rested
var progress := preload("player_progress.gd").new()
var panel := preload("player_panel.gd").new()
var stall_panel := preload("stall_panel.gd").new()
var recruitment_panel := preload("recruitment_panel.gd").new()
var site_panel := preload("site_panel.gd").new()
var shortcuts := HBoxContainer.new()
var panel_title: Label
var stamp := preload("mindset_stamp.gd").new()
var preview := preload("outfit_preview.gd").new()
var outfit_icons := preload("outfit_icons.gd").new()
var clothing_shop := preload("clothing_shop.gd").new()
var fitting := VBoxContainer.new()
var selected_item := ""
const Icons = preload("player_icons.gd")

signal talk_requested
signal dialogue_closed
signal time_changed(day: int, period: int)
signal outfit_changed(slot: String, spec: Dictionary)
signal food_eaten(item_name: String, restore: float)
signal hunger_shifted(delta_hunger: float)

const PAPER := Color("#10100f")
const INK := Color("#ffffff")
const MUTED := Color("#c9c6bf")
const ACCENT := Color("#ffda69")
const BORDER := Color("#474541")
const BAG_MAX_SIZE := Vector2(972, 708)
const BAG_SCREEN_MARGIN := 24.0
const STARTING_CASH := 1000
const PERIOD_NAMES: Array[String] = ["上午", "下午", "傍晚", "夜晚"]

var voice := AudioStreamPlayer.new()
var cash := STARTING_CASH
var day := 1
var period := 0
var minutes_of_day := 8.0 * 60.0

var purchases: Dictionary[String, int] = {"便携面包": 2, "矿泉水": 1}
var item_prices: Dictionary[String, int] = {}
var item_tags: Dictionary[String, String] = {"便携面包": "food", "矿泉水": "drink"}
var current_hunger_display := 80.0
var current_max_stamina_display := 105.0
var owned_outfits: Dictionary[String, Dictionary] = {}
const Clothing = preload("player_clothing.gd")
var clothing_slot := "上衣"
var worn := {"上衣":"","裤子":"旧长裤","鞋子":"旧皮鞋"}
var worn_outfit: String:
	get: return worn["上衣"]
var notes: Array[String] = ["带着 1000 元来到兴华。东巷住宿可日租或月租，建设北路工地 08:00—14:00 招工，门口有 12 元盒饭。按 M 查看地图。"]

# Player attribute hooks (for future cooking / trucking / software startup loops)
var cooking_level := 0
var driving_level := 0
var software_dev_level := 0

# NPC story progression states
var yang_drinks := 0
var yang_talked_jobs := false
var yang_talked_gf := false
var yang_startup_started := false

var qiao_visits := 0
var qiao_gifted_pending := false
var qiao_story_told := false
var qiao_gossip_idx := 0

var xu_visits := 0
var xu_overnights := 0
var xu_demolition_told := false

var chen_visits := 0
var chen_backstory_told := false
var chen_drank := false
var chen_truck_job := false

var met_in_story := {}
var shen_bought := false
var shen_wechat := false
var shen_dinner_done := false

var person: Dictionary = {}
var transitioning := false
var admitted := false
var qiao_overnight_walk: Callable
var rest_at_home: Callable
var editing_cash := false
var prompt: Button
var callout: PanelContainer
var callout_label: Label
var wallet: Button
var shade: ColorRect
var fade_veil: ColorRect
var fade_picture: TextureRect
var fade_label: Label
var dialogue: PanelContainer
var entrance: Tween
var paper_material := ShaderMaterial.new()
var bag: PanelContainer
var bag_scroll: ScrollContainer
var portrait: TextureRect
var speaker: Label
var location: Label
var line: Label
var balance: Label
var choice_scroll: ScrollContainer
var choices: VBoxContainer
var bag_body: VBoxContainer
var bag_tab := 0
var bag_tabs: HBoxContainer
var phone: Phone
var phone_button: Button
var friend_button: Button
var contact_key := ""
var text_scroll: ScrollContainer
var _bold_font := Typeface.at_weight(700)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	theme = _interaction_theme()
	prompt = _button("", talk_requested.emit)
	prompt.focus_mode = FOCUS_NONE
	prompt.theme = _interaction_theme()
	add_child(prompt)
	prompt.hide()

	callout = PanelContainer.new()
	callout.mouse_filter = MOUSE_FILTER_IGNORE
	callout.add_theme_stylebox_override("panel", _frame(Color(0.15, 0.13, 0.11, 0.90), ACCENT, Vector2(14, 7)))
	callout_label = _label("", 15, INK)
	callout.add_child(callout_label)
	add_child(callout)
	callout.hide()

	shortcuts.theme = _interaction_theme()
	shortcuts.add_theme_constant_override("separation",5)
	add_child(shortcuts)
	shortcuts.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	shortcuts.offset_left = -456
	shortcuts.offset_right = -40
	shortcuts.offset_top = 84
	shortcuts.offset_bottom = 126
	for entry in [["状态",open_status,"查看属性、升学、锻炼和生活需求"],["背包",toggle_bag,"物品与穿戴  B"],["地图",map_requested.emit,"展开地图  M"],["休息",end_day,"有住处可洗漱睡到 08:00，无住处露宿到明天 09:30"]]:
		var button := _button(entry[0],entry[1])
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 42
		button.focus_mode = FOCUS_NONE
		button.tooltip_text = entry[2]
		shortcuts.add_child(button)
	wallet = _button("", toggle_bag)
	wallet.focus_mode = FOCUS_NONE
	wallet.tooltip_text = "查看背包、穿搭与记事"
	add_child(wallet)
	wallet.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	wallet.offset_left = -456
	wallet.offset_right = -156
	wallet.offset_top = 34
	wallet.offset_bottom = 76
	_show_balance()

	phone_button = _button("P   手机", toggle_phone)
	phone_button.name = "PhoneButton"
	phone_button.focus_mode = FOCUS_NONE
	phone_button.tooltip_text = "We信、找工作、租房、学习与网购"
	phone_button.add_theme_stylebox_override("normal",_frame(Color("#222221"),Color("#56534d"),Vector2(14,6)))
	add_child(phone_button)
	phone_button.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	phone_button.offset_left = -146
	phone_button.offset_right = -40
	phone_button.offset_top = 34
	phone_button.offset_bottom = 76

	shade = ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.02, 0.36)
	shade.mouse_filter = MOUSE_FILTER_STOP
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.hide()

	_build_dialogue()
	add_child(outfit_icons)
	_build_bag()
	add_child(clothing_shop)
	clothing_shop.setup(self)
	clothing_shop.fit_to_screen(size)
	resized.connect(func(): clothing_shop.fit_to_screen(size))
	phone = Phone.new()
	phone.name = "StreetPhone"
	add_child(phone)
	shade.visibility_changed.connect(_sync_overlay)
	shade.gui_input.connect(_outside_phone)
	add_child(stall_panel)
	stall_panel.closed.connect(dismiss)
	add_child(recruitment_panel)
	recruitment_panel.closed.connect(dismiss)
	add_child(site_panel)
	site_panel.closed.connect(dismiss)
	_build_fade_veil()


func _sync_overlay() -> void:
	shortcuts.visible = not shade.visible
	phone_button.visible = not shade.visible
	wallet.visible = not shade.visible
	if shade.visible:
		callout.hide()
		prompt.hide()
	var hud := get_parent()
	if hud.has_method("show_movement_controls"):
		hud.show_movement_controls(not shade.visible)
		hud.minimap.visible = not shade.visible


func toggle_phone() -> void:
	if stall_panel.visible or site_panel.visible or recruitment_panel.visible or dialogue.visible or bag.visible or clothing_shop.visible or transitioning:
		return
	if phone.visible:
		dismiss()
		return
	shade.show()
	phone.show()
	phone.go_home()


func _outside_phone(event: InputEvent) -> void:
	if phone.visible and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		dismiss()


func is_open() -> bool:
	return stall_panel.visible or site_panel.visible or recruitment_panel.visible or dialogue.visible or bag.visible or clothing_shop.visible or phone.visible or transitioning


func period_name() -> String:
	return PERIOD_NAMES[clampi(period, 0, PERIOD_NAMES.size() - 1)]


func hour_of_day() -> float:
	return minutes_of_day / 60.0


func time_text() -> String:
	var total := int(floorf(minutes_of_day)) % 1440
	if total < 0:
		total += 1440
	return "%02d:%02d" % [int(total / 60), total % 60]


func _sync_period_from_clock() -> bool:
	var h := hour_of_day()
	var next_period := 3
	if h >= 6.0 and h < 12.0:
		next_period = 0
	elif h >= 12.0 and h < 17.5:
		next_period = 1
	elif h >= 17.5 and h < 20.0:
		next_period = 2
	var changed := next_period != period
	period = next_period
	return changed


func advance_minutes(delta_minutes: float, food_rate := 1.0) -> void:
	if delta_minutes <= 0.0:
		return
	var prev_min := int(floorf(minutes_of_day))
	var day_changed := false
	while delta_minutes > 0:
		var span := minf(delta_minutes,1440.0-minutes_of_day)
		progress.elapse(current_hunger_display,span,food_rate)
		current_hunger_display = maxf(0,current_hunger_display-progress.food_cost(span)*food_rate)
		hunger_shifted.emit(-progress.food_cost(span)*food_rate)
		minutes_of_day += span
		delta_minutes -= span
		if minutes_of_day >= 1440.0:
			minutes_of_day = 0
			_new_day()
			day_changed = true
	var period_changed := _sync_period_from_clock()
	if int(floorf(minutes_of_day)) != prev_min or day_changed or period_changed:
		_show_balance()
	if day_changed or period_changed:
		time_changed.emit(day, period)


func set_hour_for_test(target_hour: float, target_minute: float = 0.0) -> void:
	minutes_of_day = fposmod(target_hour * 60.0 + target_minute, 1440.0)
	_sync_period_from_clock()
	_show_balance()
	time_changed.emit(day, period)


func advance_period(steps: int = 1) -> void:
	for _i in range(steps):
		var target: float = [840,1080,1260,2010][period]
		advance_minutes(target-minutes_of_day)


func advance_to_next_morning() -> void:
	advance_minutes(1440.0-minutes_of_day+570.0)


func sync_vitals_display(hunger_val: float, max_stam_val: float) -> void:
	current_hunger_display = hunger_val
	current_max_stamina_display = max_stam_val


static func hunger_restore_for(item_name: String, tag: String, _price: int = 10) -> float:
	if tag == "drink": return 5.0
	for staple in ["饭","板面","拌面","拉面","泡面","杯面","炒粉","水饺","凉皮","煎饼","鸡蛋灌饼","手抓饼","三明治","面包","吐司","可颂","海盐卷","套餐","单人餐","全鸡","锅","双人席"]:
		if item_name.contains(staple): return 30.0
	return 10.0


static func is_open_at_hour(hour: float, open_h: float, close_h: float) -> bool:
	var h := fposmod(hour, 24.0)
	if close_h >= 24.0:
		return h >= open_h
	if close_h > open_h:
		return h >= open_h and h < close_h
	return h >= open_h or h < close_h


func is_profile_open(profile: Dictionary) -> bool:
	if not profile.has("open_hour") or not profile.has("close_hour"):
		return true
	return is_open_at_hour(hour_of_day(), float(profile.open_hour), float(profile.close_hour))


func show_prompt(who: String, screen_point: Vector2 = Vector2.ZERO, custom_text: String = "", tint: Color = Color.WHITE) -> void:
	if (who.is_empty() and custom_text.is_empty()) or is_open():
		prompt.hide()
		return
	prompt.self_modulate = tint
	prompt.text = custom_text if not custom_text.is_empty() else "E    与%s交谈" % who
	prompt.size = prompt.get_combined_minimum_size()
	var left := clampf(screen_point.x - prompt.size.x * 0.5, 12.0, size.x - prompt.size.x - 12.0)
	prompt.position = Vector2(left, maxf(12.0, screen_point.y - prompt.size.y))
	prompt.show()


func show_callout(message: String, screen_point: Vector2 = Vector2.ZERO) -> void:
	if message.is_empty() or is_open():
		callout.hide()
		return
	callout_label.text = message
	callout.size = callout.get_combined_minimum_size()
	var left := clampf(screen_point.x - callout.size.x * 0.5, 12.0, size.x - callout.size.x - 12.0)
	callout.position = Vector2(left, maxf(12.0, screen_point.y - callout.size.y))
	callout.show()


func service(title: String, place: String, message: String) -> void:
	talk_to({"name":title,"place":place,"id":"service","hello":message})
	_clear_options()
	line.text = message

func talk_to(profile: Dictionary) -> void:
	stall_panel.hide()
	recruitment_panel.hide()
	site_panel.hide()
	phone.hide()
	person = profile
	contact_key = ""
	for key in People.PEOPLE:
		if People.PEOPLE[key].id == profile.get("id", ""):
			contact_key = key
			break
	_refresh_friend_button()
	var has_portrait := person.has("portrait") and person.portrait != null
	portrait.visible = has_portrait
	portrait.texture = person.portrait if has_portrait else null
	speaker.text = String(person.name)
	var place_text := String(person.place)
	if person.has("role_hint"):
		location.text = "%s  ·  %s" % [place_text, String(person.role_hint)]
	else:
		location.text = place_text
	balance.visible = true
	bag.hide()
	clothing_shop.hide()
	prompt.hide()
	wallet.hide()
	shade.show()
	dialogue.show()
	_show_balance()
	if progress.hygiene < 60 and person.id!="service":
		friend_button.hide()
		_clear_options()
		line.text = "（对方皱了皱鼻子，往后退了一步。）身上全是汗味，回住处洗个澡、换身衣服再来聊吧。"
		if person.has("items") and is_profile_open(person):
			_option("只买东西",_generic_show_menu)
		_option("离开",dismiss)
		return
	_enter_npc_dialogue()


func can_add_friend(key: String) -> bool:
	if progress.hygiene<60: return false
	if not People.PEOPLE.has(key):
		return false
	match key:
		"MixueClerk": return yang_talked_jobs
		"NoodleOwner": return chen_backstory_told or chen_drank
		"VillageStreetWomanSalon": return qiao_story_told
		"VillageStreetWomanInn": return xu_overnights > 0
		"ClothingClerk": return shen_wechat or met_in_story.has(key)
		_: return met_in_story.has(key)


func _refresh_friend_button() -> void:
	friend_button.visible = not contact_key.is_empty() and is_profile_open(person)
	var added := phone.friends.has(contact_key)
	var locked := not can_add_friend(contact_key)
	friend_button.disabled = added or locked
	friend_button.text = "已添加" if added else "待相识" if locked else "＋ 加好友"
	friend_button.tooltip_text = "在 We信 中查看好友和消息"
	if locked:
		match contact_key:
			"MixueClerk": friend_button.tooltip_text = "点过三杯饮料后，聊聊他的求职经历"
			"NoodleOwner": friend_button.tooltip_text = "点过三次面后，听听陈哥的故事"
			"ClothingClerk": friend_button.tooltip_text = "穿上金燕服饰买的衣服再来聊聊"
			"VillageStreetWomanSalon", "VillageStreetWomanInn":
				friend_button.tooltip_text = "听她聊起自己的经历后可以添加"
			_: friend_button.tooltip_text = "先和对方聊两句"


func _add_contact() -> void:
	if phone.add_friend(contact_key):
		_refresh_friend_button()


func dismiss() -> void:
	if transitioning or admitted:
		return
	var had_dialogue := dialogue.visible or clothing_shop.visible or stall_panel.visible or site_panel.visible or recruitment_panel.visible
	stall_panel.hide()
	recruitment_panel.hide()
	site_panel.hide()
	editing_cash = false
	phone.hide()
	dialogue.hide()
	clothing_shop.hide()
	bag.hide()
	shade.hide()
	wallet.show()
	person = {}
	if had_dialogue:
		_clear_options()
		dialogue_closed.emit()


func _new_day() -> void:
	progress.settle(self)
	day += 1
	if transitioning:
		fade_label.text = progress.report

func end_day() -> void:
	if is_open(): return
	var rental := phone.rental
	if rental.active() or not rental.owned.is_empty():
		if rest_at_home.is_valid():
			var i: int = rental.unit if rental.active() else rental.owned[0]
			rest_at_home.call(rental.ROOMS[i].door)
		return
	_fade_transition("露宿一夜，没法洗澡换衣……",func():
		advance_to_next_morning()
		rested.emit()
	)

func open_status(tab := 5) -> void:
	if is_open(): return
	bag_tab = tab
	_open_panel()

func toggle_bag() -> void:
	if bag_tab>=5: bag_tab = 0
	_open_panel()

func _open_panel() -> void:
	if stall_panel.visible or site_panel.visible or recruitment_panel.visible or dialogue.visible or clothing_shop.visible or phone.visible or transitioning:
		return
	if bag.visible:
		dismiss()
		return
	prompt.hide()
	_show_balance()
	_rebuild_bag_contents()
	bag_scroll.scroll_vertical = 0
	wallet.hide()
	shade.show()
	bag.show()


func _animate_dialogue() -> void:
	if entrance:
		entrance.kill()
	if not dialogue.visible:
		shade.modulate.a = 1.0
		return
	dialogue.offset_top = 4
	dialogue.offset_bottom = 496
	shade.modulate.a = 0.0
	entrance = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	entrance.tween_property(dialogue, "offset_top", -536.0, 0.36)
	entrance.tween_property(dialogue, "offset_bottom", -44.0, 0.36)
	entrance.tween_property(shade, "modulate:a", 1.0, 0.28)


func _build_dialogue() -> void:
	dialogue = PanelContainer.new()
	add_child(dialogue)
	dialogue.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	dialogue.offset_left = -504
	dialogue.offset_right = 504
	dialogue.offset_top = -536
	dialogue.offset_bottom = -44
	dialogue.hide()
	dialogue.visibility_changed.connect(_animate_dialogue)
	add_child(voice)
	dialogue.hidden.connect(voice.stop)
	dialogue.theme = _interaction_theme()
	_paper_frame(dialogue,paper_material)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	dialogue.add_child(columns)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(256, 336)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	columns.add_child(portrait)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	columns.add_child(body)
	var heading := HBoxContainer.new()
	body.add_child(heading)
	speaker = _label("", 28, Color.WHITE, true)
	speaker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(speaker)
	balance = _label("", 15, Color("#ffda69"))
	heading.add_child(balance)
	heading.add_theme_constant_override("separation",12)
	friend_button = _button("＋ 加好友",_add_contact)
	heading.add_child(friend_button)
	var close := _button("结束",dismiss)
	heading.add_child(close)
	_show_balance()
	location = _label("", 14, Color("#c9c6bf"))
	body.add_child(location)

	body.add_child(HSeparator.new())
	text_scroll = ScrollContainer.new()
	text_scroll.custom_minimum_size = Vector2(0, 85)
	text_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(text_scroll)

	line = _label("", 20, Color.WHITE)
	line.add_theme_constant_override("line_spacing",5)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_scroll.add_child(line)

	choice_scroll = ScrollContainer.new()
	choice_scroll.custom_minimum_size = Vector2(0, 84)
	choice_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	choice_scroll.follow_focus = true
	body.add_child(choice_scroll)

	choices = VBoxContainer.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation", 6)
	choice_scroll.add_child(choices)
	body.add_child(_label("↑↓ 选择    Enter 确认    Esc 关闭", 13, Color("#c9c6bf")))


func _paper_frame(surface: PanelContainer, paper_shader: ShaderMaterial) -> void:
	var padding := Vector2(39, 34)
	var blank := StyleBoxEmpty.new()
	blank.content_margin_left = padding.x
	blank.content_margin_right = padding.x
	blank.content_margin_top = padding.y
	blank.content_margin_bottom = padding.y
	surface.add_theme_stylebox_override("panel", blank)
	var backing := Control.new()
	backing.mouse_filter = MOUSE_FILTER_IGNORE
	surface.add_child(backing)
	var paper := ColorRect.new()
	paper.mouse_filter = MOUSE_FILTER_IGNORE
	backing.add_child(paper)
	paper.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	paper.offset_left = -padding.x
	paper.offset_top = -padding.y
	paper.offset_right = padding.x
	paper.offset_bottom = padding.y
	paper_shader.shader = preload("res://street/dialogue_paper.gdshader")
	paper.material = paper_shader
	paper.resized.connect(func(): paper_shader.set_shader_parameter("extent", paper.size))

func _build_bag() -> void:
	bag = PanelContainer.new()
	add_child(bag)
	_paper_frame(bag,ShaderMaterial.new())
	bag.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	resized.connect(_fit_bag_to_screen)
	_fit_bag_to_screen()
	bag.hide()

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	bag.add_child(layout)
	var heading := HBoxContainer.new()
	layout.add_child(heading)
	var title := _label("随身背包", 27, INK, true)
	panel_title = title
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	stamp.custom_minimum_size = Vector2(164,50)
	stamp.tooltip_text = "当前心态"
	heading.add_child(stamp)
	var close_button := _button("关闭", dismiss)
	close_button.tooltip_text = "Esc / B"
	heading.add_child(close_button)
	bag_tabs = HBoxContainer.new()
	bag_tabs.add_theme_constant_override("separation",8)
	layout.add_child(bag_tabs)
	var tabs := ["物品", "衣橱", "技能", "记事", "时间","属性","升学","锻炼","生活需求"]
	for i in tabs.size():
		var button := _button(tabs[i], _switch_tab.bind(i))
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 42
		bag_tabs.add_child(button)
	layout.add_child(HSeparator.new())

	bag_scroll = ScrollContainer.new()
	bag_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bag_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bag_scroll.follow_focus = true
	var split := HBoxContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation",24)
	layout.add_child(split)
	split.add_child(fitting)
	fitting.custom_minimum_size.x = 278
	var stage := PanelContainer.new()
	stage.size_flags_vertical = SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel",_frame(Color("#242321"),BORDER,Vector2(6,4)))
	fitting.add_child(stage)
	stage.add_child(preview)
	outfit_changed.connect(preview.model.equip_piece)
	var hint := _label("‹    拖动旋转    ›",15,MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fitting.add_child(hint)
	bag_scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(bag_scroll)
	bag_body = VBoxContainer.new()
	bag_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bag_body.add_theme_constant_override("separation", 8)
	bag_scroll.add_child(bag_body)


func _fit_bag_to_screen() -> void:
	var available := size - Vector2.ONE * (BAG_SCREEN_MARGIN * 2.0)
	var half_size := available.clamp(Vector2.ZERO, BAG_MAX_SIZE) * 0.5
	bag.offset_left = -half_size.x
	bag.offset_right = half_size.x
	bag.offset_top = -half_size.y
	bag.offset_bottom = half_size.y


func _build_fade_veil() -> void:
	fade_veil = ColorRect.new()
	fade_veil.color = Color(0.04, 0.035, 0.03, 0.0)
	fade_veil.mouse_filter = MOUSE_FILTER_STOP
	fade_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fade_veil)
	fade_picture = TextureRect.new()
	fade_picture.mouse_filter = MOUSE_FILTER_IGNORE
	fade_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fade_veil.add_child(fade_picture)
	fade_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_label = _label("", 22, INK)
	fade_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fade_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fade_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_veil.add_child(fade_label)
	fade_veil.hide()


func _switch_tab(index: int) -> void:
	selected_item = worn_outfit if index==1 else ""
	bag_tab = index
	bag_scroll.scroll_vertical = 0
	_rebuild_bag_contents()


func _bag_card() -> HBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",_frame(Color("#212120"),BORDER,Vector2(16,13)))
	bag_body.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	card.add_child(row)
	return row


func _rebuild_bag_contents() -> void:
	for child in bag_body.get_children():
		bag_body.remove_child(child)
		child.queue_free()
	fitting.visible = bag_tab in [0,1]
	stamp.visible = bag_tab>=5
	stamp.title = progress.STAGES[progress.stage(self)]
	panel_title.text = "角色状态" if bag_tab>=5 else "随身背包"
	for i in bag_tabs.get_child_count():
		var button := bag_tabs.get_child(i) as Button
		button.visible = (i>=5)==(bag_tab>=5)
		button.add_theme_color_override("font_color",ACCENT if i == bag_tab else MUTED)
		button.add_theme_stylebox_override("normal",_frame(Color("#393325") if i==bag_tab else PAPER,
			ACCENT if i==bag_tab else BORDER,Vector2(10,6)))
	var header := HFlowContainer.new()
	header.add_theme_constant_override("h_separation", 8)
	bag_body.add_child(header)
	var date_lbl := _label("第 %d 天 · %s  %s" % [day, period_name(), time_text()], 18, INK, true)
	date_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(date_lbl)
	if editing_cash and bag_tab==4:
		var input := LineEdit.new()
		input.text = str(cash)
		input.custom_minimum_size = Vector2(104, 30)
		input.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		input.select_all_on_focus = true
		input.placeholder_text = "输入金额"
		input.text_submitted.connect(_commit_cash_edit)
		input.focus_exited.connect(func() -> void:
			if editing_cash:
				_commit_cash_edit(input.text)
		)
		header.add_child(input)
		input.call_deferred(&"grab_focus")
		input.call_deferred(&"select_all")
	elif bag_tab==4 and OS.is_debug_build():
		var cash_btn := _button("现金 ¥%d" % cash, _start_cash_edit)
		cash_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		cash_btn.custom_minimum_size.x = 112
		cash_btn.tooltip_text = "开发测试：点击直接修改现金"
		cash_btn.add_theme_color_override("font_color", ACCENT)
		header.add_child(cash_btn)
	else:
		header.add_child(_label("¥ %d" % cash,20,ACCENT,true))
	if bag_tab>=5:
		panel.draw(self,bag_tab)
		return
	match bag_tab:
		0,1: _bag_items()
		2:
			for course in Phone.COURSES:
				var row := _bag_card()
				var title := _label(course.name,18,INK,true)
				title.size_flags_horizontal = SIZE_EXPAND_FILL
				row.add_child(title)
				row.add_child(_label("等级   %d" % get(course.field),17,ACCENT,true))
			bag_body.add_child(_button("打开手机学习",_study_on_phone))
		3:
			if notes.is_empty():
				_add_bag_text("完成工作、上课或认识新朋友后，可以在这里回顾经历。",16,MUTED)
			for i in range(notes.size()-1,-1,-1):
				var note := _label(notes[i],16,INK)
				note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				note.size_flags_horizontal = SIZE_EXPAND_FILL
				_bag_card().add_child(note)
		4: _bag_time()


func _open_jobs() -> void:
	dismiss()
	toggle_phone()
	phone.show_tab(Phone.Section.JOBS)

func _toggle_gear(item: String) -> void:
	progress.gear = "" if progress.gear==item else item
	_rebuild_bag_contents()

func _wash(item: String) -> void:
	progress.dirty[item] = 0
	advance_minutes(30)
	_rebuild_bag_contents()

func _study_on_phone() -> void:
	dismiss()
	toggle_phone()
	phone.show_tab(Phone.Section.STUDY)


func _item_icon(item: String, tag: String) -> Texture2D:
	if tag=="outfit":
		var spec: Dictionary = owned_outfits.get(item,{})
		var default_idx := Clothing.DEFAULTS.find(item)
		var slot: String = String(spec.get("slot",Clothing.SLOTS[default_idx] if default_idx>=0 else clothing_slot))
		return outfit_icons.icon_for(slot,spec)
	for stock in Phone.Store.STOCK.values():
		for product in stock:
			if product[0]==item: return product[6]
	if item=="便携面包": return Icons.icon("bread")
	if item=="矿泉水": return Icons.icon("water")
	return Icons.icon(tag)

func _select_item(item: String) -> void:
	selected_item = item
	if bag_tab==1 and item!=worn[clothing_slot]:
		_equip_outfit(item)
	_rebuild_bag_contents()

func _show_clothing(slot: String) -> void:
	clothing_slot = slot
	_rebuild_bag_contents()

func _bag_items() -> void:
	var wardrobe := bag_tab==1
	var items: Array[String] = []
	if wardrobe:
		items.append(Clothing.DEFAULTS[Clothing.SLOTS.find(clothing_slot)])
	for item: String in purchases:
		if purchases[item]<=0: continue
		if wardrobe:
			if owned_outfits.get(item,{}).get("slot","")==clothing_slot: items.append(item)
		elif item_tags.get(item,"")!="outfit":
			items.append(item)
	if wardrobe:
		selected_item = worn[clothing_slot]
		var tabs := HBoxContainer.new()
		tabs.add_theme_constant_override("separation",8)
		bag_body.add_child(tabs)
		for slot in Clothing.SLOTS:
			var tab := _button(slot,_show_clothing.bind(slot))
			tab.size_flags_horizontal = SIZE_EXPAND_FILL
			tab.tooltip_text = worn[slot] if worn[slot] else "自带旧衣"
			if slot==clothing_slot: tab.add_theme_color_override("font_color",ACCENT)
			tabs.add_child(tab)
	else:
		if selected_item not in items: selected_item = items.front() if items else ""
		_add_bag_text("穿着   %s  ·  %s  ·  %s" % [worn_outfit if worn_outfit else "自带旧衣",worn["裤子"],worn["鞋子"]],16,MUTED)
		_add_bag_text("装备   %s      出行   %s" % [progress.gear if progress.gear else "未佩戴",progress.VEHICLES[progress.vehicle]],16,MUTED)
	if items:
		var detail := _bag_card()
		var item := selected_item
		var tag: String = "outfit" if wardrobe else item_tags.get(item,"")
		var title := _label(item if item else "自带旧衣",18,INK,true)
		title.size_flags_horizontal = SIZE_EXPAND_FILL
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		detail.add_child(title)
		if wardrobe:
			var days: int = progress.dirty.get(item,0)
			detail.add_child(_label("已穿 %d 天" % days,15,MUTED))
			if days: detail.add_child(_button("洗衣 30 分钟",_wash.bind(item)))
			detail.add_child(_label("已穿戴",16,ACCENT))
		elif tag in ["food","drink"]:
			var restore := hunger_restore_for(item,tag,item_prices.get(item,10))
			detail.add_child(_label("饱食 +%d" % roundi(restore),16,ACCENT))
			detail.add_child(_button("饮用" if tag=="drink" else "食用",_eat_item_from_bag.bind(item,tag,restore)))
		elif tag in ["digital","phone","equipment"]:
			detail.add_child(_button("卸下" if progress.gear==item else "装备",_toggle_gear.bind(item)))
		else:
			detail.add_child(_label("随身物品",16,MUTED))
	else:
		_add_bag_text("背包空了，去街边买点吃的吧。",16,MUTED)
	var grid := HFlowContainer.new()
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	bag_body.add_child(grid)
	for i in maxi(18,items.size()):
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(88,88)
		grid.add_child(slot)
		var empty := i>=items.size()
		var item := "" if empty else items[i]
		var active := not empty and item==selected_item
		var frame := _frame(Color("#302b20" if active else ("#171716" if empty else "#232322")),ACCENT if active else BORDER,Vector2.ZERO)
		frame.set_corner_radius_all(3)
		frame.set_border_width_all(2 if active else 1)
		slot.add_theme_stylebox_override("disabled" if empty else "normal",frame)
		slot.disabled = empty
		if empty: continue
		slot.tooltip_text = (item if item else "自带旧衣")+(" · 点击换装" if wardrobe else "")
		slot.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		slot.pressed.connect(_select_item.bind(item))
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = _item_icon(item,"outfit" if wardrobe else item_tags.get(item,""))
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		icon.position = Vector2(9,5) if wardrobe else Vector2(12,8)
		icon.size = Vector2(70,60) if wardrobe else Vector2(64,64)
		slot.add_child(icon)
		var equipped: bool = item==worn[clothing_slot] if wardrobe else item==progress.gear
		var badge := _label("已穿戴" if equipped and wardrobe else ("已装备" if equipped else "×%d" % purchases.get(item,1)),13,ACCENT if equipped else INK,true)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge.position = Vector2(4,65)
		badge.size = Vector2(78,18)
		slot.add_child(badge)
	if wardrobe: _add_bag_text("点击衣物即可换装，拖动左侧人物查看背面。",14,MUTED)


func _bag_time() -> void:
	bag_body.add_child(_button("休息一小时",_bag_advance_hour))
	if not OS.is_debug_build():
		return
	_add_bag_text("开发调试    ·    快速调整营业时间或点击现金修改金额",14,MUTED)
	var time_row := HFlowContainer.new()
	time_row.add_theme_constant_override("h_separation", 6)
	time_row.add_theme_constant_override("v_separation", 6)
	bag_body.add_child(time_row)
	for preset: Array in [["09:58", 9.0, 58.0], ["11:58", 11.0, 58.0], ["20:58", 20.0, 58.0], ["21:58", 21.0, 58.0], ["23:58", 23.0, 58.0], ["01:58", 1.0, 58.0]]:
		var pb := _button(String(preset[0]), _bag_jump_time.bind(float(preset[1]), float(preset[2])))
		pb.tooltip_text = "开发测试：调至开关门前两分钟"
		time_row.add_child(pb)


func _add_bag_text(text: String, font_size: int, color: Color) -> void:
	var label := _label(text, font_size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bag_body.add_child(label)


func _bag_advance_hour() -> void:
	advance_minutes(60.0)
	_rebuild_bag_contents()


func _eat_item_from_bag(item_name: String, _tag: String, restore: float) -> void:
	var count: int = purchases.get(item_name, 0)
	if count <= 0:
		return
	purchases[item_name] = count - 1
	if purchases[item_name] <= 0:
		purchases.erase(item_name)
	food_eaten.emit(item_name, restore)
	_rebuild_bag_contents()


func _bag_jump_time(h: float, m: float) -> void:
	set_hour_for_test(h, m)
	_rebuild_bag_contents()


func _start_cash_edit() -> void:
	editing_cash = true
	_rebuild_bag_contents()


func _commit_cash_edit(raw_text: String) -> void:
	editing_cash = false
	var cleaned := raw_text.strip_edges()
	if cleaned.is_valid_int():
		cash = maxi(0, cleaned.to_int())
	_show_balance()
	if bag.visible:
		_rebuild_bag_contents()


func _equip_outfit_from_bag(item_name: String) -> void:
	_equip_outfit(item_name)
	_rebuild_bag_contents()


func _equip_outfit(item_name: String) -> void:
	var index := Clothing.DEFAULTS.find(item_name)
	if index<0 and not owned_outfits.has(item_name): return
	var spec: Dictionary = owned_outfits.get(item_name,{})
	var slot: String = Clothing.SLOTS[index] if index>=0 else spec.slot
	worn[slot] = item_name
	outfit_changed.emit(slot,spec)


func outfit_specs() -> Dictionary:
	var result := {}
	for slot in worn:
		if owned_outfits.has(worn[slot]): result[slot] = owned_outfits[worn[slot]]
	return result


func _add_note(text: String) -> void:
	if not notes.has(text):
		notes.append(text)


func _find_first_drink_in_bag() -> String:
	for item_name: String in purchases:
		if purchases[item_name] > 0 and item_tags.get(item_name, "") == "drink":
			return item_name
	return ""


func _consume_item(item_name: String) -> bool:
	var count: int = purchases.get(item_name, 0)
	if count <= 0:
		return false
	purchases[item_name] = count - 1
	if purchases[item_name] <= 0:
		purchases.erase(item_name)
	return true


func _fade_transition(caption: String, next_step: Callable, picture: Texture2D = null) -> void:
	transitioning = true
	dialogue.hide()
	fade_label.text = caption
	fade_veil.color = Color(0.04, 0.035, 0.03, 0.0)
	fade_picture.texture = picture
	fade_picture.modulate.a = 0.0
	fade_label.modulate.a = 0.0
	fade_veil.show()
	var tween := create_tween()
	var start_day := day
	var fade_in := 0.36 if picture != null else 0.28
	tween.tween_property(fade_veil, "color:a", 1.0, fade_in)
	if picture != null:
		tween.parallel().tween_property(fade_picture, "modulate:a", 1.0, fade_in)
		tween.tween_interval(1.8)
		tween.tween_property(fade_picture, "modulate:a", 0.0, 0.32)
		tween.tween_property(fade_label, "modulate:a", 1.0, 0.25)
	else:
		tween.parallel().tween_property(fade_label, "modulate:a", 1.0, 0.25)
	tween.tween_interval(0.55)
	tween.tween_callback(func() -> void:
		next_step.call()
		if day != start_day:
			tween.pause()
			await get_tree().create_timer(1.7).timeout
			if tween.is_valid(): tween.play()
	)
	tween.tween_property(fade_label, "modulate:a", 0.0, 0.22)
	tween.parallel().tween_property(fade_veil, "color:a", 0.0, 0.28)
	tween.tween_callback(func() -> void:
		fade_veil.hide()
		fade_picture.texture = null
		transitioning = false
	)


# ---------------------------------------------------------------------------
# Entry dispatcher for NPCs
# ---------------------------------------------------------------------------

func _enter_npc_dialogue() -> void:
	if not is_profile_open(person):
		_generic_greeting()
		return
	var npc_id := String(person.get("id", ""))
	match npc_id:
		"yang_ziwen":
			_yang_entry()
		"qiao_ya":
			_qiao_entry()
		"xu_zixuan":
			_xu_entry()
		"chen_guanglin":
			_chen_entry()
		"shen_qinghe":
			_shen_entry()
		_:
			_generic_greeting()


# ---------------------------------------------------------------------------
# 1. 杨子文（21岁 · 蜜雪冰城兼职 · 省城一本软件工程大三）
# ---------------------------------------------------------------------------

func _yang_entry() -> void:
	_clear_options()
	if yang_drinks == 0:
		# First time: direct clerk line + menu immediately
		_say("entry", "欢迎光临蜜雪冰城，想要点什么？")
		_add_item_menu_options(_yang_after_buy)
		_option("算了，先不买了", dismiss)
		_focus_first()
		return
	if yang_drinks < 3:
		_say("entry", "欢迎光临蜜雪冰城，想要点什么？")
	else:
		_say("regular", "来了？今天喝点啥？这会儿店里刚好没什么人。")
	_option("点饮料", _yang_show_menu)
	if yang_drinks >= 3 and not yang_talked_jobs:
		_option("“看着像大学生，假期回来兼职吗？”", _yang_stage1_part1)
	elif yang_talked_jobs:
		if not yang_talked_gf:
			_option("“女朋友那边能理解吗？”", _yang_stage1_gf)
		else:
			_option("随便聊两句", _yang_casual_chat)
		if software_dev_level >= 3 and not yang_startup_started:
			_option("“别干兼职了，拉上你室友跟我一起做工作室吧。”", _yang_startup_trigger)
	_option("离开", dismiss)
	_focus_first()


func _yang_show_menu() -> void:
	_clear_options()
	_say("entry", "欢迎光临蜜雪冰城，想要点什么？")
	_add_item_menu_options(_yang_after_buy)
	_option("返回", _yang_entry)
	_focus_first()


func _yang_after_buy(item: Array) -> void:
	var item_name := String(item[0])
	var price := int(item[2])
	yang_drinks += 1
	_clear_options()
	_say("buy_" + item_name, "好的，%s一共 %d 块。拿好慢走。" % [item_name, price])
	if yang_drinks >= 3 and not yang_talked_jobs:
		_option("“看着像大学生，假期回来兼职吗？”", _yang_stage1_part1)
	_option("再点一杯", _yang_show_menu)
	_option("离开", dismiss)
	_focus_first()


func _yang_stage1_part1() -> void:
	_clear_options()
	_say("stage1_part1", "“嗯呢，大三了，在家闲着也是闲着，出来干兼职了。我们学软件工程的，今年找工作可难了。”")
	_option("“你们学软件的大学生找工作也难？”", _yang_stage1_part2)
	_option("“行，那你先忙。”", dismiss)
	_focus_first()


func _yang_stage1_part2() -> void:
	yang_talked_jobs = true
	_refresh_friend_button()
	_add_note("杨子文：省城一本软件工程大三，住兴华小区，假期在蜜雪冰城兼职，正为找工作发愁。")
	_clear_options()
	_say("stage1_part2", "“别提了，回家投了快两百份简历，一共也没接到几份面试。\n我爸妈就住后面兴华小区，天天在家念叨‘你一个重点本科怎么连班都上不了，不行回家考个事业编’。他们压根不懂现在外面行情什么样。”")
	_option("“女朋友那边能理解吗？”", _yang_stage1_gf)
	_option("“慢慢来吧，行情不好也不是你一个人的问题。”", _yang_stage1_end)
	_focus_first()


func _yang_stage1_gf() -> void:
	yang_talked_gf = true
	_clear_options()
	_say("stage1_gf", "“前两天刚为这事拌了嘴。她家里催着定毕业后的去向，问我到底留省城还是回县城，我自己都没谱，也没法怪她。算了，不说这些了，你还要点别的吗？”")
	_option("点饮料", _yang_show_menu)
	_option("先走了", dismiss)
	_focus_first()


func _yang_stage1_end() -> void:
	_clear_options()
	_say("stage1_end", "“谢了哥们，也就跟你顺嘴倒两句苦水，回家跟他们说半天也说不通。来，杯子拿好。”")
	_option("离开", dismiss)
	_focus_first()


func _yang_casual_chat() -> void:
	_clear_options()
	_say("casual_chat", "“昨天晚上又跟宿舍那俩哥们连麦写代码写到两点，我们平时自己捣鼓点小软件和小游戏。要是以后真有靠谱的门路，谁愿意老在这摇柠檬水啊。”")
	_option("点饮料", _yang_show_menu)
	_option("离开", dismiss)
	_focus_first()


func _yang_startup_trigger() -> void:
	yang_startup_started = true
	progress.grant(self,2)
	_add_note("杨子文创业线已触发：约定拉上室友成立软件/游戏工作室。")
	_clear_options()
	_say("startup_trigger", "“你是认真的？……行！反正最差也就是回去考编，我今晚就给宿舍那俩写后端和做美术的哥们打电话，咱们把工作室搭起来干！”")
	_option("回头细聊", dismiss)
	_focus_first()


# ---------------------------------------------------------------------------
# 2. 乔雅（19岁 · 东巷站街小妹 · 本地职高肄业 · 快餐300 / 包夜800）
# ---------------------------------------------------------------------------

func _qiao_entry() -> void:
	_clear_options()
	if qiao_visits == 0:
		_say("entry", "“玩不玩啊？快餐三百，包夜八百。”")
	elif qiao_gifted_pending:
		_say("gifted", "“怎么，喝完还站在外头？快餐三百，包夜八百，进来不？”")
	elif not qiao_story_told:
		_say("return", "“又来啦？快餐三百，包夜八百。”")
	else:
		_say("friend", "“哟，今天又晃到东巷来了？快餐三百，包夜八百，或者站这儿歇会儿？”")

	var drink_name := _find_first_drink_in_bag()
	if qiao_visits >= 1 and not qiao_gifted_pending and not drink_name.is_empty():
		_option("递给她一杯%s" % drink_name, _qiao_give_drink.bind(drink_name))

	var quick_btn := _option("快餐", _qiao_service.bind(300, false), "¥300")
	quick_btn.disabled = cash < 300
	var night_btn := _option("包夜", _qiao_service.bind(800, true), "¥800")
	night_btn.disabled = cash < 800

	if qiao_story_told:
		_option("在街边聊两句", _qiao_gossip_chat)

	if qiao_visits == 0:
		_option("“不好意思，只是路过。”", _qiao_decline_first)
	else:
		_option("先走了", dismiss)
	_focus_first()


func _qiao_decline_first() -> void:
	_clear_options()
	_say("decline_first", "“切，假正经。”")
	_option("离开", dismiss)
	_focus_first()


func _qiao_give_drink(drink_name: String) -> void:
	if not _consume_item(drink_name):
		_qiao_entry()
		return
	qiao_gifted_pending = true
	_clear_options()
	_say("give_drink", "“哟？带给我的？不过说好还是不讲价啊。”")
	var quick_btn := _option("快餐", _qiao_service.bind(300, false), "¥300")
	quick_btn.disabled = cash < 300
	var night_btn := _option("包夜", _qiao_service.bind(800, true), "¥800")
	night_btn.disabled = cash < 800
	_option("改天再来", dismiss)
	_focus_first()


func _qiao_service(price: int, overnight: bool) -> void:
	if cash < price:
		_qiao_entry()
		return
	cash -= price
	var was_first := qiao_visits == 0
	var had_gift := qiao_gifted_pending
	qiao_visits += 1
	qiao_gifted_pending = false
	_show_balance()
	var caption := "次日清晨……" if overnight else "过了一会儿……"
	var picture: Texture2D = QIAO_OVERNIGHT_PICTURE if overnight else null
	var leave_shop := Callable()
	if overnight and qiao_overnight_walk.is_valid():
		transitioning = true
		dialogue.hide()
		shade.hide()
		leave_shop = await qiao_overnight_walk.call()
	var finish := func() -> void:
		if leave_shop.is_valid():
			leave_shop.call()
		if overnight:
			advance_to_next_morning()
		else:
			advance_period(1)
		if was_first:
			# First time: directly walk out, no extra dialogue
			dialogue.hide()
			shade.hide()
			wallet.show()
			person = {}
			_clear_options()
			dialogue_closed.emit()
		elif had_gift and not qiao_story_told:
			qiao_story_told = true
			_refresh_friend_button()
			_add_note("乔雅提到：东巷头上最近总有几伙人神神秘秘的，不知道在做什么见不得人的事。")
			dialogue.show()
			_clear_options()
			_say("story", "（从屋里出来，她靠在街边墙根拧开饮料喝了一口）\n“我以前在县城念职高，小时候我爸妈就各过各的，我从小跟我爷住。前两年我爷没了，我就懒得上学了。之前去过奶茶店、饭馆端盘子，一个月给两千二还天天挨老板娘骂；后来去 KTV 陪酒，被那帮喝醉的社会哥折腾得胃出血……算了，还不如自己在东巷这边舒服。\n我跟你说，东巷头上最近总有几伙人神神秘秘的，不知道做些什么见不得人的事情呢。”")
			_option("“你一个人住这儿也注意点安全。”", _qiao_after_story)
			_option("先走了", dismiss)
			_focus_first()
		else:
			dialogue.show()
			_clear_options()
			_say("farewell", "“行啦，慢走啊。下次路过要是有顺手的冰饮料记得给我带一杯。”")
			_option("离开", dismiss)
			_focus_first()
	_fade_transition(caption, finish, picture)


func _qiao_after_story() -> void:
	_clear_options()
	_say("after_story", "“放心吧，这片儿谁有几斤几两我心里有数。走了啊，天也不早了。”")
	_option("离开", dismiss)
	_focus_first()


func _qiao_gossip_chat() -> void:
	var gossips: Array[String] = [
		"“前两天台球厅那几个纹花臂的在这边晃悠，看着挺唬人，其实一个个欠网贷催收电话响个不停，昨晚在小旅馆门口差点跟人打起来。”",
		"“东巷北头老往电线杆上贴收二手空调小广告那个胖子，听人说私底下也在倒腾来路不明的电瓶车，你停车可得锁好。”",
		"“其实我也在琢磨，攒点钱去市里学个美甲或者美容，搬出这黑屋子。以后找不找对象？算了吧，小地方嘴碎，我自己心里也过不去那道坎。先把眼前能挣到手的钱攒稳再说呗。”",
	]
	var index := qiao_gossip_idx % gossips.size()
	qiao_gossip_idx += 1
	_clear_options()
	_say("gossip_%d" % index, gossips[index])
	_option("返回", _qiao_entry)
	_option("离开", dismiss)
	_focus_first()


# ---------------------------------------------------------------------------
# 3. 许梓萱（35岁 · 东巷站街女 · 单次200 / 光顾两次后包夜500）
# ---------------------------------------------------------------------------

func _xu_entry() -> void:
	_clear_options()
	if xu_visits == 0:
		line.text = "“进屋吗？两百一次。不议价，不赊账，进门先转钱。”"
	elif xu_visits == 1:
		line.text = "“来了？还是老规矩，两百一次。”"
	else:
		line.text = "“来了？两百一次，要是想待一宿，五百包夜。”"

	var single_btn := _option("单次", _xu_service.bind(200, false), "¥200")
	single_btn.disabled = cash < 200
	if xu_visits >= 2:
		var night_btn := _option("包夜", _xu_service.bind(500, true), "¥500")
		night_btn.disabled = cash < 500
	_option("打扰了，先走了", dismiss)
	_focus_first()


func _xu_service(price: int, overnight: bool) -> void:
	if cash < price:
		_xu_entry()
		return
	cash -= price
	if overnight:
		xu_overnights += 1
	else:
		xu_visits += 1
	_show_balance()
	var caption := "夜深了，东巷渐渐安静下来……" if overnight else "过了一会儿……"
	_fade_transition(caption, func() -> void:
		if overnight:
			advance_to_next_morning()
		else:
			advance_period(1)
		dialogue.show()
		_clear_options()
		if not overnight:
			if xu_visits == 1:
				line.text = "“好了。门外台阶滑，慢点走。”"
			elif xu_visits == 2:
				line.text = "“你倒挺稳当，不闹腾也不瞎问。以后要是晚上没地方去，五百可以包夜——不过得提前说好，喝得烂醉过来可不行。”"
			else:
				line.text = "“行，天晚了早点回去吧。”"
		else:
			if xu_overnights == 1:
				_refresh_friend_button()
				_add_note("许梓萱提到：商贸街东头那家铺面老板娘儿子在省城买房缺首付，下月底想低价转租，不走中介。")
				line.text = "（夜里闲聊时，她提起自己农村初中毕业就外出打工，二十岁嫁给工友，对方后来赌博家暴，几年前离了婚才一个人来东巷租房。）\n“我前几天听说，商贸街东头那家杂货/小吃铺老板娘儿子在省城买房缺首付，下个月底就想把店低价转出去，不走中介，能省一大笔转让费。”"
			elif xu_overnights == 2:
				xu_demolition_told = true
				_add_note("许梓萱提到：南边旧五金厂连着东巷平房区周边几排老平房，明后年可能划进片区改造。")
				line.text = "“别看东巷平房区现在破，城建那边有人酒后漏了嘴，南边旧五金厂连着周边几排老平房，明后年八成要划进片区改造——谁要能提前把那片的长期租约或小门面拿稳了，回头赔一笔够普通人干十年。”"
			else:
				line.text = "“我没想过再嫁人，也不想去瞒着哪个老实人过日子。吃过婚姻的苦，往后攒够本钱在白天开间小铺子，干干净净养活自己，就已经是我能想到最好的日子了。”"
		_option("离开", dismiss)
		_focus_first()
	)


# ---------------------------------------------------------------------------
# 4. 陈广林（40岁 · 安徽牛肉板面老板 · 退伍/跑车/水电工）
# ---------------------------------------------------------------------------

func _chen_entry() -> void:
	_clear_options()
	if chen_visits < 3:
		_say("entry", "“来啦老弟！吃点啥？牛肉板面大碗十二，加肉加蛋十六，辣椒自己放，不够汤管加。”")
	elif period == 3 and not chen_drank:
		_say("late", "“哟，老弟这会儿还没睡？收摊前清静，要不要坐下来陪老哥喝两盅，吃盘卤牛肉？”")
	else:
		_say("regular", "“又来吃面啦？坐！老样子还是加个卤蛋？”")

	_option("点面吃", _chen_show_menu)
	if chen_visits >= 3 and not chen_backstory_told:
		_option("“陈哥这手艺真稳，在这儿开了好些年了吧？”", _chen_backstory)
	if chen_visits >= 3 and period == 3:
		var drink_label := "陪陈哥喝酒吹牛" if not chen_drank else "晚上再陪陈哥喝两杯"
		var drink_btn := _option(drink_label, _chen_night_drinks, "AA ¥35")
		drink_btn.disabled = cash < 35
	elif chen_visits >= 3 and period != 3 and not chen_drank:
		_option("聊两句", _chen_day_hint)
	if chen_drank and driving_level >= 3 and not chen_truck_job:
		_option("“陈哥，我大货车本拿下来也练熟了。”", _chen_truck_trigger)
	_option("离开", dismiss)
	_focus_first()


func _chen_show_menu() -> void:
	_clear_options()
	_say("show_menu", "“现下的面，挑一碗吧。”")
	_add_item_menu_options(_chen_after_buy)
	_option("返回", _chen_entry)
	_focus_first()


func _chen_after_buy(item: Array) -> void:
	var item_name := String(item[0])
	var price := int(item[2])
	var tag := String(item[3]) if item.size() > 3 else "food"
	var restore := hunger_restore_for(item_name, tag, price)
	chen_visits += 1
	_clear_options()
	_say("buy_" + item_name, "“好嘞，%s收你 %d 块。趁热拌开吃，不够汤喊我一声。”" % [item_name, price])
	_option("坐下趁热吃掉（饱食 +%d）" % roundi(restore), func() -> void:
		if purchases.get(item_name, 0) > 0:
			purchases[item_name] = purchases[item_name] - 1
			if purchases[item_name] <= 0:
				purchases.erase(item_name)
		food_eaten.emit(item_name, restore)
		_clear_options()
		line.text = "（你大口吃完了热腾腾的%s，胃里暖呼呼的，浑身都有劲了。）" % item_name
		_option("再看看菜单", _chen_show_menu)
		_option("离开", dismiss)
		_focus_first()
	)
	if chen_visits == 3 and not chen_backstory_told:
		_option("“陈哥这手艺真稳，在这儿开了好些年了吧？”", _chen_backstory)
	_option("再点一样", _chen_show_menu)
	_option("离开", dismiss)
	_focus_first()


func _chen_backstory() -> void:
	chen_backstory_told = true
	_refresh_friend_button()
	_add_note("陈广林：当过兵、跑过大车、干过工地水电工，现在开牛肉板面馆。晚上收摊前可以找他喝酒聊天。")
	_clear_options()
	_say("backstory", "“快八年了。年轻那会儿在部队待过，退伍后跑过几年大车，又去工地上干过水电。攒下这点钱回老家盘了这家面馆，图个踏实。\n哪天晚上收摊前你要有空，过来咱俩喝两盅。”")
	_option("“行，找个晚上过来陪陈哥喝两杯。”", dismiss)
	_focus_first()


func _chen_day_hint() -> void:
	_clear_options()
	_say("day_hint", "“这会儿饭点忙，等晚上收摊人少了，你过来咱俩切盘卤牛肉慢慢聊。”")
	_option("返回", _chen_entry)
	_option("离开", dismiss)
	_focus_first()


func _chen_night_drinks() -> void:
	if cash < 35:
		_chen_entry()
		return
	cash -= 35
	_show_balance()
	_fade_transition("夜里小桌边，两杯白酒下肚……", func() -> void:
		advance_to_next_morning()
		dialogue.show()
		_clear_options()
		if not chen_drank:
			chen_drank = true
			progress.grant(self,0)
			_refresh_friend_button()
			cooking_level = maxi(1, cooking_level + 1)
			_add_note("陈广林教了熬卤、炝锅和家常盖饭的门道（厨艺 Lv.%d）；以后学会开卡车还可以找他介绍拉长途的活。" % cooking_level)
			_say("night_drinks", "（陈广林给你满上一小杯，豪爽碰杯）\n“来，走一个！在外头混，甭管最后干大干小，得先有两样饿不死的真手艺——你老哥就是靠这把子的灶台功夫，要是你有心思学，老哥有机会也教你几招。熬卤、炝锅、做家常盖饭，你要想自己开火一顿饭三五块钱搞定，练精了以后开个小餐馆都没问题！”")
			_option("“谢谢陈哥，改天真跟你好好学。”", _chen_mention_truck)
		else:
			cooking_level += 1
			_say("cooking", "“哈哈，火候比上次稳多了！炒菜就讲究个锅气，回头去东巷粮油店买袋米买桶油，自己在家练练手。”")
			_option("告辞回家", dismiss)
		_focus_first()
	)


func _chen_mention_truck() -> void:
	_clear_options()
	_say("mention_truck", "“对了，以后你要是有空去把大货车本考下来练熟了，跟我说一声。我当年跑车的老战友在物流园带车队，正缺踏实可靠的司机，拉长途挣得实在。”")
	_option("“记下了陈哥，早点歇着。”", dismiss)
	_focus_first()


func _chen_truck_trigger() -> void:
	chen_truck_job = true
	progress.grant(self,1)
	_add_note("陈广林已联系物流园老战友，正式介绍拉长途卡车的活。")
	_clear_options()
	_say("truck_trigger", "“好小子，真把大车本拿下来了！行，我这就给物流园老赵打电话，明早你直接过去跟车跑长途，老哥给你担保！”")
	_option("谢谢陈哥", dismiss)
	_focus_first()


# ---------------------------------------------------------------------------
# 5. 沈清河（28岁 · 金燕服饰店员 · 专科省城返乡）
# ---------------------------------------------------------------------------

func _shen_entry() -> void:
	_clear_options()
	var wearing_shop_clothes := shen_bought and People.PEOPLE.ClothingClerk.items.any(
		func(item: Array): return item[0] in worn.values())
	if wearing_shop_clothes and not shen_wechat:
		_say("recognize", "“咦？你身上这件……是上次在咱们店里拿的那款吧？上身版型比挂在架子上好看多了，挺衬你的。”")
		_option("“挺合身的，质量比网上买的强。”", _shen_add_wechat)
		_option("“看你眼光挺准的，以前专门干过服装？”", _shen_add_wechat)
		_option("随便看看衣服", _shen_show_menu)
		_option("离开", dismiss)
		_focus_first()
		return

	if not shen_wechat:
		_say("entry", "“您好，随便看看。咱们店男装女装都有，夹克和衬衫在里面这排，喜欢哪件可以试尺码。”")
	elif not shen_dinner_done:
		_say("friend", "“来啦？今天外面风挺大的，进屋坐会儿还是再看看新款？”")
	else:
		_say("after_dinner", "“来了？前两天那顿饭谢谢你啊，这会儿店里清静，随便坐。”")

	_option("挑衣服", _shen_show_menu)
	if shen_wechat and not shen_dinner_done:
		var dinner_btn := _option("“下班有空吗？请你吃顿饭。”", _shen_dinner_invite, "约 ¥45")
		dinner_btn.disabled = cash < 45
	elif shen_dinner_done:
		_option("聊两句", _shen_after_dinner_chat)
	_option("离开", dismiss)
	_focus_first()


func _shen_show_menu() -> void:
	_clear_options()
	dialogue.hide()
	_play_voice("show_menu")
	clothing_shop.open(person)


func _return_from_clothing_shop() -> void:
	clothing_shop.hide()
	if person.is_empty():
		dismiss()
		return
	dialogue.show()
	_shen_entry()


func _shen_after_buy(item: Array) -> void:
	var item_name := String(item[0])
	var price := int(item[2])
	shen_bought = true
	_clear_options()
	_say("buy_" + item_name, "“收您 %d 块，%s给您装好了。版型挺利落的，穿出门应该很精神。”" % [price, item_name])
	_option("现在就换上这件", func() -> void:
		_equip_outfit(item_name)
		_clear_options()
		_say("fits", "（你换上了刚买的%s。）\n“确实合身，回头常来逛啊。”" % item_name)
		_option("离开", dismiss)
		_focus_first()
	)
	_option("先装袋子里", dismiss)
	_focus_first()


func _shen_add_wechat() -> void:
	met_in_story["ClothingClerk"] = true
	_refresh_friend_button()
	_clear_options()
	_say("add_wechat", "“专科毕业后在省城干了两年销售，业绩指标、加班、房租压得人整宿睡不着，去年干脆辞了回老家喘口气。县城工资是低点，至少不用每天挤一小时地铁。\n对了，加个 We信 吧？以后店里来新款或者换季清仓我发朋友圈，有适合你的尺码我顺手给你留着。”")
	_option("“好啊，加好了。改天下班请你吃顿饭。”", _shen_wechat_done)
	_option("“行，加好了，那我先逛逛。”", _shen_wechat_done.bind(true))
	_option("“我先逛逛，回头再加你。”", dismiss)
	_focus_first()


func _shen_wechat_done(leave := false) -> void:
	_add_contact()
	if leave:
		dismiss()
		return
	_clear_options()
	_say("wechat_done", "“客气啦，那 We信 上约，我一般傍晚六点半就下班了。”")
	_option("离开", dismiss)
	_focus_first()


func _shen_dinner_invite() -> void:
	if cash < 45:
		_shen_entry()
		return
	cash -= 45
	_show_balance()
	_fade_transition("傍晚下班后，两人在街边小馆子坐下吃饭……", func() -> void:
		advance_period(1)
		food_eaten.emit("小馆子晚饭", 30.0)
		shen_dinner_done = true
		_add_note("沈清河：吃饭时聊起家里长辈催婚和相亲的烦恼，希望能找个踏实合得来的男朋友。")
		dialogue.show()
		_clear_options()
		_say("dinner_invite", "“谢谢你请我吃饭。回县城之后，其实平时连个能好好说说话的同龄人都少。\n一过二十七八，家里长辈见我就催着找对象。上周我妈硬塞了个相亲，对方上来就拿条件称斤论两……其实我也不是不想谈恋爱，一个人待久了也挺孤单的，就想找个能说得上话、踏实尊重人的男朋友。”")
		_option("“别为了应付家里委屈自己，以后无聊随时喊我出来吃饭。”", _shen_dinner_reply_warm)
		_option("“你人这么好，肯定能遇到合得来的。”", _shen_dinner_reply_gentle)
		_focus_first()
	)


func _shen_dinner_reply_warm() -> void:
	_clear_options()
	_say("dinner_reply_warm", "（她轻轻笑了下，眉眼比在店里柔和了许多）\n“好啊，那你可别嫌我烦。时候不早了，我先回去了，微信上聊。”")
	_option("送她回店口", dismiss)
	_focus_first()


func _shen_dinner_reply_gentle() -> void:
	_clear_options()
	_say("dinner_reply_gentle", "“借你吉言啦。今天吃得很开心，谢谢你，我先回家了。”")
	_option("告辞", dismiss)
	_focus_first()


func _shen_after_dinner_chat() -> void:
	_clear_options()
	_say("after_dinner_chat", "“这两天我妈又在念叨周末让我去见亲戚介绍的人，我直接说店里忙推掉了。还是跟你聊聊天轻松点。”")
	_option("返回", _shen_entry)
	_option("离开", dismiss)
	_focus_first()


# ---------------------------------------------------------------------------
# Generic shops & stalls (华莱士、小吃店、粮油店、三轮小吃摊、无名小屋)
# ---------------------------------------------------------------------------

func _generic_greeting() -> void:
	_clear_options()
	if not is_profile_open(person):
		var hours_str := String(person.get("hours_text", ""))
		line.text = "%s现在已打烊%s，等开门了再来吧。" % [
			String(person.place),
			"（营业时间：%s）" % hours_str if not hours_str.is_empty() else ""
		]
		_option("离开", dismiss)
		_focus_first()
		return
	line.text = String(person.hello)
	if person.has("items"):
		_option(String(person.get("menu_label", "看看东西")), _generic_show_menu)
	if person.has("chat") and progress.hygiene>=60:
		_option("聊两句", _generic_reply.bind(String(person.chat)))
	_option("离开", dismiss)
	_focus_first()


func _generic_reply(message: String) -> void:
	if not contact_key.is_empty() and is_profile_open(person):
		met_in_story[contact_key] = true
		_refresh_friend_button()
	_clear_options()
	line.text = message
	_option("返回", _generic_greeting)
	_option("离开", dismiss)
	_focus_first()


func _generic_show_menu() -> void:
	_clear_options()
	if bool(person.get("dine_in", false)):
		line.text = "本店仅支持堂食，挑一样坐下吃吧。"
	else:
		line.text = "挑一样吧。"
	_add_item_menu_options(_generic_after_buy)
	_option("返回", _generic_greeting)
	_focus_first()


func _generic_after_buy(item: Array) -> void:
	var item_name := String(item[0])
	var price := int(item[2])
	var tag := String(item[3]) if item.size() > 3 else "food"
	var restore := hunger_restore_for(item_name, tag, price)
	if bool(person.get("dine_in", false)):
		var place_name := String(person.place)
		_fade_transition("在%s点了%s，慢慢吃完走了出来……" % [place_name, item_name], func() -> void:
			advance_minutes(45.0)
			food_eaten.emit(item_name, restore)
			dialogue.hide()
			shade.hide()
			wallet.show()
			person = {}
			_clear_options()
			dialogue_closed.emit()
		)
		return
	_clear_options()
	line.text = "收您 %d 块，%s拿好。" % [price, item_name]
	if tag == "food" or tag == "drink":
		var verb := "当场喝掉" if tag == "drink" else "当场吃掉"
		_option("%s（饱食 +%d）" % [verb, roundi(restore)], func() -> void:
			if purchases.get(item_name, 0) > 0:
				purchases[item_name] = purchases[item_name] - 1
				if purchases[item_name] <= 0:
					purchases.erase(item_name)
			food_eaten.emit(item_name, restore)
			_clear_options()
			line.text = "（你享用了%s，饱食度恢复了不少。）" % item_name
			_option("再看看", _generic_show_menu)
			_option("离开", dismiss)
			_focus_first()
		)
	_option("再看看", _generic_show_menu)
	_option("离开", dismiss)
	_focus_first()


# ---------------------------------------------------------------------------
# Shared menu & purchase helpers
# ---------------------------------------------------------------------------

func _add_item_menu_options(after_buy: Callable) -> void:
	var items: Array = person.get("items", [])
	for item: Array in items:
		var item_name := String(item[0])
		var unit := String(item[1])
		var price := int(item[2])
		var btn := _option("%s   ·   %s" % [item_name, unit], _purchase_item.bind(item, after_buy), "¥%d" % price)
		btn.disabled = cash < price


func _purchase_item(item: Array, after_buy: Callable) -> void:
	if not buy_item(item,1,not bool(person.get("dine_in",false))):
		return
	after_buy.call(item)


func buy_item(item: Array, quantity: int, keep := true) -> bool:
	var item_name := String(item[0])
	var price := int(item[2])
	var tag := String(item[3]) if item.size() > 3 else "food"
	var extra: Dictionary = item[4] if item.size() > 4 and item[4] is Dictionary else {}
	if quantity < 1 or quantity > 99 or price < 0 or cash < price*quantity:
		return false
	cash -= price*quantity
	if keep:
		purchases[item_name] = purchases.get(item_name, 0) + quantity
		item_tags[item_name] = tag
		item_prices[item_name] = price
		if tag == "outfit":
			if extra.has("shirt"):
				extra = {"slot":"上衣","style":"shirt","color":extra.shirt}
			owned_outfits[item_name] = extra
			progress.dirty[item_name] = 0
			if extra.slot=="上衣": progress.new_outfits.append(item_name)
	_show_balance()
	return true


func _show_balance() -> void:
	if wallet != null:
		wallet.text = "第%d天   %s    ·    ¥%d" % [day, time_text(), cash]
	if balance != null:
		balance.text = "第%d天 %s  ·  ¥%d" % [day, time_text(), cash]


func _say(cue: String, subtitle: String) -> void:
	line.text = subtitle
	_play_voice(cue)


func _play_voice(cue: String) -> void:
	if person.is_empty() or not person.has("id"):
		return
	var path := "res://assets/dialogue/%s/%s.wav" % [person.id, cue]
	if ResourceLoader.exists(path):
		voice.stream = load(path)
		voice.play()


func _clear_options() -> void:
	voice.stop()
	text_scroll.scroll_vertical = 0
	choice_scroll.scroll_vertical = 0
	for child in choices.get_children():
		choices.remove_child(child)
		child.queue_free()


func _focus_first() -> void:
	if choice_scroll != null:
		var count := choices.get_child_count()
		choice_scroll.custom_minimum_size.y = clampf(float(count) * 47.0, 47.0, 232.0)
	for child in choices.get_children():
		if child is Button and not (child as Button).disabled:
			(child as Button).grab_focus()
			return


func _option(title: String, callback: Callable, trailing: String = "") -> Button:
	var button := _button(title, callback)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 41
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.tooltip_text = title
	choices.add_child(button)
	if not trailing.is_empty():
		var value := _label(trailing, 15, ACCENT)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_child(value)
		value.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		value.offset_right = -13
	return button


func _button(title: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.pressed.connect(callback)
	return button


func _label(title: String, font_size: int, color: Color, heavy: bool = false) -> Label:
	var text := Label.new()
	text.text = title
	text.mouse_filter = MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("font_size", font_size)
	text.add_theme_color_override("font_color", color)
	if heavy:
		text.add_theme_font_override("font", _bold_font)
	return text


func _interaction_theme() -> Theme:
	var style := _make_theme()
	var yellow := Color("#ffda64")
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var active: bool = state in ["hover", "pressed", "focus"]
		var fill := Color("#222221") if not active else Color("#38342b")
		var box := _frame(fill, yellow if active else Color("#464541"), Vector2(16, 5))
		box.set_corner_radius_all(1)
		box.draw_center = state != "focus"
		box.border_width_left = 5 if active else 1
		style.set_stylebox(state, "Button", box)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		style.set_color(state, "Button", Color.WHITE)
	var rule := StyleBoxLine.new()
	rule.color = Color("#56534d")
	style.set_stylebox("separator", "HSeparator", rule)
	return style


func _make_theme() -> Theme:
	var style := Theme.new()
	style.default_font = Typeface.at_weight(450)
	style.default_font_size = 16
	style.set_stylebox("panel", "PanelContainer", _frame(PAPER, BORDER, Vector2(20, 17)))
	style.set_stylebox("normal", "Button", _frame(Color("#222221"), BORDER, Vector2(12, 5)))
	style.set_stylebox("hover", "Button", _frame(Color("#38342b"), ACCENT, Vector2(12, 5)))
	style.set_stylebox("pressed", "Button", _frame(Color("#484133"), ACCENT, Vector2(12, 5)))
	style.set_stylebox("disabled", "Button", _frame(Color("#242422"), BORDER, Vector2(12, 5)))
	var focus := _frame(Color.TRANSPARENT, ACCENT, Vector2(12, 5))
	focus.set_border_width_all(2)
	focus.draw_center = false
	style.set_stylebox("focus", "Button", focus)
	for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		style.set_color(state, "Button", INK)
	style.set_color("font_disabled_color", "Button", Color("#989691"))
	var rule := StyleBoxLine.new()
	rule.color = BORDER
	rule.thickness = 1
	style.set_stylebox("separator", "HSeparator", rule)
	style.set_stylebox("normal", "LineEdit", _frame(Color("#1f1b17"), ACCENT, Vector2(8, 3)))
	style.set_stylebox("focus", "LineEdit", _frame(Color("#1f1b17"), ACCENT, Vector2(8, 3)))
	style.set_color("font_color", "LineEdit", INK)
	style.set_color("caret_color", "LineEdit", ACCENT)
	return style


func _frame(fill: Color, stroke: Color, padding: Vector2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = stroke
	box.set_border_width_all(1)
	box.set_corner_radius_all(9)
	box.content_margin_left = padding.x
	box.content_margin_right = padding.x
	box.content_margin_top = padding.y
	box.content_margin_bottom = padding.y
	return box
