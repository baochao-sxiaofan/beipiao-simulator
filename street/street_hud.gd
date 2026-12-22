extends CanvasLayer

const Typeface = preload("res://scripts/typeface.gd")
const Minimap = preload("res://street/street_minimap.gd")
const PAPER := Color(0.086, 0.145, 0.125, 0.93)
const TRACK := Color(0.085, 0.078, 0.072, 0.95)
const TRACK_POTENTIAL := Color(0.24, 0.22, 0.19, 0.55)
const INK := Color("#ddd2bc")
const MUTED := Color("#b3a691")
const RED := Color("#b7886f")
const HUNGER_OK := Color("#cf8d48")
const HUNGER_LOW := Color("#b84b3e")
const STAMINA_OK := Color("#6ba37c")
const STAMINA_TIRED := Color("#a85848")
const BAR_MAX_W := 152.0

var board: Control
var where: Label
var regular: FontVariation
var bold: FontVariation
var controls_plate: ColorRect
var controls_text: Label
var minimap: Minimap

var hunger_val_label: Label
var hunger_fill: ColorRect
var stamina_val_label: Label
var stamina_cap_track: ColorRect
var stamina_fill: ColorRect
var ride_status_label: Label

var toast_plate: ColorRect
var toast_label: Label
var toast_timer := 0.0


func _ready() -> void:
	regular = Typeface.at_weight(450)
	bold = Typeface.at_weight(700)
	board = Control.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(board)

	# Title & Location Plate
	_plate(Rect2(39, 34, 285, 72))
	_text("北漂模拟器", Vector2(51, 41), Vector2(254, 36), 25, INK, true)
	where = _text("商贸街", Vector2(52, 77), Vector2(257, 22), 15, RED, true)

	# Hunger & Dynamic Stamina Status Plate
	_plate(Rect2(39, 114, 285, 92))
	_text("饱食", Vector2(52, 122), Vector2(40, 20), 14, INK, true)
	_rect(Rect2(92, 127, BAR_MAX_W, 11), TRACK)
	hunger_fill = _rect(Rect2(92, 127, BAR_MAX_W * 0.8, 11), HUNGER_OK)
	hunger_val_label = _text("80/100", Vector2(248, 122), Vector2(72, 20), 13, MUTED, false)
	hunger_val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_text("体力", Vector2(52, 149), Vector2(40, 20), 14, INK, true)
	# Faint background showing maximum possible stamina cap (120) so dynamic cap expansion is immediately visible!
	_rect(Rect2(92, 154, BAR_MAX_W, 11), TRACK_POTENTIAL)
	stamina_cap_track = _rect(Rect2(92, 154, BAR_MAX_W * 0.8, 11), TRACK)
	stamina_fill = _rect(Rect2(92, 154, BAR_MAX_W * 0.8, 11), STAMINA_OK)
	stamina_val_label = _text("105/105", Vector2(248, 149), Vector2(72, 20), 13, MUTED, false)
	stamina_val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	ride_status_label = _text("步行 · 体力恢复 +18/s", Vector2(52, 177), Vector2(266, 20), 13, RED, false)

	# Bottom-right Movement & Vehicle Controls Plate
	controls_plate = _plate(Rect2(720, 807, 680, 51))
	controls_text = _text("WASD 移动   Shift 奔跑   1 自行车   2 电动车   E 交谈   B 背包   P 手机",
		Vector2(728, 815), Vector2(664, 32), 15, INK, false)
	controls_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Top-center Toast Banner
	toast_plate = _plate(Rect2(520, 34, 400, 40))
	toast_label = _text("", Vector2(530, 42), Vector2(380, 24), 15, INK, true)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_plate.hide()
	toast_label.hide()

	minimap = Minimap.new()
	minimap.name = "Minimap"
	add_child(minimap)


func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_plate.hide()
			toast_label.hide()


func show_location(place: String) -> void:
	where.text = place


func show_movement_controls(show_controls: bool) -> void:
	controls_plate.visible = show_controls
	controls_text.visible = show_controls


func update_vitals(hunger: float, stamina: float, max_stamina: float, max_stamina_cap: float,
		regen_rate: float, exhausted: bool, ride_mode: int) -> void:
	var h_frac := clampf(hunger / 100.0, 0.0, 1.0)
	hunger_fill.size.x = BAR_MAX_W * h_frac
	hunger_fill.color = HUNGER_LOW if hunger < 25.0 else HUNGER_OK
	hunger_val_label.text = "%d/100" % roundi(hunger)

	var cap_frac := clampf(max_stamina / maxf(max_stamina_cap, 1.0), 0.1, 1.0)
	var s_frac := clampf(stamina / maxf(max_stamina_cap, 1.0), 0.0, cap_frac)
	stamina_cap_track.size.x = BAR_MAX_W * cap_frac
	stamina_fill.size.x = BAR_MAX_W * s_frac
	stamina_fill.color = STAMINA_TIRED if exhausted else STAMINA_OK
	stamina_val_label.text = "%d/%d" % [roundi(stamina), roundi(max_stamina)]

	var mode_str := "步行"
	if ride_mode == 1:
		mode_str = "自行车 (1.5×)"
	elif ride_mode == 2:
		mode_str = "电动车 (2.0×)"
	var tired_str := " · 喘息中" if exhausted else ""
	ride_status_label.text = "%s · 恢复 +%.0f/s%s" % [mode_str, regen_rate, tired_str]


func show_toast(message: String, duration: float = 2.6) -> void:
	toast_label.text = message
	toast_plate.show()
	toast_label.show()
	toast_timer = duration


func _plate(rect: Rect2) -> ColorRect:
	var paper := ColorRect.new()
	paper.position = rect.position
	paper.size = rect.size
	paper.color = PAPER
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(paper)
	var rule := ColorRect.new()
	rule.color = RED
	rule.size = Vector2(2, rect.size.y)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(rule)
	return paper


func _rect(rect: Rect2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = rect.position
	r.size = rect.size
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(r)
	return r


func _text(text: String, at: Vector2, size: Vector2, font_size: int, color: Color, heavy: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", bold if heavy else regular)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	board.add_child(label)
	return label
