extends Control
const FACE = preload("res://assets/MaShanZheng-Regular.ttf")
var title := "":
	set(value):
		title = value
		queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(4,6),-0.05)
	var ink := Color("#fffdf5")
	draw_rect(Rect2(0,0,150,42),ink,false,3)
	draw_rect(Rect2(4,4,142,34),ink,false,1)
	draw_string(FACE,Vector2(6,31),title,HORIZONTAL_ALIGNMENT_CENTER,138,29,ink)
	var rng := RandomNumberGenerator.new()
	rng.seed = 345
	for i in 220:
		draw_circle(Vector2(rng.randf_range(-1,151),rng.randf_range(-1,43)),rng.randf_range(0.35,1.35),Color(0.05,0.05,0.05,0.76))
