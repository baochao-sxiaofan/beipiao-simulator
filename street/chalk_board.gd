extends Control

signal closed

const Icons = preload("player_icons.gd")
const FACE = preload("res://assets/MaShanZheng-Regular.ttf")
const SIZE := Vector2(804,520)
const WHITE := Color("#fffef6")
const GOLD := Color("#ffdc7c")
func setup_board() -> void:
	hide()
	size = SIZE
	var paper := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("dialogue_paper.gdshader")
	mat.set_shader_parameter("extent",SIZE)
	paper.material = mat
	paper.size = SIZE
	paper.show_behind_parent = true
	paper.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(paper)
	get_parent().resized.connect(_fit)
	_fit()

func _fit() -> void:
	var screen: Vector2 = get_parent().size
	var ratio := minf(1.,minf((screen.x-32)/SIZE.x,(screen.y-32)/SIZE.y))
	scale = Vector2.ONE*ratio
	position = ((screen-SIZE*ratio)*.5).round()

# Reuse the same grain pattern on redraw so the chalk marks stay still.
func _stroke(canvas: Control, a: Vector2, b: Vector2, color: Color, weight := 2.) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([a,b])
	var tangent := a.direction_to(b)
	var normal := tangent.orthogonal()
	var steps := ceili(a.distance_to(b)/6.)
	for layer in 3:
		var prev := a-tangent*rng.randf_range(0,5)
		for i in range(1,steps+1):
			var pt := a.lerp(b,float(i)/steps)+normal*(sin(i*.21)*.65+rng.randf_range(-.65,.65)+layer*.8)
			if i==steps: pt += tangent*rng.randf_range(0,4)
			canvas.draw_line(prev,pt,Color(color,color.a*rng.randf_range(.45,.85)),weight/(1.+layer*.7),true)
			prev = pt

func _frame(button: Button) -> void:
	var s := button.size
	var active := button.button_pressed
	var hover := button.has_focus() or button.is_hovered()
	if active or hover:
		button.draw_rect(Rect2(Vector2.ZERO,s),Color(GOLD,.14 if active else .07))
	var ink := Color(WHITE,.42 if button.disabled else 1.)
	var corners := [Vector2.ZERO,Vector2(s.x,1),s,Vector2(1,s.y)]
	for i in 4: _stroke(button,corners[i],corners[(i+1)%4],ink)
	if active or hover:
		_stroke(button,Vector2(s.x*.32,s.y-6),Vector2(s.x*.68,s.y-8),GOLD,3.)

func _button(title: String, at: Vector2, extent: Vector2, callback: Callable, px := 27) -> Button:
	var button := Button.new()
	button.text = title
	button.position = at
	button.size = extent
	button.add_theme_font_override("font",FACE)
	button.add_theme_font_size_override("font_size",px)
	for state in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
		button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		var key: String = "font_color" if state=="normal" else "font_"+state+"_color"
		button.add_theme_color_override(key,Color(WHITE,.56) if state=="disabled" else WHITE)
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.draw.connect(_frame.bind(button))
	button.pressed.connect(callback)
	add_child(button)
	return button

func _text(value: String, x: float, y: float, px := 24, color := WHITE) -> void:
	draw_string(FACE,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

