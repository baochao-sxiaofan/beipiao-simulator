extends PanelContainer

const OutfitPreview = preload("outfit_preview.gd")
const Clothing = preload("player_clothing.gd")

const FILTERS := ["全部", "上衣", "裤子", "鞋子"]

var d
var preview := OutfitPreview.new()
var title_label: Label
var subtitle_label: Label
var cash_label: Label
var try_status_label: Label
var reset_button: Button
var filter_bar: HBoxContainer
var detail_host: VBoxContainer
var feedback_label: Label
var grid_scroll: ScrollContainer
var cards: GridContainer

var items: Array = []
var slot_filter := "全部"
var selected_name := ""
var trying_on := {}
var feedback_text := ""
var buy_wear_button: Button
var buy_only_button: Button
var wear_button: Button


func setup(dialogue_ui) -> void:
	d = dialogue_ui
	d._paper_frame(self, ShaderMaterial.new())
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	hide()

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	add_child(layout)

	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 10)
	layout.add_child(heading)

	var title_box := HBoxContainer.new()
	title_box.add_theme_constant_override("separation", 12)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title_box)

	title_label = d._label("金燕服饰", 27, d.INK, true)
	title_box.add_child(title_label)
	subtitle_label = d._label("试衣选购 · 沈清河", 15, d.MUTED)
	subtitle_label.size_flags_vertical = Control.SIZE_SHRINK_END
	title_box.add_child(subtitle_label)

	cash_label = d._label("¥ 0", 20, d.ACCENT, true)
	cash_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.add_child(cash_label)

	var back_btn: Button = d._button("返回对话", _back_to_dialogue)
	back_btn.custom_minimum_size = Vector2(96, 38)
	heading.add_child(back_btn)

	var close_btn: Button = d._button("离开", d.dismiss)
	close_btn.tooltip_text = "Esc"
	close_btn.custom_minimum_size = Vector2(72, 38)
	heading.add_child(close_btn)

	layout.add_child(HSeparator.new())

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 24)
	layout.add_child(split)

	var fitting := VBoxContainer.new()
	fitting.custom_minimum_size.x = 282
	fitting.add_theme_constant_override("separation", 8)
	split.add_child(fitting)

	var stage := PanelContainer.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel", d._frame(Color("#242321"), d.BORDER, Vector2(6, 4)))
	fitting.add_child(stage)
	stage.add_child(preview)
	if preview.model != null and preview.model.backpack_root != null:
		preview.model.backpack_root.hide()

	var hint: Label = d._label("‹    拖动旋转    ›", 15, d.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fitting.add_child(hint)

	try_status_label = d._label("当前穿搭", 14, d.ACCENT)
	try_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	try_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	fitting.add_child(try_status_label)

	reset_button = d._button("恢复当前穿搭", _reset_try_on)
	reset_button.custom_minimum_size.y = 34
	fitting.add_child(reset_button)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	split.add_child(right)

	filter_bar = HBoxContainer.new()
	filter_bar.add_theme_constant_override("separation", 8)
	right.add_child(filter_bar)
	for label in FILTERS:
		var tab: Button = d._button(label, _set_filter.bind(label))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 34
		filter_bar.add_child(tab)

	detail_host = VBoxContainer.new()
	detail_host.add_theme_constant_override("separation", 4)
	right.add_child(detail_host)

	feedback_label = d._label("", 13, d.MUTED)
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(feedback_label)

	grid_scroll = ScrollContainer.new()
	grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_scroll.follow_focus = true
	right.add_child(grid_scroll)

	cards = GridContainer.new()
	cards.columns = 3
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_theme_constant_override("h_separation", 8)
	cards.add_theme_constant_override("v_separation", 8)
	grid_scroll.add_child(cards)


func fit_to_screen(viewport_size: Vector2) -> void:
	var margin: float = d.BAG_SCREEN_MARGIN
	var max_size: Vector2 = d.BAG_MAX_SIZE
	var available: Vector2 = viewport_size - Vector2.ONE * (margin * 2.0)
	var half_size: Vector2 = available.clamp(Vector2.ZERO, max_size) * 0.5
	offset_left = -half_size.x
	offset_right = half_size.x
	offset_top = -half_size.y
	offset_bottom = half_size.y


func open(profile: Dictionary) -> void:
	items = profile.get("items", []).duplicate()
	title_label.text = String(profile.get("place", "金燕服饰"))
	subtitle_label.text = "试衣选购 · %s" % String(profile.get("name", "沈清河"))
	slot_filter = "全部"
	selected_name = ""
	feedback_text = "“这几件都是今年卖得比较好的版型，点选衣物就能在左侧实时试穿。”"
	preview.model.rotation.y = -0.24
	_sync_preview_to_worn()
	if not items.is_empty():
		_select_garment(items[0], false)
	_rebuild()
	grid_scroll.scroll_vertical = 0
	show()


func _back_to_dialogue() -> void:
	d._return_from_clothing_shop()


func _set_filter(label: String) -> void:
	slot_filter = label
	var visible_items := _filtered_items()
	if not visible_items.is_empty():
		var still_visible := visible_items.any(func(it: Array): return String(it[0]) == selected_name)
		if not still_visible:
			_select_garment(visible_items[0], false)
	grid_scroll.scroll_vertical = 0
	_rebuild()


func _filtered_items() -> Array:
	if slot_filter == "全部":
		return items
	var out: Array = []
	for item: Array in items:
		var spec: Dictionary = item[4] if item.size() > 4 and item[4] is Dictionary else {}
		if String(spec.get("slot", "")) == slot_filter:
			out.append(item)
	return out


func _find_selected_item() -> Array:
	for item: Array in items:
		if String(item[0]) == selected_name:
			return item
	return []


func _spec_for_worn(item_name: String) -> Dictionary:
	return d.owned_outfits.get(item_name, {})


func _sync_preview_to_worn() -> void:
	trying_on.clear()
	for slot in Clothing.SLOTS:
		var worn_name: String = d.worn[slot]
		trying_on[slot] = worn_name
		preview.model.equip_piece(slot, _spec_for_worn(worn_name))


func _reset_try_on() -> void:
	_sync_preview_to_worn()
	feedback_text = "已恢复你当前实际穿着的搭配。"
	_update_preview_status()
	feedback_label.text = feedback_text


func _select_garment(item: Array, rebuild_now := true) -> void:
	selected_name = String(item[0])
	var spec: Dictionary = item[4] if item.size() > 4 and item[4] is Dictionary else {}
	var slot: String = String(spec.get("slot", "上衣"))
	trying_on[slot] = selected_name
	preview.model.equip_piece(slot, spec)
	if rebuild_now:
		_rebuild()


func _buy_selected(equip_now: bool) -> void:
	var item := _find_selected_item()
	if item.is_empty():
		return
	var item_name := String(item[0])
	var price := int(item[2])
	if not d.buy_item(item, 1, true):
		feedback_text = "现金不足，还差 ¥%d。" % maxi(0, price - d.cash)
		feedback_label.text = feedback_text
		return
	d.shen_bought = true
	if equip_now:
		d._equip_outfit(item_name)
		feedback_text = "已购入并换上「%s」 · “确实合身，穿出门应该很精神。”" % item_name
	else:
		feedback_text = "已购入「%s」放入衣橱 · “收您 %d 块，给您装好了。”" % [item_name, price]
	d._play_voice("buy_" + item_name)
	_rebuild()


func _equip_owned_selected() -> void:
	var item := _find_selected_item()
	if item.is_empty():
		return
	var item_name := String(item[0])
	if d.purchases.get(item_name, 0) <= 0:
		return
	d._equip_outfit(item_name)
	feedback_text = "已换上「%s」 · “这件版型挺衬你的。”" % item_name
	_rebuild()


func _update_preview_status() -> void:
	var diffs: Array[String] = []
	for slot in Clothing.SLOTS:
		if String(trying_on.get(slot, "")) != String(d.worn[slot]):
			diffs.append(String(trying_on[slot]))
	if diffs.is_empty():
		try_status_label.text = "当前实际穿搭"
		try_status_label.add_theme_color_override("font_color", d.MUTED)
		reset_button.disabled = true
	else:
		try_status_label.text = "试穿中：" + " + ".join(diffs)
		try_status_label.add_theme_color_override("font_color", d.ACCENT)
		reset_button.disabled = false


func _rebuild() -> void:
	cash_label.text = "¥ %d" % d.cash
	feedback_label.text = feedback_text
	_update_preview_status()

	for i in filter_bar.get_child_count():
		var tab := filter_bar.get_child(i) as Button
		var active := tab.text == slot_filter
		tab.add_theme_color_override("font_color", d.ACCENT if active else d.MUTED)
		tab.add_theme_stylebox_override("normal", d._frame(
			Color("#393325") if active else d.PAPER,
			d.ACCENT if active else d.BORDER,
			Vector2(10, 6)
		))

	for child in detail_host.get_children():
		detail_host.remove_child(child)
		child.queue_free()
	buy_wear_button = null
	buy_only_button = null
	wear_button = null

	var selected := _find_selected_item()
	if not selected.is_empty():
		_build_detail_card(selected)

	for child in cards.get_children():
		cards.remove_child(child)
		child.queue_free()

	for item: Array in _filtered_items():
		cards.add_child(_build_garment_card(item))


func _build_detail_card(item: Array) -> void:
	var item_name := String(item[0])
	var unit := String(item[1])
	var price := int(item[2])
	var spec: Dictionary = item[4] if item.size() > 4 and item[4] is Dictionary else {}
	var slot: String = String(spec.get("slot", "上衣"))
	var owned_count: int = d.purchases.get(item_name, 0)
	var is_worn: bool = d.worn.get(slot, "") == item_name
	var affordable: bool = d.cash >= price

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", d._frame(Color("#212120"), d.BORDER, Vector2(14, 10)))
	detail_host.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vbox.add_child(top)

	var name_lbl: Label = d._label(item_name, 20, d.INK, true)
	top.add_child(name_lbl)

	var meta_lbl: Label = d._label("%s · %s" % [slot, unit], 14, d.MUTED)
	meta_lbl.size_flags_vertical = Control.SIZE_SHRINK_END
	meta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(meta_lbl)

	if is_worn:
		var tag: Label = d._label("当前穿戴中", 14, d.ACCENT, true)
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(tag)
	elif owned_count > 0:
		var tag: Label = d._label("衣橱已有 ×%d" % owned_count, 14, Color("#98d8a0"), true)
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(tag)

	var price_lbl: Label = d._label("¥ %d" % price, 22, d.ACCENT, true)
	top.add_child(price_lbl)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	vbox.add_child(actions)

	if owned_count > 0:
		if not is_worn:
			wear_button = d._button("直接换上这件", _equip_owned_selected)
			wear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			wear_button.custom_minimum_size.y = 36
			wear_button.add_theme_stylebox_override("normal", d._frame(Color("#38311f"), d.ACCENT, Vector2(14, 5)))
			wear_button.add_theme_color_override("font_color", d.ACCENT)
			actions.add_child(wear_button)
		buy_only_button = d._button("再买一件  ¥%d" % price if affordable else "余额不足  ¥%d" % price, _buy_selected.bind(false))
		buy_only_button.disabled = not affordable
		buy_only_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy_only_button.custom_minimum_size.y = 36
		actions.add_child(buy_only_button)
	else:
		buy_wear_button = d._button("购买并穿戴  ¥%d" % price if affordable else "余额不足  ¥%d" % price, _buy_selected.bind(true))
		buy_wear_button.disabled = not affordable
		buy_wear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy_wear_button.custom_minimum_size.y = 36
		if affordable:
			buy_wear_button.add_theme_stylebox_override("normal", d._frame(Color("#38311f"), d.ACCENT, Vector2(14, 5)))
			buy_wear_button.add_theme_color_override("font_color", d.ACCENT)
		actions.add_child(buy_wear_button)

		buy_only_button = d._button("仅购买放入衣橱", _buy_selected.bind(false))
		buy_only_button.disabled = not affordable
		buy_only_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy_only_button.custom_minimum_size.y = 36
		actions.add_child(buy_only_button)


func _build_garment_card(item: Array) -> Button:
	var item_name := String(item[0])
	var price := int(item[2])
	var spec: Dictionary = item[4] if item.size() > 4 and item[4] is Dictionary else {}
	var slot: String = String(spec.get("slot", "上衣"))
	var active := item_name == selected_name
	var owned_count: int = d.purchases.get(item_name, 0)
	var is_worn: bool = d.worn.get(slot, "") == item_name

	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(176, 126)
	btn.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	btn.tooltip_text = "%s · ¥%d · 点击试穿" % [item_name, price]
	var normal_box: StyleBoxFlat = d._frame(
		Color("#302b20") if active else Color("#20201f"),
		d.ACCENT if active else d.BORDER,
		Vector2(8, 6)
	)
	normal_box.set_corner_radius_all(6)
	normal_box.set_border_width_all(2 if active else 1)
	btn.add_theme_stylebox_override("normal", normal_box)
	var hover_box: StyleBoxFlat = d._frame(Color("#353024"), d.ACCENT, Vector2(8, 6))
	hover_box.set_corner_radius_all(6)
	hover_box.set_border_width_all(2 if active else 1)
	btn.add_theme_stylebox_override("hover", hover_box)
	btn.add_theme_stylebox_override("pressed", hover_box)
	btn.pressed.connect(_select_garment.bind(item))

	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 10
	content.offset_right = -10
	content.offset_top = 6
	content.offset_bottom = -6
	content.add_theme_constant_override("separation", 2)
	btn.add_child(content)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(top)
	var slot_lbl: Label = d._label(slot, 12, d.MUTED)
	slot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(slot_lbl)
	if is_worn:
		top.add_child(d._label("已穿戴", 12, d.ACCENT, true))
	elif owned_count > 0:
		top.add_child(d._label("已有", 12, Color("#98d8a0"), true))

	var icon := TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	icon.custom_minimum_size = Vector2(66, 66)
	icon.texture = d.outfit_icons.icon_for(slot, spec)
	content.add_child(icon)

	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_theme_constant_override("separation", 6)
	content.add_child(bottom)
	var name_lbl: Label = d._label(item_name, 14, d.INK, true)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bottom.add_child(name_lbl)
	bottom.add_child(d._label("¥%d" % price, 14, d.ACCENT, true))

	return btn
