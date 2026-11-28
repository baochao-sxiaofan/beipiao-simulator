extends CanvasLayer

const Typeface = preload("res://scripts/typeface.gd")
const TownMap = preload("res://scripts/town_map.gd")

const INK := Color("#303630")
const ACCENT := Color("#913726")
const RULE := Color("#99917b")

var regular: FontVariation
var bold: FontVariation
var view: Control
var town_map: TownMap


func _ready() -> void:
	regular = Typeface.at_weight(400)
	bold = Typeface.at_weight(700)
	view = Control.new()
	view.name = "GameInterface"
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_rect(Rect2(72, 47, 1296, 1), RULE)
	_rect(Rect2(72, 47, 44, 3), ACCENT)
	_label("DAY OF RUIN", Vector2(73, 61), Vector2(410, 26), 17, ACCENT, true)
	_label("北漂模拟器", Vector2(67, 88), Vector2(430, 69), 54, INK, true)

	town_map = TownMap.new()
	town_map.name = "TownMap"
	town_map.position = Vector2(1112, 592)
	view.add_child(town_map)

	_rect(Rect2(72, 847, 1296, 1), RULE)
	var controls := _label("WASD / 方向键 移动", Vector2(984, 858), Vector2(384, 26), 17, INK)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _rect(area: Rect2, color: Color) -> void:
	var block := ColorRect.new()
	block.color = color
	block.position = area.position
	block.size = area.size
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(block)


func _label(text: String, at: Vector2, bounds: Vector2, size: int, ink: Color, heavy: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = bounds
	label.add_theme_font_override("font", bold if heavy else regular)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(label)
	return label
