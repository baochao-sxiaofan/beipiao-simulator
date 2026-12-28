extends Control
## Phone hardware, launcher and shared native controls. The screen uses logical pixels.
const Typeface = preload("res://scripts/typeface.gd")
enum App { HOME, WE, CITY, PIN, TAO, RIDER }
const NAMES := ["", "We信", "85同城", "拼夕夕", "淘喜", "外卖骑手端"]
const LOGOS := [null, preload("we.svg"), preload("city.svg"), preload("pin.svg"), preload("tao.svg")]
const WALLPAPER := preload("wallpaper.svg")
const INK := Color("#1b202c")
const MUTED := Color("#707581")
const LINE := Color("#e9eaf0")
const PAPER := Color("#f3f4f7")
const WHITE := Color.WHITE
const BLUE := Color("#2469ee")
const ACCENTS := [WHITE, BLUE, Color("#ea5a0b"), Color("#de1635"), Color("#c14717"), Color("#b64108")]
const ICONS := {
	"back": "M15 4L7 12l8 8",
	"next": "M9 5l7 7-7 7",
	"add": "M12 4v16M4 12h16",
	"search": "M17 10a7 7 0 1 1-14 0 7 7 0 0 1 14 0zM15 15l6 6",
	"chat": "M21 11a9 8 0 0 1-10 8l-6 2 1-4a9 8 0 1 1 15-6zM8 11h.2m3.8 0h.2m3.8 0h.2",
	"people": "M15 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0zM3 20c0-8 16-8 16 0M18 5q6 3 0 7m1 3q3 1 3 4",
	"job": "M3 7h18v13H3zM8 7V4h8v3M3 12q9 4 18 0m-9 1v3",
	"home": "M2 11L12 3l10 8m-17-1v11h14V10M10 21v-7h4v7",
	"study": "M2 5q6-2 10 1 4-3 10-1v14q-6-2-10 1-4-3-10-1zM12 6v14",
	"store": "M3 11l2-7h14l2 7q-3 4-6 0-3 4-6 0-3 4-6 0zM5 13v7h14v-7M10 20v-4h4v4",
	"order": "M5 3h14v18l-4-2-3 2-3-2-4 2zM9 8h6m-6 5h4",
	"bag": "M5 8h14l1 13H4zM9 10V6a3 3 0 1 1 6 0v4",
	"pin": "M12 22C9 18 4 14 4 10a8 8 0 1 1 16 0c0 4-5 8-8 12zM15 10a3 3 0 1 1-6 0 3 3 0 0 1 6 0z",
}
signal app_requested(index: int)
signal add_requested
signal leaving_page

var state
var app := App.HOME
var accent := WHITE
var screen: Panel
var desktop: Control
var content: VBoxContainer
var header: HBoxContainer
var toolbar: VBoxContainer
var scroll: ScrollContainer
var list: VBoxContainer
var footer: VBoxContainer
var home_bar: Button
var rider_tile: Button
var rider_icon: Texture2D
var we_badge: Label
var status: Label
var clock: Label
var date: Label
var back_action: Callable
var message := ""
var heavy := Typeface.at_weight(710)
var icons := {}


func _ready() -> void:
	state = get_parent()
	set_anchors_and_offsets_preset(PRESET_CENTER)
	position = (get_parent().size - Vector2(432,844)) * .5
	size = Vector2(432,844)
	pivot_offset = size * .5
	get_parent().resized.connect(_fit)
	_fit()
	screen = Panel.new()
	add_child(screen)
	screen.position = Vector2(10,10)
	screen.size = Vector2(412,824)
	screen.add_theme_stylebox_override("panel", box(WHITE,42))
	desktop = Panel.new()
	desktop.add_theme_stylebox_override("panel", box(WHITE,42))
	desktop.clip_children = CLIP_CHILDREN_ONLY
	screen.add_child(desktop)
	desktop.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_build_home()
	content = column(screen,0)
	content.position = Vector2(0,46)
	content.size = Vector2(412,748)
	header = row(content,0)
	header.custom_minimum_size.y = 51
	toolbar = column(content,0)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.follow_focus = true
	content.add_child(scroll)
	list = column(scroll)
	footer = column(content,0)
	status = label(screen,"",16,INK,true)
	status.position = Vector2(33,10)
	var hardware := Control.new()
	hardware.mouse_filter = MOUSE_FILTER_IGNORE
	screen.add_child(hardware)
	hardware.draw.connect(_status_icons.bind(hardware))
	screen.draw.connect(hardware.queue_redraw)
	screen.draw.connect(_footer_inset)
	home_bar = button(screen,"",_handle_home,Color.TRANSPARENT)
	home_bar.position = Vector2(96,794)
	home_bar.size = Vector2(220,30)
	home_bar.draw.connect(_draw_home_bar)
	home_bar.focus_mode = FOCUS_NONE
	go_home()
	hide()


func _fit() -> void:
	var available: Vector2 = get_parent().size - Vector2(20,20)
	scale = Vector2.ONE * minf(1.0,minf(available.x/432.0,available.y/844.0))


func _draw() -> void:
	var shell := box(Color("#9da3b2"),53,0,0,Color("#383a45"),2)
	shell.shadow_color = Color(0,0,.09,.5)
	shell.shadow_size = 26
	shell.shadow_offset = Vector2(3,12)
	for rect in [Rect2(-3,154,7,38),Rect2(-3,230,7,62),Rect2(-3,308,7,62),Rect2(428,246,7,104)]:
		draw_style_box(box(Color("#616675"),3,0,0,INK,1),rect)
	draw_style_box(shell,Rect2(Vector2.ZERO,size))
	draw_style_box(box(Color("#08090d"),50,0,0,Color("#282831"),1),Rect2(Vector2(3,3),size-Vector2(6,6)))


func _status_icons(canvas: Control) -> void:
	var color := WHITE if app==App.HOME else INK
	canvas.draw_style_box(box(Color("#06070a"),15),Rect2(154,9,104,29))
	canvas.draw_circle(Vector2(242,23),7,Color("#151720"))
	canvas.draw_circle(Vector2(242,23),4,Color("#222b46"))
	canvas.draw_circle(Vector2(243,22),1.6,Color("#374775"))
	for i in 4:
		canvas.draw_style_box(box(color,1),Rect2(302+5*i,28-i*3,3.5,4+i*3))
	for r in [5,9]:
		canvas.draw_arc(Vector2(335,31),r,-2.39,-.75,20,color,2.4,true)
	canvas.draw_circle(Vector2(335,30),1.8,color)
	canvas.draw_style_box(box(Color.TRANSPARENT,4,0,0,color,1),Rect2(351,19,25,13))
	canvas.draw_style_box(box(color,2),Rect2(353.5,21.5,17,8))
	canvas.draw_style_box(box(color,1),Rect2(377,23,2,5))


func _footer_inset() -> void:
	if app==App.HOME or footer.get_child_count()==0:
		return
	var inset := box(WHITE if app!=App.WE or not back_action.is_valid() else Color("#f6f6f8"),42)
	inset.corner_radius_top_left = 0
	inset.corner_radius_top_right = 0
	screen.draw_style_box(inset,Rect2(0,782,412,42))


func _draw_home_bar() -> void:
	home_bar.draw_style_box(box(WHITE if app==App.HOME else INK,3),Rect2(41,16,138,5))


func _build_home() -> void:
	var background := picture(desktop,WALLPAPER,412,824)
	background.size = Vector2(412,824)
	clock = label(desktop,"",94,WHITE)
	clock.add_theme_font_override("font",Typeface.at_weight(340))
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock.position = Vector2(0,76)
	clock.size = Vector2(412,132)
	date = label(desktop,"",18,WHITE,true)
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	date.position = Vector2(0,203)
	date.size.x = 412
	var dock := Panel.new()
	desktop.add_child(dock)
	dock.add_theme_stylebox_override("panel",box(Color("#e4eaff23"),33,0,0,Color("#ffffff38"),1))
	dock.position = Vector2(14,658)
	dock.size = Vector2(384,124)
	var art := Image.new()
	art.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="136" height="136" viewBox="0 0 68 68"><rect width="68" height="68" rx="16" fill="#f4690d"/><g stroke="white" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"><circle cx="18" cy="48" r="6"/><circle cx="51" cy="48" r="6"/><path d="M11 37h23l-4 9h8l10-15-4-9h-6M47 31l5 16"/></g><rect x="10" y="15" width="23" height="17" rx="3" fill="#ffdc68"/><path d="M17 15v-4h9v4" fill="none" stroke="#ffdc68" stroke-width="3"/></svg>')
	rider_icon = ImageTexture.create_from_image(art)
	for i in range(1,NAMES.size()):
		var tile := button(desktop if i==App.RIDER else dock,"",app_requested.emit.bind(i),Color.TRANSPARENT)
		tile.name = "App%d" % i
		tile.position = Vector2(8+92*(i-1),6)
		tile.size = Vector2(92,112)
		if i==App.RIDER:
			rider_tile = tile
			tile.position = Vector2(22,269)
			tile.hide()
		var logo := picture(tile,rider_icon if i==App.RIDER else LOGOS[i],68,68)
		logo.position = Vector2(12,9)
		var caption := label(tile,NAMES[i],16,WHITE,true)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.position = Vector2(0,80)
		caption.size.x = 92
		if i==App.WE:
			we_badge = label(tile,"",14,WHITE,true)
			we_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			we_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			we_badge.add_theme_stylebox_override("normal",box(Color("#fe3444"),12,4,0))
			we_badge.position = Vector2(63,2)
			we_badge.size = Vector2(24,24)
			we_badge.hide()


func _handle_home() -> void:
	if app==App.HOME:
		state.dismiss()
	else:
		go_home()


func go_back() -> void:
	if app==App.HOME:
		state.dismiss()
	elif back_action.is_valid():
		back_action.call()
	else:
		go_home()


func go_home() -> void:
	_clear_page()
	_set_screen(App.HOME,WHITE)
	clock.text = state.time_text()
	date.text = "兴华县    ·    第 %d 天    %s" % [state.day,state.period_name()]
	message = ""


func _set_screen(index: App, bg: Color) -> void:
	app = index
	accent = ACCENTS[index]
	desktop.visible = index==App.HOME
	content.visible = not desktop.visible
	screen.add_theme_stylebox_override("panel",box(bg,42))
	home_bar.tooltip_text = "收起手机" if desktop.visible else "返回桌面"
	home_bar.queue_redraw()
	status.text = state.time_text()
	status.add_theme_color_override("font_color",WHITE if desktop.visible else INK)


func box(fill: Color, radius: int, x := 0, y := 0, edge := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.corner_detail = 14
	style.border_color = edge
	style.set_border_width_all(width)
	style.content_margin_left = x
	style.content_margin_right = x
	style.content_margin_top = y
	style.content_margin_bottom = y
	return style


func column(parent: Control, gap := 8) -> VBoxContainer:
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",gap)
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	parent.add_child(body)
	return body


func row(parent: Control, gap := 9) -> HBoxContainer:
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation",gap)
	parent.add_child(body)
	return body


func card(parent: Control, fill := WHITE, x := 14, y := 13, radius := 14, gap := 7) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",box(fill,radius,x,y))
	parent.add_child(panel)
	return column(panel,gap)


func picture(parent: Control, texture: Texture2D, w: int, h: int) -> TextureRect:
	var view := TextureRect.new()
	view.texture = texture
	view.custom_minimum_size = Vector2(w,h)
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	view.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(view)
	return view


func glyph(parent: Control, key: String, color: Color, pixels := 23) -> TextureRect:
	if not icons.has(key):
		var image := Image.new()
		image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="72" height="72"><path d="%s" fill="none" stroke="white" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.9"/></svg>' % ICONS[key])
		icons[key] = ImageTexture.create_from_image(image)
	var view := picture(parent,icons[key],pixels,pixels)
	view.size_flags_horizontal = SIZE_SHRINK_CENTER
	view.size_flags_vertical = SIZE_SHRINK_CENTER
	view.modulate = color
	return view


func label(parent: Control, value: String, pixels := 16, color := INK, bold := false) -> Label:
	var text := Label.new()
	text.text = value
	text.add_theme_font_size_override("font_size",pixels)
	text.add_theme_color_override("font_color",color)
	if bold:
		text.add_theme_font_override("font",heavy)
	parent.add_child(text)
	return text


func fit(text: Label) -> Label:
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return text


func paragraph(parent: Control, value: String, color := MUTED, pixels := 16) -> Label:
	var text := label(parent,value,pixels,color)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return text


func button(parent: Control, value: String, callback: Callable, fill := WHITE,
		color := INK, pixels := 16, radius := 12, x := 12, y := 8) -> Button:
	var b := Button.new()
	b.text = value
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.pressed.connect(callback)
	b.add_theme_font_override("font",heavy)
	b.add_theme_font_size_override("font_size",pixels)
	for mode: String in ["normal","hover","pressed","disabled","focus"]:
		var bg := fill
		var fg := color
		match mode:
			"hover": bg = fill.blend(Color("6179a01c"))
			"pressed": bg = fill.blend(Color("1b2c5733"))
			"disabled":
				bg = LINE
				fg = MUTED
		b.add_theme_stylebox_override(mode,box(bg,radius,x,y) if mode!="focus" else box(Color.TRANSPARENT,radius,0,0,Color("7581a04d"),2))
		b.add_theme_color_override("font_color" if mode=="normal" else "font_"+mode+"_color",fg)
	parent.add_child(b)
	return b


func action(parent: Control, value: String, callback: Callable) -> Button:
	return button(parent,value,callback,accent,WHITE,17,23,15,10)


func icon_button(parent: Control, key: String, callback: Callable, hint: String) -> Button:
	var b := button(parent,"",callback,Color.TRANSPARENT)
	b.custom_minimum_size = Vector2(49,43)
	b.tooltip_text = hint
	var view := glyph(b,key,INK,24)
	view.set_anchors_preset(PRESET_CENTER)
	view.offset_left = -12
	view.offset_top = -12
	view.offset_right = 12
	view.offset_bottom = 12
	return b


func tap_area(parent: Control, callback: Callable, hint := "") -> Button:
	var overlay := Control.new()
	overlay.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var b := button(overlay,"",callback,Color.TRANSPARENT)
	b.tooltip_text = hint
	b.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return b


func divider(parent: Control) -> void:
	var rule := ColorRect.new()
	rule.color = LINE
	rule.custom_minimum_size.y = 1
	parent.add_child(rule)


func clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _clear_page() -> void:
	leaving_page.emit()
	back_action = Callable()
	for area in [header,toolbar,list,footer]:
		clear(area)
	scroll.scroll_vertical = 0


func page(index: App, heading: String, back := Callable(), bg := PAPER, centered := false) -> void:
	_clear_page()
	_set_screen(index,bg)
	back_action = back
	icon_button(header,"back",go_back,"返回" if back.is_valid() else "返回桌面")
	if not centered and heading==NAMES[index]:
		var logo := picture(header,rider_icon if index==App.RIDER else LOGOS[index],31,31)
		logo.size_flags_vertical = SIZE_SHRINK_CENTER
		heading = "  "+heading
	var title := fit(label(header,heading,19 if centered else 22,INK if centered else accent,true))
	if centered:
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if index==App.WE and not back.is_valid():
			icon_button(header,"add",add_requested.emit,"添加朋友")
		else:
			var pad := Control.new()
			pad.custom_minimum_size.x = 49
			header.add_child(pad)
	else:
		label(header,"余额 ¥%d    " % state.cash,15,MUTED,true)
	if not message.is_empty():
		paragraph(card(toolbar,accent.lightened(.9),17,9,0),message,accent.darkened(.18),15)
		message = ""


func navigation(entries: Array, selected: int) -> void:
	divider(footer)
	var bar := row(card(footer,WHITE,5,4,0),2)
	for i in entries.size():
		var item: Array = entries[i]
		var b := button(bar,"",item[2],Color.TRANSPARENT)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 56
		var stack := column(b,0)
		stack.mouse_filter = MOUSE_FILTER_IGNORE
		stack.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		stack.alignment = BoxContainer.ALIGNMENT_CENTER
		var color := accent if selected==i else MUTED
		glyph(stack,item[0],color)
		label(stack,item[1],13,color,i==selected).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func field(parent: Control, hint: String, fill := WHITE) -> LineEdit:
	var entry := LineEdit.new()
	entry.placeholder_text = hint
	entry.max_length = 120
	entry.size_flags_horizontal = SIZE_EXPAND_FILL
	entry.add_theme_stylebox_override("normal",box(fill,11,12,9))
	entry.add_theme_stylebox_override("focus",box(fill,11,12,9,accent,1))
	entry.add_theme_color_override("font_color",INK)
	entry.add_theme_color_override("font_placeholder_color",MUTED)
	entry.add_theme_color_override("caret_color",accent)
	entry.add_theme_color_override("selection_color",accent.lightened(.62))
	parent.add_child(entry)
	return entry
